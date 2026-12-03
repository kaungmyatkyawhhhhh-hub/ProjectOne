---
date: 2026-12-04
tags: [gymarc, retention, d1, d7, session-length, coplay, plan, sims]
build: Christmas build (unpublished, launch Sat 5 Dec 15:00 UTC)
---
# GYM ARC: retention deep plan (D1, D7, session length, co-play)

Owner gave ~1 hour for retention; autopilot; simple beats complex. Data: [[Progress/2026-12-04 GYM ARC - Analytics snapshot (system audit)]]. Sessions: [[2026-11-26 GYM ARC - The 10-minute plan (minutes 3-10)]], [[2026-11-26 GYM ARC - Long sessions even for impatient kids (minutes 10-60)]]. Brain: [[K02 First session and retention]].
Studio was read only (Edit mode, place 80031260599632). Nothing changed in Studio.

## The real numbers (28 days, live build)
- D1 **7.06%** (Roblox band ~9-16%), D7 **1.36%**, D30 0.24%. Session 7.4 min (-12.5%). 39% of new players still in at 5 min; 37% gone by 3 min.
- Ad players D7 **0.23%** vs Home 1.97%. Co-play days per user 0.028 (day 1).
- Come-back: **ComeBack_Promised 1,259 / day, ComeBack_Claimed 212 / day (17%)**.
- 86% phone / tablet. Ages: 13+ about 37%, 9-12 18%, under 9 6%, not checked 39%.

**The key read:** D7/D1 = 1.36 / 7.06 = **0.19**, which is *better* than the Roblox median (1.6 / 10.3 = 0.16). Kids who come back once stay about as well as in other games. **The problem is day 1 (first session too short, and no strong, visible reason to come back tomorrow), not the later days.**

## What exists in the build (checked in Studio)
| Hook | Status | Where |
|---|---|---|
| Come-back gift (day 2) | ON: 500 coins + 1 free trainer roll, auto-paid on join within 3 UTC days of the first day | `ServerScriptService.Server.RetentionService` `ComeBack`, `Config/Economy.ComeBack {PromiseAfterMinutes 8, Rolls 1, WindowDays 3, Coins 500}` |
| Come-back promise | ON: Coach Dex box after GS1 (+60 s) or at 8 min | `TourClient` ("ComeBackPromise") |
| COME BACK TOMORROW card | ON: after GS1 (skipped on day 1 since Dex says it) and once a day at 10 min, 14 s, NOTIFY ME button | `StarterPlayerScripts.ComeBackClient` |
| Gift delivery on day 2 | a toast 12 s after join ("WELCOME BACK! Coach Dex's gift") | `BoostsClient` line 161 |
| Login calendar (7 days, grace 1 day) | ON: claim by hand; coins 100/150/200/300/400/500/1500 (scale up with EXP), DNA token day 4 and 7 | `Config/Economy.Login`, `DailyService`, `DailyClient` |
| Daily quests | ON | `Config/DailyQuests`, `DailyService` |
| Playtime gifts | ON: 2,4,6,8,10 (roll),15,20 (roll)... 60 min | `Config/Playtime` |
| New-player boost | 2x coins for 25 min | `Config/Playtime.NewPlayer` |
| Offline coins | ON: paid on join (min 10 min away, cap 8 h) | `RetentionService.welcome`, `Economy.OfflineCoins` |
| Advent calendar | ON from 5 Dec (days 1-5 on day one, then 1/day, never frozen; big days 7, 14, 21, 24) | `Config/Advent`, `AdventService/Client` |
| **Experience notifications: opt-in** | **WIRED** (Roblox prompt, only when `CanPromptOptInAsync` allows = 13+): after a daily claim, ComeBack card, Advent, Hall of Fame, ProgressClient | `DailyClient` 825, `ComeBackClient` 33, `AdventClient` 634, `HallOfFameClient` 349, `ProgressClient` 926 |
| **Experience notifications: sending** | **WIRED but most likely OFF**: `NotifyService` needs the secret `notify_key` (Open Cloud key, user-notification write). It is still on the owner to-do list (`Active-Projects.md`). `XmasMessageId = nil` (Christmas text not made). Can't be confirmed from Studio (secrets are live-only). | `Server.NotifyService`, `Config/Notifications` |
| **Favourite prompt** | **WIRED, but late**: Roblox's `PromptSetFavorite` once, after **Growth Spurt 2** only (live: 31% of new players reach GS2) + the FREE 1,000 favourite row under the menu | `FavoriteClient` (`ASK_AT_SPURT = 2`), `LikeRewardClient` |
| Friend boost / invite | +10% gains per friend (max 3); INVITE row under the left menu; invite boost 1.1x 30 min both; 25 Candy Canes both (Christmas). No automatic invite prompt since 1 Nov (`PromptAfterSpurt` unused) | `Config/Social.Friends`, `FriendService`, `FriendClient` |
| Co-op server moment | MEGA GIFT LIFT every 600 s (Christmas), RUNWAY show every 300 s, Rush Hour | `Config/Advent.Lift`, `PosingComp`, `Economy.RushHour` |

