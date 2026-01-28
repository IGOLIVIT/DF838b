//
//  FrostfinMascot.swift
//  DF838b
//

import SwiftUI

struct FrostfinMascot: View {
    var size: CGFloat = 100
    var bodyColor: Color = Theme.primaryAccent
    var finColor: Color = Theme.accentGlow
    var tailGlowColor: Color = Theme.primaryText
    @State private var glowPulse: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            // Tail glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            tailGlowColor.opacity(0.6 * glowPulse),
                            tailGlowColor.opacity(0.0)
                        ],
                        center: .center,
                        startRadius: size * 0.1,
                        endRadius: size * 0.3
                    )
                )
                .frame(width: size * 0.6, height: size * 0.6)
                .offset(x: -size * 0.15, y: size * 0.1)
            
            // Main body (rounded)
            RoundedRectangle(cornerRadius: size * 0.3)
                .fill(bodyColor)
                .frame(width: size * 0.6, height: size * 0.4)
                .shadow(color: bodyColor.opacity(0.5), radius: 8)
            
            // Fin 1 (top)
            FinShape()
                .fill(finColor)
                .frame(width: size * 0.25, height: size * 0.3)
                .offset(x: -size * 0.15, y: -size * 0.2)
                .rotationEffect(.degrees(-20))
            
            // Fin 2 (middle)
            FinShape()
                .fill(finColor)
                .frame(width: size * 0.25, height: size * 0.3)
                .offset(x: -size * 0.1, y: 0)
                .rotationEffect(.degrees(0))
            
            // Fin 3 (bottom)
            FinShape()
                .fill(finColor)
                .frame(width: size * 0.25, height: size * 0.3)
                .offset(x: -size * 0.15, y: size * 0.2)
                .rotationEffect(.degrees(20))
        }
        .frame(width: size, height: size)
        .onAppear {
            // Static glow, no animation to prevent screen movement
            glowPulse = 1.0
        }
    }
}

struct FinShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

#Preview {
    ZStack {
        Theme.backgroundGradient
            .ignoresSafeArea()
        FrostfinMascot(size: 150)
    }
}
