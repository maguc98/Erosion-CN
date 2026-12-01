import SwiftUI
import Darwin
import UIKit

enum FSPaths {
    static let appContainers = "/var/mobile/Containers/Data/Application"
    static var appBundles = "/var/containers/Bundle/Application"
}

enum FSURL {
    static let appContainers = URL(fileURLWithPath: FSPaths.appContainers)
    static var sysGroup = URL(fileURLWithPath: "/var/containers/Shared/SystemGroup")
    static var configProfiles = FSURL.sysGroup.appendingPathComponent("systemgroup.com.apple.configurationprofiles/Library/ConfigurationProfiles")
    static var internalDaemons = URL(fileURLWithPath: "/var/mobile/Containers/Data/InternalDaemon")
    static var appPlugins = URL(fileURLWithPath: "/var/mobile/Containers/Data/PluginKitPlugin")
    static var appGroup = URL(fileURLWithPath: "/var/mobile/Containers/Shared/AppGroup")
    static var systemData = URL(fileURLWithPath: "/var/containers/Data/System")
}

private struct GoToPathTarget: Identifiable, Hashable {
    let id = UUID()
    let url: URL
    let isContainer: Bool
    let shouldGrant: Bool
}

struct FMRootView: View {
    @StateObject private var navStore = FMNavigationStore.shared
    @State private var showGoToPath = false
    @State private var goToTarget: GoToPathTarget?

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 21) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("FILES")
                            .font(.caption.weight(.bold))
                            .tracking(2)
                            .foregroundStyle(ErosionTheme.accent)
                        HStack(alignment: .center) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("文件浏览")
                                    .font(.system(size: 30, weight: .bold, design: .rounded))
                                Text("浏览应用容器与系统目录")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            ErosionRoundIconButton(symbol: "arrow.right.to.line") {
                                showGoToPath = true
                            }
                        }
                    }

                    ErosionCard {
                        HStack(spacing: 13) {
                            Image(systemName: "folder.badge.gearshape")
                                .font(.system(size: 21, weight: .semibold))
                                .foregroundStyle(ErosionTheme.accent)
                                .frame(width: 46, height: 46)
                                .background(ErosionTheme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 15))
                            VStack(alignment: .leading, spacing: 4) {
                                Text("路径直达")
                                    .font(.headline.weight(.bold))
                                Text("输入绝对路径，按需申请只读或写入访问权限")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 0)
                            Button {
                                showGoToPath = true
                            } label: {
                                Image(systemName: "arrow.up.right")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundStyle(.white)
                                    .frame(width: 34, height: 34)
                                    .background(ErosionTheme.accent, in: Circle())
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        ErosionSectionHeader(title: "快捷访问", subtitle: "常用文件位置与系统工具")
                        ErosionFeatureCard("开屏广告缓存锁定", subtitle: "应用广告缓存控制", symbol: "lock.shield.fill", tint: ErosionTheme.apricot, wideLayout: true) {
                            AdCacheBlockerView()
                        }
                        ErosionFeatureCard("MobileGestalt 缓存目录", subtitle: "查看当前设备特征缓存位置", symbol: "cpu", tint: ErosionTheme.lavender, wideLayout: true) {
                            FileBrowserView(path: MGURL.fsGestaltURL.deletingLastPathComponent(), shouldGrant: true)
                        }
                        ErosionFeatureCard("系统配置描述文件", subtitle: "打开 ConfigurationProfiles 目录", symbol: "doc.badge.gearshape", tint: ErosionTheme.mint, wideLayout: true) {
                            FileBrowserView(path: FSURL.configProfiles, shouldGrant: true)
                        }
                        ErosionFeatureCard("本应用 Documents", subtitle: "查看 Erosion 本地文档与导出文件", symbol: "doc.text", tint: ErosionTheme.accent, wideLayout: true) {
                            FileBrowserView(path: URL.documentsDirectory)
                        }
                    }

                    if !navStore.recentFolders.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                ErosionSectionHeader(title: "最近访问", subtitle: "快速回到上次打开的目录")
                                Spacer()
                                Button("清空") {
                                    navStore.clear()
                                }
                                .font(.caption.weight(.semibold))
                            }
                            ErosionCard(padding: 8) {
                                VStack(spacing: 0) {
                                    ForEach(navStore.recentFolders) { entry in
                                        NavigationLink {
                                            FileBrowserView(path: URL(fileURLWithPath: entry.path), shouldGrant: true)
                                        } label: {
                                            HStack(spacing: 11) {
                                                Image(systemName: "clock.arrow.circlepath")
                                                    .foregroundStyle(ErosionTheme.lavender)
                                                    .frame(width: 34, height: 34)
                                                    .background(ErosionTheme.lavender.opacity(0.12), in: RoundedRectangle(cornerRadius: 11))
                                                VStack(alignment: .leading, spacing: 3) {
                                                    Text(entry.title)
                                                        .font(.subheadline.weight(.semibold))
                                                        .foregroundStyle(.primary)
                                                        .lineLimit(1)
                                                    Text(entry.path)
                                                        .font(.caption2)
                                                        .foregroundStyle(.secondary)
                                                        .lineLimit(1)
                                                        .truncationMode(.middle)
                                                }
                                                Spacer()
                                                Image(systemName: "chevron.right")
                                                    .font(.caption.weight(.semibold))
                                                    .foregroundStyle(.tertiary)
                                            }
                                            .padding(10)
                                            .contentShape(Rectangle())
                                        }
                                        .buttonStyle(.plain)
                                        .accessibilityElement(children: .combine)
                                    }
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        ErosionSectionHeader(title: "应用容器", subtitle: "应用数据、插件和共享组空间")
                        ErosionFeatureCard("应用数据容器", subtitle: "Application Data", symbol: "app.fill", tint: ErosionTheme.accent, wideLayout: true) {
                            FileBrowserView(path: FSURL.appContainers, isContainer: true)
                        }
                        ErosionFeatureCard("插件数据容器", subtitle: "Plug-in Containers", symbol: "puzzlepiece.extension.fill", tint: ErosionTheme.lavender, wideLayout: true) {
                            FileBrowserView(path: FSURL.appPlugins, isContainer: true)
                        }
                        ErosionFeatureCard("共享应用组", subtitle: "App Groups", symbol: "square.3.layers.3d", tint: ErosionTheme.mint, wideLayout: true) {
                            FileBrowserView(path: FSURL.appGroup, isContainer: true)
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        ErosionSectionHeader(title: "系统容器", subtitle: "系统守护进程与共享数据目录")
                        ErosionFeatureCard("守护进程容器", subtitle: "InternalDaemon", symbol: "gearshape.2.fill", tint: ErosionTheme.apricot, wideLayout: true) {
                            FileBrowserView(path: FSURL.internalDaemons, isContainer: true)
                        }
                        ErosionFeatureCard("系统数据容器", subtitle: "System Data", symbol: "externaldrive.fill", tint: ErosionTheme.rose, wideLayout: true) {
                            FileBrowserView(path: FSURL.systemData, isContainer: true)
                        }
                        ErosionFeatureCard("系统共享组容器", subtitle: "SystemGroup", symbol: "square.stack.3d.up.fill", tint: ErosionTheme.lavender, wideLayout: true) {
                            FileBrowserView(path: FSURL.sysGroup, isContainer: true)
                        }
                    }

                    Text("访问范围取决于当前系统版本、App Group 配置与沙盒授权结果。")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)
                .padding(.bottom, 132)
            }
            .background(ErosionTheme.canvas.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showGoToPath) {
                GoToPathSheet { target in
                    goToTarget = target
                }
            }
            .navigationDestination(item: $goToTarget) { target in
                FileBrowserView(
                    path: target.url,
                    isContainer: target.isContainer,
                    shouldGrant: target.shouldGrant
                )
            }
        }
    }
}

