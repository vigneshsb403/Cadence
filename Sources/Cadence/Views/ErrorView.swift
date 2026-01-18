import SwiftUI
import CadenceCore

/// Displays error information with troubleshooting tips
struct ErrorView: View {
    let error: FetchError

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                    .font(.title3)

                Text(error.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
            }

            // Error description
            Text(error.errorDescription ?? "Unknown error occurred")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Divider()

            // Recovery suggestion
            if let suggestion = error.recoverySuggestion {
                VStack(alignment: .leading, spacing: 6) {
                    Text("How to fix:")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)

                    Text(suggestion)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            // Quick tips
            VStack(alignment: .leading, spacing: 4) {
                Text("Quick tips:")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)

                Group {
                    Label("Log into claude.ai in Safari", systemImage: "safari")
                    Label("Install Claude CLI for fallback", systemImage: "terminal")
                    Label("Check your internet connection", systemImage: "wifi")
                }
                .font(.caption2)
                .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        ErrorView(error: .webAPINoSessionKey)
        Divider()
        ErrorView(error: .cliNotInstalled)
        Divider()
        ErrorView(error: .allMethodsFailed([
            "OAuth: Token expired",
            "Web API: No session key",
            "CLI: Not installed"
        ]))
    }
    .padding()
    .frame(width: 300)
}
