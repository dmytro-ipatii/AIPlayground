//
//  AppearanceSettingsTests.swift
//  AIPlaygroundTests
//
//  The saved appearance: the device decides until a choice is made, then the
//  choice wins and survives a relaunch. Each test has its own defaults suite.
//

import Foundation
import SwiftUI
import Testing
@testable import AIPlayground

@MainActor
final class AppearanceSettingsTests {
    private let suiteName = "AppearanceSettingsTests.\(UUID().uuidString)"
    private let defaults: UserDefaults

    init() throws {
        defaults = try #require(UserDefaults(suiteName: suiteName))
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: suiteName)
    }

    @Test func followsTheDeviceUntilAChoiceIsMade() {
        let appearance = AppearanceSettings(defaults: defaults)
        #expect(appearance.choice == nil)
        #expect(appearance.colorScheme == nil)
        #expect(appearance.isDark(deviceScheme: .dark))
        #expect(!appearance.isDark(deviceScheme: .light))
        #expect(defaults.string(forKey: AppearanceSettings.storageKey) == nil)
    }

    @Test(arguments: [
        (true, AppearanceSettings.Choice.dark, ColorScheme.dark),
        (false, .light, .light),
    ])
    func aChoiceWinsOverTheDevice(isDark: Bool, choice: AppearanceSettings.Choice, scheme: ColorScheme) {
        let appearance = AppearanceSettings(defaults: defaults)
        appearance.setDark(isDark)
        #expect(appearance.choice == choice)
        #expect(appearance.colorScheme == scheme)
        #expect(appearance.isDark(deviceScheme: .light) == isDark)
        #expect(appearance.isDark(deviceScheme: .dark) == isDark)
    }

    @Test(arguments: [(true, "dark"), (false, "light")])
    func aChoiceIsReloadedFromStorage(isDark: Bool, stored: String) {
        AppearanceSettings(defaults: defaults).setDark(isDark)
        #expect(defaults.string(forKey: "appearance") == stored)
        #expect(AppearanceSettings(defaults: defaults).choice?.rawValue == stored)
    }

    /// "system" is what the `-appearance system` launch argument stores.
    @Test func anUnknownValueFollowsTheDeviceAndCanBeReplaced() {
        defaults.set("system", forKey: AppearanceSettings.storageKey)
        let appearance = AppearanceSettings(defaults: defaults)
        #expect(appearance.choice == nil)

        appearance.setDark(true)
        #expect(appearance.choice == .dark)
        #expect(defaults.string(forKey: AppearanceSettings.storageKey) == "dark")
    }
}
