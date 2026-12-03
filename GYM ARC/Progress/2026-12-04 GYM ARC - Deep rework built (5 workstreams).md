---
date: 2026-12-04
tags: [gymarc, rework, monetization, retention, christmas, systems]
---
# GYM ARC: deep rework, what was built (4 Dec, owner's 5-hour brief)

Owner: "find a million ways to make monetization better ... an hour for game system rework ... christmas update planning & rework ... retention ... everything else". Five plans (read-only research) -> the strongest simple items built in Studio, each checked. Plans:
- [[2026-12-04 GYM ARC - Christmas update review + launch plan]]
- [[2026-12-04 GYM ARC - Everything else (performance, growth, analytics)]]
- [[2026-12-04 GYM ARC - Retention deep plan]]
- [[2026-12-04 GYM ARC - Game system rework plan]]
- [[Monetization/2026-12-04 GYM ARC - Monetization deep dive (100+ ideas, ranked)]] (pending at the time of writing)

## Built (Studio, not published)
**Christmas**
- **Advent days 14 / 21 / 24 fixed:** they named items that don't exist (gave nothing on the biggest days). Now Gingerbread skin / Santa Hat / Frost Titan skin (the cane shop's real ids); already bought = its cane price back (`Config/Advent`, `AdventService.pay`). Xmas skins have no alter gate (checked `Alters.OwnsVariant`).
- **`Xmas_CaneMult` Creator Hub switch** (1-5): earned canes x this, for 2x-cane weekends without a publish (refunds excluded). `LiveConfig.Defaults`, `AdventService.AddCanes`.
- **First Mega Gift each day: +25 canes** (`AdventService.FirstGiftBonus`).

**Analytics**
- The offer whitelist now logs today's cards: AfterSpurt2x, AutoRepTrialEnd, TitanMaxOutFail, TitanLiftOff, Premium / Sticky packs (they would have shown 0). Checked: `Offer_Shown_PremiumSticky` now fires.

**Retention**
- **Come-back gift worth coming back for:** 3,000 coins + 3 trainer rolls (was 500 + 1), window 7 days (was 3), promised at 6 min (was 8).
- **Login calendar:** 100 / **1,000** / 300 / 400 / 500 / 700 / **5,000** (big day 2 and day 7).

**Game systems**
- **The Growth Spurt wall:** a spurt needed all 6 groups at the goal and a full group counted for nothing (a kid who skipped one muscle sat at 83% forever). Now a full group keeps counting to **120%** of its goal (`GrowthSpurts.Overflow = 1.2`, `Share` / `Progress.ready`); perfect play unchanged, `met` still drives GO TRAIN. Unit-checked: 6 at goal = 100%; 5 at goal + 1 short = 95%; strong favourites carry a weak group.
- **Growth Spurts 3 and 4 shorter:** goal levels 35 -> 31 and 37 -> 34 (GS3 was the longest and the live funnel's worst).
- **MAX OUT never gets weaker after growing:** capacity uses at least the level of the best weight already trained on that machine (`MaxOut.Capacity`, `data.machines[id].best`).
- **Free trainer roll at 50% of every spurt bar** (`SpurtMilestoneService`).
- **Duplicate names fixed:** meals "Protein Shake" -> Gym Smoothie, "Coconut Water" -> Coconut Juice (ids kept).

Play check: 0 script errors.

## For the owner (Creator Hub)
- Add the config keys (removes 798 warnings a day): Xmas_CaneMult = 1, plus the existing ones in the launch checklist.
- `notify_key` secret + the "Today's present is ready" notification id (retention plan #12).
- Christmas launch checklist: see the Christmas review note.

**More (same session)**
- **Intro barbell error fixed** (197 a day): never re-parent a destroyed IntroBarbell (`IntroCutscene` lines 1234 / 1285 guarded).
- **Favourite prompt earlier:** Growth Spurt 2 OR 10 minutes of play (not in the tutorial), whichever first, once a session (`FavoriteClient`). 69% of live players never reached Spurt 2, so most were never asked.
- Not fixed: the posing-show warning "player is not a valid member of Player" (90 a day, the show cancels and recovers); cause not found in the obvious places. Next: log `err` with the stack.

**Monetization (from the deep dive, 148 ideas: [[Monetization/2026-12-04 GYM ARC - Monetization deep dive (100+ ideas, ranked)]])**
- **Fairness fix:** TITAN's +10% MAX OUT power does NOT count inside a LIFT-OFF of that lift (paid power in a competition); the LIFT-OFF card sells TITAN's EXP / coins instead. Server + MAX OUT window + shop text.
- **Free 5-minute 2x EXP trial** once per player at Growth Spurt 3 (non-owners): the real pass boost with an end time (`ActionService` GrowthSpurt handler, `BoostService "PassDoubleGains"` untilTime), toast "FREE 2x EXP: 5 MIN!", then one card "Trial over: keep 2x EXP?" (`OfferClient Trial2xEnd`). Saved `settings.exp2xTrialUsed`. The after-spurt 2x card waits while the trial runs. Sim (deep dive): +9-11%.
- **Purchase shout:** a pass bought -> players within 150 studs see "Name got AUTO REP!" (one toast, never in the tutorial; queued behind the top card).
- Already existed (checked): the coin-pack card after any "Not enough coins" (CoinOffer, max once per 2 min).
- New offers are on the analytics list (Trial2xEnd added).

**Needs the owner (Creator Hub), from the deep dive's TOP 10:** Holiday Pass 399 (sim +11-15%, code waits for its id), Restore-a-present 25, Server Boost 99 (coded), Candy Cane packs 49 / 149 / 399, Starter Pack price test 29 vs 49, VIP 299 -> 399 after a VIP perk, "Full Gym" bundle 599, Mega Titan Pack 999, regional pricing on passes, private servers 99/month. Robux trainer rolls (+7-9% in the sim) were left out: the owner said no on 29 Oct.

**More (same session)**
- Friends: +25% gains each (was +10%; `Social.Friends.GainsPer`).
- Posing prize uses the best spurts (an alter or a star = at least the Growth Spurt 6 show; `PosingCompService bestSpurts`).
- Christmas calendar footer names the next big day ("DAY 14: GINGERBREAD SKIN IN 10 DAYS").
- Already existed (checked): the rank-up screen says what the rank gives.
- Wired, waiting for Creator Hub ids: Holiday Pass (key HolidayPass), Candy Cane packs (Canes150/500/1600), Restore a present (Advent.RestoreProduct), Server Boost.

## Still open from the five plans (next, in order)
1. Wire the Creator Hub ids (agent running) + a "GET CANES" button in the Christmas shop + the Holiday Pass card in the Rewards tab.
2. Retention: the locked "tomorrow" present chip on day 1; the come-back card when opening the Roblox menu; the card names the nearest goal.
3. Monetization: bundles + Titan in the Store; dim 2x EXP / AUTO / VIP icons in the boost row (tap = the pass card); one queue for all offer cards; a Creator Hub on/off switch per card; first-purchase bonus.
4. Systems: crews open at Growth Spurt 1. (DONE: MAX OUT button pulses with a NEW tag until the first try, settings.maxOutSeen.)
5. Everything else: posing-show warning (stack), 15 signposts without draw distance, the hidden court's per-frame loops, Coach Dex position at the pull-up bar.
6. Tests: a full launch run (TestLaunchIn), 2 players, a real phone.
7. Owner only: notify_key (an API key: Claude may not create or type keys), publish Sat 15:00 UTC, restart old servers.
