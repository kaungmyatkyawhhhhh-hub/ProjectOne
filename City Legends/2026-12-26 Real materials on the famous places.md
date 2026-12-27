# Real materials on the famous places (26 Dec 2026)

Follows [[2026-12-26 PBR textures - where we have them, where not]]. **Done on 27 Dec, in the place since version 3040:** all "sure" parts on 21 places (403), Bogyoke's roofs in real clay tiles, painted brick at the High Court (3) and the Secretariat (4). Seen by day in Studio before and after: clearly better at Bogyoke, no place got worse. **Open:** the other "look first" rows, roofs of the High Court and Secretariat (need a photo: tile or sheet?), the owner's white walls, a look at night and on a phone. Tool: `tools/yangon/city/LandmarkMaterials27.luau`. All data, sources and reasons: `build/swarm27/materials.json`.

## What the count really says
- 6,404 plain parts on 43 places (without cars, lamps, signs and facade pictures).
- The 71 million square studs were the **boxes round the meshes**. The real surface is about **7.9 million**. The Secretariat: 4.8 million as boxes, 0.32 million real.
- Of 168 materials in the place, 53 are used in the map. I chose only from those.

## The choice (parts / thousand square studs)
| Place | Sure | Look first | Owner's white | Stays |
|---|---|---|---|---|
| Myanmar Centre | 94 / 142 | | 3 / 258 | 230 / 1,550 |
| Bogyoke Market | 2 / 81 | 1 / 501 | | 9 / 568 |
| Sedona | | 2 / 19 | 2 / 326 | 14 / 380 |
| Convention Centre | 1 / 19 | 1 / 95 | | 18 / 428 |
| Shwedagon | 4 / 116 | 26 / 128 | | 99 / 113 |
| Secretariat | 5 / 69 | 4 / 143 | | 2 / 112 |
| Chaukhtatgyi | 6 / 106 | 1 / 40 | | 19 / 62 |
| High Court | 3 / 31 | 3 / 82 | | 3 / 59 |
| Central Station | 2 / 126 | | | 1 / 0 |
| 12 smaller places | 288 / 387 | 19 / 51 | | rest |
| **All** | **405 / 1,075** | **57 / 1,059** | **5 / 584** | **5,937 / 5,213** |

- **Sure:** a photo or note says what it is. Mostly `YgnRenderPainted` (painted walls), `YgnSteelPainted` (steel, sheet) and `YgnKerb` (concrete).
- **Look first:** clay tiles on Bogyoke's roofs (rows may lie wrong on two sides), painted brick at the Secretariat and High Court (no brick joints), marble outdoors (it went grey on 16 Nov), red and green wood at Shwedagon.
- **Owner's white:** he set these walls white and flat on 16 Nov. The game's rules now say "no plain plastic". Show him one picture first.

## Why the rest stays
- **No material fits:** clean metal panels (Myanmar Centre, Convention Centre), brick at Holy Trinity, yellow tiles at Sule, red floor tiles at Ngahtatgyi. `YgnBrickRed` is too dark and grey for our red.
- **Photo needed:** Sedona's cream wing (our notes disagree: render or panels), roofs of the Secretariat and High Court (tile or sheet), Bogyoke's stalls and ceilings, car showroom floors, mall parapets.
- **Tested before, left on purpose:** Kaba Aye, City Hall.
- Glass, smooth ceilings, statues, signs, cloth, stage pieces.

## Shwedagon's gold
Nothing to do. It already wears `YgnGoldLeaf` up to the bell's band and `YgnGoldPlate` above, as on the real stupa ([[2026-11-16 Research - Shwedagon 1 to 1 blueprint]]).

## How to run it
1. Edit, `PLACE = "bogyoke_market"`, `MODE = "do"`, `ONLY = "WTR"`. If the wall still looks flat up close, meshes do not take the pattern: undo and stop.
2. Then one place at a time, a picture before and after, day and night, phone size.
3. `LOOK_FIRST` and `OWNER_WHITE` switch on the other two groups.
4. `MODE = "undo"` works in any later session: the old look is in the tool's list, nothing is stored in the place.

## Where to look (camera, then target)
| Place | View 1 | View 2 |
|---|---|---|
| Myanmar Centre | 34150,330,28150 to 34845,120,27534 * | car park: 34690,36.5,27470 to 34860,35,27600 |
| Bogyoke Market | 34986,40,43431 to 34985,62,43300 * | roofs: 35200,190,43600 to 34985,75,43200 |
| Sedona | 35600,380,25900 to 34983,220,26798 * | 34717,56,26764 to 34900,110,26860 * |
| Convention Centre | 33746.5,60,21934.5 to 33667,58,22021 * | 33700,240,22750 to 33706,71,21990 * |
| Shwedagon | stairs: 33234,138,37800 to 33234,158,37700 | platform: 33250,181,37330 to 33150,200,37200 |

\* the game's own positions. The others are mine, not tried in a picture.

## Found on the way
City Hall's main roof (`SLB`) has `YgnConcreteBare` on SmoothPlastic, so it does not show. The real one is sea-green metal.

## Cost
No new part, picture or material. Where a material is not loaded nearby yet, a phone loads up to four 1024 pictures.

**Not checked:** the look in the game, brightness (the grey maps darken a wall by about 12%), shimmer far away, memory and frame rate on a phone. The 7.9 million is measured on our model files; 300 parts are estimated.
