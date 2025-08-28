import SwiftUI

struct AddSMBView: View {
    @State private var server = ""
    @State private var share = "" // Added share field
    @State private var username = ""
    @State private var password = ""

    // Updated callback
    var onConnect: (String, String, String, String) -> Void

    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Server Details")) {
                    TextField("Server Address (e.g., 192.168.1.10)", text: $server)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                    TextField("Share Name (e.g., Media)", text: $share) // Field for share
                        .autocapitalization(.none)
                    TextField("Username (optional)", text: $username)
                        .autocapitalization(.none)
                    SecureField("Password (optional)", text: $password)
                }

                Section {
                    Button("Connect") {
                        onConnect(server, share, username, password)
                        dismiss()
                    }
                    // Also disable if share is empty
                    .disabled(server.isEmpty || share.isEmpty)
                }
            }
            .navigationTitle("Connect to Server")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct AddSMBView_Previews: PreviewProvider {
    static var previews: some View {
        AddSMBView { server, share, username, password in
            print("Preview Connect: Server=\(server), Share=\(share), User=\(username)")
        }
    }
}
