import SwiftData
import SwiftUI

@main
struct CoinBriefAIApp: App {
    private let dependencies = AppDependencies.live
    @AppStorage("interfaceLanguage") private var language = ""
    @StateObject private var reader = ArticleReader()
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            RootView()
                .id(language)
                .environmentObject(reader)
                .environment(\.locale, LocalCopy.locale)
                .environment(\.layoutDirection, LocalCopy.isRTL(LocalCopy.current) ? .rightToLeft : .leftToRight)
                .onChange(of: phase) { _, phase in
                    if phase != .active { reader.stop() }
                }
                .environment(\.appDependencies, dependencies)
        }
        .modelContainer(for: [
            SavedStoryRecord.self,
            ReadingHistoryRecord.self,
            UserNoteRecord.self
        ])
    }
}

