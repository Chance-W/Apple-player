import SwiftUI
import AVKit

struct PlayerView: View {
    // The media item to play.
    let item: MediaItem

    // The MediaLibrary is passed via the environment.
    @EnvironmentObject var mediaLibrary: MediaLibrary

    // State for this view.
    @State private var player: AVPlayer?
    @State private var isLoading = true
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            // If we have an AVPlayer instance, show the video player.
            if let player = player {
                VideoPlayer(player: player)
                    .edgesIgnoringSafeArea(.all)
                    .onAppear {
                        player.play()
                    }
                    .onDisappear {
                        player.pause()
                        // When the player disappears, we should clean up the temporary file if it exists.
                        if let url = player.currentItem?.asset as? AVURLAsset {
                            if url.url.isFileURL && url.url.path.contains(FileManager.default.temporaryDirectory.path) {
                                try? FileManager.default.removeItem(at: url.url)
                            }
                        }
                    }
            } else if isLoading {
                // While loading, show a progress indicator.
                ProgressView()
                    .scaleEffect(2)
            } else if let errorMessage = errorMessage {
                // If an error occurred, show the message.
                VStack {
                    Image(systemName: "xmark.octagon.fill")
                        .font(.largeTitle)
                        .foregroundColor(.red)
                    Text(errorMessage)
                        .padding()
                }
            }
        }
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: loadMedia)
    }

    private func loadMedia() {
        isLoading = true
        errorMessage = nil

        Task {
            do {
                // Ask the MediaLibrary for a playable URL.
                // This is where the magic happens (local file vs. SMB download).
                let url = try await mediaLibrary.getPlayableURL(for: item)
                // Create the player on the main thread.
                self.player = AVPlayer(url: url)
                self.isLoading = false
            } catch {
                // If an error occurs, update the UI to show it.
                self.errorMessage = error.localizedDescription
                self.isLoading = false
                print("Error loading media: \(error)")
            }
        }
    }
}

struct PlayerView_Previews: PreviewProvider {
    static var previews: some View {
        // Creating a preview for this view is complex as it needs a MediaLibrary.
        // We can create a mock library for the preview.
        PlayerView(item: MediaItem(title: "Sample", thumbnailURL: nil, sourceURL: "file:///dev/null"))
            .environmentObject(MediaLibrary()) // Provide a dummy environment object.
    }
}
