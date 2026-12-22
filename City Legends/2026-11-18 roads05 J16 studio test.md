# roads05 junction tests J7-J16 (17-18 Nov 2026)

Studio tests of the roads05 P1-P12 network (batch 0.5 builder `YangonRoads.stepCell` plus the paint plan), before the network was built into the game: the owner approves the plan first. Full state and next steps: `Games/CityLegends/build/city_1to1/roads05_HANDOVER.md`. Later passes J21-J37 (counted checks): [[2026-11-18 roads05 fault audit]].

## State after J16 (the last test here)
Main place "City Legends" (121430381830562), 16 spots, 0 MOUTH FAILED at every spot: 11 pass, 3 pass with notes (Pyay x Univ, Pazundaung Y, Hanthawaddy), 2 fail on new faults (Bahan, Kun Chan), plus 2 fails already known or caused by the test (double junction's scraps are real; Sule Shangri-La is not built yet).

| junction / spot | J7 | J10 | J11 | J12 | J16 (final, faults) |
|---|---|---|---|---|---|
| University Ave x Kabar Aye | PASS | PASS | PASS (thin sliver by deck) | NOT clean: 1-stud hole between a slip's kerb and west island; 4 slip lanes end 6-7 studs beside the flyover's side roads (OSM joins them; need a merge taper) | PASS: full ground junction under the deck |
| Hanthawaddy Roundabout | small kerb points at ring arms | PASS | PASS | PASS | PASS with note: gap in the SE arm median (check against OSM) |
| Pyay Rd x University Ave | hole fixed; small pavement breaks | slip gap and island holes gone; double kerb at NW corner, dark streak, kerb speck | double kerbs, streak, speck gone; tiny gap by deck wall, kerb step | PASS with notes (the "gap" is the open gore grass fills in game; 1-stud notch) | PASS with notes: open gore by deck wall, thin seam lines, a zebra runs into the gore under the deck |
| Sule Roundabout | loose ring kerbs fixed; tiny points | FAIL: broken kerbs on west links | better: 32nd Street kerb back; seam line, two dark wedges | PASS: seam and wedges gone | PASS (thin seam line) |
| Waizayandar x Lay Daungkan slips | gaps fixed; islands unpaved | FAIL: marks in 3 islands, pavement breaks | PASS | PASS | PASS (best paint shot) |
| Bahan Rd at Roundabout 1 | FAIL: sawtooth kerbs on the slip | FAIL: island tip notched | better; kerb notch at Kan Yeiktha merge | PASS | **FAIL (regression):** 2 holes where the slip meets the ring, two kerbs side by side, sawtooth nose |
| Bogyoke x Pazundaung Y | small gore with no slab | PASS | PASS | PASS (tiny back-edge notch) | PASS with notes: sparse paint |
| Yangon Central (deck fork) | | | | | PASS (crease where Sule deck meets the branch decks; two separate decks over the railway) |
| Kun Chan x Gyophyu | | | | | **FAIL:** 2-3 red/white kerb stubs on the road; seam lines |
| Double junction (East Horse Race Course x Banyar Dala) | | | | | **FAIL:** crumpled kerb scrap, loose 250-stud pavement strip, empty square (3 bridges not built, test box) |
| Sule Shangri-La corner | | | | | **FAIL (known, not built):** small square corners, no sweeping radii, island, forecourt; dark wedge at east arm |
| Downtown straight (Sule Pagoda Rd #2) | | | | | PASS (wide walk on one side; no trees in pits) |
| Baho Rd under the Hledan flyover | | | | | PASS |
| Shwedagon deck (climb, run, land) | | | | | PASS (crease and dark wedge at landing) |
| Long straight median (Waizayandar) | | | | | PASS (joint lines in the grass) |
| Lane taper (Thein Phyu 3 -> 2) | | | | | PASS |

Spot names also used: Pyay Road x University Ave, Hledan flyover over Baho Rd, Shwedagon deck run, Long straight median, Lane taper.

## Builder bugs found at J16 (for the geometry and paint agents; open as of that test)
1. Bahan Rd at Roundabout 1: holes near (35395, 37985) and (35385, 38000) where Lane #4701 / the slip meets the ring arm; regression from J13-J15 data (ring_level / osm_joins / absorb near Roundabout 1?).
2. Stray kerb pieces on the road (Kun Chan by the island nose and zebra edge; double junction SE arm). `scrub` does not catch these; kerbsim / QA `kerb_cross` should.
3. Loose ~250-stud pavement band running west from the double junction with no road beside it (Road #18 side?).
4. Deck seams: crease where Sule Pagoda Rd's deck meets the Alan Pya / Gyophyu decks (deck_butt fork); crease and dark wedge where the Shwedagon deck lands; thin seam lines across junction boxes (slab joints at slightly different heights, QA seam_step?).
5. Sule Pagoda Rd deck before the fork is 93 studs wide (half 41 / 52). Owner ref `Alan Pya bridge merged in game (wrong)`: check against the real photo.
6. Pazundaung Y paint sparse: one zebra, no stop lines or arrows on the east and south-west approaches.
7. Pyay x University: ground paint should stop at a ramp footprint or gore.
8. Paint height: 0-90 paint vertices per spot (median ~20) had no built surface within 6 studs; 293 deck-paint vertices at the double junction sat on 3 unbuilt bridges. Worth a QA rule: paint on the surface the builder actually lays.
9. Test-box artifact, not a bug: `buildDecks` builds a deck only in the cell holding its middle sample.

## How the tests are run
- Roads lifted 400 studs (at real height they flicker against the game's road meshes). No terrain writes (about 7,000 fills skipped), so grass verges show as sky. Paint is thin parts in the test; the game bakes it into meshes.
- Tools: `tools/yangon/city/roads05_studiotest.py` (data, paint triangles, cameras, pack) and `tools/yangon/city/Roads05StudioTest.luau` (install, run, paint, pick, clean). Re-run: `python roads05_studiotest.py <net> [paint.json]` -> PATCH 133014134133489 -> install, then run each spot.
- Faults judged are the owner's list (refs `City Legends/Owner ref - *`).
- J16 data: roads from J15 (12:45) and paint 6abc18b7; from the lane taper on 8e86c6b0 (13:31), copy in `build/city_1to1/roads05_studiotest/net/`. Not tested: roads.json of 13:32 and paint c6d7abe0 (next pass).
- After J16: scratch (`Roads05Test`, `YangonScraps`, 27 `Roads05_*` modules) removed; `ClaudeTools.YangonRoads` = repo (checksum 1729564226); saved 07:12:53Z; lock released.

## History of builder changes
- **J7 (17 Nov, third pass).** Before -> after: failed joins 20 -> 0, mouth_edge 27 -> 0, kerb_cross 552 (rough rule) -> 22 (builder's own), mouth_short 89 -> 46, mouth_over 50 -> 38, median_cross 3 -> 1, overlap 10 -> 0, paint_off / zebra_median / stack_paint 438 / 129 / 89 -> 0. Two joins are square ends under a flyover on purpose (Road #20 under the U Chit Maung bridge, Thamaing Station Road under Bayint Naung Bridge 2). One deck per raised stretch (Lay Daungkan had one 12 km deck); doubled carriageways merged into the bigger road; paint never off asphalt, on a median or doubled; ring corner kerbs used the wrong roundabout's centre. Earlier tests' grass terrain outside the map was removed. Overlays: `Road plan - P1 .. P12 overlay.png` and 7 `Road plan - Close-up ...`.
- **J10** (before: [[2026-11-18 roads05 J9 junction test]]; 3 of 7 pass). Corner zones no longer cross a narrow street; a street's own 1.3 m walk where it takes over (main 2.5 m cut holes); island fills fixed; ground by roundabouts cleared to the verge (Sule west arms up to 1.5 m under raw height data). QA: mouth_short 46, mouth_over 38, kerb_cross 22, median_cross 1, deck_grade 24, deck_foot 1 (unchanged through J12).
- **J11** (4 of 7). Width tests use the half on the checked side (Maha Bandula Road 24 m / 13 m); a short slip's two corners no longer claim one kerb; an island is one paved surface; "keeps its own pavement past the corner" stops at the next junction and bigger roads; Bahan island tip rounded.
- **J12** (6 of 7). A corner's own kerb is not deleted against its own road (Kan Yeiktha, wide and bending); roads round a roundabout flat to 40 studs past it (Sule's "seam" was a 0.7-stud crease); over-running round corners shortened. Tried and undone: smaller merge-curve limit (30-stud kerb gap), running dead ends to OSM joins. QA rows vs OSM (`qa_J12_osm.json`): 33 real OSM dead ends, 49 joins to fix, 2 not on an OSM end.

## Shots
J16 has 49 shots, `City Legends/2026-11-18 roads05 J16 test - <spot> - <view>.jpg` (overview, close-up, driver per spot; Shwedagon also a side shot). Best for the owner:
![[2026-11-18 roads05 J16 test - Waizayandar x Lay Daungkan - close-up.jpg]] ![[2026-11-18 roads05 J16 test - University Ave x Kabar Aye - close-up.jpg]] ![[2026-11-18 roads05 J16 test - Double junction - driver.jpg]] ![[2026-11-18 roads05 J16 test - Hledan flyover over Baho Rd - driver.jpg]] ![[2026-11-18 roads05 J16 test - Kun Chan x Gyophyu - overview.jpg]] ![[2026-11-18 roads05 J16 test - Downtown straight - driver.jpg]]

### J7
- University Ave x Kabar Aye: ![[2026-11-17 roads05 J7 test - University Ave x Kabar Aye.jpg]]
- Hanthawaddy Roundabout: ![[2026-11-17 roads05 J7 test - Hanthawaddy Roundabout.jpg]] ![[2026-11-17 roads05 J7 test - Hanthawaddy ring kerb close-up.jpg]]
- Pyay Road x University Ave: ![[2026-11-17 roads05 J7 test - Pyay Road x University Ave.jpg]]
- Sule Roundabout: ![[2026-11-17 roads05 J7 test - Sule Roundabout (Roundabout 4).jpg]]
- Waizayandar x Lay Daungkan slips: ![[2026-11-17 roads05 J7 test - Waizayandar x Lay Daungkan slips.jpg]]
- Bahan Road at Roundabout 1 (new): ![[2026-11-17 roads05 J7 test - Bahan Road at Roundabout 1.jpg]]
- Bogyoke x Pazundaung Y (new): ![[2026-11-17 roads05 J7 test - Bogyoke x Pazundaung Y.jpg]]

### J10
- University Ave x Kabar Aye: ![[2026-11-18 roads05 J10 test - University Ave x Kabar Aye.jpg]]
- Hanthawaddy Roundabout: ![[2026-11-18 roads05 J10 test - Hanthawaddy Roundabout.jpg]]
- Bogyoke x Pazundaung Y: ![[2026-11-18 roads05 J10 test - Bogyoke x Pazundaung Y.jpg]]
- Pyay Road x University Ave: ![[2026-11-18 roads05 J10 test - Pyay Road x University Ave.jpg]] ![[2026-11-18 roads05 J10 test - Pyay island close-up.jpg]] ![[2026-11-18 roads05 J10 test - Pyay west close-up.jpg]]
- Waizayandar x Lay Daungkan slips: ![[2026-11-18 roads05 J10 test - Waizayandar x Lay Daungkan slips.jpg]]
- Sule Roundabout: ![[2026-11-18 roads05 J10 test - Sule Roundabout (Roundabout 4).jpg]]
- Bahan Road at Roundabout 1: ![[2026-11-18 roads05 J10 test - Bahan Road at Roundabout 1.jpg]]

### J11
- University Ave x Kabar Aye: ![[2026-11-18 roads05 J11 test - University Ave x Kabar Aye.jpg]] ![[2026-11-18 roads05 J11 test - University Ave x Kabar Aye close-up.jpg]]
- Hanthawaddy Roundabout: ![[2026-11-18 roads05 J11 test - Hanthawaddy Roundabout.jpg]] ![[2026-11-18 roads05 J11 test - Hanthawaddy west close-up.jpg]]
- Bogyoke x Pazundaung Y: ![[2026-11-18 roads05 J11 test - Bogyoke x Pazundaung Y.jpg]] ![[2026-11-18 roads05 J11 test - Bogyoke x Pazundaung Y close-up.jpg]]
- Waizayandar x Lay Daungkan slips: ![[2026-11-18 roads05 J11 test - Waizayandar x Lay Daungkan slips.jpg]] ![[2026-11-18 roads05 J11 test - Waizayandar islands close-up.jpg]]
- Pyay Road x University Ave: ![[2026-11-18 roads05 J11 test - Pyay Road x University Ave.jpg]] ![[2026-11-18 roads05 J11 test - Pyay north-west close-up.jpg]] ![[2026-11-18 roads05 J11 test - Pyay islands close-up.jpg]]
- Bahan Road at Roundabout 1: ![[2026-11-18 roads05 J11 test - Bahan Road at Roundabout 1.jpg]] ![[2026-11-18 roads05 J11 test - Bahan slip end close-up.jpg]]
- Sule Roundabout: ![[2026-11-18 roads05 J11 test - Sule Roundabout west close-up.jpg]]

### J12
- Bahan Road at Roundabout 1: ![[2026-11-18 roads05 J12 test - Bahan Road at Roundabout 1.jpg]] ![[2026-11-18 roads05 J12 test - Bahan slip end close-up.jpg]]
- Sule Roundabout: ![[2026-11-18 roads05 J12 test - Sule Roundabout.jpg]] ![[2026-11-18 roads05 J12 test - Sule Roundabout west close-up.jpg]]
- Hanthawaddy Roundabout: ![[2026-11-18 roads05 J12 test - Hanthawaddy Roundabout.jpg]] ![[2026-11-18 roads05 J12 test - Hanthawaddy west close-up.jpg]]
- Waizayandar x Lay Daungkan slips: ![[2026-11-18 roads05 J12 test - Waizayandar x Lay Daungkan slips.jpg]] ![[2026-11-18 roads05 J12 test - Waizayandar islands close-up.jpg]]
- Bogyoke x Pazundaung Y: ![[2026-11-18 roads05 J12 test - Bogyoke x Pazundaung Y.jpg]] ![[2026-11-18 roads05 J12 test - Bogyoke x Pazundaung Y close-up.jpg]]
- Pyay Road x University Ave: ![[2026-11-18 roads05 J12 test - Pyay Road x University Ave.jpg]] ![[2026-11-18 roads05 J12 test - Pyay islands close-up.jpg]]
- University Ave x Kabar Aye: ![[2026-11-18 roads05 J12 test - University Ave x Kabar Aye.jpg]] ![[2026-11-18 roads05 J12 test - University Ave x Kabar Aye close-up.jpg]]

