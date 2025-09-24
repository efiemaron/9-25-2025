//
//  HomeView.swift
//  maronApp
//

import SwiftUI
import UIKit
import CoreLocation
import FirebaseStorage
import AVKit

// MediaPicker component for selecting images or videos
struct MediaPicker: UIViewControllerRepresentable {
    var onMediaPicked: (URL?) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.mediaTypes = ["public.movie"] // Restrict to videos
        picker.videoQuality = .typeMedium
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: MediaPicker

        init(_ parent: MediaPicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            picker.dismiss(animated: true, completion: nil)

            if let videoURL = info[.mediaURL] as? URL {
                // Copy the video to a temporary directory
                let tempDirectory = FileManager.default.temporaryDirectory
                let tempURL = tempDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension("mov")

                do {
                    try FileManager.default.copyItem(at: videoURL, to: tempURL)
                    parent.onMediaPicked(tempURL)
                } catch {
                    print("Error copying video to temp directory: \(error.localizedDescription)")
                    parent.onMediaPicked(nil)
                }
            } else {
                parent.onMediaPicked(nil)
            }
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true, completion: nil)
            parent.onMediaPicked(nil)
        }
    }
}

struct HomeView: View {
    @Binding var tabSelection: Int
    @Binding var selectedImages: [UIImage?]
    @Binding var selectedVideos: [URL?]
    @Binding var isMediaSelected: Bool
    @State private var showMediaPicker = false

    let dateSelectionManager: DateSelectionManager
    
    let restaurants: [Restaurant] = [
        Restaurant(name: "The Best Diner", starRating: 4, reviews: ["Great food!"], operationHours: "9 AM - 10 PM", address: "123 Main St", phoneNumber: "555-5555", reservationsRequired: false, busyHours: "6 PM - 9 PM", image: "restaurant_image", coordinate: CLLocationCoordinate2D(latitude: 40.5576, longitude: -74.2846)),
        Restaurant(name: "City Eats", starRating: 5, reviews: ["Amazing!"], operationHours: "10 AM - 11 PM", address: "456 Broad St", phoneNumber: "555-1234", reservationsRequired: true, busyHours: "7 PM - 9 PM", image: "restaurant_image", coordinate: CLLocationCoordinate2D(latitude: 40.5577, longitude: -74.2847))
    ]
    
    var body: some View {
        ZStack {
            Color(red: 1.0, green: 0.5, blue: 0.4)
                .ignoresSafeArea()

            // Display static restaurants
            ForEach(restaurants.indices, id: \.self) { index in
                let restaurant = restaurants[index]
                CardView(image: Binding.constant(nil), videoURL: Binding.constant(nil), restaurant: restaurant, dateSelectionManager: dateSelectionManager)
                    .offset(x: 0, y: CGFloat(restaurants.count - index - 1) * -20)
            }
            
            // Display uploaded images
            ForEach(selectedImages.indices, id: \.self) { index in
                if let image = selectedImages[index] {
                    CardView(image: Binding.constant(image), videoURL: Binding.constant(nil), restaurant: restaurants.first!, dateSelectionManager: dateSelectionManager)
                        .offset(x: 0, y: CGFloat(selectedImages.count - index - 1) * -20)
                }
            }

            // Display uploaded videos
            ForEach(selectedVideos.indices, id: \.self) { index in
                if let videoURL = selectedVideos[index] {
                    CardView(image: Binding.constant(nil), videoURL: Binding.constant(videoURL), restaurant: restaurants.first!, dateSelectionManager: dateSelectionManager)
                        .offset(x: 0, y: CGFloat(selectedVideos.count - index - 1) * -20)
                }
            }
        }
        .sheet(isPresented: $showMediaPicker) {
            MediaPicker { pickedURL in
                if let videoURL = pickedURL {
                    uploadVideoToStorage(videoURL: videoURL) { success in
                        if success {
                            DispatchQueue.main.async {
                                self.selectedVideos.append(videoURL)
                                self.isMediaSelected = true
                            }
                        } else {
                            print("Video upload failed")
                        }
                    }
                }
            }
        }

        .onAppear {
            self.showMediaPicker = false
        }
    }
    
    func uploadImageToFirebase(image: UIImage) {
        let storageRef = Storage.storage().reference()
        guard let imageData = image.jpegData(compressionQuality: 0.75) else {
            print("❌ Error converting image to data")
            return
        }

        let fileName = UUID().uuidString + ".jpg"
        let imageRef = storageRef.child("images/\(fileName)")

        imageRef.putData(imageData, metadata: nil) { metadata, error in
            if let error = error {
                print("❌ Error uploading image: \(error.localizedDescription)")
                return
            }
            imageRef.downloadURL { url, error in
                if let error = error {
                    print("❌ Error getting download URL: \(error.localizedDescription)")
                    return
                }
                if let downloadURL = url {
                    fetchImage(from: downloadURL) { fetchedImage in
                        if let fetchedImage = fetchedImage {
                            DispatchQueue.main.async {
                                self.selectedImages.append(fetchedImage)
                                self.isMediaSelected = true
                                print("✅ Image upload complete")
                            }
                        }
                    }
                }
            }
        }
    }

    func uploadVideoToStorage(videoURL: URL, completion: @escaping (Bool) -> Void) {
        let storageRef = Storage.storage().reference()
        let fileName = UUID().uuidString + ".mov"
        let videoRef = storageRef.child("videos/\(fileName)")

        let metadata = StorageMetadata()
        metadata.contentType = "video/quicktime"

        let uploadTask = videoRef.putFile(from: videoURL, metadata: metadata) { metadata, error in
            if let error = error {
                print("Upload error: \(error.localizedDescription)")
                completion(false)
            } else {
                print("Upload successful!")
                completion(true)
            }
        }

        uploadTask.observe(.progress) { snapshot in
            if let progress = snapshot.progress {
                let percentComplete = 100.0 * Double(progress.completedUnitCount) / Double(progress.totalUnitCount)
                print("Upload progress: \(percentComplete)%")
            }
        }
    }


    func fetchImage(from url: URL, completion: @escaping (UIImage?) -> Void) {
        URLSession.shared.dataTask(with: url) { data, _, error in
            if let data = data, let image = UIImage(data: data) {
                completion(image)
            } else {
                print("❌ Error fetching image:", error?.localizedDescription ?? "Unknown error")
                completion(nil)
            }
        }.resume()
    }

}
