import SwiftUI

struct CreditPositionDetailSheet: View {
    let position: CreditPosition
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    HairlineDivider()
                    grid
                    lifecycle
                    HairlineDivider()
                    risk
                }
                .padding(20)
            }
            .background(Color.lrBackground)
            .navigationTitle("Credit position")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(Color.lrInk)
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(position.vaultLabel)
                .font(LightRainTheme.FontStyle.title())
            Text(position.id)
                .font(LightRainTheme.FontStyle.mono(12))
                .foregroundStyle(Color.lrInkSecondary)
        }
    }

    private var grid: some View {
        VStack(spacing: 0) {
            row("Collateral", "\(position.collateralAmount.lrPlainString()) \(position.collateralSymbol)")
            row("Debt (USD)", position.debtAmountUsd.lrCurrencyString())
            row("Health factor", position.healthFactor.lrPlainString(fractionDigits: 3))
            row("Distance to liq.", "\(position.distanceToLiquidationBps) bps")
        }
    }

    private func row(_ k: String, _ v: String) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(k.uppercased())
                    .font(LightRainTheme.FontStyle.caption())
                    .foregroundStyle(Color.lrInkSecondary)
                Spacer()
                Text(v)
                    .font(LightRainTheme.FontStyle.monoStrong())
            }
            .padding(.vertical, 10)
            HairlineDivider()
        }
    }

    private var lifecycle: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Lifecycle")
                .font(LightRainTheme.FontStyle.headline())
            Text("Opened \(position.openedAt.formatted(date: .abbreviated, time: .shortened))")
                .font(LightRainTheme.FontStyle.body())
            Text(
                "Read-only lifecycle metadata is materialized by the Lightra Read API from Base indexer state and Snowflake risk snapshots. No execution or liquidation controls are exposed in LightRain."
            )
            .font(LightRainTheme.FontStyle.caption())
            .foregroundStyle(Color.lrInkSecondary)
        }
    }

    private var risk: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("On-chain trace")
                .font(LightRainTheme.FontStyle.headline())
            Text("Vault events and health factor telemetry are attested via PIOL where applicable. Use BaseScan for raw transaction inspection.")
                .font(LightRainTheme.FontStyle.caption())
                .foregroundStyle(Color.lrInkSecondary)
            Link(destination: URL(string: "https://www.lightra.in")!) {
                Text("lightra.in")
                    .font(LightRainTheme.FontStyle.body())
            }
        }
    }
}

struct StrategyDetailSheet: View {
    let strategy: StrategyExposure
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(strategy.name)
                            .font(LightRainTheme.FontStyle.title())
                        Text(strategy.book.uppercased())
                            .font(LightRainTheme.FontStyle.caption())
                            .foregroundStyle(Color.lrInkSecondary)
                            .tracking(0.8)
                    }
                    HairlineDivider()
                    VStack(spacing: 0) {
                        metricRow("Deployed notional", strategy.deployedNotionalUsd.lrCurrencyString())
                        metricRow("Realized P&L", strategy.realizedPnLUsd.lrCurrencyString())
                        metricRow("Unrealized P&L", strategy.unrealizedPnLUsd.lrCurrencyString())
                        metricRow("Risk score", "\(strategy.riskScore)")
                    }
                    Text(
                        "Strategy attribution and cohort tagging are pre-computed in Snowflake and served read-only from MongoDB via the Lightra Read API."
                    )
                    .font(LightRainTheme.FontStyle.caption())
                    .foregroundStyle(Color.lrInkSecondary)
                }
                .padding(20)
            }
            .background(Color.lrBackground)
            .navigationTitle("Strategy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private func metricRow(_ title: String, _ value: String) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(title.uppercased())
                    .font(LightRainTheme.FontStyle.caption())
                    .foregroundStyle(Color.lrInkSecondary)
                Spacer()
                Text(value)
                    .font(LightRainTheme.FontStyle.monoStrong())
            }
            .padding(.vertical, 10)
            HairlineDivider()
        }
    }
}

struct ExecutionDetailSheet: View {
    let execution: ExecutionLog
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(execution.type)
                            .font(LightRainTheme.FontStyle.title())
                        Text(execution.timestamp.formatted(date: .complete, time: .standard))
                            .font(LightRainTheme.FontStyle.caption())
                            .foregroundStyle(Color.lrInkSecondary)
                    }
                    HairlineDivider()
                    VStack(spacing: 0) {
                        metricRow("Notional", execution.notionalUsd.lrCurrencyString())
                        metricRow("P&L impact", execution.pnlImpactUsd.lrCurrencyString())
                        metricRow("Venue", execution.venue)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Transaction hash")
                            .font(LightRainTheme.FontStyle.caption())
                            .foregroundStyle(Color.lrInkSecondary)
                        Text(execution.txHash)
                            .font(LightRainTheme.FontStyle.mono(12))
                            .textSelection(.enabled)
                        Link("View on BaseScan", destination: DeepLinkRouter.basescanURL(forTx: execution.txHash))
                            .font(LightRainTheme.FontStyle.body())
                    }
                }
                .padding(20)
            }
            .background(Color.lrBackground)
            .navigationTitle("Execution")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private func metricRow(_ title: String, _ value: String) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .top) {
                Text(title.uppercased())
                    .font(LightRainTheme.FontStyle.caption())
                    .foregroundStyle(Color.lrInkSecondary)
                Spacer()
                Text(value)
                    .font(LightRainTheme.FontStyle.monoStrong())
                    .multilineTextAlignment(.trailing)
            }
            .padding(.vertical, 10)
            HairlineDivider()
        }
    }
}
