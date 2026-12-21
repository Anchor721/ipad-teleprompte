import Foundation

struct Script: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var body: String
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String = "未命名脚本",
        body: String = "",
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.body = body
        self.updatedAt = updatedAt
    }

    /// 去掉空白后的字符数，对中文稿件更直观。
    var characterCount: Int {
        body.filter { !$0.isWhitespace }.count
    }
}

extension Script {
    static let sample = Script(
        title: "欢迎使用提词器",
        body: """
        欢迎使用提词器。

        点击下方的「开始提词」，文字就会按照设定的速度自动向上滚动。

        在提词界面里：
        轻点屏幕，可以显示或隐藏控制面板；
        上下拖动屏幕，可以手动调整文字位置；
        拖动速度滑块，可以随时调整滚动速度；
        点击镜像按钮，可以让文字左右或上下翻转，方便搭配提词器玻璃使用。

        当你读完最后一行，滚动会自动停下。

        把这段文字替换成你的口播稿，就可以开始录制了。
        """
    )
}
