---
tags: [gymarc, map, materials]
created: 2026-12-15
---
# GYM ARC: material pass (main gym), 15 Dec

Part of the late-night premium look (see [[2026-12-14 Progression replan]], "The look of World 1"). Skill: roblox-custom-textures. Saved as v4006. Not published.

## Study
- MaterialService already has about 60 of our variants (`GA_*`).
- The big surfaces of the main gym already carry them: TrainingRubber floor, CeilingMatte, RoofMembrane, StandingSeam cladding, CharcoalBrick / DarkBrick walls, PowderCoat / PaintedSteel beams.
- The machines are fully PBR: PaintedSteel frames, BrushedMetal, Vinyl pads, RubberGrain, TreadPlate, Knurl.
- So no new texture maps were needed. The gaps were smaller untextured parts, broken variant pairings, the flat zone mats and the walkway spine.

## Changes
Scope: `Gym`, `Town.MembersGym`, `Town.VipGym`, `ProGym`.

1. **Rule sweep: 1,098 parts.** Every part was skipped if it already had a variant, transparency, reflectance (glossy plates), a texture, a SurfaceAppearance, a gui or a decal, or sat in Xmas / sign / poster folders.

   | From | To | Parts |
   |---|---|---|
   | Dark Metal | GA_PowderCoat | 538 |
   | Light Metal | GA_BrushedMetal | 64 |
   | DiamondPlate | Metal + GA_TreadPlate | 74 |
   | DiamondPlate, near-black | Metal + GA_PowderCoat | 64 |
   | Small Rubber | GA_RubberGrain | 247 |
   | Wood | GA_Walnut | 78 |
   | Concrete | GA_CastConcrete | 14 |
   | Leather | GA_Vinyl | 11 |
   | Fabric | GA_Canvas | 3 |
   | WoodPlanks | GA_PlatformOak | 1 |
   | Slate | GA_CharcoalStone | 2 |
   | Brick | GA_DarkBrick | 2 |

   A dark SmoothPlastic → powder-coat rule was tried and reverted: it hit bench holes, plant pots and marker parts.
2. **Base mismatch fix: 63 parts.** They were SmoothPlastic with GA_BrushedMetal (a Metal variant), so the variant never rendered: cable tower selector rods, the DB curl edges, the hack squat toe lips. They are now Metal.
3. **Zone mats (4, colour #34322f kept): plain Rubber → GA_TrainingRubber.** GA_GymRubberTile turned them near-black (`zonemat_gymrubbertile_black.jpg`). TrainingRubber reads as warm dark rubber tiles next to the floor.
4. **Walkway spine → GA_PolishedConcrete** (queued item).

## Undo
- `require(ServerStorage.Tools.MatPass15Dec).Undo()` puts every part back.
- The old material and variant are in the attributes `MP15_Mat` / `MP15_MV`: 1,166 parts.

## Checked / not checked
- Checked: Edit shots of the bench area, platforms, leg presses, zone mat and spine (`Screenshots/matpass_2026-12-15/`).
- Not checked: graphics level 1 in Play (the zone mats use the floor's own variant, which was fine at g1 before), and a phone screenshot.
- Not in scope:
  - colours: grey machine frames vs "matte black" and the gold floor lines are the power-rack / gold-cut step;
  - Town streets, backdrops and Christmas decor.
