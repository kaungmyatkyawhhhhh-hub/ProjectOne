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

