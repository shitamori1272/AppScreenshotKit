# AppScreenshotKit

Generate App Store screenshots from SwiftUI views. Optionally render them inside Apple device frames.
Wrap your production views in `DeviceView` so screenshots stay in sync with your current UI.

> To use Apple device frames, download the bezel assets once (see [CLI](#cli)).

<details open>
<summary><b>Screenshots</b></summary>
<div align="center">
  <p>
    <img src="Demo/Screenshots/en_JP/iPhone_6_9_inch/READMEDemo-0.jpeg" width="22%" />
    <img src="Demo/Screenshots/en_JP/iPhone_6_9_inch/READMEDemo-1.jpeg" width="22%" />
    <img src="Demo/Screenshots/en_JP/iPhone_6_9_inch/READMEDemo-2.jpeg" width="22%" />
    <img src="Demo/Screenshots/en_JP/iPhone_6_9_inch/READMEDemo-3.jpeg" width="22%" />
  </p>
</div>
</details>

## Quickstart

1. Add the package and products.

```swift
.package(url: "https://github.com/shitamori1272/AppScreenshotKit.git", from: "0.3.0"),
```

```swift
// In your target
.target(
    name: "MyApp",
    dependencies: [
        .product(name: "AppScreenshotKit", package: "AppScreenshotKit")
    ]
)

// In your test target
.testTarget(
    name: "MyAppTests",
    dependencies: [
        .product(name: "AppScreenshotKitTestTools", package: "AppScreenshotKit")
    ]
)
```

2. (Optional) Download Apple device frames.

```bash
swift run AppScreenshotKitCLI download-bezel-image
```

3. Define a screenshot view (Demo example).

```swift
import AppScreenshotKit
import SwiftUI

@AppScreenshot(
    .iPhone69Inch(),
    options: .locale([Locale(identifier: "ja_JP"), Locale(identifier: "en_US")])
)
struct LocaleDemo: View {
    @Environment(\.appScreenshotEnvironment) var environment

    var body: some View {
        VStack {
            Text("Locale Demo")
                .font(.system(size: 150, weight: .bold))

            DeviceView {
                DemoAppView() // Replace with your app view
            }
            .frame(height: environment.screenshotSize.height * 0.7)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
```

<details>
<summary><b>Output</b></summary>
<div align="center">
  <img src="Demo/Screenshots/en_US/iPhone_6_9_inch/LocaleDemo.jpeg" width="45%" />
  <img src="Demo/Screenshots/ja_JP/iPhone_6_9_inch/LocaleDemo.jpeg" width="45%" />
</div>
</details>

4. Preview in Xcode.

```swift
#Preview {
    LocaleDemo.preview()
}
```

5. Export in tests (Swift Testing).

```swift
import AppScreenshotKitTestTools
import Foundation
import Testing

@Test @MainActor
func exportScreenshots() throws {
    let output = URL(fileURLWithPath: "/path/to/Screenshots")
    let exporter = AppScreenshotExporter(option: .file(outputURL: output))
    try exporter.export(LocaleDemo.self)
}
```

Run the test target on an iOS simulator.

## Customization

<details>
<summary><b>Devices, locales, tiles</b></summary>

- Add multiple devices or orientations.
- Generate per-locale screenshots.
- Create multi-tile walkthroughs.
- Export to files or attach to XCTest results.

For iPhone 18 Pro and Pro Max, choose from `.black`, `.silver`, `.glacier`, and `.burgundy`.
This configuration exports a portrait Pro screenshot and a landscape Pro Max screenshot.

```swift
@AppScreenshot(
    .iPhone63Inch(model: .iPhone18Pro(color: .burgundy)),
    .iPhone69Inch(model: .iPhone18ProMax(color: .glacier, orientation: .landscape), size: .w2868h1320)
)
struct ProductScreenshot: View {
    var body: some View { DeviceView { DemoAppView() } }
}
```

For iPhone Duo, choose the outer display (1398 × 2034 pixels) or inner display (2007 × 2853 pixels).
Landscape swaps the width and height. Both displays support `.nightSky` and `.starWhite`.

```swift
@AppScreenshot(
    .iPhoneDuoOuter(),
    .iPhoneDuoInner(color: .starWhite, orientation: .landscape)
)
struct DuoScreenshot: View {
    var body: some View {
        DeviceView { DemoAppView() }
            .homeIndicatorShown()
            .statusBarShown()
    }
}
```

The home indicator is off by default. Call `.homeIndicatorShown()` to draw it on either Duo display. It stays centered at the bottom of the screen without changing the safe area. You can use it independently of the status bar. Other device models are unchanged.

Use `.iPhoneDuoInner(orientation: .landscape, pose: .partiallyOpen)` to include a folded layout in the same export. Both inner poses use the flat inner-display bezel. Partially open exports have a `-PartiallyOpen` filename suffix.

Within a screenshot view, read `@Environment(\.appScreenshotEnvironment) var screenshot` to adapt custom UI to the configured device.

- `screenshot.device.simulatedFoldAxis` gives the direction of the center fold for a partially open inner display. It is horizontal in portrait and vertical in landscape.
- `screenshot.device.simulatedVerticalBarEdge(in: layoutDirection)` gives the edge for custom toolbar controls. Read `layoutDirection` from the SwiftUI environment.
- `DeviceView { … }.statusBarShown()` draws a fixed `9:41` clock and a signal ring. They appear side by side at the top right in inner portrait and stack on the right in outer portrait and inner landscape. Outer landscape hides both.

Run [`exportDuoDisplays`](Demo/DemoAppTests/ScreenshotsTests.swift) in DemoApp on an ordinary iPhone simulator. It exports six layouts across both orientations for the closed, fully open, and partially open poses. A second bezel color for outer portrait brings the total to seven PNGs. The example reads `simulatedFoldAxis` to place the timer and session details on opposite sides of the fold.

**Limitations of batch export.** The host OS controls hinge notifications, reserved regions, and `toolbarVerticalEdge`. Selecting `.partiallyOpen` does not create a system hinge region. With `NavigationStack`, the title and list can shift, and standard toolbar buttons can remain at the top or bottom or become hard to see. Check these screens on a Duo simulator if your screenshots rely on the system's vertical toolbar.

Run `swift run AppScreenshotKitCLI download-bezel-image` again if your cached frames predate these models.

Demo example (full source in `Demo/Sources/Demo/Demo.swift`):

```swift
@AppScreenshot(.iPhone69Inch(), .iPad130Inch(), options: .tiles(4))
struct READMEDemo: View {
    @Environment(\.appScreenshotEnvironment) var environment

    var body: some View {
        // Full layout in Demo/Sources/Demo/Demo.swift
        DeviceView { DemoAppView() }
    }
}
```

Output:

<div align="center">
  <p>
    <img src="Demo/Screenshots/en_JP/iPhone_6_9_inch/READMEDemo-0.jpeg" width="22%" />
    <img src="Demo/Screenshots/en_JP/iPhone_6_9_inch/READMEDemo-1.jpeg" width="22%" />
    <img src="Demo/Screenshots/en_JP/iPhone_6_9_inch/READMEDemo-2.jpeg" width="22%" />
    <img src="Demo/Screenshots/en_JP/iPhone_6_9_inch/READMEDemo-3.jpeg" width="22%" />
  </p>
  <p>
    <img src="Demo/Screenshots/en_JP/iPad_13_inch/READMEDemo-0.jpeg" width="45%" />
    <img src="Demo/Screenshots/en_JP/iPad_13_inch/READMEDemo-1.jpeg" width="45%" />
  </p>
  <p>
    <img src="Demo/Screenshots/en_JP/iPad_13_inch/READMEDemo-2.jpeg" width="45%" />
    <img src="Demo/Screenshots/en_JP/iPad_13_inch/READMEDemo-3.jpeg" width="45%" />
  </p>
</div>
</details>

## CLI

Download and register Apple bezel assets (required only if you want device frames).
The CLI fetches Apple’s official device images and stores them in the system cache (or your custom path) so exports can render frames.

```bash
swift run AppScreenshotKitCLI download-bezel-image
```

Custom output path:

```bash
swift run AppScreenshotKitCLI download-bezel-image --output /path/to/custom/location
```

Before using Apple’s marketing resources, review the [App Store marketing guidelines](https://developer.apple.com/app-store/marketing/guidelines/#section-products).

## Demo

<summary><b>Example project</b></summary>

- `Demo/Sources/Demo` contains screenshot definitions.
- `Demo/Tests/DemoTests` exports screenshots via `AppScreenshotExporter`.

Run `DemoTests` in Xcode to generate sample outputs under `Demo/Screenshots`.

SwiftUI Materials (`.thinMaterial`, `.ultraThinMaterial`, etc.) are backed by
`UIVisualEffectView` and require a hosted `UIApplication` to render in exported
screenshots. `Demo/DemoApp.xcodeproj` contains a minimal host-app test target
for that path.

## Requirements

- iOS 16+ / macOS 14+
- Swift 6 toolchain (Xcode 16+)

## License

MIT. See `LICENSE`.
