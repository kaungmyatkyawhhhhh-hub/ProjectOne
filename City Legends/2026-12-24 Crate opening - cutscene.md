# Crate opening: the cutscene (24 Dec 2026)

What a player sees after OPEN 1 or OPEN 5: our own container lands, the car knocks from inside, it goes dark and quiet, the doors swing open, one flash in the rarity's colour, and the car stands there with its name. The better the car, the longer. SKIP always works.

**State (24 Dec, late evening):** round 3 is in Studio and was seen in Play: the doors open into a real box, the first opening of a visit is whole, low-end mode shows the car before its name. Not published, and not seen on a real phone. **The pictures below are drawings made from the real code, not Roblox screenshots.** The red car is a stand-in: in the game it is the car the player won.

Shop, prices and odds: [[2026-12-24 Night Market and crates - built]]. They did not change: the server picks and saves the car before the scene starts.

## The seven versions

**Hypercar** (5.7 s): the doors creak open in the dark, two headlights come on, the engine starts.
![[2026-12-24 Crate opening - hypercar.jpg]]

**Mythic** (4.9 s)
![[2026-12-24 Crate opening - mythic.jpg]]

**Legendary** (4.3 s)
![[2026-12-24 Crate opening - legendary.jpg]]

**Epic** (3.7 s)
![[2026-12-24 Crate opening - epic.jpg]]

**Rare** (3.1 s)
![[2026-12-24 Crate opening - rare.jpg]]

**Uncommon** (2.7 s)
![[2026-12-24 Crate opening - uncommon.jpg]]

**Common** (2.1 s): no fall, no knock.
![[2026-12-24 Crate opening - common.jpg]]

**OPEN 5:** only the best car's scene, then the five cards pop in one by one with rising notes.
![[2026-12-24 Crate opening - open 5.jpg]]

In Burmese:
![[2026-12-24 Crate opening - open 5 Burmese.jpg]]

On a PC:
![[2026-12-24 Crate opening - PC open 5 Hypercar.jpg]]

**Low-end phones and Reduced Motion:** the short version. The closed container stands there (on low-end it knocks) while the car loads, then the car beside the open container, then the words.
![[2026-12-24 Crate opening - low-end.jpg]]

**A car that is still not loaded after 6 s:** its dark shape from the shop stands there, and the real car takes its place when it comes.
![[2026-12-24 Crate opening - car never loads.jpg]]

## Round 3: what the second Play showed, and the fix

| Fault in the game | Cause | Fix |
|---|---|---|
| Low-end: the name came about 3 s before the car | The short version wrote the words at once, whether the car was loaded or not | No word before the car is really there, in both versions. The container knocks on until then, 6 s at most, then the dark shape. SKIP still works at once |
| The container looked bricked up with a grey wall, and the car inside could not be seen | Roblox's import had turned every piece half round its own middle, so the back wall stood at the front | The scene turns the pieces back. The model itself was right: no new upload |
| The doors were nearly black before the dark moment | The same turned pieces, and too little light | Pieces turned back, and more light on the doors while it lands and knocks |
| White dots beside the front post | Hinge parts poked through behind the post, right beside a lamp | The doors now turn round a line in front of the post, as on a real container. Nothing cuts through any more |
| First opening: the floor was a flat grey sheet | Its pictures loaded after the container's | Both load when the shop opens. Until they are there the floor is plain and dark |
| SKIP sat in the screen's corner | It was 8 px from the edge | Every word and button stays 20 px inside the safe part of the screen |
| OPEN 5 showed a cheaper Epic than the best one | Equal rarities were not compared by price | The dearest car of the best rarity, and its row is marked |
| A quick second press closed the result unread | OK worked from its first moment | OK, SHOW ON MAP and Escape do nothing for the first 0.6 s |

## Round 2: what the first Play showed, and the fix

| Fault in the game | Fix |
|---|---|
| The first time, the car was on the screen before the container's walls had loaded | The container starts loading when the shop window opens. The car comes only after every container piece is there. Still missing after 3 s: black, then the last picture without the container |
| It looked flat: no real light, shadows or reflections | A closed dark room of its own at y 3800, seen only by this player: real steel, wet concrete with puddles, real lamps |
| The maker's "SV" letters showed on the car's side | The full player car with its covers, not the light copy |
| A thin light line on the horizon | The ground fades to black well before its edge, in front of black walls |
| A straight shadow edge in the shop's container pictures | New picture sheet: the shadow ends before the border |

