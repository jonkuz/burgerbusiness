//
//  BurgerBusinessApp.swift
//  BurgerBusiness
//
//  Created by Jonas on 28.12.25.
//

import SwiftUI
import Firebase

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()
        return true
    }
}

// MARK: - App Entry Point

@main
struct BurgerTycoonApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    var body: some Scene {
        WindowGroup {
            ContentView().background(Color("Brown").ignoresSafeArea())
        }
    }
}
