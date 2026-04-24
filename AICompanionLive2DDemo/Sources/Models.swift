import Foundation

struct Live2DStageState {
    var emotion: CompanionEmotion = .happy
    var motion: CompanionMotion = .idle
    var outfit: Outfit = .casual
    var mouthOpen: Double = 0
    var motionNonce: Int = 0
}

enum CompanionEmotion: String, CaseIterable, Identifiable {
    case happy
    case angry
    case shy
    case curious

    var id: String { rawValue }

    var title: String {
        switch self {
        case .happy:
            return "开心"
        case .angry:
            return "生气"
        case .shy:
            return "害羞"
        case .curious:
            return "疑惑"
        }
    }

    var icon: String {
        switch self {
        case .happy:
            return "face.smiling.fill"
        case .angry:
            return "flame.fill"
        case .shy:
            return "heart.fill"
        case .curious:
            return "questionmark.circle.fill"
        }
    }
}

enum CompanionMotion: String {
    case idle
    case wave
    case dance
    case changeClothes

    var title: String {
        switch self {
        case .idle:
            return "待机"
        case .wave:
            return "打招呼"
        case .dance:
            return "跳舞"
        case .changeClothes:
            return "换衣"
        }
    }
}

enum Outfit: String, CaseIterable {
    case casual
    case idol
    case night

    var title: String {
        switch self {
        case .casual:
            return "日常"
        case .idol:
            return "偶像"
        case .night:
            return "夜间"
        }
    }

    var next: Outfit {
        let all = Self.allCases
        guard let index = all.firstIndex(of: self) else { return .casual }
        return all[(index + 1) % all.count]
    }
}

struct ChatMessage: Identifiable, Equatable {
    let id = UUID()
    let sender: ChatSender
    let text: String
}

enum ChatSender {
    case user
    case companion
}

struct CompanionResponse {
    let reply: String
    let emotion: CompanionEmotion
    let motion: CompanionMotion
    let affinityDelta: Int
}
