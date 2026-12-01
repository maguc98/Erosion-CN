import SwiftUI

struct ErosionSecondaryListStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(ErosionTheme.canvas.ignoresSafeArea())
            .environment(\.defaultMinListRowHeight, 48)
            .environment(\.defaultMinListHeaderHeight, 24)
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 78) }
    }
}

struct ErosionSecondaryPageStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(ErosionTheme.canvas.ignoresSafeArea())
            .tint(ErosionTheme.accent)
    }
}
