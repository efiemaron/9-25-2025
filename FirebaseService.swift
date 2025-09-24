//
//  FirebaseService.swift
//  maronApp
//
//  Created by Efiemaron Oparison on 11/2/24.
//

import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage

import FirebaseFirestore
import FirebaseAuth

// Enum to define media types
enum MediaType {
    case image, video
}

class FirebaseService {
    
    // Function to save media reference to Firestore
    static func saveUserMediaToFirestore(mediaType: MediaType, url: URL) {
        let db = Firestore.firestore()
        
        // Get the current user's ID
        guard let userId = Auth.auth().currentUser?.uid else {
            print("User is not logged in.")
            return
        }
        
        // Prepare the data to be saved
        let mediaData: [String: Any] = [
            "type": mediaType == .image ? "image" : "video",
            "url": url.absoluteString,
            "timestamp": Timestamp() // Save current timestamp
        ]
        
        // Save the media reference in Firestore under the user's profile
        db.collection("users").document(userId).collection("media").addDocument(data: mediaData) { error in
            if let error = error {
                print("Error saving media reference: \(error.localizedDescription)")
            } else {
                print("Media reference saved successfully.")
            }
        }
    }
    
    // Placeholder function for fetching user media (will complete in the next step)
    static func fetchUserMedia(completion: @escaping ([URL]) -> Void) {
        // This will fetch user media and return it through the completion handler
    }
}
