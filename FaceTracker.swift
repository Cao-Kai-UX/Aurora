import ARKit
import Combine

/// ARKit-based face tracking service.
///
/// Tracks both roll (head tilt) and yaw (head turn) from the
/// TrueDepth camera's ARFaceAnchor. Runs at 60fps on the Neural Engine.
///
/// - roll: head tilt left/right  (用于屏幕方向锁定)
/// - yaw:  head turn left/right  (用于"永远侧对你的画廊")
final class FaceTracker: NSObject, ObservableObject {
    // MARK: - Published State

    /// Head tilt angle in radians. 0 = upright.
    @Published var faceRoll: Float = 0
    /// Head turn angle in radians. 0 = facing camera.
    @Published var faceYaw: Float = 0
    /// Whether ARKit detects a face
    @Published var isFaceDetected: Bool = false
    /// Whether device supports ARKit face tracking
    @Published var isSupported: Bool = false
    /// Whether tracking is running
    @Published var isRunning: Bool = false

    /// Smooth yaw value (for gallery — prevents jitter)
    @Published var smoothYaw: Float = 0

    let session = ARSession()

    private var yawFilter: Float = 0

    override init() {
        super.init()
        isSupported = ARFaceTrackingConfiguration.isSupported
        session.delegate = self
    }

    func start() {
        guard ARFaceTrackingConfiguration.isSupported else { return }
        let config = ARFaceTrackingConfiguration()
        config.isLightEstimationEnabled = false
        config.worldAlignment = .camera
        config.maximumNumberOfTrackedFaces = 1
        session.run(config, options: [.resetTracking, .removeExistingAnchors])
        isRunning = true
    }

    func stop() {
        session.pause()
        isRunning = false
        faceRoll = 0
        faceYaw = 0
        smoothYaw = 0
        yawFilter = 0
        isFaceDetected = false
    }
}

// MARK: - ARSessionDelegate

extension FaceTracker: ARSessionDelegate {
    func session(_ session: ARSession, didUpdate anchors: [ARAnchor]) {
        guard let face = anchors.compactMap({ $0 as? ARFaceAnchor }).first else { return }

        let roll = face.transform.eulerAngles.z
        let yaw  = face.transform.eulerAngles.y

        // Smooth yaw for gallery (spring-like low-pass)
        if abs(yawFilter) < 0.001 {
            yawFilter = yaw
        } else {
            yawFilter += (yaw - yawFilter) * 0.15
        }

        DispatchQueue.main.async {
            self.faceRoll = roll
            self.faceYaw  = yaw
            self.smoothYaw = self.yawFilter
            self.isFaceDetected = true
        }
    }

    func session(_ session: ARSession, didAdd anchors: [ARAnchor]) {
        if anchors.contains(where: { $0 is ARFaceAnchor }) {
            DispatchQueue.main.async { self.isFaceDetected = true }
        }
    }

    func session(_ session: ARSession, didRemove anchors: [ARAnchor]) {
        if anchors.contains(where: { $0 is ARFaceAnchor }) {
            DispatchQueue.main.async { self.isFaceDetected = false }
        }
    }

    func sessionWasInterrupted(_ session: ARSession) {
        DispatchQueue.main.async {
            self.isRunning = false
            self.isFaceDetected = false
        }
    }

    func sessionInterruptionEnded(_ session: ARSession) {
        if isRunning { start() }
    }

    func session(_ session: ARSession, didFailWithError error: Error) {
        print("[FaceTracker] \(error.localizedDescription)")
    }
}
