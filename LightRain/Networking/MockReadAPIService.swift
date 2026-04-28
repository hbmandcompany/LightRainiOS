import Foundation

/// Deterministic mock feed for design and offline demos. Swappable with a thin GraphQL mapper
/// that hydrates the same `ReadModel` types from the Lightra Read API.
final class MockReadAPIService: ReadAPIService, @unchecked Sendable {
    func fetchPortfolioSnapshot() async throws -> PortfolioSnapshot {
        try await Task.sleep(nanoseconds: 280_000_000)
        let now = Date()
        let summary = PortfolioSummary(
            totalNotionalExposureUsd: 148_200_431.77,
            totalCreditDrawnUsd: 42_905_120.00,
            aggregateHealthFactor: 1.42,
            realizedPnL24hUsd: -312_884.55
        )
        let positions: [CreditPosition] = [
            CreditPosition(
                id: "cp-weth-usdc-1",
                collateralSymbol: "WETH",
                collateralAmount: 12_450,
                debtSymbol: "USDC",
                debtAmountUsd: 18_200_000,
                healthFactor: 1.38,
                distanceToLiquidationBps: 184,
                openedAt: now.addingTimeInterval(-86400 * 41),
                vaultLabel: "LR-BASE-CREDIT-01"
            ),
            CreditPosition(
                id: "cp-cbbtc-usdc-2",
                collateralSymbol: "cbBTC",
                collateralAmount: 195.4,
                debtSymbol: "USDC",
                debtAmountUsd: 12_050_000,
                healthFactor: 1.51,
                distanceToLiquidationBps: 312,
                openedAt: now.addingTimeInterval(-86400 * 12),
                vaultLabel: "LR-BASE-CREDIT-02"
            ),
            CreditPosition(
                id: "cp-eth-lusd-3",
                collateralSymbol: "WETH",
                collateralAmount: 4_120,
                debtSymbol: "LUSD",
                debtAmountUsd: 6_880_000,
                healthFactor: 1.22,
                distanceToLiquidationBps: 96,
                openedAt: now.addingTimeInterval(-86400 * 5),
                vaultLabel: "LR-BASE-CREDIT-03"
            )
        ]
        let strategies: [StrategyExposure] = [
            StrategyExposure(
                id: "st-basis-l2",
                name: "Basis Roll — Base L2",
                deployedNotionalUsd: 62_400_000,
                realizedPnLUsd: 1_020_400,
                unrealizedPnLUsd: -240_100,
                riskScore: 38,
                book: "Relative Value"
            ),
            StrategyExposure(
                id: "st-hedged-yield",
                name: "Hedged Yield Arb",
                deployedNotionalUsd: 28_900_000,
                realizedPnLUsd: 402_800,
                unrealizedPnLUsd: 88_400,
                riskScore: 44,
                book: "Carry"
            ),
            StrategyExposure(
                id: "st-oracle-neutral",
                name: "PIOL-Neutral Volatility",
                deployedNotionalUsd: 19_200_000,
                realizedPnLUsd: -120_500,
                unrealizedPnLUsd: 12_900,
                riskScore: 52,
                book: "Quant"
            )
        ]
        let executions: [ExecutionLog] = [
            ExecutionLog(
                id: "ex-1",
                timestamp: now.addingTimeInterval(-3600 * 2.2),
                type: "TWAP Exit",
                notionalUsd: 4_200_000,
                pnlImpactUsd: -84_200,
                txHash: "0x8f3a2c1d9e4b7a6f5c0d8e1b2a3948576c4d3e2f1a0b9c8d7e6f5049382716",
                venue: "Base — Aerodrome"
            ),
            ExecutionLog(
                id: "ex-2",
                timestamp: now.addingTimeInterval(-3600 * 5.5),
                type: "Roll",
                notionalUsd: 12_800_000,
                pnlImpactUsd: 210_400,
                txHash: "0x1a0b9c8d7e6f5049382716a5b4c3d2e1f0a9b8c7d6e5f4039281706a5b4c3d",
                venue: "Base — Uniswap v3"
            ),
            ExecutionLog(
                id: "ex-3",
                timestamp: now.addingTimeInterval(-3600 * 9.1),
                type: "Hedge Rebalance",
                notionalUsd: 6_050_000,
                pnlImpactUsd: -19_800,
                txHash: "0xdeadbeefcafebabe0123456789abcdef0123456789abcdef0123456789abcd",
                venue: "OTC — RFQ"
            )
        ]
        let assets: [AssetExposure] = [
            AssetExposure(symbol: "ETH", netNotionalUsd: 54_200_000, hedgeRatio: 0.91),
            AssetExposure(symbol: "BTC", netNotionalUsd: 31_400_000, hedgeRatio: 0.88),
            AssetExposure(symbol: "USDC", netNotionalUsd: -12_800_000, hedgeRatio: 1.00),
            AssetExposure(symbol: "LUSD", netNotionalUsd: -6_900_000, hedgeRatio: 0.99)
        ]
        return PortfolioSnapshot(
            asOf: now,
            summary: summary,
            creditPositions: positions,
            strategyExposures: strategies,
            recentExecutions: executions,
            netExposureByAsset: assets
        )
    }

