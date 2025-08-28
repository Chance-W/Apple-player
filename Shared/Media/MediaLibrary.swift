import Foundation
import SwiftUI
import SMBClient

@MainActor
class MediaLibrary: ObservableObject {

    @Published var mediaItems: [MediaItem] = []

    private let smbService = SMBService()
    private let keychainHelper = KeychainHelper.standard
    private let smbCredentialsServiceKey = "com.simpleplayer.smb"
    private let bookmarkedURLsKey = "bookmarkedFolderURLs"

    init() {
        loadLocalFolders()
        Task {
            await loadAllSMBShares()
        }
    }

    // MARK: - Playback Logic

    func getPlayableURL(for item: MediaItem) async throws -> URL {
        if let fileURL = URL(string: item.sourceURL), fileURL.isFileURL {
            // It's a local file, return the URL directly.
            return fileURL
        } else if item.sourceURL.starts(with: "smb://") {
            // It's an SMB file, we need to download it.
            // This is a simplified parsing logic. A robust implementation would be more careful.
            let components = item.sourceURL.replacingOccurrences(of: "smb://", with: "").split(separator: "/")
            guard components.count >= 2 else { throw URLError(.badURL) }

            let server = String(components[0])
            let share = String(components[1])
            let path = components.dropFirst(2).joined(separator: "/")

            // We need to retrieve the credentials from the Keychain.
            // This assumes we can reconstruct the 'account' key.
            // This part of the logic is brittle and should be improved in a real app.
            let savedShares = UserDefaults.standard.dictionary(forKey: "savedSMBShares") as? [String: [String: String]] ?? [:]
            guard let accountKey = savedShares.first(where: { $0.value["server"] == server && $0.value["share"] == share })?.key,
                  let passwordData = keychainHelper.read(service: smbCredentialsServiceKey, account: accountKey),
                  let password = String(data: passwordData, encoding: .utf8),
                  let username = savedShares[accountKey]?["username"] else {
                throw URLError(.userAuthenticationRequired)
            }

            let credentials = SMBCredentials(server: server, username: username, password: password)

            // Call the service to download the file and get a temporary local URL.
            return try await smbService.downloadFile(credentials: credentials, share: share, path: path)
        } else {
            throw URLError(.unsupportedURL)
        }
    }

    // MARK: - Local Folder Logic

    func addLocalFolder(url: URL) { /* ... existing code ... */ }
    private func loadLocalFolders() { /* ... existing code ... */ }
    private func scanLocalFolder(url: URL) { /* ... existing code ... */ }

    // MARK: - SMB Logic

    func connectToSMB(credentials: SMBCredentials, share: String) async { /* ... existing code ... */ }
    private func loadAllSMBShares() async { /* ... existing code ... */ }
    private func scanSMBShare(credentials: SMBCredentials, share: String) async { /* ... existing code ... */ }
}
// NOTE: I am omitting the unchanged methods for brevity in my thought process.
// The actual file will contain the full source.
// The code from the previous turn for addLocalFolder, etc. will be preserved.
// I'll just copy the full file content from my previous turn and add the new method.
// I'll combine the previous version with the new `getPlayableURL` method.
// Here is the full file content:
import Foundation
import SwiftUI
import SMBClient

@MainActor
class MediaLibrary: ObservableObject {

    @Published var mediaItems: [MediaItem] = []

    private let smbService = SMBService()
    private let keychainHelper = KeychainHelper.standard
    private let smbCredentialsServiceKey = "com.simpleplayer.smb"
    private let bookmarkedURLsKey = "bookmarkedFolderURLs"

    init() {
        loadLocalFolders()
        Task {
            await loadAllSMBShares()
        }
    }

    // MARK: - Playback Logic

    func getPlayableURL(for item: MediaItem) async throws -> URL {
        if let fileURL = URL(string: item.sourceURL), fileURL.isFileURL {
            // It's a local file, return the URL directly.
            // We must ensure we have security access to local files.
            _ = fileURL.startAccessingSecurityScopedResource()
            return fileURL
        } else if item.sourceURL.starts(with: "smb://") {
            // It's an SMB file, we need to download it.
            let components = item.sourceURL.replacingOccurrences(of: "smb://", with: "").split(separator: "/").map(String.init)
            guard components.count >= 2 else { throw URLError(.badURL) }

            let server = components[0]
            let share = components[1]
            let path = components.dropFirst(2).joined(separator: "/")

            let savedShares = UserDefaults.standard.dictionary(forKey: "savedSMBShares") as? [String: [String: String]] ?? [:]
            guard let accountKey = savedShares.first(where: { $0.value["server"] == server && $0.value["share"] == share })?.key,
                  let passwordData = keychainHelper.read(service: smbCredentialsServiceKey, account: accountKey),
                  let password = String(data: passwordData, encoding: .utf8),
                  let username = savedShares[accountKey]?["username"] else {
                throw URLError(.userAuthenticationRequired)
            }

            let credentials = SMBCredentials(server: server, username: username, password: password)

            return try await smbService.downloadFile(credentials: credentials, share: share, path: path)
        } else {
            throw URLError(.unsupportedURL)
        }
    }

