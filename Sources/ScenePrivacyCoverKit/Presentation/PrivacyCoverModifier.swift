import SwiftUI

/// Installs the full-screen privacy cover presenter.
struct PrivacyCoverModifier<Cover: View>: ViewModifier {
    @Environment(\.scenePhase) private var scenePhase

    let isPresented: Bool
    @ViewBuilder let cover: () -> Cover

    func body(content: Content) -> some View {
        content.background {
            PrivacyCoverWindowPresenter(
                isPresented: isPresented,
                scenePhase: scenePhase,
                cover: cover
            )
            .frame(width: 0, height: 0)
            .accessibilityHidden(true)
        }
    }
}
