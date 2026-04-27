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

    private var allLimitsHiddenView: some View {
        VStack(spacing: 8) {
            Image(systemName: "eye.slash")
                .font(.title2)
                .foregroundStyle(.secondary)
            Text("All limits hidden")
                .font(.subheadline)
                .fontWeight(.medium)
            Text("Enable a limit in Settings…")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }

    private func usageMetricsView(snapshot: UsageSnapshot) -> some View {
        let prefs = state.prefs
        let showSession = prefs.showSession
        let showWeekly = prefs.showWeekly && snapshot.weeklyAllModels != nil
        let showDesign = prefs.showDesign
        let anyVisible = showSession || showWeekly || showDesign

        return Group {
            if !anyVisible {
                allLimitsHiddenView
            } else {
                VStack(spacing: 16) {
                    if showSession {
                        MetricRow(
                            title: "Current Session (5h)",
                            window: snapshot.session5Hour
                        )
                    }
                    if showWeekly, let weekly = snapshot.weeklyAllModels {
                        MetricRow(
                            title: "Current Week",
                            window: weekly
                        )
                    }
                    if showDesign {
                        designComingSoonRow
                    }
                }
            }
        }
    }

    private var designComingSoonRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Text("Design")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                Text("Coming soon")
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.secondary.opacity(0.18), in: Capsule())
                    .foregroundStyle(.secondary)
            }
            ProgressBar(percent: 0)
                .opacity(0.4)
            Text("—")
                .font(.caption)
                .foregroundStyle(.secondary)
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
