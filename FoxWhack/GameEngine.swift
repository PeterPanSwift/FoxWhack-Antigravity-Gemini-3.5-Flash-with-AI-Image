//
//  GameEngine.swift
//  FoxWhack
//
//  Created by Antigravity on 2026/7/14.
//

import SwiftUI
import Combine

enum GameState {
    case startScreen
    case playing
    case gameOver
}

enum Difficulty: String, CaseIterable, Identifiable {
    case easy = "簡單"
    case medium = "中等"
    case hard = "困難"
    
    var id: String { self.rawValue }
    
    var gameDuration: Double {
        return 30.0
    }
    
    var spawnInterval: Double {
        switch self {
        case .easy: return 1.3
        case .medium: return 0.85
        case .hard: return 0.58
        }
    }
    
    var characterDuration: Double {
        switch self {
        case .easy: return 1.6
        case .medium: return 1.2
        case .hard: return 0.85
        }
    }
    
    var polarBearProbability: Double {
        switch self {
        case .easy: return 0.15
        case .medium: return 0.22
        case .hard: return 0.32
        }
    }
    
    var goldenFoxProbability: Double {
        switch self {
        case .easy: return 0.08
        case .medium: return 0.12
        case .hard: return 0.15
        }
    }
}

class GameEngine: ObservableObject {
    static let totalHoles = 9
    
    @Published var gameState: GameState = .startScreen
    @Published var score: Int = 0
    @Published var combo: Int = 0
    @Published var timeRemaining: Double = 30.0
    @Published var difficulty: Difficulty = .medium
    @Published var spots: [FoxSpot] = Array(repeating: FoxSpot(), count: GameEngine.totalHoles)
    
    // Statistics for final review
    @Published var statsWhackedStandard = 0
    @Published var statsWhackedGolden = 0
    @Published var statsWhackedBear = 0
    @Published var statsMissed = 0
    @Published var maxComboReached = 0
    
    private var gameTimer: Timer?
    private var spawnTimer: Timer?
    private var comboResetTimer: Timer?
    
    struct FoxSpot {
        var isVisible: Bool = false
        var type: CharacterType = .arcticFox
        var state: CharacterState = .normal
        var id = UUID()
        var spawnTime: Date = Date()
    }
    
    func startGame() {
        gameState = .playing
        score = 0
        combo = 0
        timeRemaining = difficulty.gameDuration
        spots = Array(repeating: FoxSpot(), count: GameEngine.totalHoles)
        
        statsWhackedStandard = 0
        statsWhackedGolden = 0
        statsWhackedBear = 0
        statsMissed = 0
        maxComboReached = 0
        
        startTimer()
        startSpawning()
    }
    
    func endGame() {
        gameState = .gameOver
        gameTimer?.invalidate()
        spawnTimer?.invalidate()
        comboResetTimer?.invalidate()
        
        // Save High Score if needed (stored in ContentView via AppStorage or handled directly)
        NotificationCenter.default.post(name: .didFinishGame, object: nil, userInfo: ["score": score])
        
        // Animate out active spots
        for i in 0..<spots.count {
            spots[i].isVisible = false
        }
        
        SoundManager.shared.playTriumph()
    }
    
    private func startTimer() {
        gameTimer?.invalidate()
        let interval = 0.1
        gameTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.timeRemaining > 0 {
                self.timeRemaining = max(0, self.timeRemaining - interval)
            } else {
                self.endGame()
            }
        }
    }
    
    private func startSpawning() {
        spawnTimer?.invalidate()
        spawnTimer = Timer.scheduledTimer(withTimeInterval: difficulty.spawnInterval, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.spawnRandomCharacter()
        }
    }
    
    private func spawnRandomCharacter() {
        let emptyIndices = spots.indices.filter { !spots[$0].isVisible }
        guard !emptyIndices.isEmpty else { return }
        
        // Spawn up to 2 characters simultaneously on Hard difficulty
        let maxSpawnCount = (difficulty == .hard && Double.random(in: 0...1) < 0.4) ? 2 : 1
        let spawnCount = min(maxSpawnCount, emptyIndices.count)
        
        let targetIndices = emptyIndices.shuffled().prefix(spawnCount)
        
        for index in targetIndices {
            let rand = Double.random(in: 0...1)
            let type: CharacterType
            
            if rand < difficulty.polarBearProbability {
                type = .polarBear
            } else if rand < (difficulty.polarBearProbability + difficulty.goldenFoxProbability) {
                type = .goldenFox
            } else {
                type = .arcticFox
            }
            
            let spawnDate = Date()
            
            // Animate popup
            withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                spots[index] = FoxSpot(
                    isVisible: true,
                    type: type,
                    state: .normal,
                    spawnTime: spawnDate
                )
            }
            
            if type != .polarBear {
                SoundManager.shared.playPop()
            }
            
            // Auto-hide after active duration
            let duration = difficulty.characterDuration * Double.random(in: 0.9...1.15)
            DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self] in
                guard let self = self else { return }
                
                // Verify the spot hasn't been updated/whacked in the meantime
                let currentSpot = self.spots[index]
                if currentSpot.spawnTime == spawnDate && currentSpot.isVisible && currentSpot.state == .normal {
                    withAnimation(.easeIn(duration: 0.2)) {
                        self.spots[index].isVisible = false
                    }
                    if type != .polarBear {
                        self.statsMissed += 1
                        // Reset combo on miss
                        self.resetCombo()
                    }
                }
            }
        }
    }
    
    func whackSpot(at index: Int) {
        guard spots[index].isVisible && spots[index].state == .normal else { return }
        
        spots[index].state = .whacked
        let type = spots[index].type
        var pointsGained = 0
        
        if type == .arcticFox {
            incrementCombo()
            pointsGained = 10 * combo
            score += pointsGained
            statsWhackedStandard += 1
            SoundManager.shared.playHit(combo: combo)
        } else if type == .goldenFox {
            incrementCombo()
            pointsGained = 30 * combo
            score += pointsGained
            statsWhackedGolden += 1
            SoundManager.shared.playHit(combo: combo)
        } else if type == .polarBear {
            resetCombo()
            pointsGained = -20
            score = max(0, score + pointsGained)
            statsWhackedBear += 1
            SoundManager.shared.playOops()
        }
        
        // Notify UI to render floaty points effect
        NotificationCenter.default.post(
            name: .didWhackCharacter,
            object: nil,
            userInfo: [
                "index": index,
                "points": pointsGained,
                "type": type
            ]
        )
        
        // Slide back down after a brief whacked state delay
        let spawnDate = spots[index].spawnTime
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else { return }
            if self.spots[index].spawnTime == spawnDate && self.spots[index].isVisible {
                withAnimation(.easeIn(duration: 0.15)) {
                    self.spots[index].isVisible = false
                }
            }
        }
    }
    
    private func incrementCombo() {
        combo += 1
        maxComboReached = max(maxComboReached, combo)
        
        // Reset combo if no success after 1.6 seconds
        comboResetTimer?.invalidate()
        comboResetTimer = Timer.scheduledTimer(withTimeInterval: 1.6, repeats: false) { [weak self] _ in
            self?.resetCombo()
        }
    }
    
    private func resetCombo() {
        combo = 0
    }
    
    deinit {
        gameTimer?.invalidate()
        spawnTimer?.invalidate()
        comboResetTimer?.invalidate()
    }
}

extension Notification.Name {
    static let didFinishGame = Notification.Name("didFinishGame")
    static let didWhackCharacter = Notification.Name("didWhackCharacter")
}
