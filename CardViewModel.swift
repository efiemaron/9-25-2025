//
//  CardViewModel.swift
//  maronApp
//
//  Created by Efiemaron Oparison on 4/11/24.
//

import SwiftUI
class CardViewModel: ObservableObject {
    @Published var starFillIndex = 0 // This will track the number of filled stars
    @Published var reviews: [String] = [] // Array to hold reviews
    // Properties for restaurant information
    @Published var restaurantName: String = ""
    @Published var operationHours: String = ""
    @Published var address: String = ""
    @Published var phoneNumber: String = ""
    @Published var reservationsRequired: Bool = false
    @Published var busyHours: String = ""
    // Function to add a star rating
    func addRating() {
        if starFillIndex < 5 {
            starFillIndex += 1
        }
    }
    // Function to remove a star rating
    func removeRating() {
        if starFillIndex > 0 {
            starFillIndex -= 1
        }
    }
    // Function to add a review
    func addReview(_ review: String) {
        reviews.append(review)
    }
}
