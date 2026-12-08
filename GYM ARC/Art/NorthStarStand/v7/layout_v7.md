# North Star stand v7 - Gym League LAYOUT match (8 Dec 2026, worker north-star)

Owner: "whys our one not same as gym league." Founder: match GL's layout one-to-one first, then restyle (red/gold North Star at GL brightness on the edges).
Refs: `GYM ARC/Research/gymleague_limited_stand_2026-12-07/gymleague_astral_stand_a.webp`, `_b.webp`. Before: `play/v7/compare_before_a.jpg`, `compare_before_b.jpg`.

## Gaps (worst first)
1. Header: GL = no wall, one floating stack centred over the stand (2 small item icons + "+", big outlined pack name, stock 2041/3500, price). Ours = black backdrop wall, small title off to one side, lone "+", stock/price in a right column.
2. Boards: GL = big (about body height), on posts at the platform's front corners, angled toward the player, bright neon frame + gradient border. Ours = small, flat, pressed together behind the body.
3. Platform: GL = two tiers with bright neon edges all round, a neon A-frame behind the body, a raised glass front step with BUY on top + pack name on its front face, E "Buy". Ours = one dim slab, BUY pad off-centre, no step, no name.
4. VFX: GL = two big vortex portals either side of the head, a big aura. Ours = swirls hidden behind the body, subtle aura.
5. Stats: GL = front-right of the step, angled a little. Ours = far right, behind.
6. GL has no floating shards.

## Measured (vault: README v6c)
Wall face z -4.0 (stand faces -Z). Free run x 5.6..20.0 (doorway frame <= 5.4, Coach Dex desk x >= 20.25, z -9.1..-6.5). Floor 0.15. Dais (Base) 14.2 x 9.2 at (12.9, -8.9), top ~0.43. Spawn (6, -26).
Ceiling: the string-light run's bulbs ~y 11.35, wire ~11.8. The header stack must stay under ~11.25.

## Layout table (placed by code: `v7/install_v7.luau`)
| zone | object | x, z | ground y | facing | size | why here |
|---|---|---|---|---|---|---|
| stand | Base + BaseNeon (bright red) | 12.9, -8.9 | 0.15 | -Z | 14.2 x 9.2 (same) | GL lower tier, neon at full brightness |
| stand | Deck + DeckNeon (bright) | 12.9, -7.2 | base top | -Z | 7.0 x 5.2 | GL upper tier, at the back, body on it |
| stand | Mannequin / YouMannequin + StandZone + FeetRing | 12.9, -7.4 | deck top 0.65 | -Z | player size | centred like GL (was x 15) |
| stand | A-frame (TriGlass + TriNeon) | 12.9, -5.3 | deck top | -Z | 7.9 wide x 7.0 tall | GL's neon triangle behind the body; replaces the black BackPanel |
| stand | SwirlL / SwirlR (x1.35) | 15.9 / 9.9, -6.4, y 6.6 | floating | +-15 deg | ~4.2 across | GL's two big vortexes either side of the head |
| stand | BoardHero (aura art, screen LEFT) on a Post | 18.2, -11.0 | base top | faces (12.9, -18) (~37 deg in) | art 4.6 sq, centre y ~5.1 | GL front-left corner board; outer edge x 20.05 at z -12.4 (desk starts z -9.1) |
| stand | BoardLift (gauntlets art, screen RIGHT) on a Post | 7.6, -11.0 | base top | faces (12.9, -18) | same | GL front-right corner board; outer edge x 5.75 (doorway 5.4) |
| stand | BuyPad = StepBody + StepNeon + BuyScreen (slope) + NameScreen (front face) + E prompt | 12.9, -12.0 | base top | -Z | 4.8 x 2.4, 0.95 front / 1.35 back | GL raised front step, BUY on top, pack name on the front |
| stand | Stats | 9.0, -12.3 | base top | yaw 20 toward the centre | same | GL front-right of the step |
| stand | Header = BillboardGui stack on an anchor | 12.9, -7.4, y 9.25 | floating | faces camera | 9.6 x 4.0 studs (y 7.25..11.25) | GL stack: icons + "+", NORTH STAR PACK, stock, price |
| removed | BackPanel, Shards x3, old SurfaceGui Header | - | - | - | - | GL has none (kept in ServerStorage.NS_v7_Removed) |

