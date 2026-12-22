# GUI look D: build sheet (ON HOLD, do not build)

**Owner, 23 Dec, after "Build it": "our GUI design style looks bad, i cant describe it too".** He is being shown real game GUIs to point at: `2026-12-23 Real game GUIs to point at.jpg`.

Owner, 23 Dec: "yes draw the mix on pc and phone", then "btw the icons look outdated. Build it". Look D is approved. The new icons were drawn after that message; the owner has not commented on them yet, so keep them easy to swap (one table of ids).

- Pictures: `2026-12-23 GUI look D - the mix, PC and phone.jpg`, `2026-12-23 GUI look D - new icons.jpg` (the icons replace the clay ones in the first picture)
- Exact sizes, colours, positions: `Art/UIKit/gui_22dec/modern/mix.py` (PC 1220x745, phone 844x390; functions `walk`, `lift`, `phys`; colours in `C`)
- Icons: `Art/UIKit/gui_22dec/modern/icons/*.png` (512, transparent) and `.svg`; source `icons.py`
- Muscle figures: `P`, `BACKP`, `BX` in `mix.py`

## Rules
1. Slanted: slabs, titles, numbers. Straight: small words, icons, figures.
2. One colour per thing, everywhere: chest red, legs blue, back purple, core yellow, shoulders orange, arms green. Shop red, body purple, items blue, more dark. Green button = do this now.
3. Picture + one word on every button. Icons poke out above the slab. No thin outlines, no clay icons, no paper, tape or marker fonts.
4. White frame + DO NEXT tag on the weakest muscle only; the green button names the same muscle.
5. Touch buttons at least 44 px on phone; clear of the thumb stick, jump and Roblox top-left buttons.
6. Keep the round 2 layout logic, button order and 16 fixes unless the picture shows otherwise.
7. The big figure is a stand-in. Use the player's live character in a ViewportFrame, so the new body appears by itself.

## Fix while building
- PC walking: boosts must not sit over machine name signs. Dark backing is drawn; move them if signs still clash.
- Text must fit at real numbers: 999.9M coins, 1,000+ lb, 100%, long muscle names.

## Motion
Slabs slide in along the slant (about 0.2 s), bars fill, numbers count up, buttons squash on press. Reduce Motion: fade only.

## Scope and proof
Three screens only (body, walking, lifting), behind an off switch, with the old GUI intact. Follow the Founder lock and back up to the vault. Play on temporary data; real PC and phone screenshots of all three; no console errors. Do not publish. Other windows wait until the owner has seen the real screenshots.
