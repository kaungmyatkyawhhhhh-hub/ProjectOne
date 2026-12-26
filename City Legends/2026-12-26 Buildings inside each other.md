---
date: 2026-12-26
tags: [city-legends, map, overlaps, buildings, bugs]
---
# Buildings inside each other (26 Dec 2026)

Owner: "there is bugs like 2 buildings inside each other". Sister notes: [[2026-11-26 Overlaps - gas stations and buildings merged]], [[2026-12-26 High FPS - same look]].

## What it was
An ordinary building is a few plain boxes over its real outline (`shells.collision`); up close the kit lays walls and windows along the outline itself. The outlines never overlap (106,855 checked, 0). The boxes did: a house with a bend (L, U, long and narrow with a notch) got rectangles that reached over the house next door. From the street: a tall block growing out of the middle of a low house, or a wall through a wall.

**The November checker never saw it:** it tests landmarks, venues and trees against houses, never a house against a house.

| | Before | After |
|---|---|---|
| Pairs of buildings more than 40 sq studs into each other | 1,516 | 0 of the 17 left were bigger than a corner; those 17 were trimmed too |
| ... of them the smaller one more than 30% covered | 457 | 0 |
| Boxes on the map | 131,587 | 134,028 (+1.9%) |

No building was removed.

## The fix
- `python tools/yangon/city/shell_overlap.py` (55 s): finds every box that stands in somebody else's outline, cuts it to its own building (as few boxes as possible, never onto ground where the building had no box before, so no box on a road) and writes the swap file.
- `tools/yangon/ShellFix.luau` puts it in: 2,219 houses, 4,407 boxes out, 6,848 in; 95 pitched roofs that hung over a neighbour became one smaller roof on each part of the house (as on a real bent house).
- 11 houses were hand-trimmed in November and did not match the file: left alone, then trimmed by hand where they still touched.
- A dealer's service shed (`Dealers.innogen`) stood 8 studs in a row of houses: 10 studs shorter.
- Undo: place version 2913, or the old boxes in `build/city_1to1/buildings_P*/Shell_*.txt`.

## Also checked, clean
- 4,264 landmark, pagoda, park and venue pieces against all houses: only that shed and three tree crowns.
- 60 big landmark meshes by their triangles: 0 in a house.
- 1,027 pieces of the venues the server builds in a Play: 0 (the museum's own room in the museum does not count).

## Rule
After any change to houses or a new landmark: run `shell_overlap.py` and look at the count. **Every overlap check must compare everything with everything**, ordinary houses too.

## Not checked
- The kit's own walls and awnings of two houses against each other up close.
- The 43 narrow houses that now cover less than 80% of their outline (up close the kit walls hide it; from far they look a little smaller).
