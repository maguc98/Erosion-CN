import SwiftUI

struct ContentView: View {
    @AppStorage("ogMachineName") private var ogMachineName = ""
    @EnvironmentObject private var mgr: ErosionManager
    @ObservedObject private var stagingVault = APFSStagingVault.shared
    @State private var showSettings = false

    private var isEnglish: Bool { LocalizationManager.isEnglish }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    pageHeader
                    deviceHero

                    if isWorseQueryPatchedOS() {
                        ErosionNoticeCard(
                            title: isEnglish ? "worse_query is patched on this iOS build" : "当前系统版本已封堵 worse_query 漏洞",
                            message: isEnglish
                                ? "System and MobileGestalt writes are unavailable on this OS build. Check the supported iOS range before attempting changes."
                                : "当前系统无法写入 MobileGestalt 或跨容器修改文件。请先核对系统版本支持范围，不要尝试强制写入。",
                            symbol: "exclamationmark.octagon.fill",
                            tint: .red
                        )
                    }

                    if isRunningInLiveContainer() {
                        ErosionNoticeCard(
                            title: isEnglish ? "Running inside LiveContainer" : "检测到当前运行在 LiveContainer 内",
                            message: isEnglish
                                ? "If container authorization fails, check the host App Group configuration or install Erosion as a standalone sideloaded app."
                                : "若容器授权失败，请检查 LiveContainer 中的宿主 App Group 配置，或改为独立侧载安装。",
                            symbol: "shippingbox.fill",
                            tint: ErosionTheme.apricot
                        )
                    }

