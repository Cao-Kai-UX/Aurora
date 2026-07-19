import SwiftUI

// MARK: - The Un-Turnable Gallery
//
/// A gallery of 3D images that **always** show you their side/back.
/// Using ARKit face yaw tracking, each image rotates away from you
/// faster than you can turn to see its face.
///
/// "You know that feeling when you try to look at a photo
///  and it just… won't let you? That's this."

struct GalleryView: View {
    @EnvironmentObject var faceTracker: FaceTracker

    let items: [GalleryItem] = [
        GalleryItem(
            emoji: "🐱",
            title: "The Cat",
            subtitle: "She's just shy, okay?",
            color: .orange
        ),
        GalleryItem(
            emoji: "📸",
            title: "The Celebrity",
            subtitle: "No comments! No photos!",
            color: .purple
        ),
        GalleryItem(
            emoji: "🗿",
            title: "The Statue",
            subtitle: "Ancient Greek problem: Socrates avoids eye contact",
            color: .cyan
        ),
        GalleryItem(
            emoji: "🪞",
            title: "Selfie Mirror",
            subtitle: "Even the mirror won't look at you",
            color: .pink
        ),
    ]

    @State private var selectedIndex: Int = 0
    @State private var showInfo: Bool = false

    var body: some View {
        ZStack {
            // Background
            Color(red: 0.02, green: 0.02, blue: 0.07)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Title bar
                HStack {
                    Text("GALLERY")
                        .font(.system(size: 14, weight: .light, design: .monospaced))
                        .tracking(8)
                        .foregroundColor(.white.opacity(0.5))

                    Spacer()

                    Text("turn away • turn away")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(.white.opacity(0.2))
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)

                Spacer()

                // Active gallery item
                TabView(selection: $selectedIndex) {
                    ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                        UnTurnableCard(
                            item: item,
                            yaw: faceTracker.isFaceDetected
                                ? faceTracker.smoothYaw
                                : 0,
                            isDetected: faceTracker.isFaceDetected
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .frame(height: 420)

                Spacer()

                // Bottom status
                HStack(spacing: 8) {
                    Circle()
                        .fill(faceTracker.isFaceDetected ? Color.red : Color.gray)
                        .frame(width: 6, height: 6)
                    Text(faceTracker.isFaceDetected
                         ? "📡 Tracking — move your head, they move too"
                         : "😴 No face detected — they're resting")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(.white.opacity(0.4))
                }
                .padding(.bottom, 24)
            }

            // Overlay hint on first launch
            if !UserDefaults.standard.bool(forKey: "gallery_hint_seen") {
                VStack {
                    Text("👆 Swipe to see more\n😤 They all hate you")
                        .font(.system(.body, design: .monospaced))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white.opacity(0.6))
                        .padding(24)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                }
                .transition(.opacity)
                .onTapGesture {
                    UserDefaults.standard.set(true, forKey: "gallery_hint_seen")
                    withAnimation { showInfo = false }
                }
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                        withAnimation { showInfo = false }
                        UserDefaults.standard.set(true, forKey: "gallery_hint_seen")
                    }
                }
            }
        }
    }
}

// MARK: - Single Un-Turnable Card

struct UnTurnableCard: View {
    let item: GalleryItem
    let yaw: Float
    let isDetected: Bool

    var body: some View {
        VStack(spacing: 24) {
            // 3D un-turnable emoji
            // rotation3DEffect maps face yaw → image rotation
            // When face turns left, image turns right (and vice versa)
            // The result: you ALWAYS see its side
            Text(item.emoji)
                .font(.system(size: 120))
                .rotation3DEffect(
                    .degrees(isDetected ? -(Double(yaw) * 180 / .pi) * 1.8 : 0),
                    axis: (x: 0, y: 1, z: 0),
                    anchor: .center,
                    anchorZ: 0,
                    perspective: 0.3
                )
                .shadow(color: item.color.opacity(0.3), radius: 40, x: 0, y: 0)
                .animation(.interactiveSpring(response: 0.2, dampingFraction: 0.7), value: yaw)

            // Label
            Text(item.title)
                .font(.system(size: 28, weight: .bold, design: .serif))
                .foregroundColor(.white)

            Text(item.subtitle)
                .font(.system(size: 14, design: .monospaced))
                .foregroundColor(.white.opacity(0.4))

            // Tag
            if !isDetected {
                Text("💤 sleeping")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(.white.opacity(0.2))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(.ultraThinMaterial, in: Capsule())
            } else {
                Text("👀 avoiding you")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(item.color.opacity(0.6))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(item.color.opacity(0.1), in: Capsule())
            }
        }
        .frame(maxWidth: 300)
        .padding(32)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial.opacity(0.4))
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(item.color.opacity(0.15), lineWidth: 1)
                )
        )
    }
}

// MARK: - Model

struct GalleryItem {
    let emoji: String
    let title: String
    let subtitle: String
    let color: Color
}

// MARK: - Preview

#Preview {
    GalleryView()
        .environmentObject(FaceTracker())
        .preferredColorScheme(.dark)
}
