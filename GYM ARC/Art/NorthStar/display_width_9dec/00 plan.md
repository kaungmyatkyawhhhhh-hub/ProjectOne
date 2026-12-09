# North Star display body: correct width (9 Dec 2026)

Owner (preview of the North Star display character, front view): "the guy here dont have correct width".

## Cause (measured in Play, v3491)
- The stand body `workspace.Gym.NorthStarStand.Mannequin` (FixedBody, "AlterShowcase_00 x1.1") got the golden-ratio
  proportions (PropY attributes) and the x1.1 scale, but NEVER BodyService's widths (`BodyShape.ApplyWidths`, no WidX
  attributes, no FrameWidth/WaistWidth). Players get them on every spawn.
- So its UpperTorso is 2.197 wide = 1.67 x head (1.316), while a live player at 1.2 height is 2.904 = 2.42 x head.
  The stage meshes scale with the body part size (BodyStages scaleOf), so the chest stayed narrow and the arm joints
  sat inside the big delts: the arms looked bolted on outside.
- The shop preview (LimitedShop avatarCopy) clones this same Mannequin, so it showed the same narrow torso.

## Fix (same pipeline as players)
Width factors with BodyService.WidthFactors' own formula on the Mannequin's own build:
s = (BHS 1.32 / 1.1) / (GrowthSpurts h0 48 in / 60) = 1.5; from its MuscleG p = 1.000, m = 0.905; legs keep
Muscles.LegWidthShare (0.586) of the monster widening; frame genetics 1 (none).
- shoulders 1.516, hips 1.528, arms 1.431, legs 1.356, depth 1.428 (rounded to Step 0.002)
- `BodyShape.ApplyWidths(Mannequin, factors)` in Edit once (attachments and Motor6D C0/C1 move out with it, so
  the arms hang from the wider shoulders), + FrameWidth / WaistWidth attributes as BodyService sets them.
- Expected: torso 2.197 -> 3.33 = 2.53 x head.

Checks: front + 3/4 before/after of the stand and the shop preview, side by side with a live player body.
