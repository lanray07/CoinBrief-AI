# CoinBrief AI 1.1

## What's New (English UK)

Choose your app language during setup or change it in Profile. Arabic, Hebrew and Urdu now use a right-to-left layout.

Tap the speaker on a report or saved item to hear its headline and excerpt while the app is open. Choose a reading voice in Profile or use automatic selection. Available voices depend on your device. Publisher content stays in its original language.

Shortcuts now open Sources or the briefing edition you selected.

## App Review notes

No sign-in is required. CoinBrief AI is a standalone reader for protocol updates and regulatory announcements. Select feeds in Sources, refresh Briefing, open a report to check its publisher and original link, and bookmark it to reopen it in Saved.

For this update, open Profile to select the interface language and reading voice. Open a report or a saved excerpt, tap the speaker, then tap Stop. Speech uses system voices in the foreground only. The app does not record audio, translate publisher text or request background playback. Test Sources and Briefing from Shortcuts.

For optional subscriptions open Profile > CoinBrief AI Pro. Monthly and annual options unlock custom RSS/Atom sources and Deep Dive. Restore Purchases is on the paywall.

## Release checks

- Never use superseded 1.1 build 202612300734. Match the replacement archive number in the upload log to TestFlight and to the selected App Review build.
- Run python Scripts/validate_locales.py and python Scripts/check_gallery.py StoreCaptures/Release-1.1 after extracting both gallery artifacts into the same root.
- Use the matching storefront folder for both device sizes. Preserve existing support, privacy and EULA links, product terms, pricing, availability and automatic release setting. No changes to the earlier 1.0 submission.
- Machine-assisted translations have not been certified by native speakers. Simulator tests do not establish real-device audio or sandbox purchase results. See Docs/TestFlight-1.1.md.
