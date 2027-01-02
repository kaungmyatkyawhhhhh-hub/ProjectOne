# 2 January 2027, evening: what was built and what we learned

Owner's wishes: [[2027-01-02 Owner played 3621 - list]].

## Method that finally worked for real places
One film or photo frame, the camera solved (position, direction, field of view), a picture from the same camera **in the running game**, both side by side, repair, only then the next frame. Before this a whole mall floor was built first and compared from other spots: the owner called it "completely different", rightly.

## Myanmar Plaza and Melia
- New: the way for taxis under the building, one direction per lane, driven both ways with a real car (15/15 and 14/14 points, 16.5 s). The court, lobby door, height bar and green field behind.
- New: the watch and phone counters on floor 1, after a film of 18 June 2026. Light: lamps 0.42, ceiling glow 0.12, shop fronts 0.55.
- Guessed: walls, columns and boards inside the passage, which lane goes in and which out, where the counters lie in our floor, anything more than about 15 m from the film's camera.
- Still wrong: big tree too dark, palms too thick, the ground floor hall, the escalator undersides, the other shops.

## Fire brigade
- Pumper, rescue pick-up, ladder truck (after the real Yangon platforms). Ranks 1-2 pick-up, 3-4 pumper, 5 ladder truck; the ladder rises by itself at the fire in 18 s.
- No choice cards: five fires burn on the map for everybody (48 spots downtown), the electrician's power cuts work the same way (4 of 44).
- Flame numbers: LightEmission 0.45, brightness 2.2, rate 34, life 0.45-0.8 s, 255,196,70 to 255,120,24 to 190,40,10; dark smoke 6-8 s, 4 to 20 studs.
- No sounds of its own yet for the ladder; engine and siren are stand-ins. A person must listen first.

## Cinematic mode
- The vanished screens: the HUD was noted as "off" when the mode was opened while a window was closing. Now both ways in and out give back exactly the same screens.
- On the phone: ••• > first tile, or Menu > More.

## Homes
- One penthouse per hotel, ranked by guest scores ([Trip.com](https://sg.trip.com/hotels/star5/city/mm/yangon.html)): Lotte, Melia, Novotel Max, Wyndham Grand, Sedona.
- **After this version is live, never go back to an older one once somebody bought a home: the old code would delete lotte_royal, melia and sedona from the save.** Tested: saves of old owners keep everything and pay only the difference.

## Community (answer to the "Southwest Florida" wish)
Half true. That game fell from a 15,131 peak to about 1,150 within a month of its relaunch in spite of 22 updates ([rolimons](https://www.rolimons.com/game/5104202731)); [Greenville](https://www.rolimons.com/game/891852901) and [Liberty County](https://www.rolimons.com/game/2534724415) are big and updated within a day. Updates and videos bring people in, the community makes them stay. Done: ranks, callsigns and clothes per department. Next: calls that join departments, a base as meeting place; a Roblox group with adult moderators only the owner can start, at about 30 players.
Names stay neutral ("MM Police"): never the real force's name or emblem.

## Technical lessons
- `CreateAssetAsync` with an EditableMesh does not centre the mesh: subtract the middle first, or the part is drawn beside itself (116 car windows).
- Jagged bright teeth on window rims = bad normals in the source model: `tools/cars/GlassNormals36.luau` (14 windows, 6 cars).
- `ApplyMesh` empties `TextureID`. `Enum.Material.Fabric` draws a knit pattern on buildings.
- The Studio screenshot tool switches the camera to Scriptable: "the camera is stuck" right after a picture is no game fault.
- `PreviewRain` must be true or false, a number does nothing.
- Helper tests that copy their own changes over `src` break once those are merged: `test_live.py` beside them reads `src`.

## The independent judge on the watch counters (he did not build them)
Recognisable: yes. Out of 10: layout 7, light 4, materials 4, goods 5. Repairs in work: open hall side, finer floor grain, even pale ceiling, brighter shop fronts with real shelves, smooth yellow pillar, paler counter panels, more watches, warmer counter floor. His picture pairs were taken with a too wide view (fixed in `tools/look/play_helpers.luau`), so they get redone.

## Result
Version 3658: FULL 37 of 37, cloud check GOOD. Not tried: two real players with the handcuffs, a real phone, all new sounds by ear.
