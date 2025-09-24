import SwiftUI
import EventKit
import AVKit

struct CardView: View {
    @ObservedObject var restaurant: Restaurant
    @Binding var image: UIImage?
    @Binding var videoURL: URL?
    
    @State private var offset = CGSize.zero
    @State private var isFlipped = false
    @State private var isPlaying = false
    @State private var isShowingPlanSheet = false
    @State private var showMediaPicker = false
    @State private var newReview: String = ""
    
    @State private var likeCount: Int = 0
    @State private var isLiked = false
    @State private var flashGreen = false
    
    @ObservedObject var dateSelectionManager: DateSelectionManager
    @ObservedObject private var savedCardsManager = SavedCardsManager.shared
    
    @State private var player: AVQueuePlayer?
    @State private var playerLooper: AVPlayerLooper?
    @FocusState private var isReviewFocused: Bool
    
    init(image: Binding<UIImage?>, videoURL: Binding<URL?>, restaurant: Restaurant, dateSelectionManager: DateSelectionManager) {
        self._image = image
        self._videoURL = videoURL
        self.restaurant = restaurant
        self.dateSelectionManager = dateSelectionManager
    }
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            ZStack {
                if isFlipped {
                    flippedContent
                } else {
                    normalContent
                }
            }
            .rotation3DEffect(.degrees(isFlipped ? 0 : 180), axis: (x: 0, y: 1, z: 0)) // Correct the mirrored rotation
            .onTapGesture {
                if !isReviewFocused {
                    withAnimation {
                        isFlipped.toggle()
                    }
                }
            }
            
