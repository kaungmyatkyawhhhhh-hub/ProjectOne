---
tags: [gymarc, tutorial, audit, founder]
created: 2026-12-10
---
# Tutorial audit against the 9-10 Dec changes (read only)

**Asked by the founder:** owner "do we need to change the early game or tutorial with these changes".

**How it was checked:**
- Studio (Edit) sources, read only: `Config.Onboarding`, `TutorialClient`, `MachineClient`, `MachineService`, `ProgressClient`, `Config.Muscles`, `Config.Story`, `FutureYouIntro`, `NextGoalClient`, `Guides`.
- No edits and no Play.
- Step numbers are left alone (they are saved).

**Short answer:** yes, small text fixes only, no step changes.
- The step texts were already moved to "Tap anywhere" and "Jump to leave". But **"Jump to leave" is wrong on phones**: a phone leaves only with the red STOP (MachineClient 10 Dec).
- The new slower muscle look makes three "is growing" lines and the "future you" promise untrue.
- Nothing in the tutorial sends players through the Store, Coach Dex or the Pump Shop.
- Nothing in the tutorial says EXP resets.
- The auto-leave still works: it fires the same `Leave` as STOP and does not depend on the button.

**Note on reading the steps in Studio:** `require(Config.Onboarding)` in Edit still returns a cached old copy ("Tap REP to lift!"). Read `.Source` or require a clone.

## Step table

| # | Step (saved number) | Says / does now | Stale? | Fix (exact new text) |
|---|---|---|---|---|
| 1 | GoBench | "Welcome! Lift to GROW TALLER!"; on another machine: "Jump to leave, then walk to the Flat Bench." | Phone: yes | PC: "Press SPACE to leave, then walk to the Flat Bench." Phone: "Tap STOP, then walk to the Flat Bench." |
| 2 | FirstLift | "Tap anywhere to lift!" (+ MachineClient: "Tap/Click anywhere to lift. When PUMP is full, tap again for x2!") | No | |
| 2→3 | first-rep card | "FIRST REP! YOU GOT STRONGER" / "+N coins! Every rep gives EXP." | No | |
| 3 | FillBar (8 reps) | "Every rep fills your GROWTH SPURT bar. Keep lifting!"; plate beat "Add a PLATE: heavier = bigger gains!" | Check | The plate beat shows only if a heavier plate unlocks during these 8 reps (MachineService `plateBeat`). With plates gated by total EXP it may never show (harmless). Owner to check in play. |
| 4 | StopBench (auto-leave) | "Great set! Pick your next muscle." Auto-leave after 1.2 s, repeated each second up to 4 times | No | |
| picker | (no step) | "Pick your next muscle: walk to a glowing machine, or tap <PICK>." | No | |
| 5 / 8 / 11 | GoSquat / GoCrunch / GoPullUp | "Next: LEGS! Tap GO TO SQUAT RACK." etc.; on another machine: "Jump to leave, then head to the …" | Phone: yes | PC: "Press SPACE to leave, then head to the Squat Rack." (Crunch Bench / Pull-Up Bar). Phone: "Tap STOP, then head to the Squat Rack." |
| 6 | SquatLift (3 reps) | "Legs are growing too! Do 3 reps." | Yes (slower look) | "Stronger LEGS! Do 3 reps." |
| 7 / 10 | StopSquat / StopCrunch (auto-leave) | "Strong legs! Now let's train your CORE." / "Nice abs! Now let's train your BACK." | No | |
| 9 | CrunchLift | "Your CORE is growing! Do 3 reps." | Yes | "Stronger CORE! Do 3 reps." |
| 12 | PullUpLift | "Your BACK is growing! Do 3 reps." | Yes | "Stronger BACK! Do 3 reps." |
| 13 | Goal (1 s beat) | "Your GROWTH SPURT bar is almost full!" | No | |
| 14 | GrowthSpurt1 | "Fill your GROWTH SPURT bar to GROW TALLER!" + GO TRAIN; REP card "Fill it to 100% for your GROWTH SPURT!"; milestone toast "You're growing. Keep going!" | No (height still grows) | |
| 15 | BeatBenny | "Beat BENNY at arm wrestling to open the Beach Gym!"; coach "… Tap fast!" | No | |
| 16 / 17 | GoAgency / Trainers | auto-finished, no text | No | |
| 18 | GoBeach | "The BEACH GYM is open! Tap GO TO BEACH GYM."; on a machine: "… Jump to leave, then GO TO BEACH GYM." | Phone: yes | PC: "The BEACH GYM is open! Press SPACE to leave, then GO TO BEACH GYM." Phone: "The BEACH GYM is open! Tap STOP, then GO TO BEACH GYM." |
| 19-28 | Coral, beach lessons, FillSpurt2, Grow2 | "Train your CHEST: do 10 reps!" … "That group is full! Tap GO for the next one." | No | (Separate from this audit: the data check suggests auto-finishing CORE/LEGS/BACK, [[2026-12-09 Growth levers - data check]].) |
| end | FinishedText | "Fill every muscle group to GROW. Jump to leave, then GO TRAIN for the next one!" | Phone: yes | PC: "Fill every muscle group to GROW. Press SPACE to leave, then GO TRAIN for the next one!" Phone: "… Tap STOP, then GO TRAIN for the next one!" |
| intro | FutureYouIntro (saved v3323, unpublished) | "THIS IS YOU..." / "...IN A FEW HOURS" with the max-build body | **Yes** | The full look is now only reached at Alter 25 (`Muscles.LookCurve` x = 31). Use "...IF YOU KEEP LIFTING". |

