import Foundation

struct PortfolioSnapshot: ReadModel, Identifiable {
    var id: String { "portfolio-snapshot-\(asOf.timeIntervalSince1970)" }
    var asOf: Date
    var summary: PortfolioSummary
    var creditPositions: [CreditPosition]
    var strategyExposures: [StrategyExposure]
    var recentExecutions: [ExecutionLog]
    var netExposureByAsset: [AssetExposure]
}

struct PortfolioSummary: ReadModel {
    /// USD notional across strategies and credit.
    var totalNotionalExposureUsd: Decimal
    var totalCreditDrawnUsd: Decimal
    var aggregateHealthFactor: Decimal
    var realizedPnL24hUsd: Decimal
}

struct CreditPosition: ReadModel, Identifiable {
    var id: String
    var collateralSymbol: String
    var collateralAmount: Decimal
    var debtSymbol: String
    var debtAmountUsd: Decimal
    var healthFactor: Decimal
    var distanceToLiquidationBps: Int
    var openedAt: Date
    var vaultLabel: String
}

struct StrategyExposure: ReadModel, Identifiable {
    var id: String
    var name: String
    var deployedNotionalUsd: Decimal
    var realizedPnLUsd: Decimal
    var unrealizedPnLUsd: Decimal
    var riskScore: Int
    var book: String
}

struct ExecutionLog: ReadModel, Identifiable {
    var id: String
    var timestamp: Date
    var type: String
    var notionalUsd: Decimal
    var pnlImpactUsd: Decimal
    var txHash: String
    var venue: String
}

struct AssetExposure: ReadModel, Identifiable {
    var id: String { symbol }
    var symbol: String
    var netNotionalUsd: Decimal
    var hedgeRatio: Decimal
}
