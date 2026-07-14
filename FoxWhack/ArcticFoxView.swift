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
    
    private var imageName: String {
        switch (type, state) {
        case (.arcticFox, .normal):
            return "arctic_fox_normal"
        case (.arcticFox, .whacked):
            return "arctic_fox_whacked"
        case (.goldenFox, .normal):
            return "golden_fox_normal"
        case (.goldenFox, .whacked):
            return "golden_fox_whacked"
        case (.polarBear, .normal):
            return "polar_bear_normal"
        case (.polarBear, .whacked):
            return "polar_bear_whacked"
        }
    }
    
    private var shadowColor: Color {
        switch type {
        case .arcticFox:
            return Color.cyan
        case .goldenFox:
            return Color.yellow
        case .polarBear:
            return Color.blue
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            let minDim = min(width, height)
            
            ZStack {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.95),
                                        Color.white.opacity(0.3)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: minDim * 0.04
                            )
                    )
                    .shadow(
                        color: shadowColor.opacity(0.4),
                        radius: minDim * 0.05,
                        y: minDim * 0.03
                    )
            }
            .frame(width: width, height: height)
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
