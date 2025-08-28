import Foundation
import SMBClient

struct SMBCredentials {
    let server: String
    let username: String
    let password: String
}

struct SMBFile: Identifiable {
    var id: String { path }
    let name: String
    let path: String
    let isDirectory: Bool
}

class SMBService {

    func listShares(credentials: SMBCredentials) async throws -> [String] {
        let client = SMBClient(host: credentials.server)
        try await client.login(username: credentials.username, password: credentials.password)
        defer { Task { try? await client.logoff() } }

        let shares = try await client.listShares()
        return shares.map { $0.name }
    }

    func listFiles(credentials: SMBCredentials, share: String, path: String) async throws -> [SMBFile] {
        let client = SMBClient(host: credentials.server)
        try await client.login(username: credentials.username, password: credentials.password)
        defer { Task { try? await client.logoff() } }

        try await client.connectShare(share)
        defer { Task { try? await client.disconnectShare() } }

        let items = try await client.listDirectory(path: path)

        return items.map { item in
            let fullPath = (path.isEmpty ? "" : path + "/") + item.name
            return SMBFile(name: item.name, path: fullPath, isDirectory: item.isDirectory)
        }
    }

    /// Downloads a file from the SMB share and returns a URL to a temporary local copy.
    func downloadFile(credentials: SMBCredentials, share: String, path: String) async throws -> URL {
        let client = SMBClient(host: credentials.server)

        try await client.login(username: credentials.username, password: credentials.password)
        defer { Task { try? await client.logoff() } }

        try await client.connectShare(share)
        defer { Task { try? await client.disconnectShare() } }

        // Download the file data into memory.
        let data = try await client.download(path: path)

        // Create a unique temporary file URL.
        let tempDir = FileManager.default.temporaryDirectory
        // Use the original file's name and extension for clarity.
        let fileName = URL(fileURLWithPath: path).lastPathComponent
        let tempURL = tempDir.appendingPathComponent(fileName)

        // Write the data to the temporary file.
        try data.write(to: tempURL, options: .atomic)

        return tempURL
    }
}
