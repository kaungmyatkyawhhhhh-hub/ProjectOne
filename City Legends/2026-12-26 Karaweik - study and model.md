---
tags: [city-legends, yangon, 3d, landmark, karaweik, kandawgyi, 1to1]
created: 2026-12-26
---
# Karaweik Palace: study and 1:1 model

The golden double barge on the east shore of Kandawgyi lake. Built offline from dated photos; **not yet in Studio** (26 Dec).

## Files
- Build script: `Games/CityLegends/tools/yangon/karaweik.py`. `python tools/yangon/karaweik.py` makes everything and runs the checks (50 s); `--shots` makes the preview pictures (Blender 3.6 in the background).
- Placing script: `Games/CityLegends/tools/yangon/Karaweik.luau` (how to use it is at its top).
- Result: `Games/CityLegends/imports/sync/karaweik/`: `karaweik.glb` (6 meshes, 33,982 triangles, 2.9 MB), `karaweik_atlas.png` (1024), `_metal`, `_rough`, `_glow` (512, night), `karaweik_place.json`, `karaweik_sheet.jpg` (photo measurements laid over the model), `prev_*.jpg`.

## Photos used (Wikimedia Commons; only links here, no copies)
| Date | View | Link |
|---|---|---|
| 14 Dec 2007 | front, close | https://commons.wikimedia.org/wiki/File:Karaweik_Boar_(Restaurant)_at_Kandawgyi_Lake.JPG |
| 18 Nov 2008 | side | https://commons.wikimedia.org/wiki/File:Yangon,_Karaweik_Hall,_Kandawgyi_Lake,_Myanmar.jpg |
| 4 Jul 2009 | night, north-west | https://commons.wikimedia.org/wiki/File:Karaweik_at_night.jpg |
| 24 Dec 2011 | front, slanted | https://commons.wikimedia.org/wiki/File:Karaweik_Boat_(restaurant).JPG |
| 1 Feb 2013 | front, slanted | https://commons.wikimedia.org/wiki/File:Reproduction_barque_on_Kandawgyi_lake_(8437658304).jpg |
| 18 Oct 2013 | south side | https://commons.wikimedia.org/wiki/File:KandawgyiLake.jpg |
| 29 Aug 2014 | south side | https://commons.wikimedia.org/wiki/File:Royal_Barge,_Rangoon_c34.jpg |
| 14 Mar 2015 | front | https://commons.wikimedia.org/wiki/File:Kandawgyi_Lake_1.JPG |
| 14 Mar 2015 | north side | https://commons.wikimedia.org/wiki/File:Kandawgyi_Lake_3.JPG |
| 21 Mar 2017 | north side | https://commons.wikimedia.org/wiki/File:Karaweik_(Unsplash).jpg |
| 11 Feb 2018 | general | https://commons.wikimedia.org/wiki/File:Karaweik_Palace_Restaurant_(27554039937).jpg |
| 12 Feb 2018 | general | https://commons.wikimedia.org/wiki/File:Karaweik_Palace_view.jpg |

- Newest dated photo found: 2018. From above: Esri Wayback, November 2022, and the live Esri picture; both show the same outline as today's map.
- Map: OpenStreetMap ways 117381678 (outline), 907237794 (bridge), 1557971603 (shore gate).
- A photo that turns up in searches (R0005561) is the Legoland miniature. Not used.

## What the photos show
- Two hulls side by side, a hall on each, and a middle house with the tower between them. Red below, a carved gold band, a gold railing.
- Each bow is a whole bird: round scaled body, rolled wing edge, six rows of long feathers along the hull, five standing neck collars, a leaf shield on the breast.
- The head: broad flat duck bill, a hump over it with two round holes, big lidded eyes, a pointed four-step crest, a mirror ball on a chain under the beak tip.
- The sterns sweep up like a blade: red panels in gold frames inside, three small silver spires on top.
- Green roofs, gold carved gable boards with raised horns, white upper walls with gold rosettes, a white tower with green and gold roofs that get smaller, gold spire.
- 2007 had a metal awning over the front terrace; it was gone in 2015, so it is left out.
- Night (2009): the whole boat is floodlit gold-orange, windows warm, white walls pale.

## Sizes (metres; 3 studs = 1 m)
| What | Value | How |
|---|---|---|
| Length, beak to stern | 84.8 (map 83.1) | measured |
| Width over the wings | about 45 | measured |
| Middle to middle of the hulls | 27.2 | satellite; this sets the scale |
| Needle tip above the water | 41.5 | measured |
| Crest / beak / ball | 17.0 / 13.4 / 11.2 | measured |
| Stern tip | 19.4, spires 21.9 | measured |
| Deck / low eave / tower eave | 4.4 / 9.05 / 20.4 | measured |

"Measured" = four photos solved together as cameras; most points land within 4 pixels. The scale can be off by about 2 %.

## Where it stands in the game
- Zero of the model: X 38934.83, Y 36, Z 38213.19. The birds look west, 9.92 degrees towards north: look (-0.98505, 0, -0.17227).
- From the map outline through `geo.py`. **The 1:1 map uses 3 studs a metre, not 3.571.**
- Water level 36 (12.0 m x 3) from the terrain data: the spot is open lake there, bed at 28. Sure.
- Middle position: good to about 1 m. The outline and the satellite picture agree on the heading within half a degree.

## Guessed (no photo found)
- The stern side of the middle house: a mirror of the front. Only the top of a gable is seen behind the roofs.
- The hall walls that face each other between the hulls, and the backs of the hulls (plain red).
- The bridge: its line and width come from the map and the satellite picture; rails, piles, lamp stands and the ramp down to our shore are simple guesses after the little seen in the 2015 photo.
- The size of the bird's rear collars from behind.
- No inside: windows are a painted, warmly lit picture.

## Lessons
- Solving several old photos together as cameras gives real sizes without a plan. The hull spacing on the satellite picture is the ruler.
- Rendering the model from the same cameras and putting it next to the photo finds mistakes fast: the wing edge stood 2 m too far back and nobody would have seen it in a plain preview.
- "Open back" check: 414,000 looks from outside, count those that meet the back of a face. It found missing walls that pictures hid.
