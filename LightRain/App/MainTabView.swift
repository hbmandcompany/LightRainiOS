import SwiftUI
import UIKit

struct MainTabView: View {
    @Environment(\.readAPIService) private var api
    @State private var selectedTab = 0
    @State private var safariSheet: SafariSheetItem?

    var body: some View {
        TabView(selection: $selectedTab) {
            PortfolioView(api: api)
                .tabItem { Label("Portfolio", systemImage: "square.grid.2x2") }
                .tag(0)

            AnalyticsView(api: api)
                .tabItem { Label("Analytics", systemImage: "chart.xyaxis.line") }
                .tag(1)

            OracleIntegrityView(api: api)
                .tabItem { Label("Oracle", systemImage: "checkmark.shield") }
                .tag(2)

            AlertsActivityView(api: api)
                .tabItem { Label("Alerts", systemImage: "bell") }
                .tag(3)
        }
        .tint(Color.lrInk)
        .onAppear(perform: configureTabBarChrome)
        .onOpenURL(perform: handleDeepLink)
        .sheet(item: $safariSheet) { item in
            SafariView(url: item.url)
        }
    }

    private func configureTabBarChrome() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.lrElevated)
        appearance.shadowColor = UIColor(Color.lrHairline)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    private func handleDeepLink(_ url: URL) {
        guard let dest = DeepLinkRouter.parse(url: url) else { return }
        switch dest {
        case .transaction(let hash):
            safariSheet = SafariSheetItem(url: DeepLinkRouter.basescanURL(forTx: hash))
        case .strategy, .position:
            selectedTab = 0
        }
    }
}

private struct SafariSheetItem: Identifiable {
    let id = UUID()
    let url: URL
}
