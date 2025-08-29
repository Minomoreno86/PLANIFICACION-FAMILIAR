//
//  PLANIFICACION_FAMILIARApp.swift
//  PLANIFICACION FAMILIAR
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import SwiftUI
import SwiftData

@main
struct PLANIFICACION_FAMILIARApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
