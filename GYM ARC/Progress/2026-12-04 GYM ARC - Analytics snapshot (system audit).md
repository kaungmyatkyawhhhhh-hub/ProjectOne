---
date: 2026-12-04
tags: [gymarc, data, analytics, audit, retention, funnel, monetization]
---
# GYM ARC: analytics snapshot for the system audit (4 Dec 2026)

Goal: find where players are unhappy before changing any system. Source: Creator Hub analytics for universe 10769199336, read 4 Dec 2026 (~06:30 UTC) as HEINHEIN1922, creator context Myanmar Builders Club. Read-only.

- **Date ranges:** "Last 28 days" charts run about 6 Nov to 2-3 Dec. "Last 7 days" runs about 26 Nov to 2-3 Dec. Roblox delays the data by 1-2 days.
- **Funnel data** last updated 4 Dec, 4:30 AM.
- **"vs prev"** is the change against the previous period of the same length, as the dashboard shows it. Up means a green badge with an up arrow; down means a grey badge with a down arrow.
- Earlier attempts the same day (account Bloxvin_YT) had no access.

## 1. Engagement
| Metric | Last 7 days | Last 28 days |
|---|---|---|
| DAU (daily avg) | **1,469** (up 15.1%) | 3,014 (up 42.4%) |
| New users / day | 831 (up 29.0%) | 2,147 (up 12.7%) |
| Returning users / day | 636 (up 0.6%) | 865 (up 308.7%) |
| Avg playtime per user / day | **9.0 min** (down 15.9%) | 12.5 min (up 22.2%) |
| Total playtime / day | 220.9 h (down 3.1%) | 628.3 h (up 74.1%) |
| Avg session time | **7.4 min** (down 12.5%) | 9.7 min (up 16.7%) |
| New users' session time | 6.9 min (down 12.7%) | 9.0 min (up 26.0%) |
| Returning users' session time | 8.1 min (down 10.6%) | 11.3 min (down 27.6%) |
| New users still playing after 5 min (first session) | **39.12%** (down 5.5%) | 46.59% (up 47.5%) |
| Sessions / day | 1,788 (up 10.7%) | 3,872 (up 49.1%) |
| MAU (daily avg) | 85,157 (down 14.9%) | 88,833 |

- **Trend:** the 28-day averages are lifted by the early-November ad burst (DAU peak ~11-12K around 7-8 Nov). Since about 16 Nov, DAU has been flat at about 1,000-1,500.
- **Like ratio:** 68% on the public page (74% before 10 Nov, 69% on 10 Nov).
- **CCU:** 11 on the public page at about 05:40 UTC (earlier read today).

## 2. Retention (with Roblox benchmark)
| Metric | Last 7 days | Last 28 days | Last 56 days |
|---|---|---|---|
| D1 | 7.32% | **7.06%** | 6.37% |
| D7 | unreadable (not shown) | **1.36%** | 1.30% |
| D30 | unreadable | unreadable ("--") | 0.24% |
| Stickiness DAU/MAU | 1.72% | 3.69% | 19.17% (as shown) |

- **Benchmark:** the dashboard shows a shaded band, not percentile numbers. On the 56-day D1 chart the band runs about **9-16%**, read by eye from the chart, so approximate. GYM ARC's D1 line sits **below the band** almost every day since mid-October. The D7 band is not readable at the chart's scale.
- **Cohorts (D1):** 22 Nov 5.31%, 23 Nov 3.93%, 24 Nov 8.48%, 25 Nov 6.99%, 27 Nov 8.24%, 28 Nov 8.52%, 29 Nov 4.83%, 30 Nov 7.73%, 1 Dec 7.26%.
- **Cohorts (D7):** 24 Nov 0.77%, 25 Nov 0.95%.
- **Cohort sizes:** 85 on 26 Nov (as shown) and 1,279 on 28 Nov.

**New users by source** (28 days; D7 retention / 7-day playtime per user):

| Source | New users | D7 retention | 7-day playtime |
|---|---|---|---|
| Home Recommendation | 30,425 | 1.97% | 18.9 min |
| Other | 15,189 | 1.00% | 11.9 min |
| Sponsored Ads | 9,055 | **0.23%** | 6.8 min |
| Friends | 2,818 | 0.47% | 9.8 min |
| Search | 1,893 | 0.53% | 9.6 min |
| **All** | **59,035** | **1.36%** | **14.6 min** |

**Home recommendation signals** (28 days):
- Play-through rate: 3.43%.
- **First-play bounce:** **15.70% leave in under 60 s**, plus **21.00% leave between 61 and 180 s**, so about 37% are gone within 3 minutes. The page warns that high rates lower recommendations.
- Play days per user: 0.2884 for days 2-7, 0.3455 for days 8-28.
- Playtime per user: 11.7 min on day 1, 4.6 min on days 2-7, 5.1 min on days 8-28.
- Co-play days per user: 0.0278 on day 1, 0.0134 on days 2-7.
- Not-interested rate: 68.35 per million impressions.

