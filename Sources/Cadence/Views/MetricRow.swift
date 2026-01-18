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

#Preview {
    VStack(spacing: 20) {
        MetricRow(
            title: "Current Session (5h)",
            window: RateWindow(
                usedPercent: 45,
                resetsAt: Date().addingTimeInterval(3600 * 2.5)
            )
        )

        MetricRow(
            title: "Current Week",
            window: RateWindow(
                usedPercent: 62,
                resetsAt: Date().addingTimeInterval(3600 * 24 * 3)
            )
        )
    }
    .padding()
    .frame(width: 300)
}
