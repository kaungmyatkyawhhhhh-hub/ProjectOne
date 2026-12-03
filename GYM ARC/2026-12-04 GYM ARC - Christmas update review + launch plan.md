---
date: 2026-12-04
tags: [gymarc, christmas, launch, liveops, review]
---
# GYM ARC: Christmas update review + launch plan (4 Dec)

Launch: **Sat 5 Dec 15:00 UTC** (21:30 MMT). The owner publishes. Sources: [[2026-11-25 GYM ARC - CHRISTMAS UPDATE build brief (5 Dec)]], [[2026-11-27 GYM ARC - Christmas event redo plan (ChatGPT + Gemini + Gym League study)]], the Christmas Progress notes (26 Nov - 3 Dec), [[Progress/2026-12-04 GYM ARC - Analytics snapshot (system audit)]], [[Progress/2026-12-04 GYM ARC - System audit + monetization (revenue sim)]], [[Brain/Methods/Launch gate]], K05, K08, and a read-only look at the Studio build (place 80031260599632, 4 Dec, Edit mode, nothing changed).

## 0. The situation in numbers
- Live (old build): DAU ~1,470, CCU ~11-20, D1 7.1%, D7 1.4%, payer 0.29%, R$ ~1,000/day. 86% phone + tablet.
- After the GEM update (7 Nov) Home rec impressions jumped to ~60K/day, then faded in ~5 days ([[2026-11-16 GYM ARC - Why the CCU fell (ads stopped, rec boost faded)]]). An update buys about one week of Roblox attention. **What decides December is whether the players from that week come back on days 2-7** (the signal Home ranks on).
- The Christmas build also carries the GS2-4 wall fix, the calmer first 10 minutes and the removed nag pop-ups. That is half the value of this publish.

## 1. Built vs the brief
**Built (Studio, saved, not published)**

| Piece | State | Where |
|---|---|---|
| Launch | LiveEvents "Christmas" (CHRISTMAS STRONGMAN) 5 Dec 15:00, 24 h countdown card, 10-min gather, 3 s reveal cutscene, reward = Launch Day 2 title + 30 min x1.5, NEW popup 3 days, Updates entry first | Config/LiveEvents, VFX/LaunchCutscenes, LiveEventClient/Service |
| Kill switch | `Xmas_Enabled` (Creator Hub Config) hides everything | Config/Advent.Active, LiveSwitches |
| Whole-gym makeover | lights, garlands, wreaths, peppermint plates, snow outside, entrance arch, winter look in all 6 gyms | Workspace.Gym.StarterGym.Xmas (2,758 parts), Town.*Gym.Xmas |
| Winter Yard | through the back wall: landmark tree, free gift, lift rig, Candy Cane Shop, Frost Titan pedestal (client-side turn) | Xmas.Yard, Xmas.LandmarkTree |
| MEGA GIFT LIFT | every 10 min (first after 2), 30 s join + 60 s lift, banner with GO, target max(90, 90 x n^0.85), 5 + 20 canes, 2x EXP 3 min for all | Config/Advent.Lift, MegaLiftService, MegaLiftClient |
| Candy Canes | +1 / 60 reps (x2 pass, x1.5 Rush Hour), lift, calendar, codes, invites | AdventService |
| Candy Cane Shop | Santa Hat 40, Gingerbread 200, Frost Titan 750 (save-first, refund on fail) | Config/Advent.Shop, AdventService buy |
| Advent calendar | 24 days, days 1-5 open on 5 Dec, one a day, missed days stay claimable to 7 Jan, reveal + sound, CHRISTMAS window tab | Config/Advent, AdventClient |
| Free gift | 500 coins + 25 canes | Xmas.FreeGift |
| Invite | both get 25 canes | FriendService, Advent.InviteCanes |
| Notifications | opt-in after a claim; Xmas message id slot | Config/Notifications |
| Codes | XMASWEEK1-5 (canes + coins/rolls/shakes), each ends on its week | Config/Codes |
| Music | XmasBells + Jingle Bells while the event is on | Config/Sounds |

