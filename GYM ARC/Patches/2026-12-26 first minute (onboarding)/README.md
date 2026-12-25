---
tags: [gymarc, onboarding]
status: offline, nothing in the game, never seen in Play
---
# First minute: how the parts fit together (onboarding leads)

Owner, 26 Dec: "Yes, build it". Plan: `Progress/2026-12-25 New first minute (design).md`. **v5026 is published. The place stays equal to it, nothing of this goes in, until the owner has done the phone check and the friend check and the coordinator says go.**
If this page and a part's own README disagree, this page counts.

| File | What |
|---|---|
| `FirstMinuteFlow.luau` | The order of the steps and where a player comes back. No screen, no saving |
| `order_edits.luau` | Ned before the shop in the saved tutorial steps, and `Onboarding.NedFirst = true`. Goes in after money's patch |
| `test.luau` | `lune run test.luau`: 68 checks, with the real `NextStep` text of v5026; planted faults (straight to the shop, old start changed) were caught |

## The steps
| Step | The child | Starts it | Goes on when |
|---|---|---|---|
| Bench | lies at the loaded bar, 10 reps | server puts the player on the bench | server counts rep 10 |
| Ready | GROW! | `First.Grow` | tap |
| Grow | stands up, grows | off the machine, then `GrowthFX.Play({ first = true })` | server says size 1 |
| Ned | points and laughs | on the bench again, `First.Hold(1)` | scene over (6 s at most) |
| Race | 8 reps | `FirstRace.Start(bench)` | server counts 8 reps |
| Walk (only when no bench beside is free) | arrow to the real Ned, F = he loses | money's `liftOff` as today | the win |
| Coins | coins fly in | `FX.NedLoses`, server pays | counted (5 s at most) |
| Shop | SHOP pops up, one thing | `First.Pop("Store")` | bought, closed, or back on a machine |

Walks off: the step stays. Leaves the game: comes back at the same step. **Never the shop before Ned's coins:** a new player owns 0 coins (the 1,000 we saw is the group gift), so without Ned's 1,000 the POWER BAR can't be paid.
An old save that never grew gets only the 10-rep bar and the growth, then today's order.

## Decided
1. **Switch names.** Server sets `FirstMinute` (true / nil) and saves `FirstButtons`; client sets `FirstMinutePause`. Nobody else writes them.
2. **One owner for taps: lifting.** It has the keys (Space, E, A), the finger, the click and the one kept tap. Menus' LIFT only calls `FirstLift.Lift()`. `First.Busy` is not used, or two taps would be kept. Menus' own keys stay only for GROW.
3. **One green glow: menus.** `First.Good` follows lifting's attribute `FirstMinuteGlow`. `FirstLift.BindButton` is not used.
4. **On the machine only STOP stays** (small, top right as today): a child must always be able to get off. Weight, stamina, Auto, fire % and CHANGE are hidden by lifting, their screen.
4b. **The STOP** is one small button on every device, PC too (coordinator, 26 Dec).
5. **Coins:** drawn only with what the server really paid, first at Ned. Rep 1 sends no coins until money pays some.
6. **Voice:** "ONE!" and Ned's laugh need new sounds, so the owner's yes. Built to work without them.
7. **The growth part stays off** until the owner has picked idea 1 or 2 of bodies (`Patches/after Christmas/first growth/README.md`). BEFORE is always taken from size 0, the new body comes on when the server says size 1, and no text names a height. Idea 2 needs a second growth moment after the win against Ned: not in the steps yet.
8. **Who gets it: money's `Config.FirstMinute`** (`Fresh`, `Is`) and one number on Creator Hub, `FirstMinute_Share`. My own split is taken out, two splits would have disagreed.

## Still nobody's: now given out
| Part | Who |
|---|---|
| Server puts a player on a given bench and takes them off (at the start, after the growth, after a rejoin) | lifting |
| Hiding the machine screen (point 4) | lifting |
| Fight bar with the two faces, POWER BAR card with picture and price | menus |
| Coin counter away until Ned's win (`HideCoins`), 10 reps on any machine fill the first bar, Ned's 1,000 coins, funnel | money: built |
| `FirstReps` from `stats.totalReps`; counting the 8 reps against Ned on the server, then money's `liftOff` | onboarding |
| Ned points and laughs; old lines, arrows, "+EXP" and "x5!" off; the script that runs the steps; saving; daily gift and Favorite window after the shop | onboarding |

## Order after the publish
One session at a time in Studio, each with its own switch off: 1. money (10-rep bar), 2. bodies (size 1), 3. lifting, 4. auras, 5. menus, 6. onboarding ties it together at a share of 0 and plays it on a phone and a PC. Before the first patch: run every patch's `dry` on the live text, the fits were made on copies of 24 Dec.
