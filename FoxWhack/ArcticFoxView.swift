//
//  ArcticFoxView.swift
//  FoxWhack
//
//  Created by Antigravity on 2026/7/14.
//

import SwiftUI

enum CharacterType {
    case arcticFox
    case goldenFox
    case polarBear
}

enum CharacterState {
    case normal
    case whacked
}

struct ArcticFoxView: View {
    let type: CharacterType
    let state: CharacterState
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            let minDim = min(width, height)
            
            ZStack {
                if type == .arcticFox || type == .goldenFox {
                    foxBody(minDim: minDim)
                } else {
                    bearBody(minDim: minDim)
                }
            }
            .frame(width: width, height: height)
        }
    }
    
    // Fox drawing
    @ViewBuilder
    private func foxBody(minDim: CGFloat) -> some View {
        let isGolden = type == .goldenFox
        let furColor = isGolden ? Color(red: 1.0, green: 0.72, blue: 0.18) : Color.white
        let shadowColor = isGolden ? Color(red: 0.9, green: 0.55, blue: 0.1) : Color(red: 0.90, green: 0.94, blue: 0.98)
        let innerEarColor = Color(red: 1.0, green: 0.75, blue: 0.8)
        
        ZStack {
            // Ears
            HStack(spacing: minDim * 0.26) {
                // Left Ear
                FoxEar(isLeft: true)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [furColor, shadowColor]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: minDim * 0.28, height: minDim * 0.38)
                    .overlay(
                        FoxEar(isLeft: true)
                            .fill(innerEarColor)
                            .scaleEffect(0.6, anchor: .bottom)
                    )
                    .rotationEffect(.degrees(-15), anchor: .bottom)
                
                // Right Ear
                FoxEar(isLeft: false)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [furColor, shadowColor]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: minDim * 0.28, height: minDim * 0.38)
                    .overlay(
                        FoxEar(isLeft: false)
                            .fill(innerEarColor)
                            .scaleEffect(0.6, anchor: .bottom)
                    )
                    .rotationEffect(.degrees(15), anchor: .bottom)
            }
            .offset(y: -minDim * 0.26)
            
            // Golden Crown
            if isGolden {
                CrownView()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.yellow, Color(red: 1.0, green: 0.82, blue: 0.0)]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: minDim * 0.24, height: minDim * 0.16)
                    .offset(y: -minDim * 0.44)
                    .shadow(color: Color.yellow.opacity(0.6), radius: 4)
            }
            
            // Cheeks fluff (left/right backplanes)
            HStack(spacing: minDim * 0.58) {
                Ellipse()
                    .fill(shadowColor)
                    .frame(width: minDim * 0.22, height: minDim * 0.16)
                    .rotationEffect(.degrees(30))
                Ellipse()
                    .fill(shadowColor)
                    .frame(width: minDim * 0.22, height: minDim * 0.16)
                    .rotationEffect(.degrees(-30))
            }
            .offset(y: minDim * 0.08)
            
            // Head/Face shape
            Ellipse()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [furColor, shadowColor]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: minDim * 0.82, height: minDim * 0.66)
                .shadow(color: Color.black.opacity(0.12), radius: 3, y: 2)
            
            // Eyes
            HStack(spacing: minDim * 0.3) {
                if state == .normal {
                    // Left Eye
                    EyeView(size: minDim * 0.13)
                    // Right Eye
                    EyeView(size: minDim * 0.13)
                } else {
                    // Whacked dizzy eyes: X X
                    DizzyEyeView(size: minDim * 0.11)
                    DizzyEyeView(size: minDim * 0.11)
                }
            }
            .offset(y: -minDim * 0.04)
            
            // Pink Cheeks (Blush)
            HStack(spacing: minDim * 0.46) {
                Circle()
                    .fill(Color.pink.opacity(0.38))
                    .frame(width: minDim * 0.14, height: minDim * 0.09)
                Circle()
                    .fill(Color.pink.opacity(0.38))
                    .frame(width: minDim * 0.14, height: minDim * 0.09)
            }
            .offset(y: minDim * 0.07)
            
            // Snout/Nose
            VStack(spacing: 0) {
                // Nose
                PolygonShape(sides: 3)
                    .fill(Color(red: 0.1, green: 0.1, blue: 0.15))
                    .frame(width: minDim * 0.08, height: minDim * 0.05)
                    .rotationEffect(.degrees(180))
                
                // Cute mouth lines
                CuteMouth()
                    .stroke(Color(red: 0.2, green: 0.2, blue: 0.25), lineWidth: 2)
                    .frame(width: minDim * 0.12, height: minDim * 0.035)
                    .offset(y: 1)
            }
            .offset(y: minDim * 0.12)
            
            // Extra whacked details
            if state == .whacked {
                // Band-aid on forehead
                BandaidView()
                    .frame(width: minDim * 0.24, height: minDim * 0.08)
                    .rotationEffect(.degrees(-15))
                    .offset(x: -minDim * 0.14, y: -minDim * 0.2)
                
                // Dazed stars
                DazedStarsView(minDim: minDim)
                    .offset(y: -minDim * 0.46)
            }
        }
    }
    
    // Polar bear drawing
    @ViewBuilder
    private func bearBody(minDim: CGFloat) -> some View {
        let furColor = Color.white
        let shadowColor = Color(red: 0.91, green: 0.94, blue: 0.97)
        let innerEarColor = Color(red: 0.95, green: 0.88, blue: 0.90)
        
        ZStack {
            // Bear Ears
            HStack(spacing: minDim * 0.44) {
                // Left Ear
                Circle()
                    .fill(shadowColor)
                    .frame(width: minDim * 0.25, height: minDim * 0.25)
                    .overlay(
                        Circle()
                            .fill(innerEarColor)
                            .scaleEffect(0.6)
                    )
                // Right Ear
                Circle()
                    .fill(shadowColor)
                    .frame(width: minDim * 0.25, height: minDim * 0.25)
                    .overlay(
                        Circle()
                            .fill(innerEarColor)
                            .scaleEffect(0.6)
                    )
            }
            .offset(y: -minDim * 0.25)
            
            // Head/Face shape
            Circle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [furColor, shadowColor]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: minDim * 0.80, height: minDim * 0.72)
                .shadow(color: Color.black.opacity(0.12), radius: 3, y: 2)
            
            // Bear Eyes
            HStack(spacing: minDim * 0.3) {
                if state == .normal {
                    // Cute round bear eyes
                    Circle()
                        .fill(Color(red: 0.1, green: 0.1, blue: 0.15))
                        .frame(width: minDim * 0.1, height: minDim * 0.1)
                        .overlay(
                            Circle()
                                .fill(Color.white)
                                .frame(width: minDim * 0.03, height: minDim * 0.03)
                                .offset(x: -minDim * 0.02, y: -minDim * 0.02)
                        )
                    Circle()
                        .fill(Color(red: 0.1, green: 0.1, blue: 0.15))
                        .frame(width: minDim * 0.1, height: minDim * 0.1)
                        .overlay(
                            Circle()
                                .fill(Color.white)
                                .frame(width: minDim * 0.03, height: minDim * 0.03)
                                .offset(x: -minDim * 0.02, y: -minDim * 0.02)
                        )
                } else {
                    // Sad bear eyes
                    SadBearEye()
                        .stroke(Color(red: 0.15, green: 0.15, blue: 0.2), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                        .frame(width: minDim * 0.1, height: minDim * 0.06)
                    SadBearEye()
                        .stroke(Color(red: 0.15, green: 0.15, blue: 0.2), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                        .frame(width: minDim * 0.1, height: minDim * 0.06)
                }
            }
            .offset(y: -minDim * 0.03)
            
            // Bear Snout (oval white nose area)
            Ellipse()
                .fill(Color.white)
                .frame(width: minDim * 0.26, height: minDim * 0.18)
                .shadow(color: Color.black.opacity(0.06), radius: 1, y: 1)
                .overlay(
                    VStack(spacing: 0) {
                        // Nose
                        Ellipse()
                            .fill(Color(red: 0.1, green: 0.1, blue: 0.15))
                            .frame(width: minDim * 0.1, height: minDim * 0.065)
                        
                        // Cute mouth
                        CuteMouth()
                            .stroke(Color(red: 0.2, green: 0.2, blue: 0.25), lineWidth: 2)
                            .frame(width: minDim * 0.08, height: minDim * 0.03)
                            .offset(y: 1)
                    }
                    .offset(y: -minDim * 0.01)
                )
                .offset(y: minDim * 0.08)
            
            // Pink cheeks
            HStack(spacing: minDim * 0.44) {
                Circle()
                    .fill(Color.pink.opacity(0.26))
                    .frame(width: minDim * 0.13, height: minDim * 0.08)
                Circle()
                    .fill(Color.pink.opacity(0.26))
                    .frame(width: minDim * 0.13, height: minDim * 0.08)
            }
            .offset(y: minDim * 0.05)
            
            // Scarf (around the neck)
            ScarfView(minDim: minDim)
                .offset(y: minDim * 0.28)
            
            // Band-aid on bear if whacked
            if state == .whacked {
                BandaidView()
                    .frame(width: minDim * 0.22, height: minDim * 0.08)
                    .rotationEffect(.degrees(10))
                    .offset(x: minDim * 0.15, y: -minDim * 0.2)
                
                DazedStarsView(minDim: minDim)
                    .offset(y: -minDim * 0.42)
            }
        }
    }
}

