---
tags: [gymarc, data, ccu, retention, ads]
created: 2026-12-30
---
# Why GYM ARC loses its players (Creator Hub, read 30 Dec)

Owner: launch ads gave ~30 CCU for about 3 weeks; now ~10 CCU, gone when the ads stop.

| Signal | Before | Now |
|---|---|---|
| New player session | ~10 min (early Nov) | ~3 min (mid Dec), ~4.5 min (26-28 Dec) |
| Still playing after 5 min | 37.6% (90-day average) | 19.7% (22-28 Dec), ~12% the week before |
| Home recommendation views a day | ~60,000 (11 Nov) | ~1,000-2,000 |
| New players a day | 10,033 (7 Nov) | 88-300 (23-27 Dec) |
| Ad session | 4.4 min (8 Dec ad, 50.10 USD) | 1.6 min (28 Dec ad, 26.24 USD, 2,237 plays; may lag 48 h) |

- Ad players, 56 days: 15,694, D7 0.18%, 6.1 min in 7 days. Home players: D7 2.13%, 18.4 min.
- Playtime fell on phone, tablet and (mostly) PC, also in weeks without ads: so not only ads, not only phone lag.
- Onboarding, 7 days, 3,299 players (mixed versions; steps 8+ are not usable): first rep 79%, 10 reps 67%, growth bar full 34%, Growth Spurt 1 30%, Ned or POWER BAR 16%.
- **Biggest leak: half the players who do 10 reps leave before the first growth.** Next: after the first growth, 48% never reach Ned or the POWER BAR.
- Since v5026/v5060 (26 Dec) new sessions went up from ~3 to ~4.5 min. v5404 has no full day of data yet.

## Which update? (owner: "i dont think its because of the first growth, we did like so many updates")

First growth is WHERE children quit, not what made it worse (it did not get slower).
New player session, minutes, read from the daily chart line:

| Days | All new players | "Other" source (no ads, no Home) | Published |
|---|---|---|---|
| 3-12 Nov | ~10 | ~9 | many until 12 Nov |
| 13-30 Nov | 9.3 -> 6.4, slow slide | 8.4 -> 5 to 6 | only 6 versions |
| 1-7 Dec | ~6.2 | ~5.8 | v2376 UI overhaul, ~30 more |
| 8-12 Dec | 4.1 to 6.0 (ads ran) | ~5.6 | v3222 to v3637 |
| **13 Dec** | **4.1** | **3.8** | **v3697 (12 Dec 23:45), v3733, v3755, v3762 (14 Dec 00:27)** |
| 14-25 Dec | ~3.0 | ~2.5 | nothing |
| 26-28 Dec | ~4.5 | ~4.6 | v5026, v5060, v5315 |

- **Main suspect: the four versions of 12-14 Dec.** Home, Friends, Search and Other all fell together, so it was not only the ads stopping.
- In them (2026-12-13 Studio handoff): exact strength and fatigue on bench, squat and deadlift (a max single costs ~65% stamina, 4 s wait, failed lifts stall, heavy reps slower), new bars and sleeve limits, side column moved into More, new loading screen, calmer bench effects.
- **Corrected later on 30 Dec, from the owner's own place files (2, 4, 16 Nov, 1, 13, 17, 28 Dec; scripts read outside Studio):** the heavy-lift rule skips players still in the tutorial, so it cannot be the main reason brand-new players leave.
- **New main suspect: the tutorial.** The 10 Dec audit (merged log) and the 13 Dec file differ:

| Step | 10 Dec | 13 Dec |
|---|---|---|
| Start | "Welcome! Lift to GROW TALLER!" | "Start your first set at the flat bench." |
| Bench reps | "Every rep fills your GROWTH SPURT bar" | "Build strength for your first plates." |
| After the bench | "Great set!", gets off by itself, pick a muscle | stays on the bench until the player leaves; "Lift a few more times to unlock heavier plates" |
| Until first growth | "Fill your GROWTH SPURT bar to GROW TALLER!" | no text at all |

