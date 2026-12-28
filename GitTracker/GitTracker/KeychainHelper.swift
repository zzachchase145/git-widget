//
//  KeychainHelper.swift
//  GitTracker
//
//  Created by Zach Chase on 08/10/2026.
//

import Foundation
import Security

struct KeychainHelper {
    // Every operation must specify the shared group, including deletion.
    // iOS expands AppIdentifierPrefix in each bundle. Security enforces membership.
    static func configuredGroup(_ value: String?) -> String? {
        let suffix = ".com.zachchase.GitTracker.SharedKeychain"
        guard let value, value.hasSuffix(suffix) else { return nil }
        let prefix = value.dropLast(suffix.count)
        guard prefix.wholeMatch(of: #/[A-Z0-9]{10}/#) != nil else { return nil }
        return value
    }

    private static func sharedGroup() -> String? {
        #if os(iOS)
        return configuredGroup(
            Bundle.main.infoDictionary?["GitTrackerKeychainGroup"] as? String
        )
        #elseif os(macOS)
        guard let task = SecTaskCreateFromSelf(nil),
              let groups = SecTaskCopyValueForEntitlement(
                task, "keychain-access-groups" as CFString, nil
              ) as? [String] else {
            #if DEBUG
            print("Keychain access groups unavailable")
            #endif
            return nil
        }

        let matches = groups.filter { $0.hasSuffix(".com.zachchase.GitTracker.SharedKeychain") }
        guard matches.count == 1, let group = matches.first else {
            #if DEBUG
            print("Expected one shared GitTracker Keychain group")
            #endif
            return nil
        }
        return group
        #else
        return nil
        #endif
    }

    private static let tokenQuery: [String: Any]? = {
        guard let group = sharedGroup() else { return nil }
        return [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "GitTracker",
            kSecAttrAccount as String: "GitHubToken",
            kSecAttrAccessGroup as String: group,
            kSecUseDataProtectionKeychain as String: true
        ]
    }()

    static func saveToken(_ token: String) -> Bool {
        guard let query = tokenQuery else {
            return false
        }

        let values: [String: Any] = [
            kSecValueData as String: Data(token.utf8),
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]
        var attributes = query
        attributes.merge(values) { _, new in new }
        let status = SecItemAdd(attributes as CFDictionary, nil)
        if status == errSecDuplicateItem {
            return succeeded("update", SecItemUpdate(query as CFDictionary, values as CFDictionary))
        }
        return succeeded("add", status)
    }

    static func loadToken() -> String? {
        guard var query = tokenQuery else {
            return nil
        }
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard succeeded("load", status) else {
            return nil
        }
        guard let data = result as? Data, let token = String(data: data, encoding: .utf8) else {
            #if DEBUG
            print("Keychain token decoding failed")
            #endif
            return nil
        }
        return token
    }

    static func deleteToken() -> Bool {
        guard let query = tokenQuery else {
            return false
        }
        return succeeded("delete", SecItemDelete(query as CFDictionary))
    }

    private static func succeeded(_ operation: StaticString, _ status: OSStatus) -> Bool {
        #if DEBUG
        print("Keychain \(operation) status \(status)")
        #endif
        return status == errSecSuccess
    }
}
