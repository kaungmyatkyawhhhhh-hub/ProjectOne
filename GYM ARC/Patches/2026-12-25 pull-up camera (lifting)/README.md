# Pull-up bar: "0" instead of "BW", and the camera inside the body (25 Dec 2026)

Found in v4994 by onboarding. **The BW line is in the game since v4997 (saved, not published). The camera script is not.**

## 1. "0" at the top: fixed in v4997
- Played on temporary data: new player first and second visit "BW", size 13 "BW", a 5 plate "5 LB", Undo back to "BW", bench "45 LB".
- Seen in all three Plays, for a new player on the first visit too.
- "BW" is the tier's label. The plate rack writes the total on the bar over it every time it loads (`PlateRack`, line 305 in our copy), and an empty pull-up totals 0. `LiftSoul` copies that.
- **Fix:** one line in `LiftSoul`: a 0 with no unit (or lb) shows "BW". Bars never weigh 0.

## 2. Camera inside your own body: cause NOT known, fix on hold
- 5 of 5 times in the first Play (sizes 13 and 25), 0 of 9 in the next two. So it is not size alone; an earlier version of this note said so and was wrong.
- Roblox's camera (`Popper.lua`) skips your body by two rules: its own list of characters, and "joined to the root of what the camera follows". Both must fail in the same Play.
- Read in our copies of the scripts from 23 Dec, and searched again in copies from 24 Dec: growth cutscene, LiftView, LiftFraming, HeavyLift, the other cutscenes. None takes your character out of the world or replaces it; all hand the camera back to your own Humanoid. Later script changes were not read.
- The picture helper (13:54) only sets see-through values and puts them back. That does not touch either rule.
- **So nothing read explains it.** Standing up does not clear it: in that Play walking was normal (13.7 studs) and the next pull-up failed again.
- **Most likely cause (onboarding, not proven):** in that first Play another session had left a test loop running that set the camera back to Custom whenever it was Scriptable. No other Play had it. Then it was never a fault of the game.
- `trace.luau` records the two rules during the repeat.
- `OwnBodyCameraClient` hides the fault whatever the cause. Install it only if the fault comes back without a helper. (Onboarding repeated it with a real growth and no helper: good, so 0 of 10 since the first Play.)

## Files
- `patch.luau`: MODE "dry", "apply", "undo". Apply = the BW line only. `CAMERA = true` adds the camera script.
- `trace.luau`: Play, client, once, before the growth. `check.luau`: 3 s after E on the bar.
- `test.luau`: `lune run test`.
