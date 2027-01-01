#!/bin/bash
# Fails unless every listed test bundle has at least the given number of passed tests.
# A test run that matches no tests exits with 0, so the exit code alone can't tell.
#
# Usage: require-passed-tests.sh <results.xcresult | results.xml> <bundle>:<minimum>...
set -euo pipefail

results=$1
shift

case $results in
*.xcresult)
    tests=$(xcrun xcresulttool get test-results tests --path "$results" --compact)
    ;;
*.xml)
    tests=$(<"$results")
    ;;
*)
    echo "Unsupported test results: $results" >&2
    exit 2
    ;;
esac

passed_count() {
    case $results in
    *.xcresult)
        jq --arg bundle "$1" '
            [.testNodes[] | .. | objects
                | select(.nodeType == "Unit test bundle" and .name == $bundle)
                | .. | objects
                | select(.nodeType == "Test Case" and .result == "Passed")]
            | length' <<<"$tests"
        ;;
    *.xml)
        xmllint --xpath "count(//testcase[
            (@classname = '$1' or starts-with(@classname, '$1.'))
            and not(skipped or failure or error)])" - <<<"$tests"
        ;;
    esac
}

status=0
for requirement in "$@"; do
    bundle=${requirement%:*}
    minimum=${requirement##*:}
    count=$(passed_count "$bundle")
    echo "$bundle: $count passed"
    if ((count < minimum)); then
        echo "::error::$bundle passed $count tests, expected at least $minimum"
        status=1
    fi
done
exit $status
