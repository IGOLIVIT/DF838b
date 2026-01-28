//
//  LevelPlayView.swift
//  DF838b
//

import SwiftUI

struct LevelPlayView: View {
    let worldId: String
    let levelNumber: Int
    @ObservedObject var progressStore: ProgressStore
    @StateObject private var gameLevel: GameLevel
    @State private var gameState: GameLevel.GameState = .playing
    @State private var showPause = false
    @State private var showResult = false
    @State private var gameTimer: Timer?
    @State private var showInstructions = true
    @State private var nextLevelToOpen: Int? = nil
    @Environment(\.dismiss) var dismiss
    
    init(worldId: String, levelNumber: Int, progressStore: ProgressStore) {
        self.worldId = worldId
        self.levelNumber = levelNumber
        self.progressStore = progressStore
        
        let definition = LevelDefinition.getDefinition(worldId: worldId, levelNumber: levelNumber)
        let level = LevelGenerator.generateLevel(definition, difficulty: progressStore.progress.selectedDifficulty)
        _gameLevel = StateObject(wrappedValue: level)
    }
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Instructions overlay
                if showInstructions {
                    InstructionsOverlay(onDismiss: {
                        showInstructions = false
                    })
                }
                // Header
                HStack {
                    Button {
                        showPause = true
                    } label: {
                        Image(systemName: "pause.fill")
                            .font(.system(size: 20))
                            .foregroundColor(Theme.primaryText)
                            .padding(Theme.spacingMedium)
                            .background(Theme.cardBackground)
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    Text("Level \(levelNumber)")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Theme.primaryText)
                    
                    Spacer()
                    
                    Button {
                        gameLevel.reset()
                        gameState = .playing
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 20))
                            .foregroundColor(Theme.primaryText)
                            .padding(Theme.spacingMedium)
                            .background(Theme.cardBackground)
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, Theme.spacingLarge)
                .padding(.top, Theme.spacingLarge)
                
                // Warmth meter
                VStack(spacing: Theme.spacingMedium) {
                    WarmthMeter(current: gameLevel.currentWarmth, maximum: gameLevel.startWarmth)
                    
                    if gameLevel.isRunning {
                        HStack {
                            Text("Warmth decreasing...")
                                .font(.system(size: 12))
                                .foregroundColor(Theme.secondaryText)
                            Spacer()
                            if gameLevel.currentWarmth < gameLevel.startWarmth * 0.3 {
                                Text("⚠️ Low warmth!")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Theme.danger)
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.spacingXLarge)
                .padding(.top, Theme.spacingLarge)
                
                // Game grid
                ScrollView {
                    VStack(spacing: Theme.spacingMedium) {
                        // Path info
                        if !gameLevel.selectedPath.isEmpty {
                            HStack {
                                if gameLevel.isRunning {
                                    Text("Progress: \(gameLevel.currentPathIndex + 1) / \(gameLevel.selectedPath.count)")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(Theme.primaryAccent)
                                } else {
                                    Text("Path: \(gameLevel.selectedPath.count) nodes")
                                        .font(.system(size: 14))
                                        .foregroundColor(Theme.secondaryText)
                                }
                                Spacer()
                                if gameLevel.selectedPath.last?.nodeType == .exit {
                                    Text("✓ Path to exit")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(Theme.success)
                                }
                            }
                            .padding(.horizontal, Theme.spacingXLarge)
                            .padding(.top, Theme.spacingMedium)
                        }
                        
                        ForEach(0..<gameLevel.gridHeight, id: \.self) { y in
                            HStack(spacing: Theme.spacingMedium) {
                                ForEach(0..<gameLevel.gridWidth, id: \.self) { x in
                                    if let node = gameLevel.getNode(at: x, y: y) {
                                        let isCurrent = gameLevel.isRunning && 
                                            gameLevel.currentPathIndex < gameLevel.selectedPath.count &&
                                            gameLevel.selectedPath[gameLevel.currentPathIndex].id == node.id
                                        let isVisited = gameLevel.isRunning && 
                                            gameLevel.currentPathIndex > 0 &&
                                            gameLevel.selectedPath[0..<gameLevel.currentPathIndex].contains(where: { $0.id == node.id })
                                        
                                        NodeView(
                                            node: node,
                                            isRunning: gameLevel.isRunning,
                                            hasPath: !gameLevel.selectedPath.isEmpty,
                                            isCurrentNode: isCurrent,
                                            isVisited: isVisited
                                        ) {
                                            if !gameLevel.isRunning {
                                                gameLevel.toggleNodeInPath(node)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(Theme.spacingXLarge)
                }
                
                // Controls
                VStack(spacing: Theme.spacingLarge) {
                    if gameLevel.shieldPulseActive {
                        ShieldPulseButton {
                            gameLevel.handleShieldPulse()
                        }
                        .transition(.scale.combined(with: .opacity))
                    }
                    
                    if !gameLevel.isRunning {
                        VStack(spacing: Theme.spacingMedium) {
                            if gameLevel.selectedPath.isEmpty {
                                Text("Tap nodes to build a path from start to exit")
                                    .font(.system(size: 12))
                                    .foregroundColor(Theme.secondaryText)
                                    .multilineTextAlignment(.center)
                            } else if gameLevel.selectedPath.last?.nodeType != .exit {
                                Text("⚠️ Path must end at exit")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Theme.danger)
                            }
                            
                            PrimaryButton(title: "Start Run") {
                                withAnimation {
                                    gameLevel.startRun()
                                }
                                startGameTimer()
                            }
                            .disabled(gameLevel.selectedPath.isEmpty || gameLevel.selectedPath.last?.nodeType != .exit)
                        }
                    } else {
                        HStack(spacing: Theme.spacingLarge) {
                            SecondaryButton(title: "Pause") {
                                showPause = true
                            }
                            
                            SecondaryButton(title: "Exit") {
                                exitLevel()
                                dismiss()
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.spacingXLarge)
                .padding(.bottom, Theme.spacingLarge)
            }
            
            // Pause overlay
            if showPause {
                PauseOverlay(
                    onResume: {
                        showPause = false
                        if gameLevel.isRunning {
                            startGameTimer()
                        }
                    },
                    onRestart: {
                        gameLevel.reset()
                        gameState = .playing
                        showPause = false
                    },
                    onExit: {
                        exitLevel()
                        dismiss()
                    }
                )
            }
        }
        .onChange(of: gameState) { newState in
            if newState != .playing {
                stopGameTimer()
                showResult = true
            }
        }
        .onDisappear {
            stopGameTimer()
        }
        .fullScreenCover(isPresented: $showResult) {
            NavigationView {
                LevelResultView(
                    worldId: worldId,
                    levelNumber: levelNumber,
                    gameState: gameState,
                    stars: gameLevel.calculateStars(),
                    warmthRemaining: gameLevel.currentWarmth,
                    rewards: gameLevel.getRewards(),
                    progressStore: progressStore,
                    onNextLevel: { nextLevel in
                        // Close current level first, then open next
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            nextLevelToOpen = nextLevel
                        }
                    }
                )
                .navigationBarHidden(true)
            }
            .onDisappear {
                // Reset game state when result view is dismissed
                if gameState != .playing {
                    gameLevel.reset()
                    gameState = .playing
                }
            }
        }
        .fullScreenCover(item: $nextLevelToOpen) { nextLevel in
            NavigationView {
                LevelPlayView(
                    worldId: worldId,
                    levelNumber: nextLevel,
                    progressStore: progressStore
                )
                .navigationBarHidden(true)
            }
        }
    }
    
    private func startGameTimer() {
        stopGameTimer()
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            if gameLevel.isRunning {
                gameState = gameLevel.processStep()
                
                // Update shield pulse timer - if it expires, player loses if on freeze spike
                if gameLevel.shieldPulseActive && gameLevel.shieldPulseTimer > 0 {
                    gameLevel.shieldPulseTimer -= 0.5
                    if gameLevel.shieldPulseTimer <= 0 {
                        gameLevel.shieldPulseActive = false
                        // Check if we're about to hit a freeze spike
                        if gameLevel.currentPathIndex < gameLevel.selectedPath.count {
                            let currentNode = gameLevel.selectedPath[gameLevel.currentPathIndex]
                            if currentNode.nodeType == .freezeSpike {
                                gameState = .lost
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func stopGameTimer() {
        gameTimer?.invalidate()
        gameTimer = nil
    }
    
    private func exitLevel() {
        stopGameTimer()
        gameLevel.reset()
        showPause = false
        showResult = false
    }
}

struct NodeView: View {
    let node: GameNode
    let isRunning: Bool
    let hasPath: Bool
    let isCurrentNode: Bool
    let isVisited: Bool
    let action: () -> Void
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        Button(action: {
            action()
        }) {
            ZStack {
                Circle()
                    .fill(nodeFillColor)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Circle()
                            .stroke(nodeStrokeColor, lineWidth: node.isInPath ? 3 : 1)
                    )
                
                if node.isInPath {
                    Circle()
                        .fill(Theme.nodeActive.opacity(isVisited ? 0.5 : 0.3))
                        .frame(width: 50, height: 50)
                }
                
                // Visited nodes - dimmed
                if isVisited && !isCurrentNode {
                    Circle()
                        .fill(Color.black.opacity(0.3))
                        .frame(width: 40, height: 40)
                }
                
                // Current position indicator
                if isCurrentNode {
                    Circle()
                        .fill(Theme.primaryAccent)
                        .frame(width: 20, height: 20)
                        .overlay(
                            Circle()
                                .stroke(Theme.primaryText, lineWidth: 2)
                        )
                        .scaleEffect(pulseScale)
                        .shadow(color: Theme.primaryAccent, radius: 8)
                }
                
                nodeIcon
            }
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(isRunning)
        .onChange(of: isCurrentNode) { isCurrent in
            if isCurrent {
                withAnimation(
                    Animation.easeInOut(duration: 0.5)
                        .repeatForever(autoreverses: true)
                ) {
                    pulseScale = 1.3
                }
            } else {
                pulseScale = 1.0
            }
        }
    }
    
    private var nodeFillColor: Color {
        if node.isInPath {
            return Theme.nodeActive
        }
        switch node.nodeType {
        case .start:
            return Theme.success
        case .exit:
            return Theme.accentGlow
        case .crackTile:
            return Theme.danger.opacity(0.3)
        case .freezeSpike:
            return Theme.danger.opacity(0.5)
        case .voidCurrent:
            return Theme.accentGlow.opacity(0.3)
        case .reward:
            return Theme.accentGlow.opacity(0.6)
        default:
            return Theme.nodeInactive
        }
    }
    
    private var nodeStrokeColor: Color {
        if node.isInPath {
            return Theme.primaryAccent
        }
        return Theme.secondaryText.opacity(0.3)
    }
    
    @ViewBuilder
    private var nodeIcon: some View {
        switch node.nodeType {
        case .start:
            Image(systemName: "play.fill")
                .font(.system(size: 16))
                .foregroundColor(Theme.primaryText)
        case .exit:
            Image(systemName: "star.fill")
                .font(.system(size: 16))
                .foregroundColor(Theme.primaryText)
        case .crackTile:
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 12))
                .foregroundColor(Theme.danger)
        case .freezeSpike:
            Image(systemName: "snowflake")
                .font(.system(size: 12))
                .foregroundColor(Theme.danger)
        case .voidCurrent:
            Image(systemName: "arrow.triangle.2.circlepath")
                .font(.system(size: 12))
                .foregroundColor(Theme.accentGlow)
        case .reward:
            Image(systemName: "sparkle")
                .font(.system(size: 14))
                .foregroundColor(Theme.accentGlow)
        default:
            EmptyView()
        }
    }
}

struct ShieldPulseButton: View {
    let action: () -> Void
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        Button(action: action) {
            Text("SHIELD PULSE!")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Theme.primaryText)
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(
                    Theme.danger
                        .overlay(
                            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                                .stroke(Theme.primaryText, lineWidth: 3)
                        )
                )
                .cornerRadius(Theme.cornerRadius)
                .scaleEffect(pulseScale)
        }
        .onAppear {
            withAnimation(
                Animation.easeInOut(duration: 0.5)
                    .repeatForever(autoreverses: true)
            ) {
                pulseScale = 1.1
            }
        }
    }
}

struct InstructionsOverlay: View {
    let onDismiss: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
            
            CardView {
                VStack(spacing: Theme.spacingLarge) {
                    Text("How to Play")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(Theme.primaryText)
                    
                    VStack(alignment: .leading, spacing: Theme.spacingMedium) {
                        InstructionRow(icon: "hand.tap", text: "Tap nodes to build your path from start to exit")
                        InstructionRow(icon: "play.fill", text: "Press 'Start Run' to begin")
                        InstructionRow(icon: "flame.fill", text: "Keep your warmth above zero")
                        InstructionRow(icon: "exclamationmark.triangle", text: "Avoid hazards or use shield pulse")
                        InstructionRow(icon: "sparkle", text: "Collect rewards for better scores")
                    }
                    .padding(.vertical, Theme.spacingMedium)
                    
                    PrimaryButton(title: "Got it!") {
                        onDismiss()
                    }
                }
            }
            .padding(Theme.spacingXLarge)
        }
    }
}

struct InstructionRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: Theme.spacingMedium) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(Theme.primaryAccent)
                .frame(width: 24)
            
            Text(text)
                .font(.system(size: 16))
                .foregroundColor(Theme.primaryText)
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer()
        }
    }
}

struct PauseOverlay: View {
    let onResume: () -> Void
    let onRestart: () -> Void
    let onExit: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            CardView {
                VStack(spacing: Theme.spacingLarge) {
                    Text("Paused")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(Theme.primaryText)
                    
                    VStack(spacing: Theme.spacingMedium) {
                        PrimaryButton(title: "Resume") {
                            onResume()
                        }
                        
                        SecondaryButton(title: "Restart") {
                            onRestart()
                        }
                        
                        SecondaryButton(title: "Exit Level") {
                            onExit()
                        }
                    }
                }
            }
            .padding(Theme.spacingXLarge)
        }
    }
}

#Preview {
    LevelPlayView(
        worldId: "glacier",
        levelNumber: 1,
        progressStore: ProgressStore()
    )
}
