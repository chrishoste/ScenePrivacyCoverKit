import SwiftUI

public extension View {
    /// Protects the app interface with a caller-provided full-screen cover when
    /// the app is no longer active.
    ///
    /// Use this modifier near the root of your app so the cover is applied
    /// above the full visible interface, including presented sheets:
    ///
    /// ```swift
    /// ContentView()
    ///     .privacyCover {
    ///         SecurityScreen()
    ///     }
    /// ```
    ///
    /// The cover is shown automatically while the scene is inactive or in the
    /// background, which includes the app-switcher snapshot transition. Pass
    /// `isPresented` when you also need to force the cover while the app is
    /// active, for example during an app-lock flow.
    ///
    /// ```swift
    /// ContentView()
    ///     .privacyCover(isPresented: appLock.isLocked) {
    ///         LockScreen()
    ///     }
    /// ```
    ///
    /// - Parameters:
    ///   - isPresented: A manual presentation flag. The cover is shown when
    ///     this value is `true`, regardless of the current scene phase.
    ///   - cover: The app-owned view to display above the protected content.
    /// - Returns: A view protected by the privacy cover.
    func privacyCover<Cover: View>(
        isPresented: Bool = false,
        @ViewBuilder cover: @escaping () -> Cover
    ) -> some View {
        modifier(
            PrivacyCoverModifier(
                isPresented: isPresented,
                cover: cover
            )
        )
    }
}
