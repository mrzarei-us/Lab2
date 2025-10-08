// Lab#: Partner Lab 2
// Group#: Lab 2 Partner 6
// Partners: Kelvin Chao, Mohammad Reza Zarei
// Date: 2025-10-07

import SwiftUI

/// ------------------------------------------------------------
/// CONTENTVIEW – MAIN USER INTERFACE
///
/// This view represents the *main screen* of the Memory Game app.
/// It displays:
///  - The game title (from the ViewModel)
///  - The grid of cards (LazyVGrid)
///  - Buttons to start a new game or change the theme
///
/// It communicates with `GameViewModel`, which handles all logic.
/// ------------------------------------------------------------
struct ContentView: View {

    // MARK: - StateObject
    /// The ViewModel for the game.
    /// `@StateObject` ensures the ViewModel is created once and owned by this view.
    /// It provides the game logic and data (the list of cards, title, etc.)
    @StateObject private var vm = GameViewModel()

    // MARK: - Grid Layout
    /// Defines how the grid arranges cards.
    /// `.adaptive` means the grid automatically adjusts how many columns fit per row
    /// depending on available screen width.
    private let columns = [GridItem(.adaptive(minimum: 90), spacing: 8)]

    // MARK: - View Body
    var body: some View {
        // NavigationView lets us add a navigation bar or title if needed.
        NavigationView {
            VStack(spacing: 12) {
                // Game title displayed at the top.
                Text(vm.title)
                    .font(.title.bold())
                    .padding(.top)

                // ScrollView allows the grid to scroll vertically if it exceeds screen height.
                ScrollView {
                    // LazyVGrid efficiently creates the grid of cards.
                    LazyVGrid(columns: columns, spacing: 12) {
                        // ForEach loops over every card in the ViewModel's array.
                        ForEach(vm.cards) { card in
                            CardView(card: card)       // Reusable card subview
                                .aspectRatio(1, contentMode: .fit) // Keeps cards square
                                .onTapGesture {
                                    // When tapped, tell the ViewModel which card was chosen.
                                    vm.choose(card)
                                }
                                // Accessibility label helps screen readers announce each card state.
                                .accessibilityLabel(
                                    Text(card.isFaceUp ? "Face up \(card.content)" : "Face down")
                                )
                        }
                    }
                    // Padding makes the grid look clean and prevents cutoff at edges or bottom.
                    .padding(.horizontal, 12)
                    .padding(.bottom, 32) // Adds bottom space for safe area on small screens
                }

                // Horizontal stack of control buttons below the grid.
                HStack {
                    // NEW GAME button resets to default fruit emojis.
                    Button("New Game") {
                        vm.startNewGame()
                    }
                    .buttonStyle(.borderedProminent) // Blue filled style

                    // EMOJI THEME button switches to a custom animal emoji theme.
                    Button("Emoji Theme") {
                        vm.startNewGame(theme: ["🦊","🐼","🐸","🦁","🐶","🐱","🐷","🐵"])
                    }
                    .buttonStyle(.bordered) // Outlined style
                }
                .padding(.bottom)
            }
            // Hide the default navigation bar so only the title text is shown at the top.
            .navigationBarHidden(true)
        }
        // Use stack style for better compatibility on iPhone (avoids side-by-side layout on iPad).
        .navigationViewStyle(.stack)
    }
}

/// ------------------------------------------------------------
/// CARDVIEW – SINGLE CARD DESIGN
///
/// This subview defines how each individual card looks.
/// It changes appearance based on its state:
///  - Face-up → shows emoji content
///  - Face-down → shows a question mark icon
///  - Matched → light green background
/// ------------------------------------------------------------
struct CardView: View {
    /// The individual card data (passed from ContentView).
    let card: MemoryCard

    var body: some View {
        ZStack {
            // Background rectangle with rounded corners.
            RoundedRectangle(cornerRadius: 12)
                // Color depends on whether the card is matched or still in play.
                .fill(card.isMatched
                      ? Color.green.opacity(0.25)
                      : Color.blue.opacity(0.15))

            // Outline border around the card for visual separation.
            RoundedRectangle(cornerRadius: 12)
                .stroke(lineWidth: 2)

            // Conditional display based on card state.
            if card.isFaceUp || card.isMatched {
                // FRONT: show the emoji when card is face-up or matched.
                Text(card.content)
                    .font(.system(size: 34))
            } else {
                // BACK: show a question mark icon when card is face-down.
                Image(systemName: "questionmark.square.fill")
                    .font(.system(size: 28))
            }
        }
        // Small padding between cards to prevent them from touching.
        .padding(4)
    }
}

// MARK: - Preview Provider
/// Enables live preview in Xcode’s canvas.
/// Creates an example ContentView for testing layout without running the app.
#Preview {
    ContentView()
}
