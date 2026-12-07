# North Star world stand (GYM ARC, 7 Dec 2026)

A plinth by the spawn shows the North Star limited aura on a copy of the player's own avatar, with a sign that shows the live stock.

- `build_stand.lua`: builds `workspace.Gym.NorthStarStand` in Edit (the plinth, the dressed BaconHair fallback mannequin, the sign through BoardPlacer, and the StandZone).
- `AuraStandClient.lua`: installed as `StarterPlayer.StarterPlayerScripts.AuraStandClient`. It:
  - copies the local player's avatar onto the plinth;
  - adds AuraVFX plus NorthStarFX at full power, off past 140 studs;
  - writes the live stock and the Config words on the sign;
  - opens the Store on North Star when the prompt is used.

## Layout table v1 (old spot, replaced 7 Dec)
| zone | object | position (x, z) | ground y | facing | size | why here |
|---|---|---|---|---|---|---|
| Main floor | Plinth + mannequin | (5, -53) | 0.15 | the spawn (6, -26) | 5 x 5 | Right of the spawn sight line, 27 studs ahead. Clear of the Legend NPC visit spot (-8, -44). 15 studs from the LegPress prompts. |
| Main floor | NorthStarSign (BoardPlacer) | (10, -59) | 0.15 | angle -50.2, tilt back 10 | 6 x 3.6 panel, centre y 6.2 | Behind and right of the plinth, readable from the spawn and the aisle. |
| Main floor | SeePrompt | on the plinth | - | - | distance 9 | Its 4x4 standing spot in front of the plinth is free. Other prompts are at least 6 studs away. |

MapAudit: clean apart from the old `Xmas.FreeGift unreachable` line, which isn't from this stand.

Shots in `GYM ARC/Research/offer_design_2026-12-07/ours/`:
- `stand_spawn_eye.jpg`
- `stand_close.jpg`
- `stand_prompt_opens_store.jpg`


## v2: moved to the entrance hall + Blender stand (7 Dec 2026, owner)
Owner: "the north star limited aura stand should go to there" (the empty wall where the Progress Mirror was, right of the street door, inside the hall) and "why is the podium so ugly. u should model it /roblox-3d-model-from-sheet".

- Sheet: `sheet.png` (ChatGPT; Gemini said "something went wrong", then "I was not able to generate that image"). FRONT, SIDE, TOP and an EXPLODED view with 11 labelled parts.
- Build: `build_stand_mesh.py` (headless Blender 3.6). 22 one-colour objects, one per exploded part, **2,112 tris**. Modelled "NORTH STAR" (Arial Black) and "LIMITED" letters, faceted gold star emblem with a red gem, glowing light ring, pine and berry corners, star crest.
- Gate: FRONT IoU 0.856 in the sheet pose (`gate/compare_front.png`). The rest of the loss is the sheet's perspective (tier tops drawn as ellipses) and the pine clusters.
- Export pose: the sign is scaled 1.25 and raised so its bottom is at 8.8 studs, clear of a 6-stud avatar standing on the 2.7-stud disc. Otherwise the avatar hides the board. The posts are thicker, with a crossbar.

### Layout table v2
| zone | object | position (x, z) | ground y | facing target | size | why here |
|---|---|---|---|---|---|---|
| Entrance hall, front wall right of the gym door | NorthStarStand (plinth + you-copy + sign) | (-8.5, -7.6) | 0 | straight into the hall (-Z), toward the spawn (6, -26), 38 deg off-axis | 6 x 6.2 footprint, sign top 12 | The owner's spot (old Progress Mirror). Between the door plant (x -4.1) and the lockers (x -13.4). Its back is on the wall (z -4). |
| Same | Sign screen (SurfaceGui part, through BoardPlacer) | (-8.5, -4.9) | 9.0 (board centre ~10.2) | -Z | 5.2 x 2.3 | It rides on the mesh board. Raised above the avatar's head. A planned exception to "board centre 6-8 studs up" (the avatar would hide it). |
| Same | SeePrompt | on the plinth | - | - | distance 9 | The 4x4 standing spot in front (z -11..-15) is free. The door path x -5..5 stays clear (10 studs). |

