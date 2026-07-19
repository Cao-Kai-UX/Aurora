import SwiftUI

// MARK: - Face Pilot
//
/// A retro 1990s flight simulator cockpit.
/// The "attitude indicator" follows your face roll.
/// Warning lights go off when you tilt too far.
/// Sound effects: in your head, mostly.
///
/// "Welcome aboard, Pilot. Your face is now in command."

struct FacePilotView: View {
    @EnvironmentObject var faceTracker: FaceTracker
    @EnvironmentObject var orientationManager: OrientationManager

    @State private var warningFlash: Bool = false
    @State private var showPreflight: Bool = true

    // Cockpit chatter lines
    private let chatter: [String] = [
        "Roger that, face is locked.",
        "Tower: you are cleared to tilt.",
        "Trim set. Gravity disengaged.",
        "Altitude: your forehead.",
        "Radar shows… another face. Ignore.",
        "Autopilot: off. Face-pilot: on.",
        "Warning: coffee not allowed in cockpit.",
    ]
    @State private var currentChatter: String = ""

    var body: some View {
        ZStack {
            // CRT screen background
            Color(red: 0.02, green: 0.04, blue: 0.01)
                .ignoresSafeArea()

            // Scanline overlay
            ScanlinesView()
                .opacity(0.06)

            VStack(spacing: 0) {
                // HUD Top Bar
                hudTopBar
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                Spacer()

                // Attitude Indicator
                AttitudeIndicator(roll: faceTracker.faceRoll)
                    .frame(width: 220, height: 220)

                Spacer()

                // Instrument panel
                instrumentsPanel
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)

                // Warning strip
                warningStrip
                    .padding(.horizontal, 16)
                    .padding(.bottom, 4)

                // Chat log
                HStack {
                    Text("📡 COM: \(currentChatter)")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundColor(.green.opacity(0.5))
                        .lineLimit(1)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
        }
        .onAppear {
            pickChatter()
            Timer.scheduledTimer(withTimeInterval: 4, repeats: true) { _ in
                pickChatter()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                withAnimation { showPreflight = false }
            }
        }
        .overlay {
            if showPreflight {
                preflightOverlay
            }
        }
        .onChange(of: orientationManager.targetOrientation) { _ in
            // Flash warnings on orientation change
            withAnimation(.easeInOut(duration: 0.1).repeatCount(3)) {
                warningFlash = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                warningFlash = false
            }
        }
    }

    // MARK: - Preflight

    private var preflightOverlay: some View {
        ZStack {
            Color.black.opacity(0.95).ignoresSafeArea()

            VStack(spacing: 20) {
                Text("✈️ FACE PILOT")
                    .font(.system(size: 32, weight: .thin, design: .monospaced))
                    .tracking(10)
                    .foregroundColor(.green)

                Text("SYSTEM INITIALIZATION")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(.green.opacity(0.5))

                VStack(alignment: .leading, spacing: 8) {
                    CheckRow("Face Radar", status: faceTracker.isSupported ? "ONLINE" : "UNAVAILABLE", ok: faceTracker.isSupported)
                    CheckRow("Gravity Override", status: "ENGAGED", ok: true)
                    CheckRow("Trim Control", status: faceTracker.isFaceDetected ? "LOCKED" : "AWAITING FACE", ok: faceTracker.isFaceDetected)
                    CheckRow("Instruments", status: "RESPONDING", ok: true)
                }
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(.green)
                .padding(24)
                .background(Color.green.opacity(0.05), in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(.green.opacity(0.2), lineWidth: 1))

                Text("TAP TO BEGIN")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(.green.opacity(0.4))
                    .blinking()

                ProgressView()
                    .tint(.green)
            }
        }
        .onTapGesture {
            withAnimation { showPreflight = false }
        }
    }

    // MARK: - HUD Top

    private var hudTopBar: some View {
        HStack {
            Label("F-PILOT", systemImage: "airplane.circle")
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(.green)

            Spacer()

            HStack(spacing: 12) {
                HStack(spacing: 4) {
                    Circle().fill(faceTracker.isFaceDetected ? Color.green : Color.red).frame(width: 5, height: 5)
                    Text(faceTracker.isFaceDetected ? "FACE LOCK" : "NO FACE")
                        .font(.system(size: 9, design: .monospaced))
                }
                Text("ALT: 0ft")
                    .font(.system(size: 9, design: .monospaced))
            }
            .foregroundColor(.green.opacity(0.7))
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.green.opacity(0.05))
        .overlay(Rectangle().frame(height: 1).foregroundColor(.green.opacity(0.15)), alignment: .bottom)
    }

    // MARK: - Instruments

    private var instrumentsPanel: some View {
        HStack(spacing: 16) {
            instrumentBox("HDG", String(format: "%.0f°", (Double(faceTracker.faceYaw) * 180 / .pi).truncatingRemainder(dividingBy: 360)))
            instrumentBox("SPD", "\(Int.random(in: 60...120))")
            instrumentBox("ALT", "\(Int.random(in: 3000...4000))")
            instrumentBox("PITCH", String(format: "%.0f°", Double(faceTracker.faceRoll) * 180 / .pi))
        }
    }

    private func instrumentBox(_ label: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: 8, design: .monospaced))
                .foregroundColor(.green.opacity(0.5))
            Text(value)
                .font(.system(size: 16, weight: .medium, design: .monospaced))
                .foregroundColor(.green)
        }
        .frame(maxWidth: .infinity)
        .padding(8)
        .background(Color.green.opacity(0.05))
        .overlay(RoundedRectangle(cornerRadius: 4).stroke(.green.opacity(0.15), lineWidth: 1))
    }

    // MARK: - Warning Strip

    private var warningStrip: some View {
        HStack {
            // Fake warning lights
            WarningLight(label: "STALL",   active: warningFlash, color: .red)
            WarningLight(label: "FIRE",    active: warningFlash, color: .orange)
            WarningLight(label: "FUEL",    active: false,        color: .yellow)
            WarningLight(label: "OXYGEN",  active: false,        color: .green)

            Spacer()

            Text("✈️ FACE PILOT v1.0 — DO NOT USE WHILE DRIVING")
                .font(.system(size: 8, design: .monospaced))
                .foregroundColor(.green.opacity(0.3))
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
        .background(Color.green.opacity(0.03))
        .overlay(Rectangle().frame(height: 1).foregroundColor(.green.opacity(0.1)), alignment: .top)
    }

    private func pickChatter() {
        currentChatter = chatter.randomElement() ?? "Radio silence."
    }
}

