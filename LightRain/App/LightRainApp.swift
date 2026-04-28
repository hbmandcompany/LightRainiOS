import SwiftUI

@main
struct LightRainApp: App {
    @StateObject private var pushRegistrar = PushNotificationRegistrar()

    init() {
        ReadOnlyArchitecture.assertCharterAcknowledged()
        BackgroundRefreshScheduler.register()
    }

    var body: some Scene {
        WindowGroup {
            AppShellView()
                .environmentObject(pushRegistrar)
                .environment(\.readAPIService, AppReadAPI.shared)
        }
    }
}

/// Hosts scene lifecycle and appearance so `AppRootView` stays focused on biometrics and tabs.
private struct AppShellView: View {
    @AppStorage("lr_appearance") private var appearanceRaw = "dark"
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        AppRootView()
            .preferredColorScheme(resolvedScheme)
            .onChange(of: scenePhase) { _, phase in
                if phase == .active {
                    BackgroundRefreshScheduler.schedule()
                }
            }
    }

    private var resolvedScheme: ColorScheme? {
        switch appearanceRaw {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }
}
