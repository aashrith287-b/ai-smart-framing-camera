import Photos
import PhotosUI
import UIKit
import FrameLabCore

/// Photos Editing Extension shell reusing FrameLabCore/Engine.
/// Populated in Phase 2 by Agent 3.
final class PhotoEditingViewController: UIViewController, PHContentEditingController {
    private var input: PHContentEditingInput?

    var shouldShowCancelConfirmation: Bool { false }

    func canHandle(_ adjustmentData: PHAdjustmentData) -> Bool {
        adjustmentData.formatIdentifier == "framelab.edit"
    }

    func startContentEditing(with contentEditingInput: PHContentEditingInput, placeholderImage: UIImage) {
        self.input = contentEditingInput
    }

    func finishContentEditing(completionHandler: @escaping (PHContentEditingOutput?) -> Void) {
        guard let input else {
            completionHandler(nil)
            return
        }
        let output = PHContentEditingOutput(contentEditingInput: input)
        completionHandler(output)
    }

    func cancelContentEditing() {}
}
