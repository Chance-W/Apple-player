import Foundation

// A generic model to represent a media file from any source.
struct MediaItem: Identifiable {
    let id = UUID()
    let title: String
    let thumbnailURL: URL?

    // A string representation of the source, which can be a local file URL,
    // an smb:// path, or an http:// URL in the future.
    var sourceURL: String
}
