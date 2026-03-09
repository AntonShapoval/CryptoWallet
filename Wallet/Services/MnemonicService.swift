import Foundation
import SwiftMnemonic

@Observable
final class MnemonicService {
    private let keychain = KeychainService.shared
    private(set) var mnemonicPhrase: String?
    
    init() {
        mnemonicPhrase = keychain.load()
    }
    
    func generate() {
        guard let mnemonic = try? Mnemonic(language: .english, wordCount: .twelve) else {
            return
        }
        let mnemonicPhrase = mnemonic.phrase.joined(separator: mnemonic.delimiter)
        guard keychain.save(mnemonic: mnemonicPhrase) else {
            return
        }
        self.mnemonicPhrase = mnemonicPhrase
    }
    
    func validate(phrase: String) -> Bool {
        do {
            let language = try Mnemonic.detectLanguage(phrase: phrase)
            let checker = try Mnemonic(language: language)
            return try checker.check(mnemonic: phrase)
        } catch {
            return false
        }
    }
}
