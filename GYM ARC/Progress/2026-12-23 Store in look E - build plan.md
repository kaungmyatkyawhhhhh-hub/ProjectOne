---
tags: [gymarc, gui, store]
---
# Store in look E: build plan (gui-modern, 23 Dec)

Read from StoreClient and Config/Monetization in v4715, after money's v4703. **Nothing is built yet.**
Target: `2026-12-23 Store pictures, now and new.jpg` (right side), drawn by the coordinator. The owner has not said yes to its pictures yet.

## How
- One new module, `Shared/UI/GlowStore`, draws the window. StoreClient keeps every rule and hands them over: the item list, tabs, `soldOut`, `owned`, `priceOf`, `itemText`, and `buyPicked`. It is used only when `GlowUI.On("Windows")`.
- A button on a card does what it does today: pick the card, then call `buyPicked`. No second way to buy.

## Must stay the same
| Thing | Rule |
|---|---|
| Tabs | Passes, Cosmetics, Boosts, Bundles; opens on Passes, or Boosts before Growth Spurt 1; a tab with nothing left hides |
| Price | the live Roblox price; Config's price until it arrives |
| North Star | live price only: no price shown until Roblox answers; real number left, end date, SOLD OUT, ENDED, your number |
| Aura Rolls | card opens the Aura Roll window (odds first); hidden where paid random items are restricted |
| Coin packs, DNA, Starter, Premium | hidden while the player is restricted |
| Supplements | card opens the supplement shelf |
| Starter and Premium Pack | lines from `Monetization.StarterLines` and `PremiumPack`; each shows only while its offer is open |
| Christmas Premium | only while the pass is live and not owned |
| Pass bundles | only for a player who owns neither part; "Separately" is the real live sum |
| Daily deal | today's only, with its real countdown |
| DNA token | second price in coins, which goes up each week |
| Skins | Try on (6 seconds), then the Store opens again on that skin; owned opens Items |
| Gift | stays on the item's own page, never on the cards |

## Layout
- PC: one big card (the star, strong glow, big green price), then a grid of calm glass cards: picture, name, one line, price.
- Phone: the big card on the left, two columns that scroll; buttons at least 44 px.
- Tap the picture for the item's own page: full text, Try on, Gift, coin price.
- Owned: dimmed, the word "Owned", last in the list.

## Differences between the target picture and the game
- The picture says "10% faster" on Black Marble. The game says "+10% auto rep". The game's words stay.
- The picture calls the tab "Skins". It also sells auras, so it stays "Cosmetics".
- The picture's card "VIP" on that tab is the Royal aura, which comes with VIP.

## Open
- Pictures: the new 3D ones wait for the owner, and the skins worn in the game don't look like them yet (`Art/StoreRenders/look_e/README.md`). The layout takes its pictures from one table, so it can start with today's pictures and swap later.
