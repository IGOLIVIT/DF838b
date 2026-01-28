//
//  OnboardingView.swift
//  DF838b
//

import SwiftUI

struct OnboardingView: View {
    @ObservedObject var progressStore: ProgressStore
    @State private var currentPage = 0
    
    let pages = [
        OnboardingPage(
            text: "Beneath the ice, a glow is lost…",
            description: ""
        ),
        OnboardingPage(
            text: "Trace safe routes through frozen circuits.",
            description: ""
        ),
        OnboardingPage(
            text: "Master worlds. Collect relics. Survive the abyss.",
            description: ""
        )
    ]
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient
                .ignoresSafeArea()
            
            // Parallax bubbles
            ForEach(0..<5, id: \.self) { index in
                Circle()
                    .fill(Theme.primaryAccent.opacity(0.1))
                    .frame(width: CGFloat.random(in: 20...60))
                    .offset(
                        x: CGFloat.random(in: -200...200),
                        y: CGFloat.random(in: -400...400)
                    )
                    .animation(
                        Animation.easeInOut(duration: Double.random(in: 3...6))
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.5),
                        value: currentPage
                    )
            }
            
            TabView(selection: $currentPage) {
                ForEach(0..<pages.count, id: \.self) { index in
                    OnboardingPageView(page: pages[index])
                        .tag(index)
                }
            }
            .tabViewStyle(.page)
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            
            VStack {
                Spacer()
                
                PrimaryButton(
                    title: currentPage == pages.count - 1 ? "Start" : "Continue"
                ) {
                    if currentPage < pages.count - 1 {
                        withAnimation {
                            currentPage += 1
                        }
                    } else {
                        progressStore.completeOnboarding()
                    }
                }
                .padding(.horizontal, Theme.spacingXLarge)
                .padding(.bottom, Theme.spacingXXLarge)
            }
        }
    }
}

struct OnboardingPage {
    let text: String
    let description: String
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: Theme.spacingXXLarge) {
            Spacer()
            
            FrostfinMascot(size: 180)
                .padding(.bottom, Theme.spacingXLarge)
            
            VStack(spacing: Theme.spacingLarge) {
                Text(page.text)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(Theme.primaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.spacingXLarge)
                
                if !page.description.isEmpty {
                    Text(page.description)
                        .font(.system(size: 16))
                        .foregroundColor(Theme.secondaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Theme.spacingXLarge)
                }
            }
            
            Spacer()
        }
    }
}

#Preview {
    OnboardingView(progressStore: ProgressStore())
}
