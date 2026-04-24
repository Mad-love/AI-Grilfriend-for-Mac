import Foundation

struct MockCompanionResponseEngine {
    func respond(to text: String) -> CompanionResponse {
        let normalized = text.lowercased()

        if normalized.contains("跳舞") || normalized.contains("dance") {
            return CompanionResponse(
                reply: "好呀，我给你跳一小段。正式版会播放 Live2D 的舞蹈 motion 文件。",
                emotion: .happy,
                motion: .dance,
                affinityDelta: 2
            )
        }

        if normalized.contains("换衣") || normalized.contains("衣服") || normalized.contains("outfit") {
            return CompanionResponse(
                reply: "可以，我等下就换一套。第一版建议用多个 model3.json 做稳定换装。",
                emotion: .shy,
                motion: .changeClothes,
                affinityDelta: 1
            )
        }

        if normalized.contains("生气") || normalized.contains("讨厌") {
            return CompanionResponse(
                reply: "哼，我有一点点不开心。你可以点右侧表情按钮观察状态切换。",
                emotion: .angry,
                motion: .idle,
                affinityDelta: 0
            )
        }

        if normalized.contains("你好") || normalized.contains("hello") || normalized.contains("hi") {
            return CompanionResponse(
                reply: "你好呀，我现在可以打招呼、换表情、朗读回复，还能驱动嘴型参数。",
                emotion: .happy,
                motion: .wave,
                affinityDelta: 1
            )
        }

        return CompanionResponse(
            reply: "我听到了。后续接入大模型时，可以让接口返回 reply、emotion、motion 和 affinity_delta。",
            emotion: .curious,
            motion: .idle,
            affinityDelta: 1
        )
    }
}
