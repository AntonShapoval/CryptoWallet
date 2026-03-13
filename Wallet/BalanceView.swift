import SwiftUI

struct BalanceView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(WalletCredentialsService.self) var credentialsService
    @State private var service = BalanceService()
    
    var body: some View {
            NavigationStack {
                ScrollView {
                    VStack(spacing: 20) {
                        // 1. Total Assets Header
                        headerSection
                        
                        // 2. Ethereum Card
                        networkCard(
                            title: "Ethereum Network",
                            symbol: "ETH",
                            balance: service.ethBalance,
                            address: credentialsService.ethAddress ?? "0x...",
                            icon: "currency.ethereum",
                            color: .blue
                        )
                        
                        // 3. Tron Card
                        networkCard(
                            title: "Tron Network",
                            symbol: "TRX",
                            balance: service.tronBalance,
                            address: credentialsService.tronAddress ?? "T...",
                            icon: "t.circle.fill",
                            color: .red
                        )
                        
                        if service.isFetching {
                            ProgressView("Updating balances...")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding()
                }
                .navigationTitle("Wallet Balance")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Close") { dismiss() }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            refreshBalances()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                        .disabled(service.isFetching)
                    }
                }
            }
            .task {
                service.walletCredentials = credentialsService
                refreshBalances()
            }
        }
    
    private var headerSection: some View {
            VStack(spacing: 5) {
                Text("Total Assets")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("Multi-Chain View")
                    .font(.title2.bold())
            }
            .padding(.vertical)
        }
        
        private func networkCard(title: String, symbol: String, balance: String, address: String, icon: String, color: Color) -> some View {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundStyle(color)
                    Text(title)
                        .font(.headline)
                    Spacer()
                    Text("\(balance) \(symbol)")
                        .font(.title3.bold())
                }
                
                Divider()
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Your Address")
                        .font(.caption2.bold())
                        .foregroundStyle(.secondary)
                    Text(address)
                        .font(.system(size: 10, design: .monospaced))
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .foregroundStyle(.primary.opacity(0.7))
                }
            }
            .padding()
            .background(RoundedRectangle(cornerRadius: 16).fill(.secondary.opacity(0.05)))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(color.opacity(0.2), lineWidth: 1)
            )
        }
        
        // MARK: - Actions
        
        private func refreshBalances() {
            Task {
                if let ethAddr = credentialsService.ethAddress {
                    await service.fetchBalance(for: ethAddr)
                }
                if let tronAddr = credentialsService.tronAddress {
                    await service.fetchTronBalance(for: tronAddr)
                }
            }
        }
}

#Preview {
    BalanceView()
}
