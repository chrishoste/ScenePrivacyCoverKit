import SwiftUI
import UIKit

/// Bridges SwiftUI lifecycle state to a dedicated cover window.
struct PrivacyCoverWindowPresenter<Cover: View>: UIViewRepresentable {
    let isPresented: Bool
    let scenePhase: ScenePhase
    @ViewBuilder let cover: () -> Cover

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> PrivacyCoverAnchorView {
        let view = PrivacyCoverAnchorView()
        view.windowDidChange = { [weak coordinator = context.coordinator] window in
            coordinator?.update(windowScene: window?.windowScene)
        }
        return view
    }

    func updateUIView(_ uiView: PrivacyCoverAnchorView, context: Context) {
        context.coordinator.isManuallyPresented = isPresented
        context.coordinator.scenePhase = scenePhase
        context.coordinator.cover = cover
        context.coordinator.update(windowScene: uiView.window?.windowScene)
    }

    static func dismantleUIView(_ uiView: PrivacyCoverAnchorView, coordinator: Coordinator) {
        uiView.windowDidChange = nil
        coordinator.dismiss()
    }
}

extension PrivacyCoverWindowPresenter {
    @MainActor
    final class Coordinator: NSObject {
        var isManuallyPresented = false
        var scenePhase = ScenePhase.active
        var cover: (() -> Cover)?

        private var isSceneNotificationProtected = false
        private var observedWindowScene: UIWindowScene?
        private var window: UIWindow?
        private var hostingController: UIHostingController<PrivacyCoverWindowContent<Cover>>?

        func update(windowScene: UIWindowScene?) {
            updateObservedWindowScene(windowScene)

            guard shouldPresent else {
                dismiss()
                return
            }

            guard let windowScene, let cover else {
                dismiss()
                return
            }

            if let window, window.windowScene === windowScene {
                hostingController?.rootView = PrivacyCoverWindowContent(cover: cover())
                window.isHidden = false
                return
            }

            dismiss()

            let hostingController = UIHostingController(
                rootView: PrivacyCoverWindowContent(cover: cover())
            )
            hostingController.view.backgroundColor = .clear

            let window = UIWindow(windowScene: windowScene)
            window.rootViewController = hostingController
            window.windowLevel = .alert + 1
            window.isHidden = false

            self.hostingController = hostingController
            self.window = window
        }

        func dismiss() {
            window?.isHidden = true
            window?.rootViewController = nil
            window = nil
            hostingController = nil
        }

        private var shouldPresent: Bool {
            isManuallyPresented || isSceneNotificationProtected || PrivacyCoverVisibility.isPresented(
                manually: false,
                scenePhase: scenePhase
            )
        }

        private func updateObservedWindowScene(_ windowScene: UIWindowScene?) {
            guard observedWindowScene !== windowScene else {
                return
            }

            removeNotificationObservers()
            observedWindowScene = windowScene
            isSceneNotificationProtected = false

            guard let windowScene else {
                return
            }

            if windowScene.activationState != .foregroundActive {
                isSceneNotificationProtected = true
            }

            NotificationCenter.default.addObserver(
                self,
                selector: #selector(sceneWillDeactivate),
                name: UIScene.willDeactivateNotification,
                object: windowScene
            )
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(sceneDidEnterBackground),
                name: UIScene.didEnterBackgroundNotification,
                object: windowScene
            )
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(sceneDidActivate),
                name: UIScene.didActivateNotification,
                object: windowScene
            )
        }

        private func setSceneNotificationProtected(_ isProtected: Bool) {
            isSceneNotificationProtected = isProtected
            update(windowScene: observedWindowScene)
        }

        private func removeNotificationObservers() {
            // swiftlint:disable:next notification_center_detachment
            NotificationCenter.default.removeObserver(self)
        }

        @objc
        private func sceneWillDeactivate() {
            setSceneNotificationProtected(true)
        }

        @objc
        private func sceneDidEnterBackground() {
            setSceneNotificationProtected(true)
        }

        @objc
        private func sceneDidActivate() {
            setSceneNotificationProtected(false)
        }

        deinit {
            NotificationCenter.default.removeObserver(self)
        }
    }
}

struct PrivacyCoverWindowContent<Cover: View>: View {
    let cover: Cover

    var body: some View {
        cover
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()
    }
}

@MainActor
final class PrivacyCoverAnchorView: UIView {
    var windowDidChange: ((UIWindow?) -> Void)?

    override func didMoveToWindow() {
        super.didMoveToWindow()
        windowDidChange?(window)
    }
}
