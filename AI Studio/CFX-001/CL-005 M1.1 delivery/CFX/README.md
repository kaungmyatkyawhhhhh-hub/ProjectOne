# CFX (Dock Stack crane-feel experiment): milestones M1 + M1.1

Pure-Luau core of the crane experiment. Client-side logic only, no Instances, no Remotes, no DataStores, no physics, nothing published. Runs in Lune 0.10.x. M1 scope (assignment §12): Config, Crane, Ship, Drop and acceptance tests AT1, 9, 17 (maths), 18, 28, 29, 31, 37. **M1.1** (CL-004 review of M1) adds `crane:easeToRest()` with `state().easing`, `ship:topple()` and `ship:rockUnsafe()` with `state().rocking`, plus their tests and a tightened AT17 (roll exactly -sign(M) x 18 deg at 0.6 s).

## Run

```
cd CFX
lune run tests/run.luau logs/m1.1      # writes logs/m1.1/test-results.md and .json; exit 1 on any FAIL
```
Lune comes from rokit (`rokit add lune-org/lune`); run it from a folder whose rokit manifest lists it, or call the installed `lune.exe` directly.

## Layout

```
src/shared/Config.luau          every §5 number (plain table; Config.copy() for tests)
src/client/Core/Crane.luau      trolley + pendulum, fixed step 1/60 s
src/client/Core/Ship.luau       M, tilt spring, bob, wobble, ShipCF, SlotCF, targeting
src/client/Core/Drop.luau       two-phase drop path
tests/                          TestKit, Harness (scripted drop simulation, test code only), spec_core, spec_at, spec_m11, run
tools/mutate.py                 optional mutation run (see logs)
docs/M1_REPORT.md               M1 results (kept as delivered)
docs/M1.1_REPORT.md             M1.1 results
logs/m1/                        M1 logs (kept as evidence); logs/m1.1/ the M1.1 run
```

Public API is exactly the §5b list. Everything else is private to its module.

## Notes for readers

- `Ship.targetColumn(gx)` has no config argument in the §5b API. It reads the grid numbers from the config of the most recent `Ship.new`; tests also pass a config explicitly. In Lune it can load `src/shared/Config` as a last resort. **The Roblox wiring (M3) must set `Ship.defaultConfig` explicitly and must not rely on that fallback** (CL-004, M1 review).
- Lune's CFrame stores floats at single precision; positions read from a CFrame are accurate to about 1e-5 studs. Crane, Ship and Drop keep their own state in double precision.
- Nothing in M1 needs Studio, and Studio was not opened for it.
