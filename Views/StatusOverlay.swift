import SwiftUI

/// Semi-transparent overlay showing tracking status and controls.
///
/// Designed to be subtle — it should complement the Aurora scene,
/// not dominate it. Uses ultra-thin material backgrounds for
/// a glass-like appearance on the dark aurora backdrop.
struct StatusOverlay: View {

    @EnvironmentObject var faceTracker: FaceTracker
    @EnvironmentObject var orientationManager: OrientationManager

    @State private var showInfo: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            // MARK: - Top Bar
            topBar
                .padding(.horizontal)
                .padding(.top, 8)

            Spacer()

            // MARK: - Bottom Status
            bottomBar
        }
        .sheet(isPresented: $showInfo) {
            infoSheet
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack(spacing: 16) {
            // App title
            HStack(spacing: 8) {
                Image(systemName: "sparkle.magnifyingglass")
                    .font(.caption)
                    .foregroundStyle(.purple)
                Text("AURORA")
                    .font(.system(size: 16, weight: .light, design: .monospaced))
                    .tracking(6)
                    .foregroundColor(.white.opacity(0.8))
            }

            Spacer()

            // Lock status indicator (read-only — toggle is in top bar)
            HStack(spacing: 4) {
                Image(systemName: orientationManager.isLockEnabled
                    ? "lock.fill"
                    : "lock.slash.fill")
                    .font(.caption2)
                    .foregroundColor(orientationManager.isLockEnabled ? .purple : .secondary)
                Text(orientationManager.isLockEnabled ? "LOCKED" : "OFF")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundColor(orientationManager.isLockEnabled ? .purple : .secondary)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(.ultraThinMaterial, in: Capsule())

            // Info button
            Button {
                showInfo = true
            } label: {
                Image(systemName: "info.circle")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.5))
            }
        }
    }

    // MARK: - Bottom Bar

    private var bottomBar: some View {
        HStack(spacing: 12) {
            // Face detection status
            StatusBadge(
                icon: faceTracker.isFaceDetected ? "faceid" : "face.smiling",
                label: faceTracker.isFaceDetected ? "Face Tracked" : "No Face",
                isActive: faceTracker.isFaceDetected,
                color: orientationManager.isLockEnabled ? .purple : .secondary
            )

            Spacer()

            // Angle indicator + calibration button
            HStack(spacing: 4) {
                Image(systemName: "arrow.trianglehead.clockwise.rotate.90")
                    .font(.caption2)
                Text(String(format: "%.0f°", orientationManager.smoothedAngleDegrees))
                    .font(.system(.caption, design: .monospaced))
                    .monospacedDigit()
            }
            .foregroundColor(.white.opacity(0.6))

            // Calibration: hold head in neutral position, tap to set as 0°
            Button {
                orientationManager.calibrateToCurrentPosition()
            } label: {
                Label("校准", systemImage: "scope")
                    .font(.system(size: 10, design: .monospaced))
                    .labelStyle(.iconOnly)
            }
            .buttonStyle(.plain)
            .foregroundColor(orientationManager.calibrationOffsetDegrees == 0 ? .white.opacity(0.35) : .purple)
            .help("按住当前头位校准为 0°")

            Spacer()

            // Locked orientation
            HStack(spacing: 4) {
                Image(systemName: orientationIcon(for: orientationManager.targetOrientation))
                    .font(.caption2)
                Text(orientationLabel(for: orientationManager.targetOrientation))
                    .font(.system(.caption, design: .monospaced))
                    .fontWeight(orientationManager.isLockEnabled ? .medium : .light)
            }
            .foregroundColor(orientationManager.isLockEnabled ? .purple : .white.opacity(0.4))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial.opacity(0.7))
    }

    // MARK: - Info Sheet

    private var infoSheet: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "sparkle.magnifyingglass")
                    .font(.system(size: 48))
                    .foregroundStyle(.purple)
                    .padding(.top, 32)

                Text("Aurora")
                    .font(.title)
                    .fontWeight(.light)
                    .tracking(4)

                Text("Face-Controlled Screen Orientation")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Divider()

                VStack(alignment: .leading, spacing: 16) {
                    InfoRow(
                        icon: "faceid",
                        title: "Face Tracking",
                        description: "Uses the TrueDepth camera to detect your head orientation. Screen rotation follows your face, not gravity."
                    )
                    InfoRow(
                        icon: "lock.fill",
                        title: "Orientation Lock",
                        description: "When enabled, the screen stays aligned with your head. Lie on your side — the display rotates to stay upright relative to you."
                    )
                    InfoRow(
                        icon: "eye.slash",
                        title: "Privacy First",
                        description: "All face data is processed on-device. No images or data ever leave your iPhone. No network connection required."
                    )
                    InfoRow(
                        icon: "bolt.slash.fill",
                        title: "Battery Note",
                        description: "The TrueDepth camera uses infrared, so it works in the dark. Close the app when not needed to save power."
                    )
                }
                .padding(.horizontal, 24)

                Spacer()
            }
            .background(Color(red: 0.05, green: 0.05, blue: 0.12))
            .foregroundColor(.white)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showInfo = false }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Helpers

    private func orientationIcon(for orientation: UIDeviceOrientation) -> String {
        switch orientation {
        case .portrait:              return "rectangle.portrait"
        case .landscapeLeft:         return "rectangle.landscape.rotate.clockwise"
        case .landscapeRight:        return "rectangle.landscape.rotate.counterclockwise"
        case .portraitUpsideDown:    return "rectangle.portrait.rotate.clockwise"
        default:                     return "rectangle"
        }
    }

    private func orientationLabel(for orientation: UIDeviceOrientation) -> String {
        switch orientation {
        case .portrait:              return "Portrait"
        case .landscapeLeft:         return "Landscape L"
        case .landscapeRight:        return "Landscape R"
        case .portraitUpsideDown:    return "Upside Down"
        default:                     return "Unknown"
        }
    }
}

// MARK: - Subviews

/// Small badge showing a status with icon and label
struct StatusBadge: View {
    var icon: String
    var label: String
    var isActive: Bool
    var color: Color = .purple

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(isActive ? color : Color.secondary)
                .frame(width: 6, height: 6)
            Image(systemName: icon)
                .font(.caption2)
            Text(label)
                .font(.system(.caption, design: .monospaced))
        }
        .foregroundColor(isActive ? color : .secondary.opacity(0.6))
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.ultraThinMaterial, in: Capsule())
    }
}

/// Info row for the about sheet
struct InfoRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.purple)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.medium)
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    let ft = FaceTracker()
    ft.faceRoll = 0.3
    ft.isFaceDetected = true
    let om = OrientationManager(faceTracker: ft)
    om.targetOrientation = .landscapeLeft
    om.isLockEnabled = true

    return ZStack {
        Color(red: 0.035, green: 0.035, blue: 0.09).ignoresSafeArea()
        StatusOverlay()
            .environmentObject(ft)
            .environmentObject(om)
    }
    .preferredColorScheme(.dark)
}