// MARK: - Shapes & Helpers

struct FoxEar: Shape {
    let isLeft: Bool
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        if isLeft {
            path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY), control: CGPoint(x: rect.minX * 0.2 + rect.maxX * 0.8, y: rect.maxY * 0.7))
            path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY), control: CGPoint(x: rect.maxX * 1.1, y: rect.maxY * 0.5))
        } else {
            path.move(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.minY), control: CGPoint(x: rect.maxX * 0.2 + rect.minX * 0.8, y: rect.maxY * 0.7))
            path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY), control: CGPoint(x: rect.minX * -0.1, y: rect.maxY * 0.5))
        }
        path.closeSubpath()
        return path
    }
}

struct EyeView: View {
    let size: CGFloat
    
    var body: some View {
        Circle()
            .fill(Color(red: 0.08, green: 0.08, blue: 0.12))
            .frame(width: size, height: size)
            .overlay(
                ZStack {
                    // Big highlight
                    Circle()
                        .fill(Color.white)
                        .frame(width: size * 0.35, height: size * 0.35)
                        .offset(x: -size * 0.18, y: -size * 0.18)
                    
                    // Small highlight
                    Circle()
                        .fill(Color.white)
                        .frame(width: size * 0.18, height: size * 0.18)
                        .offset(x: size * 0.18, y: size * 0.18)
                }
            )
    }
}

