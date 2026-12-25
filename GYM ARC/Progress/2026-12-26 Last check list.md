# Last check list, step 7 (onboarding)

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
| Dribble and wave keep their own arm on the run (`Body.Posed`) | 11 of 11, ball arm at most 17 degrees off | 3 FAIL, up to 52 degrees off |
| Arm after a shoulder or elbow that is no number (`k ~= k`) | 12 of 12, 0 script errors | script errors in `StageBodyClient`; the scene still says ALL PASS, because it doesn't count them |
| Body after a place that is no number (`rest.v`) | 15 of 15 and 25 of 25 | 3 FAIL, the arm stays wrong |
Both faults of the tests (script errors not counted; `rest5 run` measured too early) are repaired by bodies and checked again by onboarding. All scenes: `run_all.sh` in `Patches/2026-12-26 body v19/test`, by bodies' own count 57 scenes, 0 with a FAIL. Offline only, the Play is still to come.

The save upgrade ran on a made-up version 0 save (stars, 3 skins, saved gift, limited copies, an unknown field): nothing lost, version 3, 2 legacy picks. Outside Play; the full load comes in Play 2.
