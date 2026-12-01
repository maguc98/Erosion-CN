import SwiftUI

enum ErosionTheme {
    static let accent = Color(red: 0.25, green: 0.55, blue: 0.78)
    static let mint = Color(red: 0.30, green: 0.66, blue: 0.60)
    static let lavender = Color(red: 0.55, green: 0.49, blue: 0.78)
    static let apricot = Color(red: 0.88, green: 0.57, blue: 0.34)
    static let rose = Color(red: 0.82, green: 0.43, blue: 0.53)
    static let canvas = Color(uiColor: .systemGroupedBackground)
    static let surface = Color(uiColor: .secondarySystemGroupedBackground)
    static let secondarySurface = Color(uiColor: .tertiarySystemGroupedBackground)
    static let border = Color.primary.opacity(0.055)
    static let cardShadow = Color.black.opacity(0.035)
    static let cardRadius: CGFloat = 22
}

struct ErosionCard<Content: View>: View {
    var padding: CGFloat = 16
    let content: Content

    init(padding: CGFloat = 16, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(padding)
            .background(ErosionTheme.surface, in: RoundedRectangle(cornerRadius: ErosionTheme.cardRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: ErosionTheme.cardRadius, style: .continuous)
                    .stroke(ErosionTheme.border, lineWidth: 1)
            }
            .shadow(color: ErosionTheme.cardShadow, radius: 11, x: 0, y: 4)
    }
}

struct ErosionSectionHeader: View {
    let title: String
    var subtitle: String? = nil

    init(_ title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }

    init(title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(.title3, design: .rounded).weight(.bold))
                .foregroundStyle(.primary)
            if let subtitle, !subtitle.isEmpty {
                Text(subtitle)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 2)
        .padding(.top, 3)
    }
}

struct ErosionTag: View {
    let title: String
    var symbol: String? = nil
    var tint: Color = ErosionTheme.accent
    var darkText: Bool = false

    var body: some View {
        HStack(spacing: 5) {
            if let symbol {
                Image(systemName: symbol)
                    .font(.system(size: 10, weight: .bold))
            }
            Text(title)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .lineLimit(1)
        }
        .foregroundStyle(darkText ? Color.black.opacity(0.78) : tint)
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(tint.opacity(darkText ? 0.18 : 0.12), in: Capsule())
    }
}

struct ErosionNoticeCard: View {
    let title: String
    let message: String
    var symbol: String = "info.circle.fill"
    var tint: Color = ErosionTheme.accent

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 36, height: 36)
                .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ErosionTheme.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(tint.opacity(0.18), lineWidth: 1)
        }
        .shadow(color: ErosionTheme.cardShadow, radius: 9, x: 0, y: 3)
    }
}

struct ErosionFeatureCard<Destination: View>: View {
    let title: String
    let subtitle: String
    let symbol: String
    var tint: Color = ErosionTheme.accent
    var wideLayout: Bool = false
    let destination: Destination

    init(
        _ title: String,
        subtitle: String,
        symbol: String,
        tint: Color = ErosionTheme.accent,
        wideLayout: Bool = false,
        @ViewBuilder destination: () -> Destination
    ) {
        self.title = title
        self.subtitle = subtitle
        self.symbol = symbol
        self.tint = tint
        self.wideLayout = wideLayout
        self.destination = destination()
    }

    var body: some View {
        NavigationLink(destination: destination) {
            Group {
                if wideLayout {
                    HStack(spacing: 13) {
                        iconBadge
                        VStack(alignment: .leading, spacing: 4) {
                            titleLabel
                            subtitleLabel
                        }
                        Spacer(minLength: 4)
                        arrowIndicator
                    }
                    .padding(.horizontal, 15)
                    .padding(.vertical, 14)
                    .frame(maxWidth: .infinity, minHeight: 82, alignment: .leading)
                } else {
                    VStack(alignment: .leading, spacing: 11) {
                        HStack {
                            iconBadge
                            Spacer(minLength: 0)
                            arrowIndicator
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            titleLabel
                            subtitleLabel
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, minHeight: 132, alignment: .leading)
                }
            }
            .background(ErosionTheme.surface, in: RoundedRectangle(cornerRadius: 21, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 21, style: .continuous)
                    .stroke(ErosionTheme.border, lineWidth: 1)
            }
            .shadow(color: ErosionTheme.cardShadow, radius: 9, x: 0, y: 3)
            .contentShape(RoundedRectangle(cornerRadius: 21, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var iconBadge: some View {
        Image(systemName: symbol)
            .font(.system(size: 18, weight: .semibold))
            .foregroundStyle(tint)
            .frame(width: 43, height: 43)
            .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var titleLabel: some View {
        Text(title)
            .font(.subheadline.weight(.bold))
            .foregroundStyle(.primary)
            .lineLimit(2)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var subtitleLabel: some View {
        Text(subtitle)
            .font(.caption)
            .foregroundStyle(.secondary)
            .lineLimit(wideLayout ? 1 : 2)
            .truncationMode(.tail)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var arrowIndicator: some View {
        Image(systemName: "arrow.up.right")
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(.tertiary)
            .frame(width: 26, height: 26)
            .background(ErosionTheme.secondarySurface, in: Circle())
    }
}

struct ErosionTabBar: View {
    @Binding var selection: Int
    @Namespace private var tabAnimation

    private let tabs: [(title: String, symbol: String)] = [
        ("主页", "square.grid.2x2.fill"),
        ("功能", "slider.horizontal.3"),
        ("文件", "folder.fill")
    ]

    var body: some View {
        HStack(spacing: 5) {
            ForEach(tabs.indices, id: \.self) { index in
                Button {
                    withAnimation(.spring(response: 0.30, dampingFraction: 0.82)) {
                        selection = index
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tabs[index].symbol)
                            .font(.system(size: 17, weight: .semibold))
                        Text(tabs[index].title)
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(selection == index ? ErosionTheme.accent : Color.secondary)
                    .frame(maxWidth: .infinity, minHeight: 53)
                    .background {
                        if selection == index {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(ErosionTheme.accent.opacity(0.11))
                                .matchedGeometryEffect(id: "selected-tab", in: tabAnimation)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tabs[index].title)
                .accessibilityAddTraits(selection == index ? .isSelected : [])
            }
        }
        .padding(7)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        }
        .shadow(color: ErosionTheme.cardShadow, radius: 12, x: 0, y: 4)
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 5)
        .background {
            LinearGradient(
                colors: [ErosionTheme.canvas.opacity(0), ErosionTheme.canvas.opacity(0.96)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .bottom)
        }
    }
}

struct ErosionRoundIconButton: View {
    let symbol: String
    var tint: Color = ErosionTheme.accent
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 44, height: 44)
                .background(ErosionTheme.surface, in: Circle())
                .overlay(Circle().stroke(ErosionTheme.border, lineWidth: 1))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(symbol)
    }
}
