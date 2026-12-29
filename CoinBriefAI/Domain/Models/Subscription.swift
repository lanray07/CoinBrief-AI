import Foundation

enum SubscriptionTier: String, Codable, Hashable, Sendable {
    case free
    case pro

    var label: String {
        switch self {
        case .free: L("Free")
        case .pro: "Pro"
        }
    }
}

enum ProCapability: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case customSources
    case deepDive
    case extendedSourceDesk

    var id: String { rawValue }

    var label: String {
        switch self {
        case .customSources: L("Add custom RSS and Atom sources")
        case .deepDive: L("Deep Dive brief mode")
        case .extendedSourceDesk: L("Expanded source desk and research queue")
        }
    }
}

struct SubscriptionProduct: Identifiable, Hashable, Sendable {
    let id: String
    let displayName: String
    let displayPrice: String
    let period: String
    let isFamilyShareable: Bool
}

struct SubscriptionEntitlement: Hashable, Sendable {
    var tier: SubscriptionTier
    var isActive: Bool
    var renewalDate: Date?
    var capabilities: Set<ProCapability>

    static let free = SubscriptionEntitlement(
        tier: .free,
        isActive: false,
        renewalDate: nil,
        capabilities: []
    )

    static func pro(renewalDate: Date? = nil) -> SubscriptionEntitlement {
        SubscriptionEntitlement(
            tier: .pro,
            isActive: true,
            renewalDate: renewalDate,
            capabilities: Set(ProCapability.allCases)
        )
    }
}

