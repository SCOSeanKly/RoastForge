//
//  RoastCounter.swift
//  RoastForge
//
//  Created by Sean Kelly on 25/08/2025.
//

import SwiftUI

// MARK: - Roast Token Flame Indicator
struct RoastTokenFlame: View {
    let currentTokens: Int
    let maxTokens: Int
    var body: some View {
        ZStack {
            // Back: empty flame
            Image(systemName: "flame")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .foregroundColor(.gray.opacity(0.50))
                .shadow(radius: 2)
                .frame(width: 44, height: 44)

            // Front: filled portion, clipped to usage
            Image(systemName: "flame.fill")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .foregroundStyle(LinearGradient(colors: [.yellow, .orange, .red], startPoint: .top, endPoint: .bottom))
                .frame(width: 44, height: 44)
                .mask {
                    // Fill fractionally from bottom up
                    GeometryReader { geo in
                        let fill = CGFloat(currentTokens) / CGFloat(max(1,maxTokens))
                        Rectangle()
                            .frame(width: geo.size.width, height: geo.size.height * fill)
                            .position(x: geo.size.width/2, y: geo.size.height - (geo.size.height * fill)/2)
                    }
                }
                .animation(.easeInOut, value: currentTokens)

            // Count overlay
            Text("\(currentTokens)")
                .font(.system(size: 19, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.55), radius: 3, x: 0, y: 1)
                .padding(.top, 1)
        }
        .frame(width: 44, height: 44)
        .accessibilityLabel("Roast tokens: \(currentTokens) out of \(maxTokens)")
    }
}

// MARK: - Preview
#Preview("RoastTokenFlame full/empty/mid") {
    VStack(spacing: 24) {
        RoastTokenFlame(currentTokens: 10, maxTokens: 10)
        RoastTokenFlame(currentTokens: 5, maxTokens: 10)
        RoastTokenFlame(currentTokens: 1, maxTokens: 10)
        RoastTokenFlame(currentTokens: 0, maxTokens: 10)
    }
    .padding()
    .background(.black)
}
