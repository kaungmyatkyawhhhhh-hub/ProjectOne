# Wheel maker v3: how to add a real wheel

One design = one file in `tools/wheels/designs/`. Write only your own files. The finished example is `designs/bnw791.py` (BMW 330i): copy it.
Run everything from `Games/CityLegends`. Never touch Studio, v2 or another helper's file.

## The steps (about 15 minutes a design)
1. **Data.** `build/tour/wheels_*.json`: design, spokes, colours, bolts (0 or 1 = centre lock), rim / tyre, photo link. More words: `City Legends/Cars against the real ones/*.md`.
2. **Photo.** Open the photo's page in your own browser tab (`tabs_create`, close it at the end), go to the full picture (`document.querySelector('.fullMedia a').href` on Wikimedia), enlarge it until the wheel fills the 1024 x 768 screen, take a `computer` screenshot. The answer names the saved .jpg: copy that file to `build/wheels3/ref/`. No downloads. Wheel sharp, whole, and at least 500 px high; a second photo from another side is worth it.
3. **Count** the spokes yourself on the screenshot: count the arms where they touch the rim, then how many times the pattern repeats.
4. **Straighten it.** This measures the wheel for you:
   ```
   python tools/wheels/photo_face.py build/wheels3/ref/<shot>.jpg build/wheels3/ref/<Name> --rim "x,y x,y ..." --cap x,y --near right --n 5
   ```
   `--rim`: 10 to 15 points where metal meets rubber, all round. `--cap`: the middle of the cap. `--near`: the side of the picture where the tread shows (left, right, none). `--n`: repeats round the wheel.
   Look at `photo_front.jpg`: left the straightened photo, right all repeats laid over each other, both with a grid (rings every 0.1 of the radius, rays every 15 degrees). **Good = every repeat looks the same.** If not: better rim points first, then drop `--n`, or give the depth yourself (`--bowl "0.12:0.12,0.6:0.02,1:0"`).
   It prints `depth along the radius 0.12:0.121,0.35:0.058 ...`: put those numbers in `w.bowl([...])`.
5. **Draw** the design file. Read the points off the grid as (u, s), see below.
6. **Look:** `python tools/wheels/build_wheels.py <Name> --quick` (15 to 30 s, no lock). Open `build/wheels3/<Name>/<Name>_sheet.jpg`: the real wheel, ours from the same camera, and both on top of each other. The edges must lie on each other in the third column.
7. Write the differences in order of size, repair, at most three rounds.
8. **Build:** `python tools/wheels/build_wheels.py <Name> [<Name> ...]` (waits for `build/swarm/heavy.lock`, then about 50 s a design; run it in the background, never under a time limit that could kill it while it holds the lock). It ends with the triangles and the 3D gate. Budget: face 6,000, whole wheel without tyre 10,000. Since 28 Dec `face_object` gives every direction of light its own corner (`split_by_normal`): before, Blender mixed them where a crease ends and spokes glinted (Enf744: 163 corners over 15 degrees off, now 0, same triangles). A private copy of the maker needs both functions too.

