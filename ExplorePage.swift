//
//  ExplorePage.swift
//  maronApp
//

import SwiftUI
import MapKit
import CoreLocation
import Combine

struct ExplorePage: View {
    @ObservedObject var dateSelectionManager: DateSelectionManager

    // Default to Woodbridge, NJ
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 40.5576, longitude: -74.2846), // Woodbridge, NJ coordinates
        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
    )

    @State private var lastSearchRegion: MKCoordinateRegion? // Track the last region where a search was performed
    @State private var restaurants: [Restaurant] = []
    @State private var selectedRestaurant: Restaurant? = nil // Track the selected restaurant
    @State private var image: UIImage? = nil // Image binding for the CardView
    @State private var videoURL: URL? = nil // Video binding for the CardView
    @StateObject private var locationManager = LocationManager() // Track user’s location

    @State private var showMediaPicker = false // To trigger the media picker for photos/videos
    @State private var searchTimer: Timer? // Timer to trigger search after map movement stops
    private var cancellables = Set<AnyCancellable>() // To store subscriptions

    // Explicit initializer for ExplorePage
    init(dateSelectionManager: DateSelectionManager) {
        self._dateSelectionManager = ObservedObject(initialValue: dateSelectionManager)
    }

    var body: some View {
        ZStack {
            // The map with restaurant annotations
            Map(coordinateRegion: $region, showsUserLocation: true, annotationItems: restaurants) { restaurant in
                MapAnnotation(coordinate: restaurant.coordinate) {
                    VStack {
                        Image(systemName: "mappin.circle.fill")
                            .foregroundColor(.red)
                            .font(.title)
                            .onTapGesture {
                                selectedRestaurant = restaurant
                            }
                        Text(restaurant.name)
                            .font(.caption)
                            .foregroundColor(.primary)
                    }
                }
            }
            .cornerRadius(15)  // Rounded corners for the map
            .padding()
            .onAppear {
                searchForRestaurants()
                if let userLocation = locationManager.lastKnownLocation {
                    region.center = userLocation // Update map to user’s current location
                }
            }
            .onReceive(regionPublisher) { newRegion in
                searchTimer?.invalidate() // Cancel any previous search timer

                // Start a new timer to delay the search until the user stops moving the map
                searchTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: false) { _ in
                    if lastSearchRegion == nil || regionHasChangedSignificantly(from: lastSearchRegion!, to: newRegion) {
                        lastSearchRegion = newRegion
                        searchForRestaurants()
                    }
                }
            }

            // Zoom buttons in the bottom-right corner
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    VStack(spacing: 10) {
                        Button(action: {
                            zoomIn()
                        }) {
                            Text("+")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 30, height: 30) // Square button size
                                .background(Color.green)
                                .cornerRadius(5) // Square corners
                        }

                        Button(action: {
                            zoomOut()
                        }) {
                            Text("-")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 30, height: 30) // Square button size
                                .background(Color.green)
                                .cornerRadius(5) // Square corners
                        }
                    }
                    .padding()
                }
            }

            // Display the full-sized card if a restaurant is selected
            if let selectedRestaurant = selectedRestaurant {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        ScrollView {
                            ZStack {
                                // Full-sized card
                                CardView(image: $image, videoURL: $videoURL, restaurant: selectedRestaurant, dateSelectionManager: dateSelectionManager)
                                    .frame(width: 320, height: 420)
                                    .cornerRadius(15)
                                    .shadow(radius: 5)
                                    .padding()

                                VStack {
                                    HStack {
                                        Spacer()
                                        Button(action: {
                                            showMediaPicker.toggle()
                                        }) {
                                            Image(systemName: "plus.circle.fill")
                                                .font(.system(size: 30))
                                                .foregroundColor(.green)
                                        }
                                        .padding([.top, .trailing], 10) // Align "+" to top-right
                                    }
                                    Spacer()
                                }

                                // Close button in the bottom-right corner
                                VStack {
                                    Spacer()
                                    HStack {
                                        Spacer()
                                        Button(action: {
                                            self.selectedRestaurant = nil // Deselect the restaurant
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .font(.system(size: 30))
                                                .foregroundColor(.green)
                                        }
                                        .padding([.bottom, .trailing], 10) // Align "X" to bottom-right
                                    }
                                }
                            }
                        }
                        Spacer()
                    }
                }
            }
        }
        .background(Color(red: 1.0, green: 0.5, blue: 0.4)) // Matches the background of ContentView
        .edgesIgnoringSafeArea(.bottom)
        .sheet(isPresented: $showMediaPicker) {
            MediaPicker { selectedURL in
                if let videoURL = selectedURL {
                    self.videoURL = videoURL
                    updateRestaurantMedia(image: nil, videoURL: videoURL)
                }
            }
        }

        .navigationTitle("Explore Restaurants")
    }

    var regionPublisher: AnyPublisher<MKCoordinateRegion, Never> {
        Timer.publish(every: 0.5, on: .main, in: .common)
            .autoconnect()
            .map { _ in region }
            .eraseToAnyPublisher()
    }

    func searchForRestaurants() {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = "Restaurant"
        request.region = region

        let search = MKLocalSearch(request: request)
        search.start { response, error in
            guard let response = response else {
                print("Error: \(error?.localizedDescription ?? "Unknown error").")
                return
            }

            self.restaurants = response.mapItems.map { item in
                Restaurant(name: item.name ?? "Unknown", starRating: 0, reviews: [], operationHours: "", address: "", phoneNumber: "", reservationsRequired: false, busyHours: "", image: "", coordinate: item.placemark.coordinate)
            }
        }
    }

    func regionHasChangedSignificantly(from oldRegion: MKCoordinateRegion, to newRegion: MKCoordinateRegion) -> Bool {
        let latDelta = abs(oldRegion.center.latitude - newRegion.center.latitude)
        let lonDelta = abs(oldRegion.center.longitude - newRegion.center.longitude)
        return latDelta > 0.005 || lonDelta > 0.005 // Adjust this value for sensitivity
    }

    func zoomIn() {
        region.span.latitudeDelta /= 2
        region.span.longitudeDelta /= 2
    }

    func zoomOut() {
        region.span.latitudeDelta *= 2
        region.span.longitudeDelta *= 2
    }

    func updateRestaurantMedia(image: UIImage?, videoURL: URL?) {
        guard let selectedRestaurant = selectedRestaurant,
              let index = restaurants.firstIndex(where: { $0.name == selectedRestaurant.name }) else { return }

        if let image = image {
            restaurants[index].image = "Uploaded image"
        }
        if let videoURL = videoURL {
            restaurants[index].reviews.append("Uploaded video: \(videoURL)")
        }
    }
}

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    @Published var lastKnownLocation: CLLocationCoordinate2D?

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        lastKnownLocation = location.coordinate
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Failed to find user's location: \(error.localizedDescription)")
    }
}
