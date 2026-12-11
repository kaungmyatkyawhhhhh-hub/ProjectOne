---
tags: [gymarc, research, animation, lifting]
created: 2026-12-09
---
# Range of motion vs body size (9 Dec)

Owner, 9 Dec: "when im 4'0 and do exercises, it look like im doing the rep with the tiniest range of motion".

## The real rule: a rep is a share of the body, not a fixed distance
A full rep moves the bar through the same **share of the lifter's height** at any size, because it comes from limb lengths, and limbs are fixed shares of height.

**Segment lengths as a share of height H** (Drillis & Contini 1966, the standard anthropometry table; Penn State OpenLab reproduces it):

| Segment | Share of H |
|---|---|
| Upper arm | 0.186 |
| Forearm | 0.146 |
| Hand | 0.108 |
| Thigh | 0.245 |
| Shank | 0.246 |
| Shoulder height | 0.818 |
| Hip height | 0.53 |
| Knee height | 0.285 |

The model under-predicts arm length in children a little (Michigan State), so a kid's arms are, if anything, slightly longer than these shares.

## Full-rep range per lift (bar or hand travel, as a share of H)
| Lift | From → to | Range | ~cm at 1.78 m |
|---|---|---|---|
| Bench press | touch the lower chest → arms locked over the shoulders (arm length minus chest depth) | **~0.24-0.28 H** | 43-50 |
| Back squat (to parallel) | standing → hips at knee height (bar drops with the hips) | **~0.26-0.30 H** | 46-53 |
| Deadlift | bar on the floor (plate radius, 22.5 cm) → standing, hands hanging (~0.43 H knuckles) | **~0.28-0.31 H** | 50-55 |
| Overhead press | front of the shoulders (~0.80 H) → locked over the head (~1.2 H) | **~0.36-0.40 H** | 64-71 |
| Barbell row (bent ~45°) | arms hanging → bar at the lower ribs | **~0.16-0.20 H** | 28-36 |
| Curl | elbow 0 → ~140° flexed; the hand swings an arc of radius forearm + half hand (~0.20 H) | **~0.33-0.36 H** (hand rise) | 59-64 |