## 3. Funnels (Last 7 days unless marked)
**Onboarding (7 days, 4,923 users, 61.26% total):**

| Step | Users | Lost at this step |
|---|---|---|
| 01 Joined | 4,923 | 0% |
| 02 Genetics kept | 4,923 | 0% |
| 03 Walked to Flat Bench | 4,556 | **7.45%** |
| 04 First rep | 4,506 | 1.10% |
| 05 (no name shown) | 4,174 | **7.37%** |
| 06 (no name shown) | 4,174 | 0% |
| 07 Got on the Squat Rack | 4,174 | 0% |
| 08 3 squats | 3,974 | 4.79% |
| 09 (no name shown) | 3,451 | **13.16%** (the dashboard's biggest drop) |
| 10 (no name shown) | 3,451 | 0% |
| 11 Saw the Growth Spurt goal | 3,451 | 0% |
| 12 (no name shown) | 3,016 | **12.61%** |
| 13 Tutorial finished or skipped | 3,016 | 0% |
| 14 Growth Spurt goal reached | 3,016 | 0% |
| 15 First Growth Spurt done | 3,016 | 0% |

Steps 13-15 are identical, so these steps may be logged together.

**FirstMinutes:**

| Step | 7 days (4,956 users, 61.28%) | 28 days (55,012 users, 61.71%) |
|---|---|---|
| On the Flat Bench | 7.41% lost | **10.50%** lost |
| First rep | 1.07% | 0.16% |
| Tutorial done | 3.99% | 1.89% |
| Goal 25% | 0.02% | 0.10% |
| Goal 50% | **8.47%** | 7.67% |
| Goal 75% | **10.80%** | 9.52% |
| Goal reached | **14.64%** | **15.65%** |
| First Growth Spurt | 0% | 0% |

**Intro:**
- 7 days: 4,812 started, 98.03% finished, 95.57% reached the Flat Bench.
- 28 days: 22,006 started, 97.61% finished, 94.81% reached the bench.
- The intro itself loses only 2-3%.

**Loading** (7 days): 4,947 joined, 97.82% saw the menu, 97.55% were playing.

**FirstGrowthSpurt** (7 days, 4,431 users): 100% at 25%, then 91.56% at 50% (8.44% lost), 81.52% at 75% (10.97% lost), 69.62% reached the goal (14.59% lost).

**Progression** (share of the previous step who reach the next; churn in brackets):

| Step | 7 days (4,965 joined) | 28 days (55,027 joined) |
|---|---|---|
| Growth Spurt 1 | 61.37% (38.63%) | 61.73% (38.27%) |
| Growth Spurt 2 | 57.66% (42.34%) | **49.95% (50.05%)** |
| Growth Spurt 3 | **27.49% (72.51%)** | **40.48% (59.52%)** |
| Growth Spurt 4 | **28.57% (71.43%)** | **38.91% (61.09%)** |
| Growth Spurt 5 | 57.25% | 59.58% |
| Growth Spurt 6 | 64.56% | 69.41% |
| Body Alter 1 | 41.18% (21 players) | 42.99% (475 players) |
| Body Alter 2 | 38.10% (8) | 54.95% (261) |
| Body Alter 9 | 1 player | 9 players |

- Overall, 28 days: 30.83% reach GS2, 12.48% GS3, 4.86% GS4, 2.01% GS6, 0.86% Alter 1.
- The 28-day funnel goes on to Body Alter 12 and beyond (6 players at Alter 11).

**Per-spurt funnels** (7 days):
- **GrowthSpurt2:** 3,396 started, 59.66% done. Lost per quarter: 16.90% / 7.44% / 10.30% / 13.53%.
- **GrowthSpurt3:** 2,287 started, **32.09%** done. Lost per quarter: **24.49% / 19.75% / 23.45% / 30.82%**.
- **GrowthSpurt4:** 869 started, 40.39% done. Lost per quarter: 26.93% / 12.76% / 18.05% / 22.69%.
- **GrowthSpurt5:** 450 started, 60.22% done.

## 4. Custom events
- **Range and aggregation:** last 28 days, Count aggregation, shown as a daily average. Rare events round to 0.
- **Missing events:** MaxOut and LiftOff **don't exist** in the event list (206 event names).

**Offers (shown → tapped per day, tap rate):**

| Offer | Shown | Tapped | Tap rate |
|---|---|---|---|
| HudSlot | 2,652 | 168 | 6.3% |
| SuppPR | 1,928 | 285 | 14.8% |
| AutoRepChip | 1,378 | 52 | 3.8% |
| SuppStamina | 1,010 | 25 | 2.5% |
| StarterPackLimited | 915 | 2 | **0.2%** |
| AutoRep | 529 | 1 | **0.2%** |
| ShakeOut | 188 | 1 | 0.5% |
| TitanAfterAlter | 170 | 9 | 5.3% |
| DnaNeed | 74 | not logged | n/a |

**Other events (per day):**
- Shop_Opened: 506.
- BodyAlter: 687.
- **FirstGrowthSpurt:** 1,329 events. Its value is "minutes since first join": average 1,681.32 and sum 1,259,337.68 per day, read with the Average and Sum aggregations. An average of 1,681 minutes is about 28 hours, so the first spurt often happens on a later day.
- Load_MenuShown 2,102 and Load_Playing 2,112.
- Intro_Done 767 and Tutorial_Chapter1_Done 306.
- **ComeBack_Promised 1,259 vs ComeBack_Claimed 212** (17% come back for it).
- TrainerRoll 10,626, GeneticsReroll 1,495, FutureYou_Tapped 1,178, Road_Opened 1,178, PlaytimeGift 4,786, Profile_Opened 620, RobloxPlus_Prompted 586, Talent_Used 496, RunCard_Picked 363, PosingCompeted 267.
- GroupGift 124, GroupJoined_InGame 116, LikeReward_Claimed 14, HallChoice_Opened 103, HallOfFame_Entered 1, AlterSkip 1.
- **Locked_Tap (taps on locked menu tiles):** Trainers 232, Crew 121, Emotes 82, Inventory_Gear 69, Genetics 46, Inventory 43, Auras 41.
- Product_Bought_* all round to 0 per day.

## 5. Monetization
| Metric | Last 7 days | Last 28 days |
|---|---|---|
| Robux spent (net), daily avg | 1,027 (up 48.4%) | 1,717 (up 9.5%) |
| Robux spent (net), total | 7,188 | 48,082 |
| From passes | 3,450 (up 3.6%) | 26,779 (down 1.3%) |
| From dev products | 3,738 (up 151.7%) | 21,071 (up 27.8%) |
| Private servers | 0 | 98 |
| Avatar item commissions | not shown | 134 |
| Payer conversion | **0.28%** (down 15.9%) | **0.29%** (up 14.7%) |
| Paying users / day | 4 (down 3.3%) | 9 (up 63.2%) |
| ARPPU (avg Robux per paying user) | 247.86 (up 53.5%) | 193.88 (down 32.9%) |
| ARPDAU (avg Robux per daily user) | 0.70 (up 29.2%) | 0.571 (down 23.0%) |

- **Benchmark:** the payer conversion band is about 0.5-2.2% (read by eye). GYM ARC is **below it** every day.
- **Creator Rewards** (engagement payouts, which replaced Premium Payouts), last 28 days: **14,055 Robux** total, 521/day, all "daily engagement". It fell from about 2,000/day around 11 Nov to about 100/day by early December.
- **Product and pass totals** (each page's Robux Spent (Realtime)):
  - Passes: 7 days 4,458 Robux / 29 sales; 28 days 27,091 / 181.
  - Products: 7 days 4,043 Robux / 52 sales; 28 days 20,448 / 314.
  - These pages count slightly differently from the overview.

**Top 10 items by Robux, last 28 days** (passes and products together):

| # | Item | Type | Price | Sales | Robux |
|---|---|---|---|---|---|
| 1 | VIP | pass | 299 | 38 | 7,942 |
| 2 | Auto Rep | pass | 249 | 47 | 7,870 |
| 3 | 2x EXP | pass | 249 | 21 | 3,654 |
| 4 | Premium Pack | product | 199 | 23 | 3,136 |
| 5 | Large Coin Pack | product | 249 | 13 | 2,275 |
| 6 | Extra Trainer | pass | 99 | 32 | 2,166 |
| 7 | TITAN SERUM x3 | product | 399 | 8 | 2,118 |
| 8 | Endless Stamina (15 min) | product | 49 | 55 | 1,869 |
| 9 | DNA Tokens X3 | product | 249 | 10 | 1,750 |
| 10 | Rose Gold Variant | product | 299 | 8 | 1,589 |

Next by Robux: Extra Trainer 2 1,456 (14 sales), Starter Pack 1,114 (55), MONSTER MIX 1,044 (16), VIP 30% OFF 876 (6), 2x Coins 832 (8), Aura Pack 695 (5), Zombie Variant 616 (5), Black Marble Variant 525 (3).

**Top 10 items by Robux, last 7 days:**

| # | Item | Sales | Robux |
|---|---|---|---|
| 1 | VIP | 6 | 1,254 |
| 2 | Large Coin Pack | 7 | 1,225 |
| 3 | Auto Rep | 4 | 696 |
| 4 | 2x EXP | 3 | 522 |
| 5 | Aura Pack | 3 | 417 |
| 6 | Medium Coin Pack | 4 | 280 |
| 7 | Endless Stamina | 7 | 245 |
| 8 | Inferno Variant | 2 | 210 |
| 9 | 2x Coins | 2 | 208 |
| 10 | Extra Trainer 2 | 2 | 208 |

Extra Trainer also had 3 sales / 207 Robux.

## 6. Economy (Coins, last 28 days)
- **Sources vs sinks:** sources **774,934,420** vs sinks **355,842,030**. Sinks remove only about 46% of what comes in.
- Average net flow: +14,967,585 Coins/day. Average wallet: 22,152 Coins.

| Item | Type | Transactions | Coins |
|---|---|---|---|
| Reps | source | 797,423 | 400,469,554 |
| Story | source | 45,069 | 77,812,850 |
| OfflineCoins | source | 32,741 | 48,354,862 |
| Daily | source | 55,515 | 47,216,540 |
| PlaytimeGift | source | 76,680 | 45,534,800 |
| SpurtMilestone | source | 231,217 | 30,522,850 |
| TutorialDone | source | 18,555 | 13,916,250 |
| TrainerRollRefund | source | 30,634 | 8,373,115 |
| ArmWrestle | source | 50,094 | 7,665,915 |
| TrainerRoll | sink | 130,206 | -152,882,400 |
| PlateTier | sink | 672 | -83,100,000 |
| PumpShop | sink | 31,353 | -54,129,600 |
| DnaToken | sink | 1,187 | -29,675,000 |
| Style | sink | 612 | -13,805,000 |
| TrainerSnack | sink | 1,452 | -1,615,850 |
| Cosmetic | sink | 1,234 | -522,390 |

The DnaTokens currency tab was not read.

## 7. Audience
**Devices** (unique users, last 28 days, cumulative):

| Device | Users | Share |
|---|---|---|
| Phone | 31,721 | 49.7% |
| Tablet | 22,962 | 36.0% |
| Computer | 9,098 | 14.3% |
| VR | 17 | about 0% |
| TV / console | 10 | about 0% |

**Demographics** (MAU 67,061, as of 1 Dec):

| Age | Share |
|---|---|
| Not age checked | 38.9% |
| 9-12 | 18.3% |
| 13-15 | 12.5% |
| 21+ | 10.2% |
| 16-17 | 8.0% |
| 18-20 | 6.7% |
| Under 9 | 5.8% |

- **Gender:** male 77.1%, female 13.1%, unknown 10.7%.
- **Country:** US 31.8%, Russia 6.1%, Brazil 6.1%, Indonesia 5.0%, UK 4.0%, Philippines 3.9%, Mexico 2.4%, Germany 2.3%, Thailand 2.2%, Canada 2.0%.
- **Language:** English 58.1%, Spanish 8.1%, Russian 8.0%, Portuguese 6.3%, Indonesian 4.6%.

## What the data says players dislike
1. **Growth Spurts 3 and 4 are a wall.**
   - 28 days: 59.5% of players who reach GS2 never reach GS3, and 61.1% of GS3 players never reach GS4. Only 12.5% of new players reach GS3.
   - 7 days, GrowthSpurt3 funnel: only 32% finish it, and every quarter of the bar loses 20-31%.
   - The grind from GS2 to GS4 is too long or too empty.
2. **Many players leave in the first 3 minutes:** 15.7% under 60 s plus 21.0% at 61-180 s (28 days). New-user 5-minute survival fell to 39% (7 days). This hurts recommendations.
3. **The first Growth Spurt bar loses about 30%** after 25%: 8-10% are lost at each of 50% and 75%, and 15% in the final quarter. 1 in 3 who finish the tutorial never get the first spurt. The average time to it is about 28 hours, so it often slips to a later day.
4. **Before and in the tutorial:**
   - 7.4-10.5% leave between joining and the Flat Bench, even though the intro itself loses only 2-3%.
   - Onboarding steps 5, 9 and 12 (names not shown) lose 7.4%, 13.2% and 12.6% (7 days).
5. **Retention is below the benchmark:**
   - D1 is about 7% against a band of about 9-16%, and D7 is 1.36%.
   - Session time and playtime fell 12-16% this week (7.4 min per session, 9.0 min per day).
   - Ad players almost never come back (D7 0.23%).

Other signs:
- **Offers are ignored:** StarterPackLimited (0.2%) and AutoRep (0.2%) taps. Payer conversion is 0.29%, below the band.
- **Coin inflation:** sinks are only 46% of sources.
- **Come-back promise rarely claimed:** 17%.
- **Locked tiles:** many taps on locked Trainers and Crew tiles (232 and 121 per day).
