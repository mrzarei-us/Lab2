// Lab#: Partner Lab 2
// Group#: Lab 2 Partner 6
// Partners: Kelvin Chao, Mohammad Reza Zarei
// Date: 2025-10-07

import Foundation
import Combine

/// `GameViewModel` controls the logic for a simple Memory (Concentration) game.
///  It acts as the "ViewModel" in the MVVM pattern used in SwiftUI.
/// - It creates the deck of cards.
/// - It handles user selections and matching logic.
/// - It exposes observable properties that update the SwiftUI view automatically.
final class GameViewModel: ObservableObject {

    // MARK: - Published Properties
    /// Array of all cards currently in play.
    /// `@Published` means any changes to this array will automatically refresh the SwiftUI views observing it.
    @Published private(set) var cards: [MemoryCard] = []

    /// The title displayed in the navigation bar of the SwiftUI app.
    @Published var title: String = "SwiftUI Memory Game"

    // MARK: - Private State
    /// Keeps track of the single face-up card’s index (if there is exactly one face-up card).
    /// When another card is chosen, this value is used to check for a match.
    private var indexOfTheOneAndOnlyFaceUpCard: Int?

    // MARK: - Initializer
    /// Called when the ViewModel is first created.
    /// Automatically starts a new game with the default emoji theme.
    init() {
        startNewGame()
    }

    // MARK: - Game Setup
    /// Creates a new shuffled deck of memory cards.
    ///
    /// - Parameter theme: A list of emoji or strings used for card faces.
    ///   Only the first six unique items are used to form six pairs (12 total cards).
    func startNewGame(theme: [String] = ["🍎","🍊","🍋","🍉","🍇","🍓","🍒","🍑","🥝","🥥"]) {
        // Take the first 6 unique items to keep the game manageable.
        let unique = Array(theme.prefix(6))

        // Create two copies of each card (for matching pairs).
        var pairs: [MemoryCard] = []
        for e in unique {
            pairs.append(MemoryCard(content: e))
            pairs.append(MemoryCard(content: e))
        }

        // Shuffle the deck so card positions are random each game.
        cards = pairs.shuffled()

        // Reset the "currently face-up" tracker.
        indexOfTheOneAndOnlyFaceUpCard = nil
    }

    // MARK: - Game Logic
    /// Handles a user tapping (choosing) a card.
    ///
    /// - Parameter card: The `MemoryCard` object that was tapped.
    ///
    /// Logic flow:
    /// 1. Ignore taps on already matched or already face-up cards.
    /// 2. If there is one other face-up card, check for a match.
    /// 3. If both cards match, mark them as matched.
    /// 4. If not a match, flip both back down after a short delay (0.7s).
    /// 5. If no other card is face-up, flip this one and store its index.
    func choose(_ card: MemoryCard) {
        // Ensure the tapped card is valid and not already flipped or matched.
        guard let chosenIndex = cards.firstIndex(of: card),
              !cards[chosenIndex].isFaceUp,
              !cards[chosenIndex].isMatched else { return }

        // CASE 1: There is already one face-up card.
        if let potentialMatchIndex = indexOfTheOneAndOnlyFaceUpCard {

            // Flip the new card face up.
            cards[chosenIndex].isFaceUp = true

            // Check for a match by comparing content.
            if cards[potentialMatchIndex].content == cards[chosenIndex].content {
                // Both cards match — mark them as permanently matched.
                cards[potentialMatchIndex].isMatched = true
                cards[chosenIndex].isMatched = true
            }

            // Delay turning cards back down so the player can see them briefly.
                // This is causing some issues with rapid card selection
                // ie select 3 cards and the 3rd card matches with the first card
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { [weak self] in
                guard let self = self else { return }

                // If not matched, flip both cards face-down again.
                if !self.cards[potentialMatchIndex].isMatched {
                    self.cards[potentialMatchIndex].isFaceUp = false
                }
                if !self.cards[chosenIndex].isMatched {
                    self.cards[chosenIndex].isFaceUp = false
                }

                // Reset the single face-up tracker for the next turn.
                self.indexOfTheOneAndOnlyFaceUpCard = nil
            }

        } else {
            // CASE 2: No other card is currently face-up.
            // Flip all cards down first (safety reset).
            for i in cards.indices { cards[i].isFaceUp = false }

            // Then flip the selected card face-up.
            cards[chosenIndex].isFaceUp = true

            // Record its index as the one and only face-up card.
            indexOfTheOneAndOnlyFaceUpCard = chosenIndex
        }
    }
}