- The 28 Dec copy still has the first three; the last says "Check your Growth Spurt goal to see what to train next." The FirstMinute path replaces them only for players in its share.
- A rep took 1.05 s (Nov), 0.75 s (9 Dec), 1.4 s (17 and 28 Dec copies): slower than ever.
- Strong match in time, still not proof. Not proven: which of these did it. The slow November slide has few updates in it, so it is mostly not one update (likely the launch rush and Home traffic fading).
- Not checked: which of these rules are still in v5404 (Studio was closed). Next: compare v3637 with v3762 and with the live scripts.

## The new first minute was never switched on

- Creator Hub > Configs has no key with "First" in it (searched 30 Dec). The code default for `FirstMinute_Share` is 0 (28 Dec copy), so new players still get the old start.
- Built 26 Dec: `Progress/2026-12-26 Publish sheet, first minute.md`. Before switching on: one Play on the newest version, because the lifting screen changed after 26 Dec.

## Old maps, looked at in Studio (copies, start spot of a new player)

- 1 Dec: warm brick gym, machines close (Squat Rack 26, Deadlift 14 studs from the start).
- 13 Dec: big grey hall, Squat Rack 40; the 1,299 pack stand is straight ahead in the first view.
- 28 Dec: bigger and darker, Squat Rack 84, Deadlift 81; the pack stand is no longer in that view.
- The layout changed around 8 Dec, not only on 12-14 Dec, so the map is a possible second reason, not proven.

## November (owner: "check november stuff too, game was peaked in november")