**The lights:** key (warm, the only one with shadows), fill, rim, one inside the container, one out of the doors, and two headlights for a Hypercar. At most 7. All numbers are in the table `LAMPS` at the top of `CrateOpening.lua`.

**What it borrows and gives back:** camera, driving controls, Lighting, sky, haze, blur and the other screens. They come back after OK, when the window closes, when the player resets, and after an error.

**Changed on purpose:** on a reset the whole shop window closes, and a result the player did not see yet shows the next time the shop opens. The soft glow picture behind the container is gone.

## Shot list (seconds from the start)

| Rarity | Lands | Goes dark | Doors swing | Car shown | Buttons | Knocks | Flash strength | Sparks |
|---|---|---|---|---|---|---|---|---|
| Common | stands there | 0.30 | 0.55 | 1.05 | 2.05 | 0 | 0.22 | 0 |
| Uncommon | 0.50 | 0.78 | 1.08 | 1.58 | 2.68 | 1 | 0.30 | 0 |
| Rare | 0.55 | 0.83 | 1.23 | 1.78 | 3.08 | 1 | 0.42 | 8 |
| Epic | 0.60 | 1.08 | 1.58 | 2.18 | 3.68 | 2 | 0.52 | 12 |
| Legendary | 0.70 | 1.18 | 1.78 | 2.48 | 4.28 | 2 | 0.64 | 20 |
| Mythic | 0.80 | 1.48 | 2.23 | 2.98 | 4.88 | 3 | 0.72 | 20 |
| Hypercar | 0.80 | 1.48 | 2.78 | 3.68 | 5.68 | 3 | 0.80 | 24 |

- One full-screen flash per scene, never more.
- If the car is still loading, the container knocks on (two knocks every 0.9 s) until it is there, 6 s from the start at most. The dark moment comes after that.
- OPEN 5 stays at least 1.5 s after the car is shown, so all five cards come in.
- Nothing hints at a better car that the player did not get.

## Sounds (all were in the game already)

| Moment | Sound |
|---|---|
| It falls | whoosh |
| It lands | heavy thud |
| Each knock | soft thud, a little higher each time |
| The dark | silence (Hypercar: its engine starts 0.34 s before the doors swing) |
| The doors | whoosh |
| The flash | boom, from Rare up |
| The name lands | small note for Common and Uncommon, the level-up sound from Rare up |
| Cards of OPEN 5 | five rising notes |

SKIP drops the sounds that are left and plays only the name's note.

## What the study showed

| Example | Numbers | Source |
|---|---|---|
| CS2 case (measured) | press to reveal about 4.3 s; 0.25 s dark right before; burst in the rarity's colour; item held about 2.3 s | youtube Q2m41GXwHEM |
| Forza Horizon 5 super wheelspin (measured) | 7.6 to 8.5 s a spin; two full white flashes 1.2 s apart | youtube 5iMDl0awBY8 |
| Rocket League black market drop (measured) | about 11 s; black screen right before the item | youtube -3A-m_24-3g |
| Tap Simulator secret pet | highs cut 23.4, heartbeat 29.0 to 31.0, reveal 31.6, title 33.4 | youtube rBA8tIo4apg, our earlier study |
| Pet egg hatch | about 3 s to the reveal, 1.5 s hold | our study of 12 Nov |
| Sol's RNG | black frame before the drop, climax at 70 to 85% of the scene | our study of 5 Nov |
| renzoku cutscene | black 1.1 s, hold 1.8 s | our study of 22 Dec |
| EA FC walkout | about 6 s (FC 24), about 12 s (FC 25, called too slow) | read in search results only: mein-mmo.de, insider-gaming.com |
| Rocket League, Dec 2025 | added a setting to skip the drop animation | read in search results only: rocketleague.com, Steam |
| Mining Clicker Simulator | Fast Open cuts the hatch time by 23.2% | sites.google.com/view/mcswiki |

**What we took from it:** dark and quiet right before the big moment; the rarity's colour in the light; hold the car 1 to 2 s; under 6 s even for the best; SKIP from the first moment.

