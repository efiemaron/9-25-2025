//
//  CommunityView.swift
//  maronApp
//
//  Created by Efiemaron Oparison on 11/30/24.
//

import SwiftUI
import FSCalendar

struct CommunityView: View {
    @State private var mealTitle: String = ""
    @State private var mealDate: Date = Date()
    @State private var invitedFollowers: [Follower] = []
    @State private var followers: [Follower] = [
        Follower(name: "John Doe"),
        Follower(name: "Jane Smith"),
        Follower(name: "Alice Johnson")
    ]
    @State private var sentInvitations: [Invitation] = [] // Stores sent invitations
    
    var body: some View {
        NavigationView {
            VStack {
                // Schedule Meals Section
                Form {
                    Section(header: Text("Schedule a Meal")) {
                        TextField("Meal Title", text: $mealTitle)
                        
                        DatePicker("Select Date and Time", selection: $mealDate, displayedComponents: [.date, .hourAndMinute])
                            .datePickerStyle(GraphicalDatePickerStyle())
                    }
                    
                    Section(header: Text("Invite Followers")) {
                        List {
                            ForEach(followers) { follower in
                                HStack {
                                    Text(follower.name)
                                    Spacer()
                                    if invitedFollowers.contains(follower) {
                                        Text("Invited")
                                            .foregroundColor(.green)
                                    } else {
                                        Button(action: {
                                            inviteFollower(follower)
                                        }) {
                                            Text("Invite")
                                                .foregroundColor(.blue)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    Section {
                        Button(action: scheduleMeal) {
                            Text("Schedule Meal")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                        }
                    }
                }
                .navigationTitle("Community")
            }
        }
    }
    
    // Invite Follower Logic
    func inviteFollower(_ follower: Follower) {
        if !invitedFollowers.contains(follower) {
            invitedFollowers.append(follower)
        }
    }
    
    // Schedule Meal Logic
    func scheduleMeal() {
        let invitation = Invitation(
            mealTitle: mealTitle,
            mealDate: mealDate,
            organizer: "You",
            participants: invitedFollowers
        )
        sentInvitations.append(invitation)
        notifyInvitees(invitation)
    }
    
    // Notify Invitees
    func notifyInvitees(_ invitation: Invitation) {
        for follower in invitedFollowers {
            print("Notification sent to \(follower.name) for meal '\(invitation.mealTitle)' on \(invitation.mealDate).")
        }
    }
}

// Follower Model
struct Follower: Identifiable, Equatable {
    let id = UUID()
    let name: String
}

// Invitation Model
struct Invitation: Identifiable {
    let id = UUID()
    let mealTitle: String
    let mealDate: Date
    let organizer: String
    var participants: [Follower]
}

// Invitation View for Invitee
struct InvitationView: View {
    var invitation: Invitation
    @State private var response: String? = nil
    
    var body: some View {
        VStack(spacing: 20) {
            Text("You're invited to a meal!")
                .font(.headline)
            
            Text("Organizer: \(invitation.organizer)")
            
            Text("Meal: \(invitation.mealTitle)")
                .font(.title2)
                .bold()
            
            Text("Date: \(invitation.mealDate.formatted(date: .abbreviated, time: .shortened))")
            
            HStack {
                Button(action: {
                    response = "Accepted"
                }) {
                    Text("Accept")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
                Button(action: {
                    response = "Declined"
                }) {
                    Text("Decline")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            }
            .padding(.top)
            
            if let response = response {
                Text("You have \(response) the invitation.")
                    .foregroundColor(response == "Accepted" ? .green : .red)
            }
        }
        .padding()
    }
}

// Invitee's Calendar
struct InviteeCalendarView: View {
    @State private var invitations: [Invitation] = [
        Invitation(
            mealTitle: "Dinner at Joe's",
            mealDate: Date(),
            organizer: "Alice Johnson",
            participants: []
        )
    ]
    @State private var selectedInvitation: Invitation? = nil

    var body: some View {
        NavigationView {
            VStack {
                List {
                    ForEach(invitations) { invitation in
                        Button(action: {
                            selectedInvitation = invitation
                        }) {
                            HStack {
                                Text(invitation.mealTitle)
                                Spacer()
                                Text(invitation.mealDate, style: .date)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                }
                .navigationTitle("Your Invitations")
            }
            .sheet(item: $selectedInvitation) { invitation in
                InvitationView(invitation: invitation)
            }
        }
    }
}

// Previews
struct CommunityView_Previews: PreviewProvider {
    static var previews: some View {
        CommunityView()
    }
}

struct InviteeCalendarView_Previews: PreviewProvider {
    static var previews: some View {
        InviteeCalendarView()
    }
}
