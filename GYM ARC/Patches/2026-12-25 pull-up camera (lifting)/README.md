# Pull-up bar: "0" instead of "BW", and the camera inside the body (25 Dec 2026)

Found in v4994 by onboarding. **The BW line is in the game since v4997 (saved, not published). `OwnBodyCameraClient` is not. 26 Dec: the camera cause is found, fixed in v5020, see section 3.**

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

## 3. Camera pulled in to 4 studs: cause found (onboarding, 26 Dec, v5018), fixed in v5020
- **Played by onboarding:** 12 of 12 tries pass (zoom 8.0 or more, bar 5.5 studs or more away), camera pointed before E, sizes 0, 13 and 25, main and Members bar, phone and PC. Six directions: 0, 15, 90, 180, 270, 345. All 12 pull-up machines have a `Bar`.
- **Not played yet (after the publish, FreshPlayer is off until then):** the other directions, the Pro and VIP bars, and whether the turn shows as a short jump at the start.
- `Art/LiftCamera/LiftView.luau` in the vault is still the text from before this patch; `turn_test.luau` needs it that way.
- **Cause:** when you look along the bar, the bar's own `Post` stands 3.9 studs behind you. Roblox's camera zooms in to stay in front of it (5.9 to 4.0) and the bar fills the screen. 10 of 12 directions are fine.
- **Fix, one script: `ReplicatedStorage.Shared.LiftView`.** Get on while looking within 25 degrees of the bar: the camera turns once to 45 degrees off it (near side first; the other side or end when a wall is there), same tilt, same zoom. After that it is the player's own. Applies to every machine with the pull-up pose, axis read from its `Bar` part.
- **What stays:** a player who turns the camera along the bar while hanging still gets the close view (owner, 10 Dec: no camera system).
- **Install:** `turn_patch.luau`, MODE "dry" (also lists every pull-up machine and its bar), then "apply". "undo" takes it out. Attribute `LiftView = false` switches all lift views off.
- **Offline:** `lune run turn_test`: the old script fails at 0 and 180 degrees like in the game, the new one passes 12 of 12. A second agent tried to break it: main behaviour held; it found a wrong axis for a bar whose long side is local Y, a wrong length in the report and gaps in the test, all fixed afterwards (the fixes were not re-checked by someone else).
- **Check in Play:** point the camera BEFORE pressing E, for each direction, then `turn_check.luau`. Turning the camera while already on the bar must still fail, that is by design.
- **v4935:** very likely the same view. Our 24 Dec copy of `LiftView` leaves pull-ups alone too. No exact v4935 file here.

## Files
- `patch.luau`: MODE "dry", "apply", "undo". Apply = the BW line only. `CAMERA = true` adds the camera script.
- `trace.luau`: Play, client, once, before the growth. `check.luau`: 3 s after E on the bar.
- `test.luau`: `lune run test`.
- `turn_patch.luau`, `turn_test.luau`, `turn_check.luau`: section 3.
