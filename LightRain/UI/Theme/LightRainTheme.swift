import SwiftUI
import UIKit

// MARK: - Institutional monochrome theme (dark-first, Bloomberg-adjacent restraint)

enum LightRainTheme {
    /// Primary curve for motion — cubic ease approximating institutional UI standards.
    static let standardCurve = Animation.timingCurve(0.22, 0.61, 0.36, 1.0, duration: 0.42)

    static let hairline: CGFloat = 1.0 / UIScreen.main.scale

    enum FontStyle {
        static func display(_ size: CGFloat) -> Font {
            .system(size: size, weight: .semibold, design: .default)
        }

        static func title() -> Font {
            .system(size: 20, weight: .semibold, design: .default)
        }

        static func headline() -> Font {
            .system(size: 15, weight: .semibold, design: .default)
        }

        static func body() -> Font {
            .system(size: 14, weight: .regular, design: .default)
        }

        static func caption() -> Font {
            .system(size: 12, weight: .regular, design: .default)
        }

        static func mono(_ size: CGFloat = 13) -> Font {
            .system(size: size, weight: .regular, design: .monospaced)
        }

        static func monoStrong(_ size: CGFloat = 13) -> Font {
            .system(size: size, weight: .semibold, design: .monospaced)
        }
    }
}

extension Color {
    /// Surfaces: off-white in light, near-black in dark (dark mode first).
    static let lrBackground = Color(uiColor: UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.06, green: 0.06, blue: 0.07, alpha: 1)
            : UIColor(red: 0.97, green: 0.97, blue: 0.96, alpha: 1)
    })

    static let lrElevated = Color(uiColor: UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.10, green: 0.10, blue: 0.11, alpha: 1)
            : UIColor(red: 1, green: 1, blue: 1, alpha: 1)
    })

    static let lrInk = Color(uiColor: UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(white: 0.94, alpha: 1)
            : UIColor(white: 0.08, alpha: 1)
    })

    static let lrInkSecondary = Color(uiColor: UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(white: 0.55, alpha: 1)
            : UIColor(white: 0.45, alpha: 1)
    })

    static let lrHairline = Color(uiColor: UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(white: 0.22, alpha: 1)
            : UIColor(white: 0.82, alpha: 1)
    })

    // Semantic only
    static let lrWarning = Color(red: 0.75, green: 0.55, blue: 0.12)
    static let lrCritical = Color(red: 0.72, green: 0.18, blue: 0.16)
    static let lrSuccess = Color(red: 0.18, green: 0.48, blue: 0.32)
}

struct LRScreenChrome: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.lrBackground.ignoresSafeArea())
            .foregroundStyle(Color.lrInk)
    }
}

extension View {
    func lrScreenChrome() -> some View {
        modifier(LRScreenChrome())
    }
}
