# Goal card stays before Growth Spurt 1, and TAP TO GROW! (gui-modern, 25 Dec 2026)
From onboarding's new-player test on v4912. Base v4916. Finished in Studio, NOT saved by me: the money session saves it together with "new gifts off" in one version.
Patch: `GYM ARC/Patches/2026-12-25 goal card before Growth Spurt 1/patch.luau`. Pictures: `before_after.jpg` beside it.

## What changed (2 scripts)
- **`Shared.UI.RightColumn`:** at 0 Growth Spurts there is no "-" and no "<", and an old saved fold waits. After Growth Spurt 1 folding works as before (an old saved fold applies again).
- **`ProgressClient`:** first Growth Spurt ready = the existing green button at the bottom says TAP TO GROW!, on a machine too, and the card pulses softly (off with reduced motion). One tap leaves the machine and grows.

## Seen in Play (temporary data)
| | v4916 | now |
|---|---|---|
| "-" pressed at 27%, 50%, 100% (phone) | card gone all three times | no "-" there (checked at 50% and 100%) |
| fold already saved, at start | not tried | open at 0 Growth Spurts, folded at 1 |
| 100%, off the bench | bar says TRAIN | TAP TO GROW!, phone and PC |
| 100%, on the bench | not tried | TAP TO GROW! at the bottom middle; STOP, reps and CHANGE stay free, phone and PC |
| one tap from the bench | - | off and growing, phone and PC; the camera is back after 4 s |

The fold at start was tested by starting a second copy of the module on a saved fold, not by leaving and joining again. Levels were set by a test script, not trained.

## Not seen
A real phone, a gamepad, reduced motion.

Goal: a new player always sees the goal, and at 100% sees where to tap | Check: on v4916 the card was gone after "-" at 27%, 50% and 100% and nothing said "grow"; now it stays and TAP TO GROW! shows, phone and PC, on and off the bench | Verified by: NOT YET, onboarding does the last check | Buffer: two lines | 3D gate: no 3D
