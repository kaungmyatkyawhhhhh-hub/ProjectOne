# CFX (Dock Stack crane-feel experiment): milestones M1, M1.1 and M2

Pure-Luau core of the crane experiment. Client-side logic only, no Instances, no Remotes, no DataStores, no physics, nothing published. Runs in Lune 0.10.x. M1 scope (assignment §12): Config, Crane, Ship, Drop and acceptance tests AT1, 9, 17 (maths), 18, 28, 29, 31, 37. **M1.1** (CL-004 review of M1) adds `crane:easeToRest()` with `state().easing`, `ship:topple()` and `ship:rockUnsafe()` with `state().rocking`, plus their tests and a tightened AT17 (roll exactly -sign(M) x 18 deg at 0.6 s). **M2** adds `Machine` (ship loop, §7), `Session` (segments, clocks, outcomes, §8), `Recorder` (summary, §10) and `FrameStats` (C4 maths), the D1 fix, and AT 1, 4-6, 9/18, 10, 29 (through the Machine), 30, 33, 34, 35a-b, 38, 39.

## Run

```
cd CFX
lune run tests/run.luau logs/m2        # writes logs/m2/test-results.md and .json; exit 1 on any FAIL
```
Lune comes from rokit (`rokit add lune-org/lune`); run it from a folder whose rokit manifest lists it, or call the installed `lune.exe` directly.

## Layout

```
src/shared/Config.luau          every §5 number (plain table; Config.copy() for tests)
src/client/Core/Crane.luau      trolley + pendulum, fixed step 1/60 s
src/client/Core/Ship.luau       M, tilt spring, bob, wobble, ShipCF, SlotCF, targeting
src/client/Core/Drop.luau       two-phase drop path
src/client/Core/Machine.luau    ship loop (§7), inputs (§6); owns Session, Recorder, Crane, Ship, Drop
src/client/Core/Session.luau    segments, play clock, cutoff, write-once outcomes (§8)
src/client/Core/Recorder.luau   everything the summary shows (§10)
src/client/Core/FrameStats.luau C4 frame maths
tests/                          TestKit, Harness (M1 scripted drops), Bot (scripted player for the Machine), spec_core, spec_at, spec_m11, spec_m2, run
tools/mutate.py                 optional mutation run (see logs)
docs/M1_REPORT.md               M1 results (kept as delivered)
docs/M1.1_REPORT.md             M1.1 results
docs/M2_REPORT.md               M2 results, open decisions
logs/m1/, logs/m1.1/            M1 and M1.1 logs (kept as evidence); logs/m2/ the M2 run and mutation run
```

Public API is exactly the §5b list. Everything else is private to its module.

## Notes for readers

- `Ship.targetColumn(gx)` has no config argument in the §5b API. It reads the grid numbers from the config of the most recent `Ship.new`; tests also pass a config explicitly. In Lune it can load `src/shared/Config` as a last resort. **The Roblox wiring (M3) must set `Ship.defaultConfig` explicitly and must not rely on that fallback** (CL-004, M1 review).
- Lune's CFrame stores floats at single precision; positions read from a CFrame are accurate to about 1e-5 studs. Crane, Ship and Drop keep their own state in double precision.
- Nothing in M1 needs Studio, and Studio was not opened for it.
- The Machine owns the Crane: on Retry it replaces `machine.crane` with a fresh one. The M3 wiring must read `machine.crane` (and `machine.ship`) every frame, never keep its own reference.
- Tests move the mocked clock by assigning `machine.session.clockTicks`; there is no other test hook. `machine:fingerprint()` and `machine:snapshot()` are read-only views.
