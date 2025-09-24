//
// ContentView.swift
//

import SwiftUI
import FirebaseStorage
import FirebaseFirestore
import UIKit
import FirebaseAuth

struct ContentView: View {
    @EnvironmentObject var authManager: AuthManager
    @State public var selectedTab = 0
    @State public var showImagePicker = false
    @State public var selectedImages: [UIImage?] = []
    @State public var selectedVideos: [URL?] = []
    @State private var tabSelection = 2
    @StateObject private var dateSelectionManager = DateSelectionManager()
    @State private var profileData: [String: Any]?
    
    // Search Bar State
    @State private var searchQuery: String = ""
    @State private var searchResults: [UserProfile] = []
    @State private var showProfileView: Bool = false
    @State private var selectedUserID: String?

    var body: some View {
        NavigationView {
            VStack(spacing: 8) {
                // Search Bar
                HStack(spacing: 8) {
                    TextField("Search usernames...", text: $searchQuery, onCommit: searchUsernames)
                        .padding(.leading, 10)
                        .frame(height: 36)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(8)

                    Button(action: searchUsernames) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.white)
                            .padding(.trailing, 8)
                    }
                }
                .padding(.horizontal)

                // Search Results List
                if !searchResults.isEmpty {
                    List(searchResults) { user in
                        Button(action: {
                            selectedUserID = user.id
                            showProfileView = true
                        }) {
                            HStack {
                                Text(user.username)
                                    .foregroundColor(.black)
                                    .padding(.vertical, 8)
                            }
                        }
                    }
                    .listStyle(PlainListStyle())
                }

                // Switch Between Views
                currentView

                CustomTabView(tabSelection: $tabSelection)
                    .frame(height: 80)
                    .padding(.bottom)
            }
            .navigationBarItems(trailing: HStack {
                uploadButton
                signOutButton
            })
            .background(Color(red: 1.0, green: 0.5, blue: 0.4))
            .edgesIgnoringSafeArea(.bottom)
            .onAppear {
                fetchUserProfile()
            }
            .sheet(isPresented: $showProfileView) {
                if let userID = selectedUserID {
                    ProfileView(
                        selectedImages: $selectedImages,
                        selectedVideos: $selectedVideos,
                        userID: userID
                    )
                }
            }
        }
        .accentColor(.green)
    }

    // MARK: - Search Usernames in Firestore
    func searchUsernames() {
        guard !searchQuery.isEmpty else {
            searchResults = []
            return
        }

        let db = Firestore.firestore()
        db.collection("users")
            .whereField("username", isGreaterThanOrEqualTo: searchQuery)
            .whereField("username", isLessThanOrEqualTo: searchQuery + "\u{f8ff}")
            .getDocuments { snapshot, error in
                if let error = error {
                    print("Error fetching usernames: \(error.localizedDescription)")
                    return
                }
                
                if let documents = snapshot?.documents {
                    searchResults = documents.map { doc in
                        UserProfile(
                            id: doc.documentID,
                            username: doc["username"] as? String ?? "Unknown"
                        )
                    }
                }
            }
    }

    // MARK: - Current View Logic
    @ViewBuilder
    var currentView: some View {
        if tabSelection == 1 {
            HomeView(
                tabSelection: $tabSelection,
                selectedImages: $selectedImages,
                selectedVideos: $selectedVideos,
                isMediaSelected: .constant(false),
                dateSelectionManager: dateSelectionManager
            )
        } else if tabSelection == 2 {
            ExplorePage(dateSelectionManager: dateSelectionManager)
        } else if tabSelection == 3 {
            CouplesView(dateSelectionManager: dateSelectionManager)
        } else if tabSelection == 4 {
            CommunityView()
        } else if tabSelection == 5 {
            ProfileView(
                selectedImages: $selectedImages,
                selectedVideos: $selectedVideos,
                userID: Auth.auth().currentUser?.uid ?? "currentUser"
            )
        } else {
            EmptyView()
        }
    }

    // Upload Button
    var uploadButton: some View {
        Button(action: {
            showImagePicker.toggle()
        }) {
            Text("Upload Photo/Video")
                .foregroundColor(.white)
                .padding()
                .background(Color.blue)
                .cornerRadius(8)
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(onMediaPicked: { videoURL, image in
                if let image = image {
                    selectedImages.append(image)
                    showImagePicker = false
                    uploadImageToFirebase(image: image)
                } else if let videoURL = videoURL {
                    selectedVideos.append(videoURL)
                    showImagePicker = false
                    uploadVideoToFirebase(videoURL: videoURL)
                }
            })
        }
        .padding()
    }

    // Sign Out Button
    var signOutButton: some View {
        Button(action: {
            do {
                try authManager.logout()
            } catch {
                print("Error signing out: \(error.localizedDescription)")
            }
        }) {
            Text("Sign Out")
                .foregroundColor(.white)
                .padding()
                .background(Color.green)
                .cornerRadius(8)
        }
    }

    // MARK: - Firebase Uploads
    func uploadImageToFirebase(image: UIImage) {
        let storageRef = Storage.storage().reference()
        guard let imageData = image.jpegData(compressionQuality: 0.75) else { return }
        let fileName = UUID().uuidString + ".jpg"
        let imageRef = storageRef.child("images/\(fileName)")

        imageRef.putData(imageData, metadata: nil) { _, error in
            if let error = error {
                print("Error uploading image: \(error.localizedDescription)")
                return
            }
            imageRef.downloadURL { url, _ in
                print("Image uploaded: \(url?.absoluteString ?? "No URL")")
            }
        }
    }

    func uploadVideoToFirebase(videoURL: URL) {
        let storageRef = Storage.storage().reference()
        let fileName = UUID().uuidString + ".mov"
        let videoRef = storageRef.child("videos/\(fileName)")

        videoRef.putFile(from: videoURL, metadata: nil) { _, error in
            if let error = error {
                print("Error uploading video: \(error.localizedDescription)")
                return
            }
            videoRef.downloadURL { url, _ in
                print("Video uploaded: \(url?.absoluteString ?? "No URL")")
            }
        }
    }

    // Fetch User Profile
    func fetchUserProfile() {
        let db = Firestore.firestore()
        guard let userID = Auth.auth().currentUser?.uid else { return }

        db.collection("users").document(userID).getDocument { snapshot, error in
            if let error = error {
                print("Error fetching user profile: \(error.localizedDescription)")
            } else if let data = snapshot?.data() {
                profileData = data
                print("Fetched user profile: \(data)")
            }
        }
    }
}

// MARK: - Data Model for UserProfile
struct UserProfile: Identifiable {
    var id: String
    var username: String
}

// MARK: - ImagePicker Implementation
struct ImagePicker: UIViewControllerRepresentable {
    var onMediaPicked: (URL?, UIImage?) -> Void

    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker

        init(parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let videoURL = info[.mediaURL] as? URL {
                parent.onMediaPicked(videoURL, nil)
            } else if let image = info[.originalImage] as? UIImage {
                parent.onMediaPicked(nil, image)
            }
            picker.dismiss(animated: true, completion: nil)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true, completion: nil)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.mediaTypes = ["public.image", "public.movie"]
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
}
