//
//  ContentView.swift
//  BurgerBusiness
//
//  Created by Jonas on 28.12.25.
//
import SwiftUI


struct ContentView: View {
    @State private var authManager = FirebaseAuthManager()
    @State private var dataManager = FirebaseDataManager()
    @State private var gameManager = GameManager()
    
    var body: some View {
        Group {
            if authManager.isLoggedIn, let userId = authManager.currentUser?.uid {
                NavigationStack {
                    TabView {
                        DayPreparationView(gameManager: gameManager)
                            .tabItem {
                                Label("Vorbereitung", systemImage: "cart.fill")
                            }
                        
                        StatsView(gameManager: gameManager)
                            .tabItem {
                                Label("Verkäufe", systemImage: "chart.bar.fill")
                            }
                        
                        SkillTreeView(gameManager: gameManager)
                            .tabItem {
                                Label("Forschung", systemImage: "star.fill")
                            }
                    }.tint(Color("Cheese"))
                        .navigationTitle("\(authManager.currentUser?.displayName ?? "Dein")'s Burger Business").navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            if dataManager.isSyncing {
                                HStack(spacing: 5) {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                    Text("Syncing...")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        
                        ToolbarItem(placement: .topBarTrailing) {
                            Menu {
                                Button(role: .destructive, action: {
                                    dataManager.stopListening()
                                    authManager.logout()
                                }) {
                                    Label("Ausloggen", systemImage: "arrow.right.square")
                                }
                            } label: {
                                Image(systemName: "person.circle").foregroundColor(Color("Cheese"))
                            }
                        }
                    }
                }
                .onAppear {
                    dataManager.startListening(userId: userId)
                    gameManager.initialize(dataManager: dataManager, userId: userId)
                }
                .onChange(of: dataManager.gameData) { _, newData in
                    gameManager.loadFromFirebase()
                }
            } else {
                LoginView(authManager: authManager)
            }
        }
    }
}
