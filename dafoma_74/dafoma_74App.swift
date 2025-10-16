//
//  dafoma_74App.swift
//  Daily Thrive
//
//  Created by Вячеслав on 10/15/25.
//

import SwiftUI

@main
struct DailyThriveApp: App {
    let persistenceController = CoreDataService.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.context)
        }
    }
}