    func fetchAnalyticsDashboard() async throws -> AnalyticsDashboard {
        try await Task.sleep(nanoseconds: 220_000_000)
        let attribution = StrategyAttribution(
            alpha: 0.042,
            beta: 0.18,
            slippageBps: 3.2,
            gasDragBps: 1.1,
            sharpe: 1.86,
            sortino: 2.34,
            informationRatio: 0.79
        )
        let risk = RiskOverview(
            var95Usd: 3_420_000,
            expectedShortfallUsd: 5_100_000,
            leverageMultiple: 1.28,
            cohorts: [
                CohortRiskRow(cohort: "L2 Basis", exposureUsd: 62_400_000, stressLossUsd: 2_100_000),
                CohortRiskRow(cohort: "Carry", exposureUsd: 28_900_000, stressLossUsd: 980_000),
                CohortRiskRow(cohort: "Quant", exposureUsd: 19_200_000, stressLossUsd: 1_240_000)
            ]
        )
        let pnl: [PnLBreakdownRow] = [
            PnLBreakdownRow(bucket: "Execution alpha", amountUsd: 812_000),
            PnLBreakdownRow(bucket: "Funding / carry", amountUsd: 240_000),
            PnLBreakdownRow(bucket: "Gas & priority fees", amountUsd: -88_000),
            PnLBreakdownRow(bucket: "Oracle / model drift", amountUsd: -124_000)
        ]
        let backtests: [BacktestSummary] = [
            BacktestSummary(id: "bt-1", label: "2023–2025 stress lanes", horizonDays: 730, maxDrawdownPct: -8.4, cagrPct: 11.2, hitRatePct: 58.4),
            BacktestSummary(id: "bt-2", label: "L2 liquidity shock", horizonDays: 180, maxDrawdownPct: -5.1, cagrPct: 6.8, hitRatePct: 54.9)
        ]
        return AnalyticsDashboard(
            generatedAt: Date(),
            attribution: attribution,
            riskOverview: risk,
            pnlBreakdown: pnl,
            backtestSummaries: backtests
        )
    }

    func fetchOracleDashboard() async throws -> OracleDashboard {
        try await Task.sleep(nanoseconds: 200_000_000)
        let attestations: [AttestationRecord] = [
            AttestationRecord(
                id: "at-1",
                eventType: "Large execution — TWAP Exit",
                confidence: 0.94,
                attestedAt: Date().addingTimeInterval(-3600 * 3),
                anchorRef: "PIOL-BASE-ATTEST-9F2A"
            ),
            AttestationRecord(
                id: "at-2",
                eventType: "Oracle deviation check",
                confidence: 0.88,
                attestedAt: Date().addingTimeInterval(-3600 * 11),
                anchorRef: "PIOL-ORACLE-CHK-441B"
            )
        ]
        let audit: [AuditTrailSignal] = [
            AuditTrailSignal(
                id: "au-1",
                label: "Snowflake risk cube reconciliation",
                verified: true,
                cryptographicSignal: "sha256:1f3c…b2aa",
                observedAt: Date().addingTimeInterval(-120)
            ),
            AuditTrailSignal(
                id: "au-2",
                label: "Mongo read-model parity vs. Base indexer",
                verified: true,
                cryptographicSignal: "sha256:90de…c11f",
                observedAt: Date().addingTimeInterval(-840)
            ),
            AuditTrailSignal(
                id: "au-3",
                label: "Model cohort drift sentinel",
                verified: false,
                cryptographicSignal: "pending",
                observedAt: Date().addingTimeInterval(-3600 * 6)
            )
        ]
        return OracleDashboard(
            updatedAt: Date(),
            globalIntegrityScore: 0.927,
            reconciliationStatus: .aligned,
            attestations: attestations,
            auditTrail: audit
        )
    }

    func fetchAlertsFeed() async throws -> [RiskAlert] {
        try await Task.sleep(nanoseconds: 150_000_000)
        [
            RiskAlert(
                id: "al-1",
                severity: .critical,
                title: "Health factor compression — LR-BASE-CREDIT-03",
                detail: "Distance to liquidation 96 bps vs. policy 120 bps.",
                firedAt: Date().addingTimeInterval(-600),
                relatedEntityId: "cp-eth-lusd-3"
            ),
            RiskAlert(
                id: "al-2",
                severity: .warning,
                title: "Oracle deviation — ETH/USD",
                detail: "PIOL confidence band exceeded for 2 consecutive intervals.",
                firedAt: Date().addingTimeInterval(-3600 * 2),
                relatedEntityId: nil
            ),
            RiskAlert(
                id: "al-3",
                severity: .info,
                title: "Large execution observed",
                detail: "TWAP Exit 4.2M notional — see execution log.",
                firedAt: Date().addingTimeInterval(-3600 * 3),
                relatedEntityId: "ex-1"
            )
        ]
    }

    func fetchAuditLog(limit: Int) async throws -> [AuditLogEntry] {
        try await Task.sleep(nanoseconds: 120_000_000)
        let now = Date()
        return (0 ..< min(limit, 40)).map { i in
            AuditLogEntry(
                id: "audit-\(i)",
                timestamp: now.addingTimeInterval(-Double(i) * 420),
                actor: i % 3 == 0 ? "risk-bot" : "ops-analyst",
                action: ["viewed_runbook", "exported_report", "acknowledged_alert", "filtered_feed"][i % 4],
                context: "read-api / mobile session \(1000 + i)"
            )
        }
    }
}
