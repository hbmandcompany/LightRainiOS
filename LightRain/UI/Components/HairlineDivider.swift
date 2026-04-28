import SwiftUI

struct HairlineDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.lrHairline)
            .frame(height: LightRainTheme.hairline)
    }
}
