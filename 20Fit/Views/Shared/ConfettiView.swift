//
//  ConfettiView.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import SwiftUI
import UIKit

struct ConfettiView: UIViewRepresentable {
    func makeUIView(context: Context) -> ConfettiUIView {
        let view = ConfettiUIView()
        return view
    }
    
    func updateUIView(_ uiView: ConfettiUIView, context: Context) {
        // Only start if not already started
        if uiView.emitterLayer == nil {
            uiView.startConfetti()
        }
    }
}

class ConfettiUIView: UIView {
    var emitterLayer: CAEmitterLayer?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundColor = .clear
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        emitterLayer?.frame = bounds
        emitterLayer?.emitterPosition = CGPoint(x: bounds.width / 2, y: -10)
        emitterLayer?.emitterSize = CGSize(width: bounds.width, height: 1)
    }
    
    func startConfetti() {
        // Remove existing layer if any
        emitterLayer?.removeFromSuperlayer()
        
        let layer = CAEmitterLayer()
        layer.frame = bounds
        layer.emitterPosition = CGPoint(x: bounds.width / 2, y: -10)
        layer.emitterShape = .line
        layer.emitterSize = CGSize(width: bounds.width, height: 1)
        
        let colors: [UIColor] = [
            .systemRed, .systemBlue, .systemGreen, .systemYellow,
            .systemOrange, .systemPurple, .systemPink
        ]
        
        var cells: [CAEmitterCell] = []
        
        for color in colors {
            let cell = CAEmitterCell()
            cell.birthRate = 3
            cell.lifetime = 3.0
            cell.velocity = 100
            cell.velocityRange = 50
            cell.emissionRange = .pi / 4
            cell.spin = 3.5
            cell.spinRange = 1.0
            cell.scaleRange = 0.25
            cell.scale = 0.1
            cell.contents = createConfettiImage(color: color).cgImage
            cells.append(cell)
        }
        
        layer.emitterCells = cells
        self.layer.addSublayer(layer)
        emitterLayer = layer
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            layer.birthRate = 0
        }
    }
    
    private func createConfettiImage(color: UIColor) -> UIImage {
        let size = CGSize(width: 10, height: 10)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            color.setFill()
            context.cgContext.fillEllipse(in: CGRect(origin: .zero, size: size))
        }
    }
}

struct ConfettiOverlay: ViewModifier {
    @Binding var show: Bool
    
    func body(content: Content) -> some View {
        ZStack {
            content
            if show {
                ConfettiView()
                    .allowsHitTesting(false)
            }
        }
    }
}

extension View {
    func confettiOverlay(show: Binding<Bool>) -> some View {
        modifier(ConfettiOverlay(show: show))
    }
}

