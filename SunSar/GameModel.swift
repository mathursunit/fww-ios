import Foundation
import SwiftUI

enum TileStatus {
    case empty
    case editing
    case correct
    case present
    case absent
}

struct GameState: Codable {
    var solution: String
    var hint: String
    var gameDateId: String
    var guesses: [String]
    var usedHint: Bool
    var isComplete: Bool
    var isWin: Bool
}

struct GameStats: Codable {
    var played: Int
    var wins: Int
    var streak: Int
    var maxStreak: Int
}

class GameModel: ObservableObject {
    @Published var gameState: GameState
    @Published var currentGuess: String = ""
    @Published var revealIndex: Int = -1
    @Published var stats: GameStats
    @Published var showStatsModal: Bool = false
    @Published var showEndModal: Bool = false
    @Published var toastMessage: String?
    
    private let wordList = WordList.shared
    private let wordLength = 5
    private let maxGuesses = 5
    private let storageGameState = "sunsar-state"
    private let storageStats = "sunsar-stats"
    
    init() {
        let today = wordList.getTodayGame()
        if let stored = Self.loadGameState(today.gameDateId, solution: today.solution) {
            self.gameState = stored
        } else {
            self.gameState = GameState(
                solution: today.solution,
                hint: today.hint,
                gameDateId: today.gameDateId,
                guesses: [],
                usedHint: false,
                isComplete: false,
                isWin: false
            )
        }
        self.stats = Self.loadStats()
        self.showEndModal = gameState.isComplete
    }
    
    var gameOver: Bool {
        return gameState.isComplete
    }
    
    func handleKeyPress(_ key: String) {
        guard !gameOver else { return }
        
        if key == "ENTER" {
            submitGuess()
            return
        }
        
        if key == "BACK" {
            if !currentGuess.isEmpty {
                currentGuess.removeLast()
            }
            return
        }
        
        if key.count == 1 && currentGuess.count < wordLength {
            currentGuess += key.uppercased()
        }
    }
    
    func submitGuess() {
        let guess = currentGuess
        guard guess.count == wordLength else {
            showToast("Not enough letters")
            return
        }
        
        guard wordList.isValidWord(guess) else {
            showToast("Not in word list")
            return
        }
        
        let newGuesses = gameState.guesses + [guess]
        currentGuess = ""
        revealIndex = -1
        
        // Animate tile reveals
        let statuses = evaluateGuess(guess, gameState.solution)
        for i in 0..<statuses.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.15) {
                self.revealIndex = i
            }
        }
        
        let isWin = guess == gameState.solution
        let isComplete = isWin || newGuesses.count >= maxGuesses
        
        gameState.guesses = newGuesses
        gameState.isComplete = isComplete
        gameState.isWin = isWin
        
        saveGameState()
        
        if isComplete {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(wordLength) * 0.15 + 0.25) {
                self.updateStats(isWin: isWin)
                self.showEndModal = true
            }
        }
    }
    
    func evaluateGuess(_ guess: String, _ solution: String) -> [TileStatus] {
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
    
    func getKeyboardStatuses() -> [Character: TileStatus] {
        var map: [Character: TileStatus] = [:]
        let rank: [TileStatus: Int] = [.absent: 0, .present: 1, .correct: 2]
        
        for guess in gameState.guesses {
            let statuses = evaluateGuess(guess, gameState.solution)
            for (i, char) in guess.enumerated() {
                let st = statuses[i]
                if let existing = map[char] {
                    map[char] = (rank[st] ?? 0) > (rank[existing] ?? 0) ? st : existing
                } else {
                    map[char] = st
                }
            }
        }
        
        return map
    }
    
    func useHint() {
        guard !gameState.usedHint else { return }
        showToast(gameState.hint.isEmpty ? "No hint available" : gameState.hint, duration: 4.0)
        gameState.usedHint = true
        saveGameState()
    }
    
    func getNextWordTime() -> TimeInterval {
        let now = Date()
        let calendar = Calendar.current
        let cutoffHour = 8
        
        var nextDay = calendar.startOfDay(for: now)
        if calendar.component(.hour, from: now) >= cutoffHour {
            nextDay = calendar.date(byAdding: .day, value: 1, to: nextDay) ?? nextDay
        }
        
        let nextWordDate = calendar.date(bySettingHour: cutoffHour, minute: 0, second: 0, of: nextDay) ?? nextDay
        return nextWordDate.timeIntervalSince(now)
    }
    
    func formatTimeToClock(_ interval: TimeInterval) -> String {
        let totalSec = max(0, Int(interval))
        let h = totalSec / 3600
        let m = (totalSec % 3600) / 60
        let s = totalSec % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }
    
    func shareResults() -> String {
        var lines: [String] = []
        lines.append("SunSar - Fun with Words")
        lines.append(gameState.gameDateId)
        lines.append("")
        
        for guess in gameState.guesses {
            let statuses = evaluateGuess(guess, gameState.solution)
            let row = statuses.map { status -> String in
                switch status {
                case .correct: return "🟪"
                case .present: return "💠"
                case .absent: return "⬜"
                default: return "⬜"
                }
            }.joined()
            lines.append(row)
        }
        
        lines.append("")
        let score = gameState.isWin ? "\(gameState.guesses.count)/\(maxGuesses)" : "X/\(maxGuesses)"
        lines.append(score)
        
        return lines.joined(separator: "\n")
    }
    
    private func updateStats(isWin: Bool) {
        stats.played += 1
        if isWin {
            stats.wins += 1
            stats.streak += 1
            if stats.streak > stats.maxStreak {
                stats.maxStreak = stats.streak
            }
        } else {
            stats.streak = 0
        }
        saveStats()
    }
    
    private func showToast(_ message: String, duration: Double = 2.0) {
        toastMessage = message
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            if self.toastMessage == message {
                self.toastMessage = nil
            }
        }
    }
    
    private func saveGameState() {
        if let encoded = try? JSONEncoder().encode(gameState) {
            UserDefaults.standard.set(encoded, forKey: storageGameState)
        }
    }
    
    private static func loadGameState(_ gameDateId: String, solution: String) -> GameState? {
        guard let data = UserDefaults.standard.data(forKey: "sunsar-state"),
              let state = try? JSONDecoder().decode(GameState.self, from: data),
              state.gameDateId == gameDateId && state.solution == solution else {
            return nil
        }
        return state
    }
    
    private func saveStats() {
        if let encoded = try? JSONEncoder().encode(stats) {
            UserDefaults.standard.set(encoded, forKey: storageStats)
        }
    }
    
    private static func loadStats() -> GameStats {
        guard let data = UserDefaults.standard.data(forKey: "sunsar-stats"),
              let stats = try? JSONDecoder().decode(GameStats.self, from: data) else {
            return GameStats(played: 0, wins: 0, streak: 0, maxStreak: 0)
        }
        return stats
    }
}

