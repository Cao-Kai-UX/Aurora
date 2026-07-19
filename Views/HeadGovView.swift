import SwiftUI

// MARK: - Head Gov
//
/// "Your head is the head of state."
///
/// A parody political administration interface.
/// Your face is the President. The cabinet follows your lead.
/// Screen orientation changes become "Executive Orders."
/// Face detection loss = "constitutional crisis."

struct HeadGovView: View {
    @EnvironmentObject var faceTracker: FaceTracker
    @EnvironmentObject var orientationManager: OrientationManager

    @State private var showCabinet: Bool = false
    @State private var executiveOrder: String = ""
    @State private var showOrder: Bool = false
    @State private var approvalRating: Int = 53

    private let timer = Timer.publish(every: 3, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            // Dark government building aesthetic
            Color(red: 0.04, green: 0.04, blue: 0.06)
                .ignoresSafeArea()

            // Subtle seal watermark
            Image(systemName: "building.columns.fill")
                .font(.system(size: 300))
                .foregroundColor(.white.opacity(0.02))

            VStack(spacing: 0) {
                // Top bar
                topBar
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                Spacer()

                // "Presidential" portrait area
                presidentialPortrait

                Spacer()

                // Cabinet + stats
                cabinetPanel
                    .padding(.horizontal, 20)

                // Executive order ticker
                orderTicker
                    .padding(.bottom, 12)
            }
        }
        .onReceive(timer) { _ in
            approvalRating += Int.random(in: -3...5)
            approvalRating = min(max(approvalRating, 38), 97)
        }
        .onChange(of: orientationManager.targetOrientation) { _ in
            let orders = [
                "Executive Order: Nation now facing \(orientationLabel(orientationManager.targetOrientation))",
                "Presidential Directive: Re-orient the republic",
                "Cabinet reshuffle — \(orientationLabel(orientationManager.targetOrientation)) faction takes over",
                "Supreme Court ruling: Gravity is optional",
                "Trade agreement: \(orientationLabel(orientationManager.targetOrientation)) alliance formed",
                "Emergency broadcast: Your head has spoken",
            ]
            executiveOrder = orders.randomElement() ?? ""
            withAnimation { showOrder = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                withAnimation { showOrder = false }
            }
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("THE HEAD GOVERNMENT")
                    .font(.system(size: 12, weight: .light, design: .serif))
                    .tracking(6)
                    .foregroundColor(.white.opacity(0.6))

                Text("Office of the Face • Since 2024")
                    .font(.system(size: 8, design: .monospaced))
                    .foregroundColor(.white.opacity(0.2))
            }

            Spacer()

            // Presidential seal
            Image(systemName: "seal.fill")
                .font(.title2)
                .foregroundColor(.white.opacity(0.3))
        }
        .padding(.vertical, 8)
        .overlay(Rectangle().frame(height: 1).foregroundColor(.white.opacity(0.06)), alignment: .bottom)
    }

    // MARK: - Portrait

    private var presidentialPortrait: some View {
        VStack(spacing: 16) {
            // Head of State emoji (follows your yaw like the gallery)
            Text("🧑‍⚖️")
                .font(.system(size: 90))
                .rotation3DEffect(
                    .degrees(faceTracker.isFaceDetected
                        ? -(Double(faceTracker.faceYaw) * 180 / .pi) * 1.2 : 0),
                    axis: (x: 0, y: 1, z: 0),
                    perspective: 0.2
                )
                .animation(.interactiveSpring(response: 0.15), value: faceTracker.faceYaw)
                .padding(24)
                .background(
                    Circle()
                        .fill(.white.opacity(0.03))
                        .frame(width: 140, height: 140)
                        .overlay(Circle().stroke(.white.opacity(0.08), lineWidth: 1))
                )

            // Face detection → constitutional status
            if faceTracker.isFaceDetected {
                Text("👑 THE HEAD IS PRESENT")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(.yellow.opacity(0.7))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(.yellow.opacity(0.1), in: Capsule())
            } else {
                Text("⚖️ CONSTITUTIONAL CRISIS — No Head of State")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(.red.opacity(0.7))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(.red.opacity(0.1), in: Capsule())
            }

            // Approval rating
            HStack(spacing: 4) {
                Image(systemName: approvalRating > 50 ? "hand.thumbsup" : "hand.thumbsdown")
                    .font(.caption2)
                Text("Approval Rating: \(approvalRating)%")
                    .font(.system(size: 11, design: .monospaced))
                Text(approvalRating > 60 ? "📈" : approvalRating > 40 ? "📊" : "📉")
                    .font(.caption2)
            }
            .foregroundColor(approvalRating > 50 ? .green.opacity(0.7) : .red.opacity(0.7))
        }
    }

    // MARK: - Cabinet Panel

    private var cabinetPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("THE CABINET")
                .font(.system(size: 9, design: .monospaced))
                .tracking(4)
                .foregroundColor(.white.opacity(0.3))

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 6) {
                MinisterRow(role: "Secretary of Roll", name: String(format: "%.1f°", Double(faceTracker.faceRoll) * 180 / .pi))
                MinisterRow(role: "Secretary of Yaw", name: String(format: "%.1f°", Double(faceTracker.faceYaw) * 180 / .pi))
                MinisterRow(role: "Minister of Orientation", name: orientationLabel(orientationManager.targetOrientation))
                MinisterRow(role: "Press Secretary", name: orientationManager.isLockEnabled ? "Engaged" : "Resigned")
            }
        }
        .padding(16)
        .background(.white.opacity(0.03))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(.white.opacity(0.06), lineWidth: 1))
    }

    // MARK: - Order Ticker

    private var orderTicker: some View {
        VStack(spacing: 4) {
            Rectangle()
                .fill(.white.opacity(0.06))
                .frame(height: 1)

            if showOrder {
                Text("📜 \(executiveOrder)")
                    .font(.system(size: 10, design: .serif))
                    .foregroundColor(.yellow.opacity(0.6))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                Text("The Cabinet awaits your next move, Mr./Ms. Head.")
                    .font(.system(size: 9, design: .serif))
                    .foregroundColor(.white.opacity(0.15))
                    .padding(.vertical, 6)
            }
        }
    }

    // MARK: - Helpers

    private func orientationLabel(_ o: UIDeviceOrientation) -> String {
        switch o {
        case .portrait:              return "Portrait"
        case .landscapeLeft:         return "Landscape Left"
        case .landscapeRight:        return "Landscape Right"
        case .portraitUpsideDown:    return "Upside Down"
        default:                     return "Undecided"
        }
    }
}

// MARK: - Minister Row

struct MinisterRow: View {
    let role: String
    let name: String

    var body: some View {
        HStack {
            Text(role)
                .font(.system(size: 9, design: .monospaced))
                .foregroundColor(.white.opacity(0.4))
            Spacer()
            Text(name)
                .font(.system(size: 9, weight: .medium, design: .monospaced))
                .foregroundColor(.white.opacity(0.8))
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .background(.white.opacity(0.03))
    }
}

// MARK: - Preview

#Preview {
    HeadGovView()
        .environmentObject(FaceTracker())
        .environmentObject(OrientationManager(faceTracker: FaceTracker()))
        .preferredColorScheme(.dark)
}
