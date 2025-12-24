//
//  InstagramApp.swift
//  Instagram
//
//  Created by Parth Ajmera on 13/12/25.
//

import SwiftUI
internal import CoreData

@main
struct InstagramApp: App {
    
    let persistenceController = PersistenceController.shared
    @State private var isLoggedIn: Bool = UserDefaults.standard.bool(forKey: "isLoggedIn")
    var body: some Scene {
        WindowGroup {
//            ContentView()
            if isLoggedIn {
                HomeScreen(isLoggedIn: $isLoggedIn)
                    .environment(\.managedObjectContext,
                                persistenceController.container.viewContext
                                )
            }
            else {
                LoginScreen(isLoggedIn: $isLoggedIn)
                    .environment(\.managedObjectContext,
                                persistenceController.container.viewContext
                                )
            }
        }
    }
}
