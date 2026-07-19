import SwiftUI

/// Main navigation hub — swipe between experiences.
///
/// Layout:
/// ```
/// ┌──────────────────────────────────┐
/// │ 🔘 AURORA • F.PILOT • HEAD • 📷  │  ← Top bar (persistent)
/// ├──────────────────────────────────┤
/// │                                  │
/// │   ← [Aurora] [FacePilot] →      │  ← Swipeable pages
/// │      [Head Gov] [Gallery]        │
/// │                                  │
/// ├──────────────────────────────────┤
/// │    ● ● ● ○   (page dots)         │  ← Bottom indicator
/// └──────────────────────────────────┘
/// ```
struct ContentView: View {
    @EnvironmentObject var faceTracker: FaceTracker
    @EnvironmentObject var orientationManager: OrientationManager
    @EnvironmentObject var feedbackStore: FeedbackStore
    @Environment(\.scenePhase) var scenePhase

    @State private var selectedTheme: AppTheme = .aurora
    @State private var showSettings = false
    @State private var showTipJar = false

    var body: some View {
        ZStack {
            // MARK: - Swipeable pages
            TabView(selection: $selectedTheme) {
                AuroraView()
                    .tag(AppTheme.aurora)

                FacePilotView()
                    .tag(AppTheme.facePilot)

                HeadGovView()
                    .tag(AppTheme.headGov)

                GalleryView()
                    .tag(AppTheme.gallery)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()

            // MARK: - Top bar overlay
            VStack(spacing: 0) {
                topBar
                Spacer()
                pageDots
                    .padding(.bottom, 40)
            }

            // MARK: - Camera preview (hidden layer, off by default)
            if UserDefaults.standard.bool(forKey: "camera_preview") {
                CameraPreview(session: faceTracker.session)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .opacity(0.12)
            }
        }
        .preferredColorScheme(.dark)
        .statusBar(hidden: true)
        .onAppear { faceTracker.start() }
        .onDisappear { faceTracker.stop() }
        .onChange(of: scenePhase) { phase in
            switch phase {
            case .active:
                if orientationManager.isLockEnabled { faceTracker.start() }
            case .inactive, .background:
                faceTracker.stop()
            @unknown default: break
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .environmentObject(feedbackStore)
        }
        .sheet(isPresented: $showTipJar) {
            TipJarView()
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack(spacing: 8) {
            // Theme title
            Text(selectedTheme.rawValue.uppercased())
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .tracking(4)
                .foregroundColor(.white.opacity(0.7))

            Spacer()

            // Settings / More
            Button {
                showTipJar = true
            } label: {
                Image(systemName: "heart")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.3))
            }

            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.3))
            }

            // Lock toggle
            HStack(spacing: 4) {
                Image(systemName: orientationManager.isLockEnabled
                    ? "lock.fill" : "lock.slash")
                    .font(.system(size: 9))
                    .foregroundColor(orientationManager.isLockEnabled
                        ? .purple : .white.opacity(0.2))
                Toggle(isOn: $orientationManager.isLockEnabled) {
                    Text("")
                }
                .labelsHidden()
                .tint(.purple)
                .scaleEffect(0.7)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Capsule().fill(.ultraThinMaterial.opacity(0.5)))
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    // MARK: - Page Dots

    private var pageDots: some View {
        HStack(spacing: 8) {
            ForEach(AppTheme.allCases) { theme in
                Circle()
                    .fill(theme == selectedTheme
                        ? Color.purple
                        : Color.white.opacity(0.15))
                    .frame(width: 5, height: 5)
                    .animation(.spring(response: 0.3), value: selectedTheme)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ContentView()
        .environmentObject(FaceTracker())
        .environmentObject(OrientationManager(faceTracker: FaceTracker()))
        .environmentObject(FeedbackStore())
        .preferredColorScheme(.dark)
}