Height check: body top ~6.1 (hat ~6.6) on the deck, swirl tops ~8.7, stack 7.25..11.25 under the bulbs (~11.35). Fits; no move needed.
Boards are placed with BoardPlacer (target "island" = a temporary invisible part centred on the approach point (12.9, -18)).


## v7 NEW SPOT (founder cleared the move, 8 Dec): starter hall centre
Candidates (shots in `play/v7/spot_*`):
- A. Starter hall centre, open floor x -28..12, z -67..-33 (free 40 x 34), ceiling y 16, nothing hanging under y 16 in the box (lamps are CanQuery off, checked by eye), straight ahead of the spawn (6, -26), 24 studs in.
- B. Street plaza across the road (z +45..+70): open sky, but it already has a centre landmark + Hall of Fame and it is not visible from the spawn (inside the hall).
- C. Winter Yard (z -96..-208): open sky, but it is the Christmas event's own space (tree, rides, stalls) and is behind the hall.
Pick: **A**. It is the first big thing the spawn sees, it has room for GL's full 20 x 16 + 8 studs all round, and the hall centre holds ONE landmark (rule 4).

O = (-6, 0.15, -50), YAW = 195 (front = local -Z turned 15 deg toward the spawn), KITROT = identity (measured: the step's low front is already Roblox -Z).

| zone | object | local (x, y, z) | world x, z | ground y | facing | size | why here |
|---|---|---|---|---|---|---|---|
| hall centre | Base + BaseNeon (red) | 0, 0, 0 | -6.0, -50.0 | 0.15 | yaw 195 | 20 x 16 | GL lower tier |
| hall centre | Deck + DeckNeon (gold) | 0, base top, 2.5 | -6.6, -52.4 | 0.43 | yaw 195 | 12 x 8 | GL upper tier at the back |
| hall centre | Mannequin + StandZone + FeetRing x1.3, AuraScale 1.4 | 0, deck top, 2.0 | -6.5, -51.9 | 0.65 | yaw 195 | player | centred like GL |
| hall centre | A-frame x1.35 | 0, deck top, 4.9 | -7.3, -54.7 | 0.65 | yaw 195 | 10.7 x 9.5 | GL neon triangle behind the body |
| hall centre | SwirlL / SwirlR x1.6 | +-4.2, 7.6, 3.0 | -10.8, -51.8 / -2.7, -54.0 | floating | yaw 195 +-15 | ~8 across | GL vortexes either side of the head |
| hall centre | BoardHero on a post x1.4 | 7.2, base top, -4.0 | -11.9, -44.3 | 0.43 | BoardPlacer at the approach (-1.9, -34.5) | ~6.5 sq | GL front corner board |
| hall centre | BoardLift on a post x1.4 | -7.2, base top, -4.0 | 2.0, -48.0 | 0.43 | BoardPlacer at the approach | ~6.5 sq | GL front corner board |
| hall centre | BuyPad step x1.25 + BUY slope + name face + E prompt | 0, base top, -5.6 | -4.6, -44.6 | 0.43 | yaw 195 | 6.0 x 3.0 | GL front step |
| hall centre | Stats x1.2 | -4.8, base top, -6.0 | 0.2, -45.5 | 0.43 | yaw 195-18 | ~3.6 x 5.2 | GL front-right of the step |
| hall centre | Header BillboardGui stack | 0, 11.8, 2.0 | -6.5, -51.9 | floating (y 9.2..14.4) | camera | 13 x 5.2 studs | GL floating stack; ceiling 16 |
| old slot | wall z -4, x 5.6..20 | - | - | - | - | - | cleared; the old garland goes back if the wall looks bare |

## Move to spot A (8 Dec, owner: "bad idea to put it RIGHT in the center of starter gym"; founder picked A), saved v3156
Rigid move of `Gym.NorthStarStandV6` + `Gym.NorthStarStand` (mannequin, zone): old F = (-6, 0.15, -50) yaw 195 -> new F = (35.5, 0.15, -57.5) yaw 90 (local -Z = front = world -X, into the hall). Note: local -Z is the LookVector direction (my first try used yaw 270 and faced the glass).

| zone | object | position (x, z) | ground y | facing | size | why here |
|---|---|---|---|---|---|---|
| starter hall, east wall | stand platform | x 27.3..43.7, z -67.7..-47.3 | 0.15 | west (-X), into the hall | 20.4 x 16.4 | an edge, back to the Pro Gym glass; seen from spawn (41 studs) over the low stretch mats; out of the walk lines |
| same | header anchor | (37.5, 11.15, -57.5) | floating | camera | 13 x 5.2 billboard | under the 16 ceiling (lowered from 11.8; duct at y 14.5) |
| lane | LegPress x2 | x 18.33 -> 16.33 (z -49.9, -58.4) | 0 | as before | - | keeps an 8-stud lane in front of the stand (was 6) |
| back row | CrunchBench x2 | (26, -73), (34, -73), yaw 0 | 0 | - | 6.5 x 3.1 | off the platform; >= 7 studs from Hack Squat / Pull-Ups / each other |
| glass corner | Xmas Presents x2 | (41.4, -71.2), (41.4, -75.5), scale 0.85 | 0.15 | - | ~4 x 4 | one sat on the platform; stacked along the glass, between platform and Pull-Ups |
| over the crunch row | Xmas Bauble/Cap/String | (30, -74) | hanging | - | - | it hung right at the header |
| lane | Pendant (lamp) | (34.2, -60.3) -> (22.5, -57.5) | hanging | - | - | it hung in front of the header's count line |
| stand | Stats | scale 1.39 -> 1.0, base kept | 0.73 | as before | 2.2 x 3.1 | its top (5.05) covered the gauntlets name on the art |
| hall centre | Legend visit spot (Config.Legends) | (24, -40) -> back to (-8, -44), facing (0.5, 0, 0.866) | 0.1 | spawn | - | at (24, -40) he blocked the spawn's sight line to the stand; the centre is free again |

Glass: the strip of Pro Gym glass from z -68 to -89 (past the low crunch row) stays visible from spawn.
MapAudit: stand CLEAN. Machines: only the old Dumbbell cluster CROWDED + one SquatRack UNREACHABLE (both from before, not touched). Presents: no overlap (their casual angles were already there).
Labels: the AURA / GAUNTLETS pills (Band = dark rounded frame + red stroke) are gone: the item name as big outlined white text on a soft fade at the art's bottom (`patch_v7_labels.luau`, StandV6Client writes "NORTH STAR" / second.name). BUY slab, NORTH STAR PACK step face, STATS header and stock/price lines are plain outlined text (no plates).
Shots: `play/v7move/` (A_spawn_eye, A_front_buyer, A_top_angled_edit, label_*_close, shoulders_*).

## North bay (8 Dec, founder picked option (a)), BUILT, saved v3179
The back wall opens at x -21..23. The bay is 44 x 28 (z -90..-118) and is built from copies of the hall's own parts: Brick walls, the GA_GymFloorTile rubber floor, the GA_CastConcrete ceiling at 16..17, steel beams every 8 studs (continuing the hall's -83 beam), skirting, cornice and roof seams, with the parapet carried round. Scripts: `v7/patch_v7_bay1_shell.luau` and `v7/patch_v7_bay2_decor.luau`; the stand, floor and lights changes are listed below. Removed pieces are parked in ServerStorage.Removed_NorthBay_v7 (nothing destroyed).

