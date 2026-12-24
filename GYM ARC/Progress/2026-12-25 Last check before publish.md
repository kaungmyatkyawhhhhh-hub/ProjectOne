# Last check before publish (25 Dec, tutorial-audit)

**v4902 passes: both faults are fixed. It is NOT the version to publish.** While I was checking, the owner said yes to the calmer menu colours and the better auras (publish sheet, 25 Dec 02:54 PC clock). So no READY line, and FreshPlayer stays ON (temporary data). I saved nothing. The last check and READY come on the version with those two in it.

## v4902
| What | Result |
|---|---|
| Fault 1: boost row with the tall Workout card, smallest phone, after a real bench set and > | PASS. Failed on v4896. The row steps away, slots, TRAIN and jump are free, and it returns with every shorter card |
| Fault 2: Body and Poses at Ned at the end of the real tutorial, phone | PASS. Failed on v4896. Full view in both, everything back after closing |
| The same beside machines on PC | PASS with real taps. clear_view test: 12 of 12 views free; 10 of 12 closings clean, and the other 2 were a gym member's moving weight at the edge of the test circle |
| Ned steps in front, PC | PASS. Not drawn in 90 of 90 frames, normal after closing |
| Dying with Poses open, PC | PASS, camera back |
| New player, phone: title to the win against Ned | PASS |
| Doctor, PC | Client 493 PASS; the FAIL lines are the kinds explained below. Server 4 PASS, 16 old BACKUP folders. No script errors |

**Not a fault:** Ned's "Lift-Off · Free Win" button is missing from pictures. The picture tool leaves out everything that is drawn always on top (my own test square vanished too). It works when tapped.

**Still open:** the real Gym Buddy card did not come up for me in about 45 s with TestInviteCard on a calm screen; the menus session saw it with 9 Growth Spurts and 1,250,000 coins. One of my new-player Plays had a test player without hair; it was back in the next three.

**For the next check:** four buttons and their windows in the new colours, the red dot, tour rings on those buttons, first minutes of a new player, auras on the phone view (names, odds, prices, frame time), clear_view, Doctor. Then FreshPlayer off as the last save, then READY.

Pictures: `refs_2026-12-25_last_check/v4902_phone.jpg`, `v4902_pc.jpg`.

Goal: say if v4902 can be published | Check: boost row and Body/Poses at a machine, failed on v4896, pass on v4902 | Verified by: tutorial-audit (built by the menus session) | Buffer: 2 lines added | 3D gate: no 3D

# v4896 (earlier)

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
