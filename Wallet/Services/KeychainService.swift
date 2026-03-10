import Foundation
import Security

final class KeychainService {
    static let shared = KeychainService()
    
    private let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "com.demo.web3wallet",
        kSecAttrAccount as String: "user.mnemonic"
    ]
    
    private init() {}
    
    func save(mnemonic: String) -> Bool {
        guard let data = mnemonic.data(using: .utf8) else {
            return false
        }
        var query = query
        query[kSecValueData as String] = data
        query[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        deleteMnemonic()
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    func load() -> String? {
        var query = query
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)
        guard status == errSecSuccess, let data = dataTypeRef as? Data else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }
    
    func deleteMnemonic() {
        SecItemDelete(query as CFDictionary)
    }
}
