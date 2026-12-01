import SwiftUI

enum ToggleInfoType: Codable {
    case none, info, warning
}

struct PlainToggle: View {
    var text: String
    var subtitle: String
    var icon: String
    var infoType: ToggleInfoType
    var infoTitle: String
    var infoMessage: String
    var minVrs: Double
    var maxVrs: Double
    @Binding var isOn: Bool

    public init(_ text: String, subtitle: String = "", icon: String = "", infoType: ToggleInfoType = .none, infoTitle: String = "提示说明", infoMessage: String = "", minVrs: Double = 0.0, maxVrs: Double = 100.0, isOn: Binding<Bool>) {
        self.text = text
        self.subtitle = subtitle
        self.icon = icon
        self.infoType = infoType
        self.infoTitle = infoTitle
        self.infoMessage = infoMessage
        self._isOn = isOn
        self.minVrs = minVrs
        self.maxVrs = maxVrs
    }

    private var resolvedIcon: String {
        if !icon.isEmpty { return icon }
        let value = text.lowercased()
        if value.contains("岛") || value.contains("island") { return "capsule" }
        if value.contains("全天候") || value.contains("aod") { return "sun.max" }
        if value.contains("鲜艳") || value.contains("vibrancy") { return "paintpalette" }
        if value.contains("充电") || value.contains("battery") { return "battery.100percent" }
        if value.contains("提示音") || value.contains("音") || value.contains("sound") { return "speaker.wave.2" }
        if value.contains("型号") || value.contains("机型") || value.contains("model") { return "iphone" }
        if value.contains("地区") || value.contains("region") { return "globe" }
        if value.contains("apple 智能") || value.contains("ai") { return "sparkles" }
        if value.contains("内部") || value.contains("debug") { return "gearshape" }
        if value.contains("相机") || value.contains("camera") { return "camera" }
        if value.contains("录音") || value.contains("audio") { return "waveform" }
        return "slider.horizontal.3"
    }

    public var body: some View {
        if doubleSysVrs() >= minVrs && doubleSysVrs() <= maxVrs {
            Toggle(isOn: $isOn) {
                HStack(spacing: 12) {
                    Image(systemName: resolvedIcon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(ErosionTheme.accent)
                        .frame(width: 38, height: 38)
                        .background(ErosionTheme.accent.opacity(0.09), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(text.loc)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.primary)
                        if !subtitle.isEmpty {
                            Text(subtitle.loc)
                                .font(.system(size: 14))
                                .foregroundStyle(infoType == .warning ? Color.orange : Color.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if infoType == .info || infoType == .warning {
                        Button {
                            Alertinator.shared.alert(title: infoTitle, body: infoMessage)
                        } label: {
                            Image(systemName: infoType == .info ? "info.circle" : "exclamationmark.triangle")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(infoType == .warning ? Color.orange : ErosionTheme.accent)
                        }
                        .buttonStyle(.plain)
                        .padding(.trailing, 4)
                    }
                }
            }
            .tint(ErosionTheme.accent)
            .padding(.vertical, 7)
        }
    }
}
