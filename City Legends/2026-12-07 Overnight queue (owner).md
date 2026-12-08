# Overnight queue, 7 Dec 2026 (owner's words, all permission given)

The owner left the PC on overnight and can't answer: "Do all of these step by step slowly ... I give u all permission".

1. **JDM cars** ("the jdm cars are in the vault and import them your self and make the cars look perfect with no errors and insert exhaust sounds and have no errors").
   - In progress. Claude imported them itself through Open Cloud (FBX -> Model asset -> CarModels).
2. **Doors on every car** ("make every car door open after all of these done").
3. **Optima Werkz roads** ("have u done the roads of optima werkz").
4. **Green Auto showroom** ("also green auto show room").
   - Built 30 Nov as one of the 14 showrooms. Check it against photos of the real place.
5. **More tuning** ("add like 100 more car performance and exterior color modifications").
   - Exterior: "make it so that u can choose ur own color in the colorwheel".
6. **Exhaust flames** ("make the car exhaust flames not sparks").
7. **Flame Tune moves into ECU** ("isnt flame tune supposed to be in ecu? make the flame tune go to the ecu").
   - Up to 2 ECU picks: "u can choose Stage 3+Flame tune but u cant do Stage 1+ Stage 3".
   - So one stage plus Flame Tune is allowed. Two stages together are not.

8. **Lights** (owner, 8 Dec morning: "dont forget to make the headlights and taillights and turn siginal work. The headlights looks so bad rn can u fix it and make every car have headlights and taillights").
   - Found so far: 58 car models have their own lamp parts. Only `lambrini_urus` (swapped for the Urus P) has none.
   - Ten have no taillight part: the SVJ 63, the LP700 / SV door versions, the 3 Veyrons and the 3 Chirons.
   - Still to look at: the night look in Play, and the traffic cars.

Progress is logged under each item as it is done.

## Log
- 1. JDM cars (7 Dec):
  - Five were missing from the game: Ronin CT9A, CZ4A, Pleiad GC8 Wide, GDB and ZC6.
  - All five are uploaded and in `CarModels`.
  - Doors done: GC8 and GDB (`@doors`).
  - Look settings done: paint finish, own lamps (no DRL, HID or halogen), windscreens.
  - Sales: Pending is off, and they are on sale at the approved price scale (BRZ $170k, Evo X $270k, GDB $290k, Evo IX $320k).
  - Sounds: each car already had its own engine set (4G63, EJ boxer, FA20).
- 7. Flame Tune into the ECU (7 Dec, code; Studio sync pending):
  - The ECU now has two slots under ENGINE: **ECU Tune** (Stage 1 / 2 / 3, one only) and **ECU Map** (Burble, Pop, Rev Limiter, Crackle, Anti-Lag, Flame Tune).
  - So Stage 3 + Flame Tune works, and Stage 1 + Stage 3 can't happen.
  - The Flame Tune left the Catalyst slot. It keeps its id `cat_flame` and still fits stock S2 / R / X cars (it is a sound part).
  - Old saves move over by themselves (`PartData.migrate`). If a save had a map in ECU *and* the Flame Tune, the dearer one is fitted and the other goes to My Parts.
  - `tools/carlevels_test.luau`: ALL OK (4 new checks).
- 3. Optima Werkz roads: already done 22 Nov (Thanlwin Rd 1+1, yellow centre line, cross streets, signs, houses, trees). Will recheck in Studio.
- 6. Exhaust flames, not sparks (7 Dec, code; Studio sync and a Play look pending):
  - Why they looked like sparks: the flame emitter had no texture, so Roblox's default star particle was drawn, tiny (0.3) and gone in 0.05 s.
  - Now (`Driving/init.lua` `buildFlames`): Roblox's own fire picture (`fire_main.dds`), stretched along the jet (VelocityParallel + Squash).
  - Each tongue is about 2 studs (0.7 m) long, plus a short blue-white hot core.
  - Colours: blue-white at the pipe, then yellow, orange and red.
  - Each pop is 6-11 particles a tip. Nitro's blue jet uses the same emitters.
