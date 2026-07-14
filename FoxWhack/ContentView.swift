//
//  ContentView.swift
//  FoxWhack
//
//  Created by Antigravity on 2026/7/14.
//

import SwiftUI
import Combine

struct FloatyPoint: Identifiable {
    let id = UUID()
    let text: String
    let color: Color
    let xOffset: CGFloat
    let yOffset: CGFloat
    var animationOffset: CGFloat = 0
    var opacity: Double = 1.0
}

struct Snowflake: Identifiable {
    let id = UUID()
    var xPercent: Double
    var yPercent: Double
    var size: CGFloat
    var speed: Double
}

struct ContentView: View {
    @StateObject private var engine = GameEngine()
    @AppStorage("highScore") private var highScore = 0
    
    // Snow particles
    @State private var snowflakes: [Snowflake] = (0..<35).map { _ in
        Snowflake(
            xPercent: Double.random(in: 0...1),
            yPercent: Double.random(in: -0.1...1.1),
            size: CGFloat.random(in: 4...9),
            speed: Double.random(in: 0.04...0.12)
        )
    }
    
    // Floating point popups
    @State private var floatyPoints: [FloatyPoint] = []
    
    // Scale effect for the whole grid on hit
    @State private var gridScale: CGFloat = 1.0
    
    // Score display helper that animates
    @State private var displayScore: Int = 0
    
    // Control animations
    @State private var animateScoreScale: CGFloat = 1.0
    @State private var animateComboScale: CGFloat = 1.0
    
