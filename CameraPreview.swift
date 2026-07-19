import ARKit
import SwiftUI

/// A UIViewRepresentable that wraps ARSCNView for a camera preview.
///
/// Can be shown/hidden to save power — when hidden, ARKit still runs
/// but the GPU doesn't render the camera buffer to the screen.
struct CameraPreview: UIViewRepresentable {

    let session: ARSession

    func makeUIView(context: Context) -> ARSCNView {
        let view = ARSCNView()
        view.session = session
        view.scene = SCNScene()
        view.automaticallyUpdatesLighting = false

        // Styling: dim the camera feed so it blends with the aurora
        view.layer.opacity = 0.15
        view.contentMode = .scaleAspectFill

        return view
    }

    func updateUIView(_ uiView: ARSCNView, context: Context) {
        // No updates needed — the session is managed by FaceTracker
    }
}

#Preview {
    CameraPreview(session: ARSession())
        .frame(height: 200)
}
