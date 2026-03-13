import Foundation
import Base58Swift
import Web3Core
import web3swift
import BigInt
internal import CryptoSwift

@Observable
final class BalanceService {
    weak var walletCredentials: WalletCredentialsService?
    private var web3: Web3?
    private(set) var ethBalance = "0.00"
    private(set) var tronBalance = "0.00"
    private(set) var isFetching = false
    
    init() {
        setupWeb3()
    }
    
    private func setupWeb3() {
        guard let infuraId = ApiKeys.shared.infura else {
            return
        }
        // Infura v3 endpoint requires /v3/<projectId>
        let urlString = "https://mainnet.infura.io/v3/\(infuraId)"
        guard let url = URL(string: urlString) else {
            return
        }
        let provider = Web3HttpProvider(url: url, network: .Mainnet)
        web3 = Web3(provider: provider)
    }
    
    func fetchBalance(for addressStr: String) async {
        guard let web3 = web3,
              let address = EthereumAddress(addressStr),
              let eth = web3.eth as? Web3.Eth else {
            return
        }
        isFetching = true
        do {
            // Get balance in Wei (the smallest unit: 10^-18 ETH)
            let balance = try await eth.getBalance(for: address)
            
            // Convert Wei to ETH (String with 4 decimal places)
            let ethString = weiToEthString(balance, decimals: 4)
            
            ethBalance = ethString
        } catch {
            print("Error fetching balance: \(error)")
        }
        isFetching = false
    }
    
    private func weiToEthString(_ wei: BigUInt, decimals: Int) -> String {
        let weiPerEth = BigUInt(10).power(18)
        let eth = Double(wei) / Double(weiPerEth)
        
        let formatter = NumberFormatter()
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = decimals
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_US_POSIX")
        
        return formatter.string(from: NSNumber(value: eth)) ?? "0.00"
    }
    
    func fetchTronBalance(for address: String) async {
        let urlString = "https://api.trongrid.io/v1/accounts/\(address)"
        guard let url = URL(string: urlString) else {
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 15
        request.addValue("application/json", forHTTPHeaderField: "Accept")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        isFetching = true
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                if httpResponse.statusCode != 200 {
                    if let errorBody = String(data: data, encoding: .utf8) {
                        print("Tron Server Error \(httpResponse.statusCode): \(errorBody)")
                    }
                    isFetching = false
                    return
                }
            }
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let dataArray = json["data"] as? [[String: Any]],
               let accountData = dataArray.first {
                
                let sunBalance = accountData["balance"] as? Int64 ?? 0
                let trxValue = Double(sunBalance) / 1_000_000.0
                
                self.tronBalance = String(format: "%.2f", trxValue)
            } else {
                self.tronBalance = "0.00"
            }
        } catch {
            print("Tron Fetch Exception: \(error.localizedDescription)")
        }
        isFetching = false
    }
}

extension Web3.Eth: @retroactive @unchecked  Sendable {}

