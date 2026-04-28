import Charts
import SwiftUI

struct AnalyticsView: View {
    @State private var model: AnalyticsViewModel

    init(api: ReadAPIService) {
        _model = State(wrappedValue: AnalyticsViewModel(api: api))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    nlSection
                    if let d = model.dashboard {
                        attributionBlock(d.attribution)
                        riskBlock(d.riskOverview)
                        pnlChart(rows: d.pnlBreakdown)
                        backtests(d.backtestSummaries)
                    } else if model.isLoading {
                        ProgressView().tint(Color.lrInk).frame(maxWidth: .infinity)
                    } else {
                        Text("Analytics unavailable")
                            .foregroundStyle(Color.lrInkSecondary)
                    }
                }
                .padding(16)
                .padding(.bottom, 32)
            }
            .navigationTitle("Analytics")
            .refreshable { await model.load() }
            .task { await model.load() }
        }
        .lrScreenChrome()
    }

    private var nlSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            LRTableSectionHeader(title: "Natural language (read-only)")
            TextField("Ask about attribution, risk, backtests…", text: $model.nlQuery, axis: .vertical)
                .textFieldStyle(.plain)
                .font(LightRainTheme.FontStyle.body())
                .padding(12)
                .background(Color.lrElevated)
                .overlay(
                    RoundedRectangle(cornerRadius: 2)
                        .stroke(Color.lrHairline, lineWidth: LightRainTheme.hairline)
                )
            Button("Interpret locally") {
                model.runInsight()
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.lrInk)
            .foregroundStyle(Color.lrBackground)
            if let insight = model.insightAnswer {
                Text(insight)
                    .font(LightRainTheme.FontStyle.caption())
                    .foregroundStyle(Color.lrInkSecondary)
                    .padding(.top, 4)
            }
        }
    }

    private func attributionBlock(_ a: StrategyAttribution) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            LRTableSectionHeader(title: "Performance attribution")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                statTile("Alpha", a.alpha.lrPlainString(fractionDigits: 3))
                statTile("Beta", a.beta.lrPlainString(fractionDigits: 3))
                statTile("Slippage (bps)", a.slippageBps.lrPlainString(fractionDigits: 1))
                statTile("Gas drag (bps)", a.gasDragBps.lrPlainString(fractionDigits: 1))
                statTile("Sharpe", a.sharpe.lrPlainString(fractionDigits: 2))
                statTile("Sortino", a.sortino.lrPlainString(fractionDigits: 2))
                statTile("Info ratio", a.informationRatio.lrPlainString(fractionDigits: 2))
            }
        }
    }

    private func statTile(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased())
                .font(LightRainTheme.FontStyle.caption())
                .foregroundStyle(Color.lrInkSecondary)
            Text(value)
                .font(LightRainTheme.FontStyle.monoStrong())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.lrElevated)
        .overlay(
            RoundedRectangle(cornerRadius: 2)
                .stroke(Color.lrHairline, lineWidth: LightRainTheme.hairline)
        )
    }

    private func riskBlock(_ r: RiskOverview) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            LRTableSectionHeader(title: "Risk overview")
            VStack(spacing: 0) {
                riskRow("95% VaR (USD)", r.var95Usd.lrCurrencyString(fractionDigits: 0))
                riskRow("Expected shortfall", r.expectedShortfallUsd.lrCurrencyString(fractionDigits: 0))
                riskRow("Leverage multiple", r.leverageMultiple.lrPlainString(fractionDigits: 2))
            }
            .padding(12)
            .background(Color.lrElevated)
            .overlay(
                RoundedRectangle(cornerRadius: 2)
                    .stroke(Color.lrHairline, lineWidth: LightRainTheme.hairline)
            )
            LRTableSectionHeader(title: "Cohort stress")
            VStack(spacing: 0) {
                ForEach(r.cohorts) { c in
                    HStack {
                        Text(c.cohort)
                            .font(LightRainTheme.FontStyle.body())
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(c.exposureUsd.lrCurrencyString(fractionDigits: 0))
                                .font(LightRainTheme.FontStyle.monoStrong())
                            Text("Stress \(c.stressLossUsd.lrCurrencyString(fractionDigits: 0))")
                                .font(LightRainTheme.FontStyle.caption())
                                .foregroundStyle(Color.lrInkSecondary)
                        }
                    }
                    .padding(.vertical, 10)
                    HairlineDivider()
                }
            }
            .padding(12)
            .background(Color.lrElevated)
            .overlay(
                RoundedRectangle(cornerRadius: 2)
                    .stroke(Color.lrHairline, lineWidth: LightRainTheme.hairline)
            )
        }
    }

    private func riskRow(_ k: String, _ v: String) -> some View {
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

    private func pnlChart(rows: [PnLBreakdownRow]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            LRTableSectionHeader(title: "P&L breakdown")
            Chart(rows) { row in
                BarMark(
                    x: .value("Bucket", row.bucket),
                    y: .value("USD", (row.amountUsd as NSDecimalNumber).doubleValue)
                )
                .foregroundStyle(Color.lrInk.opacity(0.85))
            }
            .chartXAxis {
                AxisMarks { value in
                    AxisValueLabel()
                        .font(LightRainTheme.FontStyle.caption())
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: LightRainTheme.hairline))
                    AxisValueLabel()
                        .font(LightRainTheme.FontStyle.caption())
                }
            }
            .frame(height: 220)
            .padding(12)
            .background(Color.lrElevated)
            .overlay(
                RoundedRectangle(cornerRadius: 2)
                    .stroke(Color.lrHairline, lineWidth: LightRainTheme.hairline)
            )
        }
    }

    private func backtests(_ items: [BacktestSummary]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            LRTableSectionHeader(title: "Historical backtests (summaries)")
            VStack(spacing: 0) {
                ForEach(items) { b in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(b.label)
                            .font(LightRainTheme.FontStyle.headline())
                        HStack {
                            Text("\(b.horizonDays)d horizon")
                            Spacer()
                            Text("Max DD \(b.maxDrawdownPct.lrPlainString(fractionDigits: 1))%")
                        }
                        .font(LightRainTheme.FontStyle.caption())
                        .foregroundStyle(Color.lrInkSecondary)
                        HStack {
                            Text("CAGR \(b.cagrPct.lrPlainString(fractionDigits: 1))%")
                            Spacer()
                            Text("Hit \(b.hitRatePct.lrPlainString(fractionDigits: 1))%")
                        }
                        .font(LightRainTheme.FontStyle.mono(12))
                    }
                    .padding(.vertical, 12)
                    HairlineDivider()
                }
            }
            .padding(12)
            .background(Color.lrElevated)
            .overlay(
                RoundedRectangle(cornerRadius: 2)
                    .stroke(Color.lrHairline, lineWidth: LightRainTheme.hairline)
            )
        }
    }
}
