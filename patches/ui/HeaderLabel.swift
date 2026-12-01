import SwiftUI

struct HeaderLabel: View {
    var label: String
    var symbol: String

    init(_ label: String, symbol: String) {
        self.label = label
        self.symbol = symbol
    }

    var body: some View {
        HStack(spacing: 9) {
            Text(label.loc)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(nil)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 4)
        .padding(.top, 7)
        .padding(.bottom, 2)
    }
}
