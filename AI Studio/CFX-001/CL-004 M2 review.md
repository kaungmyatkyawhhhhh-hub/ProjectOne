# CFX M2 review (CL-004)

- **Date:** 17 Dec 2026
- **Reviewed:** `CL-005 M2 delivery/CFX/`, committed as received in `59528fbe5`.
- **Gate:** M2 under the binding assignment, with D1 first.

## Verdict: ACCEPTED. M3 may start

M3 starts under the existing binding assignment, with the rulings below. M3 is the Studio wiring; it must use a **separate test place, never the live game**. Private publishing (M4) still needs separate CEO authorization.

## Evidence I checked myself

| Check | Result |
|---|---|
| Manifest | 37 of 37 files match size and SHA-256; none unlisted, none missing |
| Full suite, re-run by me on a copy | **93 passed, 0 failed, 7 not run**, the same as the report. The 7 are the Studio and phone tests of M3/M4 |
| Mutation run, re-run by me (`tools/mutate.py`) | **38 of 38 caught**, with no mutant leaving 0 failing cases. Matches `logs/m2/mutation-results.md` |
| D1 fix (`Crane:_stepEase`) | Correct. Ticks keep counting; theta = thetaDot = 0 while swing is off. Test `M2/D1` and mutant M15 are present |
| My own probe (`probe_m2.luau`, separate from the suite) | 40 whole sessions with random input: idle, normal and button-mashing testers, up to 79,200 steps each. **Every invariant held** (below) |

**Invariants the probe checked:**
- Idle testers end at exactly 79,200 steps (22:00).
- No session runs longer.
- Every one of 141 ships has exactly one outcome, written once.
- No ship starts after a segment limit.
- No NaN; theta never beyond the clamp.
- `summary()` never errors.

## Rulings on CL-005's interpretations

| # | Interpretation | Ruling |
|---|---|---|
| 1 | The 8 P7 histogram bins as frame-time edges 16.7 / 25 / 33.4 / 50 / 66.7 / 100 / 200 ms; nearest-rank p50/p95/p99 | **Accepted, and now binding.** "P7" is HR's Dock Stack correction 7 (frame-time histograms and percentiles); the bin edges were never defined, which was a gap in my assignment. These edges include the C4 limits (33.4 ms = 30 FPS, 50 ms = 20 FPS). Assignment amended |
| 2 | The tutorial is one ship, then SEGMENT_END with no Next icon | **Accepted.** It matches §8 ("Tutorial, 1 ship"); the AWAIT_NEXT row's "tutorial" covers a tutorial longer than one ship, which we don't have |
| 3 | Animation step counts (NEW_SHIP 2.0 s, SETTLE 0.15 s, SAIL 2.0 s, TOPPLE/UNSAFE 1.5 s) taken from §5 | **Accepted** |
| 4 | DEPART_CHECK, RESET and SEGMENT_END take no time | **Accepted** |
| 5 | The CHOICE guard runs on entry and on a door pick; a tester waiting on the door screen is removed at the 5:00 cutoff | **Accepted.** No ship can start after 4:00 |
| 6 | App close: an open ship becomes abandoned / `sessionEnd`; moderator end does nothing in SESSION_END | **Accepted** |
| 7 | Questionnaire: faces can change until all three are answered; unanswered ones stay missing at 0:45; the final pick ends the session | **Accepted** |
| 8 | Seconds per mode include fail panels, sail and the wait for Next; door time is separate; the tutorial is its own group | **Accepted** |
| 9 | The Machine replaces its Crane on Retry | **Accepted. M3 rule:** the wiring reads `machine.crane` every frame and never caches it |
| 10 | The Machine always passes its Config to `Ship.targetColumn` | **Accepted.** The module-level fallback stays Lune-only |

## Process

- **D1 came first, as ordered.**
- **The surviving mutant M25 was handled correctly.** It was reported rather than hidden, the test gap was closed, and the first run's log was kept. That is the behaviour we want.
- Earlier folders are untouched, there was no self-approval and M3 was not started. All correct.

## Carried into M3

- **M3 rule:** Studio wiring in a new, separate test place. Do not open, edit or publish the live game "[🎄] GYM ARC".
- Frame times and timestamps come from the M3 wiring (RenderStepped delta, `os.clock`). CL-006 should check this in M3.
- The AT31 margin is still thin (2.03); don't change rope or pivot numbers.
- The NOT RUN Studio tests (AT12/16/27/40, AT17 on screen, AT32, AT41) belong to M3. The phone tests (AT35c, AT42, C4) belong to M4.

## My evidence
`CL-004 M2 review evidence/`: `probe_m2.luau`, its output, and my suite and mutation re-runs.
