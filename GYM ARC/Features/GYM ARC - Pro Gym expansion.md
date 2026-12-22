---
tags: [gymarc, feature]
status: built
---
Back to [[00 GYM ARC Home|GYM ARC Home]]

# GYM ARC - Pro Gym expansion

State as of 23 Oct. Built 22 Oct ([[2026-10-21 GYM ARC Prompt - 36 Pro Gym expansion heavier machines|prompt 36]]); rearranged and lit 23 Oct.

> **Since 14 Dec (v3796) the Starter Gym and Pro Gym are one hall, "GYM ARC", with every machine open from the start** (see [[Current State]]). Below is the Pro Gym as of 23 Oct.

## As of 23 Oct
- Opens at **Growth Spurt 3** (was 2); players who had trained there at Spurt 2 keep it.
- ONE hall, 40 studs longer to the east than the old gym (new part `ProGym.ShellEast`); the wall between the rooms is gone. Way in under the GYM ARC PRO neon sign.
- Every machine is a real Pro machine (Pro tiers, +10%, `Gym = "Pro"`).
- **Light and look (prompt 58, newest; [[2026-10-23 GYM ARC Pro Gym lights and Powerlifting Gym]]):** white light everywhere (gold only as metal trim), white linear ceiling fixtures, LED under the mirror, spots on ELITE / stretch, a slight cool colour; no reception desk (bench + plants). East and front walls floor-to-ceiling glass onto a valley city (client-side backdrop, lit at night); canopy + white-lit PRO GYM sign outside. Builders `ProGymLights`, `ProGymValley`, `ProGymCity`; backup `ServerStorage.ProGymBackup_23Oct_b`.
- **PRO look on machines:** black satin, gold accents, chrome bars, gold-stitched pads, PRO badge, gold plates, "PRO" in gold on the sign; underglow soft white (was gold before prompt 58).

## Zones (one hall; main aisle ~14 studs, others ~8-10)
- **ENTRANCE** (by the Starter Gym door): black + gold PRO GYM sign wall, bench, water fountain, plants (prompt 50 had a reception desk here, removed by 58). PRO RECORDS board above the front windows.
- **CARDIO:** front row facing the street windows, TVs above: 4 Pro Treadmills, bike, rower.
- **MACHINES** (one row): LEGS, BACK, ABS. 2 Hack Squats, 2 Leg Presses, 2 Deadlifts, Pull-Up Bar, Barbell Row, Crunch Bench.
- **FREE WEIGHTS** (west back, facing the mirror wall): 2 Pro Flat Benches + 1 Incline, 3 Pro Squat Racks + Overhead Press, 8 Pro dumbbell spots on 2 racks, plate trees, chalk bowls.
- **ELITE** (east back, under a GYM ARC mural with our flexing-arm and dumbbell icons): 11 sub-muscle machines (Shrugs, ReverseFly, LateralRaise, BicepCurl, TricepPushdown, Dips, LegCurl, CalfRaise, HipThrust, CableWoodchop, HangingLegRaise), in rows shoulders / arms / legs / core.
- **STRETCH** (east mirrors): stretching mat, gold yoga mats, arm wrestle table, towel rack.
- 7 black + gold zone signs (CARDIO, LEGS, BACK, ABS, FREE WEIGHTS, ELITE, STRETCH); black rubber mats with thin gold lines; dark polished aisles. 35 gold-rimmed hanging lamps (4 cast shadows) from prompt 50.
- Gym-goers' pose / chat / rest / water spots moved with the layout. Parts 3,079 -> 3,101.

