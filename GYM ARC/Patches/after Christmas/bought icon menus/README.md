# Bought icon menus: in the game since v4841 (24 Dec 2026)

All seven switches are ON in v4841 (saved, not published). The owner wanted all of it at once. The way back: v4828, or set a switch to false in Config/GlowUI.
Drawings the owner said yes to: `GYM ARC/Art/UIKit/icons_24dec/OUR MENUS with the bought icons.jpg`.

## Files
- `patches/0_modules.luau` writes the new modules and puts the switches in. Then `1_more` to `7_tilt`, in any order. Run them in Edit (command bar or `execute_luau`).
- Each patch looks for its places first. If one place is missing or there twice it writes nothing and says which. A second run also writes nothing.
- `modules/` and `parts/` are the sources. After a change: `python build.py`.

## Switches (Config/GlowUI, all true)
| Switch | Screen | Test in Studio only |
|---|---|---|
| IconMore | More | `TestIconMore` |
| IconDaily | Daily, both tabs | `TestIconDaily` |
| IconItems | Items | `TestIconItems` |
| IconShop | Shop | `TestIconShop` |
| IconXmas | Christmas calendar | `TestIconXmas` |
| IconWalk | walking screen | `TestIconWalk` |
| Tilt3D | the new windows hang in 3D | `TestTilt3D` |

Off = the old screen, untouched. Patch 1 must be in before IconWalk goes on (the walking screen moves buttons into More).

An icon with no id yet shows the game's old picture, so nothing is ever blank.

## Icons
**28 from the pack, by asset id, no upload (load test needed; seller's licence not checked)**

| Icon | Asset id | Icon | Asset id |
|---|---|---|---|
| winged star | 100407563910767 | cash (unused) | 77689842675584 |
| shopping bag | 100502433134221 | coins | 78190095108772 |
| alarm clock | 109263089239848 | open chest | 79466628555036 |
| dumbbell | 121134385003943 | locked chest (unused) | 81851082928770 |
| gear | 124331924736766 | bolt | 82448039577598 |
| speaker | 124496008605478 | blue star | 87525393024431 |
| screen | 131389088670356 | purple book | 88251876852077 |
| scroll | 132069584048529 | treadmill | 88613768130850 |
| gift pile | 132412812403924 | purple star (unused) | 90713783341736 |
| money sack (unused) | 135411772831771 | trophy | 94922324878489 |
| blue diamond | 136245131144281 | grey star (unused) | 115300858417725 |
| pink flaming star | 137928719725866 | green star (unused) | 119722055590328 |
| snowy calendar house | 76107714179216 | black star (unused) | 128842337304448 |
| wing (unused) | 124057758130514 | staff (unused) | 135141386631584 |

**25 of ours need an upload** (`Art/UIKit/icons_24dec/own/`): flame, crown, whistle, gymbag, more, shaker, meal, serum (Titan), beast, mix (Monster), tub (Recover), pump, gains, gift_red, gift_blue, gift_green, gift_purple, check, cane, auto, skate, barbell, dna, flag, trash. That is one more than the 24 first counted: the trash can is new.

## Tests, no Studio needed (`test/`)
`COPY` = a folder with the game's scripts (`index.txt`, `src/`, `now/`), kept on the PC only.
- `lune run test_patches.luau COPY OUT`: every patch goes in once, in both orders and alone, a second run stops, all compiles.
- `python check_names.py OUT COPY/now`: every name a patch uses is declared above it.
- `lune run draw.luau OUT SHOTS`: runs the real modules with made-up player data on 6 screen sizes and taps every button.
- `python look.py SHOTS PNG icons...`: draws the screens and measures small buttons, shrunk, cut, covered or overlapping words.

Limits: made-up data, a home-made copy of Roblox's layout, not Roblox. It cannot show real fonts, blur, tilt, sound, or a controller.

## The 3D tilt (`modules/IconMenus/Tilt.luau`, credit line: UI PACK by SLICE)
To see it: `Art/UIKit/icons_24dec/tilt/SHOP 3D TILT.mp4`, or on this PC open `SHOP 3D TILT.html` and move the mouse (the page holds pack pictures, so it stays on the PC).
- Mouse: up to 10 degrees sideways, 7 up and down, smoothed with 1 - exp(-dt x 7). Finger: at most 4 and 3, for 0.45 s after a tap, then flat; never while scrolling. The phone also swings in 4 degrees on opening.
- Opens in 0.6 s from 0.3 size with a little overshoot, no lean before that. Closes in 0.24 s. Our game's own blur and hidden HUD stay.
- Different from the pack: the window turns round the place under the mouse (or the last tap). The button you point at stays where it is and as big as it is, and the far side sinks. The first version sank the side you point at, and the X slid about 180 px away from the mouse. The film and the html page still show that first version.
- During the tutorial and Coach Dex's tours the window is flat, because they darken the flat screen round one button.
- Name labels, outlines and the phone joystick would draw over a 3D window, so they hide while one is open.
- One loop for the open window only; the test checks it is gone after closing. Reduced Motion or a controller = flat.
- The top right row hides while a tilted window is open (it would lie over the X).
- The Christmas tabs Prizes, Climb, Present and Saturday are the old flat window.

## What had to be checked in Studio (done 24 Dec, except a controller; notes in Progress/2026-12-24 Bought icon menus in the game.md)
1. Each pack icon loads. The 25 uploads load.
2. Tilt, on the smallest phone at graphics 1 and on PC: text is sharp (if soft: canvas x2 with a UIScale); every button hits where it is drawn, corners at full lean too; scrolling; the coach picture and other pictures; standing with the back to a wall (nothing may block taps); a notch phone (camera size against screen size).
3. Colours: the same window flat and tilted, side by side, in the dark gym and outside in the snow. Our light grade must not change them.
4. Codes has its own text box in the HOME window, which stays flat. No tilted window has a text box today.
5. Tours: `Config/Guides` looks for old places in Items and Daily (`Root.Group.Panel...`). With the new screens those tours do not start. Give them new targets before Items and Daily go on. Same look at the tutorial arrow and the Doctor.
6. Scripts changed after 23 Dec: a patch that finds a place missing says so and writes nothing.
7. The Christmas calendar ends 7 January 2027, 00:00 UTC. Later than that, skip patch 5.

## Left out on purpose
Best streak, EASY / MEDIUM / HARD, MOST BOUGHT, the calendar's rarity art and days left, the login streak in the Christmas window, the boost row inside the growth card (it keeps its old place). The Pass is called "Auto Rep" like the product (the drawing said Auto lift), and the first Items tab says "Bag", because belts and shirts are in it too (the drawing said Food).


## v4912 (25 Dec): one colour style
All colours are in `modules/IconMenus/Paint.luau` (steel, gold, green, red). `parts/12_calm.luau` holds the small edits outside IconMenus. Checks: `test/one_table.py` (no colour written anywhere else), `test/calm_look.luau` (in a Play, every window).
