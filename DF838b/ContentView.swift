//
//  ContentView.swift
//  DF838b
//
//  Created by IGOR on 27/01/2026.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var progressStore = ProgressStore()
    
    var body: some View {
        Group {
            if progressStore.progress.hasCompletedOnboarding {
                HomeView(progressStore: progressStore)
            } else {
                OnboardingView(progressStore: progressStore)
            }
        }
    }
}

#Preview {
    ContentView()
}
