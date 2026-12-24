---
tags: [brain, knowledge, monetization]
updated: 2026-11-18
---
# K04 Monetization and economy
Back to [[00 BRAIN]] · Sources: [[Playbook notes - Monetization]], [[Playbook notes - Passes and products catalogue]], [[2026-10-29 GYM ARC Prices - every coin and Robux item]], [[2026-11-09 Galaxy Incremental - Growth plan to 1k CCU (marketing, economy, retention, LiveOps)]]

## Owner's rules
- **Paid random items are allowed only with the odds shown** (owner, 18 Nov; replaces the old "no paid random items" rule). Show the exact % of every result before the player pays, on the button or one tap away; this also counts when Robux buys a currency that is spent on random rolls. Respect PolicyService `ArePaidRandomItemsRestricted` (offer a non-random path where it is restricted).
- No fake timers, no "was" prices, no countdown pressure, never weaken what players own, no paid power in competitions.
- GYM ARC stance: paying players should feel boosts clearly pay off.

## What sells
- The "auto" pass is the hero (GYM ARC: Auto Rep; Galaxy: Auto-Upgrade / Auto Roll). Then ×2 currency, VIP (+25%, trims, tags), slots (+1 Core Slot), a 29-49 R$ Starter Pack after the first big moment, time skips (15/39/99) and small impulse products (Offline ×2 25 R$).
- Offer the right thing at the right moment (small card, never in the tutorial, max once per X minutes). Products buried in tabs sell nothing.
- Fallback prices in game must match Roblox's real price (read GetProductInfo).
- Rewards and coin packs scale with the player's stage ("minutes of income"); cap total multipliers.
- Premium: +10% for Premium players (Premium Payouts pay for their playtime).

## Measuring prices
- Per item: Seen → Prompted → Bought (custom events). Prompt→buy < 3% with many views = overpriced or wrong moment (move the moment first). > 15% and repeat buyers = underpriced (raise on new players only, A/B by UserId). Judge by revenue per 1,000 players, 7-day tests.
- A/B anything risky on half the new players (e.g. GYM ARC Members-Gym offer only after the 2nd VIP "no").

## Real numbers
- GYM ARC: ~50K R$ per 2 weeks (~16.5 lakh MMK), 3,490 R$/day on 9 Nov; VIP Gym raised VIP sales but cut group joins from ~1,000/day to ~150/day.
- Galaxy (alpha): 20 R$/day, 0.31% payers. Goal: 85K R$/day at 1K CCU ≈ 1.5 R$ per DAU.
- 1 R$ spent ≈ 0.7 × $0.0038 = $0.00266 to us.

## From TikTok creators (16 Nov, claims, not verified; from [[Brain/Training inbox]])
- **Sell developer products, not only gamepasses.** A gamepass sells once; a dev product (boosts, spins, characters, skips) can be bought again and again. Spins can be sold too, under the owner's rule above: **show the odds**.

## Catalogue study (7 Dec 2026, GYM ARC; method: [[Brain/Methods/Catalogue fix (monetization)]])
- Low payer % + high spend per payer = a reach / first-buy problem. GYM ARC: 0.24% payers, ~500-600 R$ per payer.
- Roblox features to switch on in Creator Hub: free pass trials (live 2 Dec 2026, off per pass by default), the Shop button (off by default), Roblox-funded discounts (we're paid full price), the Roblox Plus prompt (250 R$/month per new sign-up for 3 months).
- Price optimization needs ~60k transactions / 30 days; median +4%; Roblox: "most creators price too high".
- Top games (7 of 7): offers at the need moment; 6 of 7: a cheap first buy at 39-149 R$ and the free price next to the Robux price.

## Limited items (7 Dec 2026, GYM ARC)
- Only real scarcity:
  - one global stock across all servers (DataStore UpdateAsync record + MemoryStore live copy);
  - the stock is fixed at launch and never raised;
  - sold out = gone, no rerun under a new name;
  - a real end date;
  - look or prestige only, never power (Gym League's limiteds are power: don't copy that).
- **Size the stock to YOUR traffic, not the reference game's.** Expected sales during the window ≈ the right stock. At ~1.5k DAU a 799 R$ aura sells ~7-19 a month: a 2,000 stock is honest but reads as "not scarce". 25 numbered copies run down visibly.
- Reserve a unit before opening the prompt (Roblox can't refund a dev product). Handle receipts idempotently (record the purchase id). For a receipt that finds nothing left, give fallback items, never a copy over the stock.
- Words: "12 / 25 left", "#7 of 25", "Ends 7 Jan". Never "hurry" or "almost gone" (Roblox monetization guidelines, minors).
- Source: `GYM ARC/Monetization/2026-12-07 GYM ARC - Limited items (study, design, sim).md`.
- **Ads + updates (owner, 7 Dec 2026, GYM ARC):** 150 USD of ads once gave 5k+ R$ a day at the peak, then it died after 3 weeks because no updates came. Ads start the wave; weekly updates keep it going. Before an ad push, have the first-buy offers live and the next updates ready.
- **Cash-grab cost (owner, 7 Dec 2026):** the old GYM ARC peak was a cash-grab: it made Robux but lost a lot of like ratio and felt messy, and it died fast. Track the like ratio during every monetization push, and earn the money with honest offers.

## Shop, small purchases, funnels (24 Dec 2026, Myanmar City)
- 12 lessons with their sources: [[2026-12-24 Research - What makes players spend Robux (shop, small purchases, funnels)]]. Shortest form: a pass must fit a 400 Robux wallet; small purchases multiply players and don't replace them; offer something for Robux only from the third "not enough cash", with the free way first; the biggest card sells a dear honest bundle; paint sells nothing; judge by Robux per 1,000 players.
- The simulation is only as good as its guesses. Never call its number an income.