private struct GoToPathSheet: View {
    var onNavigate: (GoToPathTarget) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var pathText = ""
    @State private var clipboardSuggestion: String?
    @State private var errorMessage: String?

    private static let containerRoots: Set<String> = [
        FMNavigationStore.canonicalPath(FSURL.appContainers.path),
        FMNavigationStore.canonicalPath(FSURL.appPlugins.path),
        FMNavigationStore.canonicalPath(FSURL.appGroup.path),
        FMNavigationStore.canonicalPath(FSURL.internalDaemons.path),
        FMNavigationStore.canonicalPath(FSURL.systemData.path),
        FMNavigationStore.canonicalPath(FSURL.sysGroup.path)
    ]

    var body: some View {
        NavigationStack {
            List {
                if let suggestion = clipboardSuggestion {
                    Section {
                        Button {
                            pathText = suggestion
                            navigate(to: suggestion)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Label(
                                    LocalizationManager.isEnglish ? "Open Clipboard Path" : "使用剪贴板路径直达",
                                    systemImage: "doc.on.clipboard"
                                )
                                .font(.subheadline.weight(.semibold))
                                Text(suggestion)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                                    .truncationMode(.middle)
                            }
                        }
                    } header: {
                        HeaderLabel(
                            LocalizationManager.isEnglish ? "Clipboard Suggestion" : "剪贴板路径建议",
                            symbol: "sparkles"
                        )
                    }
                }

                Section {
                    HStack(spacing: 8) {
                        TextField("/var/mobile/Containers/...", text: $pathText)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .submitLabel(.go)
                            .onSubmit {
                                navigate(to: pathText)
                            }

                        if !pathText.isEmpty {
                            Button {
                                pathText = ""
                                errorMessage = nil
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.borderless)
                        }
                    }

                    Button {
                        navigate(to: pathText)
                    } label: {
                        Label(
                            LocalizationManager.isEnglish ? "Open Directory" : "打开目录",
                            systemImage: "arrow.right.circle.fill"
                        )
                        .fontWeight(.semibold)
                    }
                    .disabled(pathText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                } header: {
                    HeaderLabel(
                        LocalizationManager.isEnglish ? "Target Path" : "输入目标路径",
                        symbol: "folder"
                    )
                } footer: {
                    Text(
                        LocalizationManager.isEnglish
                            ? "Enter an absolute folder path (or file path to jump to its parent folder). Automatically requests sandbox access via worse_query."
                            : "输入绝对文件夹路径（若输入文件路径则自动定位到其父目录），将自动通过 worse_query 申请沙盒访问令牌。"
                    )
                }

                if let errorMessage {
                    CompactAlert(
                        title: LocalizationManager.isEnglish ? "Cannot Open Path" : "无法打开该路径",
                        symbol: "exclamationmark.triangle",
                        text: errorMessage,
                        color: .red
                    )
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle(LocalizationManager.isEnglish ? "Go to Path" : "路径直达")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        ToolbarLabel("关闭", symbol: "xmark")
                    }
                }
            }
            .onAppear {
                detectClipboardPath()
            }
        }
    }

    private func detectClipboardPath() {
        guard let raw = UIPasteboard.general.string?.trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty else {
            clipboardSuggestion = nil
            return
        }
        let unquoted = raw.trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
        if unquoted.hasPrefix("/var/") || unquoted.hasPrefix("/private/var/") {
            clipboardSuggestion = unquoted
            if pathText.isEmpty {
                pathText = unquoted
            }
        } else {
            clipboardSuggestion = nil
        }
    }

    private func navigate(to rawInput: String) {
        errorMessage = nil
        let cleaned = rawInput
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))

        guard cleaned.hasPrefix("/") else {
            errorMessage = LocalizationManager.isEnglish
                ? "Please enter an absolute path starting with '/'."
                : "请输入以 / 开头的绝对路径。"
            return
        }

        let canonical = FMNavigationStore.canonicalPath(cleaned)
        if Self.containerRoots.contains(canonical) {
            dismiss()
            onNavigate(GoToPathTarget(
                url: URL(fileURLWithPath: canonical),
                isContainer: true,
                shouldGrant: false
            ))
            return
        }

        var targetPath = canonical
        var grantedByUs = false
        let wasActive = wq.hasActiveAccess(path: targetPath)
        if !fm.isReadableFile(atPath: targetPath) {
            let grant = wq.grantAccess(path: targetPath, requireWrite: false)
            if grant.0 && !wasActive {
                grantedByUs = true
            }
        }

        var st = stat()
        if stat(targetPath, &st) != 0 {
            if grantedByUs {
                wq.releaseAccess(path: targetPath)
            }
            errorMessage = LocalizationManager.isEnglish
                ? "Path does not exist or sandbox access was denied: \(targetPath)"
                : "目标路径不存在或无沙盒访问权限：\(targetPath)"
            return
        }

        if (st.st_mode & S_IFMT) != S_IFDIR {
            if grantedByUs {
                wq.releaseAccess(path: targetPath)
                grantedByUs = false
            }
            targetPath = URL(fileURLWithPath: targetPath).deletingLastPathComponent().path
            let parentWasActive = wq.hasActiveAccess(path: targetPath)
            if !fm.isReadableFile(atPath: targetPath) {
                let parentGrant = wq.grantAccess(path: targetPath, requireWrite: false)
                if !parentGrant.0 && !fm.isReadableFile(atPath: targetPath) {
                    errorMessage = parentGrant.2
                    return
                }
                if parentGrant.0 && !parentWasActive {
                    grantedByUs = true
                }
            }
        } else if !fm.isReadableFile(atPath: targetPath) {
            if grantedByUs {
                wq.releaseAccess(path: targetPath)
            }
            errorMessage = LocalizationManager.isEnglish
                ? "Directory cannot be read inside current sandbox."
                : "当前沙盒无权读取该目录。"
            return
        }

        let finalURL = URL(fileURLWithPath: targetPath)
        dismiss()
        onNavigate(GoToPathTarget(
            url: finalURL,
            isContainer: false,
            shouldGrant: true
        ))
    }
}
