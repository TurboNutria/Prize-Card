# Prize Card

A native Pokémon TCG companion for iPhone, iPad and Mac. Track your collection, build and tune decks, and log every match and tournament, all in one SwiftUI app that syncs through iCloud.

The project and its targets are called **Deckmaster**. The app ships as **Prize Card**.

## Screenshots

### iPhone

<p align="center">
  <img src="docs/screenshots/iphone-home.png" width="260" alt="Home: the collection, decks and play sections">
  <img src="docs/screenshots/iphone-collection.png" width="260" alt="Collection: binders and sets with completion progress">
  <img src="docs/screenshots/iphone-card.png" width="260" alt="Card detail: owned copies per variant and format legality">
</p>

### iPhone Duo

Unfolded, the app shows the sidebar and the detail side by side. Folded, it switches to the compact layout and stays on the same screen.

<p align="center">
  <img src="docs/screenshots/duo-open.png" width="560" alt="iPhone Duo unfolded: sidebar next to the collection">
  <img src="docs/screenshots/duo-closed.png" width="230" alt="iPhone Duo folded: the same collection screen on the outer display">
</p>

### Mac

<p align="center">
  <img src="docs/screenshots/mac-stats.png" width="420" alt="Mac: deck stats with win rate over time, going first vs second, and matchups">
  <img src="docs/screenshots/mac-tournament.png" width="420" alt="Mac: a League Cup with its rounds and final placing">
</p>

## Features

**Collection**
- Browse every English set by era, with completion progress and secret rares counted apart.
- Owned copies are tracked per printing and variant. Binders group cards however you like.
- Add cards by scanning them with the camera (on-device OCR, works with Spanish and other printed languages), or by searching the catalog.

**Decks**
- Standard and Expanded decks, checked against the deck rules (60 cards, 4 copies, ACE SPEC, Radiant).
- Cards you're missing show greyed out, with an owned/needed count.
- Import and export Pokémon TCG Live lists. Start from top community lists on Limitless.
- Choose **Export decklist as PDF** in a deck’s menu to preview, save, print or share a text list with your full name, Play! Pokémon Player ID and birth year. The ID defaults to the one in your profile. Edits stay in the export.
- Accepting a suggestion saves a new deck version, even before the first match. Manual edits to a played list also save a new version.
- Suggestions from Apple Intelligence (Foundation Models), when the device supports it.
- Share a deck as an image, or print proxies at real size.

**Play**
- Log matches (best of three, who went first, opponent archetype, notes), tournaments with rounds and placings, and testing sessions.
- Stats by deck and version: win rate over time, going first vs second, and a matchup table.
- Siri and Shortcuts actions, such as logging a match or reading a deck's record. Decks appear in Spotlight.
- On the Mac, a menu bar extra logs a match without opening the app.

**Platform**
- iPhone, iPad, iPhone Duo and native Mac. English, Spanish and Catalan interface.
- SwiftData with iCloud sync, plus full data export and import.
- No prices or trading: this is a player's tool, not a marketplace.

## Requirements

- Xcode 27 or later
- iOS / iPadOS 26 or later, macOS 26 or later
- The scanner needs a device with a camera. It isn't available in the simulator or on the Mac.

## Getting started

1. Clone the repository and open `Deckmaster.xcodeproj`.
2. Pick the **Deckmaster** scheme and an iOS 27 simulator or My Mac, then run.
3. On first launch the app downloads a light index of the card catalog from [TCGdex](https://tcgdex.dev). Card details and images load on demand and are cached.

To try the app without touching your own data, launch it with `-DeckmasterSampleData YES` (Debug builds only). It opens on an in-memory catalog with a sample deck, matches and tournaments. The shared scheme lists this argument, ready to switch on.

Run the tests with ⌘U, or from the command line:

```bash
xcodebuild test -project Deckmaster.xcodeproj -scheme Deckmaster -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
```

## Architecture

MVVM with a thin domain layer. A view model calls use cases, and a use case calls a repository when it needs data. Views read live SwiftData lists with `@Query`.

```
Deckmaster/
├── App/        App entry, navigation, split view, Mac settings
├── Data/       Contracts, DTOs, network clients (TCGdex, Limitless), SwiftData persistence, repositories
├── Domain/     Models, transformations, use cases
├── Features/   One folder per screen: <Name>View + <Name>ViewModel, subviews in Components/
├── Intents/    App Intents, entities and Spotlight indexing
├── Shared/     Reusable views, styles and helpers
└── Resources/  Assets and String Catalogs
DeckmasterTests/  Unit tests (Swift Testing)
```

Navigation is a `NavigationSplitView` that collapses natively on compact widths, so the sidebar acts as the home screen on iPhone and there is no tab bar. UI strings live in String Catalogs under dotted keys such as `scanner.undo.button`.

## Data sources

- Card data and images: [TCGdex](https://tcgdex.dev)
- Community decklists and archetypes: [Limitless](https://play.limitlesstcg.com)

## Disclaimer

Prize Card is an unofficial fan project. Pokémon and the Pokémon Trading Card Game are trademarks of Nintendo, Creatures and GAME FREAK. Card images belong to their respective owners.
