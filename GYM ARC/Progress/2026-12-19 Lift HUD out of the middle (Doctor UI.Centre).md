# 2026-12-19 Lift HUD out of the middle (Doctor UI.Centre) - v4526

**Ask (verifier, v4522):** phone + CHANGE WEIGHT open: DONE (94x57) and the "1 Rep 45 LB" readout (201x27) in the middle 50%.
**In my words:** while a player picks weights the lifter must stay in view; the picker's controls belong at the edges.

## What was really wrong
1. **The check, partly.** AbsolutePosition is measured below the 58 px top-bar inset for every ScreenGui; the Doctor used it as screen y, so everything read 58 px high. With TestPhoneSize the phone canvas is only the top 451 px of a 596 window, and the Doctor judged the whole window. Calibrated both; `rawCentre = true` replays the old maths and still FAILs with the verifier's exact numbers.
2. **The layout, really.** On a real phone DONE still brushed the middle and the Light/Working/Heavy/PR stack stood in it; on PC the tab row sat on the lifter's legs (262x91 px, hidden in the v4522 run because a GS0 player has no intensity row), 58 px higher than meant (same inset mistake in IntensityClient).

## Fix (MachineHud.placeReadout, IntensityClient)
- Phone, picker open: DONE on the bottom edge beside the plate column, readout just above it (both below 75%).
- Phone: tabs become a 2x2 grid (78x40, tap-size) in the left strip just above AUTO REP; Repeat above them.
- PC: the tab row stands left of DONE on DONE's line.

## Evidence (Play, FreshPlayer + TestExisting temp data, FlatBench)
| Size | Picker | CENTRE | OVERLAP |
|---|---|---|---|
| phone a06 705x338 | closed→open (before fix) | FAIL 99x44 + 190x11 (old maths) | PASS |
| phone a06 705x338 | open / reopened | PASS | PASS |
| TestPhoneSize 844x390 | open | PASS (raw replay: FAIL 94x57 + 201x27) | PASS |
| TestPhoneSize 844x390 | closed | PASS | PASS |
| PC 976x596 | open | PASS (before: FAIL Holder 262x91) | PASS |

Follow-up (not done): a picker opened on PC keeps its PC size if the window changes to phone size mid-session (OVERLAP with the top bar until reopened).
Backups: ServerStorage.PhonePickerCentre_Before19Dec.