// MARK: - Attitude Indicator

struct AttitudeIndicator: View {
    let roll: Float

    var body: some View {
        ZStack {
            // Outer ring
            Circle()
                .stroke(Color.green.opacity(0.3), lineWidth: 2)

            // Artificial horizon
            Circle()
                .trim(from: 0, to: 0.5)
                .fill(Color.green.opacity(0.08))
                .rotationEffect(.degrees(Double(roll) * 180 / .pi))

            // Horizon line
            Rectangle()
                .fill(Color.green.opacity(0.5))
                .frame(height: 1)
                .rotationEffect(.degrees(Double(roll) * 180 / .pi))

            // Center indicator (airplane silhouette)
            Image(systemName: "airplane")
                .font(.system(size: 24))
                .foregroundColor(.green)
                .rotationEffect(.degrees(Double(roll) * 180 / .pi))
                .shadow(color: .green.opacity(0.5), radius: 8)

            // Crosshair
            VStack(spacing: 0) {
                Rectangle().fill(.green.opacity(0.2)).frame(width: 1, height: 10)
                Spacer()
                Rectangle().fill(.green.opacity(0.2)).frame(width: 1, height: 10)
            }
            .frame(height: 60)
            HStack(spacing: 0) {
                Rectangle().fill(.green.opacity(0.2)).frame(width: 10, height: 1)
                Spacer()
                Rectangle().fill(.green.opacity(0.2)).frame(width: 10, height: 1)
            }
            .frame(width: 60)

            // Degree marks
            ForEach(0..<36) { i in
                Rectangle()
                    .fill(.green.opacity(i % 3 == 0 ? 0.4 : 0.15))
                    .frame(width: i % 3 == 0 ? 2 : 1, height: 6)
                    .offset(y: -100)
                    .rotationEffect(.degrees(Double(i) * 10))
            }
        }
    }
}

// MARK: - Sub-views

struct WarningLight: View {
    let label: String
    let active: Bool
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Circle()
                .fill(active ? color : color.opacity(0.15))
                .frame(width: 10, height: 10)
                .overlay(Circle().stroke(color.opacity(0.3), lineWidth: 0.5))
            Text(label)
                .font(.system(size: 7, design: .monospaced))
                .foregroundColor(active ? color : color.opacity(0.2))
        }
        .padding(.horizontal, 4)
    }
}

struct CheckRow: View {
    let label: String
    let status: String
    let ok: Bool

    init(_ label: String, status: String, ok: Bool) {
        self.label = label
        self.status = status
        self.ok = ok
    }

    var body: some View {
        HStack {
            Text(ok ? "[✓]" : "[✗]")
                .foregroundColor(ok ? .green : .red)
            Text(label)
            Spacer()
            Text(status)
                .foregroundColor(ok ? .green.opacity(0.7) : .red.opacity(0.7))
        }
    }
}

// MARK: - Scanline Effect

struct ScanlinesView: View {
    var body: some View {
        GeometryReader { geo in
            Path { path in
                let h = geo.size.height
                for y in stride(from: 0, through: h, by: 3) {
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: geo.size.width, y: y))
                }
            }
            .stroke(Color.black, lineWidth: 1)
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Blinking modifier

extension View {
    func blinking() -> some View {
        modifier(BlinkModifier())
    }
}

struct BlinkModifier: ViewModifier {
    @State private var visible = true
    func body(content: Content) -> some View {
        content
            .opacity(visible ? 1 : 0)
            .onAppear {
                withAnimation(.easeInOut(duration: 1).repeatForever()) {
                    visible.toggle()
                }
            }
    }
}

// MARK: - Preview

#Preview {
    FacePilotView()
        .environmentObject(FaceTracker())
        .environmentObject(OrientationManager(faceTracker: FaceTracker()))
        .preferredColorScheme(.dark)
}
