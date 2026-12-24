# The look: smoked glass, carbon weave, photos (24 Dec 2026)

How every screen of Myanmar City looks. This note counts; every older look note is replaced (list at the end).

**From the game (24 Dec, late evening):**
![[Game - shop, first page (phone).jpg]]
![[Game - Gems Museum shop (phone).jpg]]

**The first dark version, now replaced (too plain):**
![[2026-12-24 The look - phone.jpg]]
Drawings from the real code, not the game.

## What the owner said, and what it means

| Owner, 24 Dec evening | So |
|---|---|
| "the colorful gui's dont fit a realistic game" | Dark smoked glass everywhere, after the dark packs (MERCHANT GUI, CRATES GUI) |
| "for our windows, we dont have any textures" | A carbon weave on the glass, like real car trim |
| "these cars pictures could look way better like the one in the studgui pack" | Studio photos of our own cars and parts |
| "Ngl the studgui pack colors are good, its just that its colorful everywhere and it has the stud texture when we dont use studs in our game" | The pack's strong colours, but only on what you press or must notice |
| "the main menu should have 3d effect too" | The main menu stands on the turning glass too |
| "On these too, theres no textures" (the menu buttons) | The weave lies on every button and title bar as well |
| "the 3rd pic is the studgui pack, their textures and effects looks good but in our gui, it looks super plain and looks nothing compared to the very great stud gui" | Light in everything: spots in the glass, rays on the cards, glossy buttons, glowing lines, a shadow under the letters. Still no studs |

Earlier the same day: "Lesson for you: Pack GUI's beat yours", "no 3d effect like the 3d GUI pack? like on some GUI's for example, shop".

## The rules
- **Dark:** windows, cards, bars and second buttons.
- **Green:** the ONE button to press, and money.
- **Red:** X, no, sale tag, the small numbers.
- **Gold:** a featured card, a legendary.
- **Blue:** the picked tab and the fill of a bar. The title bar is one deep blue on every window.
- **A rarity's colour:** only the edge and foot of its own card, and its word.
- **All the rest** is white, light grey or dark. A picked card has a light line and a soft fill.
- **Letters:** Montserrat, white with a light gradient and a black shadow. Burmese has its own letters. **Icons:** plain white.
- **Pictures of things** (cars, parts, crates, houses) are photos or renders with studio light. No line art, no small 3D view that looks like plastic.
- **Never:** studs, cartoon icons, one colour per window, a flat plain panel.

**The layers (what makes it look rich).** Every piece has them, `PackKit` puts them there by itself:

| Piece | Layers |
|---|---|
| Window | the CRATES GUI's glass picture with soft light spots, carbon weave, a glowing cyan line at the foot |
| Title bar | deep blue steel, light rays, a glowing cyan line under it |
| Card | dotted light rays, a sheen, an edge in the card's own colour, a soft light behind the product |
| Button | strong colour in 3 steps, black edge, white inner edge, darker foot, weave, a light across it |
| Letters and bars | gradient and black shadow; bars electric blue |


- **While driving** everything lies flat. The glass turns only in windows and in the main menu.

## Where it lives (`Games/CityLegends/`)

| Piece | Where |
|---|---|
| The whole look | `src/client/PackKit.lua` (read its header) |
| Weave and gloss | `weave` in PackKit puts both on every button and title bar (children `Mat` and `Gloss`), `PackKit.material` on windows and cards |
| Glass and rays pictures | `PackKit.IDS.glass`, `rays` (from the bought CRATES GUI, used by number, never the file), `soft` (our own round light), `sheet` (our own pieces) |
| Card colours | `PackKit.LOOK` (grey, gold, green, cyan = near white, dark), `PackKit.look(colour)` for a rarity |
| Turning glass | `PackKit.stage`; `PackKit.open`, `sheet` and the main menu (`MenuPages.front`) use it |
| Motions (spring in, hop, light over the button, coins) | PackKit's header, "Motions". All stand still with Reduced Motion |
| Car and part pictures | `src/client/MarketKit.lua`: `photo`, `carPicture`, `partPicture`. Picture ids: `CarPhotos.lua`, `PartArt.Photo` |
| Glass pieces and white icons | `tools/ui_pack/glass_art.py` |
| Weave picture | `tools/ui_pack/materials.py` (also made: tread plate, asphalt, steel; not used) |
| Car photos | `tools/ui_pack/car_photos.py` (every car, any paint colour); `studio_car.py` + `finish_car.py` (one fixed picture, like the four in the shop) |
| Part photos | `tools/ui_pack/part_photos.py` |
| Pictures of a screen without Studio | `tools/ui_pack/preview.py` |

The turning window is the idea and the numbers of the "3D Ui Pack" (made by SLICE, shared by CYBER). Keep that credit line in the code.

## Add a screen in this look
1. Open it with `PackKit.open(parent, "TITLE", onClose)`. An older card with its own sizes: `PackKit.sheet`. Glass, weave, title bar, X and the turning come by themselves.
2. Put the title and its icon in `PackKit.HEADS`. (The colour written there no longer colours the window.)
3. Cards: `PackKit.card(PackKit.LOOK.grey, ...)`. One featured card: `LOOK.gold`. A rarity: `PackKit.look(colour)`.
4. Buttons: `PackKit.button("go", ...)` for the one to press. The others `"dark"`, a picked tab (blue) `"pick"`, not possible now `"off"`, no or remove `"red"`.
5. Pictures: `MarketKit.carPicture` and `MarketKit.partPicture`. Without a photo they show the 3D car or the white icon.
6. Words go in `Strings.lua`, English and Burmese.
7. Never draw a panel, button, card, title or bar in the screen's own file. Is a piece missing? Build it in PackKit, with the weave.

## Make a new car photo
Run these in `Games/CityLegends`. One Blender at a time. `car_photos.py` keeps its raw pictures in a temp folder: set `CARPHOTOS` to a folder of your own first.

**For the lists (Night Market, My Cars): two layers, so the game can paint the car**
1. Add the car to `PACKS` or `RAWS` in `car_photos.py`. A raw download first: `python tools/ui_pack/car_photos.py glb`
2. `python tools/ui_pack/car_photos.py render <car id>`
3. `python tools/ui_pack/car_photos.py layers <car id>` (writes `imports/ui_pack/carphotos/<car id>_p.png` and `_d.png`)
4. Look at it on the dark card: `python tools/ui_pack/car_photos.py sheet`
5. Upload both pictures (type Image, group 33151111) and put the ids in `src/client/CarPhotos.lua`: `[car model id] = { paint, rest, width, height }`.

**One fixed picture (shop card)**
1. `blender -b --factory-startup --python tools/ui_pack/studio_car.py -- <car.fbx or .glb> out.png <angle>` (paint, plate and lamps: see its header)
2. `python tools/ui_pack/finish_car.py out.png done.png x0,y0,x1,y1` (one box for each maker's mark to paint out)
3. `python tools/ui_pack/on_card.py sheet.png done.png` shows it on the dark card.

**A part:** add a function `p_<name>()` to `part_photos.py`, then the three commands in its header.

**What makes it look like a photo:** a dark room, one long soft light over the roof, strips at the sides, two lights behind for the edge, a low camera, a shadow where the tyres touch. **Then look close at full size:** nose, wheels, tyres and tail, for any maker's name or badge.

## Check before showing it
1. `python tools/ui_pack/luau.py <file>` says "0 to look at".
2. `python tools/ui_pack/preview.py <out folder> <screen> phone,small,pc en,my`, one run at a time. It draws the windows flat and leaves 3D views empty.
3. Go through the picture piece by piece: windows, cards, buttons, bars, driving buttons. **Is the weave on each one? Is a strong colour anywhere that you can't press?**
4. **Put the picture beside the pack's own picture and count the layers.** Fewer than the pack = not done.
5. In a Studio Play with `tools/ui_pack/play_kit.luau`: `K.real()` shows the turning windows (a normal screen capture leaves them out). See that they turn, that taps land, and that every picture loads.
6. `K.real()` is a still copy: after a change call `K.un()`, then `K.real()` again, or you judge the old screen.
7. A new look: show the owner ONE picture first. Dress the other screens after the yes.

## State (24 Dec, about midnight)
- **In the code and in Studio:** all windows, the main menu, the driving buttons and the shop, in the rich look above. The car photos for the lists, the part photos, the jewellery photos and the shop photos are in (`CarPhotos.lua`, `PartArt`, `tools/ui_pack/photo_ids.json`).
- **Seen in Play:** all main windows in English, most of them in Burmese, phone and PC size.
- **Not seen in Play yet:** the other settings tabs, the odds page of the Premium crate, the workshop's LOOKS page, some customs tabs, the chauffeur window, and this look on a weak phone.
- **Not checked:** a real phone.
- **The owner** got before / now pictures and shop pictures. No answer yet.

## Replaced by this note (for the look; what the screens hold still counts)
- [[2026-12-24 Whole UI in the bought pack - plan]]: one colour per window. Its list of motions still counts.
- [[2026-12-24 Myanmar City GUI - built]]: its look and its table of car pictures.
- [[2026-12-24 Black and gold GUI - drawings]]
- [[2026-12-24 New icons - gold set]]
- [[2026-12-24 Pack tricks GUI - drawings]], [[2026-12-24 Crate shop and dealer - drawings]], [[2026-12-24 Road sign GUI - drawings]]

Which pack for what: [[Packs for every game]]. Lessons of the day: [[Lessons - Galaxy to +1 SHRINK (feel - sound, VFX, screen FX, lighting)]], at the end.
