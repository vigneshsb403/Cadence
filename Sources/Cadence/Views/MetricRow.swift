import SwiftUI
import CadenceCore

/// Displays a single usage metric with progress bar
struct MetricRow: View {
    let title: String
    let window: RateWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(.primary)

            ProgressBar(percent: window.usedPercent)

            HStack {
                Text("\(Int(window.usedPercent.rounded()))% used")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                if let resetText = window.formattedResetTime() {
                    Text(resetText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
