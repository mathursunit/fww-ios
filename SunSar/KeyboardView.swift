import SwiftUI

struct KeyboardView: View {
    let onKeyPress: (String) -> Void
    let keyStatuses: [Character: TileStatus]
    
    private let keyboardRows = [
        ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P"],
        ["A", "S", "D", "F", "G", "H", "J", "K", "L"],
        ["ENTER", "Z", "X", "C", "V", "B", "N", "M", "BACK"]
    ]
    
    var body: some View {
        VStack(spacing: 8) {
            ForEach(0..<keyboardRows.count, id: \.self) { rowIndex in
                HStack(spacing: 6) {
                    ForEach(keyboardRows[rowIndex], id: \.self) { key in
                        KeyboardKey(
                            key: key,
                            status: getKeyStatus(for: key),
                            onPress: { onKeyPress(key) }
                        )
                    }
                }
            }
        }
        .padding(.horizontal)
    }
    
    private func getKeyStatus(for key: String) -> TileStatus? {
        guard key.count == 1, let char = key.first else { return nil }
        return keyStatuses[char]
    }
}

struct KeyboardKey: View {
    let key: String
    let status: TileStatus?
    let onPress: () -> Void
    
    private var isSpecial: Bool {
        key == "ENTER" || key == "BACK"
    }
    
    var body: some View {
        Button(action: onPress) {
            Text(key == "BACK" ? "⌫" : key)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(textColor)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(backgroundColor)
                .cornerRadius(6)
        }
        .buttonStyle(KeyboardKeyStyle())
    }
    
    private var backgroundColor: Color {
        if let status = status {
            switch status {
            case .correct:
                return Color(red: 0.55, green: 0.36, blue: 0.96) // #8B5CF6
            case .present:
                return Color(red: 0.18, green: 0.83, blue: 0.75) // #2DD4BF
            case .absent:
                return Color(red: 0.29, green: 0.33, blue: 0.39) // #4B5563
            default:
                return Color(red: 0.29, green: 0.33, blue: 0.39) // #4B5563
            }
        }
        return Color(red: 0.29, green: 0.33, blue: 0.39) // #4B5563
    }
    
    private var textColor: Color {
        if let status = status {
            switch status {
            case .correct:
                return .white
            case .present:
                return Color(red: 0.01, green: 0.17, blue: 0.13) // #022C22
            case .absent:
                return Color(red: 0.80, green: 0.84, blue: 0.96) // #CBD5F5
            default:
                return Color(red: 0.90, green: 0.91, blue: 0.92) // #E5E7EB
            }
        }
        return Color(red: 0.90, green: 0.91, blue: 0.92) // #E5E7EB
    }
}

struct KeyboardKeyStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .opacity(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.08), value: configuration.isPressed)
    }
}

