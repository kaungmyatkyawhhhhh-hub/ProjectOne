---
date: 2026-12-04
tags: [gymarc, audit, monetization, revenue-sim]
---
# GYM ARC: system audit + monetization (4 Dec)

Owner: "check the game system rn, change the systems if they are making the players unsatisfied, remove if its severe. add more if NEEDED" and "monetization REALLY REALLY needs to be improved". Owner rule the same day: simple beats complex.

## Data
- **Creator Hub: blocked.** Chrome is signed in as Bloxvin_YT, which has no analytics permission ("No access. Contact the owner"). Snapshot: [[2026-12-04 GYM ARC - Analytics snapshot (system audit)]].
- Readable: like ratio **68%** (74% before 10 Nov), 11 playing, 181,819 visits.
- Last known (vault): 37% of new players gone by 3 min, D1 7.2% (16 Nov); revenue 30 days to 6 Nov **R$45,414** (434 sales): Auto Rep 9,582 (57), VIP 6,506 (32), DNA Tokens x3 4,676 (27), 2x EXP 4,544 (27); spikes only on ad weekends.

## Systems: what was checked
- **Fresh-player play-through (Studio, today's build):** intro 10 s -> control at 15 s; one coach line, one GO button, 4 menu buttons; GO teleports onto the bench; 8 reps; a clean 3-card "What will you train next?" with an auto-pick. No popups stacked, no errors. The first minutes are in good shape after this week's fixes.
- **The 10 Nov like-ratio drop** was a lag / error flood + a broken first walk (note: [[Prompts/2026-11-10 GYM ARC - Why the like ratio fell (74 to 69) + fix prompt]]); both were fixed in Studio but the live game is the older published build, so the like ratio can only recover after the Christmas publish.
- **Remove anything?** No system has evidence of being severe enough to remove without data. The candidates for "too complex" (Run Cards / talents, plate forge, crews, court) need the live funnel + custom events first. Rule kept: remove only with numbers.
- Mid / late: MAX OUT, LIFT-OFF, faster Alter 1 and the simplified plan (rewards stay fixed: owner's 29 Oct rule; weekly record board + cheaper evolutions next) are in [[2026-12-03 GYM ARC - Mid and late game rework plan]].

## Monetization: revenue sim (`GYM ARC/Calc/revenue/`)
Model of the real catalogue, calibrated to the 6 Nov dashboard: earned p50 **R$42.0K** vs real R$45.4K; Auto Rep / VIP / 2x EXP / DNA close to their real sales. **Payer rate ~0.5%** (Roblox's guide: 1-3% typical; under 1% = a weak buy flow / offers rarely seen).

| What-if (one change each) | Earned p50 (p10-p90) | vs base |
|---|---|---|
| Base | 42,001 (30,610-55,865) | - |
| A Retention D1 10% / D7 2.5% | 49,251 | +17% |
| **B the 3 big passes shown at the right moment (x2 looks)** | **63,159 (52,639-81,700)** | **+50%** |
| C a 999 R$ mega bundle | 41,497 | 0 |
| D show the 179-549 bundles in the flow | 42,532 | +1% |
| E starter pack 29 -> 49 | 46,192 | +10% |
| F private servers 100 R$/month | 43,605 | +4% |
| A + B + D | 72,007 (57,642-92,665) | +71% |

Price sweeps (Auto Rep, 2x EXP): flat within noise -> today's prices are fine. Starter pack: higher looked better but noisy; only a real Roblox price test can say.

## Built (Studio, not published)
1. **Auto Rep offer at 60 hand-tapped reps** a session (was 150): the best seller, shown when tapping gets tiring (`MachineClient HAND_OFFER_AT`). Still once a session, never in the tutorial.
2. **After a Growth Spurt: the 2x EXP pass card** ("Grow twice as fast · 2x EXP forever") for players without it; the coin-packs card only for owners (`OfferClient` AfterSpurt2x).
3. VIP at the right moment already existed (tapping a VIP machine without VIP opens the VIP purchase).
Kid check: one small card, an X, gone by itself, once per moment, never in the tutorial or before the calm-offer gate (Spurt 3).

## Needs the owner
- **Analytics access:** sign Chrome into the account that owns the group (or give Bloxvin_YT analytics permission) so the next audit uses real funnels, custom events, payer % and device split.
- Optional price test (Creator Hub > Monetization > price testing): Starter Pack 29 vs 49.
- Optional: private servers 100 R$ (sim +4%).

## Honest limits
The sim is a model calibrated on one 30-day window during ads; the real check is the dashboard 1-2 weeks after the Christmas publish (payer %, Offer_Shown / Offer_Tapped for AfterSpurt2x and AutoRep).
