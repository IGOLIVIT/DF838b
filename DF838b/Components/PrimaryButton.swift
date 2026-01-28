//
//  PrimaryButton.swift
//  DF838b
//

import SwiftUI

struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    var isDisabled: Bool = false
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Theme.primaryText)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.buttonHeight)
                .background(
                    Theme.accentGradient
                        .opacity(isDisabled ? 0.5 : 1.0)
                )
                .cornerRadius(Theme.cornerRadius)
                .shadow(color: Theme.primaryAccent.opacity(0.3), radius: isPressed ? 4 : 8)
                .scaleEffect(isPressed ? 0.96 : 1.0)
        }
        .disabled(isDisabled)
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isDisabled {
                        withAnimation(.easeInOut(duration: 0.1)) {
                            isPressed = true
                        }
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
        VStack(spacing: 20) {
            PrimaryButton(title: "Continue") {}
            PrimaryButton(title: "Disabled", isDisabled: true) {}
        }
        .padding()
    }
}
