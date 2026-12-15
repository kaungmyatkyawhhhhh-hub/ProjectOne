# GYM ARC: gym zones, levels and pec deck (plan, 15 Dec 2026)
Owner: the machines are "random stuff like 2 or 3 ab crunch and then like 1 dip and then 4 pull up bars"; Silver's "has multiple levels and also they got the pec deck machines". This plan comes first; moves follow it.

## What is live now (CollectionService "Machine", in Workspace)
| Room | Folder | Machines (MachineId x count) |
|---|---|---|
| Starter hall | Gym.Machines + StarterGym.Props.Cardio | FlatBench 2, InclineBench 2, SquatRack 3, Deadlift 2, BarbellRow 2, OverheadPress 2, PullUpBar 2, CrunchBench 2, LegPress 2, HackSquat 2, DBCurl spots 14, Treadmill 3 |
| Pro Gym | ProGym.ProMachines | ProFlatBench 2, ProInclineBench 1, ProSquatRack 3, ProDeadlift 2, ProBarbellRow 1, ProOverheadPress 1, ProPullUpBar 1, ProCrunchBench 1, ProLegPress 2, ProHackSquat 2, ProDBCurl spots 8 (on the Starter dumbbell racks), ProTreadmill 4 |
| Pro Gym | ProGym.Machines | Dips, HangingLegRaise, LateralRaise, ReverseFly, Shrugs, LegCurl, HipThrust, CalfRaise, BicepCurl, TricepPushdown, CableWoodchop: 1 each |
| Members room | Town.MembersGym.Machines | one of each Starter machine, DBCurl 2 |
| VIP room | Town.VipGym.Machines | Starter set: 2 of the barbell lifts, 1 of the machines, DBCurl 4 |

Out of scope (other worlds or not live): Beach, Gem Mine, North Deck, and the Powerlifting gym plus strongman yard in ServerStorage.FutureWorlds.

## Rule
Zones are by TYPE inside each tier's room, so the tier gating (Starter / Pro) is unchanged. Inside a zone the same machine type stands in one aligned row, evenly spaced (one pitch per zone), in matching counts. Each zone gets a hanging zone sign and a muted floor line (#5C5040). Aisles stay at least 10 studs wide. Extra copies are clones with the same MachineId; the prompt and tutorial code key on the MachineId, not the instance.

## Starter hall (target)
| Zone | Level | Machines (now -> target) |
|---|---|---|
| Bench row | main floor | FlatBench 2 -> 3, InclineBench 2 -> 3, in one row |
| Power pit | SUNKEN 3 studs, wide steps at both ends, oak + rubber platforms, concrete walls, black rail, muted safety edge | SquatRack 3 -> 4, Deadlift 2 -> 4 platforms, BarbellRow 2 (on the platforms), OverheadPress 2 (in racks) |
| Machine row | main floor | LegPress 2, HackSquat 2, **Pec Deck 2 (new)** |
| Bodyweight | main floor, by a wall | PullUpBar 2 -> 3, CrunchBench 2 -> 3 |
| Dumbbells | main floor (DumbbellZone, already tidy) | DBCurl spots 14 (unchanged) |
| Cardio | **MEZZANINE** over the front of the hall, a 12-stud-wide stair, glass rail, looks down on the floor | Treadmill 3 -> 4 |
| Arm wrestling | ArmRoom (unchanged) | tables |

## Pro Gym (target)
| Zone | Machines |
|---|---|
| Bench row | ProFlatBench 2, ProIncline 1 -> 2 |
| Racks | ProSquatRack 3, ProDeadlift 2 -> 3, ProBarbellRow 1, ProOverheadPress 1, Shrugs 1 |
| Cable row | **Cable crossover x2 (multi-exercise)** replaces BicepCurl, TricepPushdown, CableWoodchop, LateralRaise, ReverseFly as single stations; **Pec Deck x2** (Pec Fly + Rear Delt Fly) |
| Leg machines | ProLegPress 2, ProHackSquat 2, LegCurl 1 -> 2, HipThrust 1 -> 2, CalfRaise 1 -> 2 |
| Bodyweight | ProPullUpBar 1 -> 2, Dips 1 -> 2, HangingLegRaise 1 -> 2, ProCrunchBench 1 -> 2 |
| Cardio | ProTreadmill 4 (same row, now on the Pro mezzanine edge) |

Members and VIP rooms stay as small mini-gyms with one row per type (tidy only).

## Multi-exercise machines
- Config.Machines entries get `exercises = { id, ... }`. Each exercise keeps its own muscles and tiers: Pec Fly = MidChest/UpperChest; Rear Delt Fly = RearDelts/Rhomboids; the cable crossover = BicepCurl, TricepPushdown, CableWoodchop, LateralRaise, ReverseFly.
- Pressing the machine key opens SELECT AN EXERCISE: a flat Silver's bracket panel listing each exercise with the player's max. The UI style goes through the inventory/menus session; the poses through the lifting-visuals session.
- Each machine gets a hanging sign: the machine name, a body icon, and its exercises with muscle %.

## Models (Blender skill, Gemini sheets, unbiased 10/10 per model)
Pec Deck; cable crossover; plus the detail pass (goal belt + plinth, sign posts, the tall cable machine), then a sweep of the plain-block props.

## Order
1. Detail-pass models + Pec Deck (reviews).
2. Pit + mezzanine shells (Edit only).
3. Move and clone the machines per this table.
4. Check the tutorial path to the first bench, MachineSignsClient GO TO, and MachineKeyClient.
5. Aerial before/after.
6. Save v####, not published.
