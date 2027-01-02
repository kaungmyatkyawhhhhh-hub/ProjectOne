# 1 January 2027, evening: what went in and what we learned

## Earth on the roads
The brown lumps on roads and pavements were leftover **terrain**, not models: 341 places up to 15 studs high. Found with rays from above onto the boxes `RCol` (RoadBox R/P), not by looking. Tool `tools/road_surface/EarthOnRoad34.luau` (scan, cut, undo). After the cut: 0. Check after every ground job: earth over roads = 0.

## Cars in front of gates
Two causes. 1. Traffic stood in the queue at a red light, across the gate. Now `shared/Gates.lua` keeps 2,974 driveways free (points: `GateMouths.lua`, from the map data and measured gaps). 2. Parked cars stood inside hotel grounds: 275 removed (`tools/yangon/city/parked_entrances.py`, kinds "drive" and "lot"). Driven in a Play: out of Sedona's gate and in again, free. In one minute of traffic no car stood on a gate (small sample: 67 standing moments).

## The Central has an inside
ORIGIN Coffee (round corner, after 21 photos) and The Central Sweets (after 10 photos). Tool `tools/yangon/CentralInside34.luau`. Lessons from the first look in the game: lamps a third as strong as in Blender, teak darker, a clean wall paint of our own (`YgnPaintClean`, all older paints are stained). A stand-in for far away that stands out on the map must be made invisible, not taken out: streaming puts it back (`WorldFx`, attribute Hide).

## Dials that flicker
Measured in the game with real mesh rays from the driver's eye (not with boxes). Real doubles (two dials in one place) stood in two cars: the Focus RS and the Countach's strip; fixed. In others the live dial stood only 2 to 4 mm in front of the modelled one, too near for a phone's depth: LP560, LP570, 350Z and GT3 now stand 5 to 10 mm clear (`LivePush`). Rule: live faces at least 5 mm, better 1 cm, in front of the model's own.

## Light, day and night (judge 5 found the cause, `DayCycle`)
- **Day was washed out:** too much light and a white horizon. Less exposure and haze, bluer sky. This one change lifted every place.
- **Lilac night horizon** came from the 19.4 key's colours; now dark navy.
- **Dark main roads at night:** the lamp spot was always 10.5 studs beside the outer lane. On roads wider than their lanes that is asphalt, so the lamp was dropped without a word. `YangonRoadside` now looks further in and out. Check to add: every main road has a lamp within 75 studs.
- **"Smoke" lying on the road at night** was the lane wear layer shining under lamps. It is off while the lamps are on.

## Places
- Rider Auto's "floating window frames" belonged to the **neighbour house**: the house kit leaves out the wall where another house used to stand. One wall closes it. Look for the same wherever a kit house was taken away next to a landmark.
- Secretariat brick after the photo (204,101,61). Novotel trunks: a wound string of about 900 lights instead of 90 loose dots; Melia's hedge yellower and fuller. Optima: three soft lamps. All in `tools/yangon/JudgeFix34.luau` (go, check, undo).

## Cars
- Own words, seat emblems, climate signs, the starter car's grille and red strip: `shared/CarWordSpots.lua` + `client/CarWords.lua`, 39 cars, one shared picture each kind, near cars only.
- A maker's letters can be **modelled**, not painted: on the SVJ 63's seats they were faces with a white and red colour. Cure without a new model: `EditableMesh`, give those faces the seat's black, `CreateAssetAsync`. Do it for the plain model AND its `@doors` twin: the player's car uses the twin.
- Plates on toolbox models can carry somebody else's number: two boards with "W1" were deleted from the van.

## Jobs, map, robberies
- After a walking job the screen of the foot player stayed hidden: every foot job now ends with the walking screen on.
- Two functions on one key (truck hook and another) = the hook never answered. It is I now.
- Seen working with a player: delivery, taxi, fire, EPC, cafe, police start, cash truck hook. The JOBS page shows real pictures.
- Showroom walls made of flat cylinders are invisible from the side: 81 are boxes now.

## Checks to add
earth over roads = 0; cars on gates = 0; no link through a wall; windows clear from every seat; no `_Fix` piece left after a cabin swap; bounce button visible; one key, one function; flat cylinders = 0; foot job ends with the walking screen; every letter of a plate is in the kit; lamp within 75 studs.

