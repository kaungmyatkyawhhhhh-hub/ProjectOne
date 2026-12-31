# Light, lamps, traffic, street trees: "looks real" rounds 6 and 7 (31 Dec 2026)

Owner: "ok fix these: Still not real enough ... toy-like traffic cars, repeated buildings and trees, flat light and empty streets. I'll start with the traffic cars and the night light."

## What was wrong and what changed
- **Main roads without lamps.** Nine client scripts look only inside `Roads.Collide`; the repaired roads (9 folders `CollideFix_*`, about 16,000 boxes) stood beside it, so lamps, light pools, road wear and medians did not see them. The folders now stand INSIDE `Roads.Collide`. Rule: a new road repair goes in there too (`PaveSink28`, `RoadSwap29` changed). Undo: parent them to `Roads` again.
- **Lamps beside a main road** are white, not dim yellow (`besideMain` in `YangonRoadside`). City Hall is floodlit at night (`CityHallFlood31.luau`, 9 lamps, only on when near).
- **A light sheet over the cars' lower half** at night on bumpy crossings (`LampPools`: it was lifted up to 2 studs, now 0.35, first a shorter pool).
- **Brown roads in the afternoon.** Measured: real sunny asphalt 75 to 110, neutral grey; ours 62 and brown. `DayCycle` keys 13, 16.5, 17.3 (old numbers in the comment there): sun warm but the sky colour near neutral, shade a little lighter. The asphalt picture itself is untouched (owner's dark swatch).
- **Leaves too lime.** Lit leaves on screen 166,177,87, real about 100,120,70. `KD.LEAF`: four darker greens, one per tree; trees that stand in the place: `LeafTone31.luau` (514, undo `go(true)`).
- **Street trees** between the poles of main roads (`YangonRoadside`, `STREET_TREES`): not near landmarks, showrooms, boards, stops, junctions, flyovers. Every second one in Low mode.
- **Traffic**: people behind the glass, glass / lamps / rims shine differently (`TrafficShine31.luau`), silver darker, vans and taxis also champagne, grey, sky blue, steel.
- **Awnings and bars** get two more faded colours (`KD.CLOTH`).

## The 12 techniques the owner listed
| Technique | Us |
|---|---|
| Procedural noise | have it: our road, wall and plaster pictures are made with it |
| Normal maps | have them on about 155 materials; traffic cars not yet |
| Roughness map | have it; new on taxi, van, kei truck, bus |
| Ambient occlusion | Roblox has a weak one of its own, no switch; we use soft dark patches under cars and painted shade |
| HDRI sky | our own sky pictures light and reflect already |
| Soft shadows | have them |
| Planar reflection | not in Roblox for parts |
| Subsurface scattering | not in Roblox |
| Particles | have them: dust, leaves, smoke, flames |
| Volumetric light | only sun rays and thin beams; owner said no fog |
| Motion blur | not in Roblox; blurring the whole screen makes driving hard to see. For the trailer only |
| Colour grade | have it, tuned again today |

## Judged
- Round 6 (before trees, leaf and road colour): 0 of 6 passed. Biggest reasons: road colour, few cars, few trees, camera too high.
- Round 7 (with trees, grey roads, driver height): 0 of 6 passed. Nearest: Sedona by day ("could pass for a second at thumbnail size"). In order, what gives us away now:
  1. tree crowns are solid clumps: 20-30% holes to the sky, loose leaf edges
  2. road one even grain: tyre lanes 10-15% lighter or darker, a patch every 10-20 m, dusty edges, paint worn in the wheel tracks
  3. blocky drivers seen through the glass (darker glass), no dirt on the lower 20-30% of the cars
  4. blank sign panels on the signal arms; stars over the city; lamps without bright pools and dark gaps between
  5. few cars, nobody on the pavements
  6. pictures too sharp (phone noise, blown whites): only for posts and the trailer, not the game
- Take pictures at driver height (1.4 m), 60 degrees. After a far jump wait 25 s: earlier the road is missing.

## Still open
Few cars and nobody on the pavements (the owner took the walkers out, so life must come from parked cars, stalls and shops); median lines too clean; buildings far away are plain blocks with holes; real phone not tried.
