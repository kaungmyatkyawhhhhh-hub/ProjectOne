---
tags: [gymarc, tutorial, onboarding]
---
# Tutorial audit and redo (16 Dec 2026, v4216)

Owner: "do we need to fix our tutorial, lots of things changed", then "fix everything also tutorial must be simple, remember? and must not be rushed and must not be long too, but it also must not confuse players after tutorial".

## What the live tutorial really was (before)
`Onboarding.NextStep` already jumped from StopBench (4) to GrowthSpurt1 (14) and from Growth Spurt 1 to Done. The pick card, squat / crunch / pull-up, Benny, beach and Grow2 steps could not be reached. The live tutorial was 5 steps and ended quietly at the grow.

## Audit (against the last two days of changes)
| Check | Result |
|---|---|
| Start spot | **BROKEN**: (2.3, -62.5) is on the pit rail by MAGNUS, facing a wall 28 studs away, 108 studs' walk from the nearest Flat Bench; Magnus's gate taunt fires on arrival |
| Targets | FlatBench, SquatRack (pit), CrunchBench, PullUpBar, Coach Dex, Benny's stage spot all exist with prompts |
| Pathfinding from start | all succeed (bench 10, squat 112, crunch 155, pull-up 26, Benny 159 studs) |
| Removed things | no step waits on Run Cards / MEGA GIFT / retired boosts (TutorialClient still requires Config.RunCards, unused, harmless) |
| Labels capped at 25 studs | the GO TO marker (GuidePath GoToMark) is AlwaysOnTop: not affected |
| Boss TOTAL gates | Benny has none; tutorial never needs another boss |
| Step texts | still true |

## New step list (one line each, no timers)
1. Train at the FLAT BENCH (you start in front of it)
2. Tap to lift: first rep (+100 coins)
3. Lift a set (rep card)
4. Heavier plates (one arrow at a time) → first PR
5. Fill your Growth Spurt bar → TAP TO GROW
6. **Buy the POWER BAR at Coach Dex's shop** (GO opens his shop on PLATES)
7. **Beat NOODLE NED in a lift-off** (always a win, +250 coins, banner)
Then the TODAY'S WORKOUT card takes over: Beat Benny, GS2, free trainer roll, 3 arm wins, GS3, plates, GS4. The NextStep line points at its button. Genes, auras, arm wrestling, events, HOME and the Winter Yard each get their one-line guide the first time they open; the guides wait while the tutorial is on screen.

## Kid sims (logic only; `Calc/tutorial16dec_kidsim.py`, results in `_results.txt`)
| Version | 60 s | 3 min | 5 min | longest dead |
|---|---|---|---|---|
| A live | 61% | 40% | 38% | 12 s |
| B + start at the bench | 100% | 39% | 36% | 11 s |
| C + POWER BAR + Ned, then the card | 100% | 100% | 89% | 2 s |
Overstimulated kid: A 3 things at once twice (where's the bench? / what now?), C at most 2, 0 missed. It's a heuristic model; the onboarding funnel after publish is the real check.

## Only a Play run can confirm (owner to decide)
- The intro cutscene's Benny copy stands 6 studs ahead of you at the new spot (by the bench): does it look right?
- GO TO SHOP: you arrive at Dex's desk and the shop opens on PLATES with the POWER BAR visible and buyable.
- Coins at Growth Spurt 1 are ≥ 600 for a normal kid (the sim says yes; if not, the line says "keep lifting").
- Ned's lift-off prompt is easy to see on phone; the step ends on the win; the goal card shows "Beat Benny" right after.
- The step line stays hidden during the GROW transform.