struct DizzyEyeView: View {
    let size: CGFloat
    
    var body: some View {
        ZStack {
            // X line 1
            Line(start: CGPoint(x: 0, y: 0), end: CGPoint(x: size, y: size))
                .stroke(Color(red: 0.15, green: 0.15, blue: 0.2), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            // X line 2
            Line(start: CGPoint(x: size, y: 0), end: CGPoint(x: 0, y: size))
                .stroke(Color(red: 0.15, green: 0.15, blue: 0.2), style: StrokeStyle(lineWidth: 3, lineCap: .round))
        }
        .frame(width: size, height: size)
    }
}

struct Line: Shape {
    var start: CGPoint
    var end: CGPoint
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: start)
        path.addLine(to: end)
        return path
    }
}

struct PolygonShape: Shape {
    let sides: Int
    
    func path(in rect: CGRect) -> Path {
        guard sides >= 3 else { return Path() }
        var path = Path()
        let center = CGPoint(x: rect.width / 2, y: rect.height / 2)
        let radius = min(rect.width, rect.height) / 2
        let angle = Double.pi * 2 / Double(sides)
        
        for i in 0..<sides {
            let currentAngle = angle * Double(i) - Double.pi / 2
            let x = center.x + CGFloat(cos(currentAngle)) * radius
            let y = center.y + CGFloat(sin(currentAngle)) * radius
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()
        return path
    }
}

struct CuteMouth: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let midX = rect.midX
        let midY = rect.midY
        
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: midX, y: midY), control: CGPoint(x: rect.minX + (midX - rect.minX)/2, y: rect.maxY * 1.3))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY), control: CGPoint(x: midX + (rect.maxX - midX)/2, y: rect.maxY * 1.3))
        
        return path
    }
}

