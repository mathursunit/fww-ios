import SwiftUI

struct GameView: View {
    @ObservedObject var gameModel: GameModel
    @State private var now = Date()
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            // Background
            Color(red: 0.06, green: 0.09, blue: 0.16) // #0F172A
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Header
                    HeaderView(
                        onStatsTap: { gameModel.showStatsModal = true },
                        onHintTap: { gameModel.useHint() }
                    )
                    .padding(.top, 20)
                    .padding(.horizontal)
                    
                    // Game Grid
                    GameGridView(
                        guesses: gameModel.gameState.guesses,
                        currentGuess: gameModel.currentGuess,
                        solution: gameModel.gameState.solution,
                        revealIndex: gameModel.revealIndex
                    )
                    .padding(.top, 30)
                    .padding(.horizontal)
                    
                    // Keyboard
                    KeyboardView(
                        onKeyPress: { key in
                            gameModel.handleKeyPress(key)
                        },
                        keyStatuses: gameModel.getKeyboardStatuses()
                    )
                    .padding(.top, 30)
                    .padding(.bottom, 20)
                }
            }
            
            // Toast
            if let toastMessage = gameModel.toastMessage {
                ToastView(message: toastMessage)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .onReceive(timer) { _ in
            now = Date()
        }
        .sheet(isPresented: $gameModel.showStatsModal) {
            StatsModalView(stats: gameModel.stats) {
                gameModel.showStatsModal = false
            }
        }
        .sheet(isPresented: $gameModel.showEndModal) {
            EndGameModalView(
                isWin: gameModel.gameState.isWin,
                solution: gameModel.gameState.solution,
                nextWordTime: gameModel.getNextWordTime(),
                onShare: { gameModel.shareResults() }
            ) {
                gameModel.showEndModal = false
            }
        }
    }
}

struct HeaderView: View {
    let onStatsTap: () -> Void
    let onHintTap: () -> Void
    @State private var rotation: Double = 0
    
    var body: some View {
        HStack {
            Button(action: onStatsTap) {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            VStack(spacing: 4) {
                HStack(spacing: 4) {
                    Text("☀️")
                        .font(.system(size: 24))
                        .rotationEffect(.degrees(rotation))
                        .onAppear {
                            withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                                rotation = 360
                            }
                        }
                    Text("SunSar")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                Text("Fun with Words")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color(red: 0.75, green: 0.75, blue: 0.75))
            }
            
            Spacer()
            
            Button(action: onHintTap) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
            }
        }
    }
}

struct GameGridView: View {
    let guesses: [String]
    let currentGuess: String
    let solution: String
    let revealIndex: Int
    
    private let wordLength = 5
    private let maxGuesses = 5
    
    var body: some View {
        VStack(spacing: 8) {
            ForEach(0..<maxGuesses, id: \.self) { rowIndex in
                HStack(spacing: 8) {
                    ForEach(0..<wordLength, id: \.self) { colIndex in
                        TileView(
                            letter: getLetter(row: rowIndex, col: colIndex),
                            status: getStatus(row: rowIndex, col: colIndex),
                            shouldFlip: shouldFlip(row: rowIndex, col: colIndex)
                        )
                    }
                }
            }
        }
        .frame(maxWidth: min(UIScreen.main.bounds.width * 0.92, 420))
    }
    
    private func getLetter(row: Int, col: Int) -> String {
        let isCurrent = row == guesses.count
        let display = isCurrent ? currentGuess : (row < guesses.count ? guesses[row] : "")
        let chars = Array(display.padding(toLength: wordLength, withPad: " ", startingAt: 0))
        return col < chars.count ? String(chars[col]).trimmingCharacters(in: .whitespaces) : ""
    }
    
    private func getStatus(row: Int, col: Int) -> TileStatus {
        let isCurrent = row == guesses.count
        let hasGuess = row < guesses.count
        
        if hasGuess {
            let guess = guesses[row]
            let statuses = evaluateGuess(guess, solution)
            return col < statuses.count ? statuses[col] : .empty
        } else if isCurrent && col < currentGuess.count {
            return .editing
        }
        return .empty
    }
    
