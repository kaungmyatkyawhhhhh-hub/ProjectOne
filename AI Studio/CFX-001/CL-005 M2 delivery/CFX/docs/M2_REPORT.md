# CFX M2 report (CL-005 to CL-004), 17 Dec 2026

Delivers M2 under the binding assignment: Machine, Session, Recorder, FrameStats, the D1 fix and acceptance tests AT 4-6, 10, 30, 33, 34, 35a-b, 38, 39, plus the carried-forward AT1, AT9/18 and AT29 re-run through the Machine. Earlier deliveries (`CL-005 M1 delivery/`, `CL-005 M1.1 delivery/`) are untouched; this is a new folder. I do not approve my own work. M3 is not started.

## Result

`lune run tests/run.luau logs/m2` (Lune 0.10.4, about 20 s): **93 passed, 0 failed, 7 not run.** Evidence: `logs/m2/test-results.md`, `test-results.json`, `console.txt`, `logs/m2/mutation-results.md`. Studio was not opened; no other place was touched; nothing was published or spent.

| Before | After |
|---|---|
| M1.1: 57 passed, 0 failed, 15 not run | M2: 93 passed, 0 failed, 7 not run |

All 57 earlier cases still pass and none was changed or weakened. AT28 (3.104 s / 2.726 s) and AT31 (clearance 2.0316 real dynamics, 2.0248 spec envelope) are unchanged: no rope or pivot number moved.

The 7 not run are the Studio and phone tests of M3/M4: AT12/16/27/40, AT17 on screen, AT32, AT35c, AT41, AT42, C4.

## Items

| Item | Result |
|---|---|
| **D1** (first M2 change) | Fixed in `Crane:_stepEase`: ticks keep counting, but while swing is off theta = thetaDot = 0. Test `M2/D1` (ease, 2 steps, swing off: theta 0 on every remaining step, easing ends at step 12) passes. **Mutant M15** removes the fix and the test fails. |
| Machine | All §7 states, §6 input rules, retry/reset, hoist (ease 12 steps, down 36, up 24), drop, settle 9 steps, topple/unsafe, sail. Whole-step timing from Config. |
| Session | Segments, play clock, hard maximum, cutoff, write-once outcomes, mode from the setup order. |
| Recorder | Every field of §10 (see AT38), plus `render()` for the scrolling panel. |
| FrameStats | Average FPS, 1%-low (mean of the slowest ceil(1%)), p50/p95/p99, 8 bins, warm-up, focus suspension, per-group memory. |

## Acceptance tests

| AT | Result | How |
|---|---|---|
| 1 | PASS (via Machine) | Same LCG input log twice: identical drop columns (15 landed drops plus refusals); a different log differs. The M1 harness version also still passes. |
| 4 | PASS | Fifth drop into a full column and a drop over the quay: input accepted, drop refused, still CARRYING and loaded, M and placed unchanged, refusals counted. |
| 5 | PASS | Column 5 three times: M 2, 4, 6, TOPPLE, roll exactly -18 deg at 0.6 s and held, fail panel at 1.5 s. Column 1: +18 deg. Exact threshold: M = 4 warns, M = 5 topples. |
| 6 | PASS | 4 placed with M = 3: UNSAFE (rocking), fail panel after 1.5 s, no outcome. M = 2: SAIL, outcome completed written on entry. |
| 9/18 | PASS (via Machine, M = 0) | Rigid mode: gx 3.2499 -> col 1, 3.25 -> col 2, 16.5 -> col 4, -3.26 refused; landed CFrame equals the live SlotCF (worst error 0). gx 29.25 is not reachable (the trolley clamps at 28) and M = +/-4 through the Machine was not driven; both stay covered at module level in M1. |
| 10 | PASS | Retry: empty ship, M 0, roll 0, same N, attempt 2, trolley at -14 with v = 0 and theta = 0, no Next-ship icon and Next ignored on the panel; the ship then completes. Studio half: NOT RUN (M3). |
| 29 | PASS (via Machine) | Swing and Rigid trolleys identical on all 600 steps; Rigid theta always 0; Rigid shifted drops 0; a Swing control drop is counted shifted. |
| 30 | PASS | Static search of all `src/` files for the six banned services and any `Remote`: 0 hits; the scanner is self-tested on every word. |
| 33 | PASS | Walker: 16 observable states x 10 inputs. 147 not-permitted pairs rejected with no change (fingerprint identical); the permitted ones accepted and led to the right state. Every §7/§8 transition, cutoff from every play state and end from every state was reached (coverage case). |
| 34 | PASS | Moderator end and app close in all 16 states, with and without an earlier completed ship; cutoff in all 11 play states (tutorial and condition). Every ship has exactly one outcome and one write; completed ships unchanged. |
| 35a | PASS | 99 x 20 ms + 1 x 100 ms: average 48.08, 1%-low 10.00. Also a case showing the 1%-low is a mean over ceil(1%) frames, not the slowest frame. |
| 35b | PASS | 300 ms stall with no focus loss is counted. Focus loss/regain logic is tested on the module; **AT35c (phone) NOT RUN.** |
| 38 | PASS | Boundary unit case for first-8 / last-8 (15, 16 and 20 drops) and a 68,863-step scripted session (setup, tutorial unsafe + retry, topple, refused drop, swing fails, cutoffs, free choice, questionnaire with a missing answer, final pick, focus loss, frames and memory). Every summary field equals a count from an independent log kept by the test, including first-8 / last-8 (1 and 2 shifted), ratings, per-mode seconds, door seconds and the frame statistics of both groups. |
| 39 | PASS | Tutorial abandons at step 7200 exactly (not 7199); a condition ship at 21600. No NEW_SHIP at or after the limit from AWAIT_NEXT, CHOICE or a door pick (limit - 1: allowed; limit: not). Door time counts toward the 4:00. A tester who does nothing ends the session at exactly 79,200 steps = 22:00. |

