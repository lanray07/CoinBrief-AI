import Foundation

@main
struct CheckLocaleResolution {
    static func main() {
        precondition(LocalCopy.languages.count == 45)
        for code in LocalCopy.languages {
            precondition(LocalCopy.resolve([code]) == code, code)
            precondition(Locale(identifier: code).localizedString(forIdentifier: code) != nil, code)
        }
        let rtl = LocalCopy.languages.filter(LocalCopy.isRTL)
        precondition(rtl == ["ar", "he", "ur"])
        for (region, language) in ["no-NO":"nb", "pt-PT":"pt-PT", "pt-BR":"pt-BR", "zh-TW":"zh-Hant", "zh-CN":"zh-Hans", "fr-CA":"fr", "is-IS":"en"] {
            precondition(LocalCopy.resolve([region]) == language, region)
        }
        print("45 languages, 7 regional preferences and RTL verified:", rtl)
    }
}
