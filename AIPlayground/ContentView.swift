//
//  ContentView.swift
//  AIPlayground
//
//  Created by Dmytro Ipatii on 28/12/2026.
//

import SwiftUI

struct ContentView: View {
    let appearance: AppearanceSettings

    var body: some View {
        MealPrepRootView(appearance: appearance)
    }
}

#Preview {
    @Previewable @State var appearance = AppearanceSettings()
    ContentView(appearance: appearance)
}
