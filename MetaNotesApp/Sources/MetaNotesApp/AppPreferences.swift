import Foundation

final class AppPreferences {
    private static let templateURLKey = "templateURL"
    private static let standardShotLogPresetKey = "standardShotLogPreset"
    private static let savedPresetsKey = "savedPresets"

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var templateURL: URL? {
        get { defaults.url(forKey: Self.templateURLKey) }
        set { defaults.set(newValue, forKey: Self.templateURLKey) }
    }

    var standardShotLogPreset: SavedPreset? {
        get {
            guard let data = defaults.data(forKey: Self.standardShotLogPresetKey) else {
                return nil
            }

            return try? JSONDecoder().decode(SavedPreset.self, from: data)
        }
        set {
            guard let newValue else {
                defaults.removeObject(forKey: Self.standardShotLogPresetKey)
                return
            }

            guard let data = try? JSONEncoder().encode(newValue) else { return }
            defaults.set(data, forKey: Self.standardShotLogPresetKey)
        }
    }

    var savedPresets: [SavedPreset] {
        get {
            guard let data = defaults.data(forKey: Self.savedPresetsKey) else {
                return []
            }

            return (try? JSONDecoder().decode([SavedPreset].self, from: data)) ?? []
        }
        set {
            guard let data = try? JSONEncoder().encode(newValue) else { return }
            defaults.set(data, forKey: Self.savedPresetsKey)
        }
    }

}
