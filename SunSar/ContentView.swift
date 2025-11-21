import SwiftUI

struct ContentView: View {
    @StateObject private var gameModel = GameModel()
    
    var body: some View {
        GameView(gameModel: gameModel)
            .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}

