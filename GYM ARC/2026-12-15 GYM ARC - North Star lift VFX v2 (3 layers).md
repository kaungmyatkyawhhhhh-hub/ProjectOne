# North Star lift VFX v2: 3 layers, quality over quantity (15 Dec 2026)

Owner: "we need to redo the north star aura lifting vfx, theyre overstimulating and dont feel satisfying and it looks like we overdid it in a bad quality way". Saved **v4045**, not published. Backup: `ServerStorage.NorthStarLift_Before15Dec` (LiftKits.NorthStar, LiftFX, NorthStarFX, NorthStarBig as they were).

## Before (v1, 8 Dec), per rep
star flash card + flare sprite + floor ring + 6 spark streaks + wings burst (Big.Burst / FireRep) + serpent surge + Polaris compass UNLEASH every 2.5 s while lifting; crits added crack + spikes + bits + roar; set end an emblem pop; idle auto-burst every 9 s. Kid sim: **5 flashes in 1 s (photosensitivity FAIL)**, 2.5 s overload per set (median kid), 7.6 s worst (age 5-6).

## After (v2): 3 layers
| Layer | When | What | Time |
|---|---|---|---|
| 1 IDLE | always | NorthStarFX alone: glints 14->6/s, feet embers 8->3/s, idle red floor ring 40% quieter, no hand trails, **no 9 s auto-burst**. Compass + serpent stay resting (nothing fires Big.OnRep any more). | continuous |
| 2 REP | each lockout (yours) | small white-gold impact at the feet (0.1 s), then ONE champagne-gold floor ring, 70%->120% with a fast ease-out, fades. Builds over the set: 7 -> 8.4 studs (~20%) and brighter from rep 1 to rep 8. Body light ticks up. | 0.25 s |
| 3 RELEASE | set end (LiftFX.Steam -> Kit.Finish) + crit (Kit.Critical) | white-gold impact flash (0.14 s), gold shockwave ring, the ice North Star sigil unfolds (~0.18 s) and turns 25 deg then dissolves, 8 gold sparks arc out low and fall, warm floor bloom, body light flash. No crack/spikes/emblem/flare card/camera kick. | 0.7 s |
PR / pump 100% / equip still fire `handle:Burst()` (the compass unleash) = the rare big moment.

All on the floor or below the waist (never face, bar or HUD). Own textures only (NorthStarFX ground ring, sigil, bloom); no flipbooks. Colours: gold #FFD078, ice #B5E8FF, red stays in the idle. Perks unchanged (VFX only).

## Code
- `LiftKits.NorthStar` rewritten (v2 header in the module). Exposes Kit.Rep / Kit.Critical / **Kit.Finish**; returns true so LiftFX's default rep pop, setCritical and setFinish never stack under it.
- `LiftFX.Steam`: a kit's `Finish` may own the set end (falls back to setFinish).
- `NorthStarFX`: rig attribute `Owner` (kit finds the body light), rates, no auto-burst, hand trails off, quieter floor ring.
- Gotchas: a UIStroke vanishes on a Frame with BackgroundTransparency 1 (used an image ring instead); a SurfaceGui ZOffset hid the plate under NorthStarFX's floor glow; in Edit, new parts don't render until nudged (Play is fine).

## Checks
- Overstim kid sim (`Calc/northstar_lift_overstim.py`): v2 = 2 flashes/s max (pass), 0 s overload median, 0.8 s worst. Estimated weights: a model, not a kid.
- Blind fresh-chat ChatGPT reviews: v2a **6/10** (clean 8.5, not overstimulating 9, "generic glowing circles"), v2b with the sigil release **6.5/10** (cleanliness 8.5, rep 7). Its last fixes (timing, sizes, quieter idle ring) are in v4045, not re-rated (one-pass rule). **Target 8 not reached.**
- Not checked: Play-test in the dark gym, phone size, graphics 1 (Edit only, daylight).

## Next (to reach 8+)
A dedicated North Star 8-point star texture (white-hot core, ice edges, thin gold trim) for the release centrepiece, replacing the busy sigil; a tapered champagne ribbon with 2-3 ice glints per orbit for the idle.