                    if stagingVault.activeStagedItemsCount > 0 {
                        ErosionCard {
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: "externaldrive.badge.exclamationmark")
                                    .font(.system(size: 19, weight: .semibold))
                                    .foregroundStyle(ErosionTheme.apricot)
                                    .frame(width: 38, height: 38)
                                    .background(ErosionTheme.apricot.opacity(0.13), in: RoundedRectangle(cornerRadius: 12))
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(isEnglish ? "Do not uninstall Erosion" : "请勿卸载 Erosion")
                                        .font(.subheadline.weight(.bold))
                                    Text(isEnglish
                                         ? "\(stagingVault.activeStagedItemsCount) staged app snapshot(s) are waiting to be restored."
                                         : "暂存舱还有 \(stagingVault.activeStagedItemsCount) 份应用数据等待还原。")
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                    NavigationLink {
                                        AppDataBackupView()
                                    } label: {
                                        Label(isEnglish ? "Open save manager" : "打开应用与游戏存档管理", systemImage: "arrow.up.right")
                                            .font(.footnote.weight(.semibold))
                                    }
                                    .padding(.top, 3)
                                }
                                Spacer(minLength: 0)
                            }
                        }
                    }

                    ErosionSectionHeader(
                        title: isEnglish ? "Live console" : "运行状态",
                        subtitle: isEnglish ? "Runtime messages from the current session" : "当前会话的运行日志"
                    )
                    ErosionCard(padding: 12) {
                        LogView()
                            .frame(height: 218)
                            .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                    }

                    ErosionSectionHeader(
                        title: isEnglish ? "Quick actions" : "快捷操作",
                        subtitle: isEnglish ? "System-level actions — review prompts before continuing" : "涉及系统级变更的操作都会先显示确认提示"
                    )
                    HStack(spacing: 12) {
                        Button {
                            mgr.shouldRespring = true
                        } label: {
                            Label(isEnglish ? "Respring" : "注销设备", systemImage: "arrow.clockwise")
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .foregroundStyle(ErosionTheme.accent)
                                .background(ErosionTheme.accent.opacity(0.11), in: RoundedRectangle(cornerRadius: 17))
                        }
                        .buttonStyle(.plain)

                        Button {
                            promptGlobalFactoryRestore()
                        } label: {
                            Label(isEnglish ? "Factory restore" : "恢复原厂参数", systemImage: "shield.lefthalf.filled")
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .foregroundStyle(ErosionTheme.rose)
                                .background(ErosionTheme.rose.opacity(0.11), in: RoundedRectangle(cornerRadius: 17))
                        }
                        .buttonStyle(.plain)
                    }

                    Text("v\(AppInfo.appVersion) (Build \(AppInfo.appBuild)) · \(UIDevice.current.systemName) \(UIDevice.current.systemVersion) (\(buildNumber())) · \(machineName())")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 3)
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)
                .padding(.bottom, 132)
            }
            .background(ErosionTheme.canvas.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .onAppear {
                if ogMachineName.isEmpty {
                    ogMachineName = machineName()
                }
            }
        }
    }

    private var pageHeader: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(LinearGradient(
                        colors: [ErosionTheme.accent, ErosionTheme.lavender],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                Image(systemName: "circle.hexagongrid.fill")
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 46, height: 46)

            VStack(alignment: .leading, spacing: 2) {
                Text("EROSION")
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .tracking(1.4)
                Text(isEnglish ? "Device customization studio" : "设备定制与系统工具箱")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            ErosionRoundIconButton(symbol: "gearshape") {
                showSettings = true
            }
        }
    }

    private var deviceHero: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                ErosionTag(
                    title: isEnglish ? "DEVICE OVERVIEW" : "设备概览",
                    symbol: "iphone",
                    tint: .white,
                    darkText: true
                )
                Spacer()
                Image(systemName: "sparkles")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.white.opacity(0.75))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(machineName())
                    .font(.system(size: 27, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Text("\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)  ·  \(buildNumber())")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.82))
            }

            HStack(spacing: 8) {
                ErosionTag(title: isEnglish ? "Local tools" : "本地工具", symbol: "cpu", tint: .white, darkText: true)
                ErosionTag(title: isEnglish ? "Safety checks" : "安全校验", symbol: "checkmark.shield", tint: .white, darkText: true)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 27, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.20, green: 0.47, blue: 0.69),
                            Color(red: 0.39, green: 0.43, blue: 0.70),
                            Color(red: 0.54, green: 0.46, blue: 0.73)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(alignment: .bottomTrailing) {
                    Circle()
                        .fill(.white.opacity(0.07))
                        .frame(width: 170, height: 170)
                        .offset(x: 48, y: 62)
                        .blur(radius: 1)
                }
                .clipShape(RoundedRectangle(cornerRadius: 27, style: .continuous))
        }
    }

    private func promptGlobalFactoryRestore() {
        Alertinator.shared.alert(
            title: "确认一键恢复原机出厂参数？",
            body: MGMsg.globalFactoryRestoreConfirm,
            actionLabel: "确认恢复出厂参数",
            action: {
                switch mgExecuteFactoryRestore(alsoResetConfigAndKeypad: true) {
                case .restoredSuccessfully(let details):
                    Haptic.shared.play(.soft)
                    Alertinator.shared.alert(
                        title: "已恢复原机出厂参数！",
                        body: details,
                        actionLabel: "立即注销",
                        action: { mgr.shouldRespring = true }
                    )
                case .blockedNeedsCleanRebuild(let title, let reason):
                    Alertinator.shared.alert(
                        title: title,
                        body: reason,
                        actionLabel: "重建系统纯净原厂缓存",
                        action: {
                            switch mgExecuteCleanCacheRebuild(alsoResetConfigAndKeypad: true) {
                            case .success:
                                Alertinator.shared.alert(
                                    title: "已准备原厂缓存重建！",
                                    body: MGMsg.mgResetComp,
                                    showCancel: false,
                                    actionLabel: "退出并手动重启",
                                    action: { exitinator() }
                                )
                            case .failure(let err):
                                Alertinator.shared.alert(title: "重建缓存失败！", body: err.localizedDescription)
                            }
                        }
                    )
                case .failed(let reason):
                    Alertinator.shared.alert(title: "恢复原机出厂参数失败！", body: reason)
                }
            }
        )
    }
}
