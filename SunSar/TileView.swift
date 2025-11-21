import SwiftUI

struct TileView: View {
    let letter: String
    let status: TileStatus
    let shouldFlip: Bool
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(backgroundColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(borderColor, lineWidth: 1)
                    )
                    .aspectRatio(1, contentMode: .fit)
                
                Text(letter)
                    .font(.system(size: geometry.size.width * 0.4, weight: .bold))
                    .foregroundColor(textColor)
                    .textCase(.uppercase)
            }
            .rotation3DEffect(
                .degrees(shouldFlip ? 180 : 0),
                axis: (x: 1, y: 0, z: 0),
                perspective: 0.5
            )
            .animation(shouldFlip ? Animation.easeInOut(duration: 0.55) : .default, value: shouldFlip)
        }
    }
    
    private var backgroundColor: Color {
        switch status {
        case .empty:
            return Color.clear
        case .editing:
            return Color.clear
        case .correct:
            return Color(red: 0.55, green: 0.36, blue: 0.96) // #8B5CF6
        case .present:
            return Color(red: 0.18, green: 0.83, blue: 0.75) // #2DD4BF
        case .absent:
            return Color(red: 0.29, green: 0.33, blue: 0.39) // #4B5563
        }
    }
    
    private var borderColor: Color {
        switch status {
        case .empty:
            return Color(red: 0.29, green: 0.33, blue: 0.39) // #4B5563
        case .editing:
            return Color(red: 0.61, green: 0.64, blue: 0.67) // #9CA3AF
        case .correct:
            return Color(red: 0.55, green: 0.36, blue: 0.96) // #8B5CF6
        case .present:
            return Color(red: 0.18, green: 0.83, blue: 0.75) // #2DD4BF
        case .absent:
            return Color(red: 0.29, green: 0.33, blue: 0.39) // #4B5563
        }
    }
    
    private var textColor: Color {
        switch status {
        case .empty, .editing:
            return Color(red: 0.89, green: 0.91, blue: 0.94) // #E2E8F0
        case .correct:
            return .white
        case .present:
            return Color(red: 0.01, green: 0.17, blue: 0.13) // #022C22
        case .absent:
            return Color(red: 0.80, green: 0.84, blue: 0.96) // #CBD5F5
        }
    }
}

