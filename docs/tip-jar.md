# Prize Card tip jar

Settings → About → Tip the developer offers optional, repeatable tips. No purchase grants access to features. The app displays the localized name and price returned by StoreKit.

## Local testing

Select `DeckmasterTests/Fixtures/Tips.storekit` under Edit Scheme → Run → Options → StoreKit Configuration. The shared scheme leaves this unset so sandbox builds can use App Store Connect. The automated test creates its own local StoreKit session.

Check cancellation, interrupted payments, Ask to Buy and repeat purchases with Xcode’s transaction manager. Approvals received after the sheet closes are finished silently.

## App Store Connect

Create four consumable products for `dev.aurasilos.Deckmaster` and submit them for review. Suggested Spanish storefront prices follow. Use the fixture for suggested localized names and descriptions.

| Product ID | Name | Price |
| --- | --- | --- |
| `deckmaster.tip.coffee` | Buy me a coffee | €1.99 |
| `deckmaster.tip.lunch` | Buy me lunch | €4.99 |
| `deckmaster.tip.generous` | Make my day | €9.99 |
| `deckmaster.tip.super` | Super supporter | €19.99 |

Verify the live product metadata and purchase flow in the sandbox before release. If no products are available, the sheet offers a retry.
