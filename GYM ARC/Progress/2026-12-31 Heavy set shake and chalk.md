---
tags: [gymarc, progress, vfx]
date: 2026-12-31
---
# Heavy set: one small shake and chalk (v5487)
Owner: "Ok sure but do not be overstimulative" (after the car clip study: "things react").

- **Found first:** plate whip, bending bar, sparks and chalk existed for CRITICAL, records and PR attempts. A normal heavy set only wiggled the old 2D plate icons, and chalk puffed after EVERY set, light ones too.
- **Now:** last rep of a heavy set = 4 degree setting (3.1 measured) shake of the loaded ends + a little chalk off the top of the plates. Light sets: no chalk. No sound, light or camera added.
- **Heavy** = LoadoutTotal at least 135 lb and at least 85% of LOAD BEST; bars and sleds only. At most once per 20 s, never over a CRITICAL or while another whip plays. Reduce Motion: no shake. Flat Bench: shake only (camera close to the face).
- **Code:** `VFX/LiftIron.Settle` (numbers in `SETTLE`), called at set end in `MachineClient.localLockout`.
- **Lesson:** chalk at the hands is hidden by the body, because the player's camera is behind them. Put lift effects at the plates and check from the player's own camera.
- **Checked:** light set, no puff; 375 lb deadlift set, 2 puffs + 3.1 degrees (records 7 to 11); new chalk place looked at in Edit on graphics 1 with the real code; after the change start, hud, reps, errors 4/4 PASS, 0 errors.
- **Not checked:** FULL again (last on v5480, repairs passed), a real phone, the other bars by eye.

`Goal: heavy lifts feel stronger, calm | Check: heavy set had 0 shake, now 1; light set had chalk, now 0 | Verified by: author only | Buffer: yes | 3D gate: no new shapes`
