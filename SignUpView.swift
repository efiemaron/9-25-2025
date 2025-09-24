//
//  SignUpView.swift
//  maronApp
//
//  Created by Efiemaron Oparison on 3/21/24.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct SignUpView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var email = ""
    @State private var username = ""
    @State private var password = ""
    @State private var verifyPassword = ""
    @State private var showAlert = false
    @State private var alertMessage = ""

    var body: some View {
        ZStack {
            Color(red: 1.0, green: 0.5, blue: 0.4)
                .edgesIgnoringSafeArea(.all)
            VStack(spacing: 20) {
                Text("Sign Up")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding()

                // Email Text Field
                TextField("Email", text: $email)
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)
                    .foregroundColor(.white)
                    .padding()
                    .frame(width: 300)
                    .background(Color.black.opacity(0.2))
                    .cornerRadius(8)

                // Username Text Field
                TextField("Username (max 17 characters)", text: $username)
                    .autocapitalization(.none)
                    .foregroundColor(.white)
                    .padding()
                    .frame(width: 300)
                    .background(Color.black.opacity(0.2))
                    .cornerRadius(8)
                    .onChange(of: username) { newValue in
                        if newValue.count > 17 {
                            username = String(newValue.prefix(17))
                        }
                    }

                // Password Text Field
                SecureField("Password", text: $password)
                    .foregroundColor(.white)
                    .padding()
                    .frame(width: 300)
                    .background(Color.black.opacity(0.2))
                    .cornerRadius(8)

                // Verify Password Text Field
                SecureField("Verify Password", text: $verifyPassword)
                    .foregroundColor(.white)
                    .padding()
                    .frame(width: 300)
                    .background(Color.black.opacity(0.2))
                    .cornerRadius(8)

                // Sign-Up Button
                Button(action: signUp) {
                    Text("Sign Up")
                        .foregroundColor(.white)
                        .padding()
                        .frame(width: 300)
                        .background(Color.green)
                        .cornerRadius(8)
                }

                // Login Navigation
                Button(action: {
                    // Handle navigation back to login if needed
                }) {
                    Text("Already have an account? Log in!")
                        .foregroundColor(.white)
                        .padding()
                }
            }
            .padding(.vertical, 100)
            .padding(.horizontal, 20)
        }
        .navigationBarHidden(true)
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Error"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
        }
    }

    // MARK: - Function to handle user sign-up
    func signUp() {
        guard !email.isEmpty, !username.isEmpty, !password.isEmpty else {
            alertMessage = "Email, Username, and Password cannot be empty."
            showAlert = true
            return
        }

        guard username.count <= 17 else {
            alertMessage = "Username must not exceed 17 characters."
            showAlert = true
            return
        }

        guard password == verifyPassword else {
            alertMessage = "Password and Verify Password do not match."
            showAlert = true
            return
        }

        // Use Firebase to create the user
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let error = error {
                alertMessage = "Error creating user: \(error.localizedDescription)"
                showAlert = true
            } else if let user = result?.user {
                // Add user profile data to Firestore
                let db = Firestore.firestore()
                let userProfile: [String: Any] = [
                    "email": email,
                    "username": username,
                    "followers": 0,
                    "following": 0,
                    "posts": 0
                ]
                db.collection("users").document(user.uid).setData(userProfile) { error in
                    if let error = error {
                        alertMessage = "Error saving profile: \(error.localizedDescription)"
                        showAlert = true
                    } else {
                        alertMessage = "User created successfully. Please log in."
                        showAlert = true
                    }
                }
            }
        }
    }
}

// MARK: - Preview
struct SignUpView_Previews: PreviewProvider {
    static var previews: some View {
        SignUpView().environmentObject(AuthManager())
    }
}
