import SwiftUI

struct MediaGridView: View {
    let items: [MediaItem]

    // The grid now needs the MediaLibrary to pass to the PlayerView.
    // We get it from the environment.
    @EnvironmentObject var mediaLibrary: MediaLibrary

    private let columns: [GridItem] = [
        GridItem(.adaptive(minimum: 150, maximum: 200), spacing: 15)
    ]

    var body: some View {
        ZStack {
            if items.isEmpty {
                VStack {
                    Text("No Media Found")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    Text("Tap '+' on iOS to add a local folder.\nTap 'Connect to Server' to add a NAS.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 25) {
                        ForEach(items) { item in
                            // The NavigationLink now goes to our new PlayerView.
                            NavigationLink(destination: PlayerView(item: item)
                                .environmentObject(mediaLibrary) // Pass the library down.
                            ) {
                                VStack {
                                    ZStack {
                                        Rectangle()
                                            .fill(.gray.opacity(0.3))
                                            .aspectRatio(9/16, contentMode: .fit)
                                            .cornerRadius(8)
                                            .shadow(radius: 5)

                                        Image(systemName: "film")
                                            .font(.largeTitle)
                                            .foregroundColor(.white.opacity(0.8))
                                    }

                                    Text(item.title)
                                        .font(.caption)
                                        .lineLimit(2)
                                        .multilineTextAlignment(.center)
                                        .foregroundColor(.primary)
                                }
                            }
                            .buttonStyle(.plain)
                            .focusable()
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Media Library")
    }
}

struct MediaGridView_Previews: PreviewProvider {
    static var previews: some View {
        let library = MediaLibrary()
        // Create some dummy items for the preview
        library.mediaItems = [
            MediaItem(title: "Sample Movie 1", thumbnailURL: nil, sourceURL: ""),
            MediaItem(title: "Another Great Film", thumbnailURL: nil, sourceURL: "")
        ]

        return NavigationView {
            MediaGridView(items: library.mediaItems)
                .environmentObject(library)
        }
    }
}
