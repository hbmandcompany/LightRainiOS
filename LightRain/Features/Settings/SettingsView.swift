import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("requireBiometric") private var requireBiometric = true
    @AppStorage("lr_appearance") private var appearanceRaw = "dark"
    @State private var apiReachable = true

    private var appVersion: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "—"
        return "\(v) (\(b))"
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Appearance") {
                    Picker("Theme", selection: $appearanceRaw) {
                        Text("Dark").tag("dark")
                        Text("Light").tag("light")
                        Text("System").tag("system")
                    }
                    .pickerStyle(.segmented)
                    Text("Default is dark, matching the Lightra institutional surface.")
                        .font(LightRainTheme.FontStyle.caption())
                        .foregroundStyle(Color.lrInkSecondary)
                }
                Section("Security") {
                    Toggle("Require Face ID / Touch ID", isOn: $requireBiometric)
                    Text("Biometrics protect on-device readouts only. LightRain cannot sign transactions or move funds.")
                        .font(LightRainTheme.FontStyle.caption())
                        .foregroundStyle(Color.lrInkSecondary)
                        .listRowInsets(EdgeInsets())
                }
                Section("Read API") {
                    HStack {
                        Text("Connection")
                        Spacer()
                        Text(apiReachable ? "Mock feed (dev)" : "Unreachable")
                            .foregroundStyle(Color.lrInkSecondary)
                    }
                    Text("Production uses authenticated, rate-limited HTTPS + GraphQL + WebSocket against the Lightra Read API. This build ships with a local mock for UI development.")
                        .font(LightRainTheme.FontStyle.caption())
                        .foregroundStyle(Color.lrInkSecondary)
                }
                Section("Legal & operator") {
                    Link("Lightra — lightra.in", destination: URL(string: "https://www.lightra.in")!)
                    Text("Operated by Hated By Many LLC.")
                        .font(LightRainTheme.FontStyle.caption())
                        .foregroundStyle(Color.lrInkSecondary)
                }
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(appVersion)
                            .font(LightRainTheme.FontStyle.mono(13))
                            .foregroundStyle(Color.lrInkSecondary)
                    }
                    Text(ReadOnlyArchitecture.charter)
                        .font(LightRainTheme.FontStyle.caption())
                        .foregroundStyle(Color.lrInkSecondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.lrBackground)
            .listRowBackground(Color.lrElevated)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