| zone | object | position (x, z) | ground y | facing | size | why here |
|---|---|---|---|---|---|---|
| bay | stand (rigid move of V6 + NorthStarStand) | centre (-1, -108.8), platform x -11.2..9.2, z -117..-100.6 | 0.32 | yaw 180, front +Z = straight down the aisle to spawn (6, -26) | 20.4 x 16.4 | end of the hall's long axis; 10.6 open in front, 9.8 west, 1 behind |
| bay | header billboard | (-1, 11.32, -110.8) | floating | camera | 13 x 6.2 (was 5.2) | under the 16 ceiling; beams at 15.1+ |
| bay, east | walk to the yard | x 9.2..23, z -90..-118 | 0.32 | - | 13.8 wide, 16 headroom (pendant bottoms at 10) | >= 10 wide; spawn -> bay -> door -> yard tree: pathfinding Success in Play |
| bay, north wall | yard doorway | x 11..22, y 0.32..10 | - | - | 11 x 9.7 | BayYardDoorFill (XmasHide) closes it when the event is off |
| bay, north wall | candy-cane EntranceArch (scaled 0.6) | (16.5, -116.9) | 0.32 | as before (walk through it northward) | 12.2 x 9.4 | marks the yard door from the hall and the walk |
| hall/bay seam | BayThreshold (floor-tile wedge 0.15 -> 0.32 over 1 stud + base) | x -21..23, z -90..-89 | 0.05 | - | 44 x 1 | the bay floor sits at 0.32 to cover the yard's stone path mesh (top 0.28); a flush ramp, no step |
| bay | 4 pendants (hall copies), 3 fill lights, 1 string-light row (z -95), 2 wall washers | (-14,-96) (14,-96) (-14,-110) (16,-106); fills (0,-96) (-12,-108) (14,-108) | ceiling | - | - | same light rig as the hall; off the header's sight line |
| bay | garland 3 per side wall (z -97, -103.6, -110.2), wreaths (-16,-117.7) and W wall (-20.2,-114) | inner walls | 14.4 / 9.7 | facing in | - | hall pieces from the old back wall |
| bay, outside | 7 yard garlands on the north wall + 1 per side wall, 2 wreaths (x -10, 2) | outer walls | 14.3 / 10.5 | facing the yard | - | the yard-side garland from the old wall |
| yard | Island3 | (-10.8,-110.8) -> (45, -118) | snow | as before | 13 x 11 | off the bay footprint; free spot (raycast + overlap check) |
| yard | Signpost | (0.2,-120.6) -> (2, -123.5) | snow | as before | 5.7 x 4.1 | it overlapped the new north wall |
| yard | CaneCrates x2 | -> (-12,-122), (-8,-122), set on the snow | 0.15 | as before | 4 x 3 | off the bay footprint, beside the Cane Shop |
| yard | 2 StreetLamps from the old door path | parked | - | - | - | 2 path lamps already stand at the new door (27.7,-117.5) and (7.7,-128.9) |
| yard | SnowFloor | split into 3 (x -44..112, z -208..-119; the strips each side of the bay) | as before | - | - | no snow inside the bay, no coplanar floors |
| yard | SnowFall emitter (0,26,-121) | split into 3 areas off the bay, same density | 26 | - | - | no snow falling through the bay roof |
| hall, back wall west | MirrorPanel (44 wide, was in the opening) | x -43.4..-23 | 0.6 | into the hall | 20.4 x 7.6 | behind the dumbbell rack |
| hall, east wall (old spot A) | Cardio group (bikes, rower, treadmills) | moved 20 studs back: z -65.7..-42 (was -45.7..-22) | 0.15 | as before | 14 x 24 | fills the empty wall; opens the floor by spawn and keeps the Pro Gym glass strip in view; Leg Presses and Crunch Benches untouched |