Sources:
- [Penn State OpenLab: proportionality constants (Drillis & Contini diagram)](https://www.openlab.psu.edu/?p=641)
- [Upper body segment lengths as a proportion of height in children](https://sponet.de/sponet/Record/3040184)
- Bench, squat and deadlift travel: bar-displacement studies ([PMC5400411 table](https://pmc.ncbi.nlm.nih.gov/articles/PMC5400411/table/T5), [conventional vs hex bar deadlift, PMC6873133](https://pmc.ncbi.nlm.nih.gov/articles/PMC6873133)). The search snippets gave no numbers, so the cm column is worked out from the segment shares above.

## What this means for GYM ARC
- A 4'0" kid (BodyHeightScale 0.8) and a 7'0" giant (1.4) should both show the same SHARE of their height on every rep.
- Anything fixed in studs breaks this, because it is the same distance at every size: bench height, rack hooks, plate radius (it sets the bar's floor height), camera distance and the depth curve.
- Ours: findings and the measured % table are under "Measured" below.

## Measured (9 Dec, Studio Play, TestPoseDepth 0 vs 1, hand-midpoint travel / standing height)

| Lift | 4'0" before | 4'0" after | 7'0" before | 7'0" after | Real target |
|---|---|---|---|---|---|
| Bench | 15% | 18% | 22% | 22% | 24-28% |
| Squat | 25% | 25% | 25% | 25% | 26-30% |
| Deadlift | **9%** | **23%** | 25% | 25% | 28-31% |
| Barbell row | 10% | 11% | 11% | 14% | 16-20% |
| Overhead press | 29% | 29% | 31% | 31% | 36-40% |

Screen size: at 4'0" the body was 102 px tall on PC (the camera kept a 7'0" lifter's distance, 12.4 studs); standing lifts now pull the zoom in to ~1.75 body heights (8.1 studs at 4'0", 4'0" body 120-220 px).

### Why the 4'0" reps looked tiny
1. **Fixed-size plates** (the main one). The bar can't sink below its plates, and the plates are 7'0" plates: radius 1.15 studs = 27% of a 4'0" body. A kid's hands hang only just above where the bar rests, so the deadlift moved 0.37 studs (9%). The row had a "pull at least 0.4" clamp for the same reason.
2. **Camera**: the same zoom at every size, so a 4'0" body filled half the pixels and every rep looked half as big.
3. Fixed-stud bar clearance on the bench (0.28) and row (0.3): bigger share of a small body.

### Fix (MachineClient, v3377)
- `bars.kitScale` / `bars.setKit`: on deadlift and row, the plates and bar get thinner and smaller across the bar (radius × height/7'0", min 0.55), keep their length along it, and are back to full size when the lifter leaves. The floor point sinks by gap × (1 − k), so the bar still touches the platform: checked 4'0": plate 1.31, plate bottom 0.27 over floor 0.15, bar 0.93 below knee 1.24.
- Plates added mid-set re-apply the kit (trackPlate marks it dirty).
- Bench/row bar clearance × kitScale. Row back angle 42-48° → 54-60° (a real bent-over row).
- Lift camera: standing lifts pull the zoom in to fit the body once; you can zoom back out.

Remaining gap: bench at 4'0" (18%) and row (11%) are still a few points under 7'0": the kid avatar's torso is thicker relative to its height (muscle widths don't scale with height), so the chest/ribs end point sits higher. All lifts are still under the real target by 3-7 points at every size (shared, not size-related).

### Top gym games (play study, 9 Dec)
[[2026-12-09 Gym games played - HUD, reps, bodies, store, rebirth]] section 2: 5 of 6 top gym games show FULL range (bench chest → lockout, deadlift ~40% body drop, curl hang → shoulder, pull-up dead hang → chin over bar); only Muscle Legends is as small, hidden behind big popups. ~0.6-0.8 s per rep. So our next step is pushing every lift up to the real targets above (we're 3-7 points short at every size), not only matching sizes.

## Hold 2 (9 Dec, v3394): full reps like the top gym games
Founder targets at every size: bench >= 23%, row >= 20%, curl >= 22%, deadlift >= 26%, tempo up ~0.5 s / down ~0.6 s.

| Lift | 4'0" v3377 | 4'0" v3394 | 7'0" v3377 | 7'0" v3394 |
|---|---|---|---|---|
| Bench | 18% | **23%** | 22% | **24%** |
| Deadlift | 23% | **27%** | 25% | **27%** |
| Barbell row | 11% | **21%** | 14% | **27%** (16% straight up, the rest toward the body) |
| Dumbbell curl | - | **29%** | - | **32%** |
| Squat | 25% | 25% | 25% | 25% |
| Overhead press | 29% | 29% | 31% | 31% |
| Leg press (feet) | - | 13% | - | 15% (joint angles 6 -> 102 deg knee; real sled travel ~25%: NOT fixed) |

Changes: bench locks out straight over the shoulders, touches the bottom of the pecs; row back 75 deg (bottom) -> 50 deg (top); kid barbell `kitScale = (scale/1.4)^1.3 * 0.88` (min 0.4: 7'0" plates 88%, 4'0" 43%); the drive half 0.35 -> 0.45 s (a rep ~1.05 -> ~1.15 s: about 9% fewer reps a minute); the lift camera fits ~2.1 body heights (min 8) and LiftFramingClient lifts the lifter above the bottom plate strip (up to 18% of the screen on a phone).
Frames: [[rom_frames_v3394.jpg]] (rom_2026-12-09/, PC + phone, bottom | top).

## Hold 3 (founder decisions on v3394; saved v3405, NOT published)
| Lift | Target | 4'0" | 7'0" |
|---|---|---|---|
| Bench | >= 23% | 23% | 27% |
| Deadlift | >= 26% | 27% | 27% |
| Row | >= 20% | 21% | 34% (vertical ~15%) |
| Curl | >= 22% | 29% | 32% |
| Squat | as now | 25% | 25% |
| OHP | as now | 29% | 31% |
| Leg press | ~25% | ~23% | 24% (knee 130 deg; 135 deg = 25%, knees too tight to the chest, kept 130) |

- **Tempo pay:** `Gains.TempoScale = 1.15 / 1.05` (x1.095) on EXP per rep, coins per rep (with a carry so small coin values don't round away), trainer gains, candy-cane rep count. Long rep quests cut by ~1/1.095 (120->110, 200->180, 100->90 daily). Short quests (5-50), tutorial counts, Legend quests and 500/1000 rep titles left as they are. plate_pace_sim tables identical.
- **Camera:** zoom = standing height (0.89 + 4.21 x BodyHeightScale) x 2.1 (phone 1.8), clamped 6-14, held 0.6 s with a token; front-first angle order (the camera picks the open angle most in front of the lifter). Phone: the plate strip now counts from 72% of the screen height (it floats above the bottom), so the lifter rises over it.
- **Phone results (FOV 70):** 4'0" deadlift body 38% of the screen height at lockout, front view, above the strip; 7'0" 42%.
- **Found:** the camera FOV stayed 38 after the intro cutscene (IntroCutscene fov 38) in one run: everything looked 2x zoomed. Not fixed here (reported). Leg press phone camera puts a plate in front of the lifter (follow-up).
Frames: [[rom_frames_v3405.jpg]].

## Hold B results (9 Dec, v3474)
| Lift | Before | After |
|---|---|---|
| Pull-up | chin 0.54 under the bar (6'0") | chin 0.03 over at 4'0" (rise 0.85 × arm), body travel 30% |
| Leg press | feet 22% of height | 25% (knee 140°) |
| Deadlift | bar travel <26% | 29% |
| Squat | shallow | ~parallel, bar 67° across the view |

