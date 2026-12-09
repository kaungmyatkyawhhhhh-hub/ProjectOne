# Growth every set: patch plan (ON HOLD, founder 9 Dec: bug-fix publish first)

Ready to apply in one Studio hold. Nothing is in Studio yet.

## 1. ReplicatedStorage.Shared.BodyStages
- Constants: `ONE = Vector3.one`, `INBETWEEN_MAX = 0.75` (the HYSTERESIS band past halfway), `SWELL_UP, SWELL_DOWN, SWELL_AMP = 0.15, 0.3, 0.06`.
- `between(region, index, look)`: the neighbouring stage in the direction of the look, and `t = clamp((look - s.g) / (n.g - s.g), 0, INBETWEEN_MAX)` (skip broken or missing stages).
- `fitOf(state, key)`: returns object, mul, shift.
  - mul = (next.size / this.size)^t per axis;
  - shift = (next.center - this.center) * t;
  - times the swell `(1 + A*k, 1 + 0.35*A*k, 1 + A*k)`.
- `place(self, part, body, object, scale, mul?, shift?)`:
  - Size = MeshSize * flareSize * mul;
  - offset = CFrame.new(shift * scale) * offsetFor(...).
- Update:
  - state.target = the region look;
  - with no anim running: state.shown = look, and a re-fit when it moved > 1e-4 (or the body size changed);
  - the static CFrame line uses fitOf's shift.
- `BodyStages.Swell(self, muscleIds)`:
  - finds the regions whose muscle list holds any of those ids (not "all");
  - sets anim = { t0, from = shown };
  - a module RenderStepped animates those regions: shown eases from → target over SWELL_UP (smoothstep), swell k = sin up / cos down; then the anim clears.

## 2. ReplicatedStorage.Shared.MuscleRig
- `GROWTH_STEP` 0.015 → 0.004. Without that, a late-game set changes nothing.

## 3. ReplicatedStorage.Shared.UI.UIBus
- `UIBus.SetComplete = signal()` (machine cfg).

## 4. MachineClient localLockout
- `if setDone then UIBus.SetComplete:Fire(machine) end`, next to the existing SetComplete sound.

## 5. MuscleClient (own body)
- `held`:
  - a snapshot of myTargets() taken when OnMachine turns true;
  - targetsFor(mine) returns held while it is set;
  - a growthSpurts change refreshes it.
- `release(muscleIds)`:
  - new = myTargets();
  - held = new if still OnMachine, else nil;
  - rig:SetGrowth(new);
  - rig.bodyStages:Swell(muscleIds).
- Called on UIBus.SetComplete (that machine's muscles), and on OnMachine → false with the last machine's muscles, remembered from UIBus.TutorialRep, if reps happened since the last set.

## Checks when it runs
- 4'0" save, before | after shots after 1, 3 and 5 sets (front + side, same camera).
- Measured g per set.
- No pop at the stage swaps.
- Clothing shows no stretch.
- 20 test players: FPS (MicroProfiler, DragonAura-style StepMs).
- LimbStages (forearms, calves) still step: a follow-up if needed.

## 6. Starter body clearly weak (MASTER step 1, Body item 2)
- Reference: Gym League's starters (`gl_bodies`) are soft and round. They have a small belly, narrow, sloped shoulders, thin arms, and the belly sticks out past the chest.
- In fitOf, a `weak` share = clamp(1 - look / 0.3, 0, 1), so it is only there at the very start and fades out as the region grows (this also makes the first sets read as growth):
  - Torso: X × (1 − 0.12w), Z × (1 − 0.05w)
  - Arms: X, Z × (1 − 0.18w)
  - Legs: X, Z × (1 − 0.10w)
  - Waist (belly): X × (1 + 0.06w), Z × (1 + 0.16w)
- Check: a fresh save before | after, front + side, next to `gl_bodies`.