Stand in the same hold: matte dark-walnut WoodPlanks stage (Base, Deck, top rim; Reflectance 0). One thin low red trim (BaseNeonLow). Muted brass deck edge. The feet ring is a gold inlay with small deep-red stars (NeonOrig removed so the client keeps it gold). Edit defaults = the pack in Play: BUY 1,299, the BoardLift shows the gauntlets art and "NORTH STAR GAUNTLETS", the fallback Mannequin wears the GFXHero black tank + pants. Header: billboard 13 x 6.2; the tile row is 0.55 x 0.46 (was 0.36 x 0.36, ~1.5x bigger icons); the title, count and price keep their stud heights.
MapAudit: stand CLEAN; NorthBay CLEAN (ceiling pieces Floating, beam + flange one model, the floor over the path mesh has an AuditNote); GymWallDecor CLEAN; Lamps CLEAN. The yard Decor/Islands ROT/SUNK lines are the yard's own casual angles from before (not touched); the crates now rest on the snow. Machines: the old Dumbbell CROWDED + SquatRack UNREACHABLE are from before.
Shots: `play/bay/` (1 spawn eye, 2 bay entrance, 3 walk to the yard, 4 top-down, 5 floor close-up; all Play; 6 the Edit defaults).

## Bay SHOWROOM redesign (8 Dec, owner on v3179: "i dont think this is good"), PLAN
Owner shot `GYM ARC/Screenshots/owner_2026-12-08/bay_not_good.webp`: a dark, empty corridor (plain brick, dim, a long bare walk to a small door) and the stand pushed to one side. Gym League's stand (Research/gymleague_limited_stand_2026-12-07) works because it is bright, open and centred, with space all round.

