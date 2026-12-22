---
tags: [gym-arc, christmas-update, progress]
date: 2026-11-26
build: Studio save v1936 (saved, NOT published)
---
# GYM ARC: Christmas brief build (advent, canes, free gift, server events, launch)

Brief: [[2026-11-25 GYM ARC - CHRISTMAS UPDATE build brief (5 Dec)]]. Before: [[2026-11-26 GYM ARC - Christmas Phase 2b 2d 2e (first 10 minutes)]]. After: [[2026-11-27 GYM ARC - Christmas Strongman (event redo)]].

**The 27 Nov redo removed:** Gift Rush, the AFK chair, the falling gift drops, Protein Drop, the old tree, the "CHRISTMAS ALTERS n/150" chip and cane dumbbells; the 10 s cutscene became a 3 s reveal; ADVENT became one CHRISTMAS window (tabs REWARDS / CALENDAR). The calendar, Candy Canes, free gift and kill switch stayed. Below is the 26 Nov build (save v1932 for Phase 1 + 2, v1936 for the rest), with removed items marked.

## Advent calendar, Candy Canes, free gift (Phase 1 + 2)
| Item | What it does | Where |
|---|---|---|
| Rules + rewards | 24 days. Days 1-5 all open on 5 Dec (catch-up), then one a day (UTC). A past unopened day is MISSED (frozen in ice). Big days 7 (Christmas Spirit title), 14 (Snow Lifter alter), 21 (gold Santa hat), 24 (Frostbite Titan alter, Legendary). Each day gives Candy Canes. Ends 7 Jan. | `Config/Advent` (self-test asserts) |
| Server | Claim / Restore / FreeGift. The day is saved (SaveNow) BEFORE it pays, so it never pays twice. Candy Canes +1 every 60 reps (x2 holiday pass, x1.5 Rush Hour). Analytics `Xmas_Advent_Claim`, `Xmas_FreeGift_Claimed`, `Xmas_GoalChip_Seen`, `Xmas_First60s_Growth`. | AdventService, Main, MachineService, MonetizationService |
| Calendar window | Kit.Modal "ADVENT CALENDAR", 640 x 420: 6 x 4 grid of 3D presents (ViewportFrames, 4 colours, gold on big days; the redo changed these to icon tiles). Ready = gold box, pulse, OPEN!; opened = check; locked = lock ("Opens in 3h 12m"); missed = ice + MISSED (R$ 25 RESTORE once the dev product exists). Footer "2 PRESENTS TO OPEN!" / "Next present in 5h 02m". | AdventClient |
| Reveal | Present pops, shakes with rising ticks and soft ring glow (no rays), flash + boom, ribbons and snow, reward tile pops (LevelUp), name slams in (HofThump), +Candy Canes, coins fly. Big days: longer shake, drum roll, TitleUnlocked + fanfare. Reduced Motion: no shake or burst. Tap to close. Normal ~2.6 s, big ~4 s. | AdventClient |
| Top bar | ADVENT pill (red dot when ready; never opens by itself) and CANDY CANES counter (icon rbxassetid://106741575929115). | AdventClient, TopBar PILLS.Advent |
| Goal chip (removed) | "CHRISTMAS ALTERS: n / 150" in the right column; tap = calendar. | AdventClient, RightColumn.Allowed.XmasGoal |
| Tree (replaced) + free gift | Tree by the gym door with a red FREE GIFT! present. First prompt: 500 coins + 25 canes (or day 1 if open); after that, the calendar. The gift hides once taken. Moved to ServerStorage while the event is off. | Workspace.Gym.StarterGym.Xmas, AdventService |
| Come back card | "... Advent day N: a mystery present!" added to COME BACK TOMORROW. | ComeBackClient |
| Title | TitleChristmas "Christmas Spirit" (Epic), only from day 7. | Config/Titles |

## Server events, launch, pass (Phases 2f, 2c, 3, 5, 6)
| Item | What it does | Where |
|---|---|---|
| Spurt steps, gifts | Spurt steps 25/50/75/90% (from 2e); gifts every 5 min to 60, rolls at 20/40/60. | Config/GrowthSpurts, Config/Playtime |
| PROTEIN DROP (removed) | Every 15 min, x2 gains server-wide for 3 min. | Config/ServerEvents, ServerEventsService, ActiveBoostsClient |
| Gift drops (removed) | Every ~10 min; first to open 30 canes, others within 40 studs 10; gone after 60 s. | ServerEventsService, AdventClient |
| GIFT RUSH (removed) | 15:00, 19:00, 23:00 UTC, a present a minute for 10 min. | ServerEventsService |
| AFK gift chair (removed) | 25 coins a minute sitting + 5 canes every 20 min. | Xmas.AfkGiftChair |
| Launch | LiveEvents "Christmas" ON for Sat 5 Dec 15:00 UTC; GO TO = Coach Dex; reward = title **Launch Day 2** + 30 min x1.5. The 10 s tree cutscene was cut to a 3 s reveal. | Config/LiveEvents, VFX/LaunchCutscenes, Config/Titles |
| Kill switch | Creator Hub config `Xmas_Enabled` = false hides every Christmas thing. | `Config/Advent.Active` |
| Holiday pass | x2 Candy Canes code is in (Player attribute `Pass_HolidayPass`); needs the pass. | AdventService.OnRep, note in Config/Advent |

Studio test switches (work in Studio only): `Workspace.TestChristmas = true`, `AdventTestDay` 5 / 7 / 8, `FastEvents` = true; admin `ServerEventsService.DropGift()`.

## Map (26 Nov, placed by code, MapAudit clean; tree since replaced)
ChristmasTree (generated mesh, asset 123982080224479) at (10, -12), 7 x 11 x 7, right of the door outside the 10-stud main path (door x -5..5); FreeGift at (7, -8), standing spot (5, -6). MapAudit copy in `ServerStorage.Tools.MapAudit` (no board checks).

## Owner to do
- (Retired 15 Dec, do not do) Create the dev product "Restore a present", 25 R$, id into `Config/Advent.RestoreProduct` (0 = RESTORE hidden).
- (Retired 15 Dec, do not do) The holiday pass (Phase 6) needs a game pass id.
- Creator Hub configs `Launch_Christmas_Time`, `Launch_Christmas_Enabled`, `Xmas_Enabled`: only the owner can add them (code has defaults).

## Not done (as of 26 Nov; the 27 Nov redo may have changed some)
- **2f.2** NPC fill models posing weaker in a newcomer's first 2 shows (RUNWAY join invite exists). **2f.3** ROLL READY chip.
- **2c.1** friend invite = bonus present for both, **2c.3** experience notifications, **2c.5** 7-day streak inside the calendar + weekly code.
- **3 winter look** per gym (snow on roofs/ledges/street, garlands on racks, a tree per gym, frosted windows, snowfall): only one tree + presents existed; needed the layout-table -> MapAudit process per gym.
- **4 Christmas alters** (Candy Cane, Gingerbread, Frostbite Titan) + Christmas Shop stall: needed skin textures (ChatGPT art pipeline).
- The arrow to the free gift in the first 30 s was replaced by the FREE GIFT! label (it would fight the tutorial).

## Checks not run (Phase 7, as of 26 Nov)
- Phone timing, FPS, memory, mobile buttons. Free gift and chip worked in PC Studio.
- Once-per-rejoin / second server: by design (saved + SaveNow before paying), multi-server not run. Days 1-5 / day 6 lock and missed = ice passed; Restore needs the dev product.
- Sounds not checked by ear. Candy Canes 40-60/h not measured.
- Countdown / reward / NEW popup not run end to end (TestLaunchIn); kill switch not run with a live config.
- The free-gift prompt itself was not pressed (the tutorial anchors you at the bench, so the distance check refused, which is correct); tested through the same server function.
