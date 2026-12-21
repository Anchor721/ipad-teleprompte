import SwiftUI

@MainActor
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    @AppStorage(SettingsKeys.fontSize) private var fontSize: Double = SettingsKeys.defaultFontSize
    @AppStorage(SettingsKeys.speed) private var speed: Double = SettingsKeys.defaultSpeed
    @AppStorage(SettingsKeys.mirrorHorizontal) private var mirrorHorizontal = false
    @AppStorage(SettingsKeys.mirrorVertical) private var mirrorVertical = false
    @AppStorage(SettingsKeys.countdown) private var countdown = true
    @AppStorage(SettingsKeys.alignment) private var alignmentRaw = TextAlignmentOption.center.rawValue

    var body: some View {
        NavigationView {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("滚动速度")
                            Spacer()
                            Text("\(Int(speed)) 点/秒")
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                        Slider(value: $speed, in: SettingsKeys.minSpeed...SettingsKeys.maxSpeed, step: 1)
                        Text("数值越大滚动越快；字号调大后，可以适当调快速度。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Toggle("开始前 3 秒倒计时", isOn: $countdown)
                } header: {
                    Text("滚动")
                }

                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("字号")
                            Spacer()
                            Text("\(Int(fontSize)) pt")
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                        Slider(
                            value: $fontSize,
                            in: SettingsKeys.minFontSize...SettingsKeys.maxFontSize,
                            step: 2
                        )
                        Text("开播后也可以用控制面板上的加减号临时调整。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Picker("对齐方式", selection: $alignmentRaw) {
                        ForEach(TextAlignmentOption.allCases) { option in
                            Text(option.label).tag(option.rawValue)
                        }
                    }
                } header: {
                    Text("文字")
                }

                Section {
                    Toggle("左右镜像", isOn: $mirrorHorizontal)
                    Toggle("上下镜像", isOn: $mirrorVertical)
                } header: {
                    Text("镜像")
                } footer: {
                    Text("搭配提词器玻璃或分光镜时，通常开启「左右镜像」。")
                }

                Section {
                    VStack(alignment: .leading, spacing: 9) {
                        remoteRow("空格 / 回车", "播放或暂停")
                        remoteRow("↑ / ↓", "加快或减慢滚动速度")
                        remoteRow("← / →", "后退或前进一行")
                        remoteRow("Page Up / Page Down", "后退或前进一屏")
                        remoteRow("R", "回到开头")
                        remoteRow("Esc", "退出提词")
                        Text("蓝牙手柄：A 播放 / 暂停，十字键调节，LB / RB 翻页，B 显示或隐藏面板。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.top, 4)
                        Text("遥控器需工作在键盘 / 翻页器模式；只发送音量键的相机快门模式无法被 App 识别。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("蓝牙遥控器 / 键盘")
                } footer: {
                    Text("先在系统「设置 → 蓝牙」里连接遥控器或手柄，再进入提词界面即可使用。")
                }

                Section {
                    Text("所有设置会自动保存，并应用到每一份脚本。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("提词设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
        .navigationViewStyle(.stack)
    }

    private func remoteRow(_ key: String, _ action: String) -> some View {
        HStack(spacing: 12) {
            Text(key)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Color(.tertiarySystemBackground),
                    in: RoundedRectangle(cornerRadius: 6, style: .continuous)
                )
            Text(action)
                .font(.subheadline)
        }
    }
}
