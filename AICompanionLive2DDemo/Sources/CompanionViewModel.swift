import AVFoundation
import Foundation

@MainActor
final class CompanionViewModel: NSObject, ObservableObject {
    @Published var stageState = Live2DStageState()
    @Published var messages: [ChatMessage] = [
        ChatMessage(sender: .companion, text: "你好，我是 Mika。这个 Demo 已经预留了 Live2D 接入点。")
    ]
    @Published var draft = ""
    @Published var affinity = 1
    @Published var currentOutfit: Outfit = .casual
    @Published var isSpeaking = false

    private let speechSynthesizer = AVSpeechSynthesizer()
    private let responseEngine = MockCompanionResponseEngine()
    private var mouthTimer: Timer?

    override init() {
        super.init()
        speechSynthesizer.delegate = self
    }

    func sendDraft() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        draft = ""
        messages.append(ChatMessage(sender: .user, text: text))

        let response = responseEngine.respond(to: text)
        messages.append(ChatMessage(sender: .companion, text: response.reply))
        affinity = max(0, affinity + response.affinityDelta)
        applyEmotion(response.emotion)
        playMotion(response.motion)
        speak(response.reply)
    }

    func applyEmotion(_ emotion: CompanionEmotion) {
        stageState.emotion = emotion
    }

    func playMotion(_ motion: CompanionMotion) {
        stageState.motion = motion
        stageState.motionNonce += 1

        if motion == .dance {
            affinity += 1
        }
    }

    func changeOutfit() {
        currentOutfit = currentOutfit.next
        stageState.outfit = currentOutfit
        playMotion(.changeClothes)
    }

    private func speak(_ text: String) {
        if speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking(at: .immediate)
        }

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "zh-CN")
        utterance.rate = 0.48
        utterance.pitchMultiplier = 1.08
        speechSynthesizer.speak(utterance)
    }

    private func startMouthDriver() {
        mouthTimer?.invalidate()
        isSpeaking = true

        mouthTimer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.stageState.mouthOpen = Double.random(in: 0.22...0.96)
            }
        }
    }

    private func stopMouthDriver() {
        mouthTimer?.invalidate()
        mouthTimer = nil
        isSpeaking = false
        stageState.mouthOpen = 0
    }
}

extension CompanionViewModel: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.startMouthDriver()
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.stopMouthDriver()
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.stopMouthDriver()
        }
    }
}
