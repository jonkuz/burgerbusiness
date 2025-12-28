//
//  FirebaseAuthManager.swift
//  BurgerBusiness
//
//  Created by Jonas on 28.12.25.
//
import SwiftUI
import FirebaseAuth
import FirebaseFirestore

@Observable
class FirebaseAuthManager {
    var currentUser: User?
    var isLoggedIn = false
    var isLoading = false
    var errorMessage: String?
    
    private let auth = Auth.auth()
    private let db = Firestore.firestore()
    
    init() {
        // Check if user is already logged in
        self.currentUser = auth.currentUser
        self.isLoggedIn = currentUser != nil
        
        // Listen for auth state changes
        auth.addStateDidChangeListener { [weak self] _, user in
            self?.currentUser = user
            self?.isLoggedIn = user != nil
        }
    }
    
    // Register new user
    func register(email: String, password: String, username: String) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await auth.createUser(withEmail: email, password: password)
            currentUser = result.user
            isLoggedIn = true
            
            // Set displayName in Firebase Auth
            let changeRequest = result.user.createProfileChangeRequest()
            changeRequest.displayName = username
            try await changeRequest.commitChanges()
            
            // Create initial game data in Firestore with username
            await createInitialGameData(userId: result.user.uid, username: username)
            
            isLoading = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            return false
        }
    }


    
    // Login existing user
    func login(email: String, password: String) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await auth.signIn(withEmail: email, password: password)
            currentUser = result.user
            isLoggedIn = true
            isLoading = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            return false
        }
    }
    
    // Logout
    func logout() {
        do {
            try auth.signOut()
            currentUser = nil
            isLoggedIn = false
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    // Reset password
    func resetPassword(email: String) async -> Bool {
        do {
            try await auth.sendPasswordReset(withEmail: email)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
    
    // Create initial game data for new user
    private func createInitialGameData(userId: String, username: String) async {
        let initialData: [String: Any] = [
            "username": username,
            "email": auth.currentUser?.email ?? "",
            "money": 1000.0,
            "currentDay": 1,
            "totalBurgersSold": 0,
            "currentWeather": "sunny",
            "unlockedBurgers": [],
            "unlockedAdShields": [],
            "purchasedUpgrades": [],
            "dayResults": [],
            "lastModified": Timestamp(date: Date()),
            "createdAt": Timestamp(date: Date())
        ]
        
        do {
            try await db.collection("users").document(userId).setData(initialData)
        } catch {
            print("Error creating initial game data: \(error.localizedDescription)")
        }
    }

}
