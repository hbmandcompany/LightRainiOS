import Foundation

struct AnalyticsDashboard: ReadModel, Identifiable {
    var id: String { "analytics-\(generatedAt.timeIntervalSince1970)" }
    var generatedAt: Date
    var attribution: StrategyAttribution
    var riskOverview: RiskOverview
    var pnlBreakdown: [PnLBreakdownRow]
    var backtestSummaries: [BacktestSummary]
}

struct StrategyAttribution: ReadModel {
    var alpha: Decimal
    var beta: Decimal
    var slippageBps: Decimal
    var gasDragBps: Decimal
    var sharpe: Decimal
    var sortino: Decimal
    var informationRatio: Decimal
}

struct RiskOverview: ReadModel {
    var var95Usd: Decimal
    var expectedShortfallUsd: Decimal
    var leverageMultiple: Decimal
    var cohorts: [CohortRiskRow]
}

struct CohortRiskRow: ReadModel, Identifiable {
    var id: String { cohort }
    var cohort: String
    var exposureUsd: Decimal
    var stressLossUsd: Decimal
}

struct PnLBreakdownRow: ReadModel, Identifiable {
    var id: String { bucket }
    var bucket: String
    var amountUsd: Decimal
}

struct BacktestSummary: ReadModel, Identifiable {
    var id: String
    var label: String
    var horizonDays: Int
    var maxDrawdownPct: Decimal
    var cagrPct: Decimal
    var hitRatePct: Decimal
}
