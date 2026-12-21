# GymArcDoctor: first verifier run (19 Dec 2026)

One Play over the place as it was (saved v4522 before Play, v4524 after). Temporary data: FreshPlayer, no DataStore writes. Founder lock held (gui-modern GymArcDoctor). The Doctor's own false alarms were fixed first, then each row was run once.

## Result per version

| Version / owner | What was checked | Result |
|---|---|---|
| bodies (round 5 live) | HEAD, FEET, WAIST, SPIKE, TIER, HEADLESS, CLOTHES on every visible body | PASS (110/0) |
| sunk-head proof | Riley: before 1.47, head sunk 1 stud 0.47, restored 1.47 | PASS → FAIL → PASS |
| v4377 bosses | NPCHOLD: every NPC prompt HoldDuration 0 | PASS |
| v4380 bosses | NPCPIN: prompt on the character, offset 1.2 | PASS |
| v4424 bosses | BOSSSEEN 6/6 visible at 9-213 studs, tags 150; BOSSHI Benny beaten = "Say hi" + visible | PASS |
| v4410 bosses/onboarding | BOSSLABEL locked reason at GS0; PREPLAY; GUIDE last arrow 0° off FlatBench | PASS |
| v4378 lighting | Starter hall: all 4 Facility gyms lit (93/101, 66/66, 19/19, 12/12), fill 1.00 | PASS |
| v4426 menus | NPC roaming OFF: Onyx and Coral still walked | **FAIL** → npc-pathfinding |
| v4516 auras | reveal with card up, and after close: no stuck Flash, no roll blur, CC/Blur back to base | PASS both runs |
| v4520 ambience | Onyx tag 3.4 studs over his head top (tag Y ≈ 9.6, head top 6.25); body in line with the others in the Pro gym shot | PASS by geometry; the shot shows his speech bubble where the tag sits, not the tag itself |
| money (offline row) | no "offline" text anywhere | PASS |
| prompts at GS1 | PROMPT + LOCKLABEL (arm tables open) | PASS |
| UI | OVERLAP PC + phone + picker open; CENTRE PC + phone lifting | PASS |
| UI phone + picker open | DONE (PlatesOpen) 94x57 px and LiftReadout 201x27 px sit in the middle 50% | **FAIL** → lifting/menus |
| Place.Health | 14 `*_Before*` backup folders inside the place | **FAIL** → coordinator |
| Stamina | could not drive reps from MCP | SKIP |
| Trainer, Chest | not run | - |

