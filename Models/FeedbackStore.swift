import Foundation
import UIKit

/// Simple persistence for the "Apple feedback counter".
///
/// Stores how many people have "sent feedback to Apple" through the app.
/// In reality this just tracks taps on the feedback button + opens Safari;
/// the count is stored locally and purely for motivational/novelty purposes.
class FeedbackStore: ObservableObject {
    @Published var signatureCount: Int {
        didSet { UserDefaults.standard.set(signatureCount, forKey: key) }
    }

    private let key = "aurora_feedback_sigs"

    init() {
        self.signatureCount = UserDefaults.standard.integer(forKey: key)
        if signatureCount == 0 {
            // Seed with some initial "signatures" for fun
            signatureCount = 1_247
        }
    }

    /// Call this when the user taps "Send Feedback to Apple"
    func addSignature() {
        signatureCount += 1
        // Open Apple's feedback page
        if let url = URL(string: "https://www.apple.com/feedback/iphone.html") {
            UIApplication.shared.open(url)
        }
    }
}