**Cut on purpose (27 Nov redo):** Gift Rush, AFK chair, falling gift drops, Protein Drop, the n/150 chip, the 10 s cutscene, cane dumbbells. Missed days no longer freeze (Restore product not needed).

**Missing / broken**

| # | What | Impact |
|---|---|---|
| A | **Calendar big days 14, 21, 24 give nothing.** Their unlock ids `AlterSnowLifter`, `HatSanta`, `AlterFrostbiteTitan` are not read anywhere: the shop items are `Gingerbread`, `SantaHat`, `FrostTitan`, and no Snow Lifter alter exists. The reveal shows "SNOW LIFTER alter" / "GOLD SANTA HAT" / "FROSTBITE TITAN alter", then the kid owns nothing (only the canes). Day 7's title works. | Kids who come back 14 days feel cheated on the exact days that matter. **Must fix.** |
| B | **No Robux in the event.** The holiday pass has code (`Pass_HolidayPass` doubles rep canes only) but no pass in Config/Monetization; no cane packs. | Christmas earns 0 R$ directly; 25-26 Dec is the year's biggest Robux-gift-card week. |
| C | `Notifications.XmasMessageId = nil` | Falls back to the daily message (works, less specific). |
| D | Not tested: real phone FPS with ~2,760 Xmas parts in the starter gym + 5 other gyms; 2-player lift; launch end to end with `TestLaunchIn`; kill switch with a live config; the "camera stuck after launch" seen once on 30 Nov; Frost Titan / Gingerbread worn by a low-alter player. | Launch gate lines still open. |
| E | Owner-side: Creator Hub configs, pass/product ids, event page, icon/thumbnail swap, title. | See the checklist. |

