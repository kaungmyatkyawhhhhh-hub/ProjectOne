---
tags: [gymarc, progress, onboarding]
---
# Unlock pacing: the first 10 minutes (15 Dec 2026)

Source: [[2026-12-15 ChatGPT mechanics review (unbiased)]] "Follow-up". Owner OK 15 Dec: "ok sure do it all except for cutting genes".

## What changes
| Area | Before | Now |
|---|---|---|
| Early growth spurts (`Config.GrowthSpurts` requiredLevel GS1..6) | 9 / 20 / 31 / 34 / 41 / 47 | 8 / 13 / 26 / 38 / 49 / 60. GS7+ untouched (GS25 still ~28 h). Heights untouched. |
| Early stamina (`Config.Stamina.Pacing`) | cost x0.5 refill 10 until GS2, x0.9 to GS4 | x0.35 refill 6 until GS2, x0.6 refill 8 to GS4, x0.8 to GS6, x1.0 after. Waits GS1-4: 0/6/10/14% (were 8-27%). |
| Feature gates (`Config.Guides` Locks / TabLocks) | most open early | see schedule below. Locked = hidden (tiles, top pills, world prompts for this player only, goal cards, event cards). |
| NEW toast | none (gameplay toasts muted) | one LOADLINE banner "New · Arm wrestling unlocked" (graphite clipped panel, chalk ID strip), 2.6 s, top centre, through the moment gate (`UnlockGateClient`). |
| Store offers | 180 s session floor + calm until GS3 | also no offers until 10 min total playtime or while the tutorial runs (`Onboarding.NoOffersFirstSeconds = 600`), LiftBoost slab 600 s, side offer card from 10 min (was 8). Store button always works. |
| First bar | POWER BAR 2,500 | 600 (with the money session), so the first upgrade lands at ~5 min |
| Next goal card | trainer / boss / spurt | after GS2 shows the next ladder opponent ("NEXT OPPONENT · GO ARM WRESTLE"); boss card only once arm wrestling is open. |

## Schedule (version B, real minutes ≈ 1.3 x model + 0.7)
| Feature | Gate | ~When |
|---|---|---|
| Lifting, growth, cash | always | 0:00 |
| Poses, Arm wrestling (Benny in the tutorial) | GS1 | 2:30 |
| Items, Gear | GS2 + 150 reps | 5:20 |
| First ladder opponent (Twig) | GS2 card | 6-7 min |
| Trainers (free roll) | GS3 | 9-10 min |
| Daily quests | GS4 | ~14 min |
| Crew | GS5 | ~17 min (Coral, tier 1 boss ★9) |
| Events (Advent, Mega Lift, Blizzard, pass pill) | GS6 | ~21 min |
| Genetics, Auras, Supplements (Pump Shop, coconut) | GS7 | ~33 min |
| PvP, advanced gear | GS9 | ~70 min |
| Advanced trainers, harder bosses | existing spurt gates (agency pools, ladder tiers) | 3-5 h |

**Existing players keep everything:** saves with `meta.firstJoin` before `Guides.NewRulesFrom` (16 Dec 2026 00:00 UTC) use each lock's `legacy` rule (the old one, or always open).

## Kid sim (impatient-kid-sim, calibrated to the real funnel: 64% reach GS1)
Code: `GYM ARC/Calc/unlock_pacing_kidsim.py`, results `unlock_pacing_kidsim_results.txt`.
| version (median patience) | 2 min | 5 min | 7 min | 10 min | 15 min | mean min |
|---|---|---|---|---|---|---|
| LIVE v3958 | 97 | 64 | 59 | 8 | 0 | 6.1 |
| Unlock pacing | 99 | 76 | 42 | 42 | 11 | 8.6 |
| **B: + GS2 at level 13 (shipped)** | 99 | 76 | 76 | 47 | 11 | 9.3 |
It's a model; the real check is the onboarding funnel after the update.

Saved **v3995** (Edit, not Play-tested, not published). Backup `ServerStorage.UnlockPacing_Before15Dec`.

## Watch out
- The grandfather cutoff is 16 Dec 2026 00:00 UTC (`Guides.NewRulesFrom`). If the publish is much later, players who start between the cutoff and the publish get the new (later) unlocks on their next join. Move the date to the publish day if that matters.
- Prompts are switched off locally while a feature is locked (arm-wrestle / boss tables, Pump Shop + clerk + coconut stand, trainer desk + boards, aura stand). If a prompt is created somewhere untagged it stays on.

## Not done here (other sessions)
- Story bosses as ★9 tier capstones: already so (Coral/Dante/Hank/Magnus/Onyx rung 9); Benny stays the tutorial boss (arm-ladder session told).

## Owner test list (not Play-tested by me)
1. New save: only lift prompts + growth until GS1; NEW banner at GS1 (poses, arm wrestling) and GS2 (items, gear).
2. No store popup / LiftBoost slab in the first 10 min; Store button still opens.
3. Pump Shop / coconut / trainer desk / aura stand prompts don't show until their unlock.
4. Old save: everything still there.
5. GS1 at ~2.5 min, GS2 at ~5 min with normal lifting.

## Layered goals check (owner 15 Dec: "grind for days, weeks, months ... not bored or tired")
Code: `Calc/layered_goals_sim.py` (run with play hours a day), results `Calc/layered_goals_results.txt`. Medium = spurt, ladder rung, daily quest done; pop = also the 25/50/75% growth milestones.
| window | 1 h/day: longest gap medium / any pop | 3 h/day |
|---|---|---|
| first 10 min | 2 / 1 min | 2 / 1 |
| first hour | 6 / 5 | 6 / 5 |
| day 3 | 14 / 12 | 36 / 20 |
| day 14 | 14 / 14 | **126 / 126** |
GS25 lands at ~26 h of play (about day 26 at 1 h a day), so the top-end grind stays weeks long.
- **Daily players are fine** because the 4 daily quests are what fills the late gaps; late spurts take 1-3 h each and ladder rungs come every ~half spurt.
- **Long-session players hit a 2 h dead stretch by day 14** once the 4 quests are done. **Fixed by the money session in v3997:** after the daily bonus, an extra quest every 20 min (up to 8 a day, half coins). Re-run (`python layered_goals_sim.py 3 extras`): 3 h/day longest gap day 3 = 19 min, day 14 = 20 min (were 36 / 126). 1 h/day unchanged (14 min).
- **"Something pops every 1-3 min" isn't met after the first hour**: only the progress bars move. That needs a per-set pop such as PR / new heaviest weight (money session's queued PR payout hook) or rank % ticks.
