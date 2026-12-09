---
tags: [gymarc, data, founder]
created: 2026-12-10
---
# Data, 11 Dec read (baseline for batch 2)

**How it was read:**
- Read on 10 Dec (UTC evening) in Creator Hub, in Chrome as the group "Myanmar Builders Club", experience 10769199336. Read only.
- Analytics is late again:
  - **Retention** has cohorts up to **7 Dec**.
  - **Engagement** (session, playtime, 5-min stay) has days up to **8 Dec**, and 8 Dec looks partial.
  - **Funnels** have data up to **9 Dec** ("Data last updated on Dec 10, 4:30 AM").
- So the 8-10 Dec cohorts have no D1 yet. Read again on 12 Dec for D1 of 9-10 Dec.

**Which build was live:**
- v3291 from 8 Dec ~19:22 UTC.
- **v3506 from 9 Dec ~17:15 UTC** (bench start, 3 reps per muscle, small numbers, tap-anywhere reps). It is the latest tutorial-step change.
- v3532 on 10 Dec.
- So 9 Dec is a **mixed day**: about 17 h on v3291 and 7 h on v3506. 10 Dec is the first full day of the new tutorial and is not readable yet.

## Against the study targets

| Metric (new players) | Target | Latest readable | Older days | Pass? |
|---|---|---|---|---|
| 5-min stay (first session still playing at 5 min) | 55% | **36.2%** (7 Dec); 8 Dec 21.7% (partial day?) | 6 Dec 37.5%; 28-day 44.4% | No, ~19 points short |
| D1 | 14% | **4.96%** (7 Dec cohort, 483 players) | 6 Dec 8.71% (781), 5 Dec 8.74% (766), 4 Dec 6.97%; 56-day 6.39% | No |
| Playtime per new player (a day) | 25 min | **7.7 min** (7 Dec); 8 Dec 4.4 min (partial?) | 1-6 Dec 6.2-8.0 min | No, about a third of target |
| New-user session time | (none) | 6.4 min (7 Dec); 8 Dec 4.1 (partial?) | 6.0-6.7 min on 1-6 Dec; 10 min mid Nov | Slowly falling since Nov |
| Like ratio | (none) | **68.3%** (239 up / 111 down) | | |

Game page on the same day:
- 6 playing, 6,570 favourites, 192.4K+ visits.
- Genre "Incremental Simulator".
- Page says "Updated: Just now".

## Onboarding funnel (by user, first instance)

The date range starts at the latest step change (v3506, 9 Dec), plus 7-8 Dec on the older build for comparison.

| Step | 7-8 Dec (v3291): users / step completion | 9 Dec (mixed, mostly v3291): users / step completion |
|---|---|---|
| 01 Joined | 497 | **1,430** |
| 03 walked to the Flat Bench | 447 / 89.9% | 1,062 / **74.3%** (biggest drop) |
| 05 8 bench reps | 406 / 93.6% | 943 / 92.0% |
| 09 2nd muscle | 357 / 93.7% | 822 / 93.0% |
| 10 3rd muscle | 329 / 92.2% | 714 / **86.9%** |
| 14 Growth Spurt goal reached | 316 / 96.1% | 606 / **84.9%** |
| 15 Growth Spurt 1 done (from joined) | **63.6%** | **42.4%** |
| 16 beat Benny | 300 / 94.9% | 554 / 91.4% |
| 19 went to the Beach | 299 / 100% | 480 / **88.2%** |
| 21 beach chest | 282 / 95.0% | 443 / 92.5% |
| 25 / 26 / 27 beach core / legs / back | 92.9 / 93.1 / 90.6% | 92.7 / 91.4 / 92.8% |
| 29 Growth Spurt 2 done (from joined) | **42.3%** | **22.9%** |

**What this says (careful: one mixed day):**
- **9 Dec brought ~3x the usual new players** (1,430 in one day vs ~250 a day on 7-8 Dec). Every step got worse at once, most at step 03, where 1 in 4 never reached the bench.
  - That looks like a **traffic change** (a different, lower-intent crowd: a recommendation or ad burst) more than a build change. v3506 was live only for the last 7 hours.
  - Check Acquisition / Ads for 9 Dec before blaming the build.
- **Steps 25-27 cost ~7-9% each on both days** (beach core / legs / back). v3567, saved and not published, auto-finishes them. That should lift Growth Spurt 2 by roughly 15-20% of the players who reach CHEST.
- **D1 7 Dec = 4.96%** is the lowest cohort in a month.
  - 7 Dec was the first full day of the Christmas build before its 8 Dec fixes.
  - 5-min stay that day was 36%.
- Everything is far from the study targets:
  - 5-min 36% vs 55%;
  - D1 5-9% vs 14%;
  - playtime 8 min vs 25.
- **The ads gate** (D1 ≥ 10%, 5-min ≥ 45%) is still NOT met: no ad spend.

## Baseline for batch 2 (what to compare against)
- 5-min stay: 36-37% (6-7 Dec).
- D1: 5-9% (4-7 Dec cohorts).
- Playtime per new player: 7.5-8 min.
- Growth Spurt 1 reached: 63.6% (7-8 Dec, normal traffic) / 42.4% (9 Dec, burst).
- Growth Spurt 2: 42.3% / 22.9%.
- Like ratio: 68.3%.

## Read next (12 Dec)
- **10 Dec alone** in Funnels: the first full day of the new tutorial (bench start, 3 reps). Step 03 should be ~10% or better.
- D1 for the 8-10 Dec cohorts.
- 5-min stay for 9-10 Dec.
- Acquisition for 9 Dec: where the 1,430 came from.

## DNA token sales by week (read 10 Dec, Creator Hub > Developer products > Analytics, custom ranges)
Robux = the page's "Robux Spent" column (what we get after Roblox's cut). Data runs to 9 Dec; 10 Dec isn't in yet.

| Week | DNA Token (99) sales | DNA Tokens x3 (249) sales | Tokens sold | Robux | All dev product sales that week | Publishes that week |
|---|---|---|---|---|---|---|
| 1-7 Nov | 13 | 6 | 31 | 1,911 | 151 | |
| 8-14 Nov | 0 | 7 | 21 | 1,225 | 143 | |
| 15-21 Nov | 1 | 1 | 4 | 245 | 50 | |
| 22-28 Nov | 0 | 1 | 3 | 175 | 42 | |
| 29 Nov-5 Dec | 0 | 0 | 0 | 0 | 27 | UI overhaul + Store rebuild built 30 Nov (v2330); first live with the launch publishes 5 Dec (v2527-v2617) |
| 6-9 Dec | 0 | 0 | 0 | 0 | 3 | v3244 Christmas update + v3291 (8 Dec, has the side column order / MENU drawer, v3271); v3506 (9 Dec) |

What it says:
- DNA token sales fell off on **15 Nov**, two weeks BEFORE the overhaul and the Store rebuild. The cleanup did not start the drop.
- All dev product sales fell the same way (151 → 143 → 50 → 42 → 27), so most of the drop is fewer buyers in the game (ad weekends ended), not only DNA.
- But DNA fell harder: from 13% of all sales (wk 1) to 0 since 29 Nov, while coins, stamina and Premium Pack still sell. So after the cleanup there is probably no good place left where a player wants a token (see the buy-points audit, cbd76f4f).
- Not sure: overhaul publish date. No publish is logged between 28 Nov and 5 Dec, so I read the 30 Nov build as going live on 5 Dec.
