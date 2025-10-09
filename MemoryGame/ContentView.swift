// Lab#: Partner Lab 2
// Group#: Lab 2 Partner 6
// Partners: Kelvin Chao, Mohammad Reza Zarei
// Date: 2025-10-07

import SwiftUI

// Enum to manage content mode (emoji or photos)
enum ContentModeType {
    case emoji
    case photo
}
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
    //    @StateObject private var vm = GameViewModel()
    @State private var mode: ContentModeType = .emoji
    
    // Example emoji sets
    private let emojis = ["😀","😅","😂","🥹","😎","🥳","🤓","😡","😇","😴"]
    private let photoNames = (1...12).map { "flower\($0)" } // flower1...flower12 in Assets
    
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
 
                         // Flip card effect for front and back
                         FlipCard(card: card,  usePhotos: mode == .photo)
                         .aspectRatio(1, contentMode: .fit)
                         .onTapGesture {
                         vm.choose(card)
                         }
                        }
                   }
                    // Padding makes the grid look clean and prevents cutoff at edges or bottom.
                    .padding(.horizontal, 12)
                    .padding(.bottom, 32) // Adds bottom space for safe area on small screens
                }

                // MARK: - Bottom Button Section
                HStack {
                    Button {
                        // switch to emoji mode AND rebuild deck with emojis
                        if mode != .emoji {
                            mode = .emoji
                            vm.startNewGame(theme: emojis)    // <-- important
                        }
                    } label: {
                        Label("Emojis", systemImage: "face.smiling")
                            .padding()
                            .background(mode == .emoji ? Color.blue.opacity(0.2) : Color.gray.opacity(0.1))
                            .cornerRadius(12)
                    }

                    Button {
                        // switch to photo mode AND rebuild deck with asset names
                        if mode != .photo {
                            mode = .photo
                            vm.startNewGame(theme: photoNames) // <-- important (e.g., ["flower1",...])
                        }
                    } label: {
                        Label("Photos", systemImage: "photo")
                            .padding()
                            .background(mode == .photo ? Color.blue.opacity(0.2) : Color.gray.opacity(0.1))
                            .cornerRadius(12)
                    }
                }
                .padding()
            }
            .animation(.easeInOut, value: mode)
        }
    }
    // Function to choose content set
    func currentItems() -> [String] {
        switch mode {
        case .emoji: return emojis
        case .photo: return photoNames
        }
    }
}

/// ------------------------------------------------------------
/// CARDVIEW – DOUBLE SIDED  CARD DESIGN
///
/// This subview defines how each individual card looks.
/// It changes appearance based on its state:
///  - Face-up → shows emoji content
///  - Face-down → shows a question mark icon
///  - Matched → light green background
/// ------------------------------------------------------------

// MARK: - Front Card
/// Front card showing the question square
struct FrontCardView: View {
    let card: MemoryCard
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                // Color depends on whether the card is matched or still in play.
                .fill(Color.blue.opacity(0.15))

            // Outline border around the card for visual separation.
            RoundedRectangle(cornerRadius: 12)
                .stroke(lineWidth: 2)
            
            Image(systemName: "questionmark.square.fill")
                .font(.system(size: 100))
        }
        .padding(4)
    }
}

// MARK: - Back Card
/// Back of the card showing the emoji
/// changes color if isMatch is true
struct BackCardView: View {

    let card: MemoryCard
    let usePhotos: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(card.isMatched ? Color.green.opacity(0.25)
                                     : Color.blue.opacity(0.15))
            RoundedRectangle(cornerRadius: 12).stroke(lineWidth: 2)

            if usePhotos {
                // Interpret card.content as an asset name (e.g., "flower3")
                Image(card.content)
                    .resizable()
                    .scaledToFit()
                    .padding(8)
            } else {
                // Emoji mode
                Text(card.content)
                    .font(.system(size: 50))
            }
        }
        .padding(4)
    }
}


// MARK: - Flip Card
/// Logic for flipping the card
/// Will remain flipped based on the status of isMatched
struct FlipCard: View {
    let card: MemoryCard
    let usePhotos: Bool

    var body: some View {
        ZStack {
            if card.isFaceUp || card.isMatched {
                BackCardView(card: card, usePhotos: usePhotos)
                    .rotation3DEffect(.degrees(180), axis: (x: -1, y: 0, z: 0))
            } else {
                FrontCardView(card: card)
            }
        }
        .rotation3DEffect(.degrees((card.isFaceUp || card.isMatched) ? 180 : 0 ), axis: (x: 1, y: 0, z: 0))
        .animation(.easeInOut(duration: 0.3), value: card.isFaceUp || card.isMatched)
    }
}

// MARK: - Preview Provider
/// Enables live preview in Xcode’s canvas.
/// Creates an example ContentView for testing layout without running the app.
#Preview {
    ContentView()
}
