---
tags: [gymarc, monetization, bundle, ads]
updated: 2026-12-07
---
# GYM ARC: the "A + B" bundle, the PUMPED entry pass, and the 300 USD ad push (7 Dec 2026)

Sources:
- [[2026-12-07 GYM ARC - Gym League monetization study]] (gymleague-study worker: 25 passes and 225 products from Roblox's API);
- [[2026-12-07 GYM ARC - Offer and store design study]] (store-design worker).

Gym League is our #1 reference: the owner spent 4k R$ there.

**What Gym League does here:**
- **Entry item:** a PERMANENT pass, "Pumped", for 30 R$ (+20% muscle).
- **Bundle:** "Auto Farmer Pack", AUTO TRAIN + Pumped, 337 R$ against 480 bought separately.
- **Passes stack as a ladder:** +20 / +50 / +100 / +200%.

## Decision
1. **PUMPED pass, 39 R$:**
   - +15% EXP forever;
   - not random, so every player can buy it (unlike the Starter Pack, which restricted players never see);
   - no title (titles were removed 7 Dec);
   - the cheapest permanent thing in the game.

   Why 39 and not 29: the Starter Pack (29, once) stays the best deal, and PUMPED is the permanent step everyone can take.
2. **AUTO + 2X EXP bundle, 349 R$:**
   - one pass that grants both AUTO REP and 2X EXP;
   - the real sum is 249 + 249 = 498, so it's shown as **"Separately 498"** (computed from the parts by `Monetization.Separately`). Never a made-up crossed-out price;
   - offered only to players who own neither part (`Monetization.BundleOpen`), so nobody pays twice.
3. Not now:
   - gift copies of passes;
   - the daily rotating deal;
   - the gym-unlock pack ladder;
   - VIP + 2X COINS as a second bundle.

   Read the first bundle's numbers first.

## Sim (Calc/revenue/bundle_sim.txt; high-ARPPU calibration, 1,469 DAU; wide ranges, read the direction)
| case | revenue vs base, p50 (p10..p90) | payer conversion |
|---|---|---|
| bundle 299 / 349 / 399 | +11% / +8% / +19% (all about -15..+45) | 0.26-0.27% |
| PUMPED 39, no new payers | +7% | **0.30% (x1.23)** |
| PUMPED 39, +15% new would-be payers | +19% | 0.33% |
| PUMPED 39, +30% new would-be payers | +33% | 0.37% |
| PUMPED 29 (+15%) + bundle 349 | +28% (+4..+59) | 0.33% |

- The bundle raises the average purchase; it barely changes how many kids pay.
- **PUMPED is the biggest lever on first-time payers**, the owner's main problem (0.24% pay).

## The 300 USD ad push (owner, 7 Dec: "the DAU rn is before ads")
`Calc/revenue/ads_sim.txt`:
- Plays bought are a guess: 1,000 / 3,000 / 10,000 plays at 0.30 / 0.10 / 0.03 USD a play, spread over 7 days.
- Ad players are guessed to keep playing 20% less than ours.

| case | North Star sold (p10-p50-p90) | sells out? | 30-day earned vs no ads |
|---|---|---|---|
| no ads | 9-13-16 | never | base |
| 1,000 plays | 9-12-18 | never | +2% |
| 3,000 plays | 10-14-16 | never | +8% |
| 10,000 plays | 12-16-20 | never | +31% |
| no ads + PUMPED + bundle | 9-13-18 | never | +18% |
| 3,000 plays + PUMPED + bundle | 9-14-20 | 1 run in 40 (day 27) | +26% |

**Owner's real history (7 Dec):** 150 USD of ads once gave **5k+ R$ a day** at the peak, then it **died after 3 weeks because no updates came**. So ads (plus the Roblox algorithm push they start) bring far more players than the cost-per-play guess above.

Peak case in `ads_sim.txt` (new players x5 for 21 days, matching ~5k R$/day):
- earned ~100K R$ in 30 days (+293% vs no ads);
- with PUMPED + the bundle, ~109K (+330%);
- **North Star sells ~40-57 of 500.**

**Stock (owner decision, 7 Dec):** 500, not 25. "Not below 500": room for the ad push and a hit. It doesn't sell out even at the peak. The card says "At most 500 will ever exist", never "only 500 exist", since only what sells will exist.

**What this means:**
- North Star: 500 copies (owner). Never raise it after launch.
- **Make PUMPED, the bundle and North Star live BEFORE the ads start.** Ad players are new players, and the first-buy items are what can turn them into payers. Ads alone add little revenue unless plays are cheap.
- **Guard rail: the like ratio.** Owner: at that old peak the game "was more cashgrab ... we lost so much like ratio too but we did get robux. and it was messy everywhere"; since then everything was revamped. This time the money must come from honest offers (real stock, the real sum of the parts, no fake timers, nothing pushy) so the like ratio holds. If the like ratio or D1 drops during the push, pull back offer pressure first (fewer cards and pop-ups), not the prices.
- **Keep updates coming every week while the ads run** (the last peak died in 3 weeks without updates).
- After the ads, re-read DAU, payer conversion and the `FirstPurchase` rows (which item and which spurt). A first buy of PUMPED is the signal the entry pass works.

## Built (Studio, see Decisions 7 Dec "bundle + PUMPED")
- `Config.Monetization`: passes Pumped (39) and AutoGainsPack (349, `grants = { "AutoLift", "DoubleGains" }`, `bundle = true`), both with `id = nil` (hidden until the Creator Hub ids are in); `Effects.PumpedGains = 1.15`; `BundleParts` / `Separately` / `BundleOpen`.
- `MonetizationService`: Pumped → BoostService "PassPumped"; `grants` can be a list (bundle → each part); Studio hook `TestGrantPass`.
- The card and placement belong to store-design / offer-design:
  - **PUMPED** is the first Store card (gold/red muscle art), with the line "+15% EXP forever".
  - **Bundle card:** AUTO REP icon + 2X EXP icon with a "+" and each name, "Separately 498", and the green 349 button. Hidden when `BundleOpen` is false.

## Founder (Creator Hub)
Create two game passes, then paste the ids into `Config.Monetization`:
- "Pumped", 39 R$;
- "Auto + 2X EXP", 349 R$.

Also create the North Star dev product (799 R$, managed pricing off). Do all three before the ads.
