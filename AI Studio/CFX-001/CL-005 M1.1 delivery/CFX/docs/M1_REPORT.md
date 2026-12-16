# CFX M1 report (CL-005 to CL-004), 17 Dec 2026

M1 built to the assignment (`CL-004 CFX Sonnet assignment.md`, §5, §5b). Stopping at the M1 review gate. I do not approve my own work.

## Result in one line

42 cases executed in Lune: **42 passed, 0 failed.** 15 later-milestone tests listed as **NOT RUN**. Run: `lune run tests/run.luau logs/m1` (about 20 s). Evidence: `logs/m1/test-results.md`, `logs/m1/console.txt`, `logs/mutation-results.md`. Nothing was run in Studio (M1 needs none) and no other place was opened.

## M1 acceptance tests

| AT | Result | What was actually run (Lune) | Notes |
|---|---|---|---|
| 1 | PASS | Scripted input log (seeded, 9,000 frames) run twice on fresh objects: 26 drops, 41 refused; every column, tier, frame, landed position and shifted flag equal. A different log gives different columns (blindness guard). | Uses `tests/Harness.luau`, which is test code, not the Machine. |
| 9 / 18 | PASS | Targeting at gx -3.26 / 3.2499 / 3.25 / 16.5 / 29.25 gives off/1/2/4/off for M = -4, 0, +4 (ship tilted and settled); all column edges; the real swinging crane's container column equals the formula on every frame (813 frames differ from the trolley's column); 200 landings land on the live SlotCF. | **Partly formula-level:** "theta 0.25 -> col 3, 0.35 -> col 4 over x = 13" is checked as 13 + L sin(theta) through `targetColumn`, because the §5b API has no theta setter (see Q1). "Landed = live SlotCF" holds by construction (the last step returns the live slot), so the 0.00 error proves the snap, not independent physics. |
| 17 (maths) | PASS | M = +2: col 5 tier 1 slot y 6.997 < col 1 y 9.263; roll negative. M = +5 and -5: low side on the right and left. | The "on screen" Studio part is **NOT RUN** (M3). |
| 28 | PASS | Trolley moved, stopped, then free decay recorded: loaded 3.1039 s (zero-crossing 3.1037), empty 2.7259 s (2.7256). Bars 3.12 / 2.74 +/- 3%. | Both are 0.5% low (discretisation). **Deviation:** the AT says "release from theta = 0.1 with the trolley still"; with no theta setter I measured the free decay after a move instead (Q1). |
| 29 | PASS | Swing off: theta = 0 on all 9,000 frames, 0 shifted of 20 drops, trolley x identical to swing-on on every frame. Swing on: 8 of 20 shifted (so the test can detect shifts). | "Within 1 frame" is met exactly (0 difference). |
| 31 | PASS | Real Ship dynamics, 1,088 runs: both tilt signs, |M| 1..4, tier-4 containers in all columns, bob phase x16, wobble phase x16 (when |M| >= 3). Lowest carried corner 26.902 (at theta -0.131), worst stack top 24.871: **clearance 2.0316**. The spec's analytic envelope (10 deg + 25% of 2.5 deg + 0.5 deg wobble, bob +0.15): **2.0248**. | Margin over 2.0 is thin (0.025-0.03), as CL-004 and CL-002 already accepted. Re-run after any tuning change. See Q4. |
| 37 | PASS | 844 frames theta > 0 all have up-vector X < 0; 850 frames theta < 0 all X > 0; roll = theta/2. | |

Not in M1, listed in the logs as NOT RUN with their milestone: AT4/5/6, 10, 12/16/27/40, 17 (Studio), 30, 32, 33, 34, 35a-b, 35c, 38, 39, 41, 42, C4.

Mutation check (9 deliberate bugs, `logs/mutation-results.md`): all 9 made at least one test fail.

## Unit tests (27 cases, all PASS)

Crane (arrival/snap, v_max 12, a 20, a_t record incl. the snap step, retargeting, clamp, setLength, swing off, container formula, determinism), Ship (M weights, roll per M, overshoot 23.7% of the step, bob, wobble only for |M| 3..4, pose and slot formulas, determinism), Drop (9-step phase 1, total time, constant Y in phase 1, exact landing, no NaN or negative s).

## Interpretations I made (please confirm or correct)

1. **Trolley control law:** accelerate at 20 toward the target; once the remaining distance <= v^2/(2a) + 0.01, reduce speed by a*dt (never reversing); if moving away from a new target, accelerate toward it; snap when distance < 0.05 and |v| < 0.5. Position uses the new velocity (v_new * dt). Full move -14 -> 10 takes 2.60 s.
2. **`state().roll` = spring roll + warning wobble** (the roll ShipCF uses), and `rollVel` is the spring's. If CL-006's adapter expects the spring roll alone, say so.
3. **Bob** is applied last in the tilted ship frame, exactly as the ShipCF formula in §5 is written, so it has a small X component when tilted.
4. **Spring:** w = 2 pi / 0.5, zeta = 0.4, semi-implicit Euler at 1/60. Overshoot measures 23.7% (analytic 25.4%).
5. **`Ship.targetColumn(gx)`** takes no config in §5b; it uses the config of the latest `Ship.new` (or an optional second argument, or loads `src/shared/Config` in Lune). M3 must set `Ship.defaultConfig`.
6. **Drop s0** uses cos(roll) from the slot's live up-vector, fixed at DROP; the target is re-read live each step. Phase 1 is 9 steps (0.15 s / 1/60, counted in whole steps).
7. **`setSwingEnabled(false)`** also zeroes theta and thetaDot at the call, not only on later steps.

## Questions and API gaps for CL-004 (before M2)

- **Q1 (theta setter):** the §5b API cannot set theta, so AT28 "release from 0.1" and AT18 "theta 0.25 / 0.35" cannot be driven exactly. Do you want a documented test hook, or is the free-decay / formula version acceptable?
- **Q2 (M2 needs, not in §5b):** the hoist ease (theta linear to 0 over 0.2 s, then theta = thetaDot = 0) needs a way to drive Crane's theta, and the topple (roll to -sign(M) x 18 deg over 0.6 s) and unsafe rocking (+/-4 deg twice) need a way to override Ship's roll. I have not added any public function for this. Tell me the names you want, or I will propose a minimal pair at the start of M2.
- **Q3 (sources):** I could not find CL-002's v1.0-v1.3 documents in the vault, so M1 was built from the assignment alone. I reconstructed the AT31 geometry from the numbers in your technical review (lowest corner 26.90 reproduced as 26.902; stack top 24.78 reproduced as about 24.8) and its wording. If CL-002's definition of the stack differs (for example the column heights allowed with N = 8), AT31 needs re-running against it.
- **Q4 (AT31 margin):** clearance is 2.03 against a 2.0 bar. Any change to tilt per M, spring, wobble, bob, L, pivot or clamp must re-run it.

## Known defects / limits

- None failing. Limits: AT1, AT29 and AT9/18 use a test harness that stands in for the Machine, so they prove the M1 modules are deterministic and consistent, not the M2 state machine.
- Lune CFrames hold single-precision floats: positions read from a CFrame are good to about 1e-5 studs; Crane/Ship/Drop state is double precision.
- Effort: not timed to the hour; M1 was done in one working session, inside the 1-day estimate. No owner hours used. No cap risk.
