//
//  AIPlaygroundApp.swift
//  AIPlayground
//
//  Created by Dmytro Ipatii on 28/12/2026.
//

import SwiftUI

@main
struct AIPlaygroundApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                // The design system is light-only for now; remove once the
                // color sets get "Dark" appearances.
                .preferredColorScheme(.light)
        }
    }
}
