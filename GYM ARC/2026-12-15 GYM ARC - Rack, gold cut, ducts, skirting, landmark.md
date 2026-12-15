---
tags: [gymarc, map, restyle]
created: 2026-12-15
---
# GYM ARC: power rack, gold cut, zones/ducts/skirting, landmark (15 Dec)

Map restyle steps 1-3 toward the late-night premium look ([[2026-12-14 Progression replan]]). Saved as v4014. Not published, not Play-tested. Shots: `Screenshots/restyle_2026-12-15/`.

## 1. Power rack + gold cut
- **Power rack** (`Art/PowerRack/build_rack.py`, mesh 98942449809438, 9.2k tris), on all 9 SquatRack / ProSquatRack machines.
  - Rack: 3x3 uprights with hole ladders, top crossmembers, a chrome pull-up bar, J-hooks with UHMW, pipe safeties with pins, two plate pegs, bolted joints, gusseted floor runners with rubber feet, and a GYM ARC badge.
  - Platform: oak centre boards and rubber side mats in a steel edge frame.
  - Kit: `GymAssets.PowerRack`; each machine has a `RackMesh`.
  - The live Bar, plates, NumberFace and SpotPoints are untouched. The old parts are hidden (attribute `PreRackT`), including the Platform model's Base and the old remodel mesh with its yellow caps.
  - Not reviewed: Chrome kept disconnecting, so there is no ChatGPT sheet and no review. Built to a commercial 3x3 rack spec.
- **Gold cut: 505 parts** (old colour in `MP15G_Color`).

  | Parts | New colour |
  |---|---|
  | Machine brass hardware (J-hooks, rails, selector rods, handles, caps) | steel #6B7078 |
  | Overhead-press gold holes | black |
  | Caps and keys | charcoal #1C1E21 |
  | Stitches | #7A7D83 |
  | Zone and dumbbell-spot floor edges (the gold lines) | #4A4F56 |
  | Mirror, print and mural frames, panel trims, inlays, LED strip casings | charcoal #2A2C30 |

  - Kept as the one warm accent or as content: sign lettering and lips, the record board, Coach Dex's sign, the PR bell, the title belt and goal plinth, the champion emblem and crown, VIP marble veins, yellow weight plates, and Christmas decor (gone 27 Dec).
- **Matte black frames:** 633 machine frame parts went from grey (#34363b etc.) to #26282C.

## 2. Zones, ducts, skirting
- **Zones:** mats on GA_TrainingRubber (material pass), and gold edges now calm grey.
- **Ducts:** the 6 box ducts became 42 round spiral-duct segments (`Art/Ducts/build_duct.py`, mesh 91227938124590).
  - Each segment has seams, joint flanges and a hanger band with threaded rods; a drop diffuser sits on every other segment.
  - Matte black. Folder `Gym.Ducts15Dec`; the old box ducts are hidden (`PreDuctT`).
- **Skirting:** a black rubber cove base, 0.45 tall, 18 runs, about 500 studs, on wall faces found by raycasts from inside (`Gym.Skirting15Dec`).

## 3. Landmark: "The ARC"
- A suspended halo over the spine at (0,16,-40), the first thing seen from spawn (`Art/Landmark/build_halo.py`, mesh 88397041109898, 3.4k tris).
- A 16-stud black-steel ring with a white LED channel underneath and a thin brass inner band.
- A double-sided black crest with a brass rim and "GYM ARC" in brass (SurfaceGui), hung from the ceiling by cables. Folder `Gym.ArcHalo`.

## Undo
`require(ServerStorage.Tools.MatPass15Dec)` gives `.UndoRack()`, `.UndoGold()`, `.UndoDucts()`, `.UndoSkirting()`, `.UndoHalo()` and `.Undo()` (materials).

## Not done / not checked
- No outside review of the rack and halo (Chrome kept disconnecting).
- No graphics-1 check in Play, and no phone check.
- The white barbell (the live Bar) was left to the lifting-visuals session.

## Phone colour lift (v4016, lighting session request)
- The lighting session saw near-black silhouettes on phones at graphics 1.
- The benches have no SurfaceAppearance (MaterialVariant meshes coloured by the part), so I lifted the part colours to the phone-safe targets:
  - frames #34373C: bench + rack `Frame`, and the 633 machine frames from the gold-cut step (were #26282C);
  - pads #2A2C30.
- 678 parts plus the kits.

## Floor tone (lighting session: a blind review flagged brown in the wide floor shots)
- The 4 ZoneMats and the dumbbell-zone RubberMat went from warm brown #34322f to neutral #313338 on GA_TrainingRubber (old values are in `MP15G_Color` / `MP15_*`).
- The oak floors (arm room, showroom, rack platforms) stay brown on purpose.

## Floor warm shift (lighting session, v4033)
- The lighting session warmed 111 hall floor parts to match Silver's lighting, including the ZoneMats and RubberMat I neutralised: red +5.5%, blue -9%, same brightness. Old values are in `S1_Color` / `S1_PhoneMidtone`.
- **Rule:** any later floor recolour gets the same small warm shift, so the floors don't drift back to cool grey.
