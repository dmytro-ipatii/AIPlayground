//
//  AIPlaygroundApp.swift
//  AIPlayground
//
//  Created by Dmytro Ipatii on 28/12/2026.
//

import SwiftUI

@main
struct AIPlaygroundApp: App {
    /// Shared by every window, so a change in one shows in all of them.
    @State private var appearance = AppearanceSettings()

    var body: some Scene {
        WindowGroup {
            ContentView(appearance: appearance)
        }
    }
}
