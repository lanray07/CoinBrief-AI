import SwiftData
import SwiftUI

struct SavedView: View {
    @Query(sort: \SavedStoryRecord.savedAt, order: .reverse) private var savedRecords: [SavedStoryRecord]
    @State private var selectedCollection = "All"

    private var snapshots: [SavedStorySnapshot] {
        savedRecords.map(SavedStorySnapshot.init(record:))
    }

    private var collections: [String] {
        ["All", "Regulation", "Security", "DeFi", "Offline"]
    }

    private var filteredSnapshots: [SavedStorySnapshot] {
        guard selectedCollection != "All" else { return snapshots }
        if selectedCollection == "Offline" {
            return snapshots.filter(\.isAvailableOffline)
        }
        return snapshots.filter { $0.tags.contains(selectedCollection) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    SectionHeader(
                        title: L("Saved Research"),
                        subtitle: L("Saved excerpts and original links."),
                        systemImage: "bookmark"
                    )

                    Picker("Collection", selection: $selectedCollection) {
                        ForEach(collections, id: \.self) { collection in
                            Text(L(collection)).tag(collection)
                        }
                    }
                    .pickerStyle(.menu)

                    if filteredSnapshots.isEmpty {
                        EmptyStateView(
                            title: L("Nothing saved here"),
                            message: L("Save source-backed stories to build a research queue."),
                            systemImage: "tray"
                        )
                    } else {
                        ForEach(filteredSnapshots) { snapshot in
                            SavedStoryRow(snapshot: snapshot)
                        }
                    }
                }
                .padding(16)
            }
            .background(CoinBriefTheme.background)
            .navigationTitle(L("Saved"))
        }
    }
}

private struct SavedStorySnapshot: Identifiable, Hashable {
    let id: String
    let headline: String
    let summary: String
    let sourceDomain: String
    let sourceURL: URL?
    let savedAt: Date
    let tags: [String]
    let note: String
    let isAvailableOffline: Bool

    init(record: SavedStoryRecord) {
        id = record.storyID
        headline = record.headline
        summary = record.summary
        sourceDomain = record.sourceDomain
        sourceURL = URL(string: record.sourceURL)
        savedAt = record.savedAt
        tags = record.tags
        note = record.note
        isAvailableOffline = record.isAvailableOffline
    }

    init(id: String, headline: String, summary: String, sourceDomain: String, sourceURL: URL?, savedAt: Date, tags: [String], note: String, isAvailableOffline: Bool) {
        self.id = id
        self.headline = headline
        self.summary = summary
        self.sourceDomain = sourceDomain
        self.sourceURL = sourceURL
        self.savedAt = savedAt
        self.tags = tags
        self.note = note
        self.isAvailableOffline = isAvailableOffline
    }
}

private struct SavedStoryRow: View {
    let snapshot: SavedStorySnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(snapshot.headline)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
                if snapshot.isAvailableOffline {
                    Image(systemName: "arrow.down.circle.fill")
                        .foregroundStyle(CoinBriefTheme.mint)
                        .accessibilityLabel(L("Available offline"))
                }
            }

            Text(snapshot.summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            if !snapshot.note.isEmpty {
                Label(snapshot.note, systemImage: "note.text")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack {
                ForEach(snapshot.tags, id: \.self) { tag in
                    Text(L(tag))
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(CoinBriefTheme.violet.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
                }
                Spacer()
                ReadButton(title: snapshot.headline, summary: snapshot.summary)
                if let sourceURL = snapshot.sourceURL {
                    Link(destination: sourceURL) {
                        Image(systemName: "safari")
                            .accessibilityLabel(L("Open original source"))
                    }
                }
                ShareLink(item: snapshot.headline + "\n" + snapshot.summary + "\n" + snapshot.sourceDomain) {
                    Image(systemName: "square.and.arrow.up")
                        .accessibilityLabel(L("Export saved summary"))
                }
            }
        }
        .padding(16)
        .coinCard()
    }
}

#Preview {
    SavedView()
}

