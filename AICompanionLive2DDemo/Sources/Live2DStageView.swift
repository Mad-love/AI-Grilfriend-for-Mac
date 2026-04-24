import SwiftUI

struct Live2DStageView: View {
    let state: Live2DStageState

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(.black.opacity(0.18))
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(.white.opacity(0.10), lineWidth: 1))

                BackgroundSetPiece()

                PlaceholderLive2DCharacter(state: state)
                    .frame(width: min(geometry.size.width * 0.72, 340), height: min(geometry.size.height * 0.88, 520))
                    .position(x: geometry.size.width * 0.45, y: geometry.size.height * 0.52)
            }
        }
    }
}

private struct BackgroundSetPiece: View {
    var body: some View {
        VStack {
            Spacer()
            Rectangle()
                .fill(.white.opacity(0.08))
                .frame(height: 88)
        }
        .overlay(alignment: .topLeading) {
            VStack(alignment: .leading, spacing: 6) {
                Text("LIVE")
                    .font(.system(size: 11, weight: .bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.red.opacity(0.82), in: Capsule())
                Text("Cubism SDK 接入后这里替换为真实 Live2D 渲染层")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.58))
            }
            .padding(16)
        }
    }
}

private struct PlaceholderLive2DCharacter: View {
    let state: Live2DStageState

    @State private var idleOffset = false

    private var outfitColor: Color {
        switch state.outfit {
        case .casual:
            return Color(red: 0.20, green: 0.47, blue: 0.82)
        case .idol:
            return Color(red: 0.92, green: 0.32, blue: 0.48)
        case .night:
            return Color(red: 0.30, green: 0.26, blue: 0.48)
        }
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                FaceView(emotion: state.emotion, mouthOpen: state.mouthOpen)
                    .frame(width: 152, height: 152)
                    .zIndex(2)

                ZStack(alignment: .top) {
                    RoundedRectangle(cornerRadius: 70)
                        .fill(outfitColor.gradient)
                        .frame(width: 190, height: 235)
                        .overlay(
                            VStack(spacing: 10) {
                                Text(state.outfit.title)
                                    .font(.system(size: 15, weight: .semibold))
                                Text(state.motion.title)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(.white.opacity(0.72))
                            }
                            .padding(.top, 44),
                            alignment: .top
                        )

                    HStack {
                        Capsule()
                            .fill(outfitColor.opacity(0.85))
                            .frame(width: 40, height: 150)
                            .rotationEffect(.degrees(state.motion == .wave ? -32 : -8), anchor: .top)
                        Spacer()
                        Capsule()
                            .fill(outfitColor.opacity(0.85))
                            .frame(width: 40, height: 150)
                            .rotationEffect(.degrees(state.motion == .dance ? 32 : 8), anchor: .top)
                    }
                    .frame(width: 260)
                    .padding(.top, 22)
                }
                .offset(y: -8)
            }
        }
        .rotationEffect(.degrees(rotationAngle))
        .offset(y: idleOffset ? -8 : 8)
        .scaleEffect(state.motion == .changeClothes ? 1.04 : 1.0)
        .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: idleOffset)
        .animation(.spring(response: 0.36, dampingFraction: 0.62), value: state.motionNonce)
        .onAppear {
            idleOffset = true
        }
    }

    private var rotationAngle: Double {
        switch state.motion {
        case .idle:
            return idleOffset ? -1.5 : 1.5
        case .wave:
            return -3
        case .dance:
            return idleOffset ? -5 : 5
        case .changeClothes:
            return 0
        }
    }
}

private struct FaceView: View {
    let emotion: CompanionEmotion
    let mouthOpen: Double

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(red: 1.0, green: 0.78, blue: 0.68))
            Circle()
                .fill(Color(red: 0.20, green: 0.14, blue: 0.16))
                .frame(width: 176, height: 176)
                .offset(y: -34)
                .mask(
                    VStack(spacing: 0) {
                        Rectangle().frame(height: 70)
                        Spacer()
                    }
                )

            HStack(spacing: 38) {
                EyeView(emotion: emotion)
                EyeView(emotion: emotion)
            }
            .offset(y: -8)

            MouthView(emotion: emotion, open: mouthOpen)
                .offset(y: 38)

            if emotion == .shy {
                HStack(spacing: 72) {
                    Capsule().fill(.pink.opacity(0.45)).frame(width: 28, height: 12)
                    Capsule().fill(.pink.opacity(0.45)).frame(width: 28, height: 12)
                }
                .offset(y: 20)
            }
        }
        .shadow(color: .black.opacity(0.25), radius: 14, y: 8)
    }
}

private struct EyeView: View {
    let emotion: CompanionEmotion

    var body: some View {
        Group {
            switch emotion {
            case .happy:
                Capsule()
                    .stroke(.black.opacity(0.82), lineWidth: 4)
                    .frame(width: 27, height: 12)
            case .angry:
                Circle()
                    .fill(.black.opacity(0.82))
                    .frame(width: 16, height: 19)
                    .rotationEffect(.degrees(-12))
            case .shy:
                Circle()
                    .fill(.black.opacity(0.76))
                    .frame(width: 15, height: 18)
            case .curious:
                Circle()
                    .stroke(.black.opacity(0.84), lineWidth: 4)
                    .frame(width: 20, height: 22)
            }
        }
    }
}

private struct MouthView: View {
    let emotion: CompanionEmotion
    let open: Double

    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(.black.opacity(0.78))
            .frame(width: mouthWidth, height: max(6, 8 + open * 24))
            .overlay(alignment: .bottom) {
                Capsule()
                    .fill(.pink.opacity(0.88))
                    .frame(width: mouthWidth * 0.58, height: 5 + open * 8)
                    .padding(.bottom, 3)
            }
            .animation(.easeOut(duration: 0.08), value: open)
    }

    private var mouthWidth: Double {
        switch emotion {
        case .happy:
            return 34
        case .angry:
            return 18
        case .shy:
            return 24
        case .curious:
            return 28
        }
    }
}
