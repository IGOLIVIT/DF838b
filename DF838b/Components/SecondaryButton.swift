//
//  SecondaryButton.swift
//  DF838b
//

import SwiftUI

struct SecondaryButton: View {
    let title: String
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Theme.primaryAccent)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.buttonHeight)
                .background(
                    Theme.cardBackground
                        .overlay(
                            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                                .stroke(Theme.primaryAccent, lineWidth: 2)
                        )
                )
                .cornerRadius(Theme.cornerRadius)
                .scaleEffect(isPressed ? 0.96 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = false
                    }
                }
        )
    }
}

#Preview {
    ZStack {
        Theme.backgroundGradient
            .ignoresSafeArea()
        SecondaryButton(title: "Back") {}
            .padding()
    }
}
