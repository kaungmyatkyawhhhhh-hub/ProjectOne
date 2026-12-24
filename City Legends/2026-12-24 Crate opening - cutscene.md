# Crate opening: the cutscene (24 Dec 2026)

What a player sees after OPEN 1 or OPEN 5: our own container lands, the car knocks from inside, it goes dark and quiet, the doors swing open, one flash in the rarity's colour, and the car stands there with its name. The better the car, the longer. SKIP always works.

**State:** the code, the pictures and the container are in Studio. **The pictures below are drawings made from the real code on the PC, not Roblox screenshots.** The red car is a stand-in: in the game it is the car the player got. The light, the glow and the speed on a real phone are not checked here.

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
![[2026-12-24 Crate opening - PC Legendary.jpg]]
![[2026-12-24 Crate opening - PC open 5 Hypercar.jpg]]

**Low-end phones and Reduced Motion:** no scene. The last picture fades in from black in half a second.
![[2026-12-24 Crate opening - low-end.jpg]]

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
- If the car is still loading, the dark part lasts up to 1 s longer.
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
Our own Blender model from a sheet of real container doors: 9 pieces, 2,609 triangles, shadows baked in, a made-up number (MCRG 2412).

![[2026-12-24 Crate opening - container views.jpg]]

- **3D gate:** `model_gate.py imports/market/crate_container.glb --max-tris 3000` = PASS for Shade, Sheet, Views and Tris. The first run on that copy failed Views, because the four pictures lay beside the other copy of the same file.
- **Known faults:** the back is a plain panel with no bottom rail, and there is a thin gap along the rear edge. The scene never shows the back. Fix both before using this container anywhere else in the game.

## What it costs
- While it runs: 18 parts and 2,717 triangles in one 3D view, plus the one car, and at most about 32 small pictures.
- One 1024 x 1024 picture sheet (578 KB file).
- After it: nothing keeps running.
- Memory and frame rate on a phone: not measured.

## Checks (on the PC, without Roblox)
- **Opening:** 2,013 checks each on phone and PC size, 0 wrong. SKIP every 0.23 s of every version, pressed twice in one frame, ends in the same picture as waiting. Closing the window at any step leaves nothing behind. A car that never loads and a missing container are covered too.
- The checks can fail: three copies broken on purpose were all caught.
- **ODDS page:** 129 checks each on phone and PC size, 0 wrong. It always ends at full size, also after fast double taps.
- **Chances:** `python tools/market/run.py 20000` and `200000`: 122 checks, 0 failed. It compares the shown chances with normal crates (no sure car due). A copy with a slightly crooked roll fails.

## Files
- `src/client/`: `CrateOpening`, `CrateArt`, `CrateShopUI`, `OddsPage`, `MarketKit`, `NightMarketUI`
- `tools/market/container/`: the Blender maker, the sheet, `CrateKit.luau` (puts the container in the place)
- Roblox: picture sheet 100724520191596, container model 114957758118351

## Lessons
- Look at which way a stand-in faces. Mine stood backwards for a while, and the headlights shone from its tail.
- Take a picture of a page after its cards have come in, not 0.2 s after the press.
- The gate looks for the four views beside the exact file it is given.
