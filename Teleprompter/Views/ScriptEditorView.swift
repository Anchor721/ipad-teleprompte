import SwiftUI

@MainActor
struct ScriptEditorView: View {
    @EnvironmentObject private var store: ScriptStore
    @Environment(\.dismiss) private var dismiss
    let scriptID: UUID

    @AppStorage(SettingsKeys.fontSize) private var fontSize: Double = SettingsKeys.defaultFontSize
    @AppStorage(SettingsKeys.speed) private var speed: Double = SettingsKeys.defaultSpeed
    @AppStorage(SettingsKeys.mirrorHorizontal) private var mirrorHorizontal = false
    @AppStorage(SettingsKeys.mirrorVertical) private var mirrorVertical = false

    @State private var showPrompter = false
    @State private var showSettings = false
    @FocusState private var editorFocused: Bool

    var body: some View {
        Group {
            if let script = store.binding(for: scriptID) {
                editor(script: script)
            } else {
                Text("这份脚本已不存在")
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func editor(script: Binding<Script>) -> some View {
        VStack(spacing: 0) {
            titleField(script: script)
            bodyEditor(script: script)
        }
        .background(Color(.systemBackground))
        .safeAreaInset(edge: .bottom) {
            bottomBar(script: script)
        }
        .navigationTitle("编辑脚本")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("关闭") {
                    editorFocused = false
                    dismiss()
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    editorFocused = false
                    showSettings = true
                } label: {
                    Label("提词设置", systemImage: "slider.horizontal.3")
                }
            }
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("完成") {
                    editorFocused = false
                }
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .fullScreenCover(isPresented: $showPrompter) {
            PrompterView(title: script.wrappedValue.title, text: script.wrappedValue.body)
        }
    }

    private func titleField(script: Binding<Script>) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            TextField("脚本标题", text: script.title)
                .font(.title2.bold())
                .textFieldStyle(.plain)
                .submitLabel(.done)
                .focused($editorFocused)
            Divider()
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
    }

    private func bodyEditor(script: Binding<Script>) -> some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: script.body)
                .font(.system(size: 18))
                .lineSpacing(6)
                .padding(.horizontal, 15)
                .padding(.top, 8)
                .focused($editorFocused)

            if script.wrappedValue.body.isEmpty {
                Text("在这里输入或粘贴你的提词稿…")
                    .font(.system(size: 18))
                    .foregroundStyle(.tertiary)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .allowsHitTesting(false)
            }
        }
    }

    private func bottomBar(script: Binding<Script>) -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                metricChip(icon: "speedometer", text: "速度 \(Int(speed))")
                metricChip(icon: "textformat.size", text: "字号 \(Int(fontSize))")
                if mirrorHorizontal || mirrorVertical {
                    metricChip(icon: "arrow.left.and.right", text: "镜像")
                }
                Spacer(minLength: 0)
            }

            Button {
                editorFocused = false
                showPrompter = true
            } label: {
                Label("开始提词", systemImage: "play.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .disabled(isBodyEmpty(script.wrappedValue.body))
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 10)
        .background(.ultraThinMaterial)
    }

    private func metricChip(icon: String, text: String) -> some View {
        Label(text, systemImage: icon)
            .font(.caption.weight(.medium))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color(.secondarySystemBackground), in: Capsule())
    }

    private func isBodyEmpty(_ body: String) -> Bool {
        body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
