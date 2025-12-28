//
//  LoginView.swift
//  BurgerBusiness
//
//  Created by Jonas on 28.12.25.
//
import SwiftUI

struct LoginView: View {
    @Bindable var authManager: FirebaseAuthManager
    
    @State private var email = ""
    @State private var password = ""
    @State private var username = "" // Add username field
    @State private var isRegistering = false
    @State private var showForgotPassword = false
    @State private var resetEmail = ""
    @State private var showResetAlert = false
    
    var body: some View {
        VStack(spacing: 30) {
            Text("🍔 Dein Burger Business")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            VStack(spacing: 15) {
                // Show username field only when registering
                if isRegistering {
                    TextField("Name", text: $username)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.none)
                        .textContentType(.username)
                }
                
                TextField("Email", text: $email)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
                
                SecureField("Password", text: $password)
                    .textFieldStyle(.roundedBorder)
                    .textContentType(isRegistering ? .newPassword : .password)
            }
            .padding(.horizontal)
            
            if let error = authManager.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            if authManager.isLoading {
                ProgressView()
            }
            
            VStack(spacing: 10) {
                Button(action: handlePrimaryAction) {
                    Text(isRegistering ? "Registieren" : "Login")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(canSubmit ? Color.blue : Color.gray)
                        .cornerRadius(10)
                }
                .disabled(!canSubmit || authManager.isLoading)
                
                Button(action: {
                    isRegistering.toggle()
                    username = "" // Clear username when switching modes
                }) {
                    Text(isRegistering ? "Du hast schon einen Account? Login" : "Noch keinen Account? Registrieren")
                        .font(.subheadline)
                        .foregroundColor(Color("Cheese"))
                }
                
                if !isRegistering {
                    Button(action: { showForgotPassword = true }) {
                        Text("Password vergessen?")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding()
        .alert("Password zurücksetzen", isPresented: $showForgotPassword) {
            TextField("Email", text: $resetEmail)
            Button("Abbrechen", role: .cancel) { }
            Button("Link senden") {
                Task {
                    let success = await authManager.resetPassword(email: resetEmail)
                    if success {
                        showResetAlert = true
                    }
                }
            }
        }
        .alert("Passwort zurücksetzen", isPresented: $showResetAlert) {
            Button("OK") { }
        } message: {
            Text("Passwort reset link wurde an \(resetEmail) versendet.")
        }
    }
    
    var canSubmit: Bool {
        let baseValid = !email.isEmpty && !password.isEmpty && password.count >= 6
        if isRegistering {
            return baseValid && !username.isEmpty && username.count >= 3
        }
        return baseValid
    }
    
    func handlePrimaryAction() {
        Task {
            if isRegistering {
                _ = await authManager.register(email: email, password: password, username: username)
            } else {
                _ = await authManager.login(email: email, password: password)
            }
        }
    }
}
