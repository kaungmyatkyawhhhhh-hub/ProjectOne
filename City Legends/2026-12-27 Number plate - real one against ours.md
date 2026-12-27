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
- Triangles (version 4): usual plate 3,900 to 4,400, worst (8S-8888) 5,214, street car 190 (was 476). One part more than before (the screws).

## Load it in Studio (version 5)
Files in `imports/sync/plates/` (not in git; `python tools/plates/kit/build.py` makes them again in `build/plate5/`).
1. Upload `PlatePieces5.glb` as a Model: its id into ASSET at the top of `tools/plates/kit/PlatePlace.luau`.
2. Upload `plate5_pics.glb` (nine pictures `plate5b_...` in one file, each comes out as an image asset): the ids into PICS there, set 1, 2, 3, each colour, normal, rough. The names say which is which.
3. `Plates.NAME_ART` (third line) stays as it is.
4. Run `PlatePlace.luau` in Edit. It must answer `50 pieces + BodyTaxi`, nothing after "missing", Body 1.074, 0.486, 0.193. It stops by itself while ASSET is still version 4 or an id is 0.
5. Script and kit go live together (`src/shared/Plates.lua`). Then look at a black, a red and an event's plate close up, at noon and at night, far from the middle of the map.
No going back to the pictures of version 3 or 4, or to a `plate5_*.png` without the "b": they hold the code square, see "No code square" below.

## Compared, three rounds
Same camera as the photo (solved from the plate's corners), similar light (a real plate, a real plate, a real plate and the plate in the owner's clip; the side by sides with photos that are not ours stay in `build/plate3/cmp_*.png`). Repaired: white too bright, RTAD marks too strong, slots looked painted on, rust runs too strong, right seal had holes instead of letters, holder showed as a thick black frame from the side, paint too dull, name line too thin, a box visible round RTA.

Still different, biggest first:
1. The real gloss mirrors real surroundings, so its black runs from blue to brown across one plate. Ours is more even; in the game it depends on the sky picture.
2. Real screws are bare metal with rust and a deep cup washer; ours are painted grey, no metal picture.
3. Real plates have small dents and chips, each its own. Ours all carry the same dust and scratches.
4. In the game's shade our black has no sheen of its own: see below.

## Version 4: round curves (27 Dec, evening)
Seen in Roblox from 25 cm, version 3 showed corners in 8, 0, 3, 5, G, 2 and the small 4 and 3. Blender had hidden it: my pictures were too small and I had allowed 0.14 to 0.17 mm. **Lesson: judge a letter's edge in a crop at the size the player's screen shows, not in a picture of the whole plate.**
- `build.py` `even()`: points at even steps that change slowly with the bend, measured 0.04 to 0.06 mm off the true curve (0.10 at a few sharp inner corners of 4, K and M), never more than about 30 degrees from side to side (37 in the smallest corners). The slope uses the same points, and where two slopes meet its foot now stops exactly on the meeting line; it used to stop in steps, which made the waist of the 8 and the hooks of the 3 jagged.
- Sheet corners 10 sides each (was 6), screws and washers 24 (was 16 and 12). The small 6 and 9 had almost closed; they are open now.
- Finer steps first gave the small G a spike that closed it. Found in a close-up of line one, not by a number. Every outline is now compared with the version before it, so a change like that shows.
- Same pictures as version 3, same names and plate size. A letter's box moved by up to 0.14 mm, so `build.py` wrote AT again.
- Black: the paint's roughness is 0.21 already, so gloss is not the reason it looks dead. Real black in shade reads RGB 25 to 50, with sky on it 85 to 125. Suggested Color (40, 41, 45) instead of (24, 25, 28).

## Version 5: letters are pictures (27 Dec, night)
Version 4 was right in Blender and chewed in the game: points of a curve jumped 0.002 to 0.004 stud sideways. The engine keeps a corner's place in the world as a 32 bit number. At x 34,700 that has steps of 1/256 stud (1.3 mm on the plate), at z 26,900 steps of 1/512. A bigger upload does not help. **Lesson: far from the middle of the map, nothing smaller than about 1 cm may be shaped by mesh corners. Put it in a picture: picture coordinates are not rounded like that.**
- Each letter is one flat tile (2 triangles), 47 x 81 mm for a big one, 29 x 33 mm for a digit of line one, flush in an opening of the sheet. No tile lies in the same plane over another piece, so nothing can flicker. A floor of plain paint 3.6 mm (0.011 stud) under the face shows through any crack.
- Screws, slots, seals, dashes, YGN, white band and rolled rim are in the pictures. Still real 3D: the sheet, its thickness and round corners (3 steps each, the true curve is in the picture), the holder.
- `Body2` = the same sheet with other screws, `Fill` = plain paint, stretched beside a short number or behind a township of one digit.
- Three sets of 1024 pictures, a big letter 308 pixels high (4.11 for 1 mm). A 1080p screen shows about 3.1 for 1 mm from 25 cm. 340 pixels would have needed a fourth set.
- Every tile's border is the same plain paint (dust 3.5 %, roughness 0.21, flat), so seams do not show. First try had a wide soft dent per tile: it drew a faint box round every letter.
- Slopes are measured to the letter's outline, not from pixel to pixel: that gave ribs.
- `build.py` also writes `PlateKit5_snapped0/33/90.glb`: the whole plate with every corner rounded as the engine does at the car's place. **Look at that one, not at the clean one, before an upload.** `test_plates.py` checks that game, mesh and pictures use the same numbers and that the tiles fill the sheet without a gap or an overlap.
- Proof that the check is the right one: version 4 run through it comes out chewed exactly as in the game, version 5 stays clean (`build/plate5/snapped_v4_above_v5_below.png`).
- Blender shows thin dark lines between the tiles there. They are shadows of steps up to 0.65 mm; the plate's parts cast no shadow in the game (`CastShadow` off in `PlatePlace.luau`: keep it off).
- A whole plate: 154 to 157 triangles instead of up to 5,214.
- Not seen in Studio yet.

## No code square, no small lettering (28 Dec)
Our plate had a small made-up code square like the sticker on a real one. **Roblox reads any QR-like square as an off-site link and takes the picture down.** So a picture of ours never holds a code square, a barcode, a web address, a handle or a phone number, not even a made-up one. The square is gone from the plate with nothing in its place. Also gone: the small RTA under the dash, the repeated RTAD in the white (now a faint plain weave) and the signs in the two round seals (now plain rings). `tools/plates/no_code.py <picture or glb>` searches for such a square, for any picture; `test_plates.py` runs it on everything that goes up. It must find the square in the old pictures and none in the new ones.
