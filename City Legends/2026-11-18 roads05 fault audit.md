# roads05 road checks J21-J37 and fault audit (18 Nov 2026)

J21 ... J37 are build passes of the roads05 builder, not separate junctions. Each was checked on the same 16-17 Studio test spots in the main Studio "City Legends". **The owner's target is 0 on every count at all 17 spots. Not there yet.**

## Current state (J37, the last pass)
- **Totals (box_hole / kerb_gap / road_step / pave_step / buried / pave_gap): 14 / 84 / 36 / 77 / 0 / 94.** arrow_missing 10.
- Builder: `ClaudeTools.YangonRoads` 179,431 chars, checksum 1843759058; `ClaudeTools.YangonRoadsChecks` 27,754 chars, 1841289662 (both = repo). `ClaudeTools.Roads` = 1407280218 (last recorded in the audit and J33-J35). Data = J35: roads.json md5 c34a1111, paint b6c2ba15.
- Test pack asset 133014134133489 (before J37: runner 542610530, YangonRoads 661359068). Saved as version 1384 (was 1377). Terrain never written; scratch removed; lock released.

| spot (J37) | bh / kg / rs / ps / bu / pg |
|---|---|
| bahan_ring | 1 / 11 / 0 / 6 / 0 / 10 |
| deck_run | 1 / 6 / 2 / 11 / 0 / 9 |
| double_junction | 1 / 11 / 0 / 0 / 0 / 16 |
| downtown_straight | 0 |
| hanthawaddy | 2 / 5 / 0 / 0 / 0 / 1 |
| hledan_flyover | 3 / 2 / 0 / 1 / 0 / 1 |
| kunchan_gyophyu | 0 / 12 / 3 / 16 / 0 / 11 |
| lane_taper | 0 |
| long_median | 0 / 0 / 0 / 0 / 0 / 3 |
| pazundaung_y | 1 / 2 / 0 / 0 / 0 / 3 |
| pyay_univ | 1 / 6 / 9 / 13 / 0 / 7 |
| roundabout4 | 0 / 5 / 1 / 8 / 0 / 14 |
| slip_triangle | 0 / 4 / 3 / 11 / 0 / 4 |
| sule_north | 0 / 0 / 0 / 0 / 0 / 2 |
| sule_shangrila | 1 / 1 / 2 / 0 / 0 / 6 |
| univ_kabaraye | 3 / 19 / 16 / 9 / 0 / 4 |
| ycentral | 0 / 0 / 0 / 2 / 0 / 3 |

