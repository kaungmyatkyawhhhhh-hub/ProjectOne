# Gym-bro legend bosses (owner idea, 15 Dec)
Owner: "we can use real life gym bro references so that the gym bro community will be locked in with our game, like for example zyzz, larry wheels, sam sulek, arnold, ronnie coleman"

**Decision:** homage, not the real people. Gym bros should recognise each boss right away, but there are no real names, faces, likenesses, trademarked catchphrases or photos. Real people's names and likenesses can't go into a Roblox game without permission: they can be reported and taken down. Several of these people also own trademarks on their catchphrases.

The archetype is in the build, pose, outfit, setting and slang. All bosses stay under 6'0"; each has its own physique.

| Nod to | Our boss (working name) | Build | Recognisable through |
|---|---|---|---|
| Zyzz | **AESTHETIC PRINCE** | lean, tanned, peak aesthetic, small waist | shirtless, the arm-behind-head pose, raves and lights, "we're all gonna make it" energy (an original line) |
| Larry Wheels | **IRON WHEELER** | huge arms and traps, strongman thick | powerlifting chalk, record pulls, an arm-wrestling side |
| Sam Sulek | **THE QUIET BULK** | young, giant mass, soft-edged bulk | baggy tank, eats between sets, few words |
| Arnold | **GOLDEN OAK** | Golden Era: classic V-taper, big chest | Golden Era beach gym, classic poses, cigar-free |
| Ronnie Coleman | **MASS MONARCH** | the biggest mass, thick everywhere | heavy everything, cheerful hype lines (our own wording, not "Yeah buddy" or "Light weight baby") |

Fit them to the existing 6 bosses on GS1–25 (v3811 replan). The Golden Era world already exists in FutureWorlds, which suits GOLDEN OAK.

## Names update (owner: "the name has to sound abit same too")
Use sound-alike parody names. Each must be spelled differently from the real name and read clearly as a joke; there are still no real faces or photos and no trademarked catchphrases.
- Zyzz -> **ZAZZ**
- Larry Wheels -> **BARRY WHEELZ**
- Sam Sulek -> **SAM SULKY**
- Arnold -> **ARNIE STRONGEGGER**
- Ronnie Coleman -> **RONNIE COLDMAN** (fits the Christmas update)

## Map nods (owner: "how about in our map too, we need some references")
Same rule: sound-alike parodies, and no real photos, faces or logos. They're built as Blender props and drawn decals in the premium late-night style, never clutter in the walk paths.
- **Posters / murals:** a "PUMPIN' STEEL" retro movie poster (ARNIE STRONGEGGER, Golden Era); a ZAZZ rave-night poster (neon, the arm-behind-head silhouette); a "METROFLEKS" banner over RONNIE COLDMAN's heavy corner; a BARRY WHEELZ record board ("BIGGEST PULL").
- **Boss corners:** each boss trains in its own zone with matching props:
  - SAM SULKY: a garage-gym corner with food containers and an egg crate;
  - RONNIE COLDMAN: a heavy-dumbbell rack;
  - ZAZZ: a mirror wall with lights;
  - BARRY WHEELZ: an arm-wrestle table and chalk bowl.
- **Gym-meme signs:** "NEVER SKIP LEG DAY" (at the squat racks), "DO YOU EVEN LIFT?" (at the entrance), "MIRIN'?" (on the mirror wall), "WE'RE ALL GONNA MAKE IT" (big wall line), "LIGHTWEIGHT?!" (on the heaviest rack, worded our own way), a "CHALK ZONE" floor stencil.
- **Small Easter eggs:** a pre-workout fridge, a protein-shaker shelf, a scale with "BULK SEASON", a whiteboard PR list.

## 15 Dec: account warning, posters cancelled
Roblox flagged the uploaded PUMPIN' STEEL poster (asset 78245921554696, a bodybuilder in posing trunks) as "sexual content" and put a warning on the owner's account. Studio closed, and the account had to be re-activated.
- All 4 parody posters are cancelled; the files are being deleted.
- **Rule:** no uploaded image may show a shirtless or near-naked figure. Figures wear a tank top or tee and shorts; otherwise use text signs or silhouettes.
- No uploads until the owner says the account is clear. The text meme signs stay.

## Boss corners built (v3928, 15 Dec, facility session)
- **Kit:** 7 faceted low-poly Blender props, 3,288 tris, from a Gemini exploded sheet + numeric spec: `GYM ARC/Art/BossCorners/` (kit_sheet_gemini.png, build_spec.json, build_bosscorners.py, BossCorners.glb, gate/).
  - Props: heavy hex-dumbbell rack, chalk bowl, record board, garage shelf, meal prep + egg crate, golden-era bench + vintage dumbbell stand, mirror light bar.
  - Uploaded as Model 79850482862756 (group). Library: `ServerStorage.GymAssets.BossCorners`; placed in `Workspace.Gym.Facility.BossCorners`.
- **RONNIE COLDMAN:** 2 heavy racks (x1.1) under the dumbbell-wall mirrors at x -158, z -28 / -20, with a "METROFLEKS / RONNIE COLDMAN'S HEAVY END" banner above at y 16.
- **ZAZZ:** a mirror (VIP mirror finish) with 2 LED light bars (Neon + PointLights) in the west wall bay next to the front-double-biceps mural, and a "ZAZZ · AESTHETICS" plate.
- **SAM SULKY:** a 1.3x garage shelf on the west wall at z 13, meal prep + egg crates on two levels, "SAM SULKY'S PANTRY" plate.
- **BARRY WHEELZ:** a record board ("BIGGEST PULL / 1,000 LB / ARM-WRESTLE THE TABLE. CHALK UP FIRST.") behind the arm-wrestle tables at the front glass, and a chalk bowl beside it.
- **ARNIE STRONGEGGER:** golden-era bench + vintage dumbbell stand and a "PUMPIN' STEEL / THE GOLDEN ERA" board, back hall west end (x -35, z -120).
- Text-only signs from earlier: WE'RE ALL GONNA MAKE IT, NEVER SKIP LEG DAY, MIRIN'?, DO YOU EVEN LIFT? and CHALK ZONE stencils.
- No images of people were uploaded (clothed-only rule).
- Not done: Play check under runtime lighting; boss NPCs standing in their corners (the bosses' own work).
- Gotcha: setting TextWrapped=false on TextScaled labels turned TextScaled off. Rebuild the SurfaceGui (clone) to refresh.
