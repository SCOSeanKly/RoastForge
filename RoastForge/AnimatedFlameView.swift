//
//  AnimatedFlameView.swift
//  RoastForge
//
//  Created by Sean Kelly on 25/08/2025.
//

import SwiftUI
import Vortex

// MARK: - Animated Flame View Component
struct AnimatedFlameView: View {
    let size: CGFloat
    let vortexHeight: CGFloat
    
    init(size: CGFloat = 80, vortexHeight: CGFloat = 200) {
        self.size = size
        self.vortexHeight = vortexHeight
    }
    
    var body: some View {
        ZStack {
            VortexView(.fire) {
                Circle()
                    .fill(.red)
                    .blendMode(.plusLighter)
                    .blur(radius: 10)
                    .frame(width: 22)
                    .tag("circle")
            }
            .frame(height: vortexHeight)
            .offset(y: 20)
            .scaleEffect(1.2)
            .mask {
                Image(systemName: "flame.fill")
                    .font(.system(size: size))
                    .foregroundStyle(.orange.gradient)
            }
            
            Image(systemName: "flame")
                .font(.system(size: size + 4))
                .foregroundColor(.white.opacity(0.3))
            
            Image(systemName: "flame")
                .font(.system(size: size))
                .foregroundColor(.black)
        }
        .frame(height: 100)
    }
}

// MARK: - Usage Examples

// Default size (80pt flame)
// AnimatedFlameView()

// Custom size (120pt flame with taller vortex)
// AnimatedFlameView(size: 120, vortexHeight: 300)

// Small version (50pt flame)
// AnimatedFlameView(size: 50, vortexHeight: 150)
