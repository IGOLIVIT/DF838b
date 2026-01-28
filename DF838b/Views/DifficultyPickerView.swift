//
//  DifficultyPickerView.swift
//  DF838b
//

import SwiftUI

struct DifficultyPickerView: View {
    @ObservedObject var progressStore: ProgressStore
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Theme.spacingXLarge) {
                        Text("Choose Difficulty")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Theme.primaryText)
                            .padding(.top, Theme.spacingXLarge)
                        
                        ForEach(Difficulty.allCases) { difficulty in
                            DifficultyCard(
                                difficulty: difficulty,
                                isSelected: progressStore.progress.selectedDifficulty == difficulty
                            ) {
                                progressStore.setDifficulty(difficulty)
                                dismiss()
                            }
                        }
                        
                        Spacer(minLength: Theme.spacingXXLarge)
                    }
                    .padding(.horizontal, Theme.spacingXLarge)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Theme.primaryAccent)
                }
            }
        }
    }
}

struct DifficultyCard: View {
    let difficulty: Difficulty
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            CardView {
                VStack(alignment: .leading, spacing: Theme.spacingMedium) {
                    HStack {
                        Text(difficulty.displayName)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(Theme.primaryText)
                        
                        Spacer()
                        
                        if isSelected {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(Theme.success)
                        }
                    }
                    
                    Text(difficulty.description)
                        .font(.system(size: 14))
                        .foregroundColor(Theme.secondaryText)
                    
                    Divider()
                        .background(Theme.secondaryText.opacity(0.3))
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Warmth:")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Theme.secondaryText)
                            Spacer()
                            Text("\(Int(difficulty.warmthMultiplier * 100))%")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Theme.primaryText)
                        }
                        
                        HStack {
                            Text("Hazards:")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Theme.secondaryText)
                            Spacer()
                            Text("\(Int(difficulty.hazardMultiplier * 100))%")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Theme.primaryText)
                        }
                    }
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cornerRadius)
                    .stroke(isSelected ? Theme.success : Color.clear, lineWidth: 3)
            )
        }
    }
}

#Preview {
    DifficultyPickerView(progressStore: ProgressStore())
}
