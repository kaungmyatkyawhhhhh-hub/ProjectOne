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
