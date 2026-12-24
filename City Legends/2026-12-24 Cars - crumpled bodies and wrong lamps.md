# Cars: crumpled bodies and wrong lamps (24 Dec 2026)

Owner: "most of the cars in game rn is bugged ... the gtr lights and reverse lights and brake lights and signal lights are glitching and lamborghini body is flickering/overlapping" and "the gtr looks messed up ( the mesh is something wrong )".

## What was wrong, and the fix
1. **Crumpled, cracked, overlapping bodies = Roblox's own mesh thinning.** Every outside part had `RenderFidelity = Automatic`: from about 20 studs (the normal driving camera) Roblox draws a thinned mesh, so panels dent, crack and poke through each other and jump as the distance changes. Close-up pictures look fine, so it was missed for weeks.
   - Fix: every OUTSIDE part of the 107 car models is `Precise` (3,770 parts). Cabin, seats, engine, steering wheel, tyres, discs stay as they were.
   - Cost per player car: +75,000 to +125,000 triangles (GTR 52k -> 127k, Huracan 118k -> 240k, Focus 164k -> 290k, AE86 166k -> 247k), 2-3% of the scene at Myanmar Plaza; no extra draw calls.
   - Traffic cars stay Automatic: at 40 studs they look right, and full detail would cost 95k a car.
   - ![[2026-12-24 Cars - thinned by Roblox (top) and full detail (bottom).jpg]]
2. **Red headlights** (seen on the Huracan and the SVJ, could hit any car): the headlights copy the colour of the first SpotLight in the car, and that was sometimes the tail lamps' red road light (`TailRoadGlow`). The light now has that name and all four places that look for headlights skip it (CarLamps, Driving twice, CustomsClient). ![[2026-12-24 Cars - red headlight bug (before).jpg]]
3. **Red dot on the bumper:** the rear glow light sat on the paint. It now hangs 1.6 studs behind it.
4. **Lamp shells swapped order** (two see-through skins in front of each other): shells are opaque while lit (attribute `Solid`).
5. **Yellow indicators:** amber 255,140,16 burns out to yellow on Neon; now 255,108,0.
6. **Dented reflections and holes:** normals and sheets repaired on 107 cars (`tools/cars/CarNormals.luau`), blocked paint pictures replaced.

## Checks
- GTR in Play at night, 104 frames with hazards on: every lamp part changes once per blink, nothing jitters.
- All 58 bodies photographed from behind with brake lamps lit: 55 light fully. Three had a clear light bar in front of the red shell (Huracan, LP750, SVJ63).

## Rules for the next car
- After an import: outside parts `Precise`, cabin Automatic. **Judge a car at 24 studs, not only close up.**
- A new light in a car that is not a headlight needs its own name, and the headlight code must skip it.
