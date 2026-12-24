# Does a new player reach Growth Spurt 1? (v4912, 25 Dec, tutorial-audit)

**Yes, when they do what the screen says. But one press on the "-" of the goal card brings the old wall back.** Smallest phone, FreshPlayer, no test flags that give EXP. I changed nothing in the game.

## Run 1, as told: PASS
| Moment | Time after PLAY | Reps | Bar |
|---|---|---|---|
| On the bench | 0:10 | 0 | 0% |
| CHANGE hint | 0:26 | 5 | 47% |
| Off the bench, goal card "TAP TO TRAIN LEGS" | 0:55 | 6 | 50% |
| Ready | about 1:38 | 16 | 100% |
| Growth Spurt 1 | 2:39 (about a minute of it was me testing) | 23 | done |

## Run 2, like a child
| What | Result |
|---|---|
| Leaves the bench after 2 reps and walks off | PASS: green GO TO FLAT BENCH and arrows |
| Uses the Pull-Up Bar instead | PASS: the tutorial goes on, the card says "TAP TO TRAIN CHEST". Pull-ups don't fill this bar, it stays at 20% |
| Skips the tutorial | Not possible: no skip button |
| **Presses "-" on the goal card** | **FAIL:** no goal, line, arrow or GO button for more than 20 s. Stays so at 50% with the bench full, and at 100% ready. The choice is saved (settings.rightCollapsed), so by the code it stays folded on the next visit. "<" brings it back |

For two walks in run 2 (to the bench, to the squat rack) I moved the character by script. All reps were tapped.

## Findings
1. **Blocks READY: the goal card can be folded before Growth Spurt 1.** Repro: new player, bench, STOP, "-". Again when fixed: before Growth Spurt 1 it cannot be folded, and an old saved fold does not hide it.
2. **Weak: "ready" is easy to miss.** On a machine at 100% nothing is said (7 more squats, about 30 s). Off it, the small card says "GROWTH SPURT 1 READY", not "tap", while a big TRAIN button is in the middle.
3. **Funnel: Analytics works on a copy of the player's data.** `PlayerData.Loaded` is a BindableEvent, which copies tables, so `Analytics.Joined` (ActionService:616) keeps the data as it was at join. Seen: 25 reps in the real save, its analytics record still `{"funnel":0}`.

## Funnel steps really sent
| Funnel | Sent | Not sent |
|---|---|---|
| Onboarding, run 1 | 01, 02, 03, 04, 05, 06, 12, 13, 14, 15, once each, in order | 07 to 11: steps no longer exist. 14 came only together with 15, not when the bar was full for a minute |
| Onboarding, run 2 | 01 to 06, 12, 13 | 14, although the bar was full |
| FirstSession | 01, 02, 03, 06 | 04 first rep, 05 first set. By the code also 07 to 12, because they read the same copy |
| FirstGrowthSpurt (13a, 13b, 13c) | none | switched off in the code since 15 Dec |

- Step 05 is named "8 bench reps" but comes after 5 reps in all, on any machine.
- By the code, `Exit_BeforeFirstRep` is sent for every new player who leaves, because step 04 never gets marked.

## The old wall in the live game
The v3773 fix is in the code and works: step 4 to 14 was accepted in both runs. Without it the card never shows, and the bench alone gives exactly 50%. That fits the live numbers (995 at 50%, 75 at 75%). Roblox counts skipped steps as done when a later one arrives, so "54 off the bench" = the 54 who grew. I did not play the live version.

Pictures: `refs_2026-12-25_new_player_v4912/`.

Goal: does a new player reach Growth Spurt 1 without help | Check: step 4 to 14 refused before v3773, accepted now; the fold check fails on v4912 | Verified by: tutorial-audit | Buffer: 1 line | 3D gate: no 3D
