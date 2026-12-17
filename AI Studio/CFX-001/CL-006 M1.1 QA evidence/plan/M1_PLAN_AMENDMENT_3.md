# Amendment 3 (2026-12-17): rebinding to the fixed M1 API (assignment §5b, sha256 92e30baa10e4e45e...)

Written before reading any CL-005 code. CL-004 fixed the M1 public API and answered my six questions in assignment §5b; I re-snapshotted the assignment and decision log in `evidence/spec_snapshot_2/` (hashes in `spec_snapshot_2.sha256`).

1. **Tests rewritten against the API** (`tests/m1_api_tests.luau`, 27 tests, runner `tests/run_m1.luau`). The first draft (pure-maths oracle, 23 tests) is kept in `superseded/` as evidence, not used. Expected values still come from the spec and my own maths. The independent oracle of the API is `ref/OracleAPI.luau`.
2. **No theta setter in the M1 API.** AT28 "release from theta = 0.1" is therefore done as a ring-down: a short trolley move excites the swing, then the period is measured between successive positive peaks with the trolley still (amplitude about 0.2, linear regime). The 0.1 start is not reproduced; the period of the linear regime does not depend on amplitude (the analytic 3.120/2.740 values used). The clamp test pumps the swing with alternating targets because it cannot set theta.
3. **Hoist ease is not testable in M1.** The ease (theta' = -theta0/0.2 during it, both zero at the end) has no Crane method in the M1 API, so my AT29-e hoist test from amendment 2 is parked for M2 (Machine). It is not run and not claimed.
4. **Interpretations made for lack of detail** (each is flagged to CL-004):
   - S10: the topple (|M| >= 5, roll to -sign(M)*18 deg over 0.6 s) is not in the M1 API list. My AT17-c only requires the right direction (clockwise for M>0) and at least 12.5 deg at M = 5, and records what Ship does.
   - Wobble: added after the spring or to its target is not stated; the amplitude test accepts 0.3 to 0.7 deg for |M| = 3 and 4, none at |M| = 2.
   - Bob lives in the ship-local frame (inside the rotation) per the §5 Ship-pose formula; the reference slot formula in AT18-b matches that.
   - Lune CFrame positions are float32, so position tolerances are 1e-4 (my first draft used 1e-9, which no correct implementation can meet; the oracle caught that).
5. **Harness validation:** 27 tests pass on the oracle; 18 deliberately wrong variants are each caught by at least one test (logs `logs/api_variant_*.txt`). Two things the tests do not catch by design: a bob amplitude of 0.3 still leaves the steady clearance >= 2.0 (AT31 passes at 2.017), and AT31's transient figure (1.76) is informational (crane is empty then, per CL-004).
6. **AT31 numbers from the oracle** (bind to Config when CL-005's arrives): lowest carried corner 26.902, steady stack top 24.735, clearance 2.167 (steady), 2.025 (literal AT31 parameters), 1.76 including the landing transient (informational).
