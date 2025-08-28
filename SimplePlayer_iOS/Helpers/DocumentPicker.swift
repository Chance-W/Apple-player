import SwiftUI
import UniformTypeIdentifiers

// This struct wraps the UIKit UIDocumentPickerViewController so it can be used in SwiftUI.
struct DocumentPicker: UIViewControllerRepresentable {

    // A callback closure to pass the selected folder's URL back to the caller.
    var onFolderPicked: (URL) -> Void

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        // We initialize the picker to allow opening directories (folders).
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.folder])
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {
        // This view controller doesn't need to be updated once presented.
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    // The Coordinator class acts as the delegate for the UIDocumentPickerViewController.
    class Coordinator: NSObject, UIDocumentPickerDelegate {
        var parent: DocumentPicker

        init(_ parent: DocumentPicker) {
            self.parent = parent
        }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            // The picker returns an array of URLs, but for a folder, it will be just one.
            if let url = urls.first {
                // When a folder is picked, we call the parent's callback closure.
                parent.onFolderPicked(url)
            }
        }
    }
}
