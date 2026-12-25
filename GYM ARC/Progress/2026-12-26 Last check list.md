# Last check list, step 7 (onboarding)

## RESULT, 26 Dec: v5026 is READY
v5026 = v5024 + two small window fixes from menus (`Patches/2026-12-26 agency on a flat phone/patch_2_smallest_phone.luau`, `Patches/2026-12-26 shop words on a big PC/patch.luau`; both have UNDO inside). Never publish v5022, v5023 or v5025: Studio saved them with the test switch ON.

| Checked in Play | Before | v5026 |
|---|---|---|
| **Trainer Agency on 568x320** (true size) | chances hidden | all four pools show every chance, 12 px; names whole |
| Agency on 640x360, 667x375, A06, iPhone 14, 1024x768, 1366x768, 1920x1080 | fine | all 8 Rookie chances still there |
| **Shop on 1920x1080** | small words and prices in big cards | big and whole: four pages to the end, the DNA chances page, one item page |
| Shop on 1366x768 | same fault, smaller | four pages fine; also right after changing the size with the Shop open |
| Shop on the small PC and the A06 | fine | four pages, same look |
| Short Doctor, new player, A06 | - | 115 of 119 machines answer, 4 busy, 0 dead; 0 script errors; 4 FAIL lines are the measurement (3 words that are whole on screen, the trainer key read before it was set) |

After Christmas: Trainer Agency on 1920x1080, the chance sits half above its small grey pill, and the words under X3 and AUTO are small. On the small PC window, the title touches the coins when a player has 6 digits.

