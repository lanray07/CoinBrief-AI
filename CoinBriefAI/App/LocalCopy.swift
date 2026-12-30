import Foundation

enum LocalCopy {
    static let languages = table.keys.sorted()
    static let table: [String: [String: String]] = {
        guard let url = Bundle.main.url(forResource: "Translations", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let result = try? JSONDecoder().decode([String: [String: String]].self, from: data)
        else { return [:] }
        return result
    }()

    static func resolve(_ preferred: [String]) -> String {
        for code in preferred {
            let lang = Locale(identifier: code).language
            guard let base = lang.languageCode?.identifier else { continue }
            if base == "zh" { return lang.script?.identifier == "Hant" ? "zh-Hant" : "zh-Hans" }
            if base == "pt" {
                return lang.region?.identifier == "PT" && languages.contains("pt-PT") ? "pt-PT" : "pt-BR"
            }
            if base == "no", languages.contains("nb") { return "nb" }
            if languages.contains(base) { return base }
        }
        return "en"
    }

    static func isRTL(_ code: String) -> Bool {
        Locale.Language(identifier: code).characterDirection == .rightToLeft
    }

    static var current: String {
        let choice = UserDefaults.standard.string(forKey: "interfaceLanguage") ?? ""
        return languages.contains(choice) ? choice : resolve(Locale.preferredLanguages)
    }

    static var locale: Locale {
        let choice = UserDefaults.standard.string(forKey: "interfaceLanguage") ?? ""
        return choice.isEmpty ? .autoupdatingCurrent : Locale(identifier: current)
    }

    static func hour(_ value: Int) -> String {
        let date = Calendar.current.date(from: DateComponents(hour: value)) ?? Date()
        return date.formatted(.dateTime.hour().minute().locale(locale))
    }
}

func L(_ key: String) -> String {
    LocalCopy.table[LocalCopy.current]?[key] ?? key
}
