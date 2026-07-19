import SwiftUI

// MARK: - Settings / Apple Pressure Page
//
/// Two goals:
/// 1. Let users send feedback to Apple demanding a global face-orientation API
/// 2. Show a "signature count" to build social proof
///
/// THE ASK:
/// iOS doesn't let apps control system orientation.
/// But if enough people ask Apple… maybe someday.
/// Let's be the squeaky wheel.

struct SettingsView: View {
    @EnvironmentObject var feedbackStore: FeedbackStore
    @Environment(\.dismiss) var dismiss

    @State private var showCopied: Bool = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.04, green: 0.04, blue: 0.08)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 32) {
                        // Header
                        headerSection

                        // Petition
                        petitionSection

                        // More info
                        infoSection

                        // Credits
                        creditsSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.purple)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "building.columns")
                .font(.system(size: 40))
                .foregroundStyle(.purple)

            Text("FACE THE SYSTEM")
                .font(.system(size: 18, weight: .bold, design: .monospaced))
                .tracking(6)
                .foregroundColor(.white)

            Text("iOS doesn't let apps control system rotation.\nThat's a choice Apple made. Let's ask them to unmake it.")
                .font(.system(size: 12, design: .monospaced))
                .multilineTextAlignment(.center)
                .foregroundColor(.white.opacity(0.4))
                .lineSpacing(6)
        }
        .padding(.top, 8)
    }

    // MARK: - Petition

    private var petitionSection: some View {
        VStack(spacing: 16) {
            // Counter
            VStack(spacing: 4) {
                Text("\(feedbackStore.signatureCount)")
                    .font(.system(size: 56, weight: .thin, design: .monospaced))
                    .foregroundColor(.purple)

                Text("people have asked Apple\nfor a face-orientation API")
                    .font(.system(size: 11, design: .monospaced))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white.opacity(0.4))
            }
            .padding(24)
            .frame(maxWidth: .infinity)
            .background(.white.opacity(0.03))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(0.06), lineWidth: 1))

            // Send feedback button
            Button {
                feedbackStore.addSignature()
            } label: {
                HStack {
                    Image(systemName: "envelope.badge.fill")
                    Text("Send Feedback to Apple")
                    Text("📬")
                }
                .font(.system(size: 14, weight: .medium, design: .monospaced))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(.purple.opacity(0.8))
                .cornerRadius(12)
            }

            Text("Opens Apple's feedback page in Safari.\nTakes ~2 minutes. Worth it.")
                .font(.system(size: 9, design: .monospaced))
                .foregroundColor(.white.opacity(0.2))
                .multilineTextAlignment(.center)

            // Share
            Button {
                UIPasteboard.general.string = "I'm asking Apple to add a face-based orientation API to iOS. Join the petition in the Aurora app!"
                withAnimation { showCopied = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    withAnimation { showCopied = false }
                }
            } label: {
                HStack {
                    Image(systemName: "heart")
                    Text("Share the petition")
                    Image(systemName: "heart.fill")
                }
                .font(.system(size: 12, design: .monospaced))
                .foregroundColor(.white.opacity(0.5))
                .padding(12)
                .frame(maxWidth: .infinity)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(.white.opacity(0.1), lineWidth: 1))
            }

            if showCopied {
                Text("📋 Copied to clipboard!")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(.green)
                    .transition(.opacity)
            }
        }
    }

    // MARK: - Info

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("WHY THIS MATTERS")
                .font(.system(size: 10, design: .monospaced))
                .tracking(4)
                .foregroundColor(.white.opacity(0.3))

            VStack(alignment: .leading, spacing: 8) {
                InfoLine("🧠", "Current API lets apps control their OWN orientation only")
                InfoLine("🚫", "No API exists for system-wide orientation control")
                InfoLine("📱", "Android allows this via AccessibilityService")
                InfoLine("🍎", "Apple needs to hear from developers to change this")
                InfoLine("💰", "Developer account costs $99/year — free to ask for change")
            }
            .padding(16)
            .background(.white.opacity(0.03))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(.white.opacity(0.06), lineWidth: 1))
        }
    }

    // MARK: - Credits

    private var creditsSection: some View {
        VStack(spacing: 8) {
            Text("AURORA • v1.0")
                .font(.system(size: 10, design: .monospaced))
                .tracking(6)
                .foregroundColor(.white.opacity(0.15))

            Text("Built with ARKit • SwiftUI • GitHub Actions\nPowered by face. Not gravity.")
                .font(.system(size: 9, design: .monospaced))
                .multilineTextAlignment(.center)
                .foregroundColor(.white.opacity(0.1))
                .lineSpacing(4)

            Text("🍻")
                .font(.title2)
        }
        .padding(.bottom, 16)
    }
}

// MARK: - Info Line

struct InfoLine: View {
    let icon: String
    let text: String

    init(_ icon: String, _ text: String) {
        self.icon = icon
        self.text = text
    }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text(icon)
                .font(.caption)
            Text(text)
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(.white.opacity(0.5))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Preview

#Preview {
    SettingsView()
        .environmentObject(FeedbackStore())
        .preferredColorScheme(.dark)
}
