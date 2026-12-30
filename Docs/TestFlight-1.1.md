# CoinBrief AI 1.1 test plan

The 1.0 submission is separate. Use the 1.1 TestFlight build on an iPhone and an iPad. Record build number, device, OS version, language, steps, expected and actual result. Keep feedback and resulting fixes together. Do not include account details or purchase receipts.

## Device checks

1. Launch with the system language set to French. Switch to German during onboarding. In Profile select Arabic and relaunch. Check tab order, punctuation, source controls and VoiceOver focus. Return to System default.
2. Refresh a live briefing, open a report, save it, change language, and reopen it in Saved. Confirm publisher text and the original link remain unchanged.
3. Tap the speaker in a report, stop midway, then repeat in Saved. Check pronunciation, Bluetooth audio and the effect of the silent switch. Confirm speech stops when leaving the screen or going home. Check a missing voice and change the reading language in Profile. No microphone permission is needed.
4. Run the Sources and Briefing shortcuts from Shortcuts. Check that the selected edition and destination are correct on cold and warm launch.
5. In the TestFlight build, check that the purchase sheet identifies a test environment before confirming. Cancel once, then test monthly and annual separately. Confirm custom feed access and Deep Dive. Relaunch, restore on another device with the same test account, then check expiry. Record any differences from local StoreKit tests.
6. Check the translated renewal terms and price presentation against the Apple sheet. Review error messages, source descriptions, legal text and accessibility labels with fluent speakers before publishing localised listings.

## Automated coverage

The iOS CI workflow runs unit tests and launch/navigation checks. The Store screens workflow captures Sources for all 17 languages on two simulators. The tests verify labels, heading bounds and the presence of an enabled publisher. They do not certify all screens or translations.

The local catalogue generator uses Python, CTranslate2, SentencePiece, sacremoses and subword-nmt with Argos models. Run python Scripts/catalog.py from the repository root on Windows. The two pipe-delimited glossaries override machine drafts. Review changes before publishing. Publisher content is not translated. The system Shortcuts metadata is in English.

Docs/LocalizedListings.tsv contains draft listing fields for CoinBrief AI. Keep the support, privacy and EULA links and verify subscription details for each storefront before publication.
