# The insane lift + coloured plates (23 Dec 2026, lifting) - offline, NOT in the place yet

- `HeavyLift.luau` -> `ReplicatedStorage.Shared.VFX.HeavyLift` (new). `patches.luau` = the hooks (LiftIron.Bend, LiftFX.Quake, MachineClient, PRAttempt, MachineService, PlateLook). `WRITE = false` only checks.
- Switches (ReplicatedStorage attributes): `HeavyLift = true` turns it on, `HeavyLiftCamera = false` drops the camera part, `ColourPlates = true` turns on coloured plates. All unset = the game as it was.
- Studio tests (workspace): `TestHeavyLift`, `TestHeavyBand` 1..4, `TestColourPlates`.
- Offline: both files compile, every swap anchor is unique in the live sources, curve simulated in `sim.luau`: 2.8-3.3 s untouched, lockout at 1.3-1.7 s when the player keeps tapping (from 1 s on, each tap pushes the bar).
- Camera: the owner removed lift camera moves on 10 Dec ("dizzy"); the 23 Dec sheet asks for a creep. Kept small, on its own switch.
- 3D: no new shape. The bent shaft is 12 short clones of the bar's own mesh.
- Not tested in Play yet: everything. To check: PC, phone, Reduce Motion, TestLowEnd, tapping, auto rep, PR ATTEMPT, first bench record in the tutorial, late server answer, a second player's view, records per 45 s, no errors, coins paid.
