//
//  FireEmbersView.swift
//  RoastForge
//
//  Created by Sean Kelly on 25/08/2025.
//


import SwiftUI

// Individual particle for the fire effect
struct FireParticle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var opacity: Double
    var hue: Double
    var velocity: CGPoint
    var life: Double
    var maxLife: Double
    
    init(x: CGFloat, y: CGFloat) {
        self.x = x
        self.y = y
        self.size = CGFloat.random(in: 2...8)
        self.opacity = Double.random(in: 0.6...1.0)
        self.hue = Double.random(in: 0...60) // Orange to red range
        self.velocity = CGPoint(
            x: CGFloat.random(in: -20...20),
            y: CGFloat.random(in: -40 ... -10)
        )
        self.life = 1.0
        self.maxLife = Double.random(in: 1.0...3.0)
    }
    
    mutating func update(deltaTime: Double) {
        // Update position
        x += velocity.x * CGFloat(deltaTime)
        y += velocity.y * CGFloat(deltaTime)
        
        // Update velocity (add some randomness and upward drift)
        velocity.x += CGFloat.random(in: -5...5) * CGFloat(deltaTime)
        velocity.y -= CGFloat(20) * CGFloat(deltaTime) // Upward acceleration
        
        // Update life
        life -= deltaTime / maxLife
        
        // Update opacity based on life
        opacity = max(0, life * Double.random(in: 0.5...1.0))
        
        // Change hue as particle ages (redder as it dies)
        hue = max(0, hue - 30 * deltaTime)
    }
    
    var isDead: Bool {
        return life <= 0 || opacity <= 0
    }
}

// Flame shape for the base fire
struct FlameShape: Shape {
    var animationAmount: CGFloat
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let width = rect.width
        let height = rect.height
        
        // Create flame-like shape with animation
        let waveHeight = height * 0.1 * sin(animationAmount * 2)
        let waveHeight2 = height * 0.08 * sin(animationAmount * 3 + 1)
        
        path.move(to: CGPoint(x: width * 0.1, y: height))
        
        // Left side of flame
        path.addCurve(
            to: CGPoint(x: width * 0.3, y: height * 0.7 + waveHeight),
            control1: CGPoint(x: width * 0.1, y: height * 0.9),
            control2: CGPoint(x: width * 0.2, y: height * 0.8)
        )
        
        path.addCurve(
            to: CGPoint(x: width * 0.5, y: height * 0.2 + waveHeight2),
            control1: CGPoint(x: width * 0.35, y: height * 0.5),
            control2: CGPoint(x: width * 0.4, y: height * 0.3)
        )
        
        // Flame tip
        path.addCurve(
            to: CGPoint(x: width * 0.5, y: 0),
            control1: CGPoint(x: width * 0.45, y: height * 0.1),
            control2: CGPoint(x: width * 0.48, y: height * 0.05)
        )
        
        path.addCurve(
            to: CGPoint(x: width * 0.5, y: height * 0.2 + waveHeight2),
            control1: CGPoint(x: width * 0.52, y: height * 0.05),
            control2: CGPoint(x: width * 0.55, y: height * 0.1)
        )
        
        // Right side of flame
        path.addCurve(
            to: CGPoint(x: width * 0.7, y: height * 0.7 + waveHeight),
            control1: CGPoint(x: width * 0.6, y: height * 0.3),
            control2: CGPoint(x: width * 0.65, y: height * 0.5)
        )
        
        path.addCurve(
            to: CGPoint(x: width * 0.9, y: height),
            control1: CGPoint(x: width * 0.8, y: height * 0.8),
            control2: CGPoint(x: width * 0.9, y: height * 0.9)
        )
        
        path.closeSubpath()
        
        return path
    }
}

// Main fire effect view
struct FireEffectView: View {
    @State private var particles: [FireParticle] = []
    @State private var animationAmount: CGFloat = 0
    @State private var lastUpdate = Date()
    
    private let timer = Timer.publish(every: 0.016, on: .main, in: .common).autoconnect() // ~60 FPS
    
    var body: some View {
    
            ZStack {
                // Particles
                ForEach(particles) { particle in
                    Circle()
                        .fill(
                            Color(
                                hue: particle.hue / 360,
                                saturation: 0.8,
                                brightness: 1.0
                            )
                        )
                        .frame(width: particle.size, height: particle.size)
                        .opacity(particle.opacity)
                        .blur(radius: 1)
                        .position(x: particle.x, y: particle.y)
                }
                
                // Ember particles (smaller, more scattered)
                ForEach(particles.filter { $0.size < 4 }) { particle in
                    Circle()
                        .fill(Color.orange)
                        .frame(width: 2, height: 2)
                        .opacity(particle.opacity * 0.7)
                        .position(
                            x: particle.x + CGFloat.random(in: -5...5),
                            y: particle.y + CGFloat.random(in: -5...5)
                        )
                }
            }
      
        
        .onReceive(timer) { _ in
            updateEffect()
        }
        .onAppear {
            lastUpdate = Date()
        }
    }
    
    private func updateEffect() {
        let now = Date()
        let deltaTime = now.timeIntervalSince(lastUpdate)
        lastUpdate = now
        
        // Update animation
        animationAmount += CGFloat(deltaTime * 3)
        
        // Add new particles
        for _ in 0..<3 {
            let baseX = UIScreen.main.bounds.width / 2
            let newParticle = FireParticle(
                x: baseX + CGFloat.random(in: -240...240),
                y: UIScreen.main.bounds.height - 65
            )
            particles.append(newParticle)
        }
        
        // Update existing particles
        for i in particles.indices {
            particles[i].update(deltaTime: deltaTime)
        }
        
        // Remove dead particles
        particles.removeAll { $0.isDead || $0.y < -50 }
        
        // Limit particle count for performance
        if particles.count > 150 {
            particles.removeFirst(particles.count - 150)
        }
    }
}

// Preview and main content view
struct ContentView: View {
    var body: some View {
        FireEffectView()
            .preferredColorScheme(.dark)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}


