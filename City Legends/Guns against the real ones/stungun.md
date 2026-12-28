# Stun gun: against a real one (28 Dec 2026)

The police's yellow and black stun gun. **Our own design**: no maker's name, no word on it, only our lightning mark.

Pictures: `Games/CityLegends/build/guns28/stungun/compare.jpg` (real left, ours right).

## Photos looked at (Wikimedia Commons)
- Side, daylight, on a black nylon folder: "Taser polizia" by Davtrez84, CC BY-SA 4.0. The reference for the comparison.
- Black and yellow, loose cartridge: "Taser img 2868".

## Ten things that make the photo look real
1. Clean, even yellow. Clouds in the colour look like a game at once.
2. Moulded plastic: big soft roundings, never a sharp edge.
3. Raised panels with a thin step, their shadow is darker yellow, not black.
4. A thin line all the way round where the two halves of the shell meet.
5. Smooth on top, leather-like grain on the grip.
6. Screws in round holes, on one side only.
7. Black parts are a little grey and dull, never pure black.
8. A black battery foot, a hair wider than the grip.
9. The two flat doors in front have ribs and a gap round them.
10. Dirt only in the corners and along the steps.

## Built
- Points as before: muzzle, both contacts, off hand. `StunCell` still glows: five charge bars on both sides.
- New moving pieces: `StunDoorTop` and `StunDoorLow` flap open when it fires (a brass dart sits behind each), `StunTrigger`. How each one moves: `points.json`.
- A lamp and a red pointer under the nose, a small dark screen at the back, safety lever on both sides.

## Repairs
- Cloudy yellow made even; the rear screen was turned the wrong way; slits round the grip patch; the guard was too angular.
- Lesson: a weld (Boolean) can lose a whole piece without an error. `shape.py` now checks that the result reaches as far as both pieces did, and tries again.
- The yellow was too orange; the light in the comparison too flat.
- A black crack above the grip came from an outline that crossed itself at a corner: one face lay the wrong way round. Corner redrawn.

## Checks
- 8,338 triangles (light version 2,395). 3D gate: passes, except "no design sheet" (made from photos). `upload_check.py`: 0 FAIL, 1 LOOK (small round parts in a row, seen enlarged, no text).
- Honest: from up close it is clean and believable, but a plain yellow plastic tool shows its simple shapes sooner than worn steel does. Nobody else has judged it yet.
- Files: `Games/CityLegends/imports/sync/guns28/stungun.glb`, `stungun_far.glb`, 4 textures of 1024, `stungun_points.json`, `icon_stungun.png` (weapon bar, 512, see-through). Build it again: `tools/guns/small28/` (`run.py`, then `deliver.py stungun`).
