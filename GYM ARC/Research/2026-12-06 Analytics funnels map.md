---
tags: [gym-arc, analytics, funnels]
created: 2026-12-06
---
# GYM ARC analytics funnels map (6 Dec 2026)

Owner: "setup funnels if needed. u can remove overlapping funnels if there are".

**Roblox's limit:** 10 unique funnels per experience. Events for funnels past 10 are dropped, and the set is counted daily. The onboarding funnel is separate (`LogOnboardingFunnelStepEvent`). Roblox tracks the 10 most recent session ids per user per funnel, and steps 1-100. Sources: [Funnel events](https://create.roblox.com/docs/production/analytics/funnel-events), [AnalyticsService](https://create.roblox.com/docs/reference/engine/classes/AnalyticsService).

All funnel code is in `ServerScriptService.Server.Analytics` unless said otherwise.

## Before (10 funnels + onboarding = at the limit)
| Funnel | Steps | Fires from |
|---|---|---|
| Onboarding | 01-15: joined, genetics, tutorial steps, tutorial done, goal reached, first Growth Spurt | Analytics.Joined / TutorialStep / GrowthSpurt |
| Loading | 1 joined, 2 menu / loading done, 3 playing (new players) | ActionService LoadStep, MenuClient |
| Intro | 1 intro started, 2 finished, 3 on the Flat Bench | ActionService IntroStart / IntroDone, TutorialStep |
| FirstMinutes | 1 joined, 2 bench, 3 first rep, 4 tutorial done, 5-7 goal 25/50/75%, 8 goal reached, 9 first spurt | Analytics (fmStep) |
| FirstGrowthSpurt | 1 tutorial done, 2-4 goal 25/50/75%, 5 goal reached | Analytics (spurtStep), SpurtMilestoneService |
| GrowthSpurt2 ... GrowthSpurt6 (5 funnels) | 1 previous spurt done, 2-4 goal 25/50/75%, 5 goal reached, 6 this spurt done | Analytics (nextSpurtStep) |
| Progression | 01 joined, 02-07 spurts 1-6, 08-22 alters 1-15, 23-25 Hall of Fame stars | Analytics.Progression |

## Overlaps found
- **FirstMinutes repeated other funnels' steps.** 6 of its 9 steps are onboarding steps (01, 03, 04, 13, 14, 15). The other 3 (goal 25/50/75%) are FirstGrowthSpurt's. It was made on 29 Oct when onboarding steps 05-12 were dead; the 4 Dec rework fixed those. **Removed** (`fmStep` returns at once; `data.analytics.fm` stays unused in old saves).
- **GrowthSpurt2-6 used 5 of the 10 funnel slots** for the same 6 steps. **Merged** into one repeatable funnel, **NextGrowthSpurt** (session id `<userId>-<spurt>`, same steps, same saved progress `data.analytics.sp`). The Progression funnel still counts each spurt done.
- Fine as they are, because a shared step is an anchor and not a copy: Intro step 3 = onboarding 03; Loading step 1 = joined; FirstGrowthSpurt steps 1 and 5 = onboarding 13 and 14.
- No step fired twice: every step is saved once per player (onboarding, FirstGrowthSpurt, NextGrowthSpurt, Progression, Intro) or once per session (Loading, and the new ones).

## Added
- **Onboarding steps 16-29 (tutorial chapter 1, appended at the end, never renumbered).** The tutorial runs to step 28 (Grow2), but the funnel stopped at the first Growth Spurt, so where players quit in chapter 1 was invisible. The steps are: 16 beat Benny, 17 trainer agency, 18 trainers, 19 to the Beach, 20 met Coral, 21 beach chest, 22 genetics, 23 inventory, 24 stats, 25 beach core, 26 beach legs, 27 beach back, 28 Growth Spurt 2 bar full, 29 Growth Spurt 2 (tutorial done). They count only for players who logged 15.
- **Store** (one session per visit; reopening within 30 s continues the visit):
  1. Store opened (StoreClient open)
  2. Item tapped (a card tapped)
  3. Buy tapped (the Robux prompt)
  4. Bought (MonetizationService's receipt / pass, via `Analytics.ProductBought`, only after step 3 in that visit)
- **PlateShop**:
  1. PLATE SHOP opened (PlateForgeUI)
  2. BUY tapped
  3. Plate tier bought (PumpShopService)
- **Advent** (one session per UTC day):
  1. Calendar opened (AdventClient openWindow)
  2. Day claimed (AdventService claimDay)
  3. Rewards / cane shop tab opened
  4. Reward bought (AdventService buy)

  Steps 2-4 only after the calendar opened that day.

## After (8 funnels + onboarding)
Loading, Intro, FirstGrowthSpurt, NextGrowthSpurt, Progression, Store, PlateShop, Advent. That leaves 2 free slots for the next update.

## Custom events (unchanged)
Shop offers (`Offer_Shown_/Tapped_/Bought_<placement>`), `Product_Bought_<key>`, guides, tours, trainers, Hall of Fame, run cards, talents, Xmas (`Xmas_Advent_Claim`, `Xmas_Shop_<id>`), economy (batched per minute) and progression complete events.

## How to read them
- Creator Dashboard > Analytics > Funnels: add tabs for Store, PlateShop, Advent and NextGrowthSpurt. The old GrowthSpurt2-6 and FirstMinutes tabs stop getting data from this update on.
- Onboarding: the 15 > 16 drop = players who grew once and left before Benny.

## Checked (6 Dec, Studio Play, temporary data)
- Server test: Store 1-4, PlateShop 1-3 and Advent 1-4 each logged once and in order. A step sent before its funnel's step 1, or sent twice, is ignored.
- Client test (the events sent through the PlayerAction remote): Store 1, 2, 3, PlateShop 1, 2 and Advent 1, 3 logged once and in order, with 0 errors. The hook lines are in StoreClient, PlateForgeUI and AdventClient.
- Not checked: real UI taps; onboarding steps 16-29 (the test player skipped the tutorial). Look at the dashboard after the update.
