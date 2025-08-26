//
//  WiggleModifier.swift
//  RoastForge
//
//  Created by Sean Kelly on 26/08/2025.
//


import SwiftUI

extension View {
    /// - Parameters:
    ///   - active: start/stop jiggle
    ///   - speed: >1.0 = faster, <1.0 = slower (default 1.0)
    ///   - angleAmp: peak rotation in degrees (default 2)
    ///   - bobAmp: vertical bob in points (default 2)
    func jiggle(active: Bool,
                speed: Double = 1.0,
                angleAmp: Double = 2.0,
                bobAmp: CGFloat = 2.0) -> some View {
        modifier(TimeJiggleModifier(active: active,
                                    speed: speed,
                                    angleAmp: angleAmp,
                                    bobAmp: bobAmp))
    }
}

private struct TimeJiggleModifier: ViewModifier {
    let active: Bool
    let speed: Double
    let angleAmp: Double
    let bobAmp: CGFloat

    @State private var seed: Double = .random(in: 0...10_000)
    @State private var start: Date? = nil

    func body(content: Content) -> some View {
        TimelineView(.animation) { timeline in
            let now = timeline.date

            if active, let start {
                let t = now.timeIntervalSince(start)

                // Base frequencies (≈ Hz). Multiplied by `speed`.
                let f1 = (6.0 + seed.truncatingRemainder(dividingBy: 2.0)) * max(speed, 0.01)
                let f2 = (7.0 + (seed / 2).truncatingRemainder(dividingBy: 2.0)) * max(speed, 0.01)

                let angle = sin(t * f1) * angleAmp               // Double
                let bob   = CGFloat(sin(t * f2)) * bobAmp        // CGFloat

                content
                    .rotationEffect(.degrees(angle))
                    .offset(y: bob)
                    .animation(nil, value: active) // prevent implicit lingering
            } else {
                // Rest state
                content
                    .rotationEffect(.degrees(0))
                    .offset(y: 0)
                    .animation(nil, value: active)
            }
        }
        .onChange(of: active) { isActive in
            if isActive {
                seed = .random(in: 0...10_000)
                start = Date()   // fresh phase each time
            } else {
                start = nil      // stops instantly
            }
        }
        .onAppear {
            if active && start == nil {
                seed = .random(in: 0...10_000)
                start = Date()
            }
        }
    }
}
