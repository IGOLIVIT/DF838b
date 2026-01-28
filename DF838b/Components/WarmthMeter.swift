//
//  WarmthMeter.swift
//  DF838b
//

import SwiftUI

struct WarmthMeter: View {
    let current: Double
    let maximum: Double
    
    private var percentage: Double {
        max(0, min(1, current / maximum))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Warmth")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Theme.secondaryText)
                Spacer()
                Text("\(Int(current)) / \(Int(maximum))")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Theme.primaryText)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Theme.cardBackground)
                    
                    // Fill
                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Theme.primaryAccent,
                                    Theme.accentGlow
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * percentage)
                        .animation(.spring(response: 0.3), value: percentage)
                }
            }
            .frame(height: 12)
        }
    }
}

#Preview {
    ZStack {
        Theme.backgroundGradient
            .ignoresSafeArea()
        VStack(spacing: 20) {
            WarmthMeter(current: 75, maximum: 100)
            WarmthMeter(current: 30, maximum: 100)
            WarmthMeter(current: 5, maximum: 100)
        }
        .padding()
    }
}
