import SwiftUI

struct AppRootView: View {
    @AppStorage("requireBiometric") private var requireBiometric = true
    @State private var unlocked = false

    var body: some View {
        ZStack {
            if !requireBiometric || unlocked {
                MainTabView()
                    .transition(.opacity.animation(LightRainTheme.standardCurve))
            } else {
                lockGate
            }
        }
        .animation(LightRainTheme.standardCurve, value: unlocked)
        .task {
            await evaluateGate()
        }
    }

    private var lockGate: some View {
        VStack(spacing: 28) {
            VStack(spacing: 8) {
                Text("LightRain")
                    .font(LightRainTheme.FontStyle.display(34))
                Text("Lightra read-only observability")
                    .font(LightRainTheme.FontStyle.caption())
                    .foregroundStyle(Color.lrInkSecondary)
                    .tracking(1.2)
            }
            Text(
                "Institutional portfolio telemetry, analytics, and integrity signals. No execution, no custody, no state mutation — ever."
            )
            .font(LightRainTheme.FontStyle.body())
            .foregroundStyle(Color.lrInkSecondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 12)

            Button {
                Task { await evaluateGate() }
            } label: {
                Text("Unlock with Face ID / Touch ID")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.lrInk)
            .foregroundStyle(Color.lrBackground)
            .padding(.horizontal, 24)

            Link("www.lightra.in", destination: URL(string: "https://www.lightra.in")!)
                .font(LightRainTheme.FontStyle.caption())

            Text("Hated By Many LLC")
                .font(LightRainTheme.FontStyle.caption())
                .foregroundStyle(Color.lrHairline)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.lrBackground)
    }

    private func evaluateGate() async {
        if !requireBiometric {
            unlocked = true
            return
        }
        if !BiometricAuthService.deviceSupportsBiometrics() {
            unlocked = true
            return
        }
        let service = BiometricAuthService()
        do {
            unlocked = try await service.authenticate(
                reason: "Authenticate to view sensitive read-only Lightra data on this device."
            )
        } catch {
            unlocked = false
        }
    }
}
