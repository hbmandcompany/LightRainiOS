import SwiftUI

struct MetricHeroCard: View {
    let title: String
    let value: String
    let footnote: String?
    var semantic: Semantic?

    enum Semantic {
        case warning, critical, success
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased())
                .font(LightRainTheme.FontStyle.caption())
                .foregroundStyle(Color.lrInkSecondary)
                .tracking(0.6)
            Text(value)
                .font(LightRainTheme.FontStyle.display(28))
                .foregroundStyle(foreground)
                .minimumScaleFactor(0.5)
                .lineLimit(1)
            if let footnote {
                Text(footnote)
                    .font(LightRainTheme.FontStyle.caption())
                    .foregroundStyle(Color.lrInkSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.lrElevated)
        .overlay(
            RoundedRectangle(cornerRadius: 2)
                .stroke(Color.lrHairline, lineWidth: LightRainTheme.hairline)
        )
        .clipShape(RoundedRectangle(cornerRadius: 2))
    }

    private var foreground: Color {
        switch semantic {
        case .warning: return Color.lrWarning
        case .critical: return Color.lrCritical
        case .success: return Color.lrSuccess
        case .none: return Color.lrInk
        }
    }
}
