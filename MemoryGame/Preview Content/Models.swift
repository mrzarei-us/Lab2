// Lab#: Partner Lab 2
// Group#: Lab 2 Partner 6
// Partners: Kelvin Chao, Mohammad Reza Zarei
// Date: 2025-10-07

import Foundation

struct MemoryCard: Identifiable, Equatable {
    let id = UUID()
    let content: String
    var isFaceUp: Bool = false
    var isMatched: Bool = false
}
