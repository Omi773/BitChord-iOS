import SwiftUI

/// A restrained press response for tappable content: quick, legible and quiet under Reduce Motion.
struct TactileButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.975 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(
                reduceMotion ? .easeOut(duration: 0.12) : AppTheme.Motion.press,
                value: configuration.isPressed
            )
    }
}
