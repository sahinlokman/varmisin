import Foundation

class LocalizationManager {
    static let shared = LocalizationManager()
    
    private var bundle: Bundle = Bundle.main
    
    // Supported languages
    enum Language: String, CaseIterable {
        case turkish = "tr"
        case english = "en"
        
        var displayName: String {
            switch self {
            case .turkish:
                return "Türkçe"
            case .english:
                return "English"
            }
        }
        
        var localizedDisplayName: String {
            switch self {
            case .turkish:
                return "Türkçe"
            case .english:
                return "English"
            }
        }
    }
    
    private init() {
        // Load saved language or use device language
        if let savedLanguage = UserDefaults.standard.string(forKey: "selectedLanguage"),
           let language = Language(rawValue: savedLanguage) {
            setLanguage(language)
        } else {
            // Use device language as default
            let preferredLanguage = Locale.current.language.languageCode?.identifier ?? "en"
            let defaultLanguage = Language(rawValue: preferredLanguage) ?? .english
            setLanguage(defaultLanguage)
        }
    }
    
    func setLanguage(_ language: Language) {
        guard let path = Bundle.main.path(forResource: language.rawValue, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            print("⚠️ Could not find bundle for language: \(language.rawValue)")
            // Fallback to Base.lproj if language not found
            self.bundle = Bundle.main
            UserDefaults.standard.set(language.rawValue, forKey: "selectedLanguage")
            UserDefaults.standard.synchronize()
            // Post notification to update UI
            NotificationCenter.default.post(name: .languageChanged, object: nil)
            return
        }
        
        print("✅ Successfully loaded bundle for language: \(language.rawValue) from path: \(path)")
        self.bundle = bundle
        UserDefaults.standard.set(language.rawValue, forKey: "selectedLanguage")
        UserDefaults.standard.synchronize()
        
        // Post notification to update UI
        NotificationCenter.default.post(name: .languageChanged, object: nil)
    }
    
    func getCurrentLanguage() -> Language {
        let languageCode = UserDefaults.standard.string(forKey: "selectedLanguage") ?? "en"
        return Language(rawValue: languageCode) ?? .english
    }
    
    func localizedString(for key: String) -> String {
        return bundle.localizedString(forKey: key, value: nil, table: nil)
    }
    
    func localizedString(for key: String, arguments: CVarArg...) -> String {
        let format = localizedString(for: key)
        return String(format: format, arguments: arguments)
    }
}

// Extension for easy access
extension String {
    var localized: String {
        return LocalizationManager.shared.localizedString(for: self)
    }
    
    func localized(arguments: CVarArg...) -> String {
        return LocalizationManager.shared.localizedString(for: self, arguments: arguments)
    }
}

// Notification name
extension Notification.Name {
    static let languageChanged = Notification.Name("languageChanged")
}