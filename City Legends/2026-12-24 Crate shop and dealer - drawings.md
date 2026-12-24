# Crate shop and dealer: drawings (24 Dec 2026)

Owner: "Yes, draw them". Pictures only. **Nothing is built in the game, and he has not picked them yet.**

The layouts come from two of the bought packs (CRATES GUI, MERCHANT GUI, see [[New packs 24 Dec]]). Everything is redrawn in our own look: dark panels, gold, green cash, Builder Sans. No pack files or pictures are used.

![[2026-12-24 Drawing - crate shop PC.jpg]]
![[2026-12-24 Drawing - crate shop phone.jpg]]
![[2026-12-24 Drawing - dealer PC.jpg]]
![[2026-12-24 Drawing - dealer phone.jpg]]

## Crate shop
| Part | Where it comes from |
|---|---|
| Basic $90,000, Premium $750,000, their odds, 30% back for a duplicate, Legendary at least every 8 Premium | `src/shared/CrateRules.lua` (owner approved 19 Nov) |
| Skyfreight R$ 399, odds 58 / 32 / 7 / 3, Legendary every 10, no trading | [[2026-11-17 Car economy and Skyfreight crate design]] |
| "?" cars instead of real cars | owner, 17 Nov: keep it curious |
| "Open 5" and its prices (5 x one crate) | **new, my idea** |

Not drawn yet: the odds page behind the ODDS button, the question before spending Robux, the opening scene, the pity line for Hypercar (Premium 20, Skyfreight 100), and what players see in countries where paid random items are not allowed (Skyfreight must be hidden there: `ArePaidRandomItemsRestricted`).

## Dealer ("Night Market")
All of it is a **new idea**: the name, a 3 hour stock, 10% off, "1 left". Normal prices are real: Horizon BNR34 $460,000 (19 Nov economy), Forged Light Wheels $95,000, Flame Tune ECU $250,000 (list prices in `PartData`; a dear car pays more), plate 8F-8899 $310,000 (`Plates.price`).

- Only Local cars, parts and plates. Never Imports: those come from crates only.
- The pack's "Reroll stock for Robux" is left out on purpose: paying for a random new stock would count as a paid random item.
- "1 left" must be true on the server, or it must not be shown.

## Found on the way: real brand names on the R34 wheels
In `build/r34/nisun_r34_fixed.blend` the red brake says a real brake brand, and one wheel spoke has a real tuning brand engraved. I left both out of the drawing. **Not checked: whether they are in the live game's car.** Remove them before the release if they are.

## Not checked
Burmese text in these screens (it is taller and longer), a real phone, and the game itself.

Drawing code: `2026-12-24 Drawing - crate shop and dealer (page.py.txt)`. Its pictures and fonts were in a temporary folder.
