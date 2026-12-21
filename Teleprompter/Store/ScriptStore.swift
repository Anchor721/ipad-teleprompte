import SwiftUI

@MainActor
final class ScriptStore: ObservableObject {
    @Published private(set) var scripts: [Script] = []

    private let storageKey = "teleprompter.scripts.v1"

    init() {
        load()
    }

    func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            scripts = [.sample]
            save()
            return
        }

        if let decoded = try? JSONDecoder().decode([Script].self, from: data) {
            scripts = decoded
        } else {
            // 数据无法解析时先备份原始数据，再展示示例稿，尽量保留恢复的可能。
            UserDefaults.standard.set(data, forKey: storageKey + ".corrupt")
            scripts = [.sample]
        }
    }

    func save() {
        guard let data = try? JSONEncoder().encode(scripts) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    @discardableResult
    func createScript() -> Script {
        let script = Script(title: "未命名脚本", body: "")
        scripts.insert(script, at: 0)
        save()
        return script
    }

    func delete(_ script: Script) {
        scripts.removeAll { $0.id == script.id }
        save()
    }

    /// 让编辑界面直接读写 store 中的脚本，并在每次改动后自动保存。
    func binding(for id: UUID) -> Binding<Script>? {
        guard scripts.contains(where: { $0.id == id }) else { return nil }

        return Binding(
            get: {
                self.scripts.first(where: { $0.id == id }) ?? Script()
            },
            set: { newValue in
                guard let index = self.scripts.firstIndex(where: { $0.id == id }) else { return }
                var updated = newValue
                updated.updatedAt = Date()
                self.scripts[index] = updated
                self.save()
            }
        )
    }
}
