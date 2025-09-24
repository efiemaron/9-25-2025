//
//  maronApp.swift
//  maronApp
//

import SwiftUI
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage

@main
struct maronApp: App {
    // Initialize AuthManager and SavedCardsManager as shared instances
    @StateObject private var authManager = AuthManager()
    @StateObject private var savedCardsManager = SavedCardsManager()

    // Initialize Firebase in the init method
    init() {
        FirebaseApp.configure() // Configure Firebase before any views load
    }

    var body: some Scene {
        WindowGroup {
            // Check the login state and show the appropriate view
            if authManager.userIsLoggedIn {
                ContentView()
                    .environmentObject(authManager)
                    .environmentObject(savedCardsManager)
            } else {
                AuthView()
                    .environmentObject(authManager)
            }
        }
    }
}
