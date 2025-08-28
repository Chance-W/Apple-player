import SwiftUI

struct ContentView: View {
    @StateObject private var mediaLibrary = MediaLibrary()

    @State private var isShowingSMBSheet = false

    var body: some View {
        NavigationView {
            // Pass items and inject the library into the environment.
            MediaGridView(items: mediaLibrary.mediaItems)
                .environmentObject(mediaLibrary)
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Connect to Server") {
                            isShowingSMBSheet = true
                        }
                    }
                }
        }
        .sheet(isPresented: $isShowingSMBSheet) {
            AddSMBView { server, share, username, password in
                Task {
                    let credentials = SMBCredentials(server: server, username: username, password: password)
                    await mediaLibrary.connectToSMB(credentials: credentials, share: share)
                }
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
