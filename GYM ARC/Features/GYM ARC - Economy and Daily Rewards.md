---
date: 2026-10-13
tags: [gymarc, feature]
status: done
---
# GYM ARC - Economy and Daily Rewards

Back to [[00 GYM ARC Home|GYM ARC Home]].

> **Economy as of 7 Nov. Money v2 (15 Dec) replaced the coin sources and prices:** reps pay no coins (`Economy.RepCoins = false`); coins come from chores, 4 daily quests, arm wins and events; rush hour is off; prices and quest pay are flat; coin packs are fixed amounts; a gene roll costs 10K (max 10 a week). Day 7 also gives a weekly Epic trainer (10 Dec); a 15 Dec entry says 5,000 coins for day 7, so the 25,000 table below may be old. Current rules: [[Decisions]], [[2026-12-15 Money system audit]].

One currency: coins. Earned by lifting and playing, spent on weights, shakes, cosmetics and DNA Tokens. Everything is paid out on the server.

## Earning coins
- Every rep, until 15 Dec (2-9 coins by weight tier); quests, legends, spotting, arm wrestling.
- (Until 15 Dec) re-racking loose plates: up to 3 lie around the gym, a new one every 90 s. Pays `Economy.RerackCoins(data)` = 5 + 1 per LVL, counting LVL up to 400 (about 7'0"): LVL 0 = 5, LVL 26 (after the tutorial) = 31, LVL 100 = 105, LVL 400+ = 405 (`Config/Economy.Rerack` Coins / PerLvl / MaxLvl). Owner: "make reracking plate coins scale with level and then stop scaling at some point like the coin packs" (27 Oct, prompt 69; [[2026-10-27 GYM ARC Tires, NPC waists, rerack coins, plates, court]]).
- (Off by 10 Dec) rush hour: every 30 minutes (same clock on every server), 3 minutes of 2x coins per rep.
- Seasonal events: x1.25 coins.
- **Offline coins: removed 16 Dec (owner, v4231). RetentionService pays none on join.** Before that (23 Oct): 2% of the stage's coins a minute, from 10 minutes away, 8 h cap. See [[Decisions]].

## Rewards scale with the player (23 Oct, prompt 61; [[2026-10-23 GYM ARC Gear, shop items, monetization and economy]])
- (Until 15 Dec) every reward is minutes of coins at the player's stage (`Config/Economy.Rewards`, `Economy.Minutes`), never less than its old amount. Table at Spurt 0 / 3 / 7'0" in that progress note.
- Coin packs scaled (20 / 120 / 360 min until 31 Oct, then 15 / 66 / 180; fixed amounts since 15 Dec). All coin boosts capped at x8 (trainers' coins +100%); Stats shows COIN BOOST.

## Login calendar (7 days)
- Join each UTC day and press CLAIM. One missed UTC day is forgiven (`Economy.StreakGraceDays`); missing two starts again at day 1. After day 7 it starts over. The window shows the current streak and tomorrow's reward; the claim day is saved first, so it can't pay twice. The card pops up after Play when a reward is waiting; the Daily pill opens it too (dot when unclaimed). Finished daily quests left unclaimed are paid at the reset. Playtime gifts: [[GYM ARC - Playtime Gifts]].
- **Items (7 Nov):** day 2 BEAST FORMULA (replaced Coconut Water), day 4 MONSTER MIX + 1 DNA Token, day 5 Creatine, day 7 TITAN SERUM + 1 DNA Token (and the title "Dedicated" the first time). Serums go into the Boosts inventory (`Config/Boosts.LoginItems`).
- Owner (7 Nov): "make daily rewards better by putting TITAN SERUM as day 7 reward and MONSTER MIX as day 4 reward and BEAST FORMULA as day 2 reward and make the coins higher depending on the players total xp, maxxing out daily reward coins at 25000".
- **Coins by total EXP** (`Config/Economy.LoginScale`, `LoginMultiplier`, `LoginReward`): total = lifetime EXP (`Muscles.LifetimeExp`), which never drops, so an alter or the Hall of Fame never lowers the coins. Base up to 50K EXP (about Growth Spurt 1), then every day grows by the same log-scale factor until 2B EXP (about Alter 15 / Hall of Fame goal), where day 7 pays 25,000, the most any day pays. Rounded to 10.

| Total EXP | Day 1 | Day 2 | Day 3 | Day 4 | Day 5 | Day 6 | Day 7 |
|---|---|---|---|---|---|---|---|
| 0-50K | 100 | 150 | 200 | 300 | 400 | 500 | 1,500 |
| 500K | 440 | 660 | 880 | 1,320 | 1,760 | 2,200 | 6,610 |
| 5M | 780 | 1,170 | 1,560 | 2,340 | 3,120 | 3,900 | 11,710 |
| 50M | 1,120 | 1,680 | 2,240 | 3,360 | 4,490 | 5,610 | 16,820 |
| 500M | 1,460 | 2,190 | 2,920 | 4,390 | 5,850 | 7,310 | 21,930 |
| 2B and up | 1,670 | 2,500 | 3,330 | 5,000 | 6,670 | 8,330 | **25,000** |

- Window (`DailyClient`): days 4 and 7 show DNA token and serum side by side, each "+1". Line under the tiles: "Serums on days 2, 4 and 7, DNA tokens on 4 and 7. Coins grow with your EXP. Miss two days and it starts over." After claiming: "TOMORROW: +X COINS + DNA + TITAN SERUM". `DailyService` pays from the same formula as the tile.
- Tested 7 Nov in Studio (FreshPlayer): 5M day 7, 10B days 2 / 4 / 7 matched, PC + phone (667x375), no console errors. Status then: Studio, not published (owner to File > Save to Roblox, then publish).

## Spending
Weight tiers (5-600 coins), [[GYM ARC - Energy Shakes|Energy Shakes]] (25), cosmetics (60-900), DNA Tokens (as of 7 Nov: 25,000 coins in the Shop or on the Genetics screen; the front desk no longer sells them; see [[GYM ARC - Genetics]]).

## Top bar
A coins pill on the left and the Daily pill on the right.

## Where it lives
`Config/Economy`; `Server/RetentionService`, `RetentionClient` (offline coins until 16 Dec, loose plates, rush hour); calendar `Server/DailyService`, `DailyClient`. Numbers: [[GYM ARC - Config values]].

## Planned change (both exist now)
"2x Coins" pass and coin packs (see [[GYM ARC - Monetization]]).

## History
- Before 13 Oct the streak was paid automatically on join (20 coins + 5 per streak day, up to 30 days; a missed day took 3 days off; a DNA token every 7th day).
- 13 Oct: the 7-day calendar (25 / 35 / 50 / 70 / 90 / 120 / 300 coins). Offline coins were then 0.5 a minute.
- 14 Oct: DNA tokens briefly removed from the calendar, then put on days 4 and 7 the same day.
- 7 Nov: serums and EXP-scaled coins.

## Related
[[GYM ARC - Quests and Muscle of the Day]], [[GYM ARC - Energy Shakes]], [[GYM ARC - Machines]], [[GYM ARC - Wardrobe and Gear and Fits Store]]

## Screenshots
![[GYM ARC/Screenshots/ui_v7_hud_pc.png]]
![[GYM ARC/Screenshots/streak_popup_day1.jpg]]
![[GYM ARC/Screenshots/streak_popup_day7.jpg]]
![[GYM ARC/Screenshots/daily_dna_tokens.jpg]]
![[GYM ARC/Screenshots/2026-11-07_daily_rewards/01_pc_calendar_5M_exp.jpg]]
![[GYM ARC/Screenshots/2026-11-07_daily_rewards/02_pc_day7_claimed_5M.jpg]]
![[GYM ARC/Screenshots/2026-11-07_daily_rewards/03_pc_calendar_10B_exp_capped.jpg]]
![[GYM ARC/Screenshots/2026-11-07_daily_rewards/04_phone_calendar_10B.jpg]]
