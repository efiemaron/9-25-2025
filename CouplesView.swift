//
//  CouplesView.swift
//  maronApp
//
//  Created by Efiemaron Oparison on 4/12/24.
//

import SwiftUI
import FSCalendar
import CoreLocation // Import CoreLocation for CLLocationCoordinate2D

class DateSelectionManager: ObservableObject {
    struct ScheduledEvent: Identifiable {
        let id = UUID()
        var date: Date
        var eventName: String
        var restaurant: Restaurant // Store restaurant details for the event
    }

    @Published var scheduledEvents: [ScheduledEvent] = []

    // Add a method to add scheduled events
    func addScheduledEvent(_ event: ScheduledEvent) {
        scheduledEvents.append(event)
    }
}

struct CouplesView: View {
    @State private var selectedDate = Date() // Track the selected date
    @State private var selectedEvent: DateSelectionManager.ScheduledEvent? = nil // Track the selected event
    @State private var progressValue = 0.25
    @State private var image: UIImage? = nil
    @State private var videoURL: URL? = nil
    @ObservedObject var dateSelectionManager: DateSelectionManager

    var body: some View {
        NavigationView {
            GeometryReader { geometry in
                ZStack {
                    VStack {
                        Text("Couples Page")
                            .padding()

                        FSCalendarView(selectedEvent: $selectedEvent, selectedDate: $selectedDate, scheduledEvents: dateSelectionManager.scheduledEvents)
                            .padding()
                            .frame(width: geometry.size.width, height: geometry.size.height * 0.45)
                        
                        ProgressBar(progress: progressValue)
                            .padding()
                    }
                    .background(Color(red: 1.0, green: 0.5, blue: 0.4))
                    
                    // Display the full-sized card if an event is selected
                    if let selectedEvent = selectedEvent {
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                ScrollView {
                                    ZStack {
                                        // Use your existing CardView
                                        CardView(image: $image, videoURL: $videoURL, restaurant: selectedEvent.restaurant, dateSelectionManager: dateSelectionManager)
                                            .frame(width: 320, height: 420)
                                            .cornerRadius(15)
                                            .shadow(radius: 5)
                                            .padding()

                                        // Close button in the bottom-right corner
                                        VStack {
                                            Spacer()
                                            HStack {
                                                Spacer()
                                                Button(action: {
                                                    self.selectedEvent = nil // Deselect the event
                                                }) {
                                                    Image(systemName: "xmark.circle.fill")
                                                        .font(.system(size: 30))
                                                        .foregroundColor(.green)
                                                }
                                                .padding([.bottom, .trailing], 10)
                                            }
                                        }
                                    }
                                }
                                Spacer()
                            }
                        }
                        .transition(.move(edge: .bottom)) // Add transition to make it smoother
                        .animation(.easeInOut) // Smooth animation when appearing and disappearing
                    }
                }
            }
        }
        .accentColor(.green)
    }

    struct FSCalendarView: UIViewRepresentable {
        @Binding var selectedEvent: DateSelectionManager.ScheduledEvent? // Selected event should come first
        @Binding var selectedDate: Date
        var scheduledEvents: [DateSelectionManager.ScheduledEvent]

        func makeUIView(context: Context) -> FSCalendar {
            let calendar = FSCalendar(frame: .zero)
            calendar.dataSource = context.coordinator
            calendar.delegate = context.coordinator
            return calendar
        }

        func updateUIView(_ uiView: FSCalendar, context: Context) {
            uiView.select(selectedDate)
            uiView.reloadData()
        }

        func makeCoordinator() -> Coordinator {
            return Coordinator(parent: self)
        }

        class Coordinator: NSObject, FSCalendarDataSource, FSCalendarDelegate, FSCalendarDelegateAppearance {
            var parent: FSCalendarView

            init(parent: FSCalendarView) {
                self.parent = parent
            }

            func calendar(_ calendar: FSCalendar, didSelect date: Date, at monthPosition: FSCalendarMonthPosition) {
                parent.selectedDate = date

                // Find the corresponding event for the selected date and assign it
                if let selectedEvent = parent.scheduledEvents.first(where: { Calendar.current.isDate($0.date, inSameDayAs: date) }) {
                    parent.selectedEvent = selectedEvent
                } else {
                    parent.selectedEvent = nil
                }
            }

            func calendar(_ calendar: FSCalendar, numberOfEventsFor date: Date) -> Int {
                return parent.scheduledEvents.filter { Calendar.current.isDate($0.date, inSameDayAs: date) }.count
            }

            func calendar(_ calendar: FSCalendar, appearance: FSCalendarAppearance, fillDefaultColorFor date: Date) -> UIColor? {
                let events = parent.scheduledEvents.filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
                if !events.isEmpty {
                    return UIColor.green.withAlphaComponent(0.5)
                }
                return nil
            }

            func calendar(_ calendar: FSCalendar, appearance: FSCalendarAppearance, titleDefaultColorFor date: Date) -> UIColor? {
                let events = parent.scheduledEvents.filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
                if !events.isEmpty {
                    return UIColor.white
                }
                return nil
            }
        }
    }

    struct ProgressBar: View {
        var progress: Double
        var body: some View {
            VStack {
                Text("Dates")
                    .font(.caption)
                    .foregroundColor(.gray)
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .foregroundColor(Color.gray.opacity(0.3))
                            .frame(width: geometry.size.width, height: 10)
                            .cornerRadius(5)
                        Rectangle()
                            .foregroundColor(.green)
                            .frame(width: CGFloat(progress) * geometry.size.width, height: 10)
                            .cornerRadius(5)
                    }
                }
            }
        }
    }
}

struct CouplesView_Previews: PreviewProvider {
    static var previews: some View {
        let dateSelectionManager = DateSelectionManager()
        
        // Add a mock event for preview
        let mockRestaurant = Restaurant(
            name: "The Best Diner",
            starRating: 4,
            reviews: ["Great food!", "Excellent service!"],
            operationHours: "9 AM - 10 PM",
            address: "123 Main St",
            phoneNumber: "555-5555",
            reservationsRequired: false,
            busyHours: "6 PM - 9 PM",
            image: "restaurant_image",
            coordinate: CLLocationCoordinate2D(latitude: 40.5576, longitude: -74.2846) // Ensure you import CoreLocation for this
        )
        
        let mockEvent = DateSelectionManager.ScheduledEvent(date: Date(), eventName: "Anniversary Dinner", restaurant: mockRestaurant)
        dateSelectionManager.addScheduledEvent(mockEvent)

        return CouplesView(dateSelectionManager: dateSelectionManager)
    }
}
