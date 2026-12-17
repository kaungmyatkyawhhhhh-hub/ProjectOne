---
tags: [gymarc, lifting, ui, progress]
---
# Intensity bar stays put when the picker opens (18 Dec 2026), saved v4398, not published
Owner: "when i open the change weight, the light working heavy and pr attempt went on top".
- **Cause:** `PlateRack.Panel()` returned the open plate column, so IntensityClient set the Light / Working / Heavy / PR attempt row and "Repeat last set" on top of that tall column, over the growth card and the top row.
- **Fix:** `PlateRack.Panel()` always returns the CHANGE WEIGHT button (its label turns DONE when the column opens), so the row stays at the button's height beside the column, still usable for picking a load.
- **IntensityClient:** the row steps aside while the PUSH meter (RepFeel.Meter) would overlap it (phone, during a set) and comes back between sets.
- **Cardio and pin stacks:** no row (`intensityOff`: plates only, `per == 2`), with the CHANGE SPEED / CHANGE WEIGHT column open or closed.
- **Play check** (temporary data: TestExisting + TestMuscleExp, cleared afterwards):
  - squat rack on PC and on a phone (Galaxy A06), picker open and closed: no overlap;
  - squat rack on the phone during a set: the row hides while the PUSH meter shows;
  - treadmill on the phone, column open, and the ProGym Lateral Raise (its live state): no row.
- **Backup:** ServerStorage.IntensityAnchor_Before18Dec.
- **Not fixed (not this task):** on a phone the PUSH meter itself overlaps the growth card during a set.
