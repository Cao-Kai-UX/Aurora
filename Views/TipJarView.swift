import SwiftUI

// MARK: - Tip Jar
//
/// Support the development of… this absurd thing you just installed.
///
/// Donations help cover the $99/year Apple Developer fee
/// and the emotional cost of explaining this app to friends.
///
/// "Buy the developer a coffee. Or a therapist. Your call."

struct TipJarView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.04, green: 0.04, blue: 0.08)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Emotional support section
                    VStack(spacing: 16) {
                        Image(systemName: "heart.circle.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(.purple)

                        Text("Support the Madness")
                            .font(.system(size: 22, weight: .bold, design: .serif))
                            .foregroundColor(.white)

                        Text("This app was built on a Windows PC\nusing GitHub Actions and blind faith.\nEvery dollar helps justify the $99\nyear fee to my bank account.")
                            .font(.system(size: 13, design: .monospaced))
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white.opacity(0.5))
                            .lineSpacing(6)
                    }
                    .padding(.top, 32)
                    .padding(.bottom, 32)

                    // Tip options
                    VStack(spacing: 12) {
                        TipButton(emoji: "☕️", title: "Coffee", subtitle: "Keep the dev awake", price: "$1.99")
                        TipButton(emoji: "🍜", title: "Ramen", subtitle: "Fuel the late-night coding", price: "$4.99")
                        TipButton(emoji: "🍕", title: "Pizza", subtitle: "Now we're talking", price: "$9.99")
                        TipButton(emoji: "🏛️", title: "Lobbyist", subtitle: "Influence head government policy", price: "$19.99")
                    }
                    .padding(.horizontal, 24)

                    Spacer()

                    // Footer
                    VStack(spacing: 4) {
                        Text("💀 Apple takes 30%. Just so you know.")
                            .font(.system(size: 9, design: .monospaced))
                            .foregroundColor(.white.opacity(0.2))

                        Text("No tipping? That's okay. The cat in the gallery\njudges you silently anyway.")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(.white.opacity(0.15))
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                    }
                    .padding(.bottom, 24)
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
}

// MARK: - Tip Button

struct TipButton: View {
    let emoji: String
    let title: String
    let subtitle: String
    let price: String

    @State private var pressed = false

    var body: some View {
        Button {
            // In a real app this would use StoreKit.
            // For now: fun haptic + alert
            pressed = true
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                pressed = false
            }
        } label: {
            HStack(spacing: 16) {
                Text(emoji)
                    .font(.title)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium, design: .serif))
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(.white.opacity(0.4))
                }

                Spacer()

                Text(price)
                    .font(.system(size: 16, weight: .bold, design: .monospaced))
                    .foregroundColor(.purple)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.white.opacity(0.04))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(.white.opacity(pressed ? 0.2 : 0.06), lineWidth: 1)
                    )
            )
        }
        .scaleEffect(pressed ? 0.97 : 1)
        .animation(.spring(response: 0.2), value: pressed)
    }
}

// MARK: - Preview

#Preview {
    TipJarView()
        .preferredColorScheme(.dark)
}
