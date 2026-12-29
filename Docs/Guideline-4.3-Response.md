# Guideline 4.3 And 4.2.6 Response Draft

Reference draft for build 202612291855. The version's review notes contain a shorter account. Verify ownership and asset statements before sending this longer draft separately.

Hello App Review,

Thank you for the opportunity to clarify CoinBrief AI. The app is a standalone product conceived, designed, developed, branded, and submitted by me as the account holder. It was not created for a client and is not a repackaged commercial template. I have also made substantial product changes since the reviewed build so the app's original research workflow is clear in the binary.

1. **What the app does and the problem it solves**

CoinBrief AI is a source-controlled research reader for crypto protocol, security, and regulatory information. Users manage a library of RSS and Atom sources, refresh a live briefing, search and filter the resulting reports, inspect an evidence record for each item, save reports locally, and reopen the publisher's original page. Each evidence record retains the publisher, publication time, source type, excerpt, and original URL. The app solves the problem of losing provenance when information from many crypto sources is condensed into a generic headline feed. It does not execute transactions, track a portfolio, predict prices, or recommend trades.

2. **Intended users**

The intended users are technically curious crypto participants, protocol developers, compliance and policy researchers, security professionals, and readers who follow primary-source updates but do not want trading signals. They need to review protocol announcements, public regulatory records, technical research, and security disclosures while retaining a direct path back to the evidence.

3. **Market gap**

Many crypto apps focus on prices, portfolios, trading, or a publisher-controlled news stream. CoinBrief AI instead gives the user control over the source library and makes provenance part of the reading workflow. Users can enable or disable built-in first-party and public-record feeds, add their own RSS or Atom feeds with Pro, see automatic non-investment topic/risk classifications, inspect the evidence fields beside every brief, and retain the original source link in saved research. The distinguishing value is a user-controlled evidence desk, not another price tracker or anonymous AI-news feed.

4. **Beta testing**

I did not conduct an external beta before the original submission, so I have no external tester feedback to cite. Following App Review's feedback, I inspected the original experience and replaced sample stories with live feeds and a source library. For the replacement revision, nine unit tests and one launch UI test passed on an iOS simulator. These included feed parsing, subscription copy and summary grounding checks. They do not establish sandbox purchase or physical device coverage.

5. **Standalone product or suite**

CoinBrief AI is a standalone product. It is not one member of a reskinned suite and has its own product scope, data model, navigation, branding, source-management workflow, StoreKit products, and repository.

6. **Whether it belongs inside another app on the account**

No other app on my developer account provides this source-controlled crypto evidence workflow. CoinBrief AI cannot be delivered as an in-app purchase or content pack in another app without placing an unrelated research product inside a product with a different purpose and audience.

7. **Code, frameworks, or assets shared with other apps on the account**

CoinBrief AI shares no proprietary code, UI templates, design assets, or content libraries with another app on my developer account. Standard Apple frameworks are used, including SwiftUI, SwiftData, StoreKit 2, Foundation, App Intents, and UserNotifications.

8. **Codebase, SDK, or content library shared with third-party apps**

The app does not share a codebase, commercial template, SDK, or proprietary content library with any third-party app. It uses standard Apple frameworks and reads user-selected RSS/Atom documents over URLSession. Feed entries remain attributed and link to the publisher's original page. The source-library management, feed parser, evidence model, classification, caching, saved-research workflow, StoreKit integration, and interface were implemented specifically for CoinBrief AI.

9. **Client, partner, or third-party ownership**

The app was not created for a client, partner, or other content provider. I own and developed the product concept, code, visual identity, copy, and App Store submission. It is submitted under my developer account because I am the product owner and content/workflow provider. It was not produced from a commercialized template or submitted on behalf of another party.

For review, no sign-in is required. Open Sources to inspect the live source library, return to Briefing and refresh, open a report to inspect its Evidence record and Verify sections, then save it and open Saved to confirm the excerpt and original link remain attached.

Kind regards,
Olanrewaju Bankole
