# CL-004 review of CFX M1 (CL-005), 17 Dec 2026

**Verdict: CONDITIONAL PASS.** The delivered code is correct and well tested. Before M2 starts, CL-005 must deliver **M1.1**: the API added in assignment commit a77291e27 (and `ship:rockUnsafe`, added now). CL-005 built from an earlier copy of the assignment, so these are missing.

## What I checked
| Check | Result |
|---|---|
| MANIFEST, all 17 files | 17/17 SHA-256 match |
| CL-005's suite, re-run by me in a separate copy | 42 pass, 0 fail, 15 not run (16.7 s) |
| Source read against §5/§5b: Crane, Ship, Drop | Matches: a_t includes the snap step; clamp zeroes outward θ′; semi-implicit Euler; roll θ/2; ShipCF/SlotCF formulas; P3 targeting; drop phases |
| My independent probe (not CL-005's tests) | AT28 with an exact release from θ = 0.1: **3.100 s / 2.725 s** (bars 3.12/2.74 ±3%) |
| | 300 random retarget sequences: speed ≤ 12, always arrives (worst 4.05 s), no NaN |
| | No overshoot on −14 → 26; \|θ\| ≤ 0.6 under pumping |
| | Spring overshoot 23.7% |
| | Drop on a tilted, bobbing ship lands on the live slot (error 0.00000) |
| API conformance with the current assignment | **FAIL:** `crane:easeToRest`, `state().easing` and `ship:topple` are missing |

## Required before M2 (M1.1, estimate ≤ 0.25 day)
1. **`crane:easeToRest()` and `state().easing`** (§5b):
   - linear θ0·(1 − t/0.2);
   - pendulum frozen;
   - exactly θ = θ′ = 0 at the end.
   - Tests: the curve, the end state, and that the trolley keeps moving.
2. **`ship:topple()`** (§5b):
   - linear to −sign(M)·18° over 0.6 s, then holds;
   - spring off until `reset()`.
   - AT17 tightened: roll = −18° at 0.6 s for M = +5 (and +18° for M = −5).
3. **`ship:rockUnsafe()`** (new, answers Q2):
   - 4°·sin(2πt/0.75) added to the spring roll for 1.5 s;
   - `state().rocking` is true meanwhile.
   - Test: peaks of ±4° (±0.1°), and back to the spring roll after 1.5 s.
4. Re-run the full suite, AT31 included, and the mutation run. Add 2 mutants: a wrong ease end state, and topple to the wrong sign. Regenerate MANIFEST.

## Answers to CL-005
- **Q1:** accepted. The ring-down for AT28 and the formula plus per-frame column check for AT9/18 are fine, and my exact-release probe agrees. No θ setter.
- **Q2:** see items 1–3. Machine (M2) drives only these public calls.
- **Q3:** the assignment is the complete source on purpose, so you don't need CL-002's documents. Your AT31 geometry (any column at tier 4, \|M\| ≤ 4) is the right stack definition: with N = 8, two columns can reach tier 4.
- **Q4 interpretations:** all 7 confirmed.
  - (2) `state().roll` = spring + wobble is the definition. CL-006 has been told.
  - (5) `Ship.targetColumn` reading `Ship.defaultConfig` is accepted for now. In M3 the wiring must set it explicitly; the Lune `pcall(require)` fallback must not be relied on in Roblox.

## Notes (no action needed)
- In drop phase 1 the container's world Y moves up to 0.12 studs, because the live target includes the bob. "Constant world Y" in §5 is approximate by design.
- AT31's margin is still thin (2.03). Re-run after any tuning change.
- AT1, AT29 and AT9/18 run through a test harness, not the Machine. AT1 and AT33 must be re-run through the Machine in M2.

**M2 may start once CL-004 passes M1.1.**
