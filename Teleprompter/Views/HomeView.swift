import SwiftUI

@MainActor
struct HomeView: View {
    @EnvironmentObject private var store: ScriptStore
    @State private var showSettings = false
    @State private var editorTarget: EditorTarget?

    private var sortedScripts: [Script] {
        store.scripts.sorted { $0.updatedAt > $1.updatedAt }
    }

    var body: some View {
        NavigationView {
            Group {
                if sortedScripts.isEmpty {
                    emptyState
                } else {
                    scriptList
                }
            }
            .navigationTitle("提词器")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showSettings = true
                    } label: {
                        Label("提词设置", systemImage: "gearshape")
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        openNewScript()
                    } label: {
                        Label("新建脚本", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
        }
        .navigationViewStyle(.stack)
        .sheet(item: $editorTarget) { target in
            NavigationView {
                ScriptEditorView(scriptID: target.id)
            }
            .navigationViewStyle(.stack)
            .environmentObject(store)
        }
    }

    private var scriptList: some View {
        List {
            Section {
                ForEach(sortedScripts) { script in
                    Button {
                        editorTarget = EditorTarget(id: script.id)
                    } label: {
                        HStack(spacing: 10) {
                            ScriptRow(script: script)
                            Spacer(minLength: 0)
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .onDelete(perform: deleteScripts)
            } header: {
                Text("我的脚本")
            } footer: {
                Text("轻点脚本进入编辑，再点击「开始提词」进入全屏提词。")
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Image(systemName: "text.viewfinder")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)
            Text("还没有提词稿")
                .font(.title3.bold())
            Text("新建一份脚本，粘贴或输入你的口播稿，\n就能开始全屏提词。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button {
                openNewScript()
            } label: {
                Label("新建脚本", systemImage: "plus")
                    .font(.headline)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func openNewScript() {
        let script = store.createScript()
        editorTarget = EditorTarget(id: script.id)
    }

    private func deleteScripts(at offsets: IndexSet) {
        let items = sortedScripts
        for index in offsets where items.indices.contains(index) {
            store.delete(items[index])
        }
    }
}

private struct EditorTarget: Identifiable {
    let id: UUID
}

private struct ScriptRow: View {
    let script: Script

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(script.title.isEmpty ? "未命名脚本" : script.title)
                .font(.headline)
                .lineLimit(1)
            HStack(spacing: 10) {
                Text("\(script.characterCount) 字")
                Text(script.updatedAt, style: .date)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}
