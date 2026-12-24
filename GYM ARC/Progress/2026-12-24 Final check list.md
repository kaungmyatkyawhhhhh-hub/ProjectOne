# Final check before publishing, 24 Dec (tutorial-audit)

Starts when the coordinator says the last save is in. Ends with READY or NOT READY and the blockers only. About 90 minutes.
Scripts to paste: `GYM ARC/Tools/final_check/` (1 to 5; compiled offline, not run in Studio yet).

**Blocker** = can't go on, loses progress or coins, a body that vanishes or breaks, a wrong product or price, a script error that repeats, text or a button that stops the first ten minutes. All else goes to the fix list, not in the verdict.

## FIRST in the final check: every spawn (v4822 is new code; coordinator, 24 Dec)
On film. Way out if it fails: attribute `Off = true` on `ReplicatedStorage.Shared.DressedFirst` (body-limbs or the coordinator does it, then everybody rejoins); details in `Patches/2026-12-24 dressed at spawn`.

| # | Look at | Good when |
|---|---|---|
| S1 | First join, from the tap on Play | body there within about 1 s, dressed, stays |
| S2 | Three respawns: plain, with gold, from a machine during a lift | the same each time; `Spawn(print, 12)` says PASS SPAWN |
| S3 | A growth spurt | body never gone for good, dressed |
| S4 | S1 and S2 once more on the phone at graphics 1 | the same |
| S5 | After each: every body part of the player has Transparency 0 five seconds later (read by script) | none left at 1, except the root part and what a glove hides |
| S6 | Second player joining while pictures load | **I can't:** a two-player test opens extra Studio windows, not allowed for me. Say so; it goes on the owner's 5-minute phone check. What I can do in my own Play: a copy of the body without clothes, given to the module, dressed later: must become visible |
| S7 | Frost Titan, on film (coordinator): take it from the Christmas calendar (day 24, free), wear it, respawn with it | the clothes stay on until the skin shows, never a bare chest; after the respawn: body gone for up to 0.4 s, clothes, then the skin |
| S8 | A skin's own preview window (money moved two body folders and did not open it) | body and skin there |
| S9 | Money's three signs: Coach Dex Supply "SHAKES, GYM MEALS, GEAR"; Pump Shop chalkboard "NEW: PUMP SUPPLEMENT"; Pump Shop shelf "SUPPLEMENTS"; also the small jars behind Coach Dex | readable, nothing removed is named |
| S10 | Old save, my own made-up one on temporary data (money tested its own: v4824, PASS) | loads once, spurts, coins, skin and items right, second join gives nothing more, 0 server errors |

Known rare case, shown offline only: a body that streams out while hidden and comes back stays invisible (phones short of memory). `Tools/final_check/offline_body_leaves_while_hidden.luau`, one-line fix sent to body-limbs.

## Recheck of the lifting screen, v4809 or later (first thing, about 5 minutes)
Since v4812 the lifting screen is ON for real, so `TestLift` is not needed. Edit: device `samsung_galaxy_a06`, `DarkOutfit` if it is not on yet; new player first. Way back if it blocks: `Lift = false` in Config/GlowUI and save (menus does that, not me). Taps: x = from the display's left edge, y = from the display's top minus 58. Never tap Auto: without the pass it opens a Robux window. Outcome = the yes or no for the lifting screen.

