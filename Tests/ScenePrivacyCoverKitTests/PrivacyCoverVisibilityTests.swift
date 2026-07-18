import SwiftUI
import Testing
@testable import ScenePrivacyCoverKit

@Suite("Privacy cover visibility")
struct PrivacyCoverVisibilityTests {
    @Test(
        "Shows the cover while the scene is inactive or backgrounded",
        arguments: [
            ScenePhase.inactive,
            ScenePhase.background
        ]
    )
    func showsCoverForProtectedScenePhases(scenePhase: ScenePhase) {
        #expect(
            PrivacyCoverVisibility.isPresented(
                manually: false,
                scenePhase: scenePhase
            )
        )
    }

    @Test("Hides the cover while the scene is active without manual presentation")
    func hidesCoverWhenActive() {
        #expect(
            !PrivacyCoverVisibility.isPresented(
                manually: false,
                scenePhase: .active
            )
        )
    }

    @Test(
        "Manual presentation keeps the cover visible",
        arguments: [
            ScenePhase.active,
            ScenePhase.inactive,
            ScenePhase.background
        ]
    )
    func manualPresentationShowsCover(scenePhase: ScenePhase) {
        #expect(
            PrivacyCoverVisibility.isPresented(
                manually: true,
                scenePhase: scenePhase
            )
        )
    }
}
