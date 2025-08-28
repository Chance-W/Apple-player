import Foundation
import Security

// A simple helper class for interacting with the system Keychain.
// This provides a more secure way to store sensitive data like passwords
// compared to UserDefaults.
class KeychainHelper {

    // Singleton instance for easy access.
    static let standard = KeychainHelper()
    private init() {}

    /// Saves a Data value to the Keychain.
    /// - Parameters:
    ///   - data: The piece of data to store.
    ///   - service: A key defining the service or application group (e.g., "com.yourapp.smb").
    ///   - account: A key for the specific account (e.g., the server address).
    func save(_ data: Data, service: String, account: String) {
        let query = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account,
            kSecValueData: data
        ] as CFDictionary

        // Delete any existing item for this service and account.
        SecItemDelete(query)

        // Add the new item to the Keychain.
        let status = SecItemAdd(query, nil)

        if status != errSecSuccess {
            // This is for debugging; in a real app, you might want more robust error handling.
            print("Error saving to Keychain: \(status)")
        }
    }

    /// Reads a Data value from the Keychain.
    /// - Parameters:
    ///   - service: The service key the data was saved under.
    ///   - account: The account key the data was saved under.
    /// - Returns: The stored Data, or nil if it doesn't exist or an error occurs.
    func read(service: String, account: String) -> Data? {
        let query = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account,
            kSecReturnData: true,
            kSecMatchLimit: kSecMatchLimitOne
        ] as CFDictionary

        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(query, &dataTypeRef)

        if status == errSecSuccess {
            return dataTypeRef as? Data
        } else {
            // errSecItemNotFound is a common status when no item is found, which is not a true "error".
            if status != errSecItemNotFound {
                 print("Error reading from Keychain: \(status)")
            }
            return nil
        }
    }

    /// Deletes a value from the Keychain.
    /// - Parameters:
    ///   - service: The service key the data was saved under.
    ///   - account: The account key the data was saved under.
    func delete(service: String, account: String) {
        let query = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account
        ] as CFDictionary

        // Delete the item from the Keychain.
        SecItemDelete(query)
    }
}
