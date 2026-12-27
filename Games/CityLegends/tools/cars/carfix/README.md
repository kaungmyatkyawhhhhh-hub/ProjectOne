# Car repairs as data

One file per car, `tools/cars/carfix/<car id>.json`. You write rows and look at them offline; the lead puts all cars into Studio in one go with `tools/cars/CarFix27.luau`. A second helper's rows for the same car go in a folder beside it (`roofs/<car id>.json`, same format): both files are read together, but no part may get a look in both.

**Numbers:** car studs (right, up, back), middle of the whole model = 0, 3 studs = 1 metre, colours 0 to 255. Parts and their names: `build/repair/parts/<id>.txt` (the game as it is).

## How to work
```
python tools/cars/carfix.py parts bentz_gls cabin              names, middles, sizes, colours
python tools/cars/carfix.py shot  bentz_gls seat --before      the car today, beside the game's own picture
python tools/cars/carfix.py pick  bentz_gls seat 700,300 90,410   what is at these dots (picture of 1344 x 800): part, colour, loose piece as a ready box
python tools/cars/carfix.py find  bentz_gls Body_Trim3 0.6,.5,-2.3   a part's loose pieces, nearest to the point first
python tools/cars/carfix.py fill  bentz_gls                    writes the face count into every box that ends in 0
python tools/cars/carfix.py check bentz_gls                    every row; must say "good"
python tools/cars/carfix.py shot  bentz_gls seat photo.png     today | before | after | real photo, into build/repair/shots
```
Views: seat dash wheel door other back (inside), front rear side nose tail lampF lampR (outside), or your own camera `x,y,z,tx,ty,tz,fov`. About 15 seconds a picture, up to 45 when the PC is busy; `--fine` is smoother and slower.

## The file
```json
{ "id": "bentz_gls",
  "paint": [235, 235, 235], "paint_why": "new factory colour of all Body_Paint parts",
  "looks": [
    { "part": "Body_Leather2", "look": "leather", "colour": [100, 45, 45], "why": "dash top is mahogany, was salmon" },
    { "part": ["Body_Trim", "Body_Trim2"], "all": true, "look": "satin_black", "why": "every part of these names, doors too" },
    { "part": "Body_Cabin", "at": [-2.1, 0.4, -0.9], "tint": [120, 120, 124], "rough": "soft", "why": "keeps its picture, darker and duller" },
    { "part": "Body_Trim9", "hide": true, "why": "stray plank" } ],
  "cuts": [
    { "part": "Body_Cabin3", "mode": "drop", "boxes": [[-1.4, 0.55, -1.92, -0.96, 0.95, -1.7, 832]], "why": "shard at the pillar" },
    { "part": "Body_Trim4", "mode": "split", "boxes": [[-2.37, 0.89, -2.58, -2.21, 1.2, -2.31, 184]], "look": "alu", "why": "speaker mesh is silver" } ],
  "pictures": [
    { "part": "Body_Lamp", "png": "bentz_gls_lamp.png", "kind": "colour", "why": "maker's mark painted out" } ],
  "left": [ "wheel arches are straight facets: needs a new mesh" ] }
```
- **Every row has a `why`.** One part gets one look; one name that several parts carry needs `at` (its middle) or `"all": true`.
- **look**: inside `suede leather hard carpet metal carbon piano rubber`; smooth `gloss` (give a colour) `gloss_black satin_black chrome alu`; `paint` = body paint, changes with the player's colour; `glass lens_clear lens_red lens_orange` = window and lamp glass; `keep` (or no look) = the part keeps its picture. Without `colour` a look has its usual one. A full look takes the picture away; `tint` (can only darken) and `rough` (`soft mid hard` or 0 to 1) go with `keep`. Also `hide`, `transparency`.
- **cuts**: `boxes` = [x0, y0, z0, x1, y1, z1, faces]. A loose piece counts when all of it is in the box; `"single": true` takes single faces. `drop` = away, `split` = a part of its own with a look, colour or `move` [x, y, z] (with `keep` also `rough`). `"about": true` allows 30% more or fewer faces. `"smooth"` = new shading for the faces in the box (smears in glossy paint: `python tools/cars/shading.py <id>` finds them; `"angle"` = how sharp an edge stays sharp, usually 40), takes nothing away. A face goes to the first box that has it, so the order of rows counts. One wrong box and the whole row is left alone. A `why` that begins with `ROOF:` makes the piece the roof for the paint shop.
- **pictures**: png in `imports/sync/carfix/`, `kind` colour, normal, roughness or metalness. The lead uploads it and writes its id into `ids.json` ({"name.png": "id"}). No maker's name, no QR or bar code, no web address in it.
- Paint and glass are refused unless the row says `"paint": true` or `"glass": true`.
- **left**: what can't be repaired this way.

## Traps
- A name can be there three times (body and both doors): the row is refused without `at` or `all`.
- `check` says when a part got another mesh after the list was made (15 cars, `changed` in `sources.json`): Studio may count other faces there.
- The preview has no wheels and no reflections, draws lamp glass dark and gives a flat estimate for some pictures. Judge shape and colour, not shine.
- A plain dark red part at the back is taken for a tail lamp by the game. Never use badge, logo, emblem or lettering in a name: the game removes such parts.
- A cut part and its pieces: the pieces keep the look of their own row, not the look of the part.
- New `paint`: the lead also changes the car's colour in `shared/Cars.lua`.

## For the lead (Studio, Edit)
1. `python tools/cars/carfix_test.py` (all pass), then `python tools/cars/carfix.py pack [ids]` -> `build/CarFixData.luau`.
2. Put `CarFix27.luau` and the data in as two ModuleScripts: `CF = require(tool)`, `CF.load(require(data))`.
3. `CF.check()`, wait, `CF.say()`: counts only, changes nothing. Then `CF.run({"bentz_gls"})`, `CF.say()`, look at it, then `CF.run()`.
4. `CF.undo({ids})` puts every old value back. Did CutMoves cut the car after this tool? Undo CutMoves first.
A second run only does rows that are not in yet; a row that was changed after a run needs `undo` first.

**Not everything the preview shows is in the game (28 Dec):** thin grey slits in the paint = faces that look inwards; the game draws paint from both sides, so they are closed (`python tools/cars/turned.py`). Bigger holes on parts marked "pieced" or "from ..." can be our copy only. What a part's settings really are: `python tools/rbxl_read.py <rescue file> MeshPart <Property> <car>`. Before packing: `python tools/cars/carfix_rows.py <ids>` must say ALL ROWS FIT.

**Exact sizes (28 Dec):** the lists in `build/repair/parts` are rounded to 0.01 stud, too coarse for tight boxes. `python tools/cars/exact_boxes.py [file.rbxl]` reads the exact ones out of a saved place file; `carfix_geo.load` lays every copy on them, as Studio does. Run it again when a newer place file is there. A source file whose parts fit front to back and back to front now follows the car's clearest file (eleven parts on nine cars stood the wrong way round).
