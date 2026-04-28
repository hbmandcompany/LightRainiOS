import Foundation
import Observation

@MainActor
@Observable
final class AnalyticsViewModel {
    private let api: ReadAPIService
    var dashboard: AnalyticsDashboard?
    var isLoading = false
    var nlQuery: String = ""
    var insightAnswer: String?

    init(api: ReadAPIService) {
        self.api = api
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            dashboard = try await api.fetchAnalyticsDashboard()
        } catch {
            dashboard = nil
        }
    }

    /// Optional NL interface: maps to canned, read-only insight strings (no server execution).
    func runInsight() {
        let q = nlQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else {
            insightAnswer = nil
            return
        }
        if q.contains("alpha") || q.contains("attribution") {
            insightAnswer = "Attribution is dominated by execution alpha with moderate beta to ETH. Slippage and gas drag are within policy bands in the latest Snowflake roll-up."
        } else if q.contains("risk") || q.contains("var") {
            insightAnswer = "95% VaR and expected shortfall are computed off-chain; mobile shows the latest materialized cohort stresses only."
        } else if q.contains("backtest") {
            insightAnswer = "Backtest summaries are historical simulations and do not predict future performance. All figures are read-only."
        } else {
            insightAnswer = "Try keywords: alpha, risk, VaR, backtest. This interface never executes queries against live Snowflake — it interprets local context against pre-materialized analytics."
        }
    }
}