### Installed (saved v3014)
- Final placement: plinth origin (-8.5, 0.15, -7.2), facing -Z. Sign +2 studs (board 11.2-14.0, crest top 14.9) and 0.3 forward (the crest touched the wall).
- After the install, the yaw fix (8.4 deg import yaw) was applied in Studio, not in `install_v2.luau`. If you re-run the install, also run the yaw fix and the sign move (see Decisions 7 Dec north-star stand v2).
- Snow: `patch_snow_blizzardclient.luau`. Later in Studio: `eventOn = Advent.Active(player)` checked with the roof ray; flakes 0.42/0.36 with envelope 0.16/0.14; rates 85 / 40 low / 30 Reduced Motion; the box centred 14 studs ahead of the camera.
- Shots: `play/v2_board.jpg`, `v2_from_spawn.jpg`, `v2_from_door.jpg`, `v2_topdown.jpg`, `snow_street.jpg`, `snow_inside_none.jpg` (before: `v1_before.jpg`).

## v3 (7 Dec, founder review, saved v3018)
- Sign v3: `NorthStarSign_v3.glb` (asset 87192597629074), mapped onto the live sign by the SignBoard CFrame (identical board). New parts SignShafts (navy) + SignTrim (evergreen); 3376 tris total export.
- Board layout (fractions of the 477x196 canvas): Kicker 0.29/0.035 left + Hint 0.71/0.035 right (h 0.075), Title 0.095/0.165, Chips 0.27/0.43 (Rows=2, UIListLayout Wraps), Track 0.715/0.085, Date 0.815/0.165 gold #FFD45A Heavy.
- Shots: play/v3_board, v3_from_door, v3_phone_stand (844x390), v3_sun3d_close, v3_snow_street; before/after ba_board, ba_stand, ba_snow.

## v4 (7 Dec, owner: "wrong side", saved v3021)
Layout table v4:
| zone | object | position (x, z) | ground y | facing | size | why here |
|---|---|---|---|---|---|---|
| entrance hall, wall left of the street doorway (seen from inside) | NorthStarStand | (10.6, -7.2) | 0.15 | -Z, into the hall / spawn (6, -26) | 6.7 x 15 x 6.4 | owner's spot: bare brick between the doorway (x 5.7) and the Muscle of the Day board (x 16), poster uncovered |
Stock 100, ends Sat 19 Dec 00:00 UTC (Config/Limiteds).

