import UIKit
import Combine

/// Manages the mapping from face roll angle → device orientation.
///
/// Process:
/// 1. Receives raw face roll from FaceTracker (60fps from ARKit)
/// 2. Applies a first-order low-pass filter to smooth jitter
/// 3. Maps the smoothed angle → UIDeviceOrientation with hysteresis deadbands
/// 4. Applies the orientation via requestGeometryUpdate (iOS 16+) or fallback
///
/// Hysteresis prevents rapid flipping at zone boundaries.
/// Each boundary has a ±6° deadband where the current orientation is held.
final class OrientationManager: ObservableObject {
    // MARK: - Published State

    /// The orientation the UI should use
    @Published var targetOrientation: UIDeviceOrientation = .portrait

    /// Raw roll converted to degrees for display (0-360)
    @Published var rawAngleDegrees: Double = 0

    /// Smoothed roll in degrees for display
    @Published var smoothedAngleDegrees: Double = 0

    /// Master enable switch — when off, forces portrait
    @Published var isLockEnabled: Bool = true {
        didSet {
            if !isLockEnabled {
                applyOrientation(.portrait)
            }
        }
    }

    // MARK: - Constants

    /// Low-pass filter coefficient (0-1). Lower = smoother but more lag.
    /// 0.12 → ~140ms time constant at 60fps input
    private let filterAlpha: Float = 0.12

    /// Hysteresis deadband at each boundary in degrees.
    /// Total deadband zone width = 12° per boundary.
    private let deadband: Double = 12

    // MARK: - Internal State

    private var smoothedRoll: Float = 0
    private var currentOrientation: UIDeviceOrientation = .portrait
    private weak var faceTracker: FaceTracker?
    private var cancellables = Set<AnyCancellable>()
    private var lastApplyTime: Date = .distantPast

    /// Minimum interval between orientation applications to prevent rapid flips
    private let minApplyInterval: TimeInterval = 0.15

    weak var orientationController: OrientationController?

    // MARK: - Init

    init(faceTracker: FaceTracker) {
        self.faceTracker = faceTracker
        super.init()

        faceTracker.$faceRoll
            .receive(on: DispatchQueue.main)
            .sink { [weak self] roll in
                self?.onFaceRollUpdate(roll)
            }
            .store(in: &cancellables)
    }

    // MARK: - Face Roll Processing Pipeline

    private func onFaceRollUpdate(_ roll: Float) {
        // --- Step 1: Normalize ---
        // Convert from [-π, π] to [0, 360) for easier display
        let normalized = (Double(roll) + .pi) * 180.0 / .pi
        rawAngleDegrees = normalized

        // --- Step 2: Low-pass filter ---
        let filtered: Float
        if abs(smoothedRoll) < 0.001 {
            // First frame — initialize filter
            filtered = roll
        } else {
            filtered = smoothedRoll * (1 - filterAlpha) + roll * filterAlpha
        }
        smoothedRoll = filtered

        let filteredDeg = Double(filtered) * 180.0 / .pi
        // Normalize filtered to [0, 360) for display
        let filteredNorm = (filteredDeg + 360).truncatingRemainder(dividingBy: 360)
        smoothedAngleDegrees = filteredNorm

        // --- Step 3: Hysteresis mapping ---
        let newOrientation = mapWithHysteresis(angleDeg: filteredNorm, current: currentOrientation)

        // --- Step 4: Apply if changed ---
        if newOrientation != currentOrientation {
            currentOrientation = newOrientation
            targetOrientation = newOrientation
            if isLockEnabled {
                applyOrientation(newOrientation)
            }
        }
    }

    // MARK: - Hysteresis Mapping

    /// Map angle to orientation with deadband hysteresis.
    ///
    /// Zones (angle in [0, 360)):
    ///   Portrait:         315°  –  45°   (wraps through 0)
    ///   LandscapeRight:    45°  – 135°   (head tilted to user's right)
    ///   PortraitUpsideDown:135° – 225°
    ///   LandscapeLeft:    225°  – 315°   (head tilted to user's left)
    ///
    /// Each boundary has a ±halfDb deadband where we hold the current orientation.
    private func mapWithHysteresis(angleDeg: Double, current: UIDeviceOrientation) -> UIDeviceOrientation {
        let a = angleDeg
        let hdb = deadband / 2

        // Zone membership — each zone is 90° wide, shrunk by hdb on each side
        let inPortrait = a <= (45 - hdb) || a >= (315 + hdb)
        let inLandscapeRight = a >= (45 + hdb) && a <= (135 - hdb)
        let inUpsideDown = a >= (135 + hdb) && a <= (225 - hdb)
        let inLandscapeLeft = a >= (225 + hdb) && a <= (315 - hdb)

        // If angle is clearly in one zone (past the deadband), switch to it
        if inPortrait { return .portrait }
        if inLandscapeRight { return .landscapeRight }
        if inUpsideDown { return .portraitUpsideDown }
        if inLandscapeLeft { return .landscapeLeft }

        // In a deadband zone — hold current orientation
        return current
    }

    /// Quick zone lookup without hysteresis (for initial state)
    func initialOrientation(for rollDeg: Double) -> UIDeviceOrientation {
        let a = (rollDeg + 360).truncatingRemainder(dividingBy: 360)
        if a <= 45 || a >= 315 { return .portrait }
        if a >= 45 && a < 135 { return .landscapeRight }
        if a >= 135 && a < 225 { return .portraitUpsideDown }
        return .landscapeLeft
    }

    // MARK: - Apply Orientation

    private func applyOrientation(_ orientation: UIDeviceOrientation) {
        let now = Date()
        guard now.timeIntervalSince(lastApplyTime) >= minApplyInterval else { return }
        lastApplyTime = now

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.orientationController?.refreshOrientation()
        }
    }
}
