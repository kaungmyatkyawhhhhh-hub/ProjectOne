# First minute effects (vfx-lead, 26 Dec)

**Offline. Nothing in the game, nothing uploaded.** For the first update after the publish (owner: "Yes, build it"; plan: `Progress/2026-12-25 New first minute (design).md`). The drawing `first_minute/effects sketch.jpg` is in the shared notes folder (bodies in it, so not in this vault).

| File | What |
|---|---|
| `FirstMinuteFX.luau` | new module, goes to `ReplicatedStorage.Shared.VFX.FirstMinuteFX` |
| `growth_edits.luau` | 7 small edits to `Shared.VFX.GrowthFX`, off for everyone without `first = true` |
| `check.luau` | `lune run check.luau`: 3 modes (normal, weak phone, Reduce Motion), 3 cameras |
| `draw.py` | draws the sketch from the numbers `check.luau` writes |

## For lifting: one call per moment
```lua
local FX = require(Shared.VFX.FirstMinuteFX)
FX.Warm()                                              -- while PLAY waits for the bench (yields: use task.spawn)
FX.Rep(character, { n = 1, coins = paid, good = true })  -- at the TOP of every rep, n = 1 to 10. Before the server answers: leave coins out
GrowthFX.Play({ first = true, onGrow = function() ... end })
FX.NedLoses(character, ned, { coins = paid, counter = coinPill, onCoin = function(i, of) ... end, done = function() ... end })
FX.Clear()                                             -- walked off for good, or the first minute is over
```
- `Rep` finds the bar by the two hands. If the real sleeves are known, pass `left` and `right` (Vector3). It works on any machine.
- **Growth: stand the player up first** (off the machine, on the spot). GrowthFX already hides the HUD, waits for the server, can be skipped and puts everything back when something goes wrong.
- `onCoin` counts the number up; `done` always comes, exactly once, also when the player leaves in the middle.
- Not in here: sounds of the rep, "1!", camera push, Ned's slump, the button.

## For onboarding: the switch
LocalPlayer attribute **`FirstMinute` = true**. Without it every call does nothing and GrowthFX plays as today. Another name is one line (`FX.On`).

## For money: honest coins
Coins are only drawn when `coins` is a number above 0: pass what the server really paid. How many are drawn is capped (10 on rep 1, 24 on the floor, half on a weak phone).

## What it looks like
1. **Rep 1** (0.7 s): glint, sparks, steel chips and dust from both ends of the bar, always outward; coins hop, bounce and stay lying by the bench; a real light at both elbows. Reps 2 to 10: 14 pieces growing to 28, never as big as the first (36).
2. **Growth** (3.4 s after the gold figure): your grey old self steps out of you, dust, sparks and two gold rings go outward; at 0.75 s the camera moves in from the belt up; BEFORE and NOW!, gold dust rises behind the new body. No text about height, no white screen; one soft rise of light.
3. **Ned** (about 1.9 s): a puff at his feet, three little stars turn over his hair, coins hop to you, then they and the ones by the bench fly into the counter.

Reduce Motion: no spinning, no sliding, no camera move. Weak phone: half the pieces.

## Must be true first: size 1 has to look bigger than size 0
Measured on the real in-game pictures of 25 Dec (same spot): size 1 is **NARROWER** than size 0. Side by side under BEFORE / NOW! the player would look smaller. **Do not switch the growth part on before bodies has changed that** (their part of the plan). This module shows the real bodies and does not cheat.

| In pixels, same scale | Size 0 | Size 1 |
|---|---|---|
| Widest point (over the arms) | 175 | 162 |
| Shoulders | 144 | 149 |
| Height | 270 | 273 |

The stock arms of size 0 hang further out and are thicker below the elbow. Measured on hand-drawn outlines, so a few pixels either way.

## To look at in Studio (can't be proven offline)
- `growth_edits.luau` was fitted on a copy of 24 Dec put together from two reads. Check the fit on the live source first.
- Directions of the flat dust and sparks (`SpreadAngle` 4 / 180 out of Front): must run along the floor, all round.
- The coin window (8 x 8 picture sliding in a clipped BillboardGui), at graphics 1 and on a phone.
- All pictures load (they belong to other accounts), Highlight on the old self at graphics 1, the old self keeps its shapes and pose.
- The real lift camera: is the face free, are the coins seen.
