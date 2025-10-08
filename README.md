# SwiftUI Memory Game – Lab 2

**Course:** CIS137 – iOS/Swift Programming  
**Lab:** Partner Lab 2  
**Partners:** Kelvin Chao, Mohammad Reza Zarei  
**Date:** October 07, 2025  

---

##  Objective
The goal of this lab is to design and build a simple **Memory game** in SwiftUI.  
We will apply the **MVVM architecture pattern** and use **data-driven SwiftUI updates** to manage the cards and user interactions.

---

## Architecture Overview – MVVM Pattern

| Layer         | File                  | Description                                                                                                                       |
|---------------|-----------------------|-----------------------------------------------------------------------------------------------------------------------------------|
| **Model**     | `MemoryCard.swift`    | Defines the structure and properties of each memory card (data only, no UI).                                                      |
| **ViewModel** | `GameViewModel.swift` | Handles the game logic (choosing cards, matching pairs, shuffling). It manages the data and notifies the view when updates occur. |
| **View**      | `ContentView.swift`   | Displays the user interface of the game — showing cards, titles, and handling taps through bindings with the ViewModel.           |

---

##  File Structure

```
MemoryGame/
├── Models/
│   └── MemoryCard.swift        // Defines the data model for each card
├── ViewModels/
│   └── GameViewModel.swift     // Contains the game logic and state management
├── Views/
│   └── ContentView.swift       // The SwiftUI user interface
├── Assets.xcassets/            // Contains images, icons, and color assets
├── MemoryGameApp.swift         // App entry point
└── README.md                   // This documentation file
```

---

## Data Flow Diagram (MVVM)

```
        +----------------------+
        |     MemoryCard       |
        |   (Model Layer)      |
        +----------+-----------+
                   |
                   | (Holds game data: id, content, isFaceUp, isMatched)
                   |
                   v
        +----------------------+
        |   GameViewModel      |
        | (ObservableObject)   |
        +----------+-----------+
                   |
                   | Publishes state changes to View
                   |
                   v
        +----------------------+
        |     ContentView      |
        |   (SwiftUI View)     |
        +----------------------+
```

**Explanation:**
- `MemoryCard` only defines data (no logic, no UI).
- `GameViewModel` manages game logic and uses `@Published` variables to automatically notify the view of changes.
- `ContentView` observes the ViewModel and updates the UI reactively.

---

## Key SwiftUI Concepts Used

### `@Published`
This property wrapper marks a variable inside an `ObservableObject` class to automatically notify SwiftUI whenever its value changes.  
In our case:
```swift
@Published private(set) var cards: [MemoryCard]
```
- `@Published` triggers UI updates when `cards` change.  
- `private(set)` means other files can read the cards but **cannot modify** them directly.

---

### `ObservableObject`
The `GameViewModel` class conforms to `ObservableObject`, allowing SwiftUI views to observe it.  
When any `@Published` property changes, the UI refreshes automatically.

---

### `@StateObject`
In `ContentView`, we create an instance of the ViewModel like this:
```swift
@StateObject private var vm = GameViewModel()
```
`@StateObject` ensures the ViewModel’s lifecycle persists during UI updates.

---

## Game Logic Summary
- The game generates shuffled pairs of emoji cards.
- Each card has an `id`, `content`, `isFaceUp`, and `isMatched` property.
- The ViewModel manages which cards are flipped and whether two cards match.
- The View automatically updates when the ViewModel changes state.

---

## Example of the Model

```swift
struct MemoryCard: Identifiable, Equatable {
    let id = UUID()
    let content: String
    var isFaceUp: Bool = false
    var isMatched: Bool = false
}
```

---

## Example of ViewModel

```swift
class GameViewModel: ObservableObject {
    @Published private(set) var cards: [MemoryCard]

    init() {
        cards = []
        createGame()
    }

    func choose(_ card: MemoryCard) {
        // Game logic for flipping and matching
    }

    func createGame() {
        let emojis = ["🍎","🍉","🍇","🍒","🍓","🍑"]
        cards = emojis.flatMap { emoji in
            [MemoryCard(content: emoji), MemoryCard(content: emoji)]
        }.shuffled()
    }
}
```

---

## Example of View

```swift
struct ContentView: View {
    @StateObject private var vm = GameViewModel()

    var body: some View {
        VStack {
            Text("🍎 SwiftUI Memory Game 🍎")
                .font(.title)
                .padding()
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 90), spacing: 8)]) {
                ForEach(vm.cards) { card in
                    CardView(card: card)
                        .onTapGesture {
                            vm.choose(card)
                        }
                }
            }
            .padding()
        }
    }
}
```

---

## Future Enhancements
- Add a scoring system and timer  
- Add sound effects for matches  
- Display a restart button  
- Animate card flipping using SwiftUI transitions  

---

## Demo Section (to be added later)


```

---

## 🏁 Conclusion
This lab demonstrates how to structure a SwiftUI app using **MVVM**, ensuring clear separation between data, logic, and UI.  
By using `@Published` and `ObservableObject`, we achieved automatic synchronization between game state and the user interface.
