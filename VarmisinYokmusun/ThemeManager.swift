//
//  ThemeManager.swift
//  VarmisinYokmusun
//
//  Created by hüseyin tüç on 5.11.2025.
//

import UIKit
import SpriteKit

enum ThemeType: String, CaseIterable {
    case classic = "classic"
    case dark = "dark"
    case blue = "blue"
    case green = "green"
    case purple = "purple"
    case red = "red"
    case gold = "gold"
    case ocean = "ocean"
}

struct Theme {
    let name: String
    let backgroundColor: SKColor
    let topBarColor: SKColor
    let bottomBarColor: SKColor
    let boxColor: SKColor
    let playerBoxColor: SKColor
    let moneyPanelColor: SKColor
    let accentColor: SKColor
    
    static let themes: [ThemeType: Theme] = [
        .classic: Theme(
            name: "Classic",
            backgroundColor: SKColor(red: 0.08, green: 0.06, blue: 0.03, alpha: 1.0),
            topBarColor: SKColor(red: 0.95, green: 0.80, blue: 0.2, alpha: 1.0),
            bottomBarColor: SKColor(red: 0.12, green: 0.1, blue: 0.08, alpha: 0.95),
            boxColor: SKColor(red: 0.75, green: 0.75, blue: 0.78, alpha: 1.0),
            playerBoxColor: SKColor(red: 0.95, green: 0.85, blue: 0.4, alpha: 1.0),
            moneyPanelColor: SKColor(red: 0.45, green: 0.78, blue: 0.98, alpha: 1.0),
            accentColor: SKColor(red: 0.95, green: 0.80, blue: 0.2, alpha: 1.0)
        ),
        .dark: Theme(
            name: "Dark",
            backgroundColor: SKColor(red: 0.05, green: 0.05, blue: 0.05, alpha: 1.0),
            topBarColor: SKColor(red: 0.3, green: 0.3, blue: 0.3, alpha: 1.0),
            bottomBarColor: SKColor(red: 0.15, green: 0.15, blue: 0.15, alpha: 0.95),
            boxColor: SKColor(red: 0.4, green: 0.4, blue: 0.4, alpha: 1.0),
            playerBoxColor: SKColor(red: 0.7, green: 0.7, blue: 0.2, alpha: 1.0),
            moneyPanelColor: SKColor(red: 0.3, green: 0.3, blue: 0.5, alpha: 1.0),
            accentColor: SKColor(red: 0.7, green: 0.7, blue: 0.2, alpha: 1.0)
        ),
        .blue: Theme(
            name: "Ocean Blue",
            backgroundColor: SKColor(red: 0.02, green: 0.1, blue: 0.2, alpha: 1.0),
            topBarColor: SKColor(red: 0.2, green: 0.6, blue: 0.9, alpha: 1.0),
            bottomBarColor: SKColor(red: 0.05, green: 0.2, blue: 0.4, alpha: 0.95),
            boxColor: SKColor(red: 0.3, green: 0.5, blue: 0.7, alpha: 1.0),
            playerBoxColor: SKColor(red: 0.8, green: 0.9, blue: 1.0, alpha: 1.0),
            moneyPanelColor: SKColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1.0),
            accentColor: SKColor(red: 0.2, green: 0.6, blue: 0.9, alpha: 1.0)
        ),
        .green: Theme(
            name: "Forest Green",
            backgroundColor: SKColor(red: 0.05, green: 0.15, blue: 0.05, alpha: 1.0),
            topBarColor: SKColor(red: 0.3, green: 0.8, blue: 0.3, alpha: 1.0),
            bottomBarColor: SKColor(red: 0.1, green: 0.3, blue: 0.1, alpha: 0.95),
            boxColor: SKColor(red: 0.4, green: 0.6, blue: 0.4, alpha: 1.0),
            playerBoxColor: SKColor(red: 0.9, green: 1.0, blue: 0.7, alpha: 1.0),
            moneyPanelColor: SKColor(red: 0.3, green: 0.7, blue: 0.3, alpha: 1.0),
            accentColor: SKColor(red: 0.3, green: 0.8, blue: 0.3, alpha: 1.0)
        ),
        .purple: Theme(
            name: "Royal Purple",
            backgroundColor: SKColor(red: 0.1, green: 0.05, blue: 0.15, alpha: 1.0),
            topBarColor: SKColor(red: 0.7, green: 0.3, blue: 0.9, alpha: 1.0),
            bottomBarColor: SKColor(red: 0.2, green: 0.1, blue: 0.3, alpha: 0.95),
            boxColor: SKColor(red: 0.5, green: 0.3, blue: 0.7, alpha: 1.0),
            playerBoxColor: SKColor(red: 1.0, green: 0.8, blue: 1.0, alpha: 1.0),
            moneyPanelColor: SKColor(red: 0.6, green: 0.3, blue: 0.8, alpha: 1.0),
            accentColor: SKColor(red: 0.7, green: 0.3, blue: 0.9, alpha: 1.0)
        ),
        .red: Theme(
            name: "Fire Red",
            backgroundColor: SKColor(red: 0.15, green: 0.02, blue: 0.02, alpha: 1.0),
            topBarColor: SKColor(red: 0.9, green: 0.3, blue: 0.2, alpha: 1.0),
            bottomBarColor: SKColor(red: 0.3, green: 0.05, blue: 0.05, alpha: 0.95),
            boxColor: SKColor(red: 0.7, green: 0.3, blue: 0.3, alpha: 1.0),
            playerBoxColor: SKColor(red: 1.0, green: 0.7, blue: 0.7, alpha: 1.0),
            moneyPanelColor: SKColor(red: 0.8, green: 0.2, blue: 0.2, alpha: 1.0),
            accentColor: SKColor(red: 0.9, green: 0.3, blue: 0.2, alpha: 1.0)
        ),
        .gold: Theme(
            name: "Golden Luxury",
            backgroundColor: SKColor(red: 0.15, green: 0.1, blue: 0.02, alpha: 1.0),
            topBarColor: SKColor(red: 1.0, green: 0.85, blue: 0.0, alpha: 1.0),
            bottomBarColor: SKColor(red: 0.2, green: 0.15, blue: 0.05, alpha: 0.95),
            boxColor: SKColor(red: 0.8, green: 0.7, blue: 0.3, alpha: 1.0),
            playerBoxColor: SKColor(red: 1.0, green: 0.95, blue: 0.5, alpha: 1.0),
            moneyPanelColor: SKColor(red: 0.9, green: 0.7, blue: 0.1, alpha: 1.0),
            accentColor: SKColor(red: 1.0, green: 0.85, blue: 0.0, alpha: 1.0)
        ),
        .ocean: Theme(
            name: "Deep Ocean",
            backgroundColor: SKColor(red: 0.0, green: 0.08, blue: 0.12, alpha: 1.0),
            topBarColor: SKColor(red: 0.0, green: 0.7, blue: 0.8, alpha: 1.0),
            bottomBarColor: SKColor(red: 0.0, green: 0.15, blue: 0.25, alpha: 0.95),
            boxColor: SKColor(red: 0.2, green: 0.5, blue: 0.6, alpha: 1.0),
            playerBoxColor: SKColor(red: 0.7, green: 0.9, blue: 1.0, alpha: 1.0),
            moneyPanelColor: SKColor(red: 0.0, green: 0.5, blue: 0.7, alpha: 1.0),
            accentColor: SKColor(red: 0.0, green: 0.7, blue: 0.8, alpha: 1.0)
        )
    ]
}

class ThemeManager {
    static let shared = ThemeManager()
    
    var currentThemeType: ThemeType = .classic
    private let userDefaults = UserDefaults.standard
    private let themeKey = "selectedTheme"
    
    private init() {
        loadTheme()
    }
    
    var currentTheme: Theme {
        return Theme.themes[currentThemeType]!
    }
    
    func setTheme(_ themeType: ThemeType) {
        currentThemeType = themeType
        saveTheme()
        NotificationCenter.default.post(name: .themeChanged, object: nil)
    }
    
    private func saveTheme() {
        userDefaults.set(currentThemeType.rawValue, forKey: themeKey)
    }
    
    private func loadTheme() {
        if let themeString = userDefaults.string(forKey: themeKey),
           let themeType = ThemeType(rawValue: themeString) {
            currentThemeType = themeType
        }
    }
}

// MARK: - Notification Extension
extension Notification.Name {
    static let themeChanged = Notification.Name("themeChanged")
}