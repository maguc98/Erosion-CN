import SwiftUI

enum cornerRad {
    static var component: CGFloat {
        if #available(iOS 19.0, *) { return 18 } else { return 14 }
    }
    static var platter: CGFloat { 22 }
}

// Native grouped-settings surface: subtle section background, not individual card tiles.
struct SectionPlatter: ViewModifier {
    init() {}

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
            .padding(.vertical, 5)
    }
}
