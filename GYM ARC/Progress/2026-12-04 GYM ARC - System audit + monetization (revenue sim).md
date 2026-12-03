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

## Update with REAL data (same day, owner gave analytics access; snapshot [[2026-12-04 GYM ARC - Analytics snapshot (system audit)]])
28 days to 2 Dec (LIVE = the older published build): DAU 3,014 (7d 1,469), session 7.4 min (-12.5%), D1 7.06%, D7 1.36%, D30 0.24%, payer 0.29% (band ~0.5-2.2%), R$48,082 net (passes 26,779, products 21,071), ARPPU 194; phone 49.7% + tablet 36.0% + PC 14.3%, console ~0%; ad players D7 0.23% vs Home 1.97%. Coins: 775M in, 356M out (46%).

**Where players quit:** (1) Growth Spurt 2 -> 3 -> 4 (59.5% of GS2 players never reach GS3; 32% of GS3 starters finish it); (2) 37% gone in 3 min; (3) the first spurt bar loses ~30%; (4) 7-10% before the first machine; (5) D1/D7 below benchmark.
**Offers:** Starter Pack Limited shown 915x/day, tapped 0.2%; Auto Rep card 529x/day, 0.2%; HUD slot 6.3%; SuppPR (record supplement) 14.8%.

### Decisions from the data
- **Auto Rep card back to 150 hand reps** (the 60 from the first sim was wrong: the card nags; Auto Rep sells from the store).
- **Starter Pack pops up 1x a session** (was 3; then only the SHOP's DEAL tag).
- **The GS2-4 wall is already fixed in the unpublished Christmas build** (Phase 2b/2d/2e: beach reps 70->40, GO TRAIN always on, no stamina wall, playtime gifts every 2 min, no paid offers before GS3; 10-minute sim: 15-min stay 43% -> 98%). The live data can only improve after the publish. Re-read the Progression funnel 1 week after.
- **2x EXP card after a spurt: kept** (new moment; the right-moment cards that work today are 6-15% tap).
- **Nothing removed:** no system shows up as a quit point; the quits are pacing + first minutes + session length, all addressed in the Christmas build.
- **Console work: low priority** (~0% of players). Phone + tablet = 86%: test every change on a phone.
- Coin pile-up (46% spent): noted; not a satisfaction signal by itself. Revisit after publish.

### Revenue sim on the real base (`Calc/revenue/gymarc_real_calibrated.json`, `real_whatifs.txt`)
| What-if | Earned p50 / 28 d |
|---|---|
| Real base | 49,056 |
| Publish Christmas build (D1 9.5%, D7 2%, assumed) | 52,387 |
| Starter Pack 1x a session | 46,985 (the sim can't see the dislikes it saves) |
| 2x EXP card after each spurt | 52,661 |
| All of today's build | 53,812 (+10%) |
| + twice the new players (ads / discovery) | 109,338 |
**The biggest money lever is more players** (ads with a game-page video, thumbnails at 4-7% CTR: [[Roblox Playbook/Research notes/2026-12-04 YouTube - AI Roblox dev and revenue (30dev, Tap, Tizzy)/00 INDEX]]), but ad players retain 9x worse than Home players, so publish the retention fixes first.

## Every system, with its real use (28 days to 2 Dec, per day; ~3,000 daily players; live build)
| System | Use per day | Verdict |
|---|---|---|
| Training reps (core) | 797K rep payouts / 28 d | keep (the loop) |
| Trainers (roll, evolve, follow) | 10,626 rolls; biggest coin sink (153M) | keep: the most used system |
| Playtime gifts | 4,786 | keep (Christmas build: every 2 min early) |
| Genetics reroll | 1,495 | keep |
| Progression Road / Future You | 1,178 opened / 1,178 taps | keep |
| Story (bullies, arm wrestling) | 1,790 arm wrestles; 78M coins | keep |
| Body alters | 687 | keep (MAX OUT power per alter added) |
| Profile | 620 | keep |
| Shop | 506 opened; 0.29% pay | keep; offers fixed (see above) |
| Talents / Run Cards | 496 used / 363 picked | keep, watch |
| Posing show | 267 | keep (small, light) |
| Pump Shop skins | 31K buys / 28 d (54M coins) | keep |
| Plate tiers (forge) | 672 buys / 28 d (83M coins) | keep (big coin sink) |
| DNA tokens | 1,187 buys / 28 d | keep |
| Come-back reward | promised 1,259, claimed 212 (17%) | keep |
| Group gift / join | 124 / 116 | keep |
| Like reward | 14 | keep (costs nothing) |
| Hall of Fame | 103 open the choice, 1 enters | keep; almost nobody gets there yet: the fix is the GS2-4 wall, not HoF |
| Crews | no usage event; 121 locked-tile taps | can't judge: add a Crew_Joined event |
| Court (basketball) | hidden | stays hidden |
| MAX OUT / LIFT-OFF | new, not live yet | events added (MaxOut, LiftOff) |

**Locked-tile taps** (players tapping a locked menu button): Trainers 232, Crew 121, Emotes 82, Gear 69, Genetics 46, Inventory 43, Auras 41 a day = frustration in the live build. **Already fixed in the Christmas build** (a new player sees only SHOP / STATS / MUSCLES / MENU; tiles appear when they open).

**Verdict:** no system is severe enough to remove; every system is used. What hurts players is (1) pacing between Growth Spurts 2 and 4, (2) locked tiles and offer popups early, (3) short sessions; all three are changed in the unpublished Christmas build. The two things to watch after the publish: the Progression funnel (GS2 -> GS4) and payer %.

## Removed (owner: "remove annoying systems"), by the real tap data
| Pop-up | Shown / day | Tapped | Now |
|---|---|---|---|
| Starter Pack "limited" window | 915 | 0.2% | **removed** (`StarterPack.PopupsPerSession = 0`, `SecondPopupsPerSession = 0`); sold in the SHOP with its DEAL tag |
| Premium Pack window | (same kind) | - | **removed** (`PremiumPack.PopupAfterMinutes = math.huge`); in the SHOP |
| "Tired of tapping? AUTO REP" card | 529 | 0.2% | **removed** (`MachineClient HAND_OFFER_AT = math.huge`); the AUTO chip on REP stays (3.8%, doesn't interrupt) |
| "Out of shakes" Shake Bundle card | 188 | 0.5% | **removed** (OfferClient ShakeOut returns); in the shop |
Kept (they work or the player asks for them): HUD slot (6.3%), record supplement card (14.8%), stamina card (2.5%), Titan after alter (5.3%), the PLUS row (player taps it), the 2x EXP card after a spurt (new, watch its tap rate). Rule: a pop-up under 1% tapped is nagging; remove it and leave the item in the shop.
Also: Crews now log `Crew_Joined`.

## More monetization (owner: "improve monetization more, we need revenue of the top 10 games")
**Built:** TITAN SERUM (R$149 / 3 for 399, already sold) now also gives **+10% MAX OUT power** (`Config/MaxOut.TitanPower`, server `MaxOutService`, the MAX OUT window shows "(TITAN)"); its card shows at two new moments, each once a session with the TITAN rules (not in the tutorial, not while it runs, the supplement gap): **right after a failed MAX OUT** ("So close! Go TITAN?") and **when a LIFT-OFF is called** ("LIFT-OFF soon: go TITAN?"). Same pattern as the best card today (record supplement, 14.8% tapped). Checked in Play: the card shows after a 9,000 lb fail.

**Model (real base, `Calc/revenue/growth_whatifs.txt`, earned per 28 days):**
| Case | Daily players | Earned (Robux) | ~USD |
|---|---|---|---|
| Real base | 3.2K | 48.9K | 190 |
| Today's build | 3.4K | 55.2K | 214 |
| x2 new players | 6.9K | 108K | 418 |
| x5 new players | 17K | 283K | 1.1K |
| x20 new players | 69K | 1.1M | 4.3K |
| x20 + top-game retention + 3x payers | 143K | 6.9M | 26.8K |
**Honest read:** top-10 games earn millions of USD a month with hundreds of thousands of players online. Revenue = players x money per player; GYM ARC's money per player can roughly double with design, but the other x100-x1000 is players: publish the retention fixes, then grow (game-page video + ads, 100 thumbnails tested for 4-7% CTR, update cadence, a clippable moment), and keep D1/D7 up so Roblox recommends it.

## Auto Rep free trial (owner: "people only know auto train exists from the shop")
Once per player, the first time they get on a machine after Growth Spurt 2 (never in the tutorial, not for owners): **3 minutes of free AUTO REP** (AUTO ON lights up, it lifts and pumps), toast "FREE AUTO REP: 3 MIN!". When it ends: one card **"Trial over: keep AUTO REP? It lifts for you on every machine. Forever."** with the price. Saved as `settings.autoTrialUsed` (PlayerData one-way key). `MachineClient AUTO_TRIAL_SECONDS = 180, AUTO_TRIAL_FROM_SPURT = 2`; card `OfferClient AutoRepTrialEnd`. Tested in Play with a 15 s trial: lifts by itself, then the card.
