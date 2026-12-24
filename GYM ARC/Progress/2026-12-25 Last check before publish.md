# Last check before publish (25 Dec, tutorial-audit)

**v4896: NOT ready yet.** Two faults go to the menus session. Everything else passed. READY waits for the next number.

Pictures: `refs_2026-12-25_last_check/` (faults, phone_new_player, phone_returning, pc).

## Faults
| # | What | How to see it | Again when fixed |
|---|---|---|---|
| 1 | Smallest phone: with the tall Workout card open, the boost row covers half of item slot 2, the word TRAIN and the jump button. It stays. | A06, returning player (TestExisting, TestSpurts 7, TestMuscleShare 1). One bench set, stand still 15 s, press > until "Workout 3/8" shows | Nothing over the slots, TRAIN or jump on any card page |
| 2 | Body and Poses beside a machine: a weight stack or post stands in front of you. Every new player ends the tutorial at that spot. | A06, new player, finish the tutorial at Ned, stay there, open Body, then Poses from More | You are in full view in both |

Fault 2 is older than this version. Fault 1: age not checked.

## Passed on v4896
| What | Result |
|---|---|
| New player, phone: title to the win against Ned | PASS |
| Pose words hide behind a window and come back | PASS |
| 600 / 600 is a full bar | PASS |
| Gym Buddy card clear of Body | PASS (drawn by me with the same card code; the real one did not come up in 60 s, reason not found) |
| Poses, phone and PC (also a nearly square screen) | PASS away from machines |
| Bursts | Level up, coins and Growth Spurt seen from real play; the claim burst waited and came when the calendar closed; new record only played by hand. Nothing left behind |
| Aura names, odds, prices | Same file hashes as before the pack |
| Frame time, A06 view on this PC, six lifters | no aura 18.6 ms, six auras 17.9 ms, plus three Growth Spurt bursts at once 20.7 ms |
| Doctor | Client 526 PASS. Server 4 PASS, 16 old BACKUP folders |

## Doctor lines I looked into
- "Benny hidden": a spare roaming copy, hidden on purpose. The real Sam Sulky stands in the arm room (seen).
- Machine prompts off: one is a parked copy at the entrance; the others came and went by themselves in 25 s.
- XMAS / right column overlap: boxes only, the pictures show a gap.

## Not checked
Real phones, tablets, two players, Reduced Motion in Play, asset 124402305158630 (does not load, in no script).
