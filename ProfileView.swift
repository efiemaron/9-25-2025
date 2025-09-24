import SwiftUI
import FirebaseFirestore

struct ProfileView: View {
    @Binding var selectedImages: [UIImage?]
    @Binding var selectedVideos: [URL?]
    
    var userID: String // Dynamic user ID for the profile
    @State private var isFollowed: Bool = false
    @State private var followers: Int = 0
    @State private var following: Int = 0
    @State private var userName: String = "Profile"
    @State private var bio: String = "This is the user bio."
    @State private var posts: Int = 0
    @State private var fetchedImages: [UIImage?] = []
    @State private var fetchedVideos: [URL?] = []
    
    let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 1.0, green: 0.5, blue: 0.4)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Custom title bar with "Profile" and settings icon
                        HStack {
                            Text(userName)
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            Spacer()
                            NavigationLink(destination: SettingsView()) {
                                Image(systemName: "gearshape.fill")
                                    .font(.title2)
                                    .foregroundColor(.white)
                            }
                        }
                        .padding([.top, .horizontal], 20)
                        
                        // Profile Header Section
                        VStack(spacing: 15) {
                            Text(bio)
                                .font(.body)
                                .padding(.horizontal)
                                .multilineTextAlignment(.center)
                                .foregroundColor(.white)
                            
                            HStack {
                                VStack {
                                    Text("\(posts)")
                                        .font(.headline)
                                        .fontWeight(.bold)
                                    Text("Posts")
                                        .font(.caption)
                                }
                                .frame(maxWidth: .infinity)
                                
                                VStack {
                                    Text("\(followers)")
                                        .font(.headline)
                                        .fontWeight(.bold)
                                    Text("Followers")
                                        .font(.caption)
                                }
                                .frame(maxWidth: .infinity)
                                
                                VStack {
                                    Text("\(following)")
                                        .font(.headline)
                                        .fontWeight(.bold)
                                    Text("Following")
                                        .font(.caption)
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .padding(.horizontal)
                            
                            // Follow Button
                            Button(action: toggleFollow) {
                                Text(isFollowed ? "Unfollow" : "Follow")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(isFollowed ? Color.gray : Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(8)
                                    .shadow(radius: 5)
                            }
                            .padding(.horizontal, 20)
                        }
                        .padding(.top, 20)
                        
                        // Divider
                        Divider()
                            .background(Color.white)
                        
                        // Media Grid Section
                        LazyVGrid(columns: columns, spacing: 10) {
                            // Display fetched images
                            ForEach(fetchedImages.indices, id: \.self) { index in
                                if let image = fetchedImages[index] {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 120, height: 120)
                                        .clipped()
                                        .cornerRadius(10)
                                        .shadow(radius: 5)
                                }
                            }
                            
                            // Display fetched video thumbnails
                            ForEach(fetchedVideos.indices, id: \.self) { index in
                                if let videoURL = fetchedVideos[index] {
                                    VideoThumbnailView(videoURL: videoURL)
                                        .frame(width: 120, height: 120)
                                        .cornerRadius(10)
                                        .shadow(radius: 5)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
            }
            .onAppear {
                fetchUserProfile(userID: userID)
            }
        }
    }
    
    // Fetch user profile data from Firestore
    func fetchUserProfile(userID: String) {
        let db = Firestore.firestore()
        db.collection("users").document(userID).getDocument { snapshot, error in
            if let error = error {
                print("Error fetching profile data: \(error.localizedDescription)")
                return
            }
            
            if let data = snapshot?.data() {
                userName = data["username"] as? String ?? "Profile"
                bio = data["bio"] as? String ?? "This user has no bio."
                followers = data["followers"] as? Int ?? 0
                following = data["following"] as? Int ?? 0
                posts = data["posts"] as? Int ?? 0
                
                // Optionally fetch media (images/videos)
                fetchMedia(userID: userID)
            }
        }
    }
    
    // Fetch user media (images/videos)
    func fetchMedia(userID: String) {
        let db = Firestore.firestore()
        db.collection("users").document(userID).collection("media").getDocuments { snapshot, error in
            if let error = error {
                print("Error fetching media: \(error.localizedDescription)")
                return
            }
            
            if let documents = snapshot?.documents {
                for document in documents {
                    if let imageUrl = document["imageURL"] as? String, let url = URL(string: imageUrl) {
                        fetchImage(from: url) { image in
                            fetchedImages.append(image)
                        }
                    }
                    
                    if let videoUrl = document["videoURL"] as? String, let url = URL(string: videoUrl) {
                        fetchedVideos.append(url)
                    }
                }
            }
        }
    }
    
    // Fetch image from URL
    func fetchImage(from url: URL, completion: @escaping (UIImage?) -> Void) {
        URLSession.shared.dataTask(with: url) { data, _, error in
            if let data = data, let image = UIImage(data: data) {
                DispatchQueue.main.async {
                    completion(image)
                }
            } else {
                completion(nil)
            }
        }.resume()
    }
    
    // Toggle follow/unfollow
    func toggleFollow() {
        if isFollowed {
            followers -= 1
        } else {
            followers += 1
        }
        isFollowed.toggle()
        
        // Logic to update Firestore can be added here
    }
}

// Video thumbnail placeholder
struct VideoThumbnailView: View {
    let videoURL: URL
    
    var body: some View {
        ZStack {
            Rectangle()
                .fill(Color.gray)
                .frame(width: 120, height: 120)
                .cornerRadius(10)
                .shadow(radius: 5)
            
            Image(systemName: "video.fill")
                .foregroundColor(.white)
                .font(.system(size: 30))
                .padding(.bottom, 10)
        }
    }
}

// Preview
struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView(
            selectedImages: .constant([UIImage(named: "exampleImage1"), UIImage(named: "exampleImage2")]),
            selectedVideos: .constant([URL(string: "https://example.com/video1.mov"), URL(string: "https://example.com/video2.mov")]),
            userID: "dummyUserID"
        )
    }
}
