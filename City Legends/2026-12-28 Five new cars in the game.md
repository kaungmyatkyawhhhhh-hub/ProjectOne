---
tags: [city-legends, cars, imports]
created: 2026-12-28
---
# Five new cars in the game (28 Dec 2026), saved as 3207

Owner: "model 2014 Cls 63, 2015 cla 45 amg, 2015 g63 amg and also lx570, they are dealership cars and not crate cars because they exist in myanmar" and "can claude model bmw m3 F80".

In: `bentz_cls63s`, `bentz_cla45`, `bentz_g63`, `lexis_lx570` (new id), `bnw_m3_f80`. Outside, inside, dials, mirrors, screens, wheels, wipers (the CLA's model has none), plates, lamps, roof heights. Insides one by one: `Cars against the real ones/inside <id>.md`.

## Looked at in a Play
Front, rear and inside by day; wipers sweeping in rain on CLS, LX and G 63; CLA by night; each car driven 7 s on the test street: 60 fps, 0-60 in 4.8 (CLA), 3.7 (CLS), 5.6 (G 63), 4.3 (M3); the LX was at 56 mph after 7 s.
Not looked at: doors open, night lamps of the other four, a real phone.

## Lessons
- **Imported glb = half a turn.** Roblox turns the shape inside the mesh, not the part. A placer that only copies positions puts everything front to back. `SeamsPlace.luau` turns it back; `CabinPlace27` measures it with its two marker boxes.
- **A running Play remembers a car from its first spawn.** After a change to a CarModel: new Play, or it still shows the old one.
- **Corner colours are ignored on parts with our own picture** (SurfaceAppearance). The M3's door cards were white because the black was only in the corners. Colour belongs in the picture (`dark()` in `designs/bnw_m3_f80_look.py`).
- **Fine black scratches in light paint = seams between two paint parts.** `tools/newcar/seams.py <id>` lays 7 mm strips behind them and fills wedge slits. It must see every body part: some are only under `src/` in `car.npz`.
- **The headlamp glow slid half a metre off the lamp up close, on every car.** It was moved straight toward the screen; now along the line from lamp to eye (`CarLamps.haloFacing`).
- "No asset content representation" for an id nobody uses = Roblox's own texture bundle (asset type 63) still being made. Harmless.

## Known weak
Toothed mirror edges (LX, CLA), a black pane behind the LX's right rear side window, the M3's flat rear bench and lying vents, the CLA's bumper sensors broken into dots. The M3 shares its nose with the M4 F82, whose model licence is non-commercial (see `Credits.lua`): the owner decides.
