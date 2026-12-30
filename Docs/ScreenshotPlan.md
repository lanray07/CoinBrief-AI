# Screenshot Plan

The localisation branch is for QA. Its catalogue is not in the previously uploaded 1.1 binary.

1. Sources: show actual enabled publishers, links and feed controls.
2. Profile: show language and reading voice preferences. Voices depend on iOS availability; article text is not translated.
3. Trust Centre: show the meaning and limits of source verification.

Run `python Scripts/validate_locales.py` from the project root. This compares the bundled catalogue, Info.plist, literal string references and the store gallery. It does not assess fluency. The 45 UI locales map to 50 store locales, sharing English, French and Spanish interface copy within each language. Norwegian uses Bokmal. Publisher names remain unchanged.

Dispatch Store screens on the intended branch. Each simulator exports XCTest attachments and a separate gallery artifact. The target is 3 images per device per store locale (300 images). Review the screenshots for text cut-off, RTL order, correct language and readable typography. Check the exported sizes against [Apple specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/).

To render locally on Windows with Edge and Python Playwright installed, use `python Scripts/gallery.py StoreCaptures/Localized StoreCaptures/Gallery`. Source paths use the device folder and locale, for example `iPhone/fr-Sources.png`. Use `--partial` only for previews. A partial run never certifies a complete listing.

Draft inputs: Argos/CTranslate2 via Scripts/expand.py, IndicTrans2 via Scripts/indic.py with the local model in the indic subfolder and indic-nlp-library, and Croatian in Scripts/hr.json. Both scripts take a model directory; expand.py additionally takes language codes. Scripts/merge_drafts.py takes the same directory and applies Scripts/navigation.tsv and copy corrections. Do not regenerate over reviewed translations. Use the committed JSON for normal builds.

Before release, have fluent speakers review translations, especially purchase, privacy, legal and voice copy. Check Docs/LocalizedListings.tsv and Docs/WhatsNew-1.1.tsv using `python Scripts/check_gallery.py --listings-only`. Do not use new screenshots with an earlier binary lacking the matching interface. Keep the EULA and support links with each published description.

