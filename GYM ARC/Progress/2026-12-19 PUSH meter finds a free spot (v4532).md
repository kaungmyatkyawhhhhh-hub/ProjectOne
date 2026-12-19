# 2026-12-19 PUSH meter finds a free spot - v4532

**Ask (verifier, v4530):** phone 844x390, picker open, mid-rep: the PUSH meter sat on DONE (31%) and the readout (26%); "READY" drew onto DONE. Also: ActiveRep holder flagged in CENTRE (my call).
**In my words:** wherever the picker puts DONE and the readout, the rep's meter must find its own free spot and never cover a control or the lifter.

## Fix
- RepFeel `placeMeter()` each frame while shown: try right of the lifter (PC, phone while just lifting), its mirror on the left, then just right of the left-strip controls (never past the lifter's edge, centre - 40); live rects of MachineHud.Group children + IntensityPicker.Holder, see-through text by its letters. No free spot: the meter hides (optional feedback, reps still count).
- RepFeel top line ("REP n · DON'T LET THE BAR DROP"): y = min(74, 25% of height - 24), above the middle band on short screens.
- ActiveRep timing bar: on screens under 500 px tall it sits 12% of the height up (was 96 px: in the middle band at phone height); PC keeps 96 (above the intensity tabs).
- Doctor OVERLAP calibrated like SPILL: judged by what both blocks draw; `rawOverlap = true` replays boxes.

First try (step left of DONE) put the meter between the lifter and DONE on 844 ("CLICK!" touching DONE) and ON the lifter on the a06: replaced by the spot list above.

## Evidence (Play, FreshPlayer + TestExisting temp data, FlatBench, 3 taps mid-set)
| Size | Picker | Meter at | OVERLAP | SPILL | TEXTFIT | CENTRE |
|---|---|---|---|---|---|---|
| 844x390 (verifier) | open | before: x 558 next to DONE (step-left try) | FAIL x3 | FAIL | PASS | PASS |
| 844x390 | open | left of lifter x 263 | PASS | PASS | PASS | PASS |
| a06 705x338 | open | gap tabs/lifter x 201 | PASS | PASS | PASS | PASS (TopLine raised; was FAIL 352x11) |
| PC 976x596 | open | right of lifter x 638 | PASS | PASS | PASS | PASS |
| 844x390 planted meter on DONE | open | on DONE | FAIL 8% | FAIL | - | - |

Backups: ServerStorage.PhonePickerCentre_Before19Dec (RepFeel_v4530, ActiveRep_v4530).
