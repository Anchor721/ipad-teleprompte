import Combine
import Foundation
import GameController

/// 监听蓝牙游戏手柄（MFi、Xbox、PlayStation、通用 HID 手柄），
/// 把按键转换成提词器操作。
final class RemoteController: ObservableObject {
    let commands = PassthroughSubject<RemoteCommand, Never>()

    private var observers: [NSObjectProtocol] = []
    private var stickDirection = 0
    private var lastStickCommand = Date.distantPast

    init() {
        let center = NotificationCenter.default
        observers.append(center.addObserver(
            forName: .GCControllerDidConnect,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let controller = notification.object as? GCController else { return }
            self?.configure(controller)
        })

        for controller in GCController.controllers() {
            configure(controller)
        }
    }

    deinit {
        observers.forEach { NotificationCenter.default.removeObserver($0) }
    }

    private func send(_ command: RemoteCommand) {
        DispatchQueue.main.async { [weak self] in
            self?.commands.send(command)
        }
    }

    private func configure(_ controller: GCController) {
        if let pad = controller.extendedGamepad {
            bind(extended: pad)
        } else if let pad = controller.gamepad {
            bind(gamepad: pad)
        } else if let pad = controller.microGamepad {
            bind(micro: pad)
        }
    }

    private func bind(extended pad: GCExtendedGamepad) {
        bindButton(pad.buttonA, to: .togglePlay)
        bindButton(pad.buttonB, to: .toggleControls)
        bindButton(pad.buttonX, to: .restart)
        bindButton(pad.buttonY, to: .toggleControls)
        bindButton(pad.leftShoulder, to: .pageBackward)
        bindButton(pad.rightShoulder, to: .pageForward)
        bindButton(pad.dpad.up, to: .speedUp)
        bindButton(pad.dpad.down, to: .speedDown)
        bindButton(pad.dpad.left, to: .seekBackward)
        bindButton(pad.dpad.right, to: .seekForward)
        pad.leftThumbstick.valueChangedHandler = { [weak self] _, x, y in
            self?.handleThumbstick(x: x, y: y)
        }
    }

    private func bind(gamepad pad: GCGamepad) {
        bindButton(pad.buttonA, to: .togglePlay)
        bindButton(pad.buttonB, to: .toggleControls)
        bindButton(pad.buttonX, to: .restart)
        bindButton(pad.buttonY, to: .toggleControls)
        bindButton(pad.leftShoulder, to: .pageBackward)
        bindButton(pad.rightShoulder, to: .pageForward)
        bindButton(pad.dpad.up, to: .speedUp)
        bindButton(pad.dpad.down, to: .speedDown)
        bindButton(pad.dpad.left, to: .seekBackward)
        bindButton(pad.dpad.right, to: .seekForward)
    }

    private func bind(micro pad: GCMicroGamepad) {
        bindButton(pad.buttonA, to: .togglePlay)
        bindButton(pad.buttonX, to: .restart)
        bindButton(pad.dpad.up, to: .speedUp)
        bindButton(pad.dpad.down, to: .speedDown)
        bindButton(pad.dpad.left, to: .seekBackward)
        bindButton(pad.dpad.right, to: .seekForward)
    }

    private func bindButton(_ button: GCControllerButtonInput, to command: RemoteCommand) {
        button.pressedChangedHandler = { [weak self] _, _, pressed in
            guard pressed else { return }
            self?.send(command)
        }
    }

    /// 摇杆当作方向键使用：上下调速，左右前后跳一行，按住时约每 0.2 秒重复一次。
    private func handleThumbstick(x: Float, y: Float) {
        let direction: Int
        if abs(x) > abs(y) {
            direction = x > 0.6 ? 4 : (x < -0.6 ? 3 : 0)
        } else {
            direction = y > 0.6 ? 2 : (y < -0.6 ? 1 : 0)
        }
        DispatchQueue.main.async { [weak self] in
            self?.applyStickDirection(direction)
        }
    }

    private func applyStickDirection(_ direction: Int) {
        if direction == 0 {
            stickDirection = 0
            return
        }
        let now = Date()
        if direction == stickDirection, now.timeIntervalSince(lastStickCommand) < 0.2 {
            return
        }
        stickDirection = direction
        lastStickCommand = now
        let command: RemoteCommand
        switch direction {
        case 1: command = .speedUp
        case 2: command = .speedDown
        case 3: command = .seekBackward
        default: command = .seekForward
        }
        commands.send(command)
    }
}
