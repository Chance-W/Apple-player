import SwiftUI

struct ContentView: View {
    @StateObject private var mediaLibrary = MediaLibrary()

    @State private var isShowingPicker = false
    @State private var isShowingSMBSheet = false

    var body: some View {
        NavigationView {
            // Pass the items to the grid view and also inject the library
            // into the environment for the grid and its children (like PlayerView).
            MediaGridView(items: mediaLibrary.mediaItems)
                .environmentObject(mediaLibrary)
                .navigationTitle("Media Library")
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: {
                            isShowingSMBSheet = true
                        }) {
                            Image(systemName: "server.rack")
                        }
                    }

                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: {
                            isShowingPicker = true
                        }) {
                            Image(systemName: "folder.badge.plus")
                        }
                    }
                }
        }
        .navigationViewStyle(.stack)
        .sheet(isPresented: $isShowingSMBSheet) {
            AddSMBView { server, share, username, password in
                Task {
                    let credentials = SMBCredentials(server: server, username: username, password: password)
                    await mediaLibrary.connectToSMB(credentials: credentials, share: share)
                }
            }
        }
        .sheet(isPresented: $isShowingPicker) {
            DocumentPicker { url in
                mediaLibrary.addLocalFolder(url: url)
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
