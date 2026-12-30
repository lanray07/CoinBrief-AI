import Combine
import SwiftUI

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var entitlement: SubscriptionEntitlement = .free
    @Published var products: [SubscriptionProduct] = []

    private var subscriptionService: (any SubscriptionServicing)?

    func configure(subscriptionService: any SubscriptionServicing) {
        if self.subscriptionService == nil {
            self.subscriptionService = subscriptionService
        }
    }

    func load() async {
        guard let subscriptionService else { return }
        entitlement = await subscriptionService.currentEntitlement()
        products = (try? await subscriptionService.products()) ?? []
    }
}

struct ProfileView: View {
    @Environment(\.appDependencies) private var dependencies
    @StateObject private var viewModel = ProfileViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ProfileHeader(entitlement: viewModel.entitlement)
                    LanguageMenu()
                    LanguageMenu(voice: true)

                    SubscriptionSummary(entitlement: viewModel.entitlement)

                    VStack(spacing: 10) {
                        SettingsLinkRow(title: "CoinBrief AI Pro", subtitle: L("Manage subscription and restore purchases."), systemImage: "sparkles", destination: PaywallView())
                        SettingsLinkRow(title: L("Source Library"), subtitle: L("Manage first-party, public-record, and custom feeds."), systemImage: "link", destination: SourcesView())
                        SettingsLinkRow(title: L("Trust Centre"), subtitle: L("Source policy, evidence labels, and automation limits."), systemImage: "checkmark.seal", destination: TrustCentreView())
                            .accessibilityIdentifier("trustCentreLink")
                        SettingsLinkRow(title: L("Notifications"), subtitle: L("Quiet hours, reasons, and frequency caps."), systemImage: "bell", destination: NotificationSettingsView())
                        SettingsLinkRow(title: L("Legal and Safety"), subtitle: L("Research-only terms and disclaimer."), systemImage: "doc.text", destination: LegalDisclosureView())
                    }

                    AccountPrivacyPanel()
                }
                .padding(16)
            }
            .background(CoinBriefTheme.background)
            .navigationTitle(L("Profile"))
            .task {
                viewModel.configure(subscriptionService: dependencies.subscriptionService)
                await viewModel.load()
            }
        }
    }
}

private struct ProfileHeader: View {
    let entitlement: SubscriptionEntitlement

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(CoinBriefTheme.ink)
                Text("CB")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(CoinBriefTheme.cyan)
            }
            .frame(width: 58, height: 58)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text("CoinBrief AI")
                    .font(.title2.weight(.bold))
                Text(entitlement.tier.label)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }
}

private struct SubscriptionSummary: View {
    let entitlement: SubscriptionEntitlement

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(entitlement.isActive ? L("Pro active") : L("Free tier"), systemImage: entitlement.isActive ? "checkmark.circle.fill" : "circle")
                    .font(.headline)
                    .foregroundStyle(entitlement.isActive ? CoinBriefTheme.mint : CoinBriefTheme.secondaryText)
                Spacer()
                if let renewalDate = entitlement.renewalDate {
                    Text(renewalDate.formatted(.dateTime.year().month().day().locale(LocalCopy.locale)))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Text(entitlement.isActive ? L("Custom sources, Deep Dive mode, and the expanded source desk are available.") : L("Free includes the built-in evidence sources, standard briefings, search, and saved research."))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .coinCard()
    }
}

private struct SettingsLinkRow<Destination: View>: View {
    let title: String
    let subtitle: String
    let systemImage: String
    let destination: Destination

    var body: some View {
        NavigationLink(destination: destination) {
            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .foregroundStyle(CoinBriefTheme.cyan)
                    .frame(width: 24)

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.headline)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                Image(systemName: "chevron.forward")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(16)
            .coinCard()
        }
        .buttonStyle(.plain)
    }
}

private struct AccountPrivacyPanel: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: L("Account And Privacy"), subtitle: L("User control points for launch readiness."), systemImage: "person.badge.shield.checkmark")

            Label(L("Export or delete saved data"), systemImage: "square.and.arrow.down")
            Label(L("Manage enabled evidence sources"), systemImage: "slider.horizontal.3")
            Label(L("No advertising or tracking identifiers"), systemImage: "hand.raised")
        }
        .font(.subheadline)
        .padding(16)
        .coinCard()
    }
}

struct LegalDisclosureView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(L("Legal And Safety"))
                    .font(.largeTitle.weight(.bold))

                Text(L("CoinBrief AI provides news, education, and research only. It is not financial, investment, legal, tax, accounting, trading, brokerage, custody, exchange, lending, or staking advice."))
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)

                Text(L("Cryptoassets are volatile and risky. Review original sources and consult qualified professionals before making financial decisions."))
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)

                Link(L("Standard Apple EULA"), destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                    .font(.headline)
            }
            .padding(16)
        }
        .background(CoinBriefTheme.background)
        .navigationTitle(L("Legal"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

#if DEBUG
#Preview {
    ProfileView()
        .environment(\.appDependencies, .preview)
}
#endif

