import Foundation
import web3swift
import Web3Core
import Base58Swift
internal import CryptoSwift

@Observable
final class WalletCredentialsService {
    private let keychain = KeychainService.shared
    private let language: BIP39Language = .english
    private(set) var mnemonicPhrase: String?
    private(set) var ethAddress: String?
    private(set) var tronAddress: String?
    
    init() {
        if let phrase = keychain.load() {
            update(with: phrase)
        }
    }
    
    func generateMnemonicPhrase() {
        guard let phrase = try? BIP39.generateMnemonics(bitsOfEntropy: 128, language: language),
              keychain.save(mnemonic: phrase) else {
            return
        }
        update(with: phrase)
    }
    
    private func update(with phrase: String) {
        obtainAddresses(from: phrase)
        mnemonicPhrase = phrase
    }
    
    private func obtainAddresses(from phrase: String) {
        obtainEthAddress(from: phrase)
        obtainTronAddress(from: phrase)
    }
    
    private func obtainEthAddress(from phrase: String) {
        guard let keystore = try? BIP32Keystore(mnemonics: phrase, password: "", language: language),
              let address = keystore.addresses?.first else {
            return
        }
        ethAddress = address.address
    }
    
    private func obtainTronAddress(from phrase: String) {
        let tronPath = "m/44'/195'/0'/0/0"
        guard let seed = BIP39.seedFromMmemonics(phrase, password: "", language: language),
              let masterNode = HDNode(seed: seed),
              let tronNode = masterNode.derive(path: tronPath) else {
            return
        }
        guard let privKey = tronNode.privateKey,
              let uncompressedPublicKey = SECP256K1.privateToPublic(privateKey: privKey, compressed: false) else {
            return
        }
        let publicKeyDataWithoutPrefix = uncompressedPublicKey.dropFirst()
        let hash = Data(publicKeyDataWithoutPrefix).sha3(.keccak256)
        let last20Bytes = hash.suffix(20)
        tronAddress = convertBytesToTron(addressData: last20Bytes)
    }
    
    private func convertBytesToTron(addressData: Data) -> String {
        var tronBytes = Data([0x41]) // Prefix of Tron Mainnet
        tronBytes.append(addressData)
        return Base58.base58CheckEncode(Array(tronBytes))
    }
}
