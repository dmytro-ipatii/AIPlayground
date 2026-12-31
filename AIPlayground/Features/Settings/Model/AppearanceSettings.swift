//
//  AppearanceSettings.swift
//  AIPlayground
//
//  The appearance chosen in Settings, remembered across launches. Until the
//  first choice the app follows the device. `AIPlaygroundApp` owns the one
//  instance, because the value is only read at init. See
//  `docs/decisions/0002-settings-and-appearance-override.md`.
//

import Foundation
import Observation
import SwiftUI

@Observable
final class AppearanceSettings {
    enum Choice: String {
        case light, dark
    }

    /// The `UserDefaults` key. As a launch argument (`-appearance system`) it
    /// also makes the app ignore a saved choice, because "system" is no `Choice`.
    static let storageKey = "appearance"

    /// `nil` follows the device.
    private(set) var choice: Choice?

    @ObservationIgnored private let defaults: UserDefaults

    /// The only place that reads the saved choice. A launch argument shadows
    /// every later read, so reading again would undo `setDark(_:)`.
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        choice = defaults.string(forKey: Self.storageKey).flatMap(Choice.init)
    }

    /// The scheme to force, or `nil` to follow the device.
    var colorScheme: ColorScheme? {
        switch choice {
        case .light: .light
        case .dark: .dark
        case nil: nil
        }
    }

    /// Whether the app is dark on a device that shows `deviceScheme`.
    func isDark(deviceScheme: ColorScheme) -> Bool {
        (colorScheme ?? deviceScheme) == .dark
    }

    /// Chooses dark or light from now on, and saves the choice.
    func setDark(_ isDark: Bool) {
        let choice: Choice = isDark ? .dark : .light
        self.choice = choice
        defaults.set(choice.rawValue, forKey: Self.storageKey)
    }
}
