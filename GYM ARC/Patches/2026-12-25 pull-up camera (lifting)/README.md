# Pull-up bar: camera inside the body, "0" instead of "BW" (25 Dec 2026)

Found in v4994 by onboarding. **Prepared offline, not in the game, not played.**

## 1. Camera inside your own body from about size 13
- The pull-up is the lift where the whole body rises on its root, but the point the camera turns round stays with the root. A big chest then covers that point.
- Roblox's camera (`Popper.lua`) takes the chest for a wall. Once inside it stays: a part that lay between the camera's last place and its goal is a hard stop. That is why turning collisions off for 0.7 s cured it for good.
- **Not known:** Roblox skips your own character and everything joined to its root, so both must miss here. `check.luau` prints what is needed. Suspect: its list lost the character after a respawn.
- **Fix:** `OwnBodyCameraClient` (new, StarterPlayerScripts). While a machine holds you, your own chest, hips and head don't collide, on your screen only. Works whatever made the two rules miss. Camera, zoom and server untouched.
- Off switch: ReplicatedStorage `OwnBodyClear` = false.

## 2. "0" at the top
- "BW" is the tier's label. After a visit the plate rack leaves a total of 0 on the machine, and the hidden card writes that number over the label. `LiftSoul` copies the card.
- **Fix:** one line in `LiftSoul`: a 0 with no unit (or lb) shows "BW". Bars never weigh 0.

## Files
- `patch.luau`: MODE "dry", "apply", "undo". Apply needs the new script's text in `_G.OWNBODY`.
- `check.luau`: Play, client, 3 s after E. Sizes 0, 1, 13, 25; both racks; again on the second visit. Run it before the patch too: it must FAIL at 13.
- `test.luau`: `lune run test`, 10 of 10.