## Judge 6 and the last round
Fresh judge, 17 pictures, real photos beside them: **none passes (8 of 10)**. Nearest: Meliá by day 7. Most 5 or 6; Secretariat and Optima at night 4. Photo marks against judge 5: four up by one, three down by one (camera spots differ, so one point means little).

Done after it, free for phones, **not judged again**:
- Night exposure 0.66 to 0.34 (19:24 key 0.7 to 0.38): roads were 150 to 160 where photos have 80 to 110; walls and leaves glowed.
- The smoke on the road came back for anybody who **joins at night**: `WorldFx.setDaylight` starts with "lamps lit" and returned before switching the tyre-track layer off. Lesson: a switch must also run once at the start; test joining by day AND by night.
- The white glare opposite Optima = display cars in the showroom with full headlights (range 80). Now 14 and weak (`Dealership.lua`).

Open, best first: Rider's cut steel arms, Novotel's grey box, Junction City's blank sign plate, Strand's wall gap; new ground-floor pictures (Plaza, Meliá at night, Strand door); one new picture for far towers; one shared hedge; pale railing in the middle of Plaza and Meliá road; Secretariat ledges, redder brick; more traffic (test on a cheap phone first).

## Night: radio, road line, truck, menus, movement (1 Jan)

**In the code, waiting for the Studio check**
- **Radio from the car** (`CarRadio` server and client, `RadioData`): every car has its station as an attribute, all hear the same song at the same second, muffled from outside, goes on when the driver gets out. Five stations, one with 17 Burmese songs. While the big sedan bounces its own song plays.
- **Road line** (`RoadLine`): the map's route lies on the lane in front of the car; races use the same.
- **Nitrous = left Shift**, clutch = left Ctrl. **Tyres never wear**, the card is gone.
- **Steady car**: the trembling came from the steering `AlignOrientation`: 0.01 to 0.05 degrees every frame. `RigidityEnabled = true` while driving cures it. What stays is Roblox's own rounding far from the map's middle (X and Z over 32,768: steps of 0.004 studs), 1 to 2 pixels inside the cabin.
- **Bounce button** is a real key in the wood (own mesh and pictures, `HopKey`, `HopData.Cars`).
- **Loading** (`MapReady`, `FarRoad`): far trips end when the ground is there, a thin road is drawn 180 to 1,200 studs ahead, upgrades answer at once.
- **Menus and claims** show in the same frame (`build/swarm35/guispeed`). **Truck, ATM, top middle of the screen**: `build/swarm35/crimefix/HANDOVER.md`. **First ten movements**: `Poses`, `PoseData`, `Doing`. **Made-up places out, four real workshops in**: `Config.MadeUpVenues`.

**Lessons**
- New parts on a car are hidden by `CarSkin` unless their name is on its list (`Hop_*`).
- A mesh that seems too deep may just face the wrong way: a back face is invisible and only the edges show.
- When an answer stops waiting for the save, the old "one moment" lock goes too: a double tap could pay twice. Now the part that is on is refused (`CarLevels` buy).
- After a big stop of a Play with other heavy jobs running, Studio lost its line to the place and opened it again by itself (about 20 minutes). It wrote a safety copy first. Stop the heavy jobs before stopping a Play, and save more often.
- A helper's search over the whole disk ran on for 4 hours. Helpers never search `/`.

## Late night: poles, wires, headlights, Inya Lake, job pictures (saved as version 3574)
- **Poles and wires, whole city.** Concrete and wooden poles, transformer poles, meter boxes, tangled bundles. Lesson that cost an hour: **a Beam lays its picture a quarter turn round.** Lines that should run along the wire must be drawn from top to bottom in the picture. Drawn the other way the wire is a grey see-through ribbon, and no TextureLength cures it.
- **Headlights.** The fault on 48 of 58 cars: a lit lamp was one flat white plate. Cure: a picture that says which parts of the real lamp shine (EmissiveMask), plates out. Three cars done and seen by day and at night (S680, CP9A Champion, AE86); the others follow in batches.
- **Inya Lake shore.** From Google photos of the real walk: tar walk, cement strip, low white wall with posts, weeds and straw down to the water, stone bank along Pyay Road. 1,351 parts, about 104,000 triangles over the whole shore, streamed. Imported meshes came in half turned round again: the script turns them.
- **Job pictures.** Taxi, delivery and police are now shots from the game like the other six: same worker, his car, a real place at night. Own clothes drawn for the courier and the officer (`tools/jobs/work_wear.py`); players do not wear these two yet.
- **Found on the way:** the one-button check squeezed the map window for its phone test and then called its buttons "off screen". Fault of the check, repaired.

