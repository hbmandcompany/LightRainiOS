import SwiftUI

struct LRTableSectionHeader: View {
    let title: String
    var action: (() -> Void)?
    var actionLabel: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title.uppercased())
                .font(LightRainTheme.FontStyle.caption())
                .foregroundStyle(Color.lrInkSecondary)
                .tracking(0.8)
            Spacer()
            if let action, let actionLabel {
                Button(actionLabel, action: action)
                    .font(LightRainTheme.FontStyle.caption())
                    .foregroundStyle(Color.lrInk)
            }
        }
        .padding(.horizontal, 4)
        .padding(.bottom, 6)
    }
}

struct LRRowChevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(Color.lrHairline)
    }
}
