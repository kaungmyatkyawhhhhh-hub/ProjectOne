---
tags: [city-legends, yangon, landmark, entrances]
created: 2026-11-29
---
# Venue entrances redone 1:1 from photos (29 Nov 2026, evening)

Owner: "Make the novotel entrance gate better and next continue and do the same for sedona and melia", "and also the central". Rule (same day): every venue 1:1 from photos of that exact place.

**State: all four are in the place, saved v2500, not published. Not seen in Play.**

## Novotel Yangon Max (second pass)
Photos: the hotel's day photo (`Novotel-3.jpg`), a video frame of the gate dated Sept 2026, guest photos of the ceiling and second door (undated). 17 new files in `build/landmarks/novotel/refs/` (`ent_*`, `SOURCE.txt`), this PC only.

| Part | Now |
|---|---|
| Gate on Pyay Road | two navy totems (NOVOTEL / YANGON MAX / Welcome), a raised red and white boom, cones, the low block with small sign boxes (made-up names), a hydrant |
| Road edge | hedge, clipped shrub balls, fat palms, one row of 14 steel flagpoles with gold ball tops, 6 parked cars |
| Entrance box | champagne-beige panels, deep fins on its left third and side, blue glass in nine bays, NOVOTEL on the beige head |
| Under the box | three smooth bronze columns on dark drums, white ceiling with a round lattice ring and a pendant, scanner arch at the doors |
| Second door | to the right, thin canopy with small lit NOVOTEL letters, disc-top lamps |
| Fountains | three black basins in a row in front of the columns, each with a grid of jets (lit red, green, white at night) |
| Ground | the grass between the hotel and Pyay Road is now paving |

Still different: (1) the real second totem stands on an island in the middle of the drive, ours stands at the corner so the lane stays clear; (2) the map's lane still sits a little above the ground beside it (the real court is one flat surface); (3) the towers behind are unchanged; (4) which way cars go in and out is not proven by any photo.

![[2026-11-29 Novotel - gate from Pyay Road (Studio).jpg]]
![[2026-11-29 Novotel - entrance second pass (Studio).jpg]]

## Sedona
Photos: drone frame Mar 2025, vlog frames Aug 2026, aerial Apr 2024 (in `build/landmarks/sedona/refs/ext_*`).

Was: one flat red roof on fat columns, standing alone on the lawn. Now (`Landmarks.SedonaEntrance`, 179 parts): a pavilion with three tiers of red tile roofs and a small front gable, a white ceiling with downlights, a covered way with slim white columns to the doors, white planter walls, the SEDONA name on grey stone; a raised round fountain with a black and white chequered wall and a ring of jets; 8 flagpoles; clipped ball trees and palms.

Still different: the old fat columns and flat fountain are part of the old model and still show under the new roofs; the road gate (wall, sign wall, hut, barrier) is the 16 Nov one and was not redone.

![[2026-11-29 Sedona - entrance (Studio).jpg]]
![[2026-11-29 Sedona - entrance fountain (Studio).jpg]]

## Melia
Photos: the hotel's straight-on dusk photo of the entrance and its top-down forecourt photo (both undated), a drone frame of the entry (Apr 2025), the doors from inside (Aug 2026). 13 files in `build/landmarks/melia/refs/`. **No dated ground photo of the entrance itself was found.**

Was: a small white canopy on blue posts with gold letters, in front of a blue and white striped wall. Real: no canopy; the podium's upper floors overhang the drop-off. Now (`Landmarks.MeliaEntrance`, 165 parts): bands of grey granite and ribbons of glass over the drop-off, on square black columns; white ceiling with cove strips and downlights; MELIA YANGON (with the tilde) in thin letters on the lowest band, left of centre; a glass lobby wall with a bronze portal at the door; planters with palms, hedge and bollard lights; a guard booth with a dark hip roof and yellow and black arms; 14 small flags by the road. At night the upper glass ribbon and the lobby wall glow warm. The old gold sign is in `ServerStorage.MeliaOld`.

Still different: (1) the real forecourt is much bigger (an oval palm island with a pond, the pool-deck prow above); ours is the narrow strip the map has; (2) the rest of the podium outside this 168-stud stretch still has the old blue and white bands; (3) the lobby is not rebuilt (round, two storeys, crystal spiral chandelier); (4) the tower's crown also carries a HAGL logo in 2023: not added.

![[2026-11-29 Melia - entrance (Studio).jpg]]
![[2026-11-29 Melia - entrance at night (Studio).jpg]]

## The Central
Photos: Eleven news frame Oct 2026 (the canopy), walk video Mar 2025 (podium, LED screen, wall letters), the Sep 2025 tenant plan.

Now: the two blocks end in curved glass fronts with bronze bars and a frosted top band; between them the tall steel and glass canopy at two levels on four slim columns with light strips; shop fronts in dark metal and glass with white names on black bands; a three-storey base under the towers; a gold-framed LED screen and THE CENTRAL wall letters at its south end.

Still different: shop names are made up (the real ones are real brands); the base under the towers is a simple block; the fountain and the statue are not built.

![[2026-11-29 The Central - entrance canopy (Studio).jpg]]

## Found on the way
The glass-wall picture used on all these buildings stopped loading after the Studio restart (every glass wall was flat blue). Uploaded again (Image 96608371119569) and swapped in the place and in every tool.

## Tools
`tools/yangon/Entrances.luau` (`ClaudeTools.Entrances`: `sedona()`, `melia()`, `undo(name)`), `tools/yangon/Novotel.luau`, `tools/yangon/TheCentral.luau`.
