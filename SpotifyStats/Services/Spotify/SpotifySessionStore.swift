import Foundation
import Security
import AppAuth

enum SpotifySessionStore {

    private static let service = "com.dembol23.listeningstats.spotify"
    private static let account = "appauth-session"

    private static var query: [String: Any] {
        [
            kSecClass as String:
                kSecClassGenericPassword,
            kSecAttrService as String:
                service,
            kSecAttrAccount as String:
                account
        ]
    }

    // MARK: - Save

    static func save(_ session: OIDAuthState) throws {

        let data = try NSKeyedArchiver.archivedData(
            withRootObject: session,
            requiringSecureCoding: true
        )

        let attributes: [String: Any] = [
            kSecValueData as String: data
        ]

        let status = SecItemUpdate(
            query as CFDictionary,
            attributes as CFDictionary
        )

        if status == errSecItemNotFound {

            var newItem = query

            newItem[kSecValueData as String] = data

            newItem[kSecAttrAccessible as String] =
                kSecAttrAccessibleWhenUnlockedThisDeviceOnly

            try checkStatus(
                SecItemAdd(newItem as CFDictionary, nil)
            )

        } else {
            try checkStatus(status)
        }
    }

    // MARK: - Load

    static func load() throws -> OIDAuthState? {

        var searchQuery = query

        searchQuery[kSecReturnData as String] = true

        searchQuery[kSecMatchLimit as String] =
            kSecMatchLimitOne

        var result: CFTypeRef?

        let status = SecItemCopyMatching(
            searchQuery as CFDictionary,
            &result
        )

        if status == errSecItemNotFound {
            return nil
        }

        try checkStatus(status)

        guard let data = result as? Data,
              let session = try NSKeyedUnarchiver
                .unarchivedObject(
                    ofClass: OIDAuthState.self,
                    from: data
                ) else {
            throw CocoaError(.fileReadCorruptFile)
        }

        return session
    }

    // MARK: - Delete

    static func delete() throws {

        let status = SecItemDelete(
            query as CFDictionary
        )

        if status != errSecItemNotFound {
            try checkStatus(status)
        }
    }

    // MARK: - Error handling

    private static func checkStatus(
        _ status: OSStatus
    ) throws {

        guard status == errSecSuccess else {
            throw NSError(
                domain: NSOSStatusErrorDomain,
                code: Int(status),
                userInfo: [
                    NSLocalizedDescriptionKey:
                        SecCopyErrorMessageString(status, nil)
                        as String? ?? "Keychain error"
                ]
            )
        }
    }
}
