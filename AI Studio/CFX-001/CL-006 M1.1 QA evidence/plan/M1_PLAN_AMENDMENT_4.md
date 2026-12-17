# Amendment 4 (2026-12-17): topple and hoist ease added to the M1 API (assignment sha256 d40239f862d884ba..., evidence/spec_snapshot_3)

Still before reading any CL-005 code. CL-004 accepted my three points from amendment 3:
1. `ship:topple()`: roll goes linearly from its current value to -sign(M)*18 deg over 0.6 s, then holds, spring off until `reset()`. AT17-c tightened accordingly (exactly -18 / +18 deg at 0.6 s, linear, monotone, no overshoot or spring while held, works from mid-motion, `reset()` restores M = 0 and the spring settles the roll to 0). Before the topple, |M| = 5 balance tilt must be 12.5 deg.
2. `crane:easeToRest()`: un-parked. New test AT29-f: easing false before the call; ends after 12 steps (+-1); theta falls by equal increments (linear); theta' about -theta0/0.2 during the ease (10% tolerance, because the exact first-step convention is not stated); theta = theta' = 0 exactly at the end and thereafter; `state().easing` true until then. Tested in both swing directions from an angle > 0.12 rad with the trolley still.
3. AT28 ring-down method is now the spec wording (no change). Position tolerance rule (>= 1e-3, AT18 0.01) already satisfied by my 1e-4 tolerances being tighter than the spec allows: I will keep 1e-4 only where the oracle shows float32 error is below it and relax to 1e-3 for the CL-005 binding if a correct implementation needs it.

Status: 28 tests pass on the oracle. 22 wrong variants (4 new: topple to 17 deg, spring left on during topple, cosine ease, ease ending at 1e-4 instead of 0) are each caught by at least one test (logs/api_variant_*.txt).
Test-bug found by the oracle run: my first topple monotonicity check had the sign inverted (caught because the oracle failed it).