## Open to-dos (after J37)
- **kerb_gap 84:** road next to nothing (open road edge, e.g. Bahan Road (35388, 38010-38024), no kerb or pavement for 7+ studs); deck foot vs pavement (East Horse Race Course Road #3 x the Bridge Flyover, 0.13 apart, under the 0.15 seal threshold); deck wall base slots; Hanthawaddy ring cracks; tiny island road strips (Bahan Road (35386, 37828): kerb, 0.5 asphalt, pavement, kerb).
- **Lane #3308 strip** (1-stud pavement strip between Lane #3308 and Banyar Dala Road #3 under the deck): kerbed both sides, but its south nose is a jumble of small kerbs at different heights. "The strip itself is the fault (two roads 1 stud apart), not a kerb rule."
- **pave_step 77, road_step 36, pave_gap 94, box_hole 14, arrow_missing 10** (order and ideas in the handover).
- **road_step:** pyay_univ Hledan #3 / Pyay #9 joint (0.2), Lane #588; univ_kabaraye Lane #1256 / #1257; slip_triangle and univ deck feet. Hledan Road #3 runs through under Insein / Pyay with its slab within 0.05 of theirs; it needs a "covered" test against the bigger road's built faces or end lines.
- **arrow_missing:** the new one is Banyar Dala Road #3 at (39994, 32900) (stop line moved 15 south with the J35 Bridge cut). QA splits one dash line into 2 on the curve. Next idea: cluster dashes by lane line (a chain of dashes, not one t per dash). Projecting along road heading or dash axis was tried (16 and 17) and reverted.
- **pave_gap fill rule** ("ground narrower than X between two pavements gets paved") is a design decision for QA rule and builder together; data has one walk width per road side, so it must be a builder fill.
- **Corner height:** univ_kabaraye three-pavement island (34396-34402, 28831-28837) needs one height function per spot.
- Road #18's square end; NE Kan Yeiktha island 2-7 stud open strip ((35427, 38115) to (35421, 38140)); Pazundaung Y west corner (40973-40982, 43395-43398) and east nose (41038-41042, 43411-43416); univ_kabaraye Lane #1256 merge-nose notch (34433-34436, 28990); Sule Pagoda Road curve cracks (44927, 44912, 44895-44899); U Wisara #5; Gyophyu Flyover (kunchan); Maha Bandula #2 / Lane #3357 island.
- Six dropped corners had no rounded kerb noses (J23); only partly handled by later fixes.
- Deck_run corner chips between Lane #4610 x Lane #4611 etc. and overlaps at Kun Chan gore (36351-36378) and deck_run (34535-34552, 42645) must butt together (J27).

## The check and the audit (kerb_gap is real)
**What counts:** box_hole = no surface with asphalt on 3+ sides; kerb_gap = asphalt next to pavement or nothing with no kerb; road_step / pave_step = neighbours more than 0.2 apart; buried = kerb top under 0.3 over the asphalt; pave_gap = 1 to 4 cells of nothing with pavement on both sides (added for J29). 0.5-stud ray grid, 20 studs at the test box edge skipped.

**Tools:** `T.qa` / `T.runAll` in `tools/yangon/city/Roads05StudioTest.luau` (deterministic, QA-owned); `tools/yangon/city/roads05_census.py faults.json` (puts each fault in a pattern from `roads.json`); runner `roads05_studiotest.py`. Studio limit: a script's Source cannot be over 200,000 characters (old `qaBuilt` removed in J30; checks split into `YangonRoadsChecks.luau` in J35).

**Determinism (census):** ray grid set 0.0173 / 0.0311 studs off half-stud lines, fixed re-casts, top chosen by a full sort key (Kerb < Pavement < Road, then highest, road name, part position) over up-facing parts within 0.011, fixed scan order. 3 full runs on the J28 pack gave identical counts, fault cells and part hashes (commit 0e7f37d2). Run spots in the same (alphabetical) order.

**False positives removed, do not chase:**
- Rays on a WedgePart's slanted or side face only (J21, J23): an edge, not a fault.
- Cells at the test box edge; a road clipped by the box (`clipped()`: Road next to nothing within margin + half + walk + 2, road runs out of the box); a deck's cut end; OSM dead ends.
- Deck top next to the road below (Road / Road more than 3 apart with one cell on a deck = two levels).
- Pinholes: cracks under 0.005 studs; misses re-cast at 8 offsets up to 0.05 (`MISS_RING`).
- pave_gap at a block interior's apex: open ground connected within 6 studs of more than 150 cells is not a gap (took J30 188 -> 105).
- **Slanted thin kerb stepped over by the grid** (audit): `kerbBetween(x, z, alongX)` casts 4 rays at 0.1 / 0.2 / 0.3 / 0.4; any kerb top = no gap. Removed 16 cells: J35 kerb_gap 177 -> 161 (commit 11683873). Note: it may hide kerb breaks of 0.1-0.2 studs (keg39).

**Fault audit (J35 build, pack rev 205, saved version 1367).** Question: kerb_gap stayed at 177; is the check counting things that look right? Answer: almost never. Stratified sample of 46 kerb_gap cells: 45 real, 1 false (the class above). keg29 and keg39 were first judged real but belong to the false class. All 17 pave_step and 20 pave_gap samples real.

| kerb_gap class (share of sample) | n | examples / builder root |
|---|---|---|
| Kerb stops short, pavement reaches asphalt (22%) | 10 | keg12 (39984, 32937) Lane #3308 x Banyar Dala #3; keg25 (40980, 43396) Lower Pazundaung; keg34 (35942, 44893) Sule Pagoda Rd x Lane #3186. buildCorners, island noses, buildMouth |
| Pavement on the road side of its kerb (17%) | 8 | keg13 (39985, 32918); keg31 (35801, 45076) Maha Bandula #2 / Lane #3357; keg37 (43592, 29315) Lane #17. buildIslands, buildCorners |
| Open slot between road edge and kerb / pavement (15%) | 7 | keg2/3 Bahan Rd (35388, 38008-38016); keg45 (34546, 29103) Kabar Aye #5. sideZone cut, ring arms |
| Crack or slit (13%) | 6 | Hanthawaddy ring (28150, 32251), Kan Yeiktha #2 (35408, 38189), gore nose breaks |
| Road edge open to nothing (9%) | 4 | U Wisara Rd #5 (34238, 42572), Kun Chan Rd #4 (36389, 42525), Kabar Aye #5 / #6 side lanes |
| Pavement poking through asphalt (9%) | 4 | U Wisara Ein Yar #2 under #3, Maha Bandula #2 / Lane #3357, Lane #18 |
| Deck foot vs pavement (7%) | 3 | East Horse Race Course Rd (Bridge) foot vs EHRC Rd #3; Gyophyu Rd Flyover foot vs Kun Chan Rd #4 |
| Slot at a deck wall's base | 3 | reads right from the road, open from above |
| FALSE: slanted thin kerb | 1 | keg6, fixed |

- pave_step (all real): two roads' pavements back to back 0.2-0.7 apart (7), steps within one road's pavement 0.2-0.23 (5), across a slot (2), sunken or broken island / nose piece (3, e.g. Lane #3414 steep piece, Lane #16 nose). 0.2-0.23 steps show as a lip in close-ups, so they stay counted.
- pave_gap (all real): 1-4 stud ground strips (8; "an owner-look call", terrain shows through in game), cracks at noses (5), single-cell holes (3, visible slivers), V-notches (3), beside a deck wall (1).
- Evidence on disk only (build/ is gitignored): `build/city_1to1/roads05_studiotest/J35_audit_kerb_gap_maps.txt`, `J35_audit_pave_maps.txt`, `J35_qa_faults.json`, `J35_qa_faults_audit.json`, `J28_qa_faults.json`, `J30_qa_faults.json`.

## Root causes by pattern (census, J28 build; J30 count)
| pattern | J28 | J30 | root cause |
|---|---|---|---|
| junction corner zone | 111 | 108 | `YangonRoads.buildCorners` dropped corners, corner chords + `Roads.luau` sideZone cut |
| mouth end | 94 | 70 | `buildMouth` + `roads05_fix.py` mouth run-on |
| roundabout ring / arm mouth | 80 | 71 | `buildRoundabout` arm kerbs + `buildIslands` gore noses |
| deck foot | 66 | 37 | mostly the test (deck built only if its middle was in the box; `DECK_TOUCH` fixed it) + side lanes |
| along one road | 33 | 28 | `Roads.luau` sideZone cut |
| two roads side by side | 33 | 28 | pavement height is per road; `opts.paveY` only at zone edges |
| continuation joint | 28 | 28 | `mendCutEnds` + `butt_match` |
| island strip on a road's own pavement | 17 | 17 | `buildIslands` |
| near test box | 14 | 10 | verge lines running into the margin |
| total faults / pave_gap | 476 / 233 | 397 / 105 | |

## Lessons
- Tried and undone, tied to open to-dos (do not repeat):
  - J29: leaving out a smaller road's strips under a bigger road made holes (pyay_univ kerb_gap 21 -> 42, reverted).
  - J34: ring mouths skipping the scrub took roundabout4 kerb_gap 25 -> 30.
  - J36: a stray patch at the lowest asphalt took univ_kabaraye road_step 16 -> 17 (reverted).
- J28: 5,781 same-plane cells were left at the pyay_univ Insein join, "the next thing to fix here".
- Ray-map and close-up first, then fix (J31 moved almost nothing without it; J32 onward worked).
- Keep a change only if the totals drop; revert otherwise.
- One closing pass (`kerbSeal`) beat one fix per builder: kerb_gap 161 -> 84.
- Builder state leak: the road module copy held state, so a spot depended on the one built before. Fixed J30: a fresh Roads copy per cell (proof: roundabout4 hash 290473333 both ways).
- Studio test copy of YangonRoads has terrain writes switched off; data changes must be in the packed data, not injected after load (J33 reported 17 / 193 / 37 / 77 / 11 / 107; real data gave 18 / 191 / 37 / 77 / 11 / 104).

## History by pass
Totals are bh / kg / rs / ps / bu (/ pave_gap). Counting rules changed between passes, so compare only within a rule set.

| pass | pack / checksums / saved version | totals | what changed, what was found |
|---|---|---|---|
| J21 | rev 175; v1208 | 234 / 937 / 168 / 211 / 15 | first full 16-spot check; QA skips wedge side faces, box edge, deck ends. Kun Chan x Gyophyu fixes (road_step 50 -> 13); dark slab-joint seam there |
| J22 | J22 data | 77 / 639 / 148 / 308 / 14 | `sideHalf` (Roundabout 4: Sule Pagoda Rd 64 / 33 wide); island outlines in 4-stud sides; other carriageways limit a walk (Lane #7793); `mouth_level` data (1,043 road ends) |
| J23 | v1229 | 66 / 446 / 107 / 143 / 5 | pave_step rise was the QA; cut deck samples no longer count as road; square road ends; T clip 1 stud; island kerbs; `mouth_level` blends; end kerbs. seam_step and pave_step 3 -> 0 |
| J24 | commit `e1410681`; v1237 | unchanged from J23 | deck_run pave_step 23 traced to `buildCorners` back-corner chip (Lane #4610 x Yawmingyi (York) St, r 15.9); all tries made it worse, reverted |
| J26 (J25 was paint only) | 1585396069 / 1519410308 (YangonRoads / Roads); v1249 | 67 / 394 / 107 / 110 / 5 | corner pavement takes the straight pavements' height (`paveY`); smaller road keeps its gore kerb; Gyophyu flyover crossing arm stops at the deck foot. Traced 3 lanes_unmarked |
| J27 | Roads 915171076; v1263 | 63 / 385 / 58 / 102 / 7 | edge pins reach the bigger road's full width (`otherNear` / `bigSurface`); lanes_unmarked 3 -> 0 |
| J28 | rev 200; Roads 1407280218, YangonRoads 1416678337; v1291 (census) | 57 / 364 / 40 / 101 / 7 (census rules: 26 / 308 / 36 / 99 / 7 / 233; before FP removal 49 / 355 / 40 / 96 / 7) | Insein Road start pins inner points 0.06 under the bigger road; `deck_feet` step (3,776 samples); fixed overlap order in the check |
| J29 | rev 201; YangonRoads 2108652449 | 20 / 256 / 36 / 76 / 10 / 231 | `DECK_TOUCH`; side lanes leave room for their walk; `deck_foot_ends` cuts 6 roads (#3309, #5381, #4086, #6984, #7680, #452); island kerbs on every open stretch |
| J30 | YangonRoads 2122460250; v1304, QA refresh v1311 | 20 / 253 / 37 / 76 / 11 / 188 (QA rule 105) | pavements stop at the other road's BUILT edge (`onBuilt`); corner zone inner edge exact; state leak fixed; ring mouths use own ring; roads.json 95dfb789 / paint.json 84b94130 |
| J31 | rev 202; YangonRoads 1234869083; v1319 | 19 / 253 / 37 / 77 / 11 / 105 | `sideZone` keeps a smaller road's kerb where the bigger road's is cut; found gore-nose pavements past their kerb |
| J32 | YangonRoads 1688280175; v1327 | 19 / 214 / 37 / 77 / 11 / 105 | corner taper clipped on other roads (`onOther`); no chip on corners sharper than 60 degrees |
| J33 | YangonRoads 419443297 | 17 / 193 / 37 / 77 / 11 / 107 (real data 18 / 191 / 37 / 77 / 11 / 104) | `built_quads` islands (bahan Kan Yeiktha split, 722 + 1,332 studs^2); Pazundaung Y gore is asphalt (`contsOf`); `butt_match` median check near the morph only |
| J34 | rev 203 baseline, rev 204 (roads ca2aa236, paint 1d4e6c10); YangonRoads 1649579739; v1347 | 18 / 177 / 37 / 77 / 11 / 97 | ring corner zone stops at arm centre line (`armNear`); `scrub` ignores data past a mouth; `edge_ends`, `osm_joins` after `fork_trim`; mouth_short 4 -> 2 |
| J35 | rev 205; YangonRoads 348673078 + Checks 1180005105; v1358 | 16 / 177 / 36 / 77 / 9 / 95 | code split; EHRC (Bridge) cut back 5 samples off Road #18; no chaining through turns sharper than 100 degrees near another road end (Lane #544 / #2914), mouth_short 2 -> 0 |
| J36 | rev 206; YangonRoads 661359068; v1377 | 16 / 161 / 36 / 77 / 0 / 95 | `scrub` raises kerbs under a deck foot and flush with their own road (buried 9 -> 0); stray patch never rises |
| J37 | checksums above; v1384 | 14 / 84 / 36 / 77 / 0 / 94 | new `YangonRoads.kerbSeal()` after `scrub` in `stepCell` and `step5`: kerbs stop-short runs, pavement overhang and open slots; new kerb top 0.1 over pavement, never under CURB_UP + 0.1 over asphalt (v1 without that: buried 3) |

**OSM facts behind the Bridge / Road #18 call (J34):** East Horse Race Course Road (Bridge) is a one-way bridge (layer 1) starting on the Banyar Dala bridge (our Bo Min Gaung Street deck at height 60.6); Road #18 is the real ground road (OSM 478882258 / 617123000, one-way south). A ramp from 60.6 to 29.8 in 20 samples would be 19%.

**Pazundaung Y corner (J35, tried and reverted):** lost in `findCorners` ("edge never meets the other kerb", line ~1388; the J34 note was wrong). Extending the window along the continuation took pazundaung_y kerb_gap 3 -> 29.

## Screenshots (in City Legends, `2026-11-18 roads05 ...`)
- `J21 test - <spot> - <view>.jpg` (5 spots); `J22 test - roundabout4 - overview/driver.jpg`, `bahan_ring - overview.jpg`; `J23 test` and `J24 test - <spot> - <overview|driver>.jpg` (all 32; J24 drivers at bahan_ring, hanthawaddy, roundabout4 sit inside the grass mound).
- `J26 test - kunchan_gyophyu - overview/driver.jpg`, `deck_run - corner.jpg`; `J27 test - pyay_univ - lane118 mouth.jpg`, `slip_triangle - lay daungkan crossing.jpg`, `bahan_ring - lane3790 edge.jpg`, `kunchan_gyophyu - gore kerb grazing.jpg`, `deck_run - corner pavement grazing.jpg`; `J28 test - kunchan_gyophyu - gyophyu ramp foot west.jpg`, `pyay_univ - insein road start.jpg`; `J29 test - double_junction - deck foot.jpg`; `J30 test - roundabout4 - Lane 3186 x Sule pavement slot closed.jpg`.
- `J32 - double_junction - gore nose kerbed (Lane 7108 x 5482).jpg`, `J32 - slip_triangle - Lane 17 gore after chip rule.jpg`; `J33 - bahan_ring - Kan Yeiktha islands split and kerbed.jpg`, `J33 - pazundaung_y - Y gore filled.jpg`; `J34 - roundabout4 - Lane 3357 ring corner kerb closed.jpg`; `J35 - double_junction - Bridge starts off Road 18.jpg`; `J36 - double_junction - Bridge flyover foot, side-lane kerb stands over the ramp.jpg`; `J37 - double_junction - Lane 3308 strip kerbed by the seal, nose still messy.jpg`.
- Census close-ups: `census - J30 bahan_ring - FALSE POSITIVE pave_gap block interior apex.jpg`, `census - J30 double_junction - real pave_gap slot between two pavements.jpg`, `census - double_junction - link mouth slot.jpg`, `census - bahan_ring - gore nose no kerb.jpg`, `census - double_junction - deck foot open edge.jpg`, `census - double_junction - back to back pavement step.jpg`, `census - bahan_ring - island pavement slot.jpg`, `census - slip_triangle - FALSE POSITIVE road clipped by test box.jpg`, `census - hledan_flyover - FALSE POSITIVE deck clipped by test box.jpg`.
- Audit: `fault audit - FALSE slanted thin kerb (top) bahan 35423 37888.jpg` (+ grazing), `REAL slot at deck wall base (grazing|top)`, `REAL pave_gap pinhole is a visible crack (top) bahan 35187 38050.jpg`.
