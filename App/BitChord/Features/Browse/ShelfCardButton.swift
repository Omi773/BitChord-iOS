import BitChordCore
import SwiftUI

/// Native button semantics and a shared press response for artwork cards in browse shelves.
struct ShelfCardButton<Content: View>: View {
    let item: ShelfItem
    let accessibilityIdentifier: String
    let onOpen: (ShelfItem) -> Void
    var onMenu: ((ShelfItem) -> Void)?
    private let content: Content

    init(
        item: ShelfItem,
        accessibilityIdentifier: String,
        onOpen: @escaping (ShelfItem) -> Void,
        onMenu: ((ShelfItem) -> Void)? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.item = item
        self.accessibilityIdentifier = accessibilityIdentifier
        self.onOpen = onOpen
        self.onMenu = onMenu
        self.content = content()
    }

    var body: some View {
        Button {
            Haptics.shared.play(.tap)
            onOpen(item)
        } label: {
            content
        }
        .buttonStyle(TactileButtonStyle())
        .accessibilityLabel(spokenLabel)
        .accessibilityIdentifier(accessibilityIdentifier)
        .contextMenu {
            if let onMenu, item.hasCardMenu {
                Button(L10n.more, systemImage: AppSymbol.more) {
                    Haptics.shared.play(.tap)
                    onMenu(item)
                }
            }
        }
    }

    private var spokenLabel: String {
        let subtitle = ShelfLocalization.cardSubtitle(item.subtitle).trimmingCharacters(in: .whitespacesAndNewlines)
        return subtitle.isEmpty ? item.title : "\(item.title), \(subtitle)"
    }
}