## The container
Our own Blender model from a sheet of real container doors: 9 pieces, shadows baked in, a made-up number (MCRG 2412). **Version 2 (24 Dec, model 130283382522250):** the inside of the doors has bends and a seal too, because an open door shows both sides. The triangle count and the gate result below are from version 1; version 2 passed the 3D gate as well.

![[2026-12-24 Crate opening - container views.jpg]]

- **3D gate:** `model_gate.py imports/market/crate_container.glb --max-tris 3000` = PASS for Shade, Sheet, Views and Tris. The first run on that copy failed Views, because the four pictures lay beside the other copy of the same file.
- **Known faults:** the back is a plain panel with no bottom rail, and there is a thin gap along the rear edge. The scene never shows the back. Fix both before using this container anywhere else in the game.

## What it costs
- While it runs: the container (2,609 triangles), the room and the ground, the one full car, at most 7 lights (one with shadows, none on low-end phones) and at most about 32 small pictures.
- Pictures: one 1024 x 1024 sheet, three ground pictures and three for the reflections.
- After it: nothing keeps running and nothing stays in the world.
- Memory and frame rate on a phone: not measured.

## Checks (on the PC, without Roblox)
- **Opening (round 3):** 3,428 checks each on phone and PC size, 0 wrong. In every single frame: no word while no car (or its dark shape) is visible. SKIP every 0.23 s of every version, pressed twice in one frame, ends in the same picture as waiting. After OK, SKIP, a closed window, a reset and three forced errors the world is exactly as before. A car that takes 5 s, comes after 7.5 s, never comes or fails to download is covered, and a late container and late floor pictures too.
- 780 SKIPs at mixed moments: no difference in the last picture.
- The checks can fail: 19 copies broken on purpose were all caught.
- Run them: `python tools/market/opening/runtest.py` (about 80 s) and `mutate.py` (about 10 minutes).
- **ODDS page:** 129 checks each on phone and PC size, 0 wrong. It always ends at full size, also after fast double taps.
- **Chances:** `python tools/market/run.py 20000` and `200000`: 122 checks, 0 failed. It compares the shown chances with normal crates (no sure car due). A copy with a slightly crooked roll fails.

## Files
- `src/client/`: `CrateOpening`, `CrateArt`, `CrateShopUI`, `OddsPage`, `MarketKit`, `NightMarketUI`
- `tools/market/container/`: the Blender maker, the sheet, `CrateKit.luau` (puts the container in the place)
- `tools/market/container/WetFloor.luau`: makes the wet ground's material, run once in Edit; `wet_floor.py` draws its pictures (our own, no photo)
- `tools/market/opening/`: the tests of the opening
- Roblox: picture sheet 74059688495978 (the old one was 100724520191596), container model 130283382522250 (version 2; the first was 114957758118351), ground 113907954952266 / 129959886059421 / 134437826803837, reflections 105331256429489 / 127006218364368 / 78315596455636

## Lessons
- **Roblox's import turns every mesh of a .glb half round its own middle.** A piece that looks the same from both ends hides it: here the frame looked right, the open box was closed. After an import, look at something that has only one right way (a label, a hinge, an open side).
- Draw a model from both face sides when checking it: my drawings hid the back faces, so the wall did not show there.
- When something in the game looks wrong, first rebuild the game's own picture with the suspected cause. Here it matched in three pictures, and only then did I change code.
- "Is it loaded?" has three answers: yes, not yet, and it failed. A failed download also ends the wait.
- Words that say what the player got must wait for the thing itself.
- Look at which way a stand-in faces. Mine stood backwards for a while, and the headlights shone from its tail.
- Take a picture of a page after its cards have come in, not 0.2 s after the press.
- The gate looks for the four views beside the exact file it is given.
- A 3D picture box in a screen (ViewportFrame) has no real shadows or reflections. A big moment needs a real stage in the world, only for that player.
- Load everything the first picture needs before the scene starts, and test the very first opening after joining, not the second.
- Metal and wet ground mirror the sky even in a closed room. The scene needs its own dark sky with a few lamps in it.
- Check that a broken copy fails for the right reason. One of mine was "caught" by noise in the test, while the real fault went unseen. The test is fixed.
- **A door that opens must be modelled on both sides.** Closed it looked finished; open it showed a flat plate.
- **Test the first opening of a visit and low-end mode.** Both had faults the second opening on a PC never showed.
