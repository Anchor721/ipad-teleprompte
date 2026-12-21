import SwiftUI
import UIKit

/// 把隐藏的 UIViewController 放进 SwiftUI 层级，让它成为第一响应者，
/// 从而接收蓝牙键盘、翻页器、自拍遥控器发来的硬件按键。
struct RemoteKeyView: UIViewControllerRepresentable {
    var onCommand: (RemoteCommand) -> Void

    func makeUIViewController(context: Context) -> RemoteKeyViewController {
        let controller = RemoteKeyViewController()
        controller.onCommand = onCommand
        return controller
    }

    func updateUIViewController(_ controller: RemoteKeyViewController, context: Context) {
        controller.onCommand = onCommand
    }
}

final class RemoteKeyViewController: UIViewController {
    var onCommand: ((RemoteCommand) -> Void)?

    override var canBecomeFirstResponder: Bool { true }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        view.isUserInteractionEnabled = false
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(becomeActiveAgain),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        becomeFirstResponder()
    }

    @objc private func becomeActiveAgain() {
        if !isFirstResponder {
            becomeFirstResponder()
        }
    }

    override var keyCommands: [UIKeyCommand]? {
        [
            command(input: " ", action: #selector(togglePlay)),
            command(input: "\r", action: #selector(togglePlay)),
            command(input: UIKeyCommand.inputUpArrow, action: #selector(speedUp)),
            command(input: UIKeyCommand.inputDownArrow, action: #selector(speedDown)),
            command(input: UIKeyCommand.inputLeftArrow, action: #selector(seekBackward)),
            command(input: UIKeyCommand.inputRightArrow, action: #selector(seekForward)),
            command(input: UIKeyCommand.inputPageUp, action: #selector(pageBackward)),
            command(input: UIKeyCommand.inputPageDown, action: #selector(pageForward)),
            command(input: UIKeyCommand.inputHome, action: #selector(restart)),
            command(input: UIKeyCommand.inputEnd, action: #selector(jumpToEnd)),
            command(input: UIKeyCommand.inputEscape, action: #selector(exitPrompter)),

            // iCade 模式按键（MOCUTE-052F 在 GAME 档以 iCade 键盘配对）。
            // 摇杆：w=上（加速）、x=下（减速）、a=左（往后翻页）、d=右（往前翻页）
            command(input: "w", action: #selector(speedUp)),
            command(input: "x", action: #selector(speedDown)),
            command(input: "a", action: #selector(pageBackward)),
            command(input: "d", action: #selector(pageForward)),
            // 按钮：A=y、B=h、C=u、X=j、Y=i、Z=k、L=o、R=l
            // 按要求：Y 快进（加速）、A 快退（减速）、X 向前翻页、B 向后翻页
            command(input: "i", action: #selector(speedUp)),
            command(input: "y", action: #selector(speedDown)),
            command(input: "j", action: #selector(pageForward)),
            command(input: "h", action: #selector(pageBackward)),
            // START / Menu / Select（C=u、Z=k）播放 / 暂停
            command(input: "u", action: #selector(togglePlay)),
            command(input: "k", action: #selector(togglePlay)),
            // L / R（o、l）翻页
            command(input: "o", action: #selector(pageBackward)),
            command(input: "l", action: #selector(pageForward)),
        ]
    }

    private func command(input: String, action: Selector) -> UIKeyCommand {
        let command = UIKeyCommand(input: input, modifierFlags: [], action: action)
        // iOS 15+：方向键、空格等优先交给提词器处理，不被系统焦点导航抢走。
        command.wantsPriorityOverSystemBehavior = true
        return command
    }

    @objc private func togglePlay() { onCommand?(.togglePlay) }
    @objc private func speedUp() { onCommand?(.speedUp) }
    @objc private func speedDown() { onCommand?(.speedDown) }
    @objc private func seekBackward() { onCommand?(.seekBackward) }
    @objc private func seekForward() { onCommand?(.seekForward) }
    @objc private func pageBackward() { onCommand?(.pageBackward) }
    @objc private func pageForward() { onCommand?(.pageForward) }
    @objc private func restart() { onCommand?(.restart) }
    @objc private func jumpToEnd() { onCommand?(.jumpToEnd) }
    @objc private func exitPrompter() { onCommand?(.exit) }
}