    private let backgroundGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color(red: 0.06, green: 0.12, blue: 0.28),
            Color(red: 0.12, green: 0.25, blue: 0.48),
            Color(red: 0.24, green: 0.44, blue: 0.66)
        ]),
        startPoint: .top,
        endPoint: .bottom
    )
    
    let timer = Timer.publish(every: 0.04, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            
            ZStack {
                // 1. Parallax Gradient Background
                backgroundGradient
                    .ignoresSafeArea()
                
                // 2. Snowflake Particle Layer
                ZStack {
                    ForEach(snowflakes) { flake in
                        Circle()
                            .fill(Color.white.opacity(0.85))
                            .frame(width: flake.size, height: flake.size)
                            .blur(radius: flake.size > 7 ? 0.5 : 0)
                            .position(
                                x: CGFloat(flake.xPercent) * width,
                                y: CGFloat(flake.yPercent) * height
                            )
                    }
                }
                .ignoresSafeArea()
                .onReceive(timer) { _ in
                    updateSnowflakes()
                }
                
                // 3. Main Content based on Game State
                VStack {
                    switch engine.gameState {
                    case .startScreen:
                        startScreenView(width: width, height: height)
                    case .playing:
                        playingView(width: width, height: height)
                    case .gameOver:
                        gameOverView(width: width, height: height)
                    }
                }
                
                // 4. Floating Score Popups Layer
                ForEach(floatyPoints) { floaty in
                    Text(floaty.text)
                        .font(.system(.title, design: .rounded))
                        .fontWeight(.heavy)
                        .foregroundColor(floaty.color)
                        .shadow(color: .black.opacity(0.3), radius: 2, y: 1)
                        .offset(x: floaty.xOffset, y: floaty.yOffset - floaty.animationOffset)
                        .opacity(floaty.opacity)
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .didWhackCharacter)) { notification in
            if let userInfo = notification.userInfo,
               let index = userInfo["index"] as? Int,
               let points = userInfo["points"] as? Int,
               let type = userInfo["type"] as? CharacterType {
                triggerFloatyPoints(at: index, points: points, type: type)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .didFinishGame)) { notification in
            if let score = notification.userInfo?["score"] as? Int {
                if score > highScore {
                    withAnimation(.spring()) {
                        highScore = score
                    }
                }
            }
        }
        .onChange(of: engine.score) { newScore in
            withAnimation(.spring(response: 0.25, dampingFraction: 0.5)) {
                displayScore = newScore
                animateScoreScale = 1.3
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation(.easeOut(duration: 0.15)) {
                    animateScoreScale = 1.0
                }
            }
        }
        .onChange(of: engine.combo) { newCombo in
            if newCombo > 0 {
                withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) {
                    animateComboScale = 1.4
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                    withAnimation(.easeOut(duration: 0.12)) {
                        animateComboScale = 1.0
                    }
                }
            }
        }
    }
    
    // MARK: - Update Functions
    
    private func updateSnowflakes() {
        for i in 0..<snowflakes.count {
            snowflakes[i].yPercent += snowflakes[i].speed * 0.04
            // Drifts left/right slightly
            snowflakes[i].xPercent += sin(Double(i) + snowflakes[i].yPercent * 5.0) * 0.001
            
            if snowflakes[i].yPercent > 1.05 {
                snowflakes[i].yPercent = -0.05
                snowflakes[i].xPercent = Double.random(in: 0...1)
            }
        }
    }
    
    private func triggerFloatyPoints(at index: Int, points: Int, type: CharacterType) {
        // Approximate grid coordinates based on index
        let row = index / 3
        let col = index % 3
        
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
        
        // Approximate positions based on cell layout
        let cellWidth = screenWidth * 0.28
        let gridStartX = screenWidth / 2 - cellWidth
        let gridStartY = screenHeight * 0.55 - cellWidth
        
        let x = gridStartX + CGFloat(col) * cellWidth
        let y = gridStartY + CGFloat(row) * cellWidth
        
        let text = points >= 0 ? "+\(points)" : "\(points)"
        let color: Color
        if type == .polarBear {
            color = Color.red
        } else if type == .goldenFox {
            color = Color.yellow
        } else {
            color = Color.cyan
        }
        
        let id = UUID()
        let newFloaty = FloatyPoint(
            text: text,
            color: color,
            xOffset: x + CGFloat.random(in: -10...10),
            yOffset: y - 10
        )
        
        floatyPoints.append(newFloaty)
        
        // Animate up and fade out
        let indexInArray = floatyPoints.count - 1
        withAnimation(.easeOut(duration: 0.8)) {
            floatyPoints[indexInArray].animationOffset = 70
            floatyPoints[indexInArray].opacity = 0.0
        }
        
        // Clean up
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
            floatyPoints.removeAll(where: { $0.id == id })
        }
    }
    
    // MARK: - Start Screen View
    
    @ViewBuilder
    private func startScreenView(width: CGFloat, height: CGFloat) -> some View {
        VStack(spacing: height * 0.035) {
            Spacer()
                .frame(height: height * 0.04)
            
            // Header Image / Logo Group
            VStack(spacing: 5) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: width * 0.35, height: width * 0.35)
                        .blur(radius: 5)
                    
                    ArcticFoxView(type: .arcticFox, state: .normal)
                        .frame(width: width * 0.28, height: width * 0.28)
                        .shadow(color: Color.blue.opacity(0.2), radius: 5)
                }
                
                Text("打北極狐")
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: Color.black.opacity(0.3), radius: 3, y: 2)
                
                Text("Whack-a-Fox!")
                    .font(.system(.title3, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(Color.cyan.opacity(0.9))
                    .tracking(2)
            }
            
            // Glassmorphic High Score Badge
            HStack(spacing: 8) {
                Image(systemName: "crown.fill")
                    .foregroundColor(.yellow)
                Text("最高紀錄: \(highScore) 分")
                    .font(.system(.headline, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.12))
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.25), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.1), radius: 4)
            
            // Difficulty Selection Card
            VStack(spacing: 12) {
                Text("選擇難度")
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(Color.white.opacity(0.75))
                
                HStack(spacing: 12) {
                    ForEach(Difficulty.allCases) { diff in
                        Button(action: {
                            engine.difficulty = diff
                        }) {
                            Text(diff.rawValue)
                                .font(.system(.body, design: .rounded))
                                .fontWeight(.bold)
                                .foregroundColor(engine.difficulty == diff ? .black : .white)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: 15)
                                        .fill(engine.difficulty == diff ? Color.white : Color.white.opacity(0.12))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 15)
                                        .stroke(engine.difficulty == diff ? Color.cyan : Color.white.opacity(0.1), lineWidth: 1)
                                )
                        }
                    }
                }
            }
            .padding(16)
            .background(Color.black.opacity(0.15))
            .cornerRadius(24)
            
            // Character Descriptions Guide
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 16) {
                    guideRow(type: .arcticFox, label: "可愛北極狐", scoreText: "+10 x Combo", color: .cyan)
                    guideRow(type: .goldenFox, label: "閃亮金冠狐", scoreText: "+30 x Combo", color: .yellow)
                }
                HStack(spacing: 16) {
                    guideRow(type: .polarBear, label: "溫柔小白熊", scoreText: "-20分 (請保護)", color: .red)
                }
            }
            .padding(.horizontal, 20)
            
            Spacer()
            
            // Start Game Action
            Button(action: {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                    engine.startGame()
                }
            }) {
                HStack {
                    Image(systemName: "play.fill")
                    Text("進入冰原")
                }
                .font(.system(.title2, design: .rounded))
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(width: width * 0.65, height: 56)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.cyan, Color(red: 0.12, green: 0.58, blue: 0.75)]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(28)
                .shadow(color: Color.cyan.opacity(0.4), radius: 10, y: 5)
            }
            .padding(.bottom, height * 0.05)
        }
    }
    
    @ViewBuilder
    private func guideRow(type: CharacterType, label: String, scoreText: String, color: Color) -> some View {
        HStack(spacing: 8) {
            ArcticFoxView(type: type, state: .normal)
                .frame(width: 44, height: 44)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(.caption, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                Text(scoreText)
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundColor(color)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.white.opacity(0.08))
        .cornerRadius(12)
    }
    
    // MARK: - Playing HUD & Arena View
    
    @ViewBuilder
    private func playingView(width: CGFloat, height: CGFloat) -> some View {
        VStack(spacing: 0) {
            // Glassmorphic HUD Bar
            VStack(spacing: 12) {
                // Score, HighScore, Combo row
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("SCORE")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(.cyan.opacity(0.8))
                        Text("\(displayScore)")
                            .font(.system(size: 32, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .scaleEffect(animateScoreScale)
                    }
                    
                    Spacer()
                    
                    // Combo display (Active badge if combo > 0)
                    if engine.combo > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "flame.fill")
                                .foregroundColor(.orange)
                            Text("Combo \(engine.combo)")
                                .font(.system(.title3, design: .rounded))
                                .fontWeight(.black)
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            LinearGradient(
                                colors: [Color.orange, Color.red],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(15)
                        .scaleEffect(animateComboScale)
                        .shadow(color: Color.red.opacity(0.35), radius: 5)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("HIGH SCORE")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(.yellow.opacity(0.8))
                        Text("\(max(highScore, engine.score))")
                            .font(.system(size: 20, weight: .heavy, design: .rounded))
                            .foregroundColor(.yellow)
                    }
                }
                .padding(.horizontal, 6)
                
                // Countdown Progress Bar
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Spacer()
                        Text(String(format: "剩餘時間: %.1f 秒", engine.timeRemaining))
                            .font(.system(.caption, design: .rounded))
                            .fontWeight(.bold)
                            .foregroundColor(.white.opacity(0.85))
                    }
                    
                    let progress = engine.timeRemaining / engine.difficulty.gameDuration
                    let progressColor: Color = progress > 0.5 ? Color.cyan : (progress > 0.2 ? Color.yellow : Color.red)
                    
                    GeometryReader { barGeo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.white.opacity(0.15))
                                .frame(height: 8)
                            
                            Capsule()
                                .fill(progressColor)
                                .frame(width: barGeo.size.width * CGFloat(progress), height: 8)
                                .shadow(color: progressColor.opacity(0.4), radius: 3)
                        }
                    }
                    .frame(height: 8)
                }
            }
            .padding(18)
            .background(Color.black.opacity(0.2))
            .cornerRadius(24)
            .padding(.horizontal, 16)
            .padding(.top, height * 0.02)
            
            Spacer()
            
            // 3x3 Grid Board Arena
            let cellWidth = width * 0.28
            let columns = Array(repeating: GridItem(.fixed(cellWidth), spacing: 14), count: 3)
            
            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(0..<engine.spots.count, id: \.self) { index in
                    let spot = engine.spots[index]
                    
                    ZStack(alignment: .bottom) {
                        // 1. Dark bottom ice hole background
                        Ellipse()
                            .fill(Color(red: 0.05, green: 0.1, blue: 0.24))
                            .frame(width: cellWidth * 0.82, height: cellWidth * 0.35)
                            .offset(y: -cellWidth * 0.04)
                            .overlay(
                                Ellipse()
                                    .stroke(Color.cyan.opacity(0.2), lineWidth: 1.5)
                                    .frame(width: cellWidth * 0.82, height: cellWidth * 0.35)
                                    .offset(y: -cellWidth * 0.04)
                            )
                        
                        // 2. Character sliding up and down
                        if spot.isVisible {
                            ArcticFoxView(type: spot.type, state: spot.state)
                                .frame(width: cellWidth * 0.8, height: cellWidth * 0.8)
                                .offset(y: -cellWidth * 0.05)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                                .onTapGesture {
                                    engine.whackSpot(at: index)
                                }
                        }
                        
                        // 3. Snowy cover mound covering the bottom base
                        SnowMoundShape()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.white, Color(red: 0.88, green: 0.94, blue: 0.98)]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: cellWidth, height: cellWidth * 0.34)
                            .shadow(color: Color.black.opacity(0.12), radius: 3, y: 2)
                    }
                    .frame(width: cellWidth, height: cellWidth * 0.95)
                    .contentShape(Rectangle())
                }
            }
            .scaleEffect(gridScale)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color.white.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 28)
                            .stroke(Color.white.opacity(0.15), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 16)
            
            Spacer()
            
            // Bottom Control Row: Pause or Exit button
            Button(action: {
                withAnimation(.spring()) {
                    engine.endGame()
                }
            }) {
                Text("結束挑戰")
                    .font(.system(.body, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(.white.opacity(0.8))
                    .padding(.horizontal, 24)
                    .padding(.vertical, 10)
                    .background(Color.red.opacity(0.2))
                    .cornerRadius(18)
            }
            .padding(.bottom, height * 0.04)
        }
    }
    
    // MARK: - Game Over Screen
    
    @ViewBuilder
    private func gameOverView(width: CGFloat, height: CGFloat) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: height * 0.02) {
                Spacer()
                    .frame(height: height * 0.03)
                
                // Celebration Group
                VStack(spacing: 8) {
                    Image(systemName: engine.score >= highScore && engine.score > 0 ? "trophy.fill" : "flag.checkered")
                        .font(.system(size: 60))
                        .foregroundColor(.yellow)
                        .shadow(color: Color.yellow.opacity(0.4), radius: 6)
                        .padding(.bottom, 5)
                    
                    Text("挑戰結束")
                        .font(.system(size: 38, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    
                    let rank = rankTitle(for: engine.score)
                    Text("獲得稱號：\(rank)")
                        .font(.system(.title3, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(Color.cyan)
                }
                
                // Final Score Dashboard
                VStack(spacing: 12) {
                    Text("本次得分")
                        .font(.system(.caption, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.white.opacity(0.6))
                    
                    Text("\(engine.score)")
                        .font(.system(size: 64, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    
                    if engine.score >= highScore && engine.score > 0 {
                        Text("🎉 創下最高新紀錄！")
                            .font(.system(.headline, design: .rounded))
                            .fontWeight(.bold)
                            .foregroundColor(.yellow)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(Color.yellow.opacity(0.15))
                            .cornerRadius(12)
                    }
                }
                .frame(width: width * 0.8)
                .padding(.vertical, 24)
                .background(Color.white.opacity(0.08))
                .cornerRadius(28)
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                )
                
                // Statistical review list
                VStack(alignment: .leading, spacing: 14) {
                    Text("統計詳情")
                        .font(.system(.headline, design: .rounded))
                        .foregroundColor(.white.opacity(0.85))
                        .padding(.bottom, 4)
                    
                    HStack {
                        statsRow(icon: "checkmark.circle.fill", label: "捕獲北極狐", value: "\(engine.statsWhackedStandard) 隻", color: .cyan)
                        Spacer()
                        statsRow(icon: "crown.fill", label: "捕獲金冠狐", value: "\(engine.statsWhackedGolden) 隻", color: .yellow)
                    }
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                    
                    HStack {
                        statsRow(icon: "exclamationmark.triangle.fill", label: "誤擊小白熊", value: "\(engine.statsWhackedBear) 次", color: .red)
                        Spacer()
                        statsRow(icon: "xmark.circle.fill", label: "漏掉北極狐", value: "\(engine.statsMissed) 隻", color: .gray)
                    }
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                    
                    HStack {
                        statsRow(icon: "flame.fill", label: "最大連擊數", value: "\(engine.maxComboReached) Combo", color: .orange)
                        Spacer()
                        statsRow(icon: "slider.horizontal.3", label: "遊戲難度", value: engine.difficulty.rawValue, color: .white)
                    }
                }
                .padding(20)
                .frame(width: width * 0.8)
                .background(Color.black.opacity(0.2))
                .cornerRadius(24)
                
                Spacer()
                    .frame(height: height * 0.01)
                
                // Navigation Actions
                VStack(spacing: 12) {
                    Button(action: {
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                            engine.startGame()
                        }
                    }) {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                            Text("再次挑戰")
                        }
                        .font(.system(.body, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(width: width * 0.65, height: 50)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.cyan, Color(red: 0.12, green: 0.58, blue: 0.75)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(25)
                    }
                    
                    Button(action: {
                        withAnimation(.spring()) {
                            engine.gameState = .startScreen
                        }
                    }) {
                        Text("返回主選單")
                            .font(.system(.body, design: .rounded))
                            .fontWeight(.bold)
                            .foregroundColor(.white.opacity(0.85))
                            .frame(width: width * 0.65, height: 50)
                            .background(Color.white.opacity(0.12))
                            .cornerRadius(25)
                            .overlay(
                                RoundedRectangle(cornerRadius: 25)
                                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
                            )
                    }
                }
                .padding(.bottom, height * 0.05)
            }
        }
    }
    
    @ViewBuilder
    private func statsRow(icon: String, label: String, value: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.system(size: 15))
            
            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(.system(.caption2, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
                Text(value)
                    .font(.system(.caption, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
        }
        .frame(minWidth: 110, alignment: .leading)
    }
    
    // MARK: - Rank helper
    
    private func rankTitle(for score: Int) -> String {
        if score == 0 {
            return "冰原散步者 🐾"
        } else if score < 150 {
            return "極地初學者 ❄️"
        } else if score < 400 {
            return "北極狐好朋友 🦊"
        } else if score < 800 {
            return "冰川大守護者 🌟"
        } else {
            return "傳奇極地之神 👑"
        }
    }
}

// MARK: - Custom Cover SnowMound Shape

struct SnowMoundShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        // Starts bottom left, curves over the middle top, and returns to bottom right
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY),
            control: CGPoint(x: rect.midX, y: rect.minY * 0.2 + rect.maxY * 0.05)
        )
        path.closeSubpath()
        return path
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
