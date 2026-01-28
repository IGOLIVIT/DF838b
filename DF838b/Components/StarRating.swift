//
//  StarRating.swift
//  DF838b
//

import SwiftUI

struct StarRating: View {
    let stars: Int
    let maxStars: Int = 3
    var size: CGFloat = 20
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<maxStars, id: \.self) { index in
                Image(systemName: index < stars ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundColor(index < stars ? Theme.accentGlow : Theme.secondaryText.opacity(0.3))
            }
        }
    }
}

#Preview {
    ZStack {
        Theme.backgroundGradient
            .ignoresSafeArea()
        VStack(spacing: 20) {
            StarRating(stars: 0)
            StarRating(stars: 1)
            StarRating(stars: 2)
            StarRating(stars: 3)
        }
    }
}
