import SwiftUI

struct ContentView: View {
    @State private var service = MnemonicService()
    
    var body: some View {
        VStack(spacing: 25) {
            headerView
            mnemonicDisplay
            generateButton
            warningFooter
        }
        .padding()
    }
    
    private var headerView: some View {
        VStack {
            Image(systemName: "key.horizontal.fill")
                .font(.system(size: 50))
                .foregroundStyle(.blue.gradient)
            
            Text("Generator of Web3 keys")
                .font(.title2.bold())
        }
    }
    
    private var mnemonicDisplay: some View {
        Text(verbatim: service.mnemonicPhrase ?? "Press button to create wallet")
            .font(.system(.body, design: .monospaced))
            .multilineTextAlignment(.center)
            .padding()
            .frame(maxWidth: .infinity, minHeight: 100)
            .background(RoundedRectangle(cornerRadius: 12).fill(.secondary.opacity(0.1)))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(.blue.opacity(0.3), lineWidth: 1)
            )
    }
    
    private var generateButton: some View {
        Button(action: { service.generate() }) {
            Text("Create new seed-phrase")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(.blue)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
    
    private var warningFooter: some View {
        Label("Save these words in offline", systemImage: "exclamationmark.triangle.fill")
            .font(.caption)
            .foregroundStyle(.secondary)
    }
}

#Preview {
    ContentView()
}
