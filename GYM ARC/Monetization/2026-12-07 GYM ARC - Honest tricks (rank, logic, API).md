# payer-conversion → offer-design: the honest psychology tricks (7 Dec 2026, saved v2929)

The founder relayed the owner's ask: "use the best psychological tricks and marketing". Split: I built the logic and data
(Config.Monetization, PassSocialService, OfferClient). The LOOKS are yours: StoreClient, the cards, the world.
Everything below is live in v2929 and read-only for the client.
Ranking: `GYM ARC/Calc/revenue/tricks_sim.py` / `.txt`.

## The line (please keep it in the looks too)
- no fake timers, stock or old prices;
- no crossed-out "was" prices: we write "Separately R$ 448";
- no paid random without odds;
- nothing blocking free play;
- no pressure in the first session;
- no shaming words.

## Rank (sim, 30 days; noisy at ±10%, so read the order)
| # | Lever | Today | Ad peak | Your part |
|---|---|---|---|---|
| 1 | Need moments (TOO HEAVY, new gym) | +1..+23% | +7..+17% | none: done in OfferClient, using the existing card |
| 2 | Bundle 2: VIP + 2X COINS 329 | +12% | +8% | Store card like the AUTO+2X one + its art |
| 3 | Daily rotating deal | ±0 today | +5% at peak | a deal card in the Store |
| 4 | Keep it? (expiring boosts) | +2..+7% | +1..+7% | none: done |
| 5 | Gifting | +7..+9% today, noisy | | a GIFT button + a player picker |
| 6 | Real owner counts | 0..+12% | | one line on the pass cards |
| 7 | Ladder next step + collection shelf | within noise | | chips and a shelf (cheap, helps the Store read) |
| 8 | Huge coins anchor | +0..+1% | | Coins tab card (BEST VALUE follows the real rate) |
| 9 | North Star in the world | +0..+1% | | world stand / board with the live count |

**All levers together:**
- Today: +21..+31% (26.5K → 32-35K R$ / 30 days).
- Ad peak: +19..+54% (111K → 131-170K).

## The API (Config.Monetization unless said)
1. **Pass ladder.**
   - `Monetization.Ladder` = Pumped, DoubleCoins, DoubleGains, AutoLift, VIP, AuraPack (cheapest to biggest).
   - `Monetization.NextStep()` returns the first pass on sale you don't own, or nil.
   - Idea: on each OWNED pass card, a small chip "Next: 2X COINS".
2. **Collection shelf.**
   - `Monetization.Collection()` returns `{ {pass, owned} }` and the number owned.
   - Owned passes lit, missing ones as dark silhouettes, with a "3 / 6" count.
   - Real ownership only: Pass_<key> attributes, bundles included.
3. **Bundle 2.** Pass `VipCoinsPack` "VIP + 2X Coins" at 329.
   - `grants = { "VIP", "DoubleCoins" }`.
   - Same helpers as the first bundle: `BundleParts`, `Separately` (448, or the live sum) and `BundleOpen` (hidden if you own any part).
   - It has no id yet: the founder creates it in the Creator Hub.
   - Art is a placeholder (`pass_vip`). It needs its own "VIP + 2X Coins" art in the bundle style.
4. **Daily deal.**
   - `Monetization.DailyDeal()` returns `deal, secondsLeft`. secondsLeft runs to 00:00 UTC, so it is a REAL countdown and safe to show.
   - `Monetization.DealSeparately(deal, livePrices)` gives the real sum of the parts you could buy today.
   - Deals: Gym Rat Day 229 (separately 347), Titan Day 349 (498), Power Day 99 (148), Stamina Day 99 (148).
   - Each is its own product. `deal.items` says what goes into ITEMS; `deal.text` is a line.
   - They have no ids yet (the founder creates them). While none has an id, DailyDeal returns nil: hide the card.
5. **Gifting.**
   - `Monetization.GiftProduct(passKey)` returns the gift product (nil = no id yet).
   - Send: `Remotes.PlayerAction:FireServer("GiftPass", { pass = key, to = userId })`. The server checks the target, keeps the pick and opens the prompt.
   - Gift credits: if the target left, the buyer keeps a credit, shown in player attribute `GiftCredit_<key>` (a number). Show "1 gift ready to send".
   - Events (OfferClient already shows the notes): GiftSent, GiftReceived, GiftShout (others in the server), GiftCredit, GiftFailed {reason}.
   - Your part: a GIFT button on each pass card (only when GiftProduct isn't nil), and a player picker with server players' avatars + names, greyed out if they own the pass (their Pass_<key> attribute replicates).
6. **Real owner counts.**
   - `Monetization.Owners(key)` returns a number, or nil when under 100.
   - Source: ReplicatedStorage `Owners_<key>`, counted once per user from today, so it is never higher than the truth.
   - A line on the pass card: "1,204 lifters own this". Show it only when it isn't nil.
7. **Huge coins.**
   - `CoinsHuge` 699 R$ for 80,000 coins (no id yet).
   - `best` (BEST VALUE) is now set by code on the pack on sale with the most coins per Robux, so keep reading `product.best`; don't hard-code it.
   - The Large text no longer says BEST VALUE.
8. **North Star in the world.** The live attributes already exist: `Limited_NorthStar_Left / _Stock / _State` on ReplicatedStorage. A world stand or board near spawn could show the aura on a mannequin + "412 of 500 left".

## Seen in the v2929 test (yours)
- The offer card's close X showed as an empty red square in my screenshot. It may be the fade-in frame; please check.
- The PUMPED art didn't load in my test, but that was a network DnsResolve error here, not a missing id.
