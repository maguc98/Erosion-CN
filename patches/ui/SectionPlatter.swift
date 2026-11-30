import SwiftUI

enum cornerRad {
    static var component: CGFloat {
        if #available(iOS 19.0, *) { return 18 } else { return 14 }
    }
    static var platter: CGFloat { 22 }
}

struct SectionPlatter: ViewModifier {
    init() {}

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(ErosionTheme.surface, in: RoundedRectangle(cornerRadius: cornerRad.platter, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRad.platter, style: .continuous)
                    .stroke(ErosionTheme.border, lineWidth: 1)
            }
    }
}
