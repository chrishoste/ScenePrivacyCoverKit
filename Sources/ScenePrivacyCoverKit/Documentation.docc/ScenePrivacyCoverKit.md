# ``ScenePrivacyCoverKit``

Display an app-owned full-screen privacy cover while an iOS scene is inactive, backgrounded, or entering the app switcher.

## Overview

ScenePrivacyCoverKit provides a small SwiftUI modifier for protecting sensitive UI from lifecycle snapshots.

The package owns the presentation timing and window management. Your app owns the cover view, so the visual result can match your product: a solid color, branded lock screen, blur-style surface, authentication gate, or any other SwiftUI interface.

Apply the modifier near the root of a scene:

```swift
import ScenePrivacyCoverKit

WindowGroup {
    ContentView()
        .privacyCover {
            PrivacyScreen()
        }
}
```

The cover appears automatically when the scene becomes inactive or backgrounded. It is removed when the scene becomes active again.

## Covering Presented Interfaces

The cover is rendered in a dedicated `UIWindow` attached to the same `UIWindowScene` as the SwiftUI hierarchy where the modifier is installed. This allows the cover to appear above:

- the root SwiftUI view hierarchy
- SwiftUI sheets
- UIKit presentation controllers
- `SFSafariViewController`

This window-based strategy is intentional. SwiftUI overlays and `fullScreenCover` are useful presentation tools, but they are not reliable enough for app-switcher privacy when another presentation is already on screen.

## Manual Presentation

Use the manual presentation flag when the app should stay covered while active:

```swift
ContentView()
    .privacyCover(isPresented: appLock.isLocked) {
        LockScreen()
    }
```

Manual presentation is additive. The cover is visible when either the manual flag is `true` or the scene lifecycle requires protection.

## Privacy Model

ScenePrivacyCoverKit is a visual privacy layer. It does not authenticate the user, secure data at rest, prevent screenshots, prevent screen recording, or replace platform security APIs.

Use it alongside the rest of your app's security model when sensitive UI should not appear in app-switcher and background snapshots.

## Topics

### Installing a Privacy Cover

- ``SwiftUICore/View/privacyCover(isPresented:cover:)``
