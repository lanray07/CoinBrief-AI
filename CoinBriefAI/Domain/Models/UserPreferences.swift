import Foundation

enum SummaryMode: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case quickScan
    case standard
    case deepDive

    var id: String { rawValue }

    var label: String {
        switch self {
        case .quickScan: L("Quick Scan")
        case .standard: L("Standard")
        case .deepDive: L("Deep Dive")
        }
    }
}

enum ExperienceLevel: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case beginner
    case experienced

    var id: String { rawValue }

    var label: String {
        switch self {
        case .beginner: L("Beginner")
        case .experienced: L("Experienced")
        }
    }
}

struct UserPreferences: Codable, Hashable, Sendable {
    var summaryMode: SummaryMode
    var experienceLevel: ExperienceLevel
    var quietHoursStart: Int
    var quietHoursEnd: Int
    var wantsBroadenMyView: Bool
    var followedCategories: [StoryCategory]

    static let standard = UserPreferences(
        summaryMode: .standard,
        experienceLevel: .experienced,
        quietHoursStart: 22,
        quietHoursEnd: 7,
        wantsBroadenMyView: true,
        followedCategories: [.market, .regulation, .security, .defi]
    )
}