### Before that: v5024
v5024 = v5021, no game script changed, only checked further (owner's side: "Yes, check first"). v5022 and v5023 were saved by Studio during that check with the test switch ON: never publish those.

| Checked in addition | Result |
|---|---|
| **Trainer Agency** | 844x390 (iPhone 14): all four pools seen on phones, names whole, title, coins, X and tabs apart, words 12.4 px or more. Quick sell on and off, "x2" and "x3", names stay after a roll, phone to PC and back. All 8 chances show on six phone sizes: A06, S25 Ultra, iPhone 7, 14, 16 Pro Max, 667x375 |
| **GEAR tour** | with coins (belt, BUY, wraps, BUY, end) on iPhone 14; without coins (both labels, "come back for it") on the A06. The light is on the right card each time |
| **Pull-up camera** | all 12 directions PASS. Pro bar along the bar PASS. One quick 45 degree turn 0.15 s after getting on, no wobble. VIP bar not played (the room lets only VIPs in); measured in Edit: from both ends there is a free view |
| **Machines, old save, with the fixes** | 119 of 119 answer, 0 dead, rescued 0 |
| **Script errors** | 0 |

New small faults, after Christmas:
- **Trainer pictures load late:** the first time, the roll card and the Elite cards show only a coloured blur for some seconds; the second time they are there. Load them earlier.
- **Small words:** on 667-wide phones (iPhone 7 size) some words in the Trainer Agency are 10 to 11 px (Duke Ironside, The Shadow, MY TRAINERS, the prices under X3 and AUTO). On the Galaxy A06 the gear prices and X3 / AUTO are 11.3 px.
- **Trainer Agency on 568x320 phones:** the roll chances are still hidden (menus, by the code).

### Before that: v5021
v5021 = v5018 + three fixes (v5020) + the test switch FreshPlayer off. All Plays on temporary data; nothing published, nothing bought with Robux.

| What | Result |
|---|---|
| **Pull-up camera** (lifting's fix in `LiftView`) | Before: looking along the bar, the bar filled the screen (0.2 studs from the lens), and at size 14 a gauntlet did. Now 12 of 12 good: sizes 0, 13, 25, main and Members bar, phone and PC. The camera was never inside the body: 0 of 36 before the fix, 0 of 12 after |
| **Coach Dex, GEAR** (menus' fix) | Before: Champion and Diamond could not be reached. Now a swipe (phone) and the wheel (PC) reach all five levels in both rows; the tour still points right; one belt bought with coins |
| **Trainer Agency on a small phone** (menus' fix) | Before: title under the coins, names covered, no chances. Now one row, whole names, chances readable, Rookie and Hall of Fame, one free roll. PC unchanged |
| **Dead machines, forced** (v5011) | 76 dead without the fix, 0 with it |
| **Joins** | v5018: phone 20, PC 3, old save 3, respawn 1. With the fixes in (v5020): phone new 2, PC new 1; the two old-save Plays there ran without a machine count. Every counted start: 0 dead, rescued 0. 99 to 118 of 103 to 119 answer, the rest were in use |
| **Old save** | 12 of 12 PASS, three times |
| **Dumbbell curls** | fists on the handle at sizes 0, 1, 25 |
| **New player's start** | The whole start on phone and PC: PASS on v5018 or earlier. On v5020 again: phone up to the first set, PC up to the TRAIN button, PASS |
| **Windows** | Shop, Physique, Items, More, Trainers, My Trainers, Coach Dex on phone and PC; Shop and Agency on a 1080 screen |
| **Doctor** | server on v5018, player side on v5020, flags PASS, 0 script errors. Fails explained: old backup folders; Benny's spare copy; a glow that touches the Xmas tile; a crunch bench that a gym visitor was using (on again seconds later) |
| **Money update** | in: 12 / 40 / 175 rolls, 45,000 and 150,000 coins, gifts off |

Open points from before, now closed: the 200 extra coins were the 2-minute playtime gift; MORE is off the thumbstick; "(top right)" is gone.
**Not tested:** two players (owner: "Skip that test"; step 4b on the sheet), a real phone, a real purchase, waking a dead machine only by stepping on it.

**For the After Christmas list**
- **Pictures:** the North Star item pictures (Star Gauntlets too) are uncut dark squares that stick out over the card; all six bars share one picture.
- **Small words, phone:** "Next: Alter 26 (soon)" is 9 px, dumbbell names on the LIFTS page 9 to 11 px. On a 1080 screen the shop's words stay small in big cards.
- **Tour:** says EQUIP but points at UNEQUIP when the trainer is already on.
- **Two TRAIN buttons:** the E key picture and the green bar show at the same time.
- **Words over words:** "Keep training" stays about 4 s after STOP; a gym person's talking line lies over a hint card on the bench (PC); in a new player's first seconds the "Mid Chest" sign lies over their own name (PC).
- **Offers_Off = all:** the Shop opens on an empty BEST page.
- **Size 25, flat bench:** the rack's two posts stick through the upper arms.
- **Grey name tag "Mike O'Hurn · Daily Workout"** = Roblox's own tag of NPCs.Riley (Humanoid.DisplayName).
- **Pull-up:** turning the camera along the bar while already hanging still brings the bar close to the lens (left like that on purpose, the player turns it).
- **Old backup folders** in ServerStorage (16, Doctor BACKUP).

---
(older, as it was written then)

## TO DO ON THE FINAL VERSION (after lifting's machine fix v5001 and menus' calm phone screen)
Start only when menus has handed over. Any dead machine that isn't healed = stop, no READY.

**A. Machines, forced.** On the player's screen only: take about 76 machines out, put them back without MachineId, then give the id back.
- [x] (v5011, 25 Dec) Phone, new player: fix off 75 dead of 119, still 75 after 5 s; fix on 0 dead after 1.2 s, rescued 76. PC, old save: 76 dead, then 0, rescued 76. Original line: Doctor `MACHINES`, with `ReplicatedStorage.MachineSweepOff` = true: about 76 dead (proves that the check can fail). Switch gone: 0 dead within 2 s.
- [x] (v5011) Rescued Members deadlift, squat rack, incline bench on the phone, biceps curl on PC at size 25: 3 taps = 3 reps each, EXP and coins up, fists on the bar. Original line: Phone, PC, and once with an old save. Real reps on three rescued machines, one of them in the Members gym: hands on the bar, counter goes up, paid once.
- [ ] Step-on net alone: switch off, step on a dead machine, it wakes at once.

**B. Joins.** Since v5002 the player attribute `MachinesRescued` (Client) tells whether a start was bad: read it about 5 s after PLAY, then the Doctor's `MACHINES`. Good start: rescued 0 to 2, dead 0. Bad start, healed: rescued about 76, dead 0. No `MachineSweepOff` needed here, only in A. Some starts after a pause in Edit. Write down registered, rescued, dead.
- Before the final version (v5011, don't count for the 26): 2 phone starts and 1 PC start with an old save, all rescued 0, dead 0; respawn: 0 dead. Old save 12 of 12 PASS, also after the respawn.
- [ ] 20 on phone size, new player. 3 on PC. 3 with an old save. One respawn.
- [ ] `MachineSweepOff` cleared in Edit before the last save.

**C. Calm phone screen**
- **v5016 (26 Dec):** TRAIN LEGS is back: on the bar about 2 s after STOP, after 5 s "Tap the bar to train LEGS!" until the tap (phone and PC). New player to Growth Spurt 1, shop, Ned on the phone: PASS. Trash: each piece paid once (90 = 40 x 2.25 boost), small steps beside it 0. OPEN: after a far jump onto a piece the coins rose by 200 while the piece stayed; most likely the 2-minute playtime gift (Config/Playtime: 200 coins), the time fits. To prove in the next Play: far jump again well after minute 2, coins must not move. POSES line 4 s, then the arrow on MORE, +25 once. Switch off = the old screen, PASS.
- **FAIL v5016:** with four buttons (Growth Spurt 2 on) MORE covers 27x22 px of the thumbstick on 705x338. Menus moves it, and a guide then also waits for its button.
- The grey line "Mike O'Hurn · Daily Workout" = Roblox's own name tag of NPCs.Riley (Humanoid.DisplayName). After Christmas.
- FAIL v5011, phone: after the bench the bar says "GROW 50%" and nothing says LEGS for 30 s (the tap on the bar does go to the squat rack). Menus puts the words back. Fine in the same Play: TRAIN, bench arrows, TAP TO GROW, GO TO SHOP, POWER BAR, GO TO NED, his win.
- Trap in my own test: never run an execute_luau across a camera change (PLAY, STOP). Studio's tool sets the camera back to Scriptable, then the game hides TRAIN and every hint.
- [ ] The whole first ten minutes again, phone and PC, with it on: every step, at least as clear and as fast as before.
- [ ] Every arrow points at the button's new place: grow bar, SHOP, BODY, ITEMS, MORE, the "poses are open" line, Genetics, the first new item.
- [ ] The "grow" guide really points (trap: if its button isn't found, it counts as done and pays at once).
- [ ] A coach line leaves by itself, later guides still come, +25 is paid once.
- [ ] Trash: walking over it pays 40 once; standing still, walking to and fro and joining again pays no more than the limit; far away pays nothing.
- [ ] TRAIN shows = E trains, also with trash or a puddle right beside it. One prompt at a time.
- [ ] Boost list opens and closes, sound button in Settings works, calendar shows when a present is ready and is in MORE otherwise.
- [ ] Nothing under 12 px, nothing overlaps, body free. While lifting too.
- [ ] Switch off = the old screen, in a Play and at a new join. **If the first ten minutes are worse with it on, it goes off and that version is checked.**

**D. The rest of the repeat**
- [ ] Pull-up camera several times at 0, 13 and 25, nobody else in Studio. Inside the body once = stop.
- [ ] Both starter dumbbell curls at 0, 1, 25. A machine sample at 0, 1, 25.
- [ ] Shop, skin cards, Items, Trainers, Trainer Agency on phone, PC and a big PC screen.
- [ ] Doctor server and client. Then FreshPlayer off, version number, READY (says that the money update is in), pictures for the coordinator: shop, skin cards, Trainers, phone start, calm screen on and off.

## REPEAT on v4998 (25 Dec): STOPPED, one real publish stopper
**Dead machines.** In 1 of 7 starts, 76 of 119 machines did nothing on the player's screen: hands off the bar, no movement, counter stays 0 (the server counts the reps). Overhead Press, Deadlift and Barbell Row in the main gym and nearly the whole Members gym.
- Cause, proven: the client never set those machines up; setting one up again cures it at once. The same code is in v4994, and by lifting's reading of the 23 and 24 Dec copies very likely in v4935 too, so v4935 is probably no safer for this.
- Why the signal got lost, not proven: the bad start had the log warning "Exponential deferred event growth" 3 times, the 4 good starts where I counted had 0.
- Lifting has a fix ready (`Patches/2026-12-25 dead machines (lifting)`). **To check after it:** the planted fault fails before and passes after, then at least 8 starts with 0 dead machines.

Passed before that on v4998: the new player's start on the phone (loading, PLAY, first set, change weight, STOP, "tap to train legs"). Every tap in the log was mine. Bench and squat grips 0.00, main pull-up bar 0.09.
Still to do: pull-up camera several times, Shop, skin cards, Items, Trainers, starter dumbbells at 0, 1, 25, a machine sample, the Doctor.

## RESULT, 25 Dec, version checked: v4994 (three Plays, temporary data)
**Nothing found that stops the publish. No switch has to go off.** The unticked list further down is the plan as written before; this part says what was really done.

| What | Result |
|---|---|
| New player on the smallest phone: loading, walk-in, tutorial 10 of 10, Growth Spurt 1 by reps | PASS |
| New player on PC: the same start, weight change, stop | PASS |
| Old save through the real load path | 9 of 12, the other 3 were outdated expectations of the test (now corrected). Nothing lost, same after a respawn |
| All 26 body sizes, player with untrained muscles, on the drawn body | chest and head right on every one; sizes 1 and 23 needed more time to swap (right after about 5 s) |
| Growth scene with the button (12 to 13) | PASS |
| Frost Titan, five respawns | ice each time, never bare |
| Inferno, Frostbite, Black Marble at 25, and each switch off | PASS |
| Way back (`NewBodies` off, also after a respawn) | PASS, 0 FAIL |
| Doctor bodies, clothes, headless at 0 and 25 | 0 FAIL |
| Broken joint value, dribble, wave on the run | PASS, 0 script errors |
| **Speed**, 12 big bodies, phone size on this PC, 12 turns of 4 s mixed | new 25.7 ms a picture, old 26.0 ms, nobody 24.4 ms. Not slower. Not measured on a real phone |
| Windows, phone and PC | clean: Shop, Items (bag), Aura Roll, Road, Christmas, Pass, Physique, More, Crew. Trainers on PC: the known older fault |
| Offers off (one, some, all), refused-buy text, restricted player (no paid rolls, no DNA), quiet offer card | PASS |
| Script errors in all three Plays | 0 |

Machines (fists on the bar, picture looked at): "-" = not done.
| Machine | 0 | 1 | 13 | 25 |
|---|---|---|---|---|
| Deadlift | PASS | - | PASS | PASS |
| Incline Bench | PASS | - | PASS | PASS |
| Squat Rack | PASS | PASS | PASS | PASS |
| Pull-up Bar | PASS | PASS | PASS | PASS |
| Barbell Row | PASS | - | PASS | PASS |
| Pro dumbbells | PASS | - | PASS (picture only) | PASS |
| Flat Bench | PASS | - | - | PASS |
| Overhead Press | PASS | - | - | PASS |

**Small faults found (none stops the publish)**
1. Pull-up bar shows "0" at the top instead of "BW", for everybody. Fix prepared by lifting.
2. Phone, after Growth Spurt 1: the "NEW Poses, Arm wrestling, Supplements" card lies over the left edge of the GROW card for some seconds. For menus.
3. The small yellow arrow at the screen edge can lie behind the MORE tile. For menus.
4. `Offers_Off = all`: the Shop opens on an empty BEST page. Only seen when everything is switched off. For money.
5. Size 25 on the flat bench: the two posts of the rack stick through the upper arms, seen from above. For lifting / bodies.

**Seen once and not again:** in the first Play the pull-up camera went inside the player's own body, 5 of 5 times. In the two Plays after it 0 of 10 (phone, PC, old and new save, near and far, after a respawn, a real growth and the body switch). Most likely cause (not proven): menus was in the first Play by mistake, clicked, opened the Shop and left a loop running that kept setting the camera to Custom. No other Play had it. Lifting's `OwnBodyCameraClient` stays on hold.

**To repeat after the last two saves (menus, then lifting), because of those clicks:** the new player's start on the phone, a sample of machines at sizes 0, 1 and 25 that were only seen in that Play, then shop, Items, Trainers, pull-up "BW" and the Doctor.

**Not tested:** two players (owner: "Skip that test"), a real phone, a real purchase, the Items tabs on PC by click (Roblox's own "Favorite" window lay over them; they work on the phone), sizes marked "-".

---

Starts when **menus** hands over; no Studio before that. Order (coordinator, 25 Dec, after bodies saved v4988 with the new bodies ON): auras with the skins, menus one short turn, then this. Order and rules: [[2026-12-25 Everything before the publish]]. The full check of v4931 to v4935 is the base: [[2026-12-25 Last check v4931]].
Every line gets PASS or FAIL and a zoomed picture. A FAIL goes to its session; if it can't be fixed in time, its switch goes off and is tested off.

## Before the first Play
- [ ] Every session wrote: version, off switch, what it did NOT test. No switch named = ask first.
- [ ] Workspace has FreshPlayer ON and nothing else of ours. Doctor `TestFlags`, `Run`.

## Play 1: new player, smallest phone
- [ ] Join, PLAY, first 3 reps, Growth Spurt 1. No quiet offer in the first 10 minutes.
- [ ] No stars, Star Track or Hall goal anywhere (before spurt 25). One road, readable.
- [ ] Shop: three pages open, scroll, close. Prices readable, nothing under 12 px, no card cut off.
- [ ] Aura packs say 12 / 40 / 175 rolls. The website text is the owner's step: check that it is on the sheet.
- [ ] Menu faults: Christmas Pass, boss card, Trainers, Your Road words; locked plate names; talking bubble and growth card; music menu; FLAT BENCH card; top tiles while a window is open; Frost Titan picture in the calendar; GYM MEAL and x1; Physique 50%; "You can afford"; WRESTLE; VIP gift message; calendar end 7 Jan.
- [ ] PR ATTEMPT is never lighter than Heavy. Stand boards steel and gold. No visitor between camera and lifter.

## Play 2: old save, phone, then PC
- [ ] `GYM ARC/Patches/2026-12-26 last check/old_save.server.luau`: 12 of 12 PASS after load.
- [ ] Stars, Star Track and road show for this player. Saved VIP gift shows as ready to send (not tapped).
- [ ] Skin worn, change to Frost Titan, **five respawns**: ice each time, dressed, no bare moment at 0.3 s and 2 s. Then the 12 checks again.
- [ ] Hall of Fame: statues in the dark outfit, close picture.
- [ ] North Star aura and gauntlets on.

## Play 3: PC
- [ ] Three shop pages, road, calendar, Crew by a real tap, North Star page. 15 auras. Visitors walk.
- [ ] Quiet offers: Record card and side card show once, X closes it for good; none after a failed lift.
- [ ] Paid-random off (TestPaidRandomRestricted) and TestPolicyFails: no roll for Robux offered.
- [ ] Analytics: events of a new visit come once each, no error in the log.
- [ ] Off switches: at least `Offers_Off = all`, and every other new one, tested off once.

## Play 4: new bodies and three skins (owner, 25 Dec: "Yes, upload them")
Numbers from `Art/BodyAI/r54_sculpt3/v19/ladder/README.md`. Switch old and new in the same Play, same camera, so both are measured alike.
- [ ] **New player:** body at stage 0 (stock) and after the first growth. Pictures at 0.3 s, 2 s and 4 s after PLAY.
- [ ] **Old save:** `old_save.server.luau` starts at stage 17 (middle). Then stage 25. 12 of 12 PASS both times.
- [ ] **All 25 stages measured on the drawn body:** head 1.160 x 1.181 studs on every one; tall 5.50 (1), 5.74 (5), 6.02 (10), 6.29 (15), 6.55 (20), 6.81 (25), the rest from the README table. Limit 0.03 stud. If stage 25 reads 7.13, the size correction (`rig30.fit`) is missing.
- [ ] No stage smaller than the one before. Mixed training: big arms on a small trunk, big trunk on small legs.
- [ ] **Every machine:** start, one full rep, get off, at stages 1, 10 and 25. Fists on the bar, no arm through the body, no gap at the shoulder, elbow or knee. Walk and sit too: nothing comes out of the trousers.
- [ ] **Clothes:** dark outfit, a player's own shirt with a picture, light grey trousers (known: a fine hem line there).
- [ ] **North Star set, 15 auras, all skins** on stages 1, 10 and 25. Inferno, Frostbite and Black Marble: front, back, close, and each switch off once.
- [ ] **Respawn five times** at stages 1 and 25, and once in a skin: dressed, right stage, right skin.
- [ ] **Dribble on the run**, size 25 and 12, from behind with the normal camera: the ball meets the hand, the arm really pushes, no jump when the dribble starts or ends. Known: its low part is up to 17 degrees straighter. Then a wave on the run.
- [ ] **Arms after a broken value:** in the Client set one shoulder's and one elbow's Transform to a value that is no number for some frames, on the run (Play only, gone after Stop). After it: 0 script errors, arms swing straight again within a second, other people's arms unchanged. Same for a respawn right after it.
- [ ] Doctor client `{"bodies","clothes","headless"}` 0 FAIL at sizes 0 and 25; `GymArcDoctorBodies.Avatar(out)` for hair and hats. SPIKE and FEET only count here in the Play, offline they mean nothing (bodies).
- [ ] **A real growth spurt** by reps (0 to 1) with its cutscene, then the old save loaded with the new bodies on.
- [ ] Trainers, bosses, visitors, statues, the North Star stand and the shop pictures still have a whole body.
- [ ] **Speed:** 12 bodies close together, smallest phone, graphics 1. 60 seconds each: switch old, new, old again. Frames per second, slowest 1 %, memory. New may be at most 5 % slower than old.
- [ ] v4935 itself was never measured this way. "Old" here is its bodies inside the new version; the report says so.
- [ ] **Way back** (take `NewBodies` off `ReplicatedStorage.BodyStagesR15`): during a Play and at a new join. Bodies, clothes, grips and skins as in v4935, 0 errors. Then back to new.

**If it isn't clean:** READY goes out with the body switch on old and the three skins' switches off, tested in that state. A skin made for the new bodies must not show on the old ones.
**Known small faults the owner has seen** (no FAIL): block hands, softer forearm front on 1 to 6, ruffled inner elbow on 6 to 9, jump from stage 0 to 1.

## Two players
**Not run (25 Dec, owner: "Skip that test").** No extra Studio windows. The publish sheet says "never tested with two players" and has step 4b, 3 minutes with a friend right after the phone test. Gifts stay off in this version for the same reason.

## First of all: the starter machines by hand (can stop the publish)
Bodies could not get onto these with the test helper. New players use them first, so this comes before everything else.
**How:** walk up and press E (phone: tap the button), never `TestMachine` (it raises the Growth Spurt of the save). Normal game camera. Sizes 1, 13 and 25 with the Doctor's `SetSpurts(n)`; Growth Spurt 0 too, that is what a new player has. On each: wait for the bar in the hands, one slow full rep, pictures at the bottom and the top, zoomed on hands, elbows and head; then get off.
Measure: Doctor client `Run({only={"grips"}})` during the rep (fists within 0.3 stud), then look. The picture decides, not the number.

| Machine | 0 | 1 | 13 | 25 | Look for |
|---|---|---|---|---|---|
| Deadlift | | | | | bar not through the shins or thighs |
| Incline Bench | | | | | bar not through the chest or chin, back on the pad |
| Squat Rack | | | | | bar on the shoulders, not in the neck, not floating (`bars.shoulder` is new) |
| Pull-up Bar | | | | | both hands on the bar, head not through it |
| Barbell Row | | | | | bar not through the belly or thighs |
| Dumbbell curl, starter | | | | | handle in the fist, no gap at a strongly bent elbow |
| Dumbbell curl, Pro | | | | | the same |
| Flat Bench, Overhead Press | | | | | again, they are the first two of the tutorial |

FAIL = a hand off the bar, a bar through the head or chest, a gap at elbow or wrist seen from the normal camera. Known and no FAIL: a ragged seam at the wrist or a light ring behind the elbow, only from very close.

## The coach in front of the player
In bodies' picture (overhead press) the coach's arm covers the player's arm and shoulder: with the new body at size 0, with the **old** body at sizes 1 to 20. So the new bodies didn't cause it.
- [ ] Very first set of a new player, normal camera, phone and PC: run `GYM ARC/Patches/2026-12-26 last check/lift_probe.client.luau` in the Client during a rep. It names everybody who is drawn between the camera and the player's head, trunk, arms or hands. It reads only.
- [ ] Then once more with `NpcClearView` off: the probe must then find him, or it proves nothing.
- Why it may slip through (read in the patch): the fade skips anyone who stands less than 1 stud in front of the player, seen from the camera; it needs `OnMachine` and the normal camera; and it only knows people in the NPC folder.
- FAIL: a picture to the coordinator; lifting repairs it.

## Off switches, by session
**Bodies (v4988):** attribute `NewBodies` on `ReplicatedStorage.BodyStagesR15`; taken off = old bodies. Smaller ones there: `StraightArmsOff`, `StraightSwingOff`. The three new skins only show while `NewBodies` is on; with it off, today's skins.
**Lifting (v4954):** `PRHeaviest` and `NpcClearView` on ReplicatedStorage, `SteelBoards` on `Workspace.Gym.NorthStarStandV6`. Not seen in Play by lifting: the "Sold out" and "Over" boards.
**Money (v4940)**, Creator Hub > Configs. In a Studio Play: attribute `Live_<name>` on ReplicatedStorage, set from the Server.
- `Offers_Off` (text, commas between): item keys ("VIP, CoinsLarge"), aura packs ("AuraRolls3, AuraRolls10, AuraRolls50"), "Quiet", "Funnels", "all". Test each kind once.
- `Gifts_Enabled`: stays off. Gifts are OFF in v4940: no gift button or gift text anywhere. A gift already paid must still arrive.
- The Analytics fix: the word "Analytics" in `Offers_Off` puts back the old way ("all" does not). It works only once money's gift fix is in (shared slot after lifting); v4940 to that version have no switch. It is read when a player joins.

**Money, v4960**
- [ ] A refused buy says why: in the Shop (switch `RefusedBuy` in Config/GlowUI, ON), in Aura Roll, and on a small card with no window open. Use "already owned" and "offers off"; phone and PC; 12 px or more, nothing covered. Switch off once.
- [ ] No gift button or text anywhere. The old save's VIP gift credit is still there at the end (a gift of something already owned becomes a credit too).
- [ ] PlayerData changed, so the 12 old-save checks run on this version or a later one, never on an older one.
- Known gap, no FAIL: the Christmas Pass and Starter Pack windows say nothing when a buy is refused.
- Changed: PlayerData, PassSocialService, XmasPassService, ActionService, AuraRollClient, OfferClient, GlowUI, GlowStore.

**Gift test, not in this version, gifts are off** (Server, FreshPlayer ON, `TestNoPrompt = true` first so no Robux window opens): `TestGiftPick = "<friend id>:product:CoinsLarge"`, then `TestReceipt = "<product id>:<new id>"`. It arrives in about 1 s; the same receipt again pays nothing. The first player to join is the buyer.
- Use CoinsLarge only. (Read in the code 25 Dec: in Studio the gift inbox and the owner count use their own test stores, "GiftInbox_v1_Studio" and "PassOwners_v1_Studio", so a VIP gift and ":away" never touch the real ones.)
- Money tested with one player. Clear every Test flag before a save.

## Not used, on purpose
- `TestGiftInbox` writes to the real gift inbox, and temporary data never empties it: the test account would get a real free gift later.
- Buy buttons, prices, Auto Rep, the skins tab of Coach Dex: never tapped.

## Last
- [ ] Doctor, 0 script errors on server and client. Update the publish sheet (codes, packs, texts).
- [ ] FreshPlayer OFF, wait for the new version number, `TestFlags` PASS, READY with that number.

## Done ahead (25 Dec)
**The two last body fixes, run by onboarding (not their author), offline:** `rest5` and `rest6`, six scenes, each fix also taken out in a copy.
| Fix | With it | Taken out |
|---|---|---|
| Dribble and wave keep their own arm on the run (`Body.Posed`) | 10 of 10, ball arm at most 17 degrees off | 3 FAIL, up to 52 degrees off |
| Arm after a shoulder or elbow that is no number (`k ~= k`) | 11 of 11, 0 script errors | script errors in `StageBodyClient`; the scene still says ALL PASS, because it doesn't count them |
| Body after a place that is no number (`rest.v`) | 14 of 14 and 24 of 24 | 3 FAIL, the arm stays wrong |
Both faults of the tests (script errors not counted; `rest5 run` measured too early) are repaired by bodies and checked again by onboarding. All scenes: `run_all.sh` in `Patches/2026-12-26 body v19/test`, by bodies' own count 57 scenes, 0 with a FAIL. Offline only, the Play is still to come.

The save upgrade ran on a made-up version 0 save (stars, 3 skins, saved gift, limited copies, an unknown field): nothing lost, version 3, 2 legacy picks. Outside Play; the full load comes in Play 2.
