# SunSar iOS App

This is a native iOS version of the SunSar - Fun with Words game, converted from the web version.

## Project Structure

```
SunSar.xcodeproj/          # Xcode project file
SunSar/
  ├── App.swift            # App entry point
  ├── ContentView.swift    # Main content view
  ├── GameView.swift       # Game UI components
  ├── GameModel.swift      # Game logic and state management
  ├── KeyboardView.swift   # On-screen keyboard
  ├── TileView.swift       # Individual game tile
  ├── WordList.swift       # Word list and validation
  ├── Info.plist           # App configuration
  └── Assets.xcassets/     # App assets
```

## Requirements

- Xcode 15.0 or later
- iOS 17.0 or later
- Swift 5.0

## Setup Instructions

1. **Open the Project**
   - Double-click `SunSar.xcodeproj` to open it in Xcode
   - Or open Xcode and select File > Open, then navigate to the project

2. **Configure Signing**
   - Select the project in the navigator
   - Go to the "Signing & Capabilities" tab
   - Select your development team
   - Xcode will automatically manage signing

3. **Add Complete Word List** (Optional)
   - The current `WordList.swift` contains a sample of words
   - To add the complete word list from the original HTML:
     - Extract the `WORD_CSV` constant from `index.html`
     - Replace the `wordCSV` string in `SunSar/WordList.swift` with the complete list
   - The word list format is: `WORD,Hint text\nWORD2,Hint text2\n...`

4. **Build and Run**
   - Select a simulator or connected device
   - Press `Cmd + R` or click the Run button
   - The app will build and launch

## Features

- ✅ Native iOS app built with SwiftUI
- ✅ Wordle-like gameplay (5-letter words, 5 guesses)
- ✅ Daily word selection based on date
- ✅ Statistics tracking (games played, wins, streaks)
- ✅ Hint system
- ✅ Share results functionality
- ✅ Dark theme matching original design
- ✅ Tile flip animations
- ✅ Keyboard status indicators
- ✅ Local storage for game state and statistics

## Game Rules

- Guess the 5-letter word in 5 attempts
- Green (🟪) = Correct letter in correct position
- Teal (💠) = Correct letter in wrong position
- Gray (⬜) = Letter not in word
- New word available daily at 8:00 AM local time

## Notes

- The app uses UserDefaults for local storage (game state and statistics)
- The word list is embedded in the code - you may want to move it to a separate file for easier updates
- The app supports both iPhone and iPad
- Portrait and landscape orientations are supported

## Troubleshooting

If you encounter build errors:
1. Clean the build folder: Product > Clean Build Folder (Shift + Cmd + K)
2. Check that all Swift files are included in the target
3. Verify iOS deployment target is set to 17.0 or later
4. Ensure you have a valid signing certificate configured

