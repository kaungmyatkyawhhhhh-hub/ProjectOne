# 2026-12-19 Phone picker rail, Working Set text, PUSH meter - v4530

**Ask (verifier, menus session, on v4526):** (1) phone, existing player, picker open: the intensity PinRail drew across AUTO REP; (2) "Working Set" spilled out of its 59 px green button; (3) decide: the PUSH meter reads as a CENTRE FAIL during a rep.
**In my words:** on a phone with the weight picker open nothing may draw over another control or spill out of a button, and the rep meter stays where it helps.

## Doctor first (new checks, FAIL before the fix)
- **SPILL**: a piece drawing outside its own block over another block. 844x390 before: Rail, Pin and 4 Sockets over AUTO REP (FAIL x7).
- **TEXTFIT**: fixed-size text that does not fit its box. Before: "Working Set" 92 px in 58 px; also "PR attempt" 78 in 62 on the phone tabs (new find).
- **Meter (design call):** RepFeel.Meter is exempt from CENTRE while it is slim (<= 12% of the canvas width): it is the rep's own feedback, shown only while tapping, beside the lifter. A planted 300 px meter still FAILs.

## Fixes
- IntensityClient: `PinRail` is a Folder, so `rail.Visible = not phone` never ran. It now hides the rail, pin and sockets inside, also after the pin helper lays out.
- IntensityClient: phone tabs wrap their label ("PR / attempt" on two lines).
- PlateRack setLabel: if even the short words don't fit one line, wrap to two lines and shrink until the widest word fits ("Working / Set").

## Calibration
SPILL first flagged a PC socket over LiftReadout. The readout box is 250 px, but its right-aligned text draws only at x 628-773; the socket is at 569-577, so nothing touched on screen. Spills are now judged against what a block draws (TextBounds for see-through text). `rawSpill = true` replays the box maths and still flags it. A 12 px row lift tried for it went into the middle 50% (CENTRE FAIL), so it was reverted.

## Evidence (Play, FreshPlayer + TestExisting temp data, FlatBench)
| Size | State | SPILL | TEXTFIT | CENTRE | OVERLAP |
|---|---|---|---|---|---|
| 844x390 | picker open, before | FAIL x7 | FAIL x2 | PASS | PASS |
| 844x390 | picker open, after | PASS | PASS | PASS | PASS |
| 844x390 | planted rail visible | FAIL x7 | - | - | - |
| phone a06 705x338 | picker reopened | PASS | PASS | PASS | PASS |
| PC 976x596 | picker open | PASS | PASS | PASS | PASS |
| PC 976x596 | mid-set, meter shown | PASS | PASS | PASS (meter exempt) | PASS |

Backups: ServerStorage.PhonePickerCentre_Before19Dec (*_v4526 copies).
