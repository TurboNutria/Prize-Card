# Regenerating the App Store images

1. Copy `MarketingData.swift.txt` to `Deckmaster/Shared/Preview/MarketingData.swift` and apply `marketing-data.patch` to `DeckmasterApp.swift`.
2. Run a Debug build with `-DeckmasterMarketingData YES`. It seeds a sample trainer in its own `Application Support/Marketing-v2` store and leaves the real stores alone. Wait for the card index to finish downloading.
3. Capture the screens: iPhone 6.9″ at @3x, iPad 13″ at @2x in dark mode, and the Mac app full screen with `-appTheme classic -AppleAccentColor 4`. Frame them with the Frames app and put them in a `framed/` folder next to `compose/`.
   iPhone Duo sets come from the iOS 27.1 Duo simulator, driven with agent-device `fold` and `orientation`, at the Duo's native sizes. The cover set (`duo-cover/`, 1398×2034) is captured closed in portrait with `screenshot --pixel-density 3`. The tent slide is Table mode with `fold --keyframes` down to about 60°. The open set (`duo-open/`, 2853×2007) has the book spread (`fold half-open` in Chase cards), laptop Table mode (`orientation portrait` + `fold half-open` from Play) and Collection open flat. Frame them with Frames in Night Sky (`iPhone Duo Book Pose` and `iPhone Duo Laptop Pose` named explicitly). The Frames outer-landscape bezel is rotated 180° from the tent posture: rotate the tent capture 180° with `sips -r 180`, frame it, then rotate the framed image back so the camera sits at the bottom right.
4. Run `python3 compose.py iphone|ipad|mac|duo-front|duo-open` to render each set into `out/`. Copy is in `slides.json`.
5. Launch once with `-DeckmasterMarketingCleanup YES` to delete the sample store, then remove the seed from the app again.

Keep the seed under 1,000 cards: under an en_ES region, the collection count shows "1.011".

## Apple Watch

`watch-ultra/` holds raw 422×514 captures from an Apple Watch Ultra 4 simulator, flattened onto black (no alpha). Pair the watch with the Duo simulator and install the watch app *after* the iPhone app, or the iPhone never sees it (`appInstalled: NO`). Thumbnail file transfers don't reach a simulated watch, so copy the iPhone's `Library/Caches/WatchThumbnails/*.jpg` into the watch app's `Application Support/Thumbnails/`.

## Header

`python3 header.py` renders the App Store creative assets from `header.html` for en, es and ca (needs Chrome and ffmpeg):

- `header-3840x1646.png`: product page header (21:9). Safe area 1646×661 at (1097, 493).
- `universal-5244x2950.png`: one asset for header, search results and featuring (16:9). Safe area 1402×962 at (1921, 660).

Add an output folder and `--guides` to draw the safe area on top. Sizes come from Apple's [creative assets specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/creative-assets-specifications). Keep the text and the four illustrated cards inside the safe area: iPhone crops to the centre and puts the back and share buttons on either side of it. The icon, name and subtitle already sit right below the header, so don't repeat them. PNG, no alpha.

## Spanish and Catalan

`es/` and `ca/` hold the same sets for the es-ES and ca product pages (no Mac set yet). The seed names its binders, tournaments and testing session in the app's language, so delete `Marketing-v2/UserData.store` and relaunch between languages (the catalog can stay). The iPhone and Duo run with `-AppleLanguages (es)` / `(ca)`; the iPad and the watch need the simulator's own language changed, so the status bar date and watch UI follow.

Render with `APPLOC=es python3 compose.py <set>` (or `ca`): it reads `slides-es.json` / `slides-ca.json`, framed shots from `framed/<loc>/` and writes to `out/<loc>/`. Keep subtitles to about 60 characters so they stay on one line on the iPad, and titles to two lines.

Table mode on the Duo opens on the testing session; switch it to "League Challenge, next round", pick Lucario Hariyama, 1st, and log a win to match the English shot. The watch shots still need the temporary `-WatchMarketingOpen event` hook in `HomeView` (see the Apple Watch section).