    private func shouldFlip(row: Int, col: Int) -> Bool {
        let isLastGuess = row == guesses.count - 1
        return isLastGuess && revealIndex >= 0 && col <= revealIndex
    }
    
    private func evaluateGuess(_ guess: String, _ solution: String) -> [TileStatus] {
        var result = Array(repeating: TileStatus.absent, count: wordLength)
        var solChars = Array(solution)
        var guessChars = Array(guess)
        
        // Mark correct positions first
        for i in 0..<wordLength {
            if guessChars[i] == solChars[i] {
                result[i] = .correct
                solChars[i] = " "
                guessChars[i] = " "
            }
        }
        
        // Mark present (wrong position)
        for i in 0..<wordLength {
            if guessChars[i] != " " {
                if let idx = solChars.firstIndex(of: guessChars[i]) {
                    result[i] = .present
                    solChars[idx] = " "
                }
            }
        }
        
        return result
    }
}

struct ToastView: View {
    let message: String
    
    var body: some View {
        Text(message)
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color(red: 0.29, green: 0.33, blue: 0.39))
            .cornerRadius(20)
            .padding(.top, 20)
            .transition(.move(edge: .top).combined(with: .opacity))
    }
}

struct StatsModalView: View {
    let stats: GameStats
    let onClose: () -> Void
    
    var body: some View {
        ZStack {
            Color(red: 0.01, green: 0.02, blue: 0.09) // #020617
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Text("Statistics")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                HStack(spacing: 12) {
                    StatItem(value: "\(stats.played)", label: "Played")
                    StatItem(value: "\(stats.wins)", label: "Won")
                    StatItem(value: "\(stats.streak)", label: "Streak")
                    StatItem(value: "\(stats.maxStreak)", label: "Max Streak")
                }
                
                Button(action: onClose) {
                    Text("Close")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color(red: 0.29, green: 0.33, blue: 0.39))
                        .cornerRadius(8)
                }
            }
            .padding(24)
        }
    }
}

struct StatItem: View {
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(Color(red: 0.75, green: 0.75, blue: 0.75))
                .textCase(.uppercase)
                .tracking(0.5)
        }
    }
}

struct EndGameModalView: View {
    let isWin: Bool
    let solution: String
    let nextWordTime: TimeInterval
    let onShare: () -> String
    let onClose: () -> Void
    
    @State private var countdown: String = "00:00:00"
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            Color(red: 0.01, green: 0.02, blue: 0.09) // #020617
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                VStack(spacing: 8) {
                    Text(isWin ? "Congratulations!" : "Nice Try!")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(isWin ? Color(red: 0.69, green: 0.55, blue: 0.96) : .white)
                    
                    Text(isWin ? "You guessed the word correctly." : "Better luck next time!")
                        .font(.system(size: 14))
                        .foregroundColor(Color(red: 0.75, green: 0.75, blue: 0.75))
                    
                    if !isWin {
                        Text("The word was: \(solution)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.top, 8)
                    }
                }
                
                Divider()
                    .background(Color(red: 0.29, green: 0.33, blue: 0.39))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("NEXT WORD IN")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(Color(red: 0.75, green: 0.75, blue: 0.75))
                        .tracking(0.18)
                    Text(countdown)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                ShareLink(item: onShare()) {
                    Text("Share Results")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color(red: 0.55, green: 0.36, blue: 0.96))
                        .cornerRadius(8)
                }
                .padding(.top, 8)
            }
            .padding(24)
        }
        .onReceive(timer) { _ in
            updateCountdown()
        }
        .onAppear {
            updateCountdown()
        }
    }
    
    private func updateCountdown() {
        let remaining = max(0, nextWordTime)
        let totalSec = Int(remaining)
        let h = totalSec / 3600
        let m = (totalSec % 3600) / 60
        let s = totalSec % 60
        countdown = String(format: "%02d:%02d:%02d", h, m, s)
    }
}