## 2. Owner launch checklist (Launch gate)
**Today, Fri 4 Dec (before ~15:00 UTC, so everyone sees the 24 h countdown)**
1. Creator Hub > Configs: `Launch_Christmas_Time` = `2026-12-05 15:00` (text), `Launch_Christmas_Enabled` = true, `Xmas_Enabled` = true (+ `Xmas_CaneMult` = 1 if change 3 below is built). These are the undo levers; the code defaults already match.
2. Creator Hub > Monetization: make the **Holiday Pass** (249 R$: x2 Candy Canes + gold title) and, if change 5 is built, two dev products **"300 Candy Canes" 99 R$** and **"1,000 Candy Canes" 249 R$**. Send Claude the ids.
3. Creator Hub > Engagement > Notifications: message "Today's Christmas present is ready!" Send Claude the id (`Notifications.XmasMessageId`).
4. Creator Hub > Events: an Experience Event "CHRISTMAS STRONGMAN", 5 Dec 15:00 UTC to 7 Jan, with the Christmas thumbnail. It puts **Notify Me** on the game page.
5. Studio (after Claude's last fixes): Workspace `TestChristmas` = false, no `FastEvents` / `TestLaunchIn` / `AdventTestDay` attributes, File > Save, **Publish**.
6. Game page > Servers: **restart outdated servers** (old servers keep the old build and never show the countdown).
7. Phone check, 10 min, fresh account (Launch gate line 1): the countdown card shows; no Christmas content visible yet.

**Sat 5 Dec, 14:30-15:30 UTC**
8. Be in game at 15:00 on a phone: cutscene, NEW popup, CHRISTMAS window, a Mega Gift round, buy the Santa hat.
9. Right after 15:00: icon -> `Assets/icon_2026-11-27/v9/gymarc_v17_xmas_512.png` (or the snow-logo version); Christmas thumbnails first; title **`[🎄 XMAS] GYM ARC`** (one emoji, replaces 🏅); description line 1: "CHRISTMAS: lift the giant Mega Gift with friends and earn the Frost Titan body!"
10. Update Announcement (60 chars, the only message that reaches under-13s): "CHRISTMAS: lift the Mega Gift, win the Frost Titan!"
11. Group shout + Discord: the update + code **XMASWEEK1**. A TikTok clip of the Mega Gift burst.
12. 1 h after: Creator Hub > Error Report (the 9 Nov fonts publish made 110K errors/day). If something breaks: `Xmas_Enabled` = false, no republish needed.
13. Ads: none at launch unless the game page has a video (ad players D7 0.23%; Tap: no video = ~2% of clicks play). The $200 stays for 19-23 Dec.

**Mon 7 / Mon 14 Dec:** read the funnels (Progression GS2->GS4, FirstMinutes, D1 cohorts 5-7 Dec, payer %, custom events Xmas_*). Compare with the 4 Dec snapshot.

**Thu 7 Jan:** icon + title back to normal (event ends 00:00 UTC 7 Jan in code).

## 3. Ranked changes to make it land better (safe to build in the next hours)
Goal: come back daily through December, share, spend. Simple beats complex: each is a config or a small code change on top of what exists.

| Rank | Change | Why | Effort | Where |
|---|---|---|---|---|
| 1 | **Fix big-day rewards:** day 14 `unlock = "Gingerbread"`, day 21 `"SantaHat"`, day 24 `"FrostTitan"`; names "GINGERBREAD body", "SANTA HAT", "FROST TITAN body". In `pay`, if the item is already owned, give its price in canes instead (so buyers aren't punished) and dress/equip it if a skin/hat. | The whole calendar's "come back for day 24" promise is broken today. | S | Config/Advent.Rewards; AdventService `pay` (line ~73) |
| 2 | **Show the next big day everywhere:** CHRISTMAS window header line "GINGERBREAD FREE in 3 days · FROST TITAN FREE on day 24"; the COME BACK TOMORROW card names tomorrow's reward when it's a big day. | A visible free prize with a date is the strongest D2-D7 hook for kids; today it's "a mystery present". | S | AdventClient (footer/header), ComeBackClient |
| 3 | **Live cane multiplier** `Xmas_CaneMult` (Creator Hub Config, default 1) applied to positive cane gains from Reps and Lift, with a "2x CANDY CANES" chip when > 1. | Weekend / Christmas Day events from Creator Hub with no publish (K08: live switches). | S | AdventService.AddCanes, ActiveBoostsClient, LiveSwitches |
| 4 | **Holiday Pass wired:** Config/Monetization.Passes `HolidayPass` (id from owner), x2 on rep AND lift canes, a pass card at the bottom of the REWARDS tab, gold title. Never a pop-up. | The only Christmas Robux item; passes sell best here (VIP, Auto Rep). | S (+owner id) | Config/Monetization, MegaLiftService pay, AdventClient REWARDS tab |
| 5 | **Candy Cane packs** (300 / 1,000) shown only when the shop says "not enough" and on the Frost Titan card ("Get it now"). | Christmas Day Robux; dev products were 64% of Tizzy's money. Shown at the moment of want, not as a nag. | M (+owner ids) | MonetizationService ProcessReceipt -> AdventService.AddCanes; AdventClient NotEnough |
| 6 | **Progress on the want:** Frost Titan card "320 / 750" bar, and a billboard on the pedestal "FROST TITAN · 750 canes · shop closes 7 Jan". | Makes the goal readable from the yard; "limited" is honest (it really ends). | S | AdventClient shop cards, Xmas.Yard.TitanPedestal |
| 7 | **First Mega Gift of the day pays +25 bonus canes** ("DAILY BONUS"). | A second daily reason to come back, tied to the social activity, not another claim screen. | S | MegaLiftService pay (save `xmas.liftDay`) |
| 8 | **Group bonus during the event:** joining the group pays +50 canes (once) on top of the group gift. | The group (Update Announcements, shouts) is the only channel to under-13s; every join is a future notification. | S | GroupGift code path, Advent.Active |
| 9 | **Like prompt after the first Mega Gift burst** (once, no reward), if the existing LikeReward isn't already shown at a big moment. | Launch gate rule; the burst is the happiest moment; the like ratio fell 74 -> 68%. | S | MegaLiftClient on "GIFT LIFTED", existing like prompt |
| 10 | **Launch-gate test run:** `TestLaunchIn` = 60 end to end (countdown -> cutscene -> reward -> NEW popup -> camera returns), kill switch on/off, Studio 2-player test for the lift, phone emulator FPS in the yard vs a non-Xmas build, a GS1 player buying and wearing Gingerbread and Frost Titan, hat still worn after `EndsAt`. | Every open Phase 7 line; a broken launch costs more than any feature. | M | Studio Play only |

Not now (after launch): Duels / ranked arm-wrestle board (January), the cane dumbbells skin, a second event activity.

## 4. December LiveOps calendar (simple)
| Week | Dates | What turns on | Owner posts |
|---|---|---|---|
| 1 | Sat 5 - Fri 11 Dec | 15:00 Sat launch; calendar days 1-5 at once; Mega Gift every 10 min; Mon 7 = day 7 title (Christmas Spirit) | Code XMASWEEK1 (Sat), Update Announcement, group shout, clip |
| 2 | Sat 12 - Fri 18 Dec | `Xmas_CaneMult` = 2 for Sat-Sun 12-13; Mon 14 = **Gingerbread free** (day 14); Mon 14 read the data, small fix publish on Sat 19 if needed (Saturday rhythm) | XMASWEEK2 (Sat 12); announcement "Gingerbread free Monday!" (Fri 11) |
| 3 | Sat 19 - Fri 25 Dec | School break. **$200 ads 19-23 Dec** (only with a game-page video). 2x canes Sat-Sun 19-20; Mon 21 = Santa hat; **Thu 24 = Frost Titan free** (day 24); **Fri 25 = 2x canes all day** + the cane packs/pass are the gift-card moment | XMASWEEK3 (Sat 19); announcement 21 Dec "Frost Titan free on Christmas Eve"; 24 Dec "Merry Christmas: 2x Candy Canes today" |
| 4 | Sat 26 Dec - Thu 7 Jan | Catch-up: every missed day still claimable; 2x canes Sat-Sun 26-27 and Thu 31 Dec (New Year's Eve); "SHOP CLOSES 7 JAN" line from 1 Jan | XMASWEEK4 (Sat 26), XMASWEEK5 (Sat 2 Jan); announcement 3 Jan "Last days: Frost Titan leaves 7 Jan" |
| End | Thu 7 Jan | Event off by code (`EndsAt`); owned items kept; icon + title back | Next: January update (Duels / arm-wrestle board) |

Rules kept: max 1 Update Announcement per 3 days, 1 group shout per 7 days, no fake countdowns (every date above is real).

## 5. Risks to fix before launch
1. **Broken big-day rewards (14/21/24)**: fix #1 above. Highest risk to trust and likes.
2. **No Christmas Robux item**: the pass + packs need owner ids today; without them the event still works, it just doesn't earn.
3. **Old servers:** without "restart outdated servers" after publishing, old-build servers never get the event.
4. **Publish late:** if published after 15:00 Sat there is no countdown or cutscene (servers start already launched). Publish Fri 4 Dec.
5. **Phone performance:** ~2,760 Xmas parts in the starter gym alone, never measured on a phone (86% of players). Check FPS in the yard; if low, hide `Xmas.Makeover` string-light swoops first (looks, not systems).
6. **Error flood after a big publish** (9 Nov precedent): read the Error Report 1 h after; `Xmas_Enabled` = false is the undo.
7. **Camera stuck after the launch cutscene** (seen once, 30 Nov, unconfirmed): run the `TestLaunchIn` test.
8. **Skins on low alters:** Frost Titan is an alter-21 variant, Gingerbread alter-6; confirm a GS1 player sees the skin after buying (most players are below Alter 1).
9. **Low CCU:** at ~11-20 CCU most servers have 1-3 players, so the "lift together" is mostly solo. The solo target (90 taps in 60 s) is fine; don't raise it.
10. **Codes leak:** every XMASWEEK code works from launch day; keep them secret until their week.

## Not done here
- No web research on holiday updates (time); the plan uses the vault's Playbook/K05/K08 rules.
- No Studio changes, no git, no publish.
