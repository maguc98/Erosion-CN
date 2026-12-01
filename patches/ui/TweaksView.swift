import SwiftUI

struct TweaksView: View {
    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
    private var hasMobileGestalt: Bool { raveSupported() || weOnADebugBuild }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    header

                    VStack(alignment: .leading, spacing: 12) {
                        ErosionSectionHeader(title: "外观与桌面", subtitle: "个性化锁屏与系统交互外观")
                        LazyVGrid(columns: columns, spacing: 12) {
                            ErosionFeatureCard("自定义锁屏壁纸", subtitle: "导入与管理壁纸包", symbol: "photo.on.rectangle.angled", tint: ErosionTheme.lavender) {
                                PosterBoardView()
                            }
                            ErosionFeatureCard("拨号键盘美化", subtitle: "定制原生数字键盘", symbol: "circle.grid.3x3.fill", tint: ErosionTheme.rose) {
                                KeypadView()
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        ErosionSectionHeader(title: "应用与存储", subtitle: "管理容器、缓存和应用数据")
                        LazyVGrid(columns: columns, spacing: 12) {
                            ErosionFeatureCard("应用与游戏存档", subtitle: "备份、暂存与恢复应用数据", symbol: "externaldrive.badge.checkmark", tint: ErosionTheme.mint) {
                                AppDataBackupView()
                            }
                            ErosionFeatureCard("容器缓存扫描", subtitle: "扫描并清理应用缓存", symbol: "shippingbox.fill", tint: ErosionTheme.accent) {
                                CacheCleanerView()
                            }
                        }
                        ErosionFeatureCard(
                            LocalizationManager.isEnglish ? "Splash Ad Cache Blocker" : "开屏广告缓存锁定",
                            subtitle: "管理应用开屏广告缓存",
                            symbol: "lock.shield.fill",
                            tint: ErosionTheme.apricot,
                            wideLayout: true
                        ) {
                            AdCacheBlockerView()
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        ErosionSectionHeader(title: "系统底层", subtitle: "MobileGestalt、系统配置与文件操作")
                        if hasMobileGestalt {
                            LazyVGrid(columns: columns, spacing: 12) {
                                ErosionFeatureCard("MobileGestalt 修改", subtitle: "设备特征、硬件能力与安全备份", symbol: "slider.horizontal.3", tint: ErosionTheme.lavender) {
                                    GestaltView()
                                }
                                ErosionFeatureCard("系统配置与监管", subtitle: "锁屏信息与配置描述文件", symbol: "gearshape.2.fill", tint: ErosionTheme.apricot) {
                                    ConfigView()
                                }
                            }
                            ErosionFeatureCard("任意文件替换", subtitle: "受控的文件替换与操作", symbol: "arrow.left.arrow.right", tint: ErosionTheme.mint, wideLayout: true) {
                                OperationsView()
                            }
                        } else {
                            LazyVGrid(columns: columns, spacing: 12) {
                                ErosionFeatureCard("系统配置与监管", subtitle: "锁屏信息与配置描述文件", symbol: "gearshape.2.fill", tint: ErosionTheme.apricot) {
                                    ConfigView()
                                }
                                ErosionFeatureCard("任意文件替换", subtitle: "受控的文件替换与操作", symbol: "arrow.left.arrow.right", tint: ErosionTheme.mint) {
                                    OperationsView()
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        ErosionSectionHeader(title: "诊断与实验室", subtitle: "只读遥测与跨容器辅助工具")
                        LazyVGrid(columns: columns, spacing: 12) {
                            ErosionFeatureCard("[测试] 电池与温控遥测", subtitle: "查看电源状态与温度数据", symbol: "thermometer.medium", tint: ErosionTheme.rose) {
                                PowerTelemetryView()
                            }
                            ErosionFeatureCard("[测试] 崩溃与后台分析", subtitle: "检查 Crash 与 Jetsam 记录", symbol: "waveform.path.ecg", tint: ErosionTheme.accent) {
                                CrashDiagnosticsView()
                            }
                            ErosionFeatureCard("[测试] 共享组分流规则", subtitle: "管理共享组书签与规则", symbol: "square.3.layers.3d", tint: ErosionTheme.lavender) {
                                AppGroupHubView()
                            }
                            ErosionFeatureCard("[测试] 语音备忘录工具", subtitle: "提取与检查本地语音模型", symbol: "waveform", tint: ErosionTheme.mint) {
                                VoiceMemosAIView()
                            }
                        }
                    }

                    ErosionNoticeCard(
                        title: "实验特性提示",
                        message: "标注为「测试」的模块仍处于实验状态。它们以只读快照方式读取相关系统数据；实际可用性仍受 iOS 版本与设备权限限制。",
                        symbol: "flask.fill",
                        tint: ErosionTheme.apricot
                    )
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 132)
            }
            .background(ErosionTheme.canvas.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("TOOLS")
                .font(.caption.weight(.bold))
                .tracking(2)
                .foregroundStyle(ErosionTheme.accent)
            Text("功能中心")
                .font(.system(size: 28, weight: .bold, design: .rounded))
            Text("按类别整理所有工具，点开即可进入对应功能。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
