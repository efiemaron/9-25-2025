//
//  SettingsView.swift
//  maronApp
//
//  Created by Efiemaron Oparison on 11/11/24.
//

import SwiftUI

struct SettingsView: View {
    // Define SavedCardsManager directly inside SettingsView
    

    @ObservedObject var savedCardsManager = SavedCardsManager.shared
 // Create an instance of SavedCardsManager

    var body: some View {
        VStack {
            Text("Settings")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding()

            // Saved cards section
            Text("Saved Cards")
                .font(.headline)
                .padding(.top)

            // Horizontal scroll for saved cards
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    ForEach(savedCardsManager.savedCards, id: \.id) { card in
                        SavedCardView(savedCard: card)
                            .frame(width: 250, height: 400)
                            .cornerRadius(20)
                            .shadow(radius: 5)
                    }
                }
                .padding()
            }

            Spacer()
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
