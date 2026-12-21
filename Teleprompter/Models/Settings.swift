import SwiftUI

enum SettingsKeys {
    static let fontSize = "prompter.fontSize"
    static let speed = "prompter.speed"
    static let mirrorHorizontal = "prompter.mirrorHorizontal"
    static let mirrorVertical = "prompter.mirrorVertical"
    static let countdown = "prompter.countdown"
    static let alignment = "prompter.alignment"

    static let defaultFontSize: Double = 56
    static let defaultSpeed: Double = 40
    static let minFontSize: Double = 24
    static let maxFontSize: Double = 140
    static let minSpeed: Double = 5
    static let maxSpeed: Double = 200
}

enum TextAlignmentOption: String, CaseIterable, Identifiable {
    case center
    case leading

    var id: String { rawValue }

    var label: String {
        switch self {
        case .center: return "居中"
        case .leading: return "左对齐"
        }
    }

    var textAlignment: TextAlignment {
        switch self {
        case .center: return .center
        case .leading: return .leading
        }
    }

    var frameAlignment: Alignment {
        switch self {
        case .center: return .center
        case .leading: return .leading
        }
    }
}
