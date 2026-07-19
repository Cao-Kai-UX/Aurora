import SwiftUI

// MARK: - Particle Types

/// A single star in the background field
struct Star: Identifiable {
    let id = UUID()
    let x: Double
    let y: Double
    let size: Double
    let twinkleSpeed: Double
    let twinklePhase: Double
    let brightness: Double
}

/// A floating firefly-like particle
struct Firefly {
    let id = UUID()
    let initialX: Double
    let initialY: Double
    let speed: Double
    let swayAmount: Double
    let swaySpeed: Double
    let phase: Double
    let size: Double
    let hue: Double // 0.0 - 1.0, varies between purple/teal/gold
}

/// A segment of an aurora curtain
struct AuroralSegment {
    let x: Double
    let width: Double
    let hue: Double
    let opacity: Double
}

// MARK: - Aurora View

/// Full-screen particle aurora scene that responds to face orientation.
///
/// The scene creates a mesmerising "window into another world" effect:
/// - Deep space background with twinkling stars
/// - Flowing aurora curtains (animated gradient ribbons)
/// - Floating firefly particles that drift like in zero gravity
/// - Subtle parallax that follows the user's head tilt
///
/// Performance: runs at 30fps using TimelineView + Canvas with Metal backing.
/// Pre-computed star positions + time-based particle math means no per-frame state.
struct AuroraView: View {

    @EnvironmentObject var faceTracker: FaceTracker

    // MARK: - Pre-computed State

    @State private var stars: [Star] = []
    @State private var fireflies: [Firefly] = []

    // Random offsets for aurora curtain movement
    @State private var auroraSeed1: Double = .random(in: 0...100)
    @State private var auroraSeed2: Double = .random(in: 0...100)
    @State private var auroraSeed3: Double = .random(in: 0...100)

    private let starCount = 150
    private let fireflyCount = 80

    // MARK: - Body

    var body: some View {
        ZStack {
            TimelineView(.animation(minimumInterval: 1/30)) { timeline in
                GeometryReader { geometry in
                    let time = timeline.date.timeIntervalSinceReferenceDate
                    let size = geometry.size
                    let rollOffset = parallaxOffset(for: faceTracker.faceRoll, maxShift: 20)

                    Canvas { context, canvasSize in
                        // 1. Deep space background
                        context.fill(
                            Path(CGRect(origin: .zero, size: canvasSize)),
                            with: .color(Color(red: 0.035, green: 0.035, blue: 0.09))
                        )

                        // 2. Aurora curtains
                        drawAuroraCurtains(in: &context, size: canvasSize, time: time, rollOffset: rollOffset)

                        // 3. Stars
                        drawStars(in: &context, size: canvasSize, time: time)

                        // 4. Firefly particles
                        drawFireflies(in: &context, size: canvasSize, time: time, rollOffset: rollOffset)
                    }
                    .drawingGroup() // Metal-accelerated
                }
            }
            .ignoresSafeArea()

            // Status overlay on top
            StatusOverlay()
        }
        .ignoresSafeArea()
        .onAppear {
            generateStars()
            generateFireflies()
        }
    }

    // MARK: - Generation

    private func generateStars() {
        stars = (0..<starCount).map { _ in
            Star(
                x: .random(in: 0...1),
                y: .random(in: 0...1),
                size: .random(in: 0.5...2.5),
                twinkleSpeed: .random(in: 0.3...2.0),
                twinklePhase: .random(in: 0...(.pi * 2)),
                brightness: .random(in: 0.3...1.0)
            )
        }
    }

    private func generateFireflies() {
        fireflies = (0..<fireflyCount).map { i in
            Firefly(
                initialX: .random(in: 0.05...0.95),
                initialY: .random(in: 0.2...1.0),
                speed: .random(in: 0.02...0.06),
                swayAmount: .random(in: 10...30),
                swaySpeed: .random(in: 0.3...1.2),
                phase: .random(in: 0...(.pi * 2)),
                size: .random(in: 1.5...4.0),
                hue: [0.72, 0.55, 0.60, 0.50, 0.12][i % 5]
            // Purple, teal, mauve, indigo, gold
            )
        }
    }

    // MARK: - Parallax Offset

    private func parallaxOffset(for roll: Float, maxShift: CGFloat) -> CGFloat {
        // Normalize roll [-π, π] to [-1, 1] and scale to maxShift
        let normalized = Double(roll) / .pi
        return CGFloat(normalized) * maxShift
    }

    // MARK: - Drawing: Aurora Curtains

