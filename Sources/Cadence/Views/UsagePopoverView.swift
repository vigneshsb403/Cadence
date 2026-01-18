import SwiftUI
import CadenceCore

/// Main popover view showing Claude usage
struct UsagePopoverView: View {
    @Bindable var state: AppState

    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerSection

            Divider()

            // Content
            contentSection
                .padding()

            Divider()

            // Buttons
            buttonSection
                .padding()
        }
        .frame(width: 300)
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack {
            Text("Claude Usage")
                .font(.headline)
                .fontWeight(.semibold)

            Spacer()

            if let email = state.currentSnapshot?.accountEmail {
                Text(email)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .padding()
    }

    // MARK: - Content

    @ViewBuilder
    private var contentSection: some View {
        switch state.loadingState {
        case .loading:
            loadingView
        case .error(let error):
            ErrorView(error: error)
        case .idle:
            if let snapshot = state.currentSnapshot {
                usageMetricsView(snapshot: snapshot)
            } else {
                emptyStateView
            }
        }
    }

    private var loadingView: some View {
        VStack(spacing: 12) {
            ProgressView()
                .controlSize(.regular)
            Text("Fetching usage data...")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }

    private var emptyStateView: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.bar.doc.horizontal")
                .font(.largeTitle)
                .foregroundStyle(.secondary)

            Text("No usage data")
                .font(.subheadline)
                .fontWeight(.medium)

            Text("Click Refresh to load your Claude usage")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }

    private func usageMetricsView(snapshot: UsageSnapshot) -> some View {
        VStack(spacing: 16) {
            // 5-hour session
            MetricRow(
                title: "Current Session (5h)",
                window: snapshot.session5Hour
            )

            // Weekly usage (if available)
            if let weekly = snapshot.weeklyAllModels {
                MetricRow(
                    title: "Current Week",
                    window: weekly
                )
            }
        }
    }

    // MARK: - Buttons

    private var buttonSection: some View {
        HStack(spacing: 12) {
            // Refresh button
            Button(action: {
                Task { await state.refresh() }
            }) {
                HStack(spacing: 6) {
                    if state.isLoading {
                        ProgressView()
                            .controlSize(.small)
                    } else {
                        Image(systemName: "arrow.clockwise")
                    }
                    Text("Refresh")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(state.isLoading)

            // Quit button
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .buttonStyle(.bordered)
            .frame(maxWidth: .infinity)
        }
    }
}

#Preview("Loading") {
    let state = AppState(logger: .init(label: "preview"))
    state.loadingState = .loading
    return UsagePopoverView(state: state)
}

#Preview("With Data") {
    let state = AppState(logger: .init(label: "preview"))
    state.currentSnapshot = UsageSnapshot(
        session5Hour: RateWindow(
            usedPercent: 45,
            resetsAt: Date().addingTimeInterval(3600 * 2.5)
        ),
        weeklyAllModels: RateWindow(
            usedPercent: 62,
            resetsAt: Date().addingTimeInterval(3600 * 24 * 3)
        )
    )
    return UsagePopoverView(state: state)
}

#Preview("Error") {
    let state = AppState(logger: .init(label: "preview"))
    state.loadingState = .error(.webAPINoSessionKey)
    return UsagePopoverView(state: state)
}

#Preview("Empty") {
    UsagePopoverView(state: AppState(logger: .init(label: "preview")))
}
