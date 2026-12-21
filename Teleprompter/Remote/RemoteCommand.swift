import Foundation

/// 蓝牙键盘、翻页器、自拍遥控器或蓝牙手柄映射出的高层操作。
enum RemoteCommand: Equatable {
    case togglePlay
    case speedUp
    case speedDown
    case seekBackward
    case seekForward
    case pageBackward
    case pageForward
    case restart
    case jumpToEnd
    case toggleControls
    case exit
}