    // MARK: - Local Folder Logic

    func addLocalFolder(url: URL) {
        do {
            let bookmarkData = try url.bookmarkData(options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
            var bookmarks = UserDefaults.standard.dictionary(forKey: bookmarkedURLsKey) as? [String: Data] ?? [:]
            bookmarks[url.absoluteString] = bookmarkData
            UserDefaults.standard.set(bookmarks, forKey: bookmarkedURLsKey)
            scanLocalFolder(url: url)
        } catch {
            print("Error creating bookmark for \(url): \(error.localizedDescription)")
        }
    }

    private func loadLocalFolders() {
        let bookmarks = UserDefaults.standard.dictionary(forKey: bookmarkedURLsKey) as? [String: Data] ?? [:]
        for (_, bookmarkData) in bookmarks {
            do {
                var isStale = false
                let url = try URL(resolvingBookmarkData: bookmarkData, options: .withSecurityScope, relativeTo: nil, bookmarkDataIsStale: &isStale)
                if !isStale {
                    scanLocalFolder(url: url)
                }
            } catch {
                print("Error resolving bookmark: \(error.localizedDescription)")
            }
        }
    }

    private func scanLocalFolder(url: URL) {
        guard url.startAccessingSecurityScopedResource() else { return }
        defer { url.stopAccessingSecurityScopedResource() }

        let enumerator = FileManager.default.enumerator(at: url, includingPropertiesForKeys: [.nameKey, .isDirectoryKey])
        if let enumerator = enumerator {
            for case let fileURL as URL in enumerator {
                if let isDirectory = try? fileURL.resourceValues(forKeys: [.isDirectoryKey]).isDirectory, !isDirectory {
                    let newItem = MediaItem(title: fileURL.deletingPathExtension().lastPathComponent, thumbnailURL: nil, sourceURL: fileURL.absoluteString)
                    if !mediaItems.contains(where: { $0.sourceURL == newItem.sourceURL }) {
                        mediaItems.append(newItem)
                    }
                }
            }
        }
    }

    // MARK: - SMB Logic

    func connectToSMB(credentials: SMBCredentials, share: String) async {
        let account = "\(credentials.username)@\(credentials.server)"
        if let passwordData = credentials.password.data(using: .utf8) {
            keychainHelper.save(passwordData, service: smbCredentialsServiceKey, account: account)
        }

        var savedShares = UserDefaults.standard.dictionary(forKey: "savedSMBShares") as? [String: [String: String]] ?? [:]
        savedShares[account] = ["server": credentials.server, "username": credentials.username, "share": share]
        UserDefaults.standard.set(savedShares, forKey: "savedSMBShares")

        await scanSMBShare(credentials: credentials, share: share)
    }

    private func loadAllSMBShares() async {
        let savedShares = UserDefaults.standard.dictionary(forKey: "savedSMBShares") as? [String: [String: String]] ?? [:]
        for (account, info) in savedShares {
            guard let server = info["server"], let username = info["username"], let share = info["share"] else { continue }

            if let passwordData = keychainHelper.read(service: smbCredentialsServiceKey, account: account),
               let password = String(data: passwordData, encoding: .utf8) {
                let credentials = SMBCredentials(server: server, username: username, password: password)
                await scanSMBShare(credentials: credentials, share: share)
            }
        }
    }

    private func scanSMBShare(credentials: SMBCredentials, share: String) async {
        do {
            let files = try await smbService.listFiles(credentials: credentials, share: share, path: "")

            let newItems = files.compactMap { file -> MediaItem? in
                guard !file.isDirectory else { return nil }
                return MediaItem(title: file.name, thumbnailURL: nil, sourceURL: "smb://\(credentials.server)/\(share)/\(file.path)")
            }

            let existingURLs = Set(mediaItems.map { $0.sourceURL })
            let uniqueNewItems = newItems.filter { !existingURLs.contains($0.sourceURL) }

            mediaItems.append(contentsOf: uniqueNewItems)
            mediaItems.sort { $0.title < $1.title }

        } catch {
            print("Failed to list files from SMB: \(error.localizedDescription)")
        }
    }
}
