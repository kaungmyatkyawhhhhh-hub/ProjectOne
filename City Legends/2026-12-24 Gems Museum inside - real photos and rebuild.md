# Gems Museum inside: real photos and rebuild (24 Dec 2026)

Owner, about the old hall: "This look awful".

![[2026-12-24 Gems Museum inside - before and after.jpg]]

**State:** models, pictures, Studio tool and server code are ready. The hall is **not in the place yet** and has not been seen in Roblox: the pictures here are Blender renders. Steps are at the bottom.

## What the real place is
The venue in the game is the ground floor of the **Myanma Gems Museum and Gems Mart**, Kabar Aye Pagoda Road. The ground floor is a lobby and a hall of jewellery stalls. The museum itself is on the top floor, and photos are not allowed there, so no photo of it exists online. We build the ground floor only.

## The photos
Pictures of other people are not saved here (this vault is public). GM = Google Maps listing "Myanma Gems Museum And Gems Mart". TC = listing "Myanmar Gems Trade Centre", the building joined to it.

| Source | Date | What it proves |
|---|---|---|
| GM, lobby from the left | Jul 2024 | Painting of three women with green and red drapes, its plate "Mother Myanmar's glorious gift of love", 4 white lamps, turned red-brown posts with a silver chain, a bronze statue and a potted blossom tree on each side, a round column in jade mosaic, the carved floor plan board, a monitor over the door, dark lattice with gold curtains, dark polished granite, red-brown plank ceiling |
| GM, lobby from the right | Jul 2024 | Open glass doors into the hall, second mosaic column on a carved red foot, pale green wall, round ceiling lights, white tile ceiling and dark counters seen through the door |
| GM, video still of stall 21 | Jul 2024 | Ribbed dark counter with cut corners, lit glass top, white frame with tubes and silver spots, hanging necklaces, green sign, pink stool, green terrazzo with a pinkish band and brass line, cream walls, cane screen, fire extinguisher, insect lamp |
| GM, the same stall from the front | Jun 2026 | It still looks like that |
| GM, tray of rings | May 2026 | White trays inside the glass |
| GM, porch and outside | Jul 2024 | Entrance side |
| TC, the hall | Oct 2019 | Square cream columns with red-brown trims, white tile ceiling with brown strips, rows of stalls |
| TC, jade boulder | Apr 2017, Oct 2019 | The 33 ton boulder stands **outdoors** |
| TC, jewellery and trays | Jun 2017, Sep 2018, Oct 2023 | What is in the cases |
| YouTube `zn1JRjRN6a8`, 4:45 to 6:55 | filmed 11 Apr 2017 | Stalls and aisles |
| Wanderlog, one counter; shop B-7 | no date | Counter glass and lining |

Text only, no photo: relief map with small lights ([blog, 30 Aug 2014](https://myanmarlifeandcolours.blogspot.com/2014/08/myanmar-gems-museum.html)), three floors of shops ([Wikipedia](https://en.wikipedia.org/wiki/Myanmar_Gems_Museum)). Left out: three GM photos (Dec 2019, Jan 2020) that show another place, and a 2009 video that can't be tied to this building.

## What each thing looks like
| Thing | Real (measured in the photos) | In the game |
|---|---|---|
| Hall floor | Green terrazzo 129,157,145, band 161,157,154, thin brass lines | Same, own texture |
| Lobby floor | Dark polished granite 76,68,68 | Same, own texture |
| Walls | Hall cream 171,179,164; lobby pale green 166,197,186 | Same |
| Ceiling | Hall white tiles 1.2 x 0.6 m, about 3.5 m high; lobby red-brown planks, about 4.4 m | Same look; hall 4 m |
| Lights | Yellowish ceiling panels, tubes and spots on every stall | Panels and tubes glow by themselves, plus 8 small lights without shadows |
| Stalls | Counter 1.0 m high (0.64 wood, 0.36 glass), frame about 2.3 m, sign about 1.0 x 0.4 m | 12 stalls: 8 along the walls, 4 in two islands |
| Columns | 1.0 m square, cream, red-brown trims | 10 |
| Mosaic columns | Round, jade tiles 139,176,177 | 2 |

![[2026-12-24 Gems Museum inside - design.jpg]]

![[2026-12-24 Gems Museum inside - renders.jpg]]

## Made up or changed, because no photo shows it
- How many stalls there are, where they stand, and the column grid.
- The shop names on the signs.
- The Legends Heart with its stand and rope ring (game item).
- The painting is our own (made with Gemini), same subject, not a copy.
- The hall ceiling is 4 m instead of about 3.5 m, so the camera has room.
- The front left corner of the building is closed off.
- The two desks by the street door are only seen on the lobby monitor in the photo.
- No jade boulder inside, because the real one is outdoors. Two framed jade pictures hang in the lobby instead, as in the photo.

## Cost
- 59,918 triangles for everything, 98 mesh parts from 25 different meshes, 254 instances with the server's prompts.
- 4 pictures: one of 1024 px, three of 512 px.
- 8 lights, no shadows. The whole look is hidden past 260 studs (130 in low-end mode).

## How it works
- The old hall was never saved in the place. `GemShowcase.lua` drew it from plain parts at every server start.
- Now the hall is a saved model, `Yangon1to1.Interiors.GemsMuseumInside`. The server finds it, draws nothing of its own, and adds the prompts, glass splinters and alarm. Without the model it still draws the old hall.
- Robbery: the front glass of each of the 12 stalls breaks, and its stones go when grabbed. The Heart is under its dome at the back.
- The shop desk is on the left when you walk in, the VIP desk on the right. The VIP prompt is now E, because it has its own desk (it was R).

## Files (in `Games/CityLegends`)
- `tools/yangon/GemsMuseumInside.luau`: Studio tool (`build`, `check`, `undo`).
- `tools/yangon/gems/`: makers. Order: `atlas.py`, `build.py` (Blender 3.6), `pack_place.py`, then `view.py` and `sheet.py` for pictures. Ids in `ids.json`.
- `imports/gems/`: the uploaded files.
- `src/server/GemShowcase.lua`: function `wire`.

## Put it in the place
1. Load `GemsMuseumInside.luau` as a module in Studio (Edit), run `build()`, then `check()`. It must say 0 problems.
2. Copy `GemShowcase.lua` into the place.
3. Look at it from the street door and at a stall, by day and at night, on phone size. If it is too dark or bright, change `LIGHT` and `GLOW` at the top of the tool and build again.
4. Rob one stall and the Heart, open the shop and the VIP desk, wait for the refill. Then save.

## Checked, and not checked
- **Checked offline:** no faces closer than 0.05 studs, nothing hidden inside a wall, walkways 6 studs wide to every stall, both desks and the Heart. `model_gate` passes on both models. The tool and the server's set-up code ran on a stand-in for Roblox: build, check, undo, 28 prompts, alarm.
- **Not checked:** the look and light in Roblox, a real robbery, frame rate and memory on a phone, and whether any part of the building stands inside the new rooms (`check()` lists it).

## Lessons
- A MaterialVariant on a mesh follows the world's axes, not the building's. In a turned building, tile joints come out crooked. Give the floor its own texture coordinates and a plain picture instead.
- Test walkways with numbers, not by eye: two potted trees had narrowed both doors to about 4 studs and no render showed it.
