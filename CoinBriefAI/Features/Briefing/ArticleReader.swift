import AVFoundation
import NaturalLanguage
import SwiftUI

@MainActor
final class ArticleReader: ObservableObject {
    @Published private(set) var active: UUID?
    private let synthesizer = AVSpeechSynthesizer()
    private var completion: Task<Void, Never>?

    static func language(for text: String, override: String) -> String {
        if LocalCopy.languages.contains(override) { return override }
        return NLLanguageRecognizer.dominantLanguage(for: text)?.rawValue ?? LocalCopy.current
    }

    static func utterance(_ text: String, language: String) -> AVSpeechUtterance? {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        let code = Self.language(for: text, override: language)
        let tag = ["zh-Hant":"zh-TW", "zh-Hans":"zh-CN"][code] ?? code
        guard let voice = AVSpeechSynthesisVoice(language: tag) else { return nil }
        let speech = AVSpeechUtterance(string: text)
        speech.voice = voice
        return speech
    }

    func start(_ text: String, id: UUID, language: String) -> Bool {
        stop()
        guard let speech = Self.utterance(text, language: language) else { return false }
        active = id
        synthesizer.speak(speech)
        completion = Task { [weak self] in
            repeat {
                try? await Task.sleep(for: .milliseconds(350))
                guard !Task.isCancelled, self?.active == id else { return }
            } while self?.synthesizer.isSpeaking == true
            self?.active = nil
        }
        return true
    }

    func stop() {
        completion?.cancel()
        synthesizer.stopSpeaking(at: .immediate)
        active = nil
    }
}

struct ReadButton: View {
    let title: String
    let summary: String
    @EnvironmentObject private var reader: ArticleReader
    @AppStorage("readingLanguage") private var language = ""
    @State private var id = UUID()
    @State private var unavailable = false
    private var playing: Bool { reader.active == id }

    var body: some View {
        Button {
            if playing { reader.stop() }
            else { unavailable = !reader.start(title + "\n" + summary, id: id, language: language) }
        } label: {
            Label(playing ? L("Stop reading") : L("Read aloud"), systemImage: playing ? "stop.fill" : "speaker.wave.2")
                .labelStyle(.iconOnly)
                .frame(minWidth: 44, minHeight: 44)
        }
        .alert(L("Voice unavailable"), isPresented: $unavailable) { Button(L("Cancel"), role: .cancel) {} }
        .onDisappear { if playing { reader.stop() } }
    }
}
