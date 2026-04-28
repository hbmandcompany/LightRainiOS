import SwiftUI

struct PortfolioView: View {
    @State private var model: PortfolioViewModel
    @State private var selectedCredit: CreditPosition?
    @State private var selectedStrategy: StrategyExposure?
    @State private var selectedExecution: ExecutionLog?
    @State private var showExport = false
    @State private var exportItems: [Any] = []

    init(api: ReadAPIService) {
        _model = State(wrappedValue: PortfolioViewModel(api: api))
    }

    var body: some View {
        NavigationStack {
            Group {
                if let snap = model.snapshot {
                    content(snapshot: snap)
                } else if model.isLoading {
                    ProgressView()
                        .tint(Color.lrInk)
                } else {
                    emptyState
                }
            }
            .animation(LightRainTheme.standardCurve, value: model.snapshot?.asOf)
            .navigationTitle("Portfolio")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    if let snap = model.snapshot {
                        Menu {
                            Button("Export CSV") {
                                exportItems = [ReportExportService.makePortfolioCSV(snapshot: snap)]
                                showExport = true
                            }
                            Button("Export PDF") {
                                if let url = try? ReportExportService.makePortfolioPDF(snapshot: snap) {
                                    exportItems = [url]
                                    showExport = true
                                }
                            }
                        } label: {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .accessibilityLabel("Export report")
                    }
                }
            }
            .searchable(text: $model.searchText, prompt: "Search positions, strategies, logs")
            .refreshable { await model.load() }
            .task { await model.load(initial: true) }
            .alert("Refresh issue", isPresented: Binding(
                get: { model.errorMessage != nil },
                set: { if !$0 { model.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { model.errorMessage = nil }
            } message: {
                Text(model.errorMessage ?? "")
            }
            .sheet(isPresented: $showExport) {
                ActivityView(items: exportItems)
            }
            .sheet(item: $selectedCredit) { p in
                CreditPositionDetailSheet(position: p)
            }
            .sheet(item: $selectedStrategy) { s in
                StrategyDetailSheet(strategy: s)
            }
            .sheet(item: $selectedExecution) { e in
                ExecutionDetailSheet(execution: e)
            }
        }
        .lrScreenChrome()
    }

    @ViewBuilder
    private func content(snapshot: PortfolioSnapshot) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                asOfLine(snapshot.asOf)
                hero(snapshot.summary)
                LRTableSectionHeader(title: "Open credit positions")
                creditTable
                LRTableSectionHeader(title: "Liquidity exposure by strategy")
                strategyTable
                LRTableSectionHeader(title: "Recent execution logs")
                executionTable
                LRTableSectionHeader(title: "Net exposure by underlying")
                exposureTable(snapshot.netExposureByAsset)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
        }
    }

    private func asOfLine(_ date: Date) -> some View {
        HStack {
            Text("AS OF")
                .font(LightRainTheme.FontStyle.caption())
                .foregroundStyle(Color.lrInkSecondary)
                .tracking(1)
            Spacer()
            Text(date.formatted(.dateTime.month().day().year().hour().minute()))
                .font(LightRainTheme.FontStyle.mono(12))
                .foregroundStyle(Color.lrInkSecondary)
        }
    }

