import SwiftUI

struct OracleIntegrityView: View {
    @State private var model: OracleViewModel

    init(api: ReadAPIService) {
        _model = State(wrappedValue: OracleViewModel(api: api))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if let d = model.dashboard {
                        scoreHeader(d)
                        reconciliation(d.reconciliationStatus)
                        attestations(d.attestations)
                        audit(d.auditTrail)
                    } else if model.isLoading {
                        ProgressView().tint(Color.lrInk).frame(maxWidth: .infinity)
                    } else {
                        Text("Oracle data unavailable")
                            .foregroundStyle(Color.lrInkSecondary)
                    }
                }
                .padding(16)
                .padding(.bottom, 32)
            }
            .navigationTitle("Oracle & integrity")
            .refreshable { await model.load() }
            .task { await model.load() }
        }
        .lrScreenChrome()
    }

    private func scoreHeader(_ d: OracleDashboard) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            LRTableSectionHeader(title: "PIOL oracle — integrity score")
            Text(d.globalIntegrityScore.lrPlainString(fractionDigits: 3))
                .font(LightRainTheme.FontStyle.display(36))
            Text("Updated \(d.updatedAt.formatted(date: .abbreviated, time: .standard))")
                .font(LightRainTheme.FontStyle.caption())
                .foregroundStyle(Color.lrInkSecondary)
            Text(
                "Proof of Integrity and Off-chain Linkage (PIOL) reconciles on-chain events with Snowflake analytics. LightRain displays attestations only."
            )
            .font(LightRainTheme.FontStyle.caption())
            .foregroundStyle(Color.lrInkSecondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.lrElevated)
        .overlay(
            RoundedRectangle(cornerRadius: 2)
                .stroke(Color.lrHairline, lineWidth: LightRainTheme.hairline)
        )
    }

    private func reconciliation(_ status: ReconciliationStatus) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            LRTableSectionHeader(title: "Reconciliation status")
            HStack {
                Text("On-chain vs. analytical models")
                    .font(LightRainTheme.FontStyle.body())
                Spacer()
                statusBadge(status)
            }
            .padding(14)
            .background(Color.lrElevated)
            .overlay(
                RoundedRectangle(cornerRadius: 2)
                    .stroke(Color.lrHairline, lineWidth: LightRainTheme.hairline)
            )
        }
    }

    private func statusBadge(_ status: ReconciliationStatus) -> some View {
        let display = switch status {
        case .aligned: "ALIGNED"
        case .driftDetected: "DRIFT"
        case .underReview: "REVIEW"
        }
        let color: Color = switch status {
        case .aligned: Color.lrSuccess
        case .driftDetected: Color.lrCritical
        case .underReview: Color.lrWarning
        }
        return Text(display)
            .font(LightRainTheme.FontStyle.caption())
            .foregroundStyle(color)
            .accessibilityLabel(display)
    }

    private func attestations(_ items: [AttestationRecord]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            LRTableSectionHeader(title: "Attestation history")
            VStack(spacing: 0) {
                ForEach(items) { a in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(a.eventType)
                            .font(LightRainTheme.FontStyle.headline())
                        HStack {
                            Text("Confidence \(a.confidence.lrPlainString(fractionDigits: 2))")
                            Spacer()
                            Text(a.attestedAt.formatted(date: .abbreviated, time: .shortened))
                                .foregroundStyle(Color.lrInkSecondary)
                        }
                        .font(LightRainTheme.FontStyle.caption())
                        Text(a.anchorRef)
                            .font(LightRainTheme.FontStyle.mono(11))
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

    private func audit(_ items: [AuditTrailSignal]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            LRTableSectionHeader(title: "Audit trail — verification signals")
            VStack(spacing: 0) {
                ForEach(items) { s in
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(s.label)
                                .font(LightRainTheme.FontStyle.body())
                            Text(s.cryptographicSignal)
                                .font(LightRainTheme.FontStyle.mono(11))
                                .foregroundStyle(Color.lrInkSecondary)
                        }
                        Spacer()
                        Text(s.verified ? "VERIFIED" : "PENDING")
                            .font(LightRainTheme.FontStyle.caption())
                            .foregroundStyle(s.verified ? Color.lrSuccess : Color.lrWarning)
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