## Pro machines (`Config/Machines`)
- A copy of every starter machine (`ProFlatBench` ...; `base` = the starter id, so quests, gear perks, rivals and spotting count it as that machine) and a Pro dumbbell rack (spots with `DumbbellSet = "Pro"`, picker titled PRO DUMBBELLS). Same exercise and animation, chrome + black + gold look, copies of the starter models (no new meshes; about 650 parts, streaming loads them only nearby).
- **Tiers** start at the starter top and go 8 tiers up (`Machines.ProProgression`: EXP x8.2 to x21.7, +15% a tier like the starter's top; levels 95 to 178):
  - bars 315 to 455 (steps of 20; 435 = 55+55+55+25+5 a side), squat / deadlift / sleds 455 to 665 (steps of 30), bodyweight +100 to +205, dumbbells 100 to 150, treadmill 13 to 20 mph.
- **Locked below its first weight:** a Pro copy needs the starter top's level (95) on its main muscle; until then it says "Pro Flat Bench starts at 315 lb. Needs Chest level 95: train on the starter machines first."
- **+10% gains in the Pro Gym** (`Machines.GymGains`, new: the plan's "+10% per gym") on every Pro Gym machine (the sub-muscle machines too).
- Starter machines unchanged.

**Starter tops they continue from:** Flat / Incline Bench, Overhead Press, Barbell Row 45-315 lb; Squat Rack, Deadlift, Leg Press, Hack Squat 45-455; Pull-Up Bar, Crunch Bench bodyweight to +100; Treadmill 2-13 mph; dumbbells 10-100. 12 tiers each, uneven steps (20-40 lb on bars, 5 bodyweight, 5-15 dumbbells).

## Pacing (owner's OK needed if he disagrees)
The heavier Pro tiers made Growth Spurts 5 and 6 about 15% faster (39 and 37 min instead of 45). Like on 14 Oct (free weights), their goals were retuned with tests/pacing so they take ~45 min again: **Spurt 5 goal 164 -> 191, Spurt 6 goal 178 -> 216** (`Config/GrowthSpurts`). Spurts 1-4 unchanged. If you'd rather keep the faster late spurts, put 164 / 178 back.

## Window view and far city (prompts 62, 62b)
- [[2026-10-23 GYM ARC Powerlifting front and Pro Gym view]], [[2026-10-23 GYM ARC Far city and valley ground]].
- The valley city recoloured (brick, sandstone, terracotta, cream, glass towers), a taller middle skyline and hills on the horizon (`tools/builders/ProGymCity`, backup `ServerStorage.ProGymCityBackup_23Oct_p62`).
- Inside the gym the haze thins (Atmosphere 0.3 -> 0.12 density) so the city reads clearly (`GymMoodClient`).
- Away from the Pro Gym a cheap far city shows instead of the detailed one (`ReplicatedStorage.Backdrops.ProGymFarCity`, 149 parts: asphalt ground + road grid, dark blocks, window strips lit at night, river, park, hills; builder `tools/builders/ProGymFarCity`, run after `ProGymCity`). `BackdropClient` never draws both.
- Both cities stand 6 studs over the valley floor (y -66) so Roblox's low-detail far terrain never covers their ground.
- `Workspace.ProGym.CliffGreenery`: oaks and cypresses hide the backs of the Main Street buildings; bushes and rocks on the cliff rim.

## Open
- **Owner to decide:** the copies that were starter machines now start at the starter top weight and need the main muscle at level 95 (prompt 36 rule), so below level 95 only the 11 sub-muscle machines and bike / rower work there (before, Spurt 2-4 players could use them). The brief asked for this; the Pro tiers' first level can be lowered if it feels locked.
- A painted mural would need an image (and the owner's OK to upload).
- Not tested: a second player, gym-goer NPCs walking the new aisles, streaming on a real phone, 667x375 and tablet.

## Tested
- 22 Oct, Spurt 3 test save: Pro Flat Bench 355 lb moved to 375; Pro Squat Rack 515 then 545 lb (tier 4 / 8).
- 23 Oct (844x390): clear path from the door; Pro Treadmill 13 mph tier 1/8, Pro Flat Bench 455 lb tier 8/8, Shrugs 315 lb 12/12, all x1.1; no overlaps, no script errors.

## History (23 Oct rearrange, prompt 50)
[[2026-10-23 GYM ARC Prompt - 50 Pro Gym rearrange and makeover]]. Recipe `tools/builders/ProGymMakeover` (commit 1c6fc9f), no game scripts changed. Backup `ServerStorage.ProGymBackup_23Oct`; removed pieces `ServerStorage.ProGymRemoved_23Oct`; 22 Oct expansion's removed wall, trees and bushes in `ServerStorage.ProGymExpansionBackup`.
Before it there were two of everything: starter copies with only the Pro skin in the old hall (FlatBench, SquatRack x2, Deadlift, HackSquat, LegPress, 4 Treadmills, 4 dumbbell spots) and real Pro copies in the new hall; the copies got their Pro ids (FlatBench -> ProFlatBench ...), a 5th treadmill was removed, nothing looked hand-placed.

## Screenshots
![[GYM ARC/Screenshots/prompt50/01_top_before.jpg]]
![[GYM ARC/Screenshots/prompt50/02_top_after.jpg]]
![[GYM ARC/Screenshots/prompt50/03_corner_before.jpg]]
![[GYM ARC/Screenshots/prompt50/04_corner_after.jpg]]
![[GYM ARC/Screenshots/prompt50/05_entrance.jpg]]
![[GYM ARC/Screenshots/prompt50/06_free_weights.jpg]]
![[GYM ARC/Screenshots/prompt50/07_elite_mural.jpg]]
![[GYM ARC/Screenshots/prompt50/08_machines_row.jpg]]
![[GYM ARC/Screenshots/prompt50/09_phone_walk_in.jpg]]
![[GYM ARC/Screenshots/prompt50/10_phone_pro_treadmill.jpg]]
![[GYM ARC/Screenshots/prompt50/11_phone_pro_flat_bench.jpg]]
![[GYM ARC/Screenshots/prompt50/12_phone_shrugs_elite.jpg]]
![[GYM ARC/Screenshots/prompt50/13_stretch_before_fix.jpg]]
