import SwiftUI
import AVKit

struct VideoPlayerView: View {
    private let player: AVPlayer

    init(url: URL) {
        self.player = AVPlayer(url: url)
    }

    var body: some View {
        VideoPlayer(player: player)
            .onAppear {
                // Start playing automatically when the view appears
                player.play()
            }
            .onDisappear {
                // Stop playing when the view disappears
                player.pause()
            }
    }
}
