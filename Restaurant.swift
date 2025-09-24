//
//  Restaurant.swift
//  maronApp
//
//  Created by Efiemaron Oparison on 9/3/24.
//



import Foundation
import CoreLocation
import SwiftUI

// Restaurant class to hold restaurant data
class Restaurant: Identifiable, ObservableObject {
    let id = UUID() // Unique identifier for each restaurant
    @Published var name: String
    @Published var starRating: Int // Rating from 1-5
    @Published var reviews: [String] // List of reviews
    @Published var operationHours: String // Operating hours like "9 AM - 10 PM"
    @Published var address: String
    @Published var phoneNumber: String
    @Published var reservationsRequired: Bool // Whether reservations are needed
    @Published var busyHours: String // Peak hours like "6 PM - 9 PM"
    @Published var image: String // Name of the image asset (for your UIImage)
    @Published var coordinate: CLLocationCoordinate2D // Location coordinate for map integration

    // Initializer for restaurant data
    init(name: String, starRating: Int, reviews: [String], operationHours: String, address: String, phoneNumber: String, reservationsRequired: Bool, busyHours: String, image: String, coordinate: CLLocationCoordinate2D) {
        self.name = name
        self.starRating = starRating
        self.reviews = reviews
        self.operationHours = operationHours
        self.address = address
        self.phoneNumber = phoneNumber
        self.reservationsRequired = reservationsRequired
        self.busyHours = busyHours
        self.image = image
        self.coordinate = coordinate
    }
    
    // Helper methods to add/remove ratings
    func addRating(_ rating: Int) {
           self.starRating = rating
       } 

    func removeRating() {
        self.starRating = 0
    }
    
    // Method to add a review
    func addReview(_ review: String) {
        reviews.append(review)
    }
}
