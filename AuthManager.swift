//
//  AuthManager.swift
//  maronApp
//
//  Created by Efiemaron Oparison on 3/13/24.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

class AuthManager: ObservableObject {
    @Published var userIsLoggedIn: Bool = false
    @Published var errorMessage: String? = nil
    @Published var profileData: [String: Any]? = nil

    init() {
        checkUserAuthentication()
    }

    // MARK: - Check if a user is already authenticated
    func checkUserAuthentication() {
        Auth.auth().addStateDidChangeListener { _, user in
            DispatchQueue.main.async {
                self.userIsLoggedIn = (user != nil)
                if let user = user {
                    print("User is logged in with ID: \(user.uid)")
                    self.fetchUserProfile()
                } else {
                    print("No user is logged in.")
                    self.profileData = nil
                }
            }
        }
    }

    // MARK: - Log in an existing user
    func login(email: String, password: String, completion: @escaping (Bool, String?) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { _, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(false, error.localizedDescription)
                } else {
                    self.userIsLoggedIn = true
                    self.fetchUserProfile()
                    completion(true, nil)
                }
            }
        }
    }

    // MARK: - Log out the currently authenticated user
    func logout() {
        do {
            try Auth.auth().signOut()
            DispatchQueue.main.async {
                self.userIsLoggedIn = false
                self.profileData = nil
            }
            print("User successfully logged out.")
        } catch let error {
            DispatchQueue.main.async {
                self.errorMessage = "Failed to log out: \(error.localizedDescription)"
                print(self.errorMessage ?? "Unknown error")
            }
        }
    }

    // MARK: - Create a new user with email, password, and username
    func createUser(email: String, password: String, username: String, completion: @escaping (Bool, String?) -> Void) {
        guard !username.isEmpty, username.count <= 17 else {
            completion(false, "Username must be between 1 and 17 characters.")
            return
        }

        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(false, error.localizedDescription)
                } else {
                    if let userID = result?.user.uid {
                        self.createUserProfile(userID: userID, email: email, username: username)
                    }
                    completion(true, nil)
                }
            }
        }
    }

    // MARK: - Create a user profile in Firestore
    private func createUserProfile(userID: String, email: String, username: String) {
        let db = Firestore.firestore()

        let userProfile: [String: Any] = [
            "email": email,
            "username": username,
            "followers": 0,
            "following": 0,
            "posts": 0 // Initialize posts count as 0
        ]

        db.collection("users").document(userID).setData(userProfile) { error in
            if let error = error {
                print("Error creating user profile: \(error.localizedDescription)")
            } else {
                print("User profile created successfully!")
                self.fetchUserProfile()
            }
        }
    }

    // MARK: - Fetch authenticated user's profile from Firestore
    func fetchUserProfile() {
        guard let userID = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()

        db.collection("users").document(userID).getDocument { snapshot, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Error fetching user profile: \(error.localizedDescription)")
                } else if let data = snapshot?.data() {
                    self.profileData = data
                } else {
                    print("User profile document is empty.")
                }
            }
        }
    }
}

struct AuthView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var email = ""
    @State private var password = ""
    @State private var showSignUp = false
    @State private var showAlert = false
    @State private var alertMessage = ""

    var body: some View {
        NavigationView {
            ZStack {
                // Background color
                Color(red: 1.0, green: 0.5, blue: 0.4)
                    .edgesIgnoringSafeArea(.all)

                if authManager.userIsLoggedIn {
                    VStack {
                        if let profile = authManager.profileData {
                            Text("Welcome, \(profile["username"] as? String ?? "User")")
                            Text("Email: \(profile["email"] as? String ?? "")")
                            Text("Followers: \(profile["followers"] as? Int ?? 0)")
                            Text("Following: \(profile["following"] as? Int ?? 0)")
                        } else {
                            Text("Loading profile...")
                        }

                        Button(action: {
                            authManager.logout()
                        }) {
                            Text("Logout")
                                .foregroundColor(.red)
                                .padding()
                                .frame(width: 200)
                                .background(Color.black)
                                .cornerRadius(8)
                        }
                    }
                } else {
                    loginView()
                        .alert(isPresented: $showAlert) {
                            Alert(title: Text("Error"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
                        }
                }
            }
        }
    }

    @ViewBuilder
    func loginView() -> some View {
        VStack(spacing: 20) {
            Text("Welcome")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding()

            TextField("Email", text: $email)
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(8)

            SecureField("Password", text: $password)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(8)

            Button(action: {
                authManager.login(email: email, password: password) { success, error in
                    if !success {
                        alertMessage = error ?? "Unknown error"
                        showAlert = true
                    }
                }
            }) {
                Text("Login")
                    .foregroundColor(.white)
                    .padding()
                    .frame(width: 200)
                    .background(Color.green)
                    .cornerRadius(8)
            }

            Button(action: {
                showSignUp.toggle()
            }) {
                Text("Don't have an account? Sign Up!")
                    .foregroundColor(.white)
            }
        }
        .sheet(isPresented: $showSignUp) {
            SignUpView()
        }
        .padding()
    }
}