            likeButton
                .padding([.leading, .bottom], 10)
        }
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(flashGreen ? Color.green : Color.clear, lineWidth: 5)
                .animation(flashGreen ? .easeInOut(duration: 0.3).repeatCount(1, autoreverses: true) : .none)
        )
        .padding()
        .offset(x: offset.width, y: offset.height * 0.4)
        .rotationEffect(.degrees(Double(offset.width / 20)))
        .gesture(
            DragGesture()
                .onChanged { gesture in
                    withAnimation {
                        offset = gesture.translation
                    }
                }
                .onEnded { gesture in
                    withAnimation {
                        if abs(gesture.translation.width) > 150 {
                            stopVideoPlayback()
                            offset = CGSize(width: gesture.translation.width < 0 ? -500 : 500, height: 0)
                        } else {
                            offset = .zero
                        }
                    }
                }
        )
        .sheet(isPresented: $showMediaPicker) {
            MediaPicker { selectedVideoURL in
                if let selectedVideoURL = selectedVideoURL {
                    self.videoURL = selectedVideoURL
                    setupVideoLoop(with: selectedVideoURL)
                }
            }
        }

        .sheet(isPresented: $isShowingPlanSheet) {
            PlanEventView(
                restaurantName: restaurant.name,
                dateSelectionManager: dateSelectionManager,
                scheduleCallback: { date in
                    dateSelectionManager.addScheduledEvent(
                        DateSelectionManager.ScheduledEvent(
                            date: date,
                            eventName: restaurant.name,
                            restaurant: restaurant
                        )
                    )
                }
            )
        }
        .onAppear {
            if let videoURL = videoURL {
                setupVideoLoop(with: videoURL)
            }
        }
    }
    
    // MARK: - Like Button
    var likeButton: some View {
        Button(action: likeAction) {
            HStack {
                Text("\(likeCount)")
                    .font(.caption)
                Image(systemName: isLiked ? "heart.fill" : "heart")
                    .foregroundColor(isLiked ? .red : .gray)
            }
            .padding(5)
            .background(Color.white.opacity(0.8))
            .cornerRadius(10)
        }
    }
    
    func likeAction() {
        if isLiked {
            likeCount -= 1
            isLiked = false
        } else {
            likeCount += 1
            isLiked = true
            flashGreen = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                flashGreen = false
            }
        }
    }
    
    // MARK: - Normal Content
    var normalContent: some View {
        Rectangle()
            .frame(width: 320, height: 420)
            .foregroundColor(Color.white.opacity(0.9))
            .cornerRadius(20)
            .overlay(
                VStack(alignment: .leading, spacing: 10) {
                    if let videoURL = videoURL {
                        videoContent
                    } else if let image = image {
                        Image(uiImage: image)
                            .resizable()
                            .frame(width: 300, height: 400)
                            .scaledToFit()
                            .cornerRadius(15)
                    } else {
                        // Plain white card if no image or video
                        Color.white
                            .cornerRadius(20)
                    }
                }
            )
    }
    
    // MARK: - Flipped Content with Bookmark
    var flippedContent: some View {
        Rectangle()
            .frame(width: 320, height: 420)
            .foregroundColor(Color.white.opacity(0.9))
            .cornerRadius(20)
            .overlay(
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Spacer()
                        // Bookmark Button
                        Button(action: saveCard) {
                            Image(systemName: "bookmark.circle.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.green) // Green bookmark button
                        }
                        .padding()
                    }
                    
                    Text(restaurant.name)
                        .font(.title)
                        .foregroundColor(.black)
                        .padding(.horizontal)
                    
                    HStack {
                        ForEach(1..<6) { index in
                            Image(systemName: index <= restaurant.starRating ? "star.fill" : "star")
                                .resizable()
                                .frame(width: 20, height: 20)
                                .foregroundColor(.green)
                        }
                    }
                    .padding(.horizontal)
                    
                    ScrollView {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(restaurant.reviews, id: \.self) { review in
                                Text(review)
                                    .font(.subheadline)
                                    .foregroundColor(.black)
                                Divider()
                            }
                        }
                        .padding(.horizontal)
                    }
                    .frame(height: 100)
                    
                    VStack {
                        TextField("Add a review...", text: $newReview)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .padding(.horizontal)
                            .focused($isReviewFocused)
                        
                        Button(action: {
                            restaurant.addReview(newReview)
                            newReview = ""
                            isReviewFocused = false
                        }) {
                            Text("Submit")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                        }
                        .padding(.horizontal)
                    }
                    
                    Button(action: { isShowingPlanSheet.toggle() }) {
                        HStack {
                            Image(systemName: "calendar.badge.plus")
                                .foregroundColor(.green)
                            Text("Schedule Visit")
                                .fontWeight(.bold)
                                .foregroundColor(.black)
                        }
                        .padding()
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(8)
                        .padding(.horizontal)
                    }
                }
            )
    }
    
    // MARK: - Save Card
    func saveCard() {
        let savedCard = SavedCard(id: UUID(), name: restaurant.name, image: image)
        savedCardsManager.addCard(savedCard)
        print("Card saved: \(restaurant.name)")
    }
    
    // MARK: - Video Content
    var videoContent: some View {
        ZStack(alignment: .topTrailing) {
            VideoPlayer(player: player)
                .frame(width: 300, height: 400)
                .scaledToFit()
                .cornerRadius(15)
            
            Button(action: toggleVideoPlayback) {
                Image(systemName: isPlaying ? "stop.circle.fill" : "play.circle.fill")
                    .font(.system(size: 30))
                    .foregroundColor(.green)
                    .padding()
            }
            .padding([.top, .leading], 10)
        }
    }
    
    func toggleVideoPlayback() {
        guard let player = player else { return }
        if isPlaying {
            player.pause()
        } else {
            player.play()
        }
        isPlaying.toggle()
    }
    
    func stopVideoPlayback() {
        player?.pause()
        isPlaying = false
    }
    
    func setupVideoLoop(with url: URL) {
        player = AVQueuePlayer()
        let playerItem = AVPlayerItem(url: url)
        playerLooper = AVPlayerLooper(player: player!, templateItem: playerItem)
    }
    
    // MARK: - PlanEventView
    struct PlanEventView: View {
        var restaurantName: String
        var dateSelectionManager: DateSelectionManager
        var scheduleCallback: (Date) -> Void
        
        @State private var selectedDate = Date()
        
        var body: some View {
            VStack {
                DatePicker("Select Date", selection: $selectedDate, displayedComponents: .date)
                    .padding()
                
                Button("Add to Schedule") {
                    scheduleCallback(selectedDate)
                }
                .padding()
            }
        }
    }
}
