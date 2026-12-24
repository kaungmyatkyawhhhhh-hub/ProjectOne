# New shop pages BEST, BOOSTS, PACKS: ready offline (gui-modern, 25 Dec 2026)
**Not in the game.** For the first update after the publish. Owner on the drawing: "Yes, build it". Picture: `Monetization/2026-12-25 money swarm/NEW SHOP built, beside the drawing.jpg`.

## Install (only after the coordinator writes that the game is published)
1. The five icons uploaded, ids into `modules/IconArt.luau` (Own: lightning, potion, trainer_add, party, house), `python build.py`. Without ids, icons already in the game stand in (`IconArt.Until`).
2. The money update first (`Patches/2026-12-26 money update (after the publish)`), then `patches/0_modules.luau`, then `patches/13_shop_pages.luau`. Every place it changes was found exactly once in v4914 (read only).
3. Switch `IconShopPages` on, Play on temporary data, phone and PC. Way back: switch off.

## Where it differs from the drawing, and why
- **DNA:** "Chances" is a button beside the price, not a small line. Above the price their finger areas overlapped: a tap on Chances could buy.
- **BOOSTS** scrolls: the six drawn cards first, then coin packs, bigger DNA packs, Aura Rolls, more boosts. The next row peeks out.
- **Starter** shows Roblox's own price: 99 in our config, 79 in the drawing.
- **Trainer** says the next free slot (Spurt 4, 8 or 14), so it changes per player. The orange face stays: it reads at 44 px.
- Fewer bundles left = bigger cards, no hole. Starter bought = Premium Pack in the gold place.

## Rules built in
- Prices and "Apart" come from Roblox. No answer = "Buy", no sum. The sum also goes when a part is off sale or the bundle saves nothing.
- Card numbers come from the configs. Owned = "Owned", no buy button. DNA is hidden where paid random items are restricted.
- Auto Rep's page says "Auto reps earn half the set pay" (still true: `SetPay.AutoShare` 0.5).
- 2X EXP 15 min cannot be bought with over 45 min left: the extra time would be lost.

## The one call
`Shop.Tapped(ctx, entry, "shown" | "card" | "buy")` calls the money session's `OfferLog` with place ShopBest, ShopAuras, ShopBoosts, ShopPacks or ShopPage. With OfferLog in the game the server opens the Robux window; without it the Shop opens it as before. Their off switch hides a card.

## Not checked
- Nothing seen in Studio. The live character on the VIP card is a grey circle offline. The buy path was compiled and read, not run.
- Smallest phone: three short words are 11.9 px, the rest 12 or more.
- The Auras page is the present one and reports taps, but not "shown".

Goal: a shop where a kid sees in 2 seconds what each buy gives, with only true numbers | Check: `test/pages.sh` (63 overlaps in the first run, Chances over Buy among them, now 0; one label, "1 hour" on the Premium Pack, still sits 2.5 to 3.5 px from its edge, left as it is) | Verified by: NOT YET, offline only: coordinator looks at the picture, then a Play after the publish | Buffer: two lines | 3D gate: no 3D
