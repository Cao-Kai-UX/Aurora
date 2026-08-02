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

    /// Base low-pass filter coefficient (0-1). Lower = smoother but more lag.
    /// Used when the head is steady.
    private let filterAlphaBase: Double = 0.15

    /// Max filter coefficient — used when the head is moving fast,
    /// so the orientation snaps quickly instead of lagging.
    private let filterAlphaMax: Double = 0.6

    /// Hysteresis deadband at each boundary in degrees.
    private let deadband: Double = 8

    // MARK: - Internal State

    /// Smoothed raw angle in [0, 360), kept raw for filter continuity
    private var smoothedAngle: Double = 0
    private var hasSmoothedValue: Bool = false
    private var currentOrientation: UIDeviceOrientation = .portrait
    private weak var faceTracker: FaceTracker?
    private var cancellables = Set<AnyCancellable>()
    private var lastApplyTime: Date = .distantPast

    /// Minimum interval between orientation applications to prevent rapid flips
    private let minApplyInterval: TimeInterval = 0.05

    weak var orientationController: OrientationController?

    // MARK: - Calibration

    private let calibrationKey = "calibration_offset_degrees"

    /// User-adjustable zero point: the face angle they consider "upright".
    /// Persisted so it survives relaunches.
    @Published var calibrationOffsetDegrees: Double {
        didSet {
            UserDefaults.standard.set(calibrationOffsetDegrees, forKey: calibrationKey)
        }
    }

    // MARK: - Init

    init(faceTracker: FaceTracker) {
        self.faceTracker = faceTracker
        let stored = UserDefaults.standard.object(forKey: calibrationKey) as? Double
        self.calibrationOffsetDegrees = stored ?? 0

        faceTracker.$faceRoll
            .receive(on: DispatchQueue.main)
            .sink { [weak self] roll in
                self?.onFaceRollUpdate(roll)
            }
            .store(in: &cancellables)
    }

    /// Set the current head position as the new "upright" zero.
    /// Call while holding your head in the position you consider neutral.
    func calibrateToCurrentPosition() {
        calibrationOffsetDegrees = smoothedAngle
        // Re-evaluate immediately
        let adjusted = (smoothedAngle - calibrationOffsetDegrees + 360).truncatingRemainder(dividingBy: 360)
        let newOrientation = mapWithHysteresis(angleDeg: adjusted, current: currentOrientation)
        if newOrientation != currentOrientation {
            currentOrientation = newOrientation
            targetOrientation = newOrientation
            if isLockEnabled {
                applyOrientation(newOrientation)
            }
        }
    }

    // MARK: - Face Roll Processing Pipeline

    private func onFaceRollUpdate(_ roll: Float) {
        // --- Step 1: Normalize to [0, 360) ---
        let normalized = (Double(roll) + .pi) * 180.0 / .pi
        let norm360 = (normalized + 360).truncatingRemainder(dividingBy: 360)
        rawAngleDegrees = norm360

        // --- Step 2: Shortest-arc adaptive low-pass filter ---
        // Works even when the angle wraps around 0°/360° (no 180° swing).
        // The bigger the head movement, the faster we converge.
        let diff: Double
        if !hasSmoothedValue {
            smoothedAngle = norm360
            hasSmoothedValue = true
            diff = 0
        } else {
            var d = norm360 - smoothedAngle
            if d > 180 { d -= 360 }
            if d < -180 { d += 360 }
            diff = d
        }

        // Adaptive alpha: linear from base (steady) up to max (fast movement)
        let movement = abs(diff) / 180.0  // 0 = still, 1 = huge move
        let alpha = filterAlphaBase + movement * (filterAlphaMax - filterAlphaBase)
        smoothedAngle = (smoothedAngle + diff * alpha + 360).truncatingRemainder(dividingBy: 360)

        // --- Step 3: Apply calibration offset for display + mapping ---
        let adjusted = (smoothedAngle - calibrationOffsetDegrees + 360).truncatingRemainder(dividingBy: 360)
        smoothedAngleDegrees = adjusted

        // --- Step 4: Hysteresis mapping ---
        let newOrientation = mapWithHysteresis(angleDeg: adjusted, current: currentOrientation)

        // --- Step 5: Apply if changed ---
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
