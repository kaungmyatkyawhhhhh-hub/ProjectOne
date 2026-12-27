# Number plate: the real one against ours (27 Dec 2026)

Owner: "the license plate looks abit fake"; before that "it look like its just a flat paper with license plate numbers instead of a license plate". Bar: it must pass for a photo.

(The side by side shows a stranger's real plate, so it is not in this public vault: `Games/CityLegends/build/plate3/real_against_ours.jpg` on the PC.)
Top left: real plate (photo SeanT313, Wikimedia Commons, CC BY-SA 4.0). Top right: ours from the same camera, computed from the photo. Below: ours. All ours are Blender pictures, not the game yet. This picture is CC BY-SA 4.0 too.

## What makes a real one look real
1. **Only the flat top of a letter is white.** The soft slope round it is painted like the sheet (glossy black or red) and catches a thin light line. The old kit painted the slopes white, so every stroke looked 12 mm wide and puffy.
2. Slim even strokes, tall narrow letters, metal pressed up about 1.2 mm (ours before: 4).
3. No plastic frame: a thin sheet with a white band and a 2 mm rim in the sheet's colour, on a smaller dark holder.
4. Two screws that are never alike, dull and flat, in **slots** 21.5 x 7 mm. The "dashes" left and right of YGN-38 on the official picture are these slots with white behind them, not paint.
5. Black is never dead black: glossy paint shows the sky (RGB 25 to 45 in shade, 85 to 125 where it sees the sky). Dust along the lower edge, fine scratches, faint grey RTAD marks in the white.
6. Real plates are flat, not bowed.

## Measured (mm on a 358 x 162 plate, from its middle, x right, y up)
| | three lines (new) | two lines (before 2021) |
|---|---|---|
| number | 71 to 78 high, 38 to 40 wide, stroke 8.5 to 9.5, one letter every 47, middle at y -2 to -6 | 79 to 81 high, 40 wide, stroke 9 to 9.5, y -22 to -23 |
| dash | 20 to 22 x 11 at x -48.5 | same |
| line one | 24 high, 22.5 wide, stroke 5, every 29 to 32, y +54 to +57 | 37 high, 28 wide, stroke 6.6, y +43 |
| line three | 19 to 20 high, 10 wide, stroke 3.2, every 12.8 (11.7 for 19 letters), y -58 | none |
| RTA | 6 high at (-48, -17), pressed, no paint | same |

White band about 6 wide, 2 inside the edge, corner radius 10. Slope round a letter 2.5 to 3. Seals: steering wheel 20 across at (-151, 53.5), wheel with RTAHQ 26 at (148, 52.5), both in the sheet's colour. Slots at (-97, 54.5) and (94, 54.5). Screws 9 to 12, caps 16 to 19. Small grey code square 13 at (-129, 46). The same numbers are in `tools/plates/kit/layout.py`.

Photos (links only, not ours to copy): [photo 1, official](https://www.gnlm.com.mm/deadline-for-changing-new-embossed-vehicle-number-plates-extended-until-end-of-april/), a real plate and a real plate on myanmaritv.com, [photo 2](https://c8.alamy.com/comp/PA7F22/car-registration-number-plate-yangon-myanmar-PA7F22.jpg), [photo 3](https://c8.alamy.com/comp/GKK36G/car-number-registration-plate-yangon-myanmar-GKK36G.jpg), [photo 4 and close-ups of seal and washer](https://blog.europlate.org.uk/category/burma/myanmar/), [photo 5](https://commons.wikimedia.org/wiki/File:Private_Vehicle_Registration_Plate_in_Yangon.jpg), Commons Myanmar_plate_private_black_2019 and commercial_red_2019 (Jan CZ), the owner's clip IMG_0931 at 20.5 s.

## What changed
- `tools/plates/kit/`: `layout.py` (every place and size), `glyphs.py` (A to Z, 0 to 9), `paint.py` (the pictures, drawn by code), `build.py` (the pieces), `look.py` and `compare.py` (pictures from a real photo's camera).
- One set of pieces and pictures for black and red: the picture is see-through where the sheet's paint shows, so the part's Color decides.
- New pieces: `Blank` (event plates), `Bolts1`, `Bolts2` (picked by the number). `Plain` and `PlainTaxi` (street cars, number drawn) stay cheap. Piece names, plate size and depth are as before.
- `src/shared/Plates.lua`: new places, Color per kind, screws, line three from a picture of pressed letters (`Plates.NAME_ART`; empty = the old font).
- Triangles: usual plate 2,600 to 2,900, worst (8S-8888) 3,401, street car 190 (was 476). One part more than before (the screws).

## Load it in Studio
Files in `imports/sync/plates/` (not in git; `python tools/plates/kit/build.py` makes them again in `build/plate3/`).
1. Upload `PlatePieces3.glb` as a Model, then `plate_color3.png`, `plate_normal3.png`, `plate_rough3.png`, `plate_names3.png` as Images (image ids, not decal ids).
2. Put the first four ids at the top of `tools/plates/kit/PlatePlace.luau` (ASSET, COLOR, NORMAL, ROUGH).
3. `Plates.NAME_ART = "rbxassetid://<names id>"` in `src/shared/Plates.lua`, and that script into Studio.
4. Run `PlatePlace.luau` in Edit. It must answer `50 pieces + BodyTaxi`, nothing after "missing", Body 1.074, 0.486, 0.190. Then look at a black and a red plate close up, at noon and at night.
5. Script and kit go live together: the old script on the new kit gives red plates black letter edges.
Going back: `PlatePlace.luau` of commit 3635bec1b (asset 74118793676050) and `Plates.lua` of the same commit.

## Compared, three rounds
Same camera as the photo (solved from the plate's corners), similar light (a real plate, a real plate, a real plate and the plate in the owner's clip; the side by sides with photos that are not ours stay in `build/plate3/cmp_*.png`). Repaired: white too bright, RTAD marks too strong, slots looked painted on, rust runs too strong, right seal had holes instead of letters, holder showed as a thick black frame from the side, paint too dull, name line too thin, a box visible round RTA.

Still different, biggest first:
1. The real gloss mirrors real surroundings, so its black runs from blue to brown across one plate. Ours is more even; in the game it depends on the sky picture.
2. Real screws are bare metal with rust and a deep cup washer; ours are painted grey, no metal picture.
3. Real plates have small dents and chips, each its own. Ours all carry the same dust and scratches.
4. Letters are cut from straight pieces (0.14 to 0.17 mm off the true curve): it should only show closer than about 20 cm.
5. Not seen in Roblox yet: the game's light, the see-through colour picture and the normal picture's direction must be looked at in Studio.
