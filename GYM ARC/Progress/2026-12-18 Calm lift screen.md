---
tags: [gymarc, lifting, ui, progress]
---
# Calm lift screen (18 Dec 2026), saved v4401, not published
Owner, on a phone-sized squat rack: "screen is so packed". The benchmark is Silver's Gym and Gym League: the lifter big, 2-3 controls.

**While lifting:** AUTO REP + STOP + CHANGE WEIGHT/SPEED (3 controls), the Stamina bar, and one readout line. Same on barbells, cable/stack machines and cardio.
- **Growth Spurt card (RightColumn):** hides while seated.
  - It shows for 3 s when you sit down, and again for 3 s when its words change (a muscle group fills, e.g. "LEGS FULL · TRAIN CHEST"), never for the % ticking up each rep.
  - It stays in the tutorial (its Goal step points at it).
  - The column's idle cards hide with it, and the plate column gets the full height.
- **Intensity tabs (IntensityClient):** they live inside the open CHANGE WEIGHT picker only.
  - PC: the row on the DONE button, beside the column.
  - Phone: a narrow 4-tab stack above DONE, right-aligned (no rail, no numbers line), so it never crosses the lifter.
- **Readout (MachineHud.placeReadout):** one line, "0 Reps  135 LB" / "3 Reps  2 MPH". The reps are quieter, left of the weight. ReadoutH is 34 (was 66).
- **Phone tap targets:** AUTO REP, STOP and CHANGE WEIGHT are 44 px tall on screen (MachineHud.AutoHeightPhone = 48 before the HUD's UIScale; they were 27-33). AUTO REP, STOP and Stamina stay one bottom-left cluster.
- **Music pill: kept**, because of the owner's 10 Dec rule in MusicPlayerClient ("the music pill stays while seated, and on a phone"); on a phone it's the glyph only. The coin / EXP pills are unchanged.
- **Play check** (temporary data, cleared afterwards):
  - squat rack, phone (Galaxy A06 705x338) and PC (976x596), picker open and closed;
  - Lateral Raise and treadmill on PC: card hidden, no tabs, one-line readout.
- **Backup:** ServerStorage.LiftHudCalm_Before18Dec.
- **Left:**
  - on a phone the PUSH meter (RepFeel) still overlaps the growth-card area during a set; the card is hidden now, but the meter sits right of centre;
  - with the picker open on a phone, DONE and the tab stack sit just inside the middle 50% (picking-a-weight mode, not lifting).
