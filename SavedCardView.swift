//
//  SavedCardView.swift
//  maronApp
//
//  Created by Efiemaron Oparison on 11/11/24.
//

import SwiftUI

// Singleton manager to handle saved cards
class SavedCardsManager: ObservableObject {
    static let shared = SavedCardsManager() // Singleton instance
    @Published var savedCards: [SavedCard] = []

    func addCard(_ card: SavedCard) {
        if !savedCards.contains(where: { $0.id == card.id }) {
            savedCards.append(card)
        }
    }

    func removeCard(_ card: SavedCard) {
        savedCards.removeAll { $0.id == card.id }
    }
}

// Model for a saved card
struct SavedCard: Identifiable, Equatable {
    let id: UUID
    let name: String
    let image: UIImage?
}

// SavedCardView displays a single saved card
struct SavedCardView: View {
    let savedCard: SavedCard

    var body: some View {
        VStack {
            if let image = savedCard.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 250, height: 300)
                    .clipped()
            } else {
                Rectangle()
                    .fill(Color.gray)
                    .frame(width: 250, height: 300)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundColor(.white)
                    )
            }

            Text(savedCard.name)
                .font(.headline)
                .foregroundColor(.primary)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(Color.white)
        }
        .background(Color.white)
        .cornerRadius(15)
        .shadow(radius: 5)
        .frame(width: 250, height: 350)
    }
}

// Preview for SavedCardView
struct SavedCardView_Previews: PreviewProvider {
    static var previews: some View {
        SavedCardView(savedCard: SavedCard(id: UUID(), name: "Sample Restaurant", image: UIImage(systemName: "photo")))
            .previewLayout(.sizeThatFits)
            .padding()
    }
}