    private func drawAuroraCurtains(
        in context: inout GraphicsContext,
        size: CGSize,
        time: TimeInterval,
        rollOffset: CGFloat
    ) {
        // Explicit type annotation helps the Swift compiler
        let curtainColors: [[Color]] = [
            [Color(red: 0.25, green: 0.05, blue: 0.5).opacity(0.3),
             Color(red: 0.1, green: 0.3, blue: 0.5).opacity(0.15),
             Color.clear],
            [Color(red: 0.15, green: 0.0, blue: 0.45).opacity(0.25),
             Color(red: 0.3, green: 0.1, blue: 0.5).opacity(0.2),
             Color.clear],
            [Color(red: 0.05, green: 0.2, blue: 0.4).opacity(0.2),
             Color(red: 0.4, green: 0.15, blue: 0.6).opacity(0.15),
             Color.clear],
            [Color(red: 0.5, green: 0.3, blue: 0.1).opacity(0.1),
             Color(red: 0.2, green: 0.05, blue: 0.4).opacity(0.15),
             Color.clear],
        ]

        let curtainSpeeds: [Double] = [0.06, 0.04, 0.08, 0.03]
        let curtainScales: [Double] = [1.0, 1.3, 0.8, 1.5]
        let seeds: [Double] = [auroraSeed1, auroraSeed2, auroraSeed3, auroraSeed1 + 50]

        for (index, colors) in curtainColors.enumerated() {
            let speed = curtainSpeeds[index]
            let scale = curtainScales[index]
            let t = time * speed + seeds[index]

            let w = size.width * 1.5 * scale
            let h = size.height * 0.6 * scale

            let xOff = sin(t) * w * 0.15 + rollOffset * 0.3
            let yOff = cos(t * 0.7 + 1.2) * h * 0.1 + size.height * 0.15

            let rect = CGRect(
                x: -w * 0.25 + xOff,
                y: -h * 0.3 + yOff,
                width: w * 1.5,
                height: h * 1.5
            )

            let path = Path(roundedRect: rect, cornerRadius: h * 0.5)
            let gradient = Gradient(colors: colors)
            let start = CGPoint(x: rect.minX, y: rect.minY)
            let end = CGPoint(x: rect.maxX, y: rect.maxY)

            // drawLayer creates a temporary drawing context with its own filter stack
            context.drawLayer { layer in
                layer.addFilter(.blur(radius: 40 + sin(t * 0.5) * 10))
                layer.fill(path, with: .linearGradient(gradient, startPoint: start, endPoint: end))
            }
        }
    }

    // MARK: - Drawing: Stars

    private func drawStars(in context: inout GraphicsContext, size: CGSize, time: TimeInterval) {
        for star in stars {
            let twinkle = sin(time * star.twinkleSpeed + star.twinklePhase) * 0.5 + 0.5
            let alpha = star.brightness * (0.3 + twinkle * 0.7)

            let x = star.x * size.width
            let y = star.y * size.height

            let rect = CGRect(x: x - star.size / 2, y: y - star.size / 2,
                              width: star.size, height: star.size)

            context.fill(
                Path(ellipseIn: rect),
                with: .color(.white.opacity(alpha))
            )
        }
    }

    // MARK: - Drawing: Fireflies

    private func drawFireflies(
        in context: inout GraphicsContext,
        size: CGSize,
        time: TimeInterval,
        rollOffset: CGFloat
    ) {
        for fly in fireflies {
            // Position is a function of time → no mutable state needed
            let driftX = sin(time * fly.swaySpeed + fly.phase) * fly.swayAmount
            let driftY = sin(time * fly.swaySpeed * 0.6 + fly.phase * 1.3) * fly.swayAmount * 0.3

            // Vertical drift (fireflies float upward)
            let verticalProgress = fmod(time * fly.speed * 60 + fly.initialY * 100, 100) / 100
            let yPos = (1.0 - verticalProgress) * size.height * 0.95 + size.height * 0.05 * verticalProgress

            let xBase = fly.initialX * size.width + driftX + rollOffset * 0.5
            let yBase = yPos + driftY

            // Wrapped horizontal movement
            let xPos = ((xBase + size.width * 2).truncatingRemainder(dividingBy: size.width * 3)) - size.width

            let pulse = sin(time * 1.5 + fly.phase) * 0.3 + 0.7
            let alpha = 0.15 + pulse * 0.6

            let glowSize = fly.size * (0.8 + pulse * 0.4)
            let rect = CGRect(x: xPos - glowSize / 2, y: yBase - glowSize / 2,
                              width: glowSize, height: glowSize)

            let color = Color(
                hue: fly.hue,
                saturation: 0.7 + pulse * 0.3,
                brightness: 0.7 + pulse * 0.3
            ).opacity(alpha)

            // Glow effect: draw a larger blurred circle underneath
            let glowRect = CGRect(x: xPos - glowSize, y: yBase - glowSize,
                                  width: glowSize * 2, height: glowSize * 2)
            context.drawLayer { layer in
                layer.addFilter(.blur(radius: 4 + pulse * 4))
                layer.fill(Path(ellipseIn: glowRect), with: .color(color.opacity(alpha * 0.3)))
            }

            context.fill(Path(ellipseIn: rect), with: .color(color))
        }
    }
}

// MARK: - Preview

#Preview {
    AuroraView()
        .environmentObject(FaceTracker())
        .preferredColorScheme(.dark)
}
