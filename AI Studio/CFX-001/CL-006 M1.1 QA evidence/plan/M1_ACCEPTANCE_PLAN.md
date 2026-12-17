# CFX-001 M1: independent acceptance plan (CL-006)

Written from the specification only, **before reading any CL-005 code**. I have not opened `CFX/src` or CL-005's tests. Frozen on writing; later changes go into a dated amendment file, never into this one.

## 1. Basis
- Specification tested against: `CL-004 CFX Sonnet assignment.md`, SHA-256 `7e85291783fc40da81a86fb3705e2588bcfc7950ebd7c09300caa97e4f8002a3` (revision of 17 Dec 02:42, which folded in CL-002's B2/B3 answers). Snapshot kept in `evidence/spec_snapshot/` with the decision log (`85333475…`) and CL-004's technical review (`484870b1…`). The assignment was revised while I was reading (an earlier read had hash `3f4d8602…`); the only M1-relevant change I noticed is "θ′ = 0 after the hoist ease". If the file changes again I will re-snapshot and say so.
- Precedence (§2): assignment > later documents > earlier. Decision log rows override defaults.
- M1 scope (§12): Config, Crane, Ship, Drop with AT **1, 9, 17 (maths), 18, 28, 29, 31, 37**. Everything else (ATs 4–6, 10, 30, 32–35, 38–42, C4) belongs to later milestones and is **not run** for M1; I will report them as "not in M1 scope", not as pass.
- Mode: Lune only. Nothing here touches Studio, a phone, or publishing. M1 has no Instances (`Core` is pure logic), so no Roblox behaviour is claimed.

## 2. Method
1. **Independent oracle** (`ref/Oracle.luau`): my own implementation of the §5 formulas using plain math, written from the spec, not from CL-005's code. It supplies expected values. It is itself checked against closed-form answers (damped period `T = 2π/√(g/L − c²/4)` = 3.120 s loaded / 2.740 s empty; the §5 targeting table; hand-computed slot heights) so the oracle and the spec agree before either is used to judge CL-005.
2. **Tests state expectations as numbers derived from the spec** (below), not by calling CL-005's helpers.
3. **Adapter layer** (`tests/adapter_*.luau`): the spec names files (§4) but gives no function signatures. Tests call a small `Impl` interface; I bind it to CL-005's modules by reading their *public signatures only* once delivered. Expected values never come from the adapter.
4. **Harness self-validation before use:** run all M1 tests against the oracle (must PASS) and against deliberately wrong variants (wrong period, flipped roll sign, round instead of floor, tilt-dependent targeting, no clamp, swing leaking when disabled, wrong container lean). Each wrong variant must be caught by at least one test. Results go in `logs/`.
5. **Mutation of CL-005's code** (isolated copy, never the original): after M1 passes, break one safeguard at a time and confirm the tests notice. A test that cannot fail does not count.
6. A test with zero checks, or one that does not exercise its stated scenario, is not a pass. Tests I did not run are reported "not run".

## 3. Risk ranking (what matters most for the experiment)
The experiment asks whether a swinging crane is fun, so the **swing physics and what the player sees must be exactly as specified**, and the **drop must land where the ghost said**. Highest risk first:
1. R1 Pendulum sign/units errors (period, damping, a_t coupling, clamp, L switch): the whole experiment would measure the wrong feel. AT28, AT29, AT37.
2. R2 Targeting/landing column errors or tilt-dependence: wrong column breaks the skill measure ("swing-shifted drops"). AT9, AT18, AT1.
3. R3 Ship tilt sign (clockwise for M > 0) and slot position under tilt. AT17.
4. R4 Clearance: the carried container hitting placed containers. AT31 (maths part; AT32 is Studio, later).
5. R5 Determinism (same input log → same result), needed for analysis and reproducibility. AT1.
6. R6 Config discipline: tunables in Config, not hard-coded (§3 rule 5).

## 4. Expected values and tests (derived from the spec)

**AT28 (R1), release from θ = 0.1, trolley still, a_t = 0.** Linearized damped pendulum: ω_d = √(g/L − c²/4), g = 50, c = 1.4. Loaded L = 11: ω_d = 2.0136 → T = 3.1203 s. Empty L = 8.7: ω_d = 2.2928 → T = 2.7404 s. Measure the time between successive **positive peaks** (peak-to-peak) from θ(t) sampled at the fixed step 1/60 with parabolic peak interpolation, over the first 3 periods, tolerance ±3% as specified (I will also record the actual error). Also check: amplitude decays monotonically per peak; never exceeds 0.1 plus numerical slack; θ stays within the 0.6 clamp for large releases (θ0 = 0.6 → no excursion beyond ±0.6).
Interpretation note (not in spec): "peak-to-peak period" is read as time between consecutive same-sign maxima.

**AT29 (R1), SwingEnabled = false.** θ = θ′ = 0 at every step for a scripted trolley path with hard stops and reversals; container center X equals trolley X exactly; "shifted drops" = 0 (landing column always equals column under the trolley at DROP); trolley position/velocity time series identical to the swing-on run within **1 frame** (spec) — I will test for exact equality and report any difference.

**AT9 / AT18 (R2), targeting.** `col = floor((gx + 3.25)/6.5) + 1`, valid for 1–5, with gx = containerWorldX − O.X. Table (exact): gx −3.26 → off; 3.2499 → col 1; 3.25 → col 2; 16.5 → col 4; 29.25 → off. Add boundaries on every column edge (±3.25 + 6.5k, ±1e-6) and the ends (−3.25 → col 1? computed: (0)/6.5 = 0 → col 1; 29.25 → col 6 → off). Repeat for M ∈ {−4, 0, +4} (ship rolled) and with bob: result must be identical (tilt-independent). Swing: trolley at 13 and θ = 0.25 → container x = 13 + 11·sin 0.25 = 15.72 → col 3; θ = 0.35 → 16.77 → col 4. Landing: the landed container's CFrame equals the live `SlotCF(col, tier)` within 0.01 (including while the ship bobs/tilts during the drop, with the slot read live every frame), and is parented/pivoted as specified. Refused drops (off grid, full column) leave state unchanged.

**AT1 (R5), determinism.** Run the same scripted input log (trolley targets, hoist, DROP times) twice from a fresh start: identical drop columns and identical θ(t) at every step (bitwise). Also confirm a different log gives a different result (guards against a constant-output stub).

**AT17 (R3), tilt maths.** Roll = −rad(2.5·M), pivot (13, 3, 0), `ShipCF = CFrame.new(O)·CFrame.new(13,3,0)·CFrame.Angles(0,0,roll)·CFrame.new(−13,−3,0)·CFrame.new(0,bobY,0)`. For M = +2: roll = −5° (clockwise on screen with +X right). Hand-computed slot heights at bob = 0: col 5 tier 1 local (26, 8) → world Y ≈ 6.848; col 1 tier 1 local (0, 8) → Y ≈ 9.114; so col 5 is lower by ≈ 2.27. Topple at M = +5: target roll −18° (clockwise), M = −5: +18°. Check M = 0 → identity roll (bob aside).

**AT37 (R1), container lean.** Container rotation `CFrame.Angles(0, 0, θ/2)`: for θ > 0 the container's up-vector has X < 0 (`−sin(θ/2)`), for θ < 0 X > 0, θ = 0 → (0, 1, 0). Also: container center = (x + L sin θ, 40 − L cos θ, 0), and swing direction check: a trolley accelerating toward +X makes θ go negative first (the container lags behind), derived from `−(a_t/L) cos θ`.

**AT31 (R4), envelope sweep.** CL-004's review gives the C1 figures (lowest carried corner 26.90, stack top 24.78, clearance 2.13), which I could not reproduce from §5 geometry alone (my first-principles worst case for the lowest carried corner is higher). I will compute my own sweep and report both. Definition used (interpretation, see §6): clearance = (lowest corner Y of the carried container, over |θ| ≤ 0.6, loaded L = 11, rolled θ/2, bob ignored) minus (highest corner Y of any placed container in a full 5 × 4 stack, over |M| ≤ 4 with roll = 2.5°·|M| + overshoot + 0.5° wobble + bob 0.15 steady). Pass: ≥ 2.0 everywhere. Overshoot term: 25.4% (damping 0.4) of the last landing step (≤ 2 units of M = 5°) = 1.27°; I report the figure with and without it because CL-004's note says overshoot happens while the crane is empty.

**Config discipline (R6).** Static search of CL-005's `Crane/Ship/Drop` for numeric literals that match §5 constants (g = 50, 1.4, 0.6, 11, 8.7, 12, 20, 6.5, 3.25, 120, 0.15 …) outside `Config`: reported as review findings, not test failures.

## 5. Out of scope for M1 (not run, not claimed)
ATs 4–6, 10, 12, 16, 17 (Studio part), 27, 30, 32–35, 38–42, C4, the Machine/Session/Recorder/FrameStats modules, anything in Studio or on a phone. Drop-path timing (phase 1 = 0.15 s, phase 2 T = √(2·s0/120)) is not an M1 AT, but I will check duration and endpoint in the landing test because AT18 depends on it.

## 6. Spec ambiguities found before testing (to CL-004 and CL-002; I resolved each with the stated default and will rerun if the answer differs)
1. **No module APIs.** §4 lists files, not signatures. Needed to bind tests. Default: read public signatures from CL-005's modules only.
2. **AT31 "clearance"** names no objects. My definition above. CL-004's 26.90 lowest-corner figure does not follow from §5 as I read it (container 6 wide × 4 tall, θ = 0.6, L = 11 gives about 28.1 at θ-lean θ/2); please state how 26.90 was obtained.
3. **AT31 overshoot "25% of a 2.5° step".** A landing changes M by up to ±2, so the step is up to 5°, not 2.5°. Interpreted as 25.4% of 5° = 1.27° (matches CL-004's note).
4. **Container size order** "6 × 4 × 5": assumed X × Y × Z (4 tall).
5. **AT28 "peak-to-peak"**: read as consecutive same-sign peaks.
6. **§5 Hoist ease**: shape of the 0.2 s ease θ → 0 (linear vs eased) is unspecified; tests check endpoints and monotone approach only. θ′ = 0 after the ease per the revised assignment; unclear what happens to θ′ *during* the ease.
7. **Pendulum clamp**: "Clamp |θ| ≤ 0.6" does not say whether θ′ is also zeroed when the clamp bites. Tests allow either, and flag if θ′ keeps pushing into the clamp.
8. **a_t sign/definition**: assumed a_t = (v_new − v_old)/dt of the trolley's world-X velocity per fixed step.
9. **Drop phase 2 easing**: spec gives duration T but not the curve of s(t); tests check s(0) = s0, s(T) = 0, monotone decrease.

## 7. Exit criteria for M1 (my recommendation to CL-004 and HR)
- Every in-scope AT executes with ≥ 1 real assertion and passes against CL-005's code, **or** has a documented defect.
- The tests pass on the oracle and fail on every deliberately wrong variant (harness validated).
- Mutation check on CL-005's Core: every safeguard mutant is killed by an in-scope test, or the survivors are listed.
- No unreported "not run" ATs inside M1 scope.
- Defects reported to HR with a minimal repro, severity, and the affected AT. Copy to CL-004 optional.
- I do not approve CL-005's work and I do not authorize anything. I give evidence; CL-004 holds the review gate.
