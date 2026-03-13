import Foundation

final class ApiKeys {
    static let shared = ApiKeys()
    private lazy var keys: [String: String] = {
        guard let url = Bundle.main.url(forResource: "ApiKeys", withExtension:"plist"),
        let data = try? Data(contentsOf: url),
        let keys = try? PropertyListDecoder().decode([String: String].self, from: data) else {
            return [:]
        }
        return keys
    }()
    
    var infura: String? {
        keys["infura"]
    }
    
    private init() {}
}