## Night 1 to 2 January: five places rebuilt, real materials, Dala at night
**Undo of everything here = version 3574.**
- **Rebuilt from photos:** the stretch Myanmar Plaza to Meliá, the Plaza's car park, Meliá's hall, Novotel (outside, ramp, car park), Sedona (wing, garden, porch), The Central's car park. Placers `tools/yangon` + pack `place35` (103602997412593). Guessed because no photo exists: Novotel's car park, The Central's ramp, lanes and lobby.
- **Real materials (colour, bumps, shine) on twelve famous places:** `tools/yangon/Pbr35.luau`, ids `PbrIds35.luau`. Weak phones: surfaces with the tag `Bumps` lose the extra pictures (`LowEnd.lua`).
- **Blank pictures:** a picture copied to the group by script shows plain colour when the surface is `Overlay`. Always set `AlphaMode = Opaque`. This blanked Junction City's big screen and window walls.
- **Glow and bumps together:** on Dala the glow mask was not drawn when the same surface also had bump and shine pictures. Look at night before calling it good.
- **Changing a picture from a script in a running Play can show grey.** Judge only what was set in Edit before the Play. Junction City's screen: strength 0.9.
- **Earth over a road:** Edit pictures show old, coarse earth. Put the camera there, wait 20 seconds, then take the picture.
- **Menu pictures of places** went missing because the new, big meshes span the whole block: `BELONGS` in `MenuShots.lua` says which model belongs to which place. Every new model next to a place must go in there.
- **PC players:** key list on the right like the owner's reference (`KeyList.lua`).
- **Honest limits:** Roblox has no temporal anti-aliasing and no true street reflections. Pictures from the editor are flat; judge light in a Play.

## Cabins: what the survey found (2 January)
- Of all cabin parts 256 have full materials, 301 a shared material, 278 only a picture, 26 nothing. Worst: astin_dbx, toyoka_lc300, bentlee_contgt, chiron, veyron, audy_r8.
- **Dot test first:** in many imported cars nearly all leather sits on ONE dot of the picture, so no bump picture can work. Cut those faces out into their own part (no vertex moves) and give them a shared material: `tools/cars/UvSplit35.luau`, then `CabinMat35.luau`.
- Shared materials (`CL_LuxNappa`, `CL_LuxHoles`, `CL_LuxTwill`…) give better grain and cost no memory; own pictures only for seams, buttons and metal.

## Cabins with real materials: seven cars (2 January)
Owner: "the cars interiors too, not just the famous buildings". Done and looked at in a Play: DBX (day and night), Focus RS, Bentlee, Chiron, Veyron, R8, SVJ. Tool: `tools/cars/CabinMat35.luau` + `UvSplit35b.luau` (pack asset 132433039282836). The next twelve cars are being prepared offline.
- **Why cabins looked like plastic:** in many imported cars about 90 % of the leather sits on ONE dot of the picture. Cure: cut the part by that dot, then give it a shared material (leather, cloth, carpet, carbon, satin metal). Costs almost no new pictures.
- **Light metal looks like white plastic in our light.** Dark satin = `CL_LuxSatin` (74,75,79); bright milled aluminium = (112,113,117), never above 120.
- **Old fault found:** `ApplyMesh` empties a part's `TextureID`. The copies with opening doors had lost pictures in nine cars. Repaired in five: the SVJ (bare white console), the GC8 trim, the paddles of three Veyrons. Left alone: window tint in the LP700, 12C, F90 and the top Veyron, one small wheel piece in the Urus. `CutMoves` repaired, and the one-button check now looks for it in every car (row "place").
- **Only work on cars players can drive** (`Cars.List`). The LC300 and Alfard are retired: the work on the LC300 was taken out again.
- GC8: the badge floated in front of the horn cup; now it sits inside the ring (`BadgeSpots`).
- Still there: "V10" and the navigation name in the R8's picture, "Chiron" script on its seats, small "SVJ" letters, word plates on two glove boxes.
