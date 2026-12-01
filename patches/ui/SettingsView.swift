import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var langMgr = LocalizationManager.shared
    @AppStorage("autoRespring") private var autoRespring = false
    @AppStorage(CSStoreEngine.fastScanDefaultsKey) private var useCSStoreFastScan = true

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("PREFERENCES")
                            .font(.caption.weight(.bold))
                            .tracking(2)
                            .foregroundStyle(ErosionTheme.accent)
                        Text("设置")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                    }

                    ErosionCard {
                        VStack(alignment: .leading, spacing: 15) {
                            ErosionSectionHeader(title: "应用偏好")
                            HStack {
                                Label("界面语言", systemImage: "character.bubble")
                                    .font(.subheadline.weight(.medium))
                                Spacer()
                                Picker("界面语言", selection: $langMgr.languageModeRaw) {
                                    Text("跟随系统").tag("system")
                                    Text("简体中文").tag("zh-Hans")
                                    Text("English").tag("en")
                                }
                                .pickerStyle(.menu)
                            }
                            Divider()
                            Toggle(isOn: $autoRespring) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("应用修改后自动注销")
                                        .font(.subheadline.weight(.medium))
                                    Text("功能写入成功后自动触发 Respring")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .tint(ErosionTheme.accent)
                            Divider()
                            Toggle(isOn: $useCSStoreFastScan) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("[测试特性] CSStore2 极速容器映射")
                                        .font(.subheadline.weight(.medium))
                                    Text("通过 LaunchServices 数据库加速应用容器映射")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .tint(ErosionTheme.accent)
                            if useCSStoreFastScan {
                                Button {
                                    CSStoreEngine.shared.invalidate()
                                    let summary = CSStoreEngine.shared.summaryText()
                                    Alertinator.shared.alert(title: "CSStore2 图谱状态", body: summary)
                                } label: {
                                    Label("刷新 CSStore2 容器图谱缓存", systemImage: "arrow.clockwise")
                                        .font(.subheadline.weight(.semibold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .foregroundStyle(ErosionTheme.accent)
                                        .background(ErosionTheme.accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
                                }
                                .buttonStyle(.plain)
                            }
                            Text("测试特性遇到系统兼容异常时，可在这里关闭并回退至传统容器扫描方式。")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    ErosionCard {
                        VStack(alignment: .leading, spacing: 13) {
                            ErosionSectionHeader(title: "关于 Erosion")
                            AppInfoCell(build: build)
                            Divider()
                            Text("基于 jailbreak.party 上游构建 · Kianuni 中英双语与防白苹果安全加固版")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }

                    ErosionCard {
                        VStack(alignment: .leading, spacing: 12) {
                            ErosionSectionHeader(title: "开源项目")
                            LinkCreditCell(name: "AppleFlow", description: "零 MitM 的 Apple 智能、PCC 与中文 Siri 极简分流方案 & 在线配置体检台", url: "https://github.com/Kianuni/AppleFlow")
                            Divider()
                            LinkCreditCell(name: "WQGuard", description: "只读开源的 iOS 沙盒越权检测、侧载 IPA 审查与固件 CVE 防护工具", url: "https://github.com/Kianuni/WQGuard")
                            Divider()
                            LinkCreditCell(name: "Camlo · 开幕", description: "免电脑自定义锁屏壁纸与视觉效果", url: "https://github.com/Kianuni/Camlo")
                            Divider()
                            LinkCreditCell(name: "Enkard", description: "纯离线、零云同步的加密卡包", url: "https://github.com/Kianuni/Enkard")
                        }
                    }

                    ErosionCard {
                        VStack(alignment: .leading, spacing: 12) {
                            ErosionSectionHeader(title: "开发者与致谢")
                            LinkCreditCell(image: Image("lunginspector"), name: "lunginspector", description: "主要开发者与项目维护者", url: "https://github.com/lunginspector")
                            Divider()
                            LinkCreditCell(image: Image("forcequit"), name: "forcequit", description: "worse_query 沙盒逃逸漏洞作者", url: "https://github.com/forcequitOS")
                            Divider()
                            LinkCreditCell(image: Image("0xjohnny"), name: "0xjohnny", description: "worse_query 沙盒逃逸漏洞作者", url: "https://github.com/0xjohnnydev")
                            Divider()
                            LinkCreditCell(image: Image("skadz108"), name: "Skadz", description: "漏洞集成、后端核心功能与项目维护", url: "https://github.com/skadz108")
                            Divider()
                            LinkCreditCell(image: Image("rooootdev"), name: "rooootdev", description: "多项后端组件支持", url: "https://github.com/rooootdev")
                            Divider()
                            LinkCreditCell(image: Image("neonmodder123"), name: "neonmodder123", description: "WebView 免越狱注销方案作者", url: "https://github.com/neonmodder123")
                            Divider()
                            LinkCreditCell(name: "huamidev — GestaltX", description: "MobileGestalt 缓存偏移解析与安全校验设计参考", url: "https://github.com/huamidev/GestaltX")
                            Divider()
                            LinkCreditCell(name: "kolbicz — WQFiles", description: "LaunchServices CSStore2 容器映射设计参考", url: "https://github.com/kolbicz/WQFiles")
                            Divider()
                            LinkCreditCell(name: "PoomSmart — MGKeys", description: "MobileGestalt 键值映射表维护与整理", url: "https://github.com/PoomSmart/MGKeys")
                        }
                    }

                    Text("Erosion · Device customization toolkit")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 26)
            }
            .background(ErosionTheme.canvas.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .top) {
                HStack {
                    Spacer()
                    ErosionRoundIconButton(symbol: "xmark") {
                        dismiss()
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .background(ErosionTheme.canvas)
            }
        }
        .id(langMgr.refreshID)
        .environment(\.locale, langMgr.effectiveLocale)
    }
}
