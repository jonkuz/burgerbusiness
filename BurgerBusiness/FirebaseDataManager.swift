//
//  FirebaseDataManager.swift
//  BurgerBusiness
//
//  Created by Jonas on 28.12.25.
//
import SwiftUI
import FirebaseFirestore

@Observable
class FirebaseDataManager {
    var gameData: GameData = GameData()
    var isSyncing: Bool = false
    var lastSyncError: String?
    
    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?
    
    // Start listening to user's game data
    func startListening(userId: String) {
        listener?.remove()
        
        listener = db.collection("users").document(userId).addSnapshotListener { [weak self] snapshot, error in
            guard let self = self else { return }
            
            if let error = error {
                self.lastSyncError = error.localizedDescription
                return
            }
            
            guard let snapshot = snapshot, snapshot.exists else {
                // Create initial data if doesn't exist
                Task {
                    await self.saveGameData(userId: userId)
                }
                return
            }
            
            do {
                let data = try snapshot.data(as: GameData.self)  // Remove 'if let'
                DispatchQueue.main.async {
                    self.gameData = data
                    self.lastSyncError = nil
                }
            } catch {
                self.lastSyncError = "Failed to decode game data: \(error.localizedDescription)"
            }
        }
    }

    
    // Stop listening
    func stopListening() {
        listener?.remove()
        listener = nil
    }
    
    // Save game data to Firestore
    func saveGameData(userId: String) async {
        isSyncing = true
        gameData.lastModified = Date()
        
        do {
            try db.collection("users").document(userId).setData(from: gameData)
            lastSyncError = nil
        } catch {
            lastSyncError = "Failed to save: \(error.localizedDescription)"
        }
        
        isSyncing = false
    }
    
    // Save with merge (doesn't overwrite entire document)
    func updateGameData(userId: String, updates: [String: Any]) async {
        isSyncing = true
        
        do {
            try await db.collection("users").document(userId).setData(updates, merge: true)
            lastSyncError = nil
        } catch {
            lastSyncError = "Failed to update: \(error.localizedDescription)"
        }
        
        isSyncing = false
    }
}

// MARK: - Updated Game Manager with Firebase
