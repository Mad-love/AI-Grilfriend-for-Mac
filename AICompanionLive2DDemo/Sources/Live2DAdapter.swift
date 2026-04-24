import Foundation
import SwiftUI
import UIKit

protocol Live2DControlling {
    func loadModel(named modelName: String)
    func setExpression(_ expression: CompanionEmotion)
    func playMotion(_ motion: CompanionMotion)
    func setMouthOpen(_ value: Double)
    func changeOutfit(_ outfit: Outfit)
}

struct Live2DRenderContainer: UIViewRepresentable {
    let state: Live2DStageState

    func makeUIView(context: Context) -> UIView {
        // Replace this UIView with the Cubism Native OpenGL/Metal view after adding Live2D SDK.
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        // Forward state.emotion, state.motion, state.mouthOpen and state.outfit to Cubism here.
    }
}
