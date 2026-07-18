import SwiftUI

/// Encapsulates when the cover should be visible.
enum PrivacyCoverVisibility {
    static func isPresented(
        manually: Bool,
        scenePhase: ScenePhase
    ) -> Bool {
        if manually {
            return true
        }

        switch scenePhase {
        case .active:
            return false
        case .inactive, .background:
            return true
        @unknown default:
            return true
        }
    }
}
