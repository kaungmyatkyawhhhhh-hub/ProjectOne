# Gene body offsets (batch-3 hold #3, north-star). Prepared offline, 10 Dec 2026
Source: `GYM ARC/2026-12-10 Gene rework - study + design.md` section 2. Applied after dup-systems' gene config (batch-3 #1); gene ids are matched to its config at the hold.

## Real MuscleRig names (checked in Studio)
- Muscle ids: UpperChest MidChest | FrontDelts SideDelts RearDelts | Lats Traps Rhomboids LowerBack | Biceps Triceps Forearms | Quads Hamstrings Glutes Calves | Abs Obliques. Groups: Chest, Shoulders, Back, Arms, Legs, Core.
- Size: `currentShown(self, id)`: per-muscle multiplier, the same way TITAN (+10%) and the pump (+6%) work, with the cap scaled.
- Veins: `veinFor(self, id)`. Geometry only (raised veins, no colour channel).
- Style from the player: `MuscleRig.StyleFrom(source = Player)` reads attributes (Overgrow precedent). The gene comes in as `style.gene` from the Player attribute `Gene` (the server sets it; post-hof's tag needs the same attribute). If dup-systems names it differently, follow its name.
- Width: server `BodyService` line ~349, `factors.shoulders *= Genetics.ShoulderWidth(frame)`. The gene's shoulder width multiplies in there. It shows from GS1, like the old frame.

## Rules
- One offset per gene per muscle, multiplied by the fill ramp r = clamp((F - 0.10) / 0.45) on that muscle's drawn look F (barely at GS1 F 0.10-0.22, ~0.7 by GS4 0.43, full from 6'0"/A1 0.55).
- Veins from GS4 (F >= 0.38) only.

## Offsets (extra size at full ramp)
| Gene | Shape offsets | Width | Veins (GS4+) |
|---|---|---|---|
| Baseline | none | - | - |
| Dense Chest | UpperChest, MidChest +4% | - | - |
| Sturdy Legs | Quads +4% | - | - |
| Peak Biceps | Biceps +8% | - | - |
| Wide Clavicles | - | shoulders x1.05 | - |
| Washboard | Abs +8%, Obliques +4% | - | - |
| Wide Lats | Lats +10% | - | - |
| Tree Trunks | Quads +10%, Calves +8% | - | - |
| Barrel Chest | UpperChest +8%, MidChest +10% | - | - |
| Fast-Twitch | arm + leg muscles +6% | - | - |
| Silverback | Traps +12%, Lats +6%, Side/RearDelts +5% | - | - |
| Mesomorph | all +4% | - | - |
| Titan Frame | Lats +8%, SideDelts +6% | shoulders x1.10 | - |
| Freak Density | all +5%, Chest + Arms +8% | - | 0.25 |
| Myostatin Deficiency | all +8% | - | 0.30 (raised; no gold colour) |
| Celestial Genome | all +6% | shoulders x1.10 | sheen: skin 12% toward #FFF1C9 from GS4 |

Monster veins stay up to 1.0, PUMPED 0.4, pump veins 0.35, so gene veins never top them.

## Update after the Contract (c0548e02): built on its exact fields
- `style.gene` = Player attribute `Gene` (server). `Genetics.GeneById[id].body[group]` (0..1) x GENE_BODY 0.12 x fill ramp (drawn look 0.10 -> 0.55) multiplies the size in `currentShown`. Strength 1 = +12%.
- `veins` -> 0.25 from GS4 (drawn look >= 0.38); `goldVeins` -> 0.30 (still skin-coloured: the vein channel is geometry only).
- `sheen` -> skin 12% toward warm white-gold from GS4: done at the hold through the skin repaint (`skinKey = nil`), after checking how StyleFrom refreshes on a `Gene` change.
- Width: nothing for north-star. The gene's `frame` goes through the existing `Genetics.ShoulderWidth(frame)` in BodyService (dup-systems sets `genetics.frame`).
- The per-gene table above is replaced by the Contract's `body` values.
- Draft edits: `edits.json` (applies after the batch-2 pump veins).
