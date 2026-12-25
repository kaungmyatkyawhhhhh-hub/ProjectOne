---
tags: [gymarc, onboarding]
status: offline, nothing in the game, never seen in Play
---
# First minute: how the parts fit together (onboarding leads)

Owner, 26 Dec: "Yes, build it". Plan: `Progress/2026-12-25 New first minute (design).md`. **Nobody enters Studio for this before the owner has published v5026 or newer.**
If this page and a part's own README disagree, this page counts.

| File | What |
|---|---|
| `FirstMinuteFlow.luau` | The order of the steps, who gets it, where a player comes back. No screen, no saving |
| `test.luau` | `lune run test.luau`: 53 checks; two planted faults were caught |

## The steps
| Step | The child | Starts it | Goes on when |
|---|---|---|---|
| Bench | lies at the loaded bar, 10 reps | server puts the player on the bench | server counts rep 10 |
| Ready | GROW! | `First.Grow` | tap |
| Grow | stands up, grows | off the machine, then `GrowthFX.Play({ first = true })` | server says size 1 |
| Ned | points and laughs | on the bench again, `First.Hold(1)` | scene over (6 s at most) |
| Race | 8 reps | `FirstRace.Start(bench)` | server counts 8 reps |
| Coins | coins fly in | `FX.NedLoses`, server pays | counted (5 s at most) |
| Shop | SHOP pops up, one thing | `First.Pop("Store")` | bought or closed |

Walks off: the step stays. Leaves the game: comes back at the same step. No free bench beside the player: the race is skipped, Ned comes later in the story as today.

## Decided
1. **Switch names.** Server sets `FirstMinute` (true / nil) and saves `FirstButtons`; client sets `FirstMinutePause`. Nobody else writes them.
2. **One owner for taps: lifting.** It has the keys (Space, E, A), the finger, the click and the one kept tap. Menus' LIFT only calls `FirstLift.Lift()`. `First.Busy` is not used, or two taps would be kept. Menus' own keys stay only for GROW.
3. **One green glow: menus.** `First.Good` follows lifting's attribute `FirstMinuteGlow`. `FirstLift.BindButton` is not used.
4. **On the machine only STOP stays** (small, top right as today): a child must always be able to get off. Weight, stamina, Auto, fire % and CHANGE are hidden by lifting, their screen.
5. **Coins:** drawn only with what the server really paid, first at Ned. Rep 1 sends no coins until money pays some.
6. **Voice:** "ONE!" and Ned's laugh need new sounds, so the owner's yes. Built to work without them.
7. **The growth part stays off** until size 1 looks bigger than size 0 (auras measured it narrower: 162 against 175 px).
8. **Share:** rolled once from the user id, then saved, so a later change of the share moves nobody.

## Still nobody's: now given out
| Part | Who |
|---|---|
| Server puts a player on a given bench and takes them off (at the start, after the growth, after a rejoin) | lifting |
| Hiding the machine screen (point 4) | lifting |
| Fight bar with the two faces, POWER BAR card with picture and price | menus |
| Coin counter away until `First.Allowed("Coins")` | money (TopBarClient) |
| `FirstReps`, 10 reps on any machine fill the first bar, 8 reps win against Ned and pay | money |
| Ned points and laughs; old lines, arrows, "+EXP" and "x5!" off; the script that runs the steps; saving; funnel names with money | onboarding |

## Order after the publish
One session at a time in Studio, each with its own switch off: 1. money (10-rep bar), 2. bodies (size 1), 3. lifting, 4. auras, 5. menus, 6. onboarding ties it together at a share of 0 and plays it on a phone and a PC. Before the first patch: run every patch's `dry` on the live text, the fits were made on copies of 24 Dec.
