import SwiftUI
import UIKit

/// Scene delegate — wires up FaceTracker, OrientationManager, FeedbackStore,
/// and the custom OrientationController into the SwiftUI view hierarchy.
class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    var orientationController: OrientationController?
    var faceTracker: FaceTracker?
    var orientationManager: OrientationManager?
    var feedbackStore: FeedbackStore?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        // 1. Services
        let faceTracker = FaceTracker()
        self.faceTracker = faceTracker

        let orientationManager = OrientationManager(faceTracker: faceTracker)
        self.orientationManager = orientationManager

        let feedbackStore = FeedbackStore()
        self.feedbackStore = feedbackStore

        // 2. Start tracking
        if orientationManager.isLockEnabled {
            faceTracker.start()
        }

        // 3. Content view with all dependencies
        let contentView = ContentView()
            .environmentObject(faceTracker)
            .environmentObject(orientationManager)
            .environmentObject(feedbackStore)

        // 4. Orientation-controlling hosting controller
        let controller = OrientationController(
            rootView: contentView,
            orientationManager: orientationManager
        )
        self.orientationController = controller

        // 5. Window
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = controller
        window.makeKeyAndVisible()
        self.window = window
    }

    // MARK: - Lifecycle

    func sceneDidDisconnect(_ scene: UIScene) {
        faceTracker?.stop()
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        if orientationManager?.isLockEnabled == true {
            faceTracker?.start()
        }
    }

    func sceneWillResignActive(_ scene: UIScene) {
        faceTracker?.stop()
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        faceTracker?.stop()
    }
}
