import Foundation
import UIKit
import SwiftUI

/// Builds shareable artifacts from **read-only** snapshots. No server round-trip for export body.
@MainActor
enum ReportExportService {
    static func makePortfolioPDF(snapshot: PortfolioSnapshot) throws -> URL {
        let page = CGRect(x: 0, y: 0, width: 612, height: 792)
        let renderer = UIGraphicsPDFRenderer(bounds: page)
        let data = renderer.pdfData { ctx in
            ctx.beginPage()
            let title = "LightRain — portfolio snapshot (read-only)"
            let body = portfolioPlaintextSummary(snapshot: snapshot)
            let attrsTitle: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 18, weight: .semibold)
            ]
            let attrsBody: [NSAttributedString.Key: Any] = [
                .font: UIFont.monospacedSystemFont(ofSize: 10, weight: .regular)
            ]
            (title as NSString).draw(in: CGRect(x: 40, y: 40, width: page.width - 80, height: 28), withAttributes: attrsTitle)
            (body as NSString).draw(in: CGRect(x: 40, y: 80, width: page.width - 80, height: page.height - 120), withAttributes: attrsBody)
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("LightRain-portfolio-\(Int(snapshot.asOf.timeIntervalSince1970)).pdf")
        try data.write(to: url, options: .atomic)
        return url
    }

    static func makePortfolioCSV(snapshot: PortfolioSnapshot) -> String {
        var lines: [String] = []
        let charterOneLine = ReadOnlyArchitecture.charter.replacingOccurrences(of: "\n", with: " ")
        lines.append("LightRain export — \(charterOneLine)")
        lines.append("As of,\(ISO8601DateFormatter().string(from: snapshot.asOf))")
        lines.append("")
        lines.append("Metric,Value")
        lines.append("Total Notional Exposure USD,\(snapshot.summary.totalNotionalExposureUsd)")
        lines.append("Total Credit Drawn USD,\(snapshot.summary.totalCreditDrawnUsd)")
        lines.append("Aggregate Health Factor,\(snapshot.summary.aggregateHealthFactor)")
        lines.append("24h Realized P&L USD,\(snapshot.summary.realizedPnL24hUsd)")
        lines.append("")
        lines.append("Credit Positions")
        lines.append("ID,Vault,Collateral,Debt USD,HF,Liq Distance bps,Opened")
        for p in snapshot.creditPositions {
            lines.append("\(p.id),\(p.vaultLabel),\(p.collateralSymbol) \(p.collateralAmount),\(p.debtAmountUsd),\(p.healthFactor),\(p.distanceToLiquidationBps),\(ISO8601DateFormatter().string(from: p.openedAt))")
        }
        return lines.joined(separator: "\n")
    }

    private static func portfolioPlaintextSummary(snapshot: PortfolioSnapshot) -> String {
        var lines: [String] = []
        lines.append(ReadOnlyArchitecture.charter)
        lines.append("")
        lines.append("As of: \(ISO8601DateFormatter().string(from: snapshot.asOf))")
        let s = snapshot.summary
        lines.append("Total notional: \(s.totalNotionalExposureUsd.lrCurrencyString())")
        lines.append("Credit drawn: \(s.totalCreditDrawnUsd.lrCurrencyString())")
        lines.append("Aggregate health: \(s.aggregateHealthFactor.lrPlainString(fractionDigits: 3))")
        lines.append("24h realized P&L: \(s.realizedPnL24hUsd.lrCurrencyString())")
        lines.append("")
        lines.append("Credit positions:")
        for p in snapshot.creditPositions {
            lines.append("— \(p.vaultLabel): HF \(p.healthFactor.lrPlainString(fractionDigits: 2)), liq \(p.distanceToLiquidationBps) bps")
        }
        lines.append("")
        lines.append("Strategies:")
        for x in snapshot.strategyExposures {
            lines.append("— \(x.name): \(x.deployedNotionalUsd.lrCurrencyString(fractionDigits: 0)) deployed")
        }
        return lines.joined(separator: "\n")
    }

    static func activityViewController(items: [Any]) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
}

struct ActivityView: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        ReportExportService.activityViewController(items: items)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
