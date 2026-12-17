import SwiftUI
import LockedCameraCapture

/// Locked Camera Capture extension entry point for Action Button, Control Center, and Camera Control.
/// Populated in Phase 2 by Agent 1.
@main
struct LockedCaptureExtension: LockedCameraCaptureExtension {
    var body: some LockedCameraCaptureExtensionScene {
        LockedCameraCaptureUIScene { session in
            LockedCaptureView(session: session)
        }
    }
}

private struct LockedCaptureView: View {
    let session: LockedCameraCaptureSession

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Text("FrameLab Capture")
                .foregroundStyle(.white)
        }
    }
}
