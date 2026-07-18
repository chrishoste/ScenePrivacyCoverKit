# Contributing

Thanks for considering a contribution to ScenePrivacyCoverKit.

This package is intentionally small. It provides a SwiftUI modifier that presents an app-owned privacy cover while an iOS scene is inactive, backgrounded, entering the app switcher, or manually covered by the app.

## Project Scope

Changes should preserve these constraints:

- The public API stays SwiftUI-first.
- The app owns the cover view.
- The package owns presentation timing and window management.
- The cover remains able to appear above SwiftUI sheets and UIKit presentations.
- The implementation stays dependency-free.
- The package does not provide authentication, app-lock policy, screenshot prevention, or screen-recording protection.

Good contributions include:

- lifecycle reliability fixes
- Swift concurrency improvements
- documentation improvements
- focused tests for presentation-state logic
- compatibility updates for new iOS or Swift releases

Changes that add app-specific lock screens, biometric flows, analytics, networking, or third-party dependencies are likely out of scope.

## Development Requirements

- Xcode with Swift 6.2 or later
- iOS 16 SDK or later
- SwiftLint, when linting locally

## Local Validation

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

If your local simulator names differ, use another available iOS simulator destination.

## Documentation

Public behavior should be documented in three places:

- source documentation comments for public API
- `README.md` for installation, quick start, and behavior
- DocC documentation under `Sources/ScenePrivacyCoverKit/Documentation.docc`

Update `CHANGELOG.md` for user-visible changes.

## Style

- Prefer modern Swift and SwiftUI APIs.
- Keep implementation details package-internal unless they are intentionally public API.
- Preserve Swift concurrency correctness.
- Avoid force unwraps in library code and documentation examples.
- Keep UIKit usage contained to the presentation bridge.
- Do not introduce third-party dependencies without first discussing the tradeoff.

## Pull Request Checklist

Before opening a pull request, confirm:

- The package builds.
- Tests pass.
- SwiftLint reports no warnings or errors.
- Public API changes are documented.
- The changelog includes user-visible behavior changes.
