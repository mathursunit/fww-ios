import Foundation

struct WordEntry {
    let word: String
    let hint: String
}

class WordList {
    static let shared = WordList()
    
    private let wordEntries: [WordEntry]
    private let validWords: Set<String>
    
    private init() {
        // Parse the word list from CSV format
        // NOTE: This is a sample. To add the complete word list:
        // 1. Extract the WORD_CSV constant from index.html (it's a single long line)
        // 2. Replace the wordCSV string below with the complete list
        let wordCSV = """
        UNDID,Reversed a previous action
        FLUSH,To clean with a flow of water
        FIRST,Leading in position or time
        CAPUT,Latin word for 'head'
        TERRA,Latin word for 'earth'
        SHEIK,An Arab leader or ruler
        TRUER,More accurate or faithful
        POLYP,A small sea anemone-like growth
        MAYOR,The head of a city or town
        RUMOR,A circulating story of uncertain truth
        SOUTH,Opposite of north
        CRYPT,An underground burial chamber
        AROMA,A pleasant or distinctive smell
        CATCH,To intercept and hold something thrown
        ITCHY,Causing a desire to scratch
        FLEET,A group of ships or vehicles
        ABBOT,The head of a monastery
        MARRY,To join in matrimony
        STOLE,A woman's long scarf or shawl
        LOSER,One who is defeated
        FINAL,Coming at the end of a series
        WAXEN,Having a smooth, pale, translucent surface
        ENNUI,A feeling of listlessness and dissatisfaction
        ADORE,To love and respect deeply
        EARLY,Happening before the usual or expected time
        QUACK,The sound a duck makes
        RABBI,A Jewish scholar or teacher
        """
        
        let entries = wordCSV.trimmingCharacters(in: .whitespacesAndNewlines)
            .components(separatedBy: .newlines)
            .compactMap { line -> WordEntry? in
                let parts = line.split(separator: ",", maxSplits: 1, omittingEmptySubsequences: false)
                guard parts.count >= 2 else { return nil }
                let word = String(parts[0]).trimmingCharacters(in: .whitespaces).uppercased()
                let hint = String(parts[1]).trimmingCharacters(in: .whitespaces)
                guard word.count == 5 else { return nil }
                return WordEntry(word: word, hint: hint)
            }
        
        self.wordEntries = entries
        self.validWords = Set(entries.map { $0.word })
    }
    
    func isValidWord(_ word: String) -> Bool {
        return validWords.contains(word.uppercased())
    }
    
    func getWordEntry(at index: Int) -> WordEntry? {
        guard index >= 0 && index < wordEntries.count else { return nil }
        return wordEntries[index]
    }
    
    var count: Int {
        return wordEntries.count
    }
    
    func getTodayGame() -> (solution: String, hint: String, gameDateId: String, gameIndex: Int) {
        let now = Date()
        let calendar = Calendar.current
        let cutoffHour = 8
        
        var gameDay = calendar.startOfDay(for: now)
        if calendar.component(.hour, from: now) < cutoffHour {
            gameDay = calendar.date(byAdding: .day, value: -1, to: gameDay) ?? gameDay
        }
        
        let baseDate = calendar.date(from: DateComponents(year: 2025, month: 1, day: 1)) ?? Date()
        let dayIndex = calendar.dateComponents([.day], from: baseDate, to: gameDay).day ?? 0
        let gameIndex = max(0, dayIndex)
        
        let entry = wordEntries[gameIndex % wordEntries.count]
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let gameDateId = formatter.string(from: gameDay)
        
        return (solution: entry.word, hint: entry.hint, gameDateId: gameDateId, gameIndex: gameIndex)
    }
}

