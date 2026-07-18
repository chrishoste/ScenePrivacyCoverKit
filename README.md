# ScenePrivacyCoverKit

[![Swift](https://img.shields.io/badge/Swift-6.2-orange.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/platform-iOS%2016%2B-blue.svg)](https://developer.apple.com/ios/)
[![Swift Package Manager](https://img.shields.io/badge/SPM-compatible-brightgreen.svg)](https://www.swift.org/package-manager/)
[![License](https://img.shields.io/badge/license-MIT-lightgrey.svg)](LICENSE.md)

ScenePrivacyCoverKit is a focused SwiftUI package for covering sensitive iOS UI while your app is inactive, backgrounded, or moving into the app switcher.

It gives your app a single SwiftUI modifier:

```swift
ContentView()
    .privacyCover {
        PrivacyScreen()
    }
```

The package handles presentation timing. Your app owns the visual design.

ScenePrivacyCoverKit presents the cover in a dedicated `UIWindow` attached to the current `UIWindowScene`. This lets the cover sit above SwiftUI views, sheets, and UIKit presentations such as `SFSafariViewController`.

## Why

iOS captures app snapshots when the user opens the app switcher or when the app moves to the background. Apps that show personal, financial, health, enterprise, or otherwise sensitive data often need to replace the visible interface before those snapshots are taken.

SwiftUI overlays are convenient, but they are limited to the view hierarchy where they are installed. They may not cover a sheet or UIKit controller that is already presented above the root view. ScenePrivacyCoverKit uses a separate scene window so the cover can appear above those presentations while keeping the public API SwiftUI-native.

## Requirements

- iOS 16.0 or later
- Swift 6.2 or later
- SwiftUI

## Installation

Add this repository as a Swift Package dependency in Xcode:

1. Open your Xcode project.
2. Choose **File > Add Package Dependencies**.
3. Enter the package URL:

   ```text
   git@github.com:chrishoste/ScenePrivacyCoverKit.git
   ```

4. Add the `ScenePrivacyCoverKit` product to your app target.

For a local package, add the `ScenePrivacyCoverKit` folder as a local package dependency.

## Quick Start

Import the package:

```swift
import ScenePrivacyCoverKit
```

Install the cover near the root of your app:

```swift
@main
struct ExampleApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .privacyCover {
                    PrivacyScreen()
                }
        }
    }
}
```

Provide any SwiftUI view as the cover:

```swift
struct PrivacyScreen: View {
    var body: some View {
        ZStack {
            Color.black

            VStack {
                Image(systemName: "lock.fill")
                    .font(.largeTitle)
                    .symbolRenderingMode(.hierarchical)

                Text("Private")
                    .font(.title)
                    .bold()
            }
            .foregroundStyle(.white)
        }
    }
}
```

The cover automatically appears when the scene becomes inactive or backgrounded, then disappears when the scene becomes active again.

## Manual Presentation

Use `isPresented` when your app should force the cover while it is still active. This is useful for app-lock flows, authentication gates, or screens that should remain hidden until the user unlocks the app.

```swift
struct RootView: View {
    @State private var isLocked = true

    var body: some View {
        ContentView()
            .privacyCover(isPresented: isLocked) {
                LockScreen()
            }
    }
}
```

Manual presentation is additive. The cover is visible when either condition is true:

- `isPresented` is `true`
- the scene is inactive or backgrounded

## Placement

Install `privacyCover` as high in the scene as possible:

```swift
WindowGroup {
    RootView()
        .privacyCover {
            PrivacyScreen()
        }
}
```

This gives the package access to the scene window and avoids repeating the modifier on feature views.

Avoid installing multiple privacy covers in the same scene unless you intentionally want independent manual presentation state. Most apps should install one cover per scene.

## Behavior

ScenePrivacyCoverKit observes both SwiftUI scene phase changes and UIKit scene lifecycle notifications. The UIKit notifications allow the cover to be raised during the transition into inactive/background states, including the app-switcher transition.

The cover is hosted in a dedicated window with a high window level. That window:

- belongs to the same `UIWindowScene` as the SwiftUI hierarchy where the modifier is installed
- ignores safe areas so the cover fills the full display
- is removed when the scene becomes active again and no manual presentation is requested
- is cleaned up when the hosting SwiftUI view leaves the window

## What This Package Does Not Do

ScenePrivacyCoverKit is intentionally UI agnostic and policy agnostic.

It does not:

- provide a default lock screen
- perform authentication
- blur or inspect your existing UI
- decide which screens contain sensitive data
- prevent screen recording or screenshots
- protect content that your app renders into other processes or external displays

Use iOS platform APIs such as data protection, Keychain, authentication, and secure business logic for actual data security. ScenePrivacyCoverKit is a visual privacy layer for app lifecycle transitions.

## API Reference

### `privacyCover(isPresented:cover:)`

Protects the app interface with a caller-provided full-screen cover.

```swift
func privacyCover<Cover: View>(
    isPresented: Bool = false,
    @ViewBuilder cover: @escaping () -> Cover
) -> some View
```

Parameters:

- `isPresented`: A manual presentation flag. Pass `true` to keep the cover visible while the app is active.
- `cover`: The app-owned SwiftUI view to display above the protected interface.

## Design Goals

- Keep the public API small and SwiftUI-native.
- Let apps fully own the cover UI.
- Cover presented SwiftUI and UIKit interfaces reliably.
- Avoid `fullScreenCover` for lifecycle privacy because dismissal timing and presentation stacking are not reliable enough for this use case.
- Avoid third-party dependencies.
- Preserve Swift 6 concurrency correctness.

## Example With Safari Sheets

ScenePrivacyCoverKit is designed to cover UIKit presentations too. For example, if your app uses `SFSafariViewController` or a package such as SafariSheetKit, install `privacyCover` above the root content:

```swift
WindowGroup {
    ContentView()
        .safariSheetPresenter()
        .privacyCover {
            PrivacyScreen()
        }
}
```

When the app enters the app switcher with Safari visible, the privacy cover window is presented above the Safari controller.

## Development

Run lint:

```sh
swiftlint lint --config .swiftlint.yml
```

Run tests:

```sh
xcodebuild test \
  -scheme ScenePrivacyCoverKit \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.5' \
  -derivedDataPath /tmp/ScenePrivacyCoverKitDerivedData
```

## Contributing

Contributions are welcome when they preserve the package scope: a small SwiftUI API for presenting an app-owned privacy cover during scene lifecycle transitions.

Before opening a pull request:

- Build and test the package.
- Keep public API additions documented in source comments, README, and DocC.
- Avoid adding third-party dependencies.
- Preserve Swift 6 concurrency correctness.

See [CONTRIBUTING.md](CONTRIBUTING.md) for details.
