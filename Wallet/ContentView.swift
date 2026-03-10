import SwiftUI

struct ContentView: View {
    @State private var service = WalletCredentialsService()
    
    var body: some View {
        ScrollView { // Added scroll for smaller screens
            VStack(spacing: 25) {
                headerView
                
                // 1. Mnemonic Section
                mnemonicDisplay
                
                // 2. NEW: Public Address Section
                if let address = service.ethAddress {
                    addressDisplay(address: address)
                }
                if let tAddress = service.tronAddress {
                    tronAddressDisplay(address: tAddress)
                }
                
                generateButton
                warningFooter
            }
            .padding()
        }
    }
    
    private var headerView: some View {
        VStack {
            Image(systemName: "key.horizontal.fill")
                .font(.system(size: 50))
                .foregroundStyle(.blue.gradient)
            
            Text("Web3 Wallet Generator")
                .font(.title2.bold())
        }
    }
    
    private var mnemonicDisplay: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Recovery Phrase")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
            
            Text(verbatim: service.mnemonicPhrase ?? "Press button to create wallet")
                .font(.system(.body, design: .monospaced))
                .multilineTextAlignment(.center)
                .padding()
                .frame(maxWidth: .infinity, minHeight: 80)
                .background(RoundedRectangle(cornerRadius: 12).fill(.secondary.opacity(0.1)))
        }
    }
    
    // NEW: UI component for Ethereum Address
    private func addressDisplay(address: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Your Ethereum Address")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
            
            HStack {
                Text(address)
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .lineLimit(1)
                    .truncationMode(.middle)
                
                Spacer()
                
                Button {
                    UIPasteboard.general.string = address
                } label: {
                    Image(systemName: "doc.on.doc")
                        .font(.caption)
                }
            }
            .padding()
            .background(RoundedRectangle(cornerRadius: 12).fill(.blue.opacity(0.05)))
        }
    }
    
    private func tronAddressDisplay(address: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Your Tron Address (TRC-20)")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
            
            HStack {
                Text(address)
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .lineLimit(1)
                    .foregroundStyle(.red) // Tron is often associated with red
                
                Spacer()
                
                Button {
                    UIPasteboard.general.string = address
                } label: {
                    Image(systemName: "doc.on.doc")
                        .font(.caption)
                }
            }
            .padding()
            .background(RoundedRectangle(cornerRadius: 12).fill(.red.opacity(0.05)))
        }
    }
    
    private var generateButton: some View {
        Button(action: { service.generateMnemonicPhrase() }) {
            Text("Generate New Wallet")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(.blue)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
    
    private var warningFooter: some View {
        Label("Never share your recovery phrase!", systemImage: "exclamationmark.triangle.fill")
            .font(.caption)
            .foregroundStyle(.red)
    }
}

#Preview {
    ContentView()
}