**How to do the device text (one place):**
- In `Config.Onboarding`, write the leave part as `{LEAVE}`, e.g. `"{LEAVE}, then head to the Squat Rack."`.
- In TutorialClient `setLine` (and where `FinishedText` is shown), replace `{LEAVE}`:
  - touch without a keyboard: "Tap STOP";
  - gamepad: "Press A to leave";
  - otherwise: "Press SPACE to leave".
- No step changes number.

## Muscle look (v3535): how much a new player sees change

Simulated with the live `Muscles.DrawLooksFromLevels` (a fresh clone of the module, every muscle at the same level). FastFirst goal = level 9. g = share of the full look, where 0 = the skinny base body.

| Moment | Drawn g now | Before v3535 |
|---|---|---|
| Join | 0.000 | 0.000 |
| Level 1 (end of step 2-3) | 0.008 | 0.079 |
| Level 3 | 0.026 | 0.262 |
| Level 5 (~half of GS1) | 0.048 | 0.476 |
| Level 9 = GS1 goal | **0.100** | **1.000** |
| Right after GS1 (goal now 20) | 0.108 (no drop) | 0.323 (it used to shrink here) |
| Level 20 = GS2 goal | 0.125 | 1.000 |

- In the first 5 minutes the body grows 0 → 0.10 of the full look. Before, it reached the full aesthetic look by the first Growth Spurt.
- Per tutorial set (3-8 reps) the change is about 0.01 g: invisible.
- So **no line may promise visible muscle growth in the tutorial.** That means steps 6, 9 and 12 and the intro's "IN A FEW HOURS".
- The good side: the old shrink right after Growth Spurt 1 (1.0 → 0.32) is gone.

## Other checks
- **Record Lift removed:** no tutorial step uses it. Stale texts outside the tutorial:
  - OfferClient:684 "+10% RECORD LIFT power";
  - AlterPopup:321 "% RECORD LIFT";
  - MaxOutClient "RECORD LIFT" (the event's own name: check whether the event still exists).

  FutureYouIntro "NEW RECORD!" is a cinematic word and can stay.
- **Machine cameras removed:** the tutorial doesn't use them. ProgressClient's lift camera only runs with the `LiftCamera` attribute. Benny's camera focus is the cutscene.
- **EXP never drops (v3534):** no tutorial text says reset, start over or KEEP/RESET. The GeneticsClient "Tap KEEP." is the genetics reroll, unrelated. Outside the tutorial: HallOfFameClient:189 "Your height, Growth Spurts, muscles and alters start over. You can't undo this." Check that this old confirm can't show any more.
- **Plates / Store:** no tutorial step targets the Store, Coach Dex or the Pump Shop. Plate tips appear later ("Get them at Coach Dex's PLATE SHOP", NextGoalClient); plates are still bought at Dex.
- **Top bar always on / Auto Train above the stamina card:** the REP card sits at the top centre and reserves its height (`Notify.Reserve`). Check on a phone that the always-on top bar doesn't cover it, and that GO TRAIN and Auto Train don't stack during step 14. Not played (owner tests).

## What feels worse in the first 5 minutes now
1. **The first Growth Spurt's GROW moment shows almost no muscle** (g 0.10): only the height (+4 in) sells it. If the funnel's 12 → 15 stretch drops on the next read, the cheapest lever is a bigger first point on the curve (`LookCurve {1, 0.10}` → 0.15). That is the founder's call, as the owner asked for slower.
2. **Phone players are told to "Jump"** when only STOP works: a dead instruction in steps 1, 5, 8, 11, 18 and the end text.
3. **The "future you" promise is now false** ("in a few hours" vs Alter 25).
