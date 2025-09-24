//
//  SpotViewModel.swift
//  maronApp
//
//  Created by Efiemaron Oparison on 3/22/24.
//

import SwiftUI
struct Spot {
    var id: String?
    var name: String
    var location: String
    
}
//import FirebaseStorage
struct SpotViewModel {
    func saveImage(spot: Spot, photo: Photo, image: UIImage) async -> Bool {
        guard let spotID = spot.id else {
            print("ERROR: spot.id == nil")
            return false
        }
        let photoName = UUID().uuidString
        /*
        let storage = Storage.storage()
        let storageRef = storage.reference().child("\(spotID)/\(photoName).jpeg")
        guard let resizedImage = image.jpegData(compressionQuality: 0.2) else {
            print("Error: Could not resize image")
            return false
        }
        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"
        do {
            let _ = try await storageRef.putData(resizedImage, metadata: metadata)
            print("Image Saved!")
            let imageURL = try await storageRef.downloadURL()
            let imageURLString = imageURL.absoluteString
            // Saving photo to Firestore
            let db = Firestore.firestore()
            let collectionString = "spots/\(spotID)/photos"
            do {
                var newPhoto = photo
                newPhoto.imageURLString = imageURLString
                try await db.collection(collectionString).document(photoName).setData(newPhoto.dictionary)
                print("Data updated successfully!")
                return true
            } catch {
                print("ERROR: Could not update data in 'photos' for spotID \(spotID): \(error.localizedDescription)")
                return false
            }
        }
        catch {
            print("ERROR: uploading image to FirebaseStorage: \(error.localizedDescription)")
        */
            return false
      //  }
        
    }
}
#if DEBUG
struct SpotViewModel_Previews: PreviewProvider {
    static var previews: some View {
        // Provide a placeholder view or your actual view here
        Text("Placeholder View")
    }
}
#endif
