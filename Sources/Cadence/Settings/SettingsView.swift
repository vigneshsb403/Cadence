import SwiftUI

struct SettingsView: View {
    @Bindable var prefs: Preferences

    var body: some View {
        ZStack(alignment: .top) {
            LightSkyBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    identityHeader
                        .padding(.horizontal, 18)
                        .padding(.top, 28)
                        .padding(.bottom, 6)

                    SectionLabel("Limits")
                    SettingsCard {
                        SettingsRow(
                            label: "Show All Limits",
                            sub: "Master menu-bar switch",
                            toggle: Binding(
                                get: { prefs.showAllLimits },
                                set: { newValue in
                                    prefs.showAllLimits = newValue
                                    if !newValue {
                                        prefs.showWeekly = false
                                        prefs.showSession = false
                                        prefs.showDesign = false
                                    }
                                }
                            )
                        )
                        SettingsDivider()
                        SettingsRow(
                            label: "Weekly Usage",
                            sub: "Remaining quota this week",
                            indent: true,
                            toggle: $prefs.showWeekly
                        )
                        SettingsDivider()
                        SettingsRow(
                            label: "5-Hour Session",
                            sub: "Resets every 5 hours",
                            indent: true,
                            toggle: $prefs.showSession
                        )
                        SettingsDivider()
                        SettingsRow(
                            label: "Design",
                            sub: "Claude design feature limit",
                            indent: true,
                            toggle: $prefs.showDesign
                        )
                    }

                    SectionLabel("Notifications")
                    SettingsCard {
                        SettingsRow(
                            label: "Enable Alerts",
                            sub: "Warn when limits are low",
                            toggle: $prefs.enableAlerts
                        )
                        SettingsDivider()
                        SettingsRow(
                            label: "Weekly Warning",
                            sub: "Alert at 20% remaining",
                            indent: true,
                            toggle: $prefs.weeklyWarning
                        )
                        SettingsDivider()
                        SettingsRow(
                            label: "Session Warning",
                            sub: "Alert at 30 min remaining",
                            indent: true,
                            toggle: $prefs.sessionWarning
                        )
                    }

                    SectionLabel("System")
                    SettingsCard {
                        SettingsRow(
                            label: "Launch at Login",
                            sub: "Start Cadence with macOS",
                            toggle: $prefs.launchAtLogin
                        )
                    }

                    Spacer(minLength: 18)

                    footer
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 18)
                        .padding(.bottom, 22)
                        .padding(.top, 10)
                }
            }
            .background(.ultraThinMaterial)
        }
        .frame(width: 440, height: 600)
    }

    private var identityHeader: some View {
        HStack(spacing: 14) {
            CadenceLogo()

            VStack(alignment: .leading, spacing: 2) {
                Text("Cadence")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.primary)
                Text("v\(AppInfo.version)")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }

    private var footer: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Text("Made with")
                Text("🩵")
                Text("by \(AppInfo.author)")
            }
            .font(.system(size: 11))
            .foregroundStyle(.secondary)

            Text("Not affiliated with Anthropic in any way.")
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
                .opacity(0.7)
        }
    }
}

// MARK: - Logo

struct CadenceLogo: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 46, height: 46)
                .shadow(color: .black.opacity(shadowOpacity), radius: 16, x: 0, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(highlightStroke, lineWidth: 0.5)
                )

            Image(systemName: "timer")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(iconColor)
        }
    }

    private var gradientColors: [Color] {
        switch colorScheme {
        case .dark:
            return [
                Color(red: 0x1a/255, green: 0x2a/255, blue: 0x44/255),
                Color(red: 0x05/255, green: 0x0b/255, blue: 0x1a/255),
            ]
        default:
            return [
                Color(red: 0x2e/255, green: 0xa8/255, blue: 0xf0/255),
                Color(red: 0x11/255, green: 0x58/255, blue: 0xc7/255),
            ]
        }
    }

    private var iconColor: Color {
        colorScheme == .dark
            ? Color(red: 0x9e/255, green: 0xd6/255, blue: 1.0)
            : .white
    }

    private var shadowOpacity: Double { colorScheme == .dark ? 0.55 : 0.22 }

    private var highlightStroke: Color {
        colorScheme == .dark
            ? Color.white.opacity(0.10)
            : Color.white.opacity(0.18)
    }
}

// MARK: - Cards / Rows

struct SettingsCard<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            content()
        }
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
        .padding(.horizontal, 14)
        .padding(.bottom, 14)
    }
}

struct SettingsRow: View {
    let label: String
    let sub: String
    var indent: Bool = false
    @Binding var toggle: Bool

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 13))
                    .foregroundStyle(.primary)
                Text(sub)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Toggle("", isOn: $toggle)
                .labelsHidden()
                .controlSize(.small)
                .toggleStyle(.switch)
                .tint(Color(red: 0x1a/255, green: 0x7c/255, blue: 1.0))
        }
        .padding(.vertical, 10)
        .padding(.leading, indent ? 28 : 16)
        .padding(.trailing, 16)
    }
}

struct SettingsDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.primary.opacity(0.07))
            .frame(height: 1)
            .padding(.horizontal, 16)
    }
}

struct SectionLabel: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 10.5, weight: .semibold))
            .tracking(0.9)
            .foregroundStyle(.secondary)
            .padding(.top, 14)
            .padding(.bottom, 5)
            .padding(.horizontal, 16)
    }
}

// MARK: - App Info

enum AppInfo {
    static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.2"
    }
    static let author = "Vignesh S B"
}