## Doctor calibration (its own false alarms, fixed before judging)
- The R15 `Head` is always hidden on GYM ARC bodies; `ClassicHead` is the drawn head (`headOf`). Used by HEAD, HEADLESS and BOSSSEEN.
- HEAD is measured along the torso's up axis: a body lying on a bench (Benny) or leaning (Coach Dex) failed the world-up test.
- PROMPT: a prompt held off by the tutorial is SKIP, not FAIL. PREPLAY no longer skips on AutoPlay.
- GUIDE: chevrons are paired by their tips; the last chevron is the one with nothing ahead of it (a path curves).
- UI: TestPhoneSize changes only the layout, so geometry is measured in the real viewport; CENTRE ignores slivers under 1.5% of the middle (a right-aligned label's wide frame).
- Bosses add-on: `hiddenOnScreen` reads the torso first.

## Things seen on the way (not fixed here)
- After a cutscene the camera stayed Scriptable, and OwnTagClient then keeps every boss name tag at MaxDistance 0.01 (tags gone) until the camera is Custom again. Most likely from my own long waits during the Growth Spurt cutscene (known trap), but if a player's camera ever stays Scriptable the boss tags vanish with it.
- The roll reveal card drew over a "YOU CAN AFFORD: BASIC LIFTING BELT!" banner that peeked out above the card.
- StoryClient `setRoamerHidden(id, false)` restores transparency but not prompts (read only, not reproduced).

Code: `Roblox Playbook/Tools/GymArcDoctorClient.luau`, `GymArcDoctorBosses.luau` (same as the place's `ReplicatedStorage.Tools`). Rows: `GYM ARC/Doctor checks.md`.

## Re-run: lifting's UI.Centre fix (v4526, 19 Dec)
- Fresh player: PC picker shut + open PASS; phone 844x390 picker open PASS (old maths still gives exactly 94x57 + 201x27, so the repro is the same).
- Existing player (TestExisting, temp save): PC picker open PASS (intensity row beside DONE, under the lifter); phone picker open PASS (2x2 tabs in the left strip).
- Calibration checked: an IgnoreGuiInset gui's AbsolutePosition top is -58 (probe), so +inset is right; a DONE planted at the centre FAILs (153x38), restored PASSes.
- Seen by eye, missed by the Doctor (→ lifting): on the phone the intensity PinRail.Rail shows over AUTO REP (IntensityClient hides it on phone, but here it was visible); "Working Set" text needs 92 px in a 59 px button. During a rep the PUSH meter (RepFeel.Meter 74x141) reads as a CENTRE FAIL: exempt it or move it.

## Re-run: npc-pathfinding's NPC.Roam fix (v4527, 19 Dec)
- Server `GymArcDoctor.Run({only={"roam"}, roam=true})` 3 times in one Play (temp data): OFF 0 of 20 walked every run; ON again 2, 2 and 3 walked. Was FAIL in the first run (Onyx, Coral). PASS. Switch left on.

## Re-run: lifting's phone faults (v4530, 19 Dec)
- Existing player, PC picker open: OVERLAP / SPILL / TEXTFIT / CENTRE 4/4 PASS.
- Same player, TestPhoneSize 844x390 set mid-Play, picker closed and reopened (the case that showed the rail): 4/4 PASS. By eye: no rail over AUTO REP, "Working Set" and "PR attempt" wrap inside their buttons.
- New, mid-rep on the phone with the picker open: the PUSH meter (RepFeel.Meter) sits on the readout and its "READY" word lands on DONE ("READY DONE" on screen). Doctor: OVERLAP x2 + SPILL FAIL, plus CENTRE on ActiveRep.Holder (254x43, the "REP 2 · DON'T LET THE BAR DROP" line near the canvas top: borderline). PC mid-rep: PASS. → lifting.

## Re-run: lifting's PUSH meter fix (v4532, 19 Dec)
- Existing player, TestPhoneSize 844x390, picker open: 4/4 PASS before reps, and 4/4 PASS with the meter showing (the Doctor run fired by a watcher the moment the meter appeared). Screenshot: meter + "CLICK!" left of the lifter, DONE and "0 Reps" clear. PC was PASS on v4530 and not re-run.
- The Studio MCP connection dropped once mid-Play (new connection id 05e2ffc0…, same Studio process); Play was restarted from scratch.

## 21 Dec: the last two rows, Trainer and Chest (saved v4534)

| Row | Result | Evidence |
|---|---|---|
| Trainer | PASS | Fresh player, MoneyCoach 24/25 parts visible at 5 studs, before and after the bench. Planted fault (all parts hidden) FAILs 0/25. |
| Chest | PASS | Admin SetMuscle proven. Chest 5M: UpperTorso width x1.139, depth x1.376 (twice). Control Calves 5M: x1.000 FAIL. Screenshots taken before and after. |

- Calibration: on the bench the trainer was 0/25 visible. That is by design (owner chose MOCK C on 9 Dec: TrainerCameraFade hides your trainer while you lift and brings him back when you get off; he did come back). D.Trainer now SKIPs while OnMachine. Vault and Studio copies match.
- `ServerStorage.Admin` is not in Edit; AdminService.Start makes it in Play. So the Chest check runs only in Play.
- GS0 note: 5M EXP only brings the chest look to 0.25 (the Growth Spurt cap), and that is still a +38% depth swell.
- Not run: growing the chest through real reps (the admin path was enough to prove the body side).