struct BandaidView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(Color(red: 0.94, green: 0.73, blue: 0.57))
            .overlay(
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color(red: 0.88, green: 0.65, blue: 0.48))
                    .frame(width: 8, height: 8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color(red: 0.8, green: 0.55, blue: 0.4), lineWidth: 1)
            )
    }
}

struct CrownView: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX * 0.85 + rect.maxX * 0.15, y: rect.minY * 0.2 + rect.maxY * 0.8))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.minY * 0.75 + rect.maxY * 0.25))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX * 0.15 + rect.maxX * 0.85, y: rect.minY * 0.2 + rect.maxY * 0.8))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct ScarfView: View {
    let minDim: CGFloat
    
    var body: some View {
        ZStack(alignment: .leading) {
            // Main wrap
            RoundedRectangle(cornerRadius: minDim * 0.05)
                .fill(Color(red: 0.16, green: 0.55, blue: 0.55)) // Teal scarf
                .frame(width: minDim * 0.64, height: minDim * 0.09)
                .overlay(
                    // Scarf stripes (red)
                    HStack(spacing: minDim * 0.08) {
                        ForEach(0..<5) { _ in
                            Rectangle()
                                .fill(Color(red: 0.85, green: 0.35, blue: 0.35))
                                .frame(width: minDim * 0.02)
                        }
                    }
                )
            
            // Hanging tail
            RoundedRectangle(cornerRadius: minDim * 0.02)
                .fill(Color(red: 0.16, green: 0.55, blue: 0.55))
                .frame(width: minDim * 0.1, height: minDim * 0.24)
                .overlay(
                    VStack(spacing: minDim * 0.04) {
                        Spacer()
                        Rectangle()
                            .fill(Color(red: 0.85, green: 0.35, blue: 0.35))
                            .frame(height: minDim * 0.02)
                        // Fringe
                        HStack(spacing: 2) {
                            ForEach(0..<4) { _ in
                                Rectangle()
                                    .fill(Color.yellow)
                                    .frame(width: 2, height: minDim * 0.03)
                            }
                        }
                    }
                )
                .rotationEffect(.degrees(12))
                .offset(x: minDim * 0.44, y: minDim * 0.03)
        }
    }
}

struct SadBearEye: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY), control: CGPoint(x: rect.midX, y: rect.minY))
        return path
    }
}

struct DazedStarsView: View {
    let minDim: CGFloat
    @State private var rotationAngle = 0.0
    
    var body: some View {
        HStack(spacing: minDim * 0.08) {
            ForEach(0..<3) { index in
                Image(systemName: "sparkles")
                    .font(.system(size: minDim * 0.07))
                    .foregroundColor(.yellow)
                    .rotationEffect(.degrees(rotationAngle + Double(index * 120)))
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
                rotationAngle = 360.0
            }
        }
    }
}

struct ArcticFoxView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            HStack {
                ArcticFoxView(type: .arcticFox, state: .normal)
                    .frame(width: 150, height: 150)
                ArcticFoxView(type: .arcticFox, state: .whacked)
                    .frame(width: 150, height: 150)
            }
            HStack {
                ArcticFoxView(type: .goldenFox, state: .normal)
                    .frame(width: 150, height: 150)
                ArcticFoxView(type: .goldenFox, state: .whacked)
                    .frame(width: 150, height: 150)
            }
            HStack {
                ArcticFoxView(type: .polarBear, state: .normal)
                    .frame(width: 150, height: 150)
                ArcticFoxView(type: .polarBear, state: .whacked)
                    .frame(width: 150, height: 150)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.3))
    }
}