    private func hero(_ s: PortfolioSummary) -> some View {
        let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: columns, spacing: 12) {
            MetricHeroCard(
                title: "Total notional",
                value: s.totalNotionalExposureUsd.lrCurrencyString(fractionDigits: 0),
                footnote: "Gross observational notional",
                semantic: nil
            )
            MetricHeroCard(
                title: "Credit drawn",
                value: s.totalCreditDrawnUsd.lrCurrencyString(fractionDigits: 0),
                footnote: "Outstanding debt (USD)",
                semantic: nil
            )
            MetricHeroCard(
                title: "Health factor",
                value: s.aggregateHealthFactor.lrPlainString(fractionDigits: 2),
                footnote: "Aggregate, protocol-defined",
                semantic: healthSemantic(s.aggregateHealthFactor)
            )
            MetricHeroCard(
                title: "24h realized P&L",
                value: s.realizedPnL24hUsd.lrCurrencyString(),
                footnote: "Net of fees & gas (read model)",
                semantic: s.realizedPnL24hUsd < 0 ? .warning : .success
            )
        }
    }

    private func healthSemantic(_ hf: Decimal) -> MetricHeroCard.Semantic? {
        if hf < 1.1 { return .critical }
        if hf < 1.25 { return .warning }
        return nil
    }

    private var creditTable: some View {
        VStack(spacing: 0) {
            ForEach(model.filteredCreditPositions) { p in
                Button {
                    selectedCredit = p
                } label: {
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(p.vaultLabel)
                                .font(LightRainTheme.FontStyle.headline())
                            Text("\(p.collateralSymbol) · \(p.debtSymbol)")
                                .font(LightRainTheme.FontStyle.caption())
                                .foregroundStyle(Color.lrInkSecondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("HF \(p.healthFactor.lrPlainString(fractionDigits: 2))")
                                .font(LightRainTheme.FontStyle.monoStrong())
                            Text("\(p.distanceToLiquidationBps) bps")
                                .font(LightRainTheme.FontStyle.caption())
                                .foregroundStyle(Color.lrInkSecondary)
                        }
                        LRRowChevron()
                    }
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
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

    private var strategyTable: some View {
        VStack(spacing: 0) {
            ForEach(model.filteredStrategies) { s in
                Button {
                    selectedStrategy = s
                } label: {
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(s.name)
                                .font(LightRainTheme.FontStyle.headline())
                            Text(s.book.uppercased())
                                .font(LightRainTheme.FontStyle.caption())
                                .foregroundStyle(Color.lrInkSecondary)
                                .tracking(0.6)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 4) {
                            Text(s.deployedNotionalUsd.lrCurrencyString(fractionDigits: 0))
                                .font(LightRainTheme.FontStyle.monoStrong())
                            Text("Risk \(s.riskScore)")
                                .font(LightRainTheme.FontStyle.caption())
                                .foregroundStyle(Color.lrInkSecondary)
                        }
                        LRRowChevron()
                    }
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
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

    private var executionTable: some View {
        VStack(spacing: 0) {
            ForEach(model.filteredExecutions) { e in
                Button {
                    selectedExecution = e
                } label: {
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(e.type)
                                .font(LightRainTheme.FontStyle.headline())
                            Text(e.timestamp.formatted(date: .abbreviated, time: .shortened))
                                .font(LightRainTheme.FontStyle.caption())
                                .foregroundStyle(Color.lrInkSecondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 4) {
                            Text(e.notionalUsd.lrCurrencyString(fractionDigits: 0))
                                .font(LightRainTheme.FontStyle.monoStrong())
                            Text(e.pnlImpactUsd.lrCurrencyString())
                                .font(LightRainTheme.FontStyle.caption())
                                .foregroundStyle(e.pnlImpactUsd < 0 ? Color.lrWarning : Color.lrInkSecondary)
                        }
                        LRRowChevron()
                    }
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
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

    private func exposureTable(_ rows: [AssetExposure]) -> some View {
        VStack(spacing: 0) {
            ForEach(rows) { a in
                HStack {
                    Text(a.symbol)
                        .font(LightRainTheme.FontStyle.monoStrong())
                    Spacer()
                    Text(a.netNotionalUsd.lrCurrencyString(fractionDigits: 0))
                        .font(LightRainTheme.FontStyle.mono())
                    Text("Hedge \(a.hedgeRatio.lrPlainString(fractionDigits: 2))")
                        .font(LightRainTheme.FontStyle.caption())
                        .foregroundStyle(Color.lrInkSecondary)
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

    private var emptyState: some View {
        VStack(spacing: 16) {
            Text("No portfolio data")
                .font(LightRainTheme.FontStyle.title())
            Text(model.errorMessage ?? "Pull to refresh or check Read API connectivity in Settings.")
                .font(LightRainTheme.FontStyle.body())
                .foregroundStyle(Color.lrInkSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