| # | Look at | Good when |
|---|---|---|
| R1 | Tutorial bench, "Tap 10 LB" (menus did not see it) | the 10 has its name; stamina, bar and Change are whole |
| R2 | Picker on bench and deadlift | all plate names, + clear of LIFT!, lifter visible |
| R3 | Missed rep; New best | "WAIT FOR THE MARK!" whole; "NEW BEST!" clear of Stop |
| R4 | Cable machine, one rep, wait for the banner to go | the weight is on screen |
| R5 | Gym Buddy card while the orange "can afford" bar is up (menus did not see it) | the bar steps aside, comes back after the X |
| R6 | Squat rack, walked up from the side and the front (menus did not see it) | rack and plates do not hide the lifter |
| R7 | North Star worn with the dark outfit, one lift | nothing pokes through, player easy to see |
| R8 | First wear of a skin (body-limbs' fix) | no bare chest while the picture loads |
| R9 | Player with many coloured plates: plate row scrolls (menus did not see it) | every plate can be reached, names whole |
| R10 | iPhone with a wide notch, picker | the 5 lb plate and its name are whole |
| R11 | Respawn on v4822 or later, on FILM (server LoadCharacter), with gold worn and without a skin. Also on the client, in its own thread: `require(game.ReplicatedStorage.Tools.GymArcDoctorOutfit).Spawn(print, 12)`, then LoadCharacter | body gone for about 0.4 s (known), then dark outfit, then gold; no bare frame, no flash of the avatar's own clothes; PASS SPAWN |
| R12 | First spawn after joining, on FILM from the tap on Play | clothes and body from the first visible frame |
| R13 | A second player's body, if possible without a second Studio window (not allowed) | clothes on, no bare frame; otherwise say "not tested" |

Passed on v4819 (24 Dec, 23:46 UTC): R1, R2, R6, R9, R10, and R8 for gold, jade, Inferno. Still open: R3, R4, R5, R7, R11 to R13, and the Alters window's own preview of gold and jade.
Known, not counted: grey patch at the knees; the first skin takes 5 to 9 s to go on; the first skin of a session may hide the body up to 0.35 s.

## Before that: second check (35 min, after body-limbs)
First 3 min: Edit gate, both switches off at the start. Both go on in Edit just before a Play and off right after it has started: `workspace.TestLift = true`, `ReplicatedStorage.DarkOutfit = true`.

**New lifting screen, old look around it (20 to 25 min).** Phone first, then PC.
| # | Do | Pass |
|---|---|---|
| L1 | Bench, new player: get on, read the screen | nothing covers the lifter; one clear thing to press |
| L2 | Picker: add plates, Undo, Max, LIFT! | bar, picker and label show the same weight; plate colours right |
| L3 | All four levels, Light to New best | the weight changes as the level says; New best is a real record |
| L4 | 10 taps | 10 reps counted and paid (Doctor Reps) |
| L5 | Stop, Change, Auto (never the Buy button) | each does its job at the first tap; a tap beside a button is not a rep |
| L6 | Lift until stamina is low | the ring shows it; still clear what to do |
| L7 | A weight-stack machine (Lat Pulldown) | no loose plates offered; label right |
| L8 | Ready to grow while on a machine | it says so or grows after Stop; no teleport |
| L9 | Record with heavy lift on | words readable, not under the new screen |
| L11 | Dumbbell exercise picker, new screen on | opens, readable, picks the right exercise (menus did not check it) |
| L12 | High pump; a big lift that fails | flame and words don't cover each other; the fail reads clearly |
| L13 | On a machine that shows the four faces: Change, pick, lift, Change again, three times | the old Light / Working / Heavy boxes never come back over the faces |
| L14 | `TestLift` with `TestGlow`, only a look | nothing doubled (the new look stays off for Christmas) |
| L10 | PC size: L1, L2, L5 again; off switch | keys shown on PC, old screen back when off |

How (menus, v4799): the real switch is `Switch.Lift` in `Shared.Config.GlowUI`, saved false. New player = only `TestLift`. Strong player = also `TestExisting`, `TestSpurts` 8, `TestMuscleShare` 0.5, `TestDataVersion` 0, `TestActiveReps` true (timing bar). Phone, on the Client: `TestPhoneSize` (844, 390), `TestInput` "Touch". Faces: deadlift 40,-3.5,-64, E, Change, then `PlayerGui.LiftSoul.Screen.LeftSide.Hard.HardPR` = New best, by instance path. Low stamina look: Client attribute `MaxStamina` = 700 (look only; also lift down to low for real).
Known, not new faults: "Repeat last set" and "About 7 reps" are missing; the plate row touches the hair on the deadlift picker. Fixed in menus' patch 14, not in v4799: the cut-off word at the end of the plate row, reps touching the weight, HOME's small phone words. Look at these three again in the final check.
To judge in Play: does the plate row hide the lifter on the deadlift picker (then it's a camera point for lifting); is "New best" clear when it loads the same weight as Normal, or less than Heavy (game rule, a decision for the coordinator). The grey face in the ring is probably the test account's own Roblox head picture: menus read the code, no other account was tried.

**Dark outfit for every player (15 to 20 min).** The coordinator's three main questions: easy to see, growth still shows, previews match. Owner: "they shoudl always have the dark grey sleeveless shirt and the new pants". Switch `DarkOutfit`. Doctor group `outfit` at each step, plus a picture.
| # | Do | Pass |
|---|---|---|
| C1 | Brand-new player (stage 0), phone: loading walk, first view after PLAY, tutorial to the first growth. `DarkOutfit` on in Edit just before Play, cleared in Edit right after the start (like the Test flags) | dark grey tank, long plain black pants from the first second; no white flash; looks good as a first impression, easy to see in every tutorial shot |
| C2 | First GROW, then stage 8, 20 and 25: one picture each from the same spot, outfit on and off | clothes stay the same, never bare, never vanished; **growing still shows** at a glance with the outfit on |
| C3 | Respawn at each stage; rejoin = a new Play as a returning player (test data isn't kept between Plays) | same outfit again |
| C4 | Squat, bench, deadlift at stage 0, 12 and 25, seen low and from behind | no skin through the pants |
| C5 | A bought gym fit (shirt "GymArcFit") on; a skin on; a skin tried on in the shop | the fit keeps its own shirt, legs get the long black pants; skins look exactly as before |
| C5b | Take a skin off; let the 6-second try-on in the shop end | the pants are back, no bare shins |
| C6 | Bosses, trainers, other NPCs | unchanged |
| C7 | Low graphics, near and far | same as C1 and C3; the player still stands out in dark corners |
| C8 | **Easy to see:** dark hall floor, squat pit and a dark corner, phone size, low graphics, outfit on beside off | you find the player at once, at every stage |
| C9 | **Previews:** My Body, Trainers, Shop, win card | the same clothes as the player wears |
| C10 | Switch off, then "top" | old clothes back; dark tank with black shorts |
| C11 | Settings, Watch Intro, Play, switch on | the big "future you" wears the dark outfit |

Known, no fault of the outfit (body-limbs): Hall of Fame statues of players keep the white tank and shorts; tank colours from the shop aren't drawn on these bodies today either, so that player shows the dark grey tank.
At the end, look in Edit that `DarkOutfit` is really cleared: the place saves by itself.

## Final check (about 90 min)
### 0. Edit gate, 8 min
- `1_edit_gate`: version = the last save; every switch in its last position (fill in the two new ones first).
- `D.TestFlags()`: the only FAIL allowed is `Workspace.FreshPlayer`. It must stay on while anyone presses Play. **Turning it off is the very last edit before the owner publishes, then D.TestFlags() again must PASS.** I do no edits, so the coordinator names who does it.
- The two old folders (MuscleShells, BodyStagesR16) are out of ReplicatedStorage.

### 1. New player, phone, graphics 1: 25 min (Play 1, TestLowEnd)
| # | Do | Pass |
|---|---|---|
| 1.1 | `5_server_doctor`, then the loading walk to PLAY | logo, music, steps; no error |
| 1.2 | Pictures 2 s and 4 s after PLAY | whole body in the right outfit, whole trainers |
| 1.3 | Follow only the arrows: first machine, first set | one goal at a time; reps paid |
| 1.4 | First growth, first record | body grows and never vanishes; no pop-up on top of another |
| 1.5 | Trainer reveal, first roll | closes; words readable |
| 1.6 | Sam: prompt, card, fight, win | first press works; coins paid |
| 1.7 | Go on to minute ten: coach orders, Items, Shop, Xmas, Daily | every window opens and closes; no price button pressed |
| 1.8 | Client Doctor, `failsOnly`; then `grips`, `ui`, `stamina` on a machine | 0 FAIL, or each explained by a picture |

### 2. New player, PC: 10 min (Play 2, normal graphics)
1.1 to 1.4 and Sam's prompt again. Keys shown are PC keys. Mouse and Space work on a machine.

### 3. Returning player, phone, graphics 1: 20 min (Play 3, TestExisting, TestSpurts 3, TestLowEnd)
| # | Do | Pass |
|---|---|---|
| 3.1 | Join | right body, coins and trainers; no tutorial |
| 3.1b | Patch 14: plate row's last word, reps beside weight, HOME's words on a phone | all readable, nothing cut or touching |
| 3.2 | Blizzard banner and growth card | card readable (was UGLY in v4793) |
| 3.3 | Squat rack, walk up from behind, left, right, front, far zoom | player seen 5 of 5 (was 3 of 5) |
| 3.4 | Big record on graphics 1 (server: raise plates) | readable, no stutter, label right |
| 3.5 | A boss after Sam: Zazz (server, during the Play: `TestStoryBeat` = "Benny", clear it, meet Zazz) | card, fight, win, next boss named |
| 3.6 | North Star owned: Items, Auras | right picture in both. Set the owned mark in the test player's data only |
| 3.7 | Red gloves on the smallest body | no hand through the glove |

**Never use the admin tool's North Star gift:** it goes through the limited stock, and I have not checked if a test Play can take one of the real 100.

### 4. Returning player, PC, high growth: 10 min (Play 4, TestExisting, TestSpurts 20 or more)
The outfit at stage 25, one bought skin, respawn, bosses, trainers and shop previews (after the folder move), Winter Yard, HOME.

### 5. Old save: 5 min
A save in the old shape loads once and keeps its spurts, coins and bosses. I read money-system's result and test one thing myself on temporary data. **A real player's old save is not loaded by me:** that needs FreshPlayer off, which would write to it.

### 6. Doctor's full run: 7 min (in Play 3 or 4)
Server `D.Run({})`, `D.ServerErrors()`; client `Run()` at phone size and PC size; `offline`, `lighting` in the hall.

### 7. Close, 5 min
Stop Play, `3_clear_flags_edit`, screen size default, version unchanged, lock DONE, verdict.

**If time runs out,** cut in this order: 4's Winter Yard and HOME, 3.7, 3.6, 2. Never cut 0, 1, 3.1, 3.5 or 6.
**A blocker found:** tell its session and the coordinator at once, go on with the rest; after the fix run that row, 0 and 6 again.

## Can't be tested by me, say so in the verdict
- Two players at once (so also another player joining in the dark outfit): it opens more Studio windows, which I don't do. Instead: the player next to NPCs, at low graphics.
- True graphics 1: `TestLowEnd` makes the game act as on a weak phone, but Studio still draws at its own quality.
- A real phone, a real purchase, a real old save, a full live server.
- After publishing, the owner's two minutes on a phone cover the first and last best: join, lift, open the Shop, leave, join again.

## Needed from others before I start
1. Coordinator: the final position of the new lifting screen and DarkOutfit switches, and who turns FreshPlayer off.
2. menus: the lifting screen's switch name. 3. money-system: the old save result.

## Very last step: FreshPlayer (coordinator, 24 Dec)
FreshPlayer stays ON until my last Play is over.
- **NOT READY:** leave it on, save nothing.
- **READY:** 1. Play stopped, nobody else in Studio, no Test flags, device default. 2. Note the version number. 3. In Edit clear `FreshPlayer` on workspace, nothing else. 4. `GymArcDoctor.TestFlags()` must PASS. 5. Save. 6. Read again in Edit: FreshPlayer is nil, the version number went up. 7. Lock line: "FreshPlayer is OFF, NOBODY presses Play until the owner has published" (a Studio Play would now write real saves). 8. Give the coordinator READY with that version number. Only the owner publishes.
