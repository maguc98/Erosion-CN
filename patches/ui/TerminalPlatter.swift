import SwiftUI

var terminalRad: CGFloat { 20 }

struct TerminalPlatter: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(height: 250)
            .padding(12)
            .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: terminalRad, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: terminalRad, style: .continuous)
                    .stroke(ErosionTheme.border, lineWidth: 1)
            }
    }
}
