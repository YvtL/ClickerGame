import SwiftUI

/// Achievement model demonstrating a struct with stored properties.
struct Achievement: Identifiable, Hashable, Equatable {
    let id = UUID()
    let threshold: Int
    let title: String
    let message: String
    let badgeEmoji: String   // swap to asset name if you prefer images
    let color: Color
}
