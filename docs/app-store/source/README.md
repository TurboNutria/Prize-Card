# Regenerating the App Store images

1. Copy `MarketingData.swift.txt` to `Deckmaster/Shared/Preview/MarketingData.swift` and apply `marketing-data.patch` to `DeckmasterApp.swift`.
2. Run a Debug build with `-DeckmasterMarketingData YES`. It seeds a sample trainer in its own `Application Support/Marketing-v2` store and leaves the real stores alone. Wait for the card index to finish downloading.
3. Capture the screens: iPhone 6.9″ at @3x, iPad 13″ at @2x in dark mode, and the Mac app full screen with `-appTheme classic -AppleAccentColor 4`. Frame them with the Frames app and put them in a `framed/` folder next to `compose/`.
4. Run `python3 compose.py iphone|ipad|mac` to render each set into `out/`. Copy is in `slides.json`. `banner.html` renders the 2560×1440 banner with headless Chrome.
5. Launch once with `-DeckmasterMarketingCleanup YES` to delete the sample store, then remove the seed from the app again.

Keep the seed under 1,000 cards: under an en_ES region, the collection count shows "1.011".
