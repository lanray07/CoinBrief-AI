import Foundation

enum NotificationReason: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case morningBrief
    case eveningBrief
    case sourceUpdate
    case securityAlert
    case narrativeShift

    var id: String { rawValue }

    var label: String {
        switch self {
        case .morningBrief: L("Morning brief")
        case .eveningBrief: L("Evening brief")
        case .sourceUpdate: L("Source update")
        case .securityAlert: L("Security alerts")
        case .narrativeShift: L("Narrative shifts")
        }
    }
}

struct NotificationRule: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var reason: NotificationReason
    var isEnabled: Bool
    var quietHoursStart: Int
    var quietHoursEnd: Int
    var frequencyCapPerDay: Int

    static let defaults: [NotificationRule] = [
        NotificationRule(id: UUID(), reason: .morningBrief, isEnabled: true, quietHoursStart: 22, quietHoursEnd: 7, frequencyCapPerDay: 1),
        NotificationRule(id: UUID(), reason: .eveningBrief, isEnabled: true, quietHoursStart: 22, quietHoursEnd: 7, frequencyCapPerDay: 1),
        NotificationRule(id: UUID(), reason: .sourceUpdate, isEnabled: true, quietHoursStart: 22, quietHoursEnd: 7, frequencyCapPerDay: 3),
        NotificationRule(id: UUID(), reason: .securityAlert, isEnabled: true, quietHoursStart: 22, quietHoursEnd: 7, frequencyCapPerDay: 4),
        NotificationRule(id: UUID(), reason: .narrativeShift, isEnabled: false, quietHoursStart: 22, quietHoursEnd: 7, frequencyCapPerDay: 2)
    ]
}

