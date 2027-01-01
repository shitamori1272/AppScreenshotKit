#!/bin/bash
# Checks that changed bezels reach the next incremental build, and that unchanged bezels are not copied again.
# Uses a temporary home directory, so the real bezel cache is never touched.
# Usage: Scripts/test-bezel-refresh.sh swift|xcodebuild
set -euo pipefail

tool="${1:-}"
cd "$(dirname "$0")/.."
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
export CFFIXED_USER_HOME="$work/home"
resources="$CFFIXED_USER_HOME/Library/Caches/com.shitamori1272.AppScreenshotKit/AppleDesignResource"
bezels="$resources/Bezels"
mkdir -p "$CFFIXED_USER_HOME/Library/Caches"

build() {
    case "$tool" in
    swift)
        swift build --scratch-path "$work/build" --target AppScreenshotKitTestTools
        ;;
    xcodebuild)
        xcodebuild build -scheme AppScreenshotKitTestTools -destination "generic/platform=iOS Simulator" \
            -derivedDataPath "$work/build" -skipMacroValidation -skipPackagePluginValidation
        ;;
    *)
        echo "Usage: $0 swift|xcodebuild" >&2
        exit 2
        ;;
    esac >"$work/build.log" 2>&1 || {
        tail -50 "$work/build.log"
        exit 1
    }
}

registered() {
    find "$work/build" -type d -path "*$1*/AppleDesignResource" -prune
}

# The bundled PNGs must match the cache exactly.
expect_bundled() {
    local bundled
    bundled="$(registered .bundle)"
    if [ -z "$bundled" ] || ! diff -r "$resources" "$bundled"; then
        echo "FAIL: $1"
        exit 1
    fi
    echo "ok: $1"
}

add_bezel() {
    mkdir -p "$bezels/$1"
    echo "$2" >"$bezels/$1/$1.png"
}

build
echo "ok: builds without bezels"

add_bezel first v1
build
expect_bundled "first download"

rm -rf "$bezels"
add_bezel second v1
build
expect_bundled "replaced bezels"

echo v2-changed >"$bezels/second/second.png"
build
expect_bundled "changed image"

echo v1 >"$bezels/second/extra.png"
build
expect_bundled "added image"

rm "$bezels/second/extra.png"
build
expect_bundled "removed image"

# Each copy recreates the directory, so its inode tells whether the command ran.
before="$(registered RegisterBezelsCommand | xargs -I{} stat -f '%i %m' {})"
build
after="$(registered RegisterBezelsCommand | xargs -I{} stat -f '%i %m' {})"
if [ -z "$before" ] || [ "$before" != "$after" ]; then
    echo "FAIL: unchanged bezels were copied again"
    exit 1
fi
echo "ok: unchanged bezels are not copied again"