## The design file
`INFO`: `name` (letters and digits only, the file is the same in small letters), `cars`, `repeats`, `spokes`, `bolts`, `machined`, `lip`, `turn` (angle of the first repeat's middle line, read it on the grid, so ours stands like the photo), `tyre_front` / `tyre_rear` = (width m, diameter m, rim / tyre), `deep` (how much deeper the rear bowl is, 0 to 0.1), `paint` and `bright` = ((r, g, b), metal, roughness), `cap_rgb`, `bolt_rgb`, `barrel_rgb`, `caliper_rgb`, `photo` (folder in `ref/`), optional `valve` (angle), `tol` (0.0016; bigger = fewer triangles).
`build(w)`: draws it.

**Numbers.** Lengths are rim radii: 1 = the metal rim's outer edge, 0.1 = 2.5 cm. A point is (u, s): u = out along the repeat's middle line, s = sideways, plus = counter-clockwise. Draw one repeat, the kit makes the others.

**Shapes** (flat, seen from the front)
| Call | Gives |
|---|---|
| `w.bar([(u, s, width), ...], curve=, mirror=, soft=)` | a spoke along the points. `curve=True` = a soft line (S-curves, bent spokes), else straight with kinks; `mirror=True` = also its mirror image |
| `w.area([(u, s), ...], round=0.02, mirror=)` | any traced outline: a spoke with uneven edges, a window, a pocket |
| `w.pair(s0, s1, w0, w1, r0=, r1=, kink=(u, s, width))` | twin or V pair: arms start s0 and end s1 off the middle |
| `w.fork(rf, half, w0, wf, w1, bend=)` | Y: stem to radius rf, arms end `half` degrees either side at the rim. `half = 180 / repeats`: they meet the neighbour's arm; less: they stay apart |
| `w.loop(r0, s0, s1, w0, w1)` | U spoke round a bolt, opening to s1 at the rim |
| `w.blade(lean, w0, w1, bow=)` | directional: the rim end lies `lean` degrees ahead of the foot |
| `w.slot(r0, r1, w0, w1, s=)` | long narrow opening (cut it out, or `sink` it) |
| `w.hole(u, s, r, r2=)`, `disc(r)`, `ring(r0, r1)` | round or oval hole, hub plate, rim band |

Every `w.` shape also takes `n=` and `turn=` (another number of repeats, another start angle: bolt seats lie at `w.turn + 180 / n`).
**Put together:** `a.join(b, soft=0.04)` with a rounded corner that size, `a.cut(b, soft=0.004)`, `a | b`, `a - b`, `a & b`, `a.grow(0.01)` fatter, `a.outline(0.012)` only a band along its edge (diamond-cut edges).
Recipes: disc with holes = `disc(0.93).cut(w.hole(0.62, 0, 0.17), 0.01).join(ring(0.95, 1), 0.05)`. Thin mesh = a fork joined with a second fork further out, `turn=w.turn + 180 / n`. Pocket at the rim = `sink(w.area([...]), 0.04)` in `relief`.

**Make metal of it**
`w.bowl([(radius, depth), ...])` first. Then `w.layer(shape, ...)`, front pieces first (a later one is cut away under the earlier):
- `level`: how far it lies behind the bowl (a dark hub plate 0.08, thin spokes behind the main ones 0.05)
- `edge`: width of the rounded edge, 0.006 crisp to 0.03 soft. Keep it under a third of the thinnest spoke.
- `top` + `flank` + `curve`: only `top` (a smaller shape) is level, from its edge the metal falls by `flank` (1 straight, 2 hollow, 0.5 round)
- `wall`: how deep the sides go (0.16; or `lambda r: ...`), `draft`: how much they lean out (0.1 to 0.3)
- `relief=[sink(shape, depth, edge), lift(shape, height, edge)]`: grooves, pockets, bolt seats, spines. `soft=True` = no hard lines
`w.machined(shape)`: where bright cut metal shows, usually the same shape as `top` (needs `machined=True`).
`w.bolts(r=0.218, n=5, turn=, level=, size=, style="hex"|"round"|"none")` or `w.centre_lock(r=0.2, teeth=10, style="ribbed"|"hex")`.
`w.cap(r=0.13, height=, dome=, lobes=5, lobe=0.12)`: r 0.30 with `style="none"` bolts = a cover that hides them. Caps are always blank.

**The rim's edge.** Always join a `ring(0.957, 1.0)`: the face runs to the edge, there is no separate silver lip. Lip "none": leave it painted. "thin" or "polished": `w.machined(ring(0.965, 0.99))` (with `machined=True`), for a stepped lip a wider ring and a `sink`.

## What comes out
`build/wheels3/<Name>/`: looks, `<Name>_sheet.jpg`, `<Name>_look.glb` (with pictures, for the gate). `imports/sync/wheels3/` gets the files for the game:
| File | Belongs to |
|---|---|
| `<Name>.glb` | `R2_<Name>_Face, _Nuts, _Cap, _Blur` and the same with `D` (deeper, wide rear wheels). The gate's "no baked shadows" on this file is expected: its pictures travel separately |
| `ao_<Name>_face.png` 1024 | colour of Face, FaceD, Cap and CapD. Machined: real colours, tint white. Painted: only the shade, tint = `face.tint` |
| `mtl_<Name>_face.png` 512 | metalness of the same four pieces, machined designs only |
| `ao_<Name>_barrel.png` 256 | `R2_Barrel3` behind this design, tint = `barrel_rgb` |
| `blur_<Name>.png` 256 | Blur and BlurD (alpha), out to the rim's edge, because the game hides the face at speed. Tint like the face |
| `<Name>.json` | every tint, metal, roughness, triangle count |
| `wheels3_shared.glb` | `R2_Barrel3`, `R2_Tyre78`, `80`, `82` (`--tyres`) |
| `tyre3_<sport, cup, touring>_col / nrm / rgh.png` | those three tyres only (v2's tyres keep v2's pictures) |

Front and rear share one picture on purpose: half the memory on a phone.

**Before any upload** every picture goes through `python tools/upload_check.py <files>`; `next_wheels.py` does it by itself (through `pics_glb.py`) and packs nothing when one says FAIL. LOOK = open the picture, then `--ok "<reason>"`.

## What the Studio side must do (RimSwap2 knows only v2)
1. `buildKit`: also take `R2_Barrel3` (role Barrel) and `R2_Tyre78 / 80 / 82` (role Tyre, `TyreK`) from the loaded model; in `extra` mode it skips tyres now.
2. IDs: `ao_<Name>_faceD`, `ao_<Name>_barrelD` and `blur_<Name>D` = the same picture as without the D.
3. Face **and Cap**: ColorMap `ao_<Name>_face`; machined: MetalnessMap `mtl_<Name>_face`, Color white; painted: metal value and Color from the .json. The Cap of a painted wheel takes `cap.rgb`.
4. **No `_RimLip`** on a v3 wheel (delete it): the face has its own edge, v2's ring would lie in the same place and flicker.
5. `_RimBarrel` = `R2_Barrel3` with `ao_<Name>_barrel`, Color `barrel_rgb`. v2's barrel pokes through a v3 face.
6. `_RimNuts` Color = `bolt_rgb`.
7. New ratio: tyre `R2_Tyre78 / 80 / 82` with the `tyre3_<kind>` pictures, and **every** rim piece (disc, caliper, shield too) resized to tyre diameter x ratio. `restyle` keeps the old size, so use `apply` or add the resize.

## Good to know
- The game squeezes the rim's width by the tyre's real size, so give the real tyre sizes: depths then come out right.
- "BOX WRONG" = something sticks out of the rim's frame: a depth below 0 or a cap that is too high.
- No logos, maker names or real letters, anywhere.
- Judge at the sheet's size and once small (a wheel is about 150 px high on a phone).
