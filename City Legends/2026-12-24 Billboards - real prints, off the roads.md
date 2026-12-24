# 2026-12-24 Billboards: real prints, off the roads

Owner, with a picture of a purple "ZAYAR PAINT" board: "These billboards make the game look bad, they stand out because its so bad. and also some billboards are on roads and overhead roads".

**State: made and checked offline. Not in the map yet, never seen in a Play.** The main session installs it (steps below).

![[2026-12-24 Billboards - real clip left, ours right.jpg]]
![[2026-12-24 Billboards - night, and the small size.jpg]]
![[2026-12-24 Billboards - the 8 prints.jpg]]

(Left picture: owner's clip 0929 at 69 s. The others are Blender renders of our model and prints, not game pictures.)

## Before and after

| | Before | After |
|---|---|---|
| Boards along the roads | 1,523 planned (every 9th pole) | 111 fixed places |
| Break the placement rule | 1,060 | 0 |
| On or over a road, deck, lane or junction | 308 | 0 |
| Saved boards of 21 Nov | 6, all six break the rule | all six go |
| Look | gradient box with typed text | steel model with photo prints |

"Planned" = what the old code wanted to build. The old code also refused some of them while running, so fewer stood in the game.

**The six saved boards:** B3 lane edge + street wires; B6 road + lane + street piece; B7 lane + tree + street piece; B10 road + building + tree; B13 in a tree; B14 road. New boards near them: B3 -> (34586, 27172), B7 -> (34550, 28266), Sule Pagoda Road (B10, B14) -> (35930, 44341). B6 and B13 have none.

## The rule (one rule, in `rule.py` and again in the game code)

1. The whole shadow of the board on the ground + 3 studs lies on pavement or grass. Never on a road box, a deck or a junction.
2. No lane middle nearer than 12 studs to that shadow (6 studs from the lane's edge).
3. The ground under the foot is level (0.7) and the ground under the board is about the same height.
4. Nothing above it: rays come from high up, so a deck over the place is hit first and refuses it.
5. No building, landmark, wire, pole, stop, signal or street piece in it; 17 x 17 studs clear round the foot (doors).
6. No tree crown over it, and at most 10% of the 60 studs in front hidden by trees.

The game asks the rule again before it builds each board (roads can change). A place that fails is skipped.

## Checks

- Offline over the real road data, lanes, buildings, trees and P1 street pieces: 111 boards, 0 fail (`proof.txt`).
- In Studio Edit, read-only rays and overlap boxes on the real map: 111 of 111 ok. The foot heights in the list are measured there.
- The game script's own code run offline on the list: 111 of 111 pass lanes and junctions; 111 of 111 refused when the ground is a road. This run found one real mistake (board 91 was refused because the code measured a square box, not the true distance); fixed.
- Models: `model_gate.py` PASS on both. Large 1,928 triangles, small 1,204. Flicker test: 0 pairs.
- **Not checked:** the look in Roblox, FPS, night light in a Play, trees and walls that load on the client (the code asks them while running). **The Burmese needs the owner's eye.**

## What a real one looks like (measured from the clips)

- One round green steel post with a flange, ribs and bolts on a concrete pad; about 12 x 4 m for the big ones, about 8 x 2.7 m for the small ones (estimates from cars and lamp posts beside them).
- A box frame printed on both sides (0929 at 69 s), or one side with an open steel back and knee braces (0936 at 31 s).
- 3 to 6 thin lattice arms over the top with flat lamps; by day their shadows fall on the print.
- Wires often pass in front. The print is a photo with one big Burmese line, a brand line and a strip at the bottom; it is slightly faded and has fold lines.
- **How many:** long stretches of Pyay Road and Insein Road (Sept 2013 photos) show none; at Hanthawaddy roundabout (29 Nov 2018) about ten stand together. So: few, at open places, not one every few poles.

## The prints

Made-up brands: Morning Tea House, Grandma Mya's tea leaf salad, NAGAR ONE phone, Sein Pan Paints, Daw Aye Mohinga, Ngu War Residence, Lay Nyin lime soda, Night Market. Backgrounds: Gemini pictures of 24 Dec with no text. Words set with `ads.py` (no kinzi). Same 8 on the bus shelters, upright. No faces, no real companies.

## Files and ids

- Tools: `tools/yangon/billboards/` (`rule.py`, `find_spots.py`, `pick_spots.py`, `prove.py`, `board_mesh.py`, `board_tex.py`, `ads/ads.py`, `studio_check.luau`, `offline_check.lua`), Studio tool `tools/yangon/Billboards2.luau`, client `src/client/YangonRoadside.lua`.
- Model 112406746986658. Steel texture 139909905712914. Wide prints 117090113536963 and 76511835829729. Upright prints 133886941022056. All approved, group 33151111.

## Put it in (main session)

1. Copy `src/client/YangonRoadside.lua` into Studio.
2. Load `Billboards2.luau`: `install()`, then `check()` (must say 111 of 111 ok), `retire()`, `junction()`.
3. Look at the two templates in `ReplicatedStorage.RoadsideKit`: lamp arms on the printed side, sizes about 36.5 x 35.8 x 10.4 and 24 x 28.8 x 7.4.
4. Play by day and at night near (34586, 27172) and (35930, 44341). Save.
5. Undo: `undo()` and the old script from git.

Low-end phones build every second board. No boards at all stand if the templates are missing.

## Do it again after roads change

`find_spots.py` -> `pick_spots.py` -> `prove.py` (0 fails) -> `studio_check.luau` in Edit -> put the measured heights in `BOARDS`.

## Lessons

- A board is wide: test its whole shadow, not the foot of the post. The old code tested the pole's place only.
- Take the ground height from a ray high above, or a flyover over the place is missed.
- Run the game's own code on the final list, not only the planner's. They measured the lane distance in two ways.

## Sources

- Owner's clips: 0929 (57 to 87 s, 131 to 153 s), 0930, 0932, 0934, 0936 (28 to 32 s), 0937.
- Wikimedia Commons: [Pyay Road and Hantharwaddy Roundabout, 29 Nov 2018, Paingpeace, CC BY-SA 4.0](https://commons.wikimedia.org/wiki/File:Pyay_Road_and_Hantharwaddy_Roundabout.jpg); "Pyay Road.JPG" (23 Sept 2013) and "Insein Road.JPG" (24 Sept 2013), CC BY-SA 3.0; "Billboard in Rangoon (taken in 2006)", CC BY-SA 2.0 (an old painted wall board, not used).
- Leads found by search, not used for measures: [MERAL record 8661](https://meral.edu.mm/records/8661), [The Irrawaddy, photo of the week](https://www.irrawaddy.com/photo/photo-of-the-week-11.html).
- Name check for the condo advert: [Yoma Land](https://yomastrategic.com/our-businesses/yoma-land/).
- No online photo with a stated size of a Yangon pole board was found, so the sizes are from the clips.
