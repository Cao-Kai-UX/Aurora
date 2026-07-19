import SwiftUI
import UIKit

/// Custom UIHostingController that overrides orientation preferences.
///
/// This is the bridge between SwiftUI and UIKit's orientation system:
/// - Informs the system we support all orientations
/// - Returns the orientation the OrientationManager wants
/// - Triggers geometry updates on iOS 16+
class OrientationController: UIHostingController<AnyView> {

    weak var orientationManager: OrientationManager?

    // MARK: - Init

    init(rootView: some View, orientationManager: OrientationManager) {
        self.orientationManager = orientationManager
        super.init(rootView: AnyView(rootView))
        self.orientationManager?.orientationController = self
    }

    @available(*, unavailable)
    @MainActor required dynamic init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Orientation Overrides

    /// We support all orientations (the manager decides which to use)
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .all
    }

    /// Return the orientation the manager wants
    override var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation {
        guard let manager = orientationManager, manager.isLockEnabled else {
            return .portrait
        }
        return interfaceOrientation(for: manager.targetOrientation)
    }

    /// Request the system to update orientation
    func refreshOrientation() {
        guard let manager = orientationManager else { return }

        let orientation = manager.isLockEnabled ? manager.targetOrientation : .portrait
        let mask = orientationMask(for: orientation)
        let interfaceOrientation = self.interfaceOrientation(for: orientation)

        if #available(iOS 16.0, *) {
            // iOS 16+ uses the modern geometry update API
            if let windowScene = view.window?.windowScene {
                windowScene.requestGeometryUpdate(.iOS(interfaceOrientations: mask))
            }
            setNeedsUpdateOfSupportedInterfaceOrientations()
        } else {
            // iOS 15 fallback: direct UIDevice orientation set
            // Note: This uses KVC on a private property. It works but
            // may be scrutinized in App Store review for non-standard use.
            UIDevice.current.setValue(interfaceOrientation.rawValue, forKey: "orientation")
            UIViewController.attemptRotationToDeviceOrientation()
        }
    }

    // MARK: - Helpers

    private func orientationMask(for deviceOrientation: UIDeviceOrientation) -> UIInterfaceOrientationMask {
        switch deviceOrientation {
        case .portrait:              return .portrait
        case .portraitUpsideDown:    return .portraitUpsideDown
        case .landscapeLeft:         return .landscapeLeft
        case .landscapeRight:        return .landscapeRight
        default:                     return .portrait
        }
    }

    private func interfaceOrientation(for deviceOrientation: UIDeviceOrientation) -> UIInterfaceOrientation {
        switch deviceOrientation {
        case .portrait:              return .portrait
        case .portraitUpsideDown:    return .portraitUpsideDown
        case .landscapeLeft:         return .landscapeLeft
        case .landscapeRight:        return .landscapeRight
        default:                     return .portrait
        }
    }
}
