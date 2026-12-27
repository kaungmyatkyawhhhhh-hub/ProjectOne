# Before every upload: the picture check (27 Dec 2026, better eyes 28 Dec)

**What happened:** a number plate picture of ours had a tiny made-up code square on it: three corner squares with random dots, as small print. Roblox reads any QR-like square as an off-site link and takes the picture down, also when there is nothing in it.

**28 Dec:** the check had missed a real printed label in the engine picture of the Focus: dots of one pixel, 34 x 26 pixels in all. It now finds small labels too (dot squares, dot rows between bars, barcodes), also upside down, mirrored and on their side.

## The rule
1. No picture goes to Roblox before `upload_check.py` has seen it **and** a person has looked at it at full size.
2. **FAIL** = never upload. Redraw it: code squares, barcodes, dot fields, web addresses, @names, social sites, phone numbers.
3. **LOOK** = there is writing on it, or "maybe a tiny code". Read it, and look at that spot enlarged. Our own words are fine; then `--ok`.
4. On cars: no real maker's name or logo anywhere, also not in dials, seats, lamps and wheels. On buildings: a plain shop or venue name is fine; real logos only for CB Bank, Melia and Sedona. No adverts for real products or schools.
5. Never draw a "real looking" code, barcode or address as decoration, however small. Use plain lines or our own pattern.

## How to run it (from `Games/CityLegends`)
- `python tools/upload_check.py <files or folders> [--sheet out.png]`: png, jpg, webp and the pictures inside a .glb. Many pictures: start it with `sh tools/swarm/slot.sh`, in pieces of about five minutes.
- `python tools/upload_check.py --ok "<reason>" <file>`: I looked at it. Remembered by checksum in `tools/upload_check_ok.json`: a changed picture is asked again.
- A FAIL that is wrong: look at that spot enlarged, then the same with `--false-alarm`.
- `tools/pics_glb.py` (wheels and plates pack through it) and `tools/cabins/build.py --export` run the check by themselves and stop at a FAIL.
- Test after every change to the check: `python tools/upload_check_test.py`. It hides made-up codes, big and small, in real pictures (in memory only), tries the real label in four positions, and runs `--sheet` once.

## What it can't do
- It can't see logos without letters (a badge, a ring, a horse), and it can't read Burmese. That is what the look at full size is for.
- It reads pictures upside down and mirrored too, because car pictures are often stored that way. Very small or slanted letters can still be missed.
- A code under about 15 pixels only gives "maybe" (LOOK): tiny letters look the same. A very faint, slanted barcode on rough ground can be missed. A tiny label in one colour only (red on black, say) too.
- Nets, tartan, stone speckle, lamp nets and balcony bars sometimes give a false FAIL.
- PASS means "nothing found", not "Roblox will accept it".

## What was found
**Checked by the tool: 239 pictures** (plates, car paint, road, signs, billboards, details, gems, market, guns, textures, mall inside, people). **Not yet: 680 more**, see below. All of ours in `imports/sync` and `imports/ui_pack` were looked at by eye on overview sheets, but a code as small as the one on the plate can't be seen at that size. All car dials and the main lamp and cabin pictures were looked at enlarged.

Worst first:

| Picture | Asset | What | What to do |
|---|---|---|---|
| `plate_color3.png` (old plate) | 139559405349115 | code square | uploaded: archive it. No script uses it; the old `PlateKit` in place version 3146 still has it |
| `plate5_color3.png` | probably 114364006119420 (not confirmed) | the same square | archive it if it still exists. The clean ones are `plate5b_*` |
| `build/plate5/cmp_5j.glb`, `cmp_bgo.glb` | none | hold the same old plate picture | our own comparisons, now in `build/plate5/never_upload/` |
| `ribbon1.png`, old version | 135864269253665 | advert for a real phone brand | uploaded: replace with the redrawn one (checked by eye, clean), id in `MCInteriors2026.luau` |
| `ribbon3.png`, old version | 101245642633104 | advert for a real school | the same |
| Focus engine picture (inside the car file) | in the game | real printed parts label with a dot code, and a maker's name | swap for the repaired one (first on the Studio list) |
| `carfix/bentz_sl65bs_seat.png` | none yet | AMG logo upside down on the dial | repainted, checked again: gone. The car in the game keeps the old one until the new car goes in |

Fine: `signs1.png` and `signs2.png` (122672224223330, 75834413282515), plain shop names inside Myanmar Plaza (decided 27 Dec: they stay).

False alarms, looked at enlarged: `atlas_pants.png` (83307406615981, tartan), `granite_color.png` (100087887081795, stone speckle), `gc8_Body_TrimMisc.png` (81993956154800, a car's net), one before/after picture (a grille). `ads_tall.png` was one too (Burmese read as a phone number); that is repaired.

## Still to do
- Run the check, in short pieces, on `imports/sync/` (`jdm_skins`, `cabin`, `moves`, `atlas`, `traffic_cars`, `taxi`, `signs`, `night26`, `landmarks`, `shell_facades`, `wheels3`, `minimap_1to1`) and `imports/ui_pack/`.
- 208 plain ones (paint masks, blur discs, sky gradients) were only looked at. 130 are renders, drawings or not in the game yet: left out, they go through the check when they are uploaded.
- Not looked at: `imports/new_cars` (769 pictures of imported cars) and the pictures inside car models that are already in the game. Real makers' names are most likely there.