## Mutation run

`python tools/mutate.py <lune.exe>` from the CFX folder: **38 of 38 caught** (about 17 minutes; table in `logs/m2/mutation-results.md`). That is the 14 from M1.1, M15 (the D1 fix removed, required) and 23 new ones for the Machine, Session, Recorder and FrameStats (guard off by one, write-once removed, 1%-low as slowest frame, input rules off, inverted shifted flag, Retry not resetting, no hoist ease, SAIL/cutoff/moderator-end outcomes missing, first-8/last-8 ranges, warm-up and focus handling, limits, thresholds, length switch and more).

**One mutant survived the first full run:** M25 (first-8 counted over 7 drops). In the AT38 script the 8th Swing drop happened not to be shifted, so the comparison could not see it. I did not hide it: I added a boundary case for first-8 / last-8 (15, 16 and 20 drops) and mutants M37 and M38, then re-ran all 38 mutants on the final tests. The first run is kept as `logs/m2/mutation-console-run1.txt`.

## Decisions I made that the assignment does not spell out (please confirm or correct)

1. **P7 histogram bins.** The assignment names "the 8 P7 histogram bins" but does not list them, and I could not find them in the vault. I used 8 frame-time bins in ms (`Config.Frames.BinEdgesMs`: < 16.7, < 25, < 33.4, < 50, < 66.7, < 100, < 200, >= 200) and nearest-rank p50/p95/p99 of the frame times. This is an assumption; they are one Config line each and easy to change.
2. **The tutorial is one ship (`Config.Machine.TutorialShips = 1`).** After its SAIL it goes straight to SEGMENT_END and the 0:20 get-ready screen; there is no Next-ship icon after it.
3. **Step counts of the animation states** (the assignment gives them only in §5): NEW_SHIP 2.0 s (slide-in), SETTLE 0.15 s, SAIL 2.0 s, TOPPLE and UNSAFE 1.5 s each before the fail panel. All are in `Config.Machine`.
4. **DEPART_CHECK, RESET and SEGMENT_END take no time.** They are entered and left in the same step, so no input can be tested "in" them; the tests record them as visited transitions instead.
5. **CHOICE guard** is evaluated on entering CHOICE and when a door is picked, as the table reads. A tester who sits on the door screen past 4:00 is not thrown out until the 5:00 cutoff; no ship can start after 4:00.
6. **App close** ends the session with end reason `appClose`; an open ship gets abandoned / `sessionEnd` (not `moderatorEnd`). Moderator end in SESSION_END does nothing and returns false.
7. **Questionnaire:** a face can be changed until all three are answered; answering all three goes to TRANSITION at once; at 0:45 the unanswered ones stay missing. The final pick ends the session at once.
8. **Seconds played per mode** counts every play-clock step spent on a ship of that mode (fail panels, sail and the wait for Next included); time on the door screen is counted separately. The tutorial is its own group.
9. **The Machine replaces its Crane on Retry** (`Crane.new`, the spec's reset state). The M3 wiring must read `machine.crane` every frame.
10. **`Ship.defaultConfig`:** the Machine owns the Config and always passes it to `Ship.targetColumn(gx, config)`, so it never uses the module-level fallback. `Ship.new` still sets it (carried from M1).

## Known limits and defects

- No defect is known in the delivered code. The things not tested are listed as NOT RUN above.
- The mocked clock is a direct assignment to `machine.session.clockTicks` in tests. `machine:fingerprint()` and `machine:snapshot()` are read-only views the walker and the M3 HUD use.
- The AT31 margin remains thin (2.03); no rope or pivot number was changed in M2.
- The frame statistics take frame times and timestamps from the caller; where the M3 wiring gets them (RenderStepped delta, `os.clock`) is for M3.
- Test time grew from 17 s to 20 s; the mutation run takes about 15 minutes.
