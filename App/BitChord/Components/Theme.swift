import BitChordCore
import SwiftUI

// Shared visual language: semantic type, a measured spacing scale and consistent artwork geometry.
// System colours stay semantic so the interface adapts naturally to light and dark appearance.
enum AppTheme {
    /// Apple Music's coral-red, used where the app needs a stable brand accent.
    static let accentRed = Color(red: 0xFA / 255, green: 0x2D / 255, blue: 0x48 / 255)

    /// The page gutter every shelf and row lines up on.
    static let gutter: CGFloat = 20
    /// Thumbnail corner shared by rows and compact artwork.
    static let artCorner: CGFloat = 10
    /// Corner used for cards and inset controls.
    static let cardCorner: CGFloat = 18
    /// Corner used for large editorial artwork cards.
    static let heroCorner: CGFloat = 24
    /// The floating bars never run wider than this on an iPad or in landscape.
    static let floatingBarMaxWidth: CGFloat = 640

    enum Spacing {
        static let xSmall: CGFloat = 4
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let page: CGFloat = 20
        static let section: CGFloat = 28
        static let generous: CGFloat = 36
    }

    enum Motion {
        static let press: Animation = .spring(duration: 0.22, bounce: 0.12)
        static let settle: Animation = .spring(duration: 0.34, bounce: 0.08)
        static let transition: Animation = .smooth(duration: 0.28)
    }

    /// Semantic text styles retain the original hierarchy while following Dynamic Type.
    enum Typeface {
        static let display = Font.largeTitle.weight(.heavy)
        static let headlineLarge = Font.title.weight(.heavy)
        static let headline = Font.title2.weight(.bold)
        static let titleLarge = Font.title3.weight(.bold)
        static let title = Font.headline.weight(.semibold)
        static let body = Font.body
        static let bodySmall = Font.subheadline
        static let label = Font.caption.weight(.semibold)
        static let labelSmall = Font.caption2.weight(.semibold)
    }
}

extension ThemeMode {
    /// The colour scheme to force on the window: nil follows the system (Android's
    /// `isSystemInDarkTheme()` under `ThemeMode.SYSTEM`).
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    /// The UIKit style the same choice maps onto, for windows SwiftUI doesn't own (the sign-in
    /// web view, share sheets).
    var interfaceStyle: UIUserInterfaceStyle {
        switch self {
        case .system: return .unspecified
        case .light: return .light
        case .dark: return .dark
        }
    }
}