New players from Roblox Home only (same kind of player, so ads don't mix in), average of the daily minutes:

| Days | Minutes | Files / versions around it |
|---|---|---|
| 1-6 Nov | 13.0 | 1, 2, 4 Nov files |
| 7-25 Nov | 10.5, steady | 16 Nov file; 5 Nov: start strength 35,294 -> 0, early growths re-tuned; 12 Nov: shorter chapter 1 |
| 26 Nov-2 Dec | 8.8 | 1 Dec file: tutorial lifting no longer goes by itself (TutorialAutoReps false) |
| 3-12 Dec | 6.9 | after the UI overhaul v2376; 8 Dec: no auto-moves, new layout |
| 13-25 Dec | 4.2 | tutorial lost its words |
| 26-28 Dec | 6.0 | v5026, v5060 |

So most of November was steady; the fall came in three steps from 26 Nov on. The days with few Home players are noisy. Dates match, cause not proven.

What the 4 Nov version had and the 28 Dec copy does not:
- Every growth +4 inches (4'0" to 6'0" in 6 growths). Now the first is +4.3 (5'0" to 5'4.3"), the next ones about +0.5 (FirstGrowth table; body sizes also step up).
- Something new opened: Beach Gym at growth 1, Pro Gym at 3, Powerlifting at 5. Now nothing opens that way (Beach and Powerlifting stored away, Pro open for all; owner's 14-15 Dec replan).
- After the first growth: beat Benny at arm wrestling, he opens the Beach Gym.
- In the tutorial reps went by themselves and tapping made them faster; each step named the next muscle with gold arrows.
- Client scripts: 104 on 4 Nov, 178 on 28 Dec.

## Found in the code: the guided muscles were cut

From the 13 Dec file on (not in the 1 Dec one) `Onboarding.NextStep` jumps from StopBench straight to GrowthSpurt1: legs, core and back are never shown. Live v5404 still did this.

## v5406 = the November start back (saved 30 Dec, NOT published)

- Changed: `Config/Onboarding`, `TutorialClient` (the live half) and its `Round2`, `MachineClient`. Way back: v5404.
- Bench 8 reps, off by itself, legs, core, back 5 reps each with one GO button, then "Fill your GROWTH SPURT bar to GROW TALLER!". No pick card.
- In those counted sets the reps go by themselves after the first tap (or after 4 s); never outside them, so the AUTO pass keeps its worth.
- Seen in one PC Play as a new player: all steps in order, growth bar 90% after the last one, about 2.5 min after PLAY. Not checked: the growth itself and what follows, phone, FULL.
- Never publish v5405 (saved while the test switch was on, probably).
- `FirstMinute_Share` stays off; its players (`fresh`) still skip the muscles.

## Robux (Creator Hub, average a day, weeks counted back from the last day shown)

| Week ending about | Robux a day | Paying users a day | Payer rate | Robux per daily player |
|---|---|---|---|---|
| 9 Nov | 3,377 | 16 | 0.43% | 1.12 |
| 16 Nov | 2,953 | 13 | 0.29% | 0.65 |
| 23 Nov | 692 | 4 | 0.32% | 0.57 |
| 7 Dec | 540 | 1.7 | 0.15% | 0.47 |
| 28 Dec | 480 | 1.3 | 0.19% | 0.81 |

The big Robux fall was in the week after 16 Nov, when far fewer players came, before the December updates. Robux per player is about the same as in mid November, so players and playtime come first, not prices.

## Owner, 30 Dec

- Wants one big comeback update, not one tiny change at a time. November was fun but also overstimulating and laggy (dislikes): take the fun, not the mess.

## 4 November played next to today (30 Dec, one PC Play of a local copy, new player, nothing saved or published)

| | 4 November | Today (v5406, unpublished) |
|---|---|---|
| Why am I here | Benny scene first: "Lift THIS first, twig", "I'll show him", "PROVE HIM WRONG" | No scene for new players; it only sits in Settings, "Watch intro" (gone from the tutorial between 1 and 13 Dec) |
| Next goal on screen | Always: GROWTH SPURT 1 with %, NEXT YOU 4'4", NEXT: BEACH GYM | Not on the screen at the start |
| Weight | Went up by itself: 45 to 225 lb in the first bench set, "NEXT: 185 LB" bar | Plates put on by hand |
| Growth | READY TO GROW about 1 min 45 s after the first step (played fast by a script) | Bar at 90% about 2.5 min after PLAY; growth itself not seen |
| Right after growing | 4'0" to 4'4", gold flash, five menu buttons open, Benny: "The Beach Gym is my turf. Beat me at arm wrestling" | Not checked |
| Bad | Starter Pack 29 R$ card from the first seconds, invite card, eight menu buttons, coach box over the lower screen | Calm, clean, better gym and bodies |

Comeback update gets from this: Benny scene (short, skippable), next goal always on screen, weight goes up by itself in the first sets, grow then new gym and boss. Not back: early paid card, button wall. Not played: Beach Gym, the Benny fight, anything after growth 1.

## CCU and playtime are two different drops (30 Dec; owner: "i dont think the beach gym is the reason that ccu dropped", right)

- CCU fell 14-22 Nov: ads ended 7-8 Nov (up to ~13,000 ad players on the big day), then Home new players went 2,406 (14 Nov), 855 (16), 306 (19), 189 (22). Robux fell in the same week.
- Playtime was steady then (10.5 min, 7-25 Nov) and few updates came out. The Beach Gym left on 14 Dec, a month later. So no removal or revamp started the CCU drop.
- December then cut playtime (10.5 to 4.2 min), which makes it harder for Home to come back.
- Not an age limit: Creator Hub says Audience reach All Ages, access Public.
- Likely reason Home stopped: too many left early (37% gone within 3 min on 16 Nov) and almost no friends playing together. Roblox does not say it, so not proven.
- So a full revert would not bring the players back alone. Order: longer first 10 minutes, then a real update (gives about a week of Home views), then ads.

## 30 Dec: what the owner decided, and the new main room (READ THIS before touching the map)

- **The small warm brick room IS the gym.** Owner: "i like the inner brick room, the big room doesnt unite the players". A brick room inside the big hall was "like a gym inside a gym"; one big open hall was tried and rejected the same hour.
- **Members Gym and VIP Gym join straight onto it, like October-November:** Members = big door in the left wall (x -34.8, z -24), VIP = its mirror in the right wall. Back door (x 0, z -48) = the back room with the other machines, the pit and arm wrestling. Front = shops and street.
- **The tutorial never asks players to join the group** ("beg", "makes us feel pathetic") and never leads to the VIP gym (that gave dislikes). By accident it once led to the Members bench: 5,000 joined in 2 days, 1,500 in 2 days after the fix. The door and its sign do the work now.
- **"Click on green!" is removed** from normal reps (ActiveRep.NormalReps, off). Only a PR attempt keeps its bar.
- Plates go on by themselves after the tutorial (PlateRack.AutoLoad); by hand still works.
- Gym race on the wall: 10 minutes, tapped reps count, AUTO reps don't (GymRaceService, GymRaceClient). Gym characters make space as real players join.
- AFK players are welcome. Real server size read as 12 on 4 Dec.
- Way back: ServerStorage.WarmRoom_Before30Dec (attribute OldPath = old parent, Before30Dec = old place). 28 spare copies of machines are in there too; every exercise is still in the gym.
- Lesson: read the old map's notes BEFORE building a map change (Features/GYM ARC - Members Gym and Free Coins.md had the answer).

- **Same evening, after walking through it: "this is the weirdest gym ever".** Cause: small brick room inside the giant black building of 15 Dec, so the street front, lobby, ceilings and back were another gym. NOT SAVED. Rule: inside and outside must be one building. The real 4 Nov building (owner's file) = brick box x -44..44, z -90..-3, 16 high, small brick entrance; Members Gym (red) left and VIP Gym (glass) right of the front door, both facing the street. Asked the owner whether to bring that building back.

## 30 Dec, later: the owner chose the small brick gym ("this is better, if...") = THE PLAN

NOT the November building. Keep the new small brick room and change:
1. Middle (back) door leads to the **arm wrestling room, like Power Lifters**.
2. **Members Gym and VIP Gym see-through** (glass) from the brick gym, "so that players can flex and be jealous and want to go".
3. Brick gym **a bit bigger**: between now (66 x 52) and November (88 x 87).
4. Members and VIP Gym **smaller** (November ones were small, about 40 x 27; the new ones, 58 x 60, are too big).
5. **More equipment in the brick gym**, dumbbells named by the owner.
6. "a small gym with a **high ceiling** for breathability".

### Owner's own drawing (30 Dec), the final layout
- No separate extra rooms: "i want it all in the small room. and the middle doorway is just straight up to the armwrestling room".
- Drawing, seen from above: normal gym in the middle; Members Gym attached left, VIP Gym attached right, arm wrestling attached behind; **the fronts of all three touch the outside (street)**. No lobby and no giant black building in the drawing.
- Built: main room 82 x 70, ceiling 25.5; clubs 41 x 42 with glass fronts; arm wrestling 45 x 36 behind the middle doorway; 32 machines in the main room, every exercise. Way back: ServerStorage.SmallGym_30DecB (attribute OldPath) + place version 5415.
- Owner, after the first try: "members gym, vip gym, starters gym should have window that arent too big that shows the outside too"; "this small gym is unorganized, it needs to be organized. and a little bigger because all the equipments look too tightly packed".
- **Built, v5420 (saved, NOT published):** room 94 x 92 incl. the entrance strip with Coach Dex, ceiling 25.5; areas CHEST, SHOULDERS + ARMS, LEGS, BACK + CORE, dumbbells on the back wall, deadlifts in the middle; clubs 41 x 42 on the street; brick front, 6 medium windows; old black building, Barry's/Sam's corners, goal pedestal, PR bell, indoor leaderboards and Pro hall put away in ServerStorage.BigBuilding_30DecC. Way back: v5406 (before everything), v5418.
- Check: walk paths to every machine, club doors (closed for non-members in play), arm wrestling, street: all reachable; 0 script errors; no test flag. NOT checked: phone speed/look, FULL, boss fight at the moved table, several players.
- Owner, evening: pull-up bar and leg raise must look like one set -> same frame. Dark entrance tower + patchwork floor "look so weird" -> brick, wood frame, black sign, one flat floor. Arm wrestling "big with many tables everywhere like powerlifters", then "shouldnt be on the sides, it should be in the entire room" -> 94 x 46, 22 tables in 4 rows, small stage in the middle, no rails. 4 treadmills facing the VIP glass (CARDIO). "remove muscle of the day sign" -> gone (the 2x bonus still runs).
- Owner: "remove winter yard completely, i think christmas update should only have the season pass". Off: yard, tree, calendar, candy canes, cane shop, blizzard, mega gift (`Advent.PassOnly = true`). The Christmas Pass stays: cane rewards pay coins (1 cane = 40), cane quests became rep / muscle quests, points per rep (`XmasPass.RepPoints`). Way back: `ServerStorage.WinterYard_Removed30Dec`. Players' saved canes are untouched. OPEN: what leftover canes (some bought with Robux) become.
- Lesson: models without a PrimaryPart keep their old WorldPivot when only parts move; GO uses the pivot, so move WorldPivot too.
- **v5424, saved, NOT published.** Checked in Play: 22 tables + treadmills reachable with prompts, 0 script errors, 40 reps gave pass points, Pass card in More, no test flag. NOT checked: opening the pass window by a tap, a match at a new table, boss fight on the moved stage, tutorial to its end, phone speed, FULL.
- Owner, night, playing it himself: "I like this much better" (treadmill corner of the brick gym). Keep this look.
- Owner: club signs too high -> MEMBERS GYM / VIP GYM hang right above the doors (y 11), area signs at y 13.5 on rods. "we should remove 3d effect in gui, its pointless" -> `GlowUI.Tilt3D = false`, roll cards no lean. "season pass should use candy canes" -> a pass point IS a candy cane: 5 reps = 1 (premium 2), and every saved, bought or code cane pours into the pass (`XmasPassService` pour). This settles the leftover canes. Treadmill steps (`CardioMeters`) never counted for the pass; now they count as reps.
- Checked in Play: 50 saved canes became 50 pass points, 0 left, 0 game errors, no tilted plate. NOT checked: flat menus and the pass window by eye, treadmill steps after the fix.
- **v5429, saved, NOT published.** Camera: never changes on exercises (`LiftView` / `HeavyLiftCamera` attributes off); 6 machines measured, 0.0 degrees turn. Weights: `GlowUI.PlusMinus` = the treadmill's + / - on every machine, the real plates follow, small steps (45 -> 55 -> 65).
- PUSH meter on every exercise. Cause it was missing: `ActiveRep.Owns` still kept strength machines for the removed timing bar. Lesson: the live copies are `RepFeel.Round2` and `ActiveRep.Round2`, look at line 1 of a UI module before editing.
- Owner: "i alreayd got 455 lbs in a squat in like 1-2 min". Sim of the old rules: 2.1 min. Two causes: weights unlocked by level 95, and you could lift ~1.95x your working weight. Now: unlock levels 0/3/12/30/60/105/145/185/225/265/305/345, at most 15% over the working weight. Sim: 39 min squat only, 68 min training everything, nonstop. Growth Spurts at the same minutes as before (6,6,7,11,12,21,31). Older saves keep their weights (`progress.keep`, set once by `weightPace`).
- NOT checked: phone look, tutorial to its end with +, a real old save loading, FULL.

### November GUI, v5437 (saved, NOT published)
- Owner on the mock: "yes its good except for the lifting one, this one is better for lifting because it doesnt take up much space on the visibility". So: walking screen + every window = the real 4 Nov icons and black glass; lifting screen untouched.
- Switch `GlowUI.Switch.IconNov` (false = the metal look back). Code: `IconMenus.Nov`, `Walk`, `Calm`, `Paint`; old sources in `ServerStorage.Hud_Before30Dec`.
- Gym people crossed the arrival spot and filled the camera: an `ArriveView` box in `NpcPath` makes them go round it. 53 s of people in 280 s before, 9 s in 165 s after.
- FULL (508 s): every block passed or was explained. Old numbers in the test from the big building were lowered (lamps, machines, roof spots), and "reps" now uses the brick gym's own machines. FULL needs up to 15 min: wait for it.
- Seen once: in one long test Play mouse clicks were swallowed (`processed` true even with every ScreenGui off). Not repeated in three fresh Plays, also not after each test block. Cause unknown; if a player says taps do nothing, start here.
- NOT checked: tutorial to its end, speed on a real phone, several players, coach box in the new look by eye.

### New player played through, v5440 (saved, NOT published)
- A fresh player played bench, legs, core, back, first Growth Spurt, up to "GO TO SHOP". Buying the POWER BAR and beating Ned were not played.
- Fixed: the tutorial's green button lay on the stamina bar (`StatCard.walkStand` now also looks at `Tutorial.GoTo`). Seen with TRAIN; GO TO SHOP is the same button.
- Fixed: gym characters blocked machines (red OCCUPIED, prompt off). Before: 0 of 6 busy machines let the player on. After: 6 of 6 at once. `MachineService.NpcEnter` keeps the prompt on and marks the occupant `Yields`; `MachineKeyClient` shows OCCUPIED only for a real player. Lesson: the FULL test only picked free machines, so it never saw this.
- No FULL after these two fixes. Never publish v5438, v5439 (saved between, not checked).

### Tutorial played to its end, v5445 (saved, NOT published)
- GO TO SHOP, buying the POWER BAR (1,000 -> 400 coins), GO TO NED, F, win card, step 100: all work. The steps were played from test starts (step 29 and 30), not in one single run from zero.
- Fixed: plate pictures in Coach Dex's "All plates" list had width 0 (`PlateForgeUI`); your trainer stood in the lens after a GO button (`TrainerFollowClient`: picks again for 1 s after a jump); Ned's words, the win card and Dex's words lay over each other (`BossGateClient`, `StoryClient.cardUp`); Dex's old line about the PUMP SHOP in town.
- Tool lesson: Studio screen_capture does NOT draw BillboardGuis with AlwaysOnTop = true (the F sign over Ned). Check `Enabled` and the place, never call it missing from a picture.
- Never publish v5438, v5439, v5441-v5444. No FULL after these fixes.

### Weekly champion: picture made, waiting for the owner's yes (30 Dec)
- Owner: AFK players are welcome, AFK lifting counts ("thats how we get retention"). No separate AFK stage: players already use auto clickers.
- Plan: most total weight lifted in the week wins; only that number resets; two winners (everyone, and players who joined that week). Statue = the winner's own body in colour, on a dark stand with gold edges at (0, -49), plus a THIS WEEK board left of the Gym Race board.
- The old marble "strongest lifter" statue was removed on the owner's word (14 Dec, reason not written down). The owner has to say yes to this one.
- Reuse: `ShowOffService` (statue, ordered store), `LeaderboardService` (a new store per day already exists). A plain `Clone()` of the own character loses the muscle meshes: build the statue from the stage body, not from a clone.
- v5447 = the same game as v5445 (nothing built). Never publish v5446.

### v5455: weekly champion built + slow internet can't trap you (saved, NOT published)
- **Weekly champion** (owner: "Yes, build it"): `Shared.Config.WeeklyChampion`, `WeeklyChampionService`, `WeeklyBoardClient`, parts `ChampionStand` + `WeekBoard` in `Gym.WarmRoom`. All reps count, AUTO too, not the truck pull. The week starts Monday 00:00 UTC.
- **Loading** (owner on bad wifi: black screen, "Getting the gym ready..." for ever). Cause: Skip shows a Play button before the world is in; pressing it hid the logo, and `MenuClient` used up the press while `play()` could not run yet, so the game never opened. The Michroma font and the menu song also waited in the same slow line.
- Fix: the press is kept until the world is ready; logo, words and bar stay on screen ("Slow internet, still loading..." after 8 s); built-in font; the song loads after the menu pictures; last way out after 90 s. Old code: `ServerStorage.Loading_Before30Dec`. Studio switch `TestSlowLoad` = seconds late.
- Checked in one Play with the world 35 s late: Skip, Play, waiting screen, then the game opened by itself. 4 bench reps = 240 lb on the board.
- NOT checked: a really slow line, a phone, real saves of the week list, the change of week, big bodies on the statue. No FULL.
- Never publish v5448-v5454 (saved between).
