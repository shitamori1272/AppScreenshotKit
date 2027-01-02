# AppScreenshotKit

Generate App Store screenshots from SwiftUI views. Optionally render them inside Apple device frames.
Wrap your production views in `DeviceView` so screenshots stay in sync with your current UI.

> Exporting a screenshot that contains `DeviceView` requires Apple's bezel assets. Download them once (see [CLI](#cli)).
> Only screenshots without `DeviceView` can skip the download.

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
.package(url: "https://github.com/shitamori1272/AppScreenshotKit.git", from: "0.4.0"),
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

2. Download Apple device frames. Skip this step only if none of your exported screenshots use `DeviceView`.

```bash
swift run AppScreenshotKitCLI download-bezel-image
```

If a required frame is missing, the export throws an error that names the frame and the directory it was expected in.
Previews draw a virtual bezel and do not need the download.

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
        .background(Color.gray)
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

A screenshot without `DeviceView` exports without any Apple assets:

```swift
@AppScreenshot(.iPhone69Inch())
struct UnframedDemo: View {
    var body: some View {
        Text("No device frame")
            .font(.system(size: 150, weight: .bold))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.mint)
    }
}
```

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
    let exporter = AppScreenshotExporter(
        option: .file(outputURL: output, imageFormat: .jpeg(compressionQuality: 0.6))
    )
    try exporter.export(LocaleDemo.self)
}
```

Run the test target on an iOS simulator.

[App Store Connect](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/) doesn't accept screenshots with transparency or an alpha channel.
This example uses an opaque gray background around the device and exports as JPEG to omit the alpha channel.
The default `.png` is useful for compositing, but it can retain an alpha channel even when every pixel is opaque.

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

The home indicator is off by default. Call `.homeIndicatorShown()` on a `DeviceView` to draw it on any supported iPhone or iPad, in portrait or landscape. It stays centered at the bottom of the screen without changing the safe area. Its translucent gray blends with the content behind it and is the same in light and dark mode. You can use it independently of the status bar.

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

Use `.iPhoneDuoInner(orientation: .landscape, pose: .partiallyOpen)` to include a folded layout in the same export. Both inner poses use the flat inner-display bezel. Partially open exports have a `-PartiallyOpen` filename suffix.

Within a screenshot view, read `@Environment(\.appScreenshotEnvironment) var screenshot` to adapt custom UI to the configured device.

- `screenshot.device.simulatedFoldAxis` gives the direction of the center fold for a partially open inner display. It is horizontal in portrait and vertical in landscape.
- `screenshot.device.simulatedVerticalBarEdge(in: layoutDirection)` gives the edge for custom toolbar controls. Read `layoutDirection` from the SwiftUI environment.
- `DeviceView { … }.statusBarShown()` draws a fixed `9:41` clock and a signal ring. They appear side by side at the top right in inner portrait and stack on the right in outer portrait and inner landscape. Outer landscape hides both.

Run [`exportDuoDisplays`](Demo/DemoAppTests/ScreenshotsTests.swift) in DemoApp on an ordinary iPhone simulator. It exports six layouts across both orientations for the closed, fully open, and partially open poses. A second bezel color for outer portrait brings the total to seven PNGs. The example reads `simulatedFoldAxis` to place the timer and session details on opposite sides of the fold.

**Limitations of batch export.** The host OS controls hinge notifications, reserved regions, and `toolbarVerticalEdge`. Selecting `.partiallyOpen` does not create a system hinge region. With `NavigationStack`, the title and list can shift, and standard toolbar buttons can remain at the top or bottom or become hard to see. Check these screens on a Duo simulator if your screenshots rely on the system's vertical toolbar.

For iPad, choose a model in its [App Store screenshot size class](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/). The following models use their native pixel dimensions by default. Landscape swaps width and height. Pass `size:` to choose a different canvas.

| Model | Size class | Portrait pixels | Colors |
| --- | --- | --- | --- |
| `.iPadPro11M5()` | `.iPad110Inch` | 1668 × 2420 | `.spaceBlack`, `.silver` |
| `.iPadPro13M5()` | `.iPad130Inch` | 2064 × 2752 | `.spaceBlack`, `.silver` |
| `.iPadAir11M4()` | `.iPad110Inch` | 1640 × 2360 | `.starlight`, `.purple`, `.spaceGray`, `.blue` |
| `.iPadAir13M4()` | `.iPad130Inch` | 2048 × 2732 | `.starlight`, `.purple`, `.spaceGray`, `.blue` |
| `.iPadA16()` | `.iPad110Inch` | 1640 × 2360 | `.silver`, `.yellow`, `.blue`, `.pink` |
| `.iPadMiniA20Pro()` | `.iPad110Inch` | 1512 × 2316 | `.midnight`, `.starlight` |

```swift
@AppScreenshot(
    .iPad110Inch(model: .iPadPro11M5()),
    .iPad130Inch(model: .iPadAir13M4(color: .blue, orientation: .landscape)),
    .iPad110Inch(model: .iPadMiniA20Pro())
)
struct TabletScreenshot: View {
    var body: some View { DeviceView { DemoAppView() } }
}
```

The default filenames for these models include the model, color, and orientation.

Calling `.iPad110Inch()` or `.iPad130Inch()` without a model selects the M5 iPad Pro, but uses a 1668 × 2388 or 2048 × 2732 canvas and leaves the model out of the filename. These are the size and name from before the M5 iPad Pro became the default.

Run [`exportIPadDisplays`](Demo/DemoAppTests/ScreenshotsTests.swift) on an iPhone simulator to export all six iPads in both orientations. The example uses full-screen iPad layouts. Check system navigation and window controls on the target simulator if your design depends on them.

Run `swift run AppScreenshotKitCLI download-bezel-image` again if your cached frames predate these models.

Default file names use the form `<locale>/<size class>/<view name>.png`. If several screenshots in one export would share a name, each of them also gets its model, color, and orientation, as in `en_US/iPhone_6_3_inch/iPhone 18 Pro-ProductScreenshot-Black-Portrait.png`. If they still match, the pixel size is added. Names returned by a custom `fileNameRule` are used as is, but tiles that share a name get a `-0`, `-1`, … suffix.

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

Download and register Apple bezel assets (required to export any screenshot that uses `DeviceView`).
The CLI fetches Apple’s official device images and stores them in the system cache (or your custom path) so exports can render frames.

```bash
swift run AppScreenshotKitCLI download-bezel-image
```

Download only the frames you need. The name is the file name on Apple's server without `Bezel-` and `.dmg`.
Unlike a full download, this fails if Apple no longer offers one of them:

```bash
swift run AppScreenshotKitCLI download-bezel-image --only iPhone-18 --only 'iPad-Pro-(M5)'
```

Custom output path:

```bash
swift run AppScreenshotKitCLI download-bezel-image --output /path/to/custom/location
```

Before using Apple’s marketing resources, review the [App Store marketing guidelines](https://developer.apple.com/app-store/marketing/guidelines/#section-products).
Apple licenses most of the frames solely for creating mock-ups of user interfaces. Review the license included in each download.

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
- Swift 6 toolchain (Xcode 27+)

## License

MIT. See `LICENSE`.