## Why only 17% "claim" the come-back reward (and the fix)
1. **It is not a claim problem.** `ComeBack_Claimed` fires by itself on any join within 3 UTC days of the first day. Nobody fails to claim. 17% is simply how many of the promised kids come back in 3 days. Promised kids are the engaged ones (59% of new players: they reached GS1 or 8 min), and engaged kids come back about that often anyway (GameAnalytics: 10-12% D1 for 13+ min sessions, so ~15-18% over 3 days). **So the gift adds almost nothing on top.** Across ALL new players, 212 / 2,147 = ~10% come back within 3 days.
2. **It isn't worth it to a kid.** 500 coins + 1 roll. A new player already holds ~4,700 coins at minute 6 and the average wallet is 22,152; a roll costs 150 coins. The gift is worth ~2 minutes of play.
3. **They can't see it.** It's one Coach Dex text box, tapped away in a second. Nothing on the HUD says "a present is waiting for you tomorrow". Kids skip text (K02).
4. **No reminder outside the game.** Sending notifications is most likely off (no `notify_key`), and only 13+ (~37%) can opt in anyway. The favourite prompt (puts the game in the kid's Favorites on Home) comes only at GS2, which 69% of live new players never reach.
5. **No moment on day 2.** The gift arrives as a toast 12 s after join, among the offline coins and the calendar. It doesn't feel like opening a present, so it doesn't teach "coming back pays".

**Fix (in the TOP 12):** a gift worth wanting (3 rolls + 3,000 coins + x2 EXP 20 min), a visible locked-present chip with a countdown all day 1, opens live at the UTC reset if they're still playing, window 3 -> 7 days, a real reveal on day 2, the favourite prompt earlier, and the COME BACK card when the kid opens the Roblox menu to leave.

## Simple day-2 and day-7 hooks
- **Day 2:** the locked present on the HUD ("TOMORROW'S GIFT: 3 free trainer rolls + x2 EXP, opens in 5:12:40") + the Advent present of the day + calendar day 2 raised to 1,000 coins. One visible thing, one countdown.
- **Day 7:** calendar day 7 = **5,000 coins + DNA token + the "7-DAY LIFTER" title** (on the nameplate: others see it). The calendar already shows 7 days; the prize at the end has to be visible to be wanted (K02: rewards others can SEE).

## Sim (`GYM ARC/Calc/retention_gymarc.py`, results `retention_gymarc_results.txt`)
- Monte Carlo, 20,000 new players x 60 runs. Session-length mix from the real dashboard; D1 by session length from GameAnalytics (0-3 min 4.3%, 7-12 7.9%, 13-18 10.2%, 19-24 11.5%), scaled so the live mix gives exactly D1 7.06%. D7 = D1 x the live D7/D1 ratio (0.193), lifted by day 2-7 hooks.
- The Christmas build's session mix takes only HALF the gain the session sims promise (they are a ceiling).
- Hook strengths are assumptions (25% tap Favourite, favouriters +35%; 30% of asked 13+ opt in, +25%; visible + worthwhile gift +15% for 7+ min players; tomorrow boost +8%; Advent +10%; day-7 prize +15% D7/D1). Read the table as **relative**: which change moves D1 most.

| Case | D1 mean (p10-p90) | D7 |
|---|---|---|
| LIVE build (calibration) | 7.05% (6.84-7.32) | 1.35% |
| Christmas build as is | 9.03% (8.79-9.27) | 1.92% |
| + notify_key set (sending on) | 9.28% | 2.10% |
| **+ come-back gift visible + worth it** | **10.04%** | 2.13% |
| + x2 EXP waiting tomorrow | 9.57% | 2.03% |
| + promise also at 3-7 min | 9.13% | 1.94% |
| + favourite at the 5-min point instead of GS2 | 9.02% | 1.93% |
| + day-7 prize (D7 only) | 9.03% | **2.22%** |
| **TOP 12 together (no notify)** | **10.73% (10.42-11.03)** | **2.76%** |
| TOP 12 + owner sets notify_key | 11.03% | 3.01% |

What it says, honestly:
- **Most of the D1 gain (7 -> 9) comes from longer first sessions**, already in the Christmas build. The best NEW lever is the come-back gift made visible and worth wanting (+1 point). Then the x2 EXP waiting (+0.5), notifications (+0.25 D1, +0.2 D7), the day-7 prize (+0.3 D7).
- Moving the favourite prompt earlier shows ~0 in this model (it can't see Home "Favorites" traffic); kept because it's 1 line and Roblox's own best practice.
- Not modelled: lag on cheap phones, bugs, school days, the Christmas holidays (likely lift D7 on their own).

## All ideas (ranked within each goal)
Effort: S = config / <30 lines, M = a new small client/server piece, L = a new system. Kid-safe = no Robux pressure, no guilt/FOMO text at kids, only Roblox's own prompts, nothing that collects data.

### D1 (come back tomorrow)
| # | Idea | Effect (sim / data) | Effort | Where | Kid-safe |
|---|---|---|---|---|---|
| 1 | Come-back gift worth wanting: 3 rolls + 3,000 coins + x2 EXP 20 min | sim +1.0 pt D1 (with #2) | S | `Economy.ComeBack`, `RetentionService.ComeBack` | yes |
| 2 | Locked-present HUD chip with countdown to the UTC reset all day 1 | part of #1 | S-M | `ComeBackClient` (Kit chip, like the playtime chip) | yes |
| 3 | Gift opens live at the reset if still online | catches night players | S | `RetentionService` (60 s loop) | yes |
| 4 | Window 3 -> 7 days | gift for day 4-7 returners too | S | `Economy.ComeBack.WindowDays` | yes |
| 5 | Day-2 reveal: Dex box + ROLL READY chip pulse, not a toast | teaches "coming back pays" | S | `BoostsClient` 161, `RollChipClient` | yes |
| 6 | COME BACK card when the kid opens the Roblox menu (how phone kids leave) | catches the leaving moment | S | `ComeBackClient` (`GuiService.MenuOpened`) | yes |
| 7 | Card line = the nearest goal ("82% to Growth Spurt 3") + the gift | open loop (K02) | S | `ComeBackClient` (reuse TourClient `nextGoalLine`) | yes |
| 8 | Favourite prompt at the 10-min playtime gift or GS2, whichever first | Home Favorites sort | S | `FavoriteClient` | yes (Roblox prompt) |
| 9 | Favourite prompt once on the first day-2 join (if not favourited) | high-intent moment | S | `FavoriteClient` (`GetFavoriteAsync`) | yes |
| 10 | Owner: set `notify_key` + make the Christmas message | +0.25 D1, +0.2 D7 | owner | Creator Hub | yes (13+ only, Roblox) |
| 11 | Name tomorrow's Advent present in the card ("Day 7: CHRISTMAS SPIRIT title") | Advent pull | S | `ComeBackClient` show() | yes |
| 12 | x2 EXP waiting for tomorrow, said on the card | sim +0.5 | S | with #1 | yes |
| 13 | No ads until D1 >= 10% and 5-min >= 45% | ad players D7 0.23% (9x worse) | owner | Playbook rule | n/a |
| 14 | "Your trainers earn while you're away" line on leaving | offline coins exist; few know | S | card text | yes |
| 15 | Raise offline cap 8 h -> 20 h | covers a school day | S | `Economy.Offline.CapHours` | yes |
| 16 | Bigger first-day Growth Spurt cliffhanger: stop session 1 at 70-90% of a spurt | open loop | M | pacing | yes |
| 17 | Tutorial finish = "Day 1 of 7" calendar shown with day 7 prize | goal for the week | S | `DailyClient` | yes |
| 18 | Day-2 exclusive quest ("Lift with your new trainer") | something new tomorrow | M | `DailyQuests` | yes |
| 19 | "New machine opens tomorrow" (time-gated content) | anticipation | M | `Machines` | ok (mild) |
| 20 | Coach Dex "see you tomorrow" wave when leaving | warmth only | S | `TourClient` | yes |
| 21 | Night-player fix: promise also if the first session crosses the UTC reset | edge case | S | `RetentionService` | yes |
| 22 | Game-page Experience Event (Notify Me) for the Saturday launch | reaches under-13 via page | owner | Creator Hub | yes |
| 23 | Update Announcement (60 chars, every 3 days) | the only notice for under-13 | owner | Creator Hub | yes |

### D7 (keep coming)
| # | Idea | Effect | Effort | Where | Kid-safe |
|---|---|---|---|---|---|
| 24 | Calendar day 7 = 5,000 coins + DNA + "7-DAY LIFTER" title (visible) | sim +0.3 pt D7 | S | `Economy.Login.Coins`, `Titles`, `DailyService` | yes |
| 25 | Calendar day 2 = 1,000 coins (day 2 matters most) | supports #1 | S | `Economy.Login.Coins` | yes |
| 26 | Streak shown on the nameplate after 3 days ("🔥3") | social proof | S | `NameplateClient` | yes |
| 27 | Advent big days on the HUD chip ("2 days to SNOW LIFTER alter") | Advent D7 | S | `AdventClient` | yes |
| 28 | Weekly record board reset Monday (rework plan) | weekly reason | M | `LeaderboardService` | yes |
| 29 | Saturday fixed event (Mega Lift x3, double canes) | weekly habit | M | `LiveEventService` | yes |
| 30 | Streak grace 1 -> 2 days over Christmas | fewer broken streaks | S | `Economy.StreakGraceDays` | yes |
| 31 | Weekly code in the update log | reason to open | S | `Config/Codes` | yes |
| 32 | Daily "Muscle of the day" x2 shown on join | exists, make visible | S | `MuscleOfTheDay` | yes |
| 33 | Trainer "visits" (a new limited trainer each week in the roll pool) | collection pull | M | `Config/Trainers` | yes (coins only) |
| 34 | Collection book % complete | long tail | L | new | yes |
| 35 | Champion ladder board (beat the next champion) | goal ladder | L | new | yes |

### Session length
| # | Idea | Effect | Effort | Where | Kid-safe |
|---|---|---|---|---|---|
| 36 | Christmas build's 10-minute plan (beach 40 reps, GO TRAIN, no stamina wall, gifts every 2 min) | sim 10-min stay 56% -> ~100% of 3-min survivors; biggest D1 driver (+2 pts here) | done | unpublished | yes |
| 37 | Trainer rolls from anywhere (ROLL READY chip) | sim biggest after min 10 | done | `RollChipClient` | yes |
| 38 | RUNWAY join card | sim +3 min | done/check | `RunwayClient` | yes |
| 39 | MEGA GIFT LIFT every 10 min | server moment | done | `MegaLiftService` | yes |
| 40 | AFK gift chair | +2 min in sim | M | Phase 2c | yes (no reps) |
| 41 | Fix the GS3 bar (32% finish): 3 visible steps per spurt | GS2-4 wall | done/check | `ProgressClient` | yes |
| 42 | Day sky for new players' first 15 min | owner rule | done/check | `DayNightClient` | yes |
| 43 | Cap pop-ups: one card at a time (overstim sim) | fewer missed messages | done | `UIBus` | yes |
| 44 | Phone perf on cheap tablets (86% mobile) | crashes = quits | M | `MobilePerfClient` | yes |
| 45 | First 60 s: 15.7% leave; check load on a real phone | bounce signal | M | loading | yes |

### Co-play
| # | Idea | Effect | Effort | Where | Kid-safe |
|---|---|---|---|---|---|
| 46 | Friend boost +10% -> +25% per friend (max 3) | worth inviting | S | `Social.Friends.GainsPer` | yes |
| 47 | INVITE row says the reward ("+25% for each friend + 25 canes for both") | discoverability | S | `FriendClient` | yes (Roblox invite UI) |
| 48 | One invite prompt after the first Mega Lift win ("Lift together with friends") | right moment | S | `FriendClient` | yes, once |
| 49 | "Lifting together" +10% shown as a floating tag when near another lifter | exists, invisible | S | `Social.Together` | yes |
| 50 | Spotting a stranger pays both (exists) - add a "SPOT ME" button on the machine | co-play with strangers | M | `SpotService` | yes |
| 51 | Mega Lift: name the top 3 lifters, everybody gets canes | server team moment | S | `MegaLiftService` | yes |
| 52 | Crew gift: crews of 2+ online get x1.1 coins | crews used | M | `CrewService` | yes |
| 53 | Arm wrestle a real player: "challenge" button | social clip | M | `ArmWrestleService` | yes (both accept) |
| 54 | Server STRONGEST crown | show-off | M | new | yes |
| 55 | Follow a friend into their server (JoinFriend card) | exists | done | `JoinFriendClient` | yes |
| 56 | Private servers 100 R$ | groups | owner | Creator Hub | ok |

## TOP 12 to build now (safe before Sat 5 Dec 15:00 UTC, all S)
1. **Come-back gift worth it.** `Config/Economy.ComeBack`: `Coins 500 -> 3000`, `Rolls 1 -> 3`, `WindowDays 3 -> 7`, `PromiseAfterMinutes 8 -> 6`; new `BoostMinutes = 20` (x2 EXP via `BoostService`, source "ComeBack") applied in `RetentionService.ComeBack` on the claim.
2. **Locked present on the HUD, day 1.** `ComeBackClient`: after the promise (`data.onboarding.comebackPromised` and not claimed), a Kit chip (same piece as the playtime-gift chip): gift icon + "TOMORROW: 3 FREE ROLLS + x2 EXP" + countdown to the next UTC day (`86400 - now % 86400`). Hidden in the tutorial and in windows.
3. **Opens live at the reset.** `RetentionService`: a 60 s loop over online players calling `RetentionService.ComeBack(player, data)` (its guards already stop double pays). If the kid is still in at 00:00 UTC, the present opens.
4. **Day-2 reveal.** `BoostsClient` "ComeBackGift": Coach Dex box (TourClient `sayDex`) "You came back! 3 FREE TRAINER ROLLS + x2 EXP for 20 min" + pulse the ROLL READY chip. Remove the toast.
5. **Favourite earlier.** `FavoriteClient`: ask at the 10-min playtime gift (PlaytimeService gift event, minutes = 10) or at GS2, whichever comes first (one `asked` flag); plus once on a day-2+ join after the reveal if `AvatarEditorService:GetFavoriteAsync` says not favourited. Max once a session.
6. **Card on leaving.** `ComeBackClient`: `GuiService.MenuOpened` -> show the COME BACK card once a day (no wait for a free screen; the Roblox menu covers it, it's seen on close). Day 1 only shows the gift line; later days show tomorrow's calendar day.
7. **Card line = nearest goal + gift.** `ComeBackClient.show()`: prefix "You're 82% to Growth Spurt 3!" (reuse TourClient's `nextGoalLine`, move it to a shared module or copy 15 lines).
8. **Calendar day 2 and day 7.** `Economy.Login.Coins = {100, 1000, 300, 400, 500, 700, 5000}`; day 7 also gives the title "7-DAY LIFTER" (`Config/Titles`, `DailyService` on day 7). Show day 7's prize on the calendar's day-7 tile.
9. **Advent named.** `ComeBackClient.show()`: instead of "a mystery present", name the next big Advent day ("Day 7: CHRISTMAS SPIRIT title") from `Advent.Rewards[n].name` when `big`.
10. **Friend boost worth it.** `Config/Social.Friends.GainsPer 0.1 -> 0.25` (max 3 = +75%), and `FriendClient` INVITE row subtitle "+25% each friend · 25 canes for both".
11. **Measure it.** `Analytics.Event`: `ComeBack_ChipSeen`, `ComeBack_CardOnLeave`, `Favorite_Prompted` / `Favorite_Result` (from `PromptSetFavoriteCompleted`), `Notify_OptInShown` / `Notify_OptInResult` (`PromptOptInRequestCompleted`), `Login_Day7`.
12. **Owner (5 minutes, Creator Hub):** set the secret `notify_key` (Open Cloud key, user-notification write, this experience) and make the "Today's present is ready" message, paste its id into `Config/Notifications.XmasMessageId`. Plus: **no ads until D1 >= 10%** (ad players D7 0.23%).

Kid-safety for all 12: no Robux, no "you'll lose it" text, the gift waits 7 days, notifications and favourites only through Roblox's own prompts (13+ for notifications), one card at a time (UIBus), tested at phone size with the existing kit pieces (GYM ARC UI rule).

## Check after launch (7 days)
- D1 (7.06% -> target 10%+), D7 (1.36% -> 2.5%), session (7.4 -> 12+ min), 5-min stay (39% -> 50%+).
- `ComeBack_Claimed / ComeBack_Promised` (17% -> 25%+), `Favorite_Result` success rate, `Notify_OptInResult`.
- Co-play days per user (0.028 -> 0.05).
