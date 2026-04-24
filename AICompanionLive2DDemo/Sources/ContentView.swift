import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = CompanionViewModel()

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.10, blue: 0.16),
                    Color(red: 0.14, green: 0.18, blue: 0.26),
                    Color(red: 0.16, green: 0.12, blue: 0.18)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                HeaderView(affinity: viewModel.affinity, currentOutfit: viewModel.currentOutfit)

                ZStack(alignment: .trailing) {
                    Live2DStageView(state: viewModel.stageState)
                        .padding(.horizontal, 16)
                        .padding(.top, 6)

                    ActionRailView(
                        selectedEmotion: viewModel.stageState.emotion,
                        onEmotion: viewModel.applyEmotion,
                        onMotion: viewModel.playMotion,
                        onOutfit: viewModel.changeOutfit
                    )
                    .padding(.trailing, 14)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                ChatPanelView(
                    messages: viewModel.messages,
                    draft: $viewModel.draft,
                    isSpeaking: viewModel.isSpeaking,
                    onSend: viewModel.sendDraft
                )
            }
        }
        .preferredColorScheme(.dark)
    }
}

private struct HeaderView: View {
    let affinity: Int
    let currentOutfit: Outfit

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Mika")
                    .font(.system(size: 22, weight: .semibold))
                Text("Live2D 技术 Demo")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.62))
            }

            Spacer()

            StatusPill(title: "亲密度", value: "\(affinity)")
            StatusPill(title: "服装", value: currentOutfit.title)
        }
        .padding(.horizontal, 18)
        .padding(.top, 16)
        .padding(.bottom, 10)
    }
}

private struct StatusPill: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text(title)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white.opacity(0.55))
            Text(value)
                .font(.system(size: 13, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(minWidth: 58, alignment: .trailing)
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(.white.opacity(0.10), in: Capsule())
        .overlay(Capsule().stroke(.white.opacity(0.12), lineWidth: 1))
    }
}

private struct ActionRailView: View {
    let selectedEmotion: CompanionEmotion
    let onEmotion: (CompanionEmotion) -> Void
    let onMotion: (CompanionMotion) -> Void
    let onOutfit: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            ForEach(CompanionEmotion.allCases) { emotion in
                IconButton(
                    title: emotion.title,
                    systemName: emotion.icon,
                    isSelected: emotion == selectedEmotion
                ) {
                    onEmotion(emotion)
                }
            }

            Divider()
                .overlay(.white.opacity(0.18))
                .frame(width: 34)
                .padding(.vertical, 4)

            IconButton(title: "打招呼", systemName: "hand.wave.fill") {
                onMotion(.wave)
            }
            IconButton(title: "跳舞", systemName: "music.note") {
                onMotion(.dance)
            }
            IconButton(title: "换衣", systemName: "tshirt.fill") {
                onOutfit()
            }
        }
        .padding(10)
        .background(.black.opacity(0.24), in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(.white.opacity(0.13), lineWidth: 1))
    }
}

private struct IconButton: View {
    let title: String
    let systemName: String
    var isSelected = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 17, weight: .semibold))
                .frame(width: 38, height: 38)
                .foregroundStyle(isSelected ? .black : .white)
                .background(isSelected ? .white : .white.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}

private struct ChatPanelView: View {
    let messages: [ChatMessage]
    @Binding var draft: String
    let isSpeaking: Bool
    let onSend: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(messages) { message in
                            MessageBubble(message: message)
                                .id(message.id)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 4)
                }
                .frame(height: 178)
                .onChange(of: messages.count) { _ in
                    if let last = messages.last {
                        withAnimation(.easeOut(duration: 0.2)) {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
            }

            HStack(spacing: 10) {
                TextField("输入一句话...", text: $draft, axis: .vertical)
                    .lineLimit(1...3)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(.white.opacity(0.12), lineWidth: 1))
                    .submitLabel(.send)
                    .onSubmit(onSend)

                Button(action: onSend) {
                    Image(systemName: isSpeaking ? "waveform" : "paperplane.fill")
                        .font(.system(size: 17, weight: .bold))
                        .frame(width: 44, height: 44)
                        .background(.white, in: RoundedRectangle(cornerRadius: 8))
                        .foregroundStyle(.black)
                }
                .buttonStyle(.plain)
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
                .accessibilityLabel("发送")
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 14)
        }
        .background(.black.opacity(0.24))
    }
}

private struct MessageBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack {
            if message.sender == .user {
                Spacer(minLength: 42)
            }

            Text(message.text)
                .font(.system(size: 15))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(message.sender == .user ? .blue.opacity(0.78) : .white.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(.white.opacity(message.sender == .user ? 0 : 0.12), lineWidth: 1)
                )

            if message.sender == .companion {
                Spacer(minLength: 42)
            }
        }
    }
}

#Preview {
    ContentView()
}