| zone | object | position (x, z) | ground y | facing | size | why here |
|---|---|---|---|---|---|---|
| bay | room | x -21..23, z -90..-123 (33 deep, was 28); walls and roof raised to 22 (atrium, the hall stays 16) | 0.32 | - | 44 x 33 | room for >= 8 clear on every side of the stand |
| bay | stand platform | centre (1, -106.5), x -9.2..11.2, z -114.7..-98.3 | 0.32 | yaw 180, to spawn | 20.4 x 16.4 | dead centre: 11.8 each side, 8.3 front and back |
| bay | peppermint stage top | decal on the platform Base (`showroom/peppermint_stage.png`, 1280 x 1024 = 20:16) | - | up | 20 x 16 | the red/white swirl stage |
| bay | floor | warm wood (WoodPlanks) instead of black rubber tile | 0.32 | - | 44 x 33 | no bare black tiles; a showroom zone |
| bay | red carpet aisle + gold edge | x -2..4, z -90.2..-98.3 | 0.32 | - | 6 x 8 | from the hall to the BUY pad |
| bay | 3 warm stage spots | (-7, 21, -94), (9, 21, -94), (1, 21, -93) aimed at (1, 4, -108) | ceiling | the mannequin | - | front-top light; the brightest spot in the hall |
| bay | 2 glowing ceiling light panels | (1, 21.9, -100), (1, 21.9, -117) | ceiling | down | 14 x 5 | soft daylight fill |
| bay | snow-glow windows | clerestory y 15..20.5: 3 on each side wall, 3 on the back wall | wall | in | 6 x 5 | soft cold glow behind the header |
| bay, east wall | yard door + WINTER YARD arch (turned to face into the bay) | door z -100..-110 in the east wall (x 23..24); arch (21.9, -105) | 0.32 | west | 10 x 10 | short walk along the side, no corridor |
| opening | 2 candy-cane pillars | (-20.3, -90.6), (22.3, -90.6) | 0.32 | - | ~1.4 x 15.7 | frame the opening |
| opening, hall side | garland across the top | x -21..23 at z -89.4, y 15 | hanging | spawn | 8 pieces | frames the bay from spawn |
| bay, back corners | 2 decorated trees | (-15.5, -119), (17.5, -119) | 0.32 | - | ~5 x 12 | frame the stand without blocking it |
| bay | stacked presents x2 | (-19, -114), (20, -116) | 0.32 | - | ~4 x 4 | beside the trees |
| yard | Island6 off the new door; Signpost, crates, Cane Shop off the deeper north wall | free spots (raycast + overlap check) | snow | as before | - | the bay footprint grows to z -124 |

## Back hall v8: back wall z -90 -> -124 full width + showroom + yard re-lay + live STOCK (8 Dec, BUILT, saved v3187)
Shell script: `v7/patch_v8_hall1_shell.luau` (parks, never destroys: ServerStorage.Removed_NorthBay_v7.v8_backhall). The rest was placed by code in the same hold from this table.