- 5. More tuning + the colour wheel (7 Dec, code; Studio sync and a phone look pending):
  - **86 new performance parts** (`PartData.lua`, now 218 parts), in every slot.
    - They fill the gaps between rarities and add side choices.
    - Examples:
      - Torque vs High-Lift cams; Roots supercharger and variable-geometry turbo.
      - Launch Control and Flat-Shift ECU maps; Twin-Port blow-off; paddle-shift kit.
      - Welded diff; close / long final drives; carbon wheels; Active Suspension; swan-neck wing; race cage.
    - None beats its slot's best part, so the classes stay as they were. The exception is four new Legendaries a hair over the old top: wheels, springs, cage, wing.
    - Prices come from the slot's real price range as before. All icons exist. `carlevels_test`: ALL OK.
  - **24 more paint colours** (`Config.Customs.Palette`, 16 -> 40). They are added at the end, so saved dealer colour picks keep their index.
  - **Colour wheel** in Legends Customs, for PAINT and SECOND COLOUR:
    - Drag on the wheel for the colour and its strength; the BRIGHT slider is under it.
    - A swatch and the colour code (#RRGGBB) show beside it.
    - The picture comes from `tools/ui_art/colour_wheel.py`; its upload is waiting for Studio.
- 2. Doors on every car (night of 7-8 Dec; built in Blender, to fit in Studio):
  - **Built and checked in renders (no door touches another at any angle):**
    - Ronin CT9A (4 doors), Ronin CZ4A (4), Ronin CP9A Champion (4), Apex Supra (2).
    - Pleiad ZC6 / BRZ (2): the first car whose doors were welded into the body. It was cut out along its real shut lines (`cut_faces` bands in `tools/doors/pleiad_zc6.json`); closed it looks exactly as before.
  - **Fitted in Studio:** Pleiad GC8 and GDB (7 Dec).
  - **Built on 9 Nov but never fitted:** 12C, 599, 350Z, Continental, SL65. They go in with the new ones.
  - **Waiting for Studio:** upload + `DoorsApply` + `Config.Doors` + a Play check for the 10 above.
  - **Next:** cars with no door job yet. The 330i and DBX have welded doors too: the BRZ method works but takes about an hour per car.
- **Studio (8 Dec, morning):** it never finished opening overnight (stuck at 734k instances, then Roblox 503 errors). It closed by itself at ~07:30 and was reopened at 07:36.
- **8 Dec morning, in Studio (reopened 07:51 after 1 retry):**
  - **Lost overnight and redone:** the 5 JDM car models, the GC8 / GDB doors and the script sync.
    - Studio's saves had failed with "Internal server error", so Team Create kept only the earlier work.
    - Redone from the same uploads; saved v2579.
    - Lesson: save right after each big change, and check the save really says "Saved".
  - **Code synced** (all checksums match): Cars, CarMeta, Config, PartData, PlayerData, CarFinish, CarLamps, Windscreens, CustomsClient, Driving.
    - So the ECU 2-pick, the flames, the 86 parts, the 24 colours and the colour wheel (image 122969265570789) are now in Studio.
  - **Doors fitted (v2580):** CT9A, CZ4A, CP9A Champion, Supra, BRZ, GC8, GDB, 12C, 599, 350Z, Continental, SL65 (`Config.Doors` on).
    - Checked in Edit with the doors swung open: all open the right way; the 12C's are butterfly doors like the real car.
    - Pictures: `2026-12-08 Doors - 12C butterfly and Supra (Studio).jpg`, `2026-12-08 Doors - BRZ (Studio).jpg`.
  - **Lamp bug found and fixed (v2582):** the 5 new imports' lamp parts were solid grey plastic. The other cars' are white Neon, 90% see-through, with no shadow or collision, so on the new cars the lamps would have shown as grey blocks and never lit.
    - All 10 models (with and without doors) are now set up like the rest.
    - Also every part is now double-sided, like the finished cars.
  - **Play can't run on this PC** (Studio + Play run out of memory; the game scripts time out and the MCP loses the game). None of the synced code showed an error at startup. Not driven: doors in use, flames, ECU screen, colour wheel, the lights at night.
  - **Optima Werkz:** the streets are there; both buildings are built by the game in Play, so in Edit they are empty pads.
  - **Green Auto:** built and matching the photos (white fascia, green lettering, open shed, luxury cars nose-out). It is pushed back from the road on a raised slab because the map's roads are drawn wider; picture `2026-12-08 Green Auto showroom (Studio).jpg`.
- **8. Lights, first pass (8 Dec, v2585; owner: the bad part is "Glow on the car"):**
  - Headlights, in `CarLamps.applyBeam` / `makeHalos` (numbers in `Config.Lamps`):
    - The cover is nearly clear (LowGlass 0.9; was 0.62, a flat white slab).
    - The inner lamp glows a little softer (LowCore 0.3, HighCore 0.15).
    - A soft bloom sits just in front of each lit headlight, facing forward (street-lamp glow picture 83825952241880, HaloScale 2.1, studs 0.9-3.2).
    - Models with only a cover keep it glowing (CoverOnlyGlass 0.6).
  - Taillights, in `Driving.tailsLook` / `haloFor`:
    - Lights on: the red shell is softer (at least 0.5 see-through).
    - A red bloom behind each lamp: faint with the lights on, strong when braking. Other players' cars too.
  - Turn signals: the new imports' lamp parts were fixed the same morning (they were grey plastic), so they flash amber like the rest.
  - Checked: side by side at night in Edit (CT9A, Huracán, R8: old vs clear vs clear + bloom).
  - **Not seen in Play:** this PC can't run Play with the place open.
- **8 Dec, later:**
  - **Taillights:**
    - The Aventador LP700 and SV *with doors on* had no taillights at all (their door versions were built before the tail lamp parts existed). The parts were copied in from the cars' own models, exactly aligned.
    - The SVJ 63, Veyrons and Chirons light their own red glass (TailLights.lua), which works.
    - All 20 door versions now have head, turn, reverse and tail lamp parts. Saved v2586.
  - **330i doors (v2589):** four doors cut out of the welded body.
    - New `knife` step in `tools/doors.py`: the body is cut along each shut line (planes), then the door faces are picked.
    - Closed, the car looks as before. Open: small roughness on the rear door's leading edge.
  - **DBX doors:** built but parked. Its door opening shows grey shards and the doors' top edges have loose bits; needs more work before fitting.
  - **GDB live dashboard:** drawn from your photo, uploaded, and in `LamboClusterArt.lua`, but **not switched on**. On this model the dial rings may be part of the steering-wheel mesh, so a fixed panel could sit wrong. Check while driving before turning it on (`CarSkin.CLUSTER_STYLE.pleiad_gdb = "LiveGDB"` + a DashGauges style).
  - **File size limit:** saves failed with "File too large" after the 330i doors went in.
    - Room was made by switching every car model part to box collision (visual only) and taking 106 of my tool scripts back out of the place (they are in git).
    - Rule added to `Games/CityLegends/CLAUDE.md`.
  - **R8 doors (v2597):** the three R8s (2010, 2011 GT, 2016) now open their doors.
    - Each door carries its own skin, door card, frameless glass and mirror; on the GT and 2016 model the mirror's turn repeater too.
    - Cut with knife planes on the body panels only (the mirror is never split).
    - All built from the cars' own Blender files. Checked in renders at every angle; the 2016 model has a small, brief rub near the mirror mid-swing.
  - **Doors so far:** 22 of the 57 car models on sale open their doors.
    - Still without doors: 35 models (the CP9A's are built but off). Most have no Blender file on this PC, so they need rebuilding from their import files first.
    - The DBX is parked (messy mesh).
  - **More doors (8 Dec, v2617):** GT-R (2010), R34, M4, M3 E92, M5 E60 (4 doors), M5 F90 (4 doors), GT3 now open their doors. Doors so far: **29 of 57**.
    - New way to cut welded doors: trace each door's shut line on a side render, then cut the body along that outline (`tools/doors_poly_job.py`). Clean edges, no jagged strips.
    - Found and fixed: the cuts were making the paint look crumpled (lost smooth shading). Every door car is now rebuilt with the smooth paint kept, including the 330i and the three R8s that were already in.
    - The 330i's rear door edge was rough: recut along its traced outline, now clean.
    - New gap check (`holes2`): looks for real see-through gaps round each closed door. All of them show 0, except 2 tiny spots in the 330i's wheel arch.
    - Checked in Studio with the doors swung open (E60, GT3): clean, the opening shows the black door jamb, nothing invisible.
    - Tool lessons: after a knife cut, copy the old smooth shading back on (else crumpled paint); never cut the same plane twice (thin slivers spoil the shading); loose body pieces inside a door's box get taken with the door unless the job says not to (`poly_only`, `keep_box`).
  - **Next:** Bentayga, then the SLS (gullwing), then the cars that only have pack import files.

  - **More doors (8 Dec, v2622 → v2625):** doors so far: **44 car models** open their doors.
    - Bentayga (4 doors) and the four Huracáns (Huracán, Performante, Sterrato, STO).
    - Gallardo LP560 and LP570, Ferrari 458 Speciale, 458 Spider and California.
    - Urus Performante (4 doors).
    - Scissor doors that swing up: Murciélago LP640 Roadster, LP670 SV, Revuelto.
    - Every one: 0 see-through gaps round the closed doors, opened and checked in renders and in Studio.
    - Found and fixed on the way: seatbelts going with the door (LP570, Urus, Revuelto), brake and rim pieces going with the door (Murciélagos), tiny loose paint flecks floating off raised scissor doors.
    - Still parked: SLS (gullwing), DBX. Model graphics like "SV", "STO" and the LP badges are on the cars' own paint (fictional-names rule): left as they are, tell me if you want them painted out.
    - **Not tried in Play yet:** opening them while in the game.