## v5 plan (7 Dec, bar = Gym League's limited stand, Research/gymleague_limited_stand_2026-12-07)
Sheet: v5/sheet_v5.png (ChatGPT). Meshes: v5/build_v5.py -> v5/NorthStarStand_v5.glb (1,084 tris: Dais, ArtBoard, BuyPad, Halo).
Layout table v5 (wall = z -4.1, doorway frame edge x 5.7, Muscle of the Day board x 16.0-21.4 -> moved +1.2 to keep 6 studs):
| zone | object | position (x, z) | ground y | facing | size | why here |
|---|---|---|---|---|---|---|
| hall, left of street doorway | Dais | (11.4, -7.6) | 0.15 | -Z | 11 x 8 x 0.4 | one platform under everything (Gym League's base) |
| same | Plinth + mannequin + sign (v4) | (11.4, -7.2) | 0.55 (on the dais) | -Z | 6.4 x 6.4 | unchanged stand, lifted onto the dais |
| same | ArtBoard L (lift kit still) | (7.6, -9.4) | 0.55 | yaw -30 (toward the front-left... faces the hall) | 2.8 x 5 | the selling point art, angled out |
| same | ArtBoard R (aura card) | (15.2, -9.4) | 0.55 | yaw +30 | 2.8 x 5 | the aura art |
| same | BuyPad | (11.4, -11.2) | 0.55 | -Z | 2.4 x 1.4 x 1.2 | front centre, ProximityPrompt "Buy" (LimitedBuy, same as Store) |
| same | Halo | (11.4, -6.4) y 6 | - | -Z | r 2.5 | behind the mannequin |
| air | Header BillboardGui | over the sign top, y <= 15.6 (hall ceiling is 16: check in Studio) | - | billboard | 9 x 3 studs | icon + NORTH STAR + live stock + 799 R$ |
Mannequin: lift animation every ~4 s + LiftFX.Preview(mannequin, "NorthStar", quiet) (no camera kick for viewers).


## v5 (7 Dec 2026, saved v3046)
Layout table (studs, floor y 0.15, faces -Z toward the hall unless noted):
| object | position | notes |
|---|---|---|
| Dais | (10.9, 0.15, -8.2) | navy body, gold rim, neon strip, red caps |
| BuyPad | (10.6, 0.57, -11.3) | tilted BuyFace screen "BUY 799", E prompt, 9 studs |
| BoardAura | (6.8, 6.5, -10.6) | x0.85, FaceCam, bob 0.4 / 3 s |
| BoardLiftFX | (14.4, 6.5, -10.6) | x0.85, kit still 106147577736282 |
| BoardBoost | (15.0, 2.75, -11.8) | NORTH STAR / CUSTOM LIFT VFX / +100% EXP / 2X COINS |
| SwirlGold / SwirlRed | (8.1 / 13.1, 6.4, -5.7) | x1.3, spin ±1.6 |
| Header | (12.1, 14.85, -8.5) | 13 x 1.9 panel, FaceCam, bob 0.1 |
| NorthStarSign | (10.5, _, -4.76) | scaled 0.85, top 13.1 under the garland |
Files: `v5/install_v5.luau` (install + live tweaks), `v5/StandV5Client.lua`, `v5/build_vfx.py`, shots in `play/v5/` (q34L/R before_after, spawn_eye, top, close, clip_v5.mp4).

## v6 (7 Dec 2026, saved v3074): modern Gym League rebuild
Owner: "float the same ... chill pace", "too low poly", "old-roblox style, not modern", "remove the sign and the podium name", "their image is same with their gamepass / product icon".
- Gone: v5 (all of it), the back NorthStarSign, the whole Plinth (plaque, lettering, emblem), StandV5Client, GymAssets.StandV5FX.
- New: one Blender kit (`v6/build_v6.py` -> `NorthStarStand_v6.glb`, asset 139475634703947, 17.1k tris, VFX ~14.4k) placed by `v6/install_v6.luau` (layout table in its header).
- Look: dark glass platform with thin red neon edges, thin red neon tube boards with full-bleed art (hero = product icon 137712089409151, second = the character mid-lift 135105275823320), soft rainbow inner edge, dark STATS screen, green-framed tilted BUY 799 screen (E prompt = LimitedBuy), 2 swirl portals (mesh + particle disc + arm-tip trails), bolt Beams, sparks, feet ring + 8 gold stars, 3 crystal shards, glass header (icons, NORTH STAR, live 100/100, 799, real ENDS IN 11d 7h).
- Motion (`v6/StandV6Client.lua`): ONE shared bob for every Float piece (4.6 s, 0.3 studs), yaw-only camera facing, swirls spin 0.5 rad/s, LOD off past 60 studs, flex every 5 s (AnimationConstraint IsKinematic so the avatar copy can't sag). WaitForChild has 30 s timeouts: no infinite-yield warnings.
- Gates: IoU swirl 0.70 / star 0.93 / ring 0.60 / shard 0.83 / board 0.95 / stats 0.92 (`v6/gate/`). MapAudit on the stand CLEAN.
- Shots `play/v6/`: before_* vs after_* (whole, close, gl34), `side_by_side_gl.jpg`, `clip_v6_bob.mp4` (+ `bob_sheet.jpg`).
- Gotchas: Beam has no TextureOffset (use TextureSpeed); a Top-face SurfaceGui on a sloped screen needed the part turned 90 deg about its up; Roblox Glass reads light grey in the hall (dark SmoothPlastic instead).

## v6b (8 Dec, saved v3089)
- Stats board: 7 aura perk rows (Muscle EXP +100%, Coins x2.00, Offline +100%, Show Prizes +50%, Spurt +15%, Starlight +10% EXP, Lift VFX Custom), bigger, moved to C.X-3.7 / C.Z-3.5 so the 3/4 view sees the avatar (`v6/patch_v6b.luau`).
- Deck lines removed (dark SmoothPlastic). E prompt: `LS.Open("NorthStar")`, LimitedBuy fallback.
- Burst v4 (NorthStarFX) meets above the head. Shots `play/v6b/`: burst_close_crit, whole, gl34 (+ gl34_before_board_move), clip_v6b_bob.mp4 + bob_sheet.jpg.
