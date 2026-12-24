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
- All 58 cars driven one by one in Play (headlight colour, beam there, body parts still against the car, lamps steady while driving, brake light red): **58 of 58 pass**.
- Close-up pictures braking: SVJ63, Veyron, Supra, R8 4S, GT3, SL65, CP9A Champ, R34 (wheels too): clean.
- "Three Lamborghinis with half white tail lamps" was a **false alarm of the test stage**: it left the red lens glass solid. With the game's own lens look the Huracan and the LP750 brake red.
7. **SVJ63:** its lamp housing had lost its picture and was plain white (front and back), it had no cut tail lens, and the model's own purple plate stuck out behind ours. Housing now dark (38,39,43), tail lens cut like the SVJ's, plate part hidden (`HideInGame`). Same on its `@doors` model.
8. **Brake glow by day:** the rear glow painted the next car pink at noon. It now follows `CarLamps.night()` (12% by day).
9. **People and lamp posts burned out to white in the headlights:** from lamp height a beam only grazes the road, so it needed brightness 9 (18 where both meet) and everything standing got all of it. The beam now starts 9 studs higher and points 30 degrees down with brightness 1.4: the road is just as bright, people stay readable (`BEAM` in `CarLamps.lua`; high beam the same way).

## Rules for the next car
- After an import: outside parts `Precise`, cabin Automatic. **Judge a car at 24 studs, not only close up.**
- On the test stage finish the lenses like the game does before judging a tail lamp.
- `TestBrake`, `TestThrottle`, `TestSteer` are numbers (0 to 1), never true / false.
- A light that has to light a flat road: high and pointing down, not strong and low.
- A new light in a car that is not a headlight needs its own name, and the headlight code must skip it.