| zone | object | position (x, z) | ground y | facing | size | why here |
|---|---|---|---|---|---|---|
| hall | floor (rubber tile, same as the hall) | x -44..44, z -124..-90 | top 0.32 | - | 88 x 34 | one hall; covers the yard path mesh (0.28); HallThreshold ramp 0.15 -> 0.32 full width at z -90 |
| hall | ceiling + beams every 8 (z -91..-123) + ducts x 32/5/-25 + roof seams + parapet round | one rectangle x -45..45, z -125..-3 | 16 | - | - | owner: one building from outside, no box sticking up |
| hall | back wall z -125..-124, windows sill 2.5 head 12 | windows x -42..-34, -32..-24, -20..-8, -5..8, 25..33, 35..43 | - | yard | clear glass T 0.9, no reflectance | the stand glows to the yard; rack sees the yard |
| hall | yard door | x 12..22, 9.3 high; YardDoorFill (XmasHide) closes it when the event is off | 0.32 | - | 10 wide | where the yard's door spoke meets the wall |
| hall | west wall windows (to the Strongman yard) | z -122..-107, -104..-92 | - | west | 15 / 12 | owner: see the Strongman yard from the dumbbell rack |
| hall | east wall windows | z -121..-109, -105..-93 | - | east | 12 / 12 | no windowless brick box |
| showroom | stand (V6 + old stand moved rigidly) | frame (0, -107.5), yaw 180 | 0.37 | spawn | platform 20.3 x 16.4 | dead centre: 34 studs each side, 8.3 to the back wall, 8.8 carpet in front |
| showroom | walnut WoodPlanks floor + gold edge | x -27..27, z -123.9..-90.5 | 0.32..0.37 | - | 54 x 33 | no bare black tiles in the showroom |
| showroom | red carpet + gold borders | x -3..3, z -99.3..-90.8 | 0.37..0.45 | - | 6 x 8.5 | hall line -> BUY pad |
| showroom | 3 warm StageSpots (SpotLight 3.5, 38 deg, r 32) | (-7,-98.4), (0,-90.4), (7,-98.4) at y 14.4 | ceiling | aim at the mannequin chest | - | front-top light; brightest spot in the hall |
| showroom | candy-cane pillars (LiftRig GiantCane x0.95) | (-12, -91.6), (12, -91.6) | 0.37 | in | 3.7 x 9.7 | frame the showroom entrance outside the stand silhouette |
| showroom | decorated trees (LandmarkTree x0.3) + presents | trees (+-22, -108); presents (+-22, -101.5) | 0.37 | - | 9.1 wide | frame the stand with >= 8 clear; door lane x 12..18 stays open |
| showroom | garland under the -99 beam | x -13..13, y 14.2 | ceiling | spawn | 4 pieces | garland across the top |
| showroom | peppermint swirl | PeppermintTop on the stage (decal rbxassetid://127689007012551) | 0.70 | up | 19.6 x 15.6 | was pending moderation at build time (plain dark top until it loads) |
| west zone | dumbbell rack (back to the wall) + 6 spots | rack (-35.5, -122.5); spots x -39.2/-35.5/-31.8, z -118.3/-114.7 | 0.32 | hall | 12 x 2.2 | windows behind and to the right of the rack |
| west zone | incline, flat bench on the stretch mat (mat 9 x 22, flat 0.06) | (-35.5,-96), (-35.5,-106); mat (-35.5,-101) | 0.32 | yaw 0 | - | the mat is flat: blocks no window |
| west zone | plate trees | (-42.2,-105.5), (-42.2,-91.2) | 0.32 | - | 3 x 3 | west-wall piers |
| east zone | pull-up bars x2, flat bench | (29.9,-116.1), (39.1,-116.1); bench (35.5,-103) | 0.32 | yaw 0 | - | prompts >= 9 apart |
| stays | squat racks, OHP, deadlifts, rows (west wall); bench/incline/hacks (mid-hall); leg presses, crunch benches, cardio | as before | - | - | - | founder check 1 |
| yard front | NORTH STAR sign (board + gold frame + outlined text + tree star mesh), garland x2 runs, peppermint band | sign x -11..11, y 12.2..15.6 on z -125 | wall | yard | 22 x 3.4 | one model ShopFront |
| yard | EntranceArch (x0.8, "BACK TO GYM" to the yard) | (20, -127.8) | snow | door | 16 wide | over the door path |
| yard | lamps | (9.2,-128.5), (30.5,-128.5) both sides of the door; (-6.5,-127) W spoke | snow | - | - | lamps line the paths; 2 strays parked earlier |
| yard | signpost | (10.5, -133.5) | snow | door | - | the door junction |
| yard | Cane Shop (+ counter props inside the model) + crates | shop (-26, -133) facing +X; crates (-19.5/-16, -141.5) | 0.3 | the W spoke end / plaza | 14.5 x 9.8 | out of the pines, at the end of the W spoke |
| yard | snow patch over the W spoke stub | x -19..-4, z -128.9..-125.1 | 0.34 | - | - | the path ends at the shop, not at the wall |
| yard | south fence | not moved | - | - | - | yard not cramped: hub 28 studs from the wall, Mega Gift 15, Titan/Lift rig untouched (top-down) |
| parked | old back wall, bay walls, MirrorPanel, big poster, Fence x6 (x -43), pines in the footprint (ShopScreenPine x3, Pine x3, ShopPine x3), Islands 3/5/6, snowbanks, old garlands; Strongman Container (+5 rust decals) | ServerStorage.Removed_NorthBay_v7.v8_backhall | - | - | - | footprint / window view |
| terrain | air above y -4 inside the footprint and the wall voxels | x -48..48, z -128..-88 | - | - | - | terrain poked through the floor by the west wall |

MapAudit: BackHall, Walls (base SUNK/FLOAT into terrain lines carry AuditNote), Windows, Trim, Structure, Showroom, ShopFront, Lamps, Stand CLEAN. Machines: only the old Dumbbell CROWDED + SquatRack UNREACHABLE (from before). Yard: Cane Shop UNREACHABLE in Edit only (door closed in Edit; AuditNote) + the untouched Titan/LiftRig/snow lines. Play pathfinding spawn -> stand, yard door, Cane Shop, tree, dumbbells, pull-ups: all Success.
Live STOCK: StandV6Client paints "STOCK 87/100" + kit bar5_body drain bar (gold, red under 20%, empty + SOLD OUT at 0) and "87 LEFT" on the BUY pad, from the real Limited_<key>_Left/_Stock attributes.

## Owner layout 8 Dec (snapshot, saved v3197) - THE TRUTH
The owner re-laid out the hall, showroom, yard and stand by hand. Never move these and never re-run a placement script (patch_v7_*, patch_v8_*) that would put things back. Positions: pivot x, y, z, yaw (bbox size where useful).

| zone | object | pivot (x, y, z) | yaw | size |
|---|---|---|---|---|
| stand | NorthStarStandV6 | -5.0, 6.3, -103.6 | 180 | 20.3x11.7x24.3 |
| stand | ..BuyPad | -5.0, 0.6, -101.9 | 180 | 6.2x1.7x3.2 |
| stand | ..Stats | 0.4, 2.5, -100.6 | 165 | |
| stand | ..BoardHero / BoardLift | -12.2 / 2.2, 0.6, -103.5 | -149 / 149 | 5.3x8.5 |
| stand | ..FeetRing / Header (mannequin spot) | -5.0, -, -109.5 | 180 | |
| stand | ..AFrame | -5.0, 0.9, -113.1 | 180 | 10.7x9.5 |
| stand | ..Platform | -5.0, 0.4, -107.5 | 180 | 20.3x16.4 |
| stand | ..SwirlL / SwirlR | -9.2 / -0.8, 8.0, -110.5 | -165 / 165 | |
| stand helper | NorthStarStand.StandZone + Mannequin | -5.0, 0.9 / 4.1, -109.5 | 180 | 7x0.2x7 |
| stand helper | StandZone.IslandSpawn (tidied 8 Dec) | -5.0, 0.95, -97.5 | 0 | 1x1x1, on the carpet in front of BuyPad |
| stand helper | NorthStarStand WorldPivot (tidied) | -5.0, 0.82, -109.5 | 180 | |
| showroom | ShowroomFloor | 8.4, 0.4, -107.2 | 0 | 70.9x33.4 (x -27..43.8) |
| showroom | RedCarpet | -5.0, 0.4, -95.1 | 0 | 6.6x8.7 |
| showroom | ShowroomTree | -22.0 / 38.0, 4.3, -108.0 | 0 / 180 | 9.1 |
| showroom | CanePillar | -17.0 / 7.0, 5.2, -115.5 | 0 / 180 | |
| showroom | ShowroomPresents | -22.0, 1.5, -101.5 / 39.0, 1.5, -116.6 | 15 / -15 | |
| showroom | StageGarland | -2.1, 14.2, -98.6 | 0 | 21.8 wide |
| hall | HallFloorN / HallCeilingN | 0, -0.1 / 16.5, -107 | 0 | 88x34 |
| hall | HallThreshold | 0, 0.2, -89.5 | 180 | 88 wide |
| hall | Pendants | +-32, 10.6, -101 / -115 | 0 | |
| yard front | ShopFront (NORTH STAR sign) | 0.0, 15.5, -125.4 | 0 | 90 wide |
| yard | EntranceArch | 20.0, 9.6, -127.8 | 180 | |
| yard | Signpost | 10.5, 4.9, -133.5 | 60 | |
| yard | CaneShop | -26.0, 0.3, -133.0 | -90 | |
| yard | CaneCrates | -19.5 / -16.0, -, -141.5 | 123 / 124 | |
| yard | SnowPatch | -11.5, 0.1, -127.0 | 0 | 15x3.8 |
| yard | SignatureBarbell | -25.2, 0.1, -153.2 | -112 | |
| yard | LiftRig | -14.0, 0.3, -172.0 | 67 | |
| yard | TitanPedestal | 80.0, 1.9, -162.0 | -55 | |
| yard | Sleigh / Snowman / Benches | 85.6,-116.8 / 92.4,-123.2 / 75.6,-114.6 + 84.1,-127.0 | | |

Note: the stand (x -5) and the ShowroomFloor centre (x 8.4) are 13.4 studs apart. The stand sits inside the floor, which runs x -27..43.8, so it is 22 studs from the floor's west edge and 48.8 from its east edge. The stand and the carpet line up (both x -5). Neither was moved; this is for the owner to decide.
