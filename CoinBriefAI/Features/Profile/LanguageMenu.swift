import SwiftUI

struct LanguageMenu: View {
    var voice = false
    @AppStorage("interfaceLanguage") private var language = ""
    @AppStorage("readingLanguage") private var readingLanguage = ""

    var body: some View {
        let title = voice ? L("Reading voice") : L("Language")
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.subheadline.bold())
            Picker(title, selection: voice ? $readingLanguage : $language) {
                Text(voice ? L("Automatic") : L("System default")).tag("")
                ForEach(LocalCopy.languages, id: \.self) { code in
                    Text(Locale(identifier: code).localizedString(forIdentifier: code) ?? code).tag(code)
                }
            }
            .pickerStyle(.menu)
            .accessibilityIdentifier(voice ? "readingLanguage" : "interfaceLanguage")
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
