---
tags: [gymarc, onboarding]
status: in the place since 26 Dec, share 0
---
# First minute: how the parts fit together (onboarding leads)

Owner, 26 Dec: "Yes, build it". Plan: `Progress/2026-12-25 New first minute (design).md`. **It is in the place, switched off (`FirstMinute_Share` 0). Owner's steps: `Progress/2026-12-26 Publish sheet, first minute.md`.** A later change = a direct edit in the place and the same edit in these files.
If this page and a part's own README disagree, this page counts.

| File | What |
|---|---|
| `FirstMinuteFlow.luau` | The order of the steps and where a player comes back. No screen, no saving |
| `FirstMinuteCore.luau` | The server's rules, one tick 5 times a second. The client only says "my scene is over"; growing, reps, winning and buying are read from the save |
| `FirstMinuteServer.server.luau` | Wires the rules to the game: seat, money's `FirstNed` race, POWER BAR, `FirstButtons`, saving, `Analytics.FirstStep` |
| `FirstMinuteClient.client.luau` | Shows each step with the modules of lifting, menus and auras. Ned's laughing scene is in here |
| `order_edits.luau` | 31 small edits, the last 13 from the first Plays and the fresh review (below): the old goal pill and old GROW buttons away in the first minute; Ned before the shop, `Onboarding.NedFirst = true`, the old tutorial, "+EXP", "x5!", daily gift and Favorite window quiet in the first minute; Growth Spurt 1 can't be tapped away in its first 4 s, for everybody while bodies' switch `FirstGrowth` is on; no "You grew! Muscle tier" while the body stays the same |
| `all_in_one.luau`, `gen_all.py` | **The way it goes in (26 Dec): all six parts in one go.** `python gen_all.py <folder>` makes the pieces to paste; `shared.FMrun("dry" / "apply" / "undo")`, all or nothing. Also changes the child `Round2` where a script has one |
| `install.luau` (made by `gen_install.py`) | `dry`, `apply`, `undo`, all or nothing. Goes in LAST. Not used: `all_in_one.luau` did it |
| `test.luau`, `test_server.luau`, `test_client.luau` | 62, 53 and 35 checks (`lune run`): the order, the server's rules, and the client script in a fake game (taps alive? a button or arrow there?). Planted faults are caught |

## The steps
| Step | The child | Starts it | Goes on when |
|---|---|---|---|
| Bench | lies at the loaded bar, 10 reps | server puts the player on the bench | server counts rep 10 |
| Ready | GROW! | `First.Grow` | tap |
| Grow | stands up, grows | off the machine, then `GrowthFX.Play({ first = true })` | server says size 1 |
| Ned | points and laughs | on the bench again, `First.Hold(1)` | scene over (6 s at most) |
| Race | 8 reps | `FirstNed.Start` (server), then `FirstRace.Start(bench)` | money's server counted 8 reps |
| Walk (only when no bench beside is free) | arrow to the real Ned, F = he loses | as today, with the old win card | the win |
| Coins | coins fly in | `FX.NedLoses` into the real counter (`UIBus.CoinPill`), with the coins money really paid | counted (7 s at most) |
| Shop | one card: the POWER BAR | `First.Card` | bought, two reps (taps count after 6 s), or 30 s. Then the child stands up |

Walks off: the step stays. Leaves the game: comes back at the same step. **Never the shop before Ned's coins:** a new player owns 0 coins (the 1,000 we saw is the group gift), so without Ned's 1,000 the POWER BAR can't be paid.
**An old save never gets the new start**, also one that never grew but has lifted (26 Dec, the coordinator's rule: for old saves only the body size changes). Before, it would have gotten the 10-rep bar.

## Decided
1. **Switch names.** Server sets `FirstMinute` (true / nil) and saves `FirstButtons`; client sets `FirstMinutePause`. Nobody else writes them.
2. **One owner for taps: lifting.** It has the keys (Space, E, A), the finger, the click and the one kept tap. Menus' LIFT only calls `FirstLift.Lift()`. `First.Busy` is not used, or two taps would be kept. Menus' own keys stay only for GROW.
3. **One green glow: menus.** `First.Good` follows lifting's attribute `FirstMinuteGlow`. `FirstLift.BindButton` is not used.
4. **On the machine only STOP stays** (small, top right as today): a child must always be able to get off. Weight, stamina, Auto, fire % and CHANGE are hidden by lifting, their screen.
4b. **The STOP** is one small button on every device, PC too (coordinator, 26 Dec; lifting has built it).
5. **Coins and the race are money's** (`Server.FirstNed`, `FirstReps`, `UIBus.CoinPill`): drawn only with what the server really paid, first at Ned. Rep 1 shows no coins.
6. **Voice:** "ONE!" and Ned's laugh are computer voices of ours that are already uploaded (lifting found them). Nobody has listened to them yet.
7. **First growth = idea 1** (owner, 26 Dec): size 6 at once, 5'4", for good, one moment. The new body comes on at the growth, BEFORE is size 0, no height in any text. Bodies builds it, for all players, so the 50/50 test compares only the new minute. **The first minute waits for it.**
8. **Who gets it: money's `Config.FirstMinute`** (`Fresh`, `Is`) and one number on Creator Hub, `FirstMinute_Share`. My own split is taken out, two splits would have disagreed.
9. **Ned's face in the fight bar** is allowed as one picture, head and collar only (owner, 26 Dec). Menus decides after the first Play.
10. **Shop = one card, not the Store window.** The Store sells for Robux, and the first minute shows no Robux offer. The card buys the POWER BAR for coins on the spot. Nobody must buy: it goes after 30 s or after two reps, and the tutorial's arrow to Coach Dex stays.
11. **Got off = free.** The server puts a child on the bench at the start, after the growth and after a respawn, never after they got off themselves.
12. **The first minute ends by itself** when it isn't one any more: grown twice, the bar bought elsewhere, 60 reps or 10 minutes in one visit, or a phone whose script never came. In it reps cost no stamina, so it must not last.
14. **Joining (26 Dec, fresh review):** the child is put on a bench whose neighbour is free, or Ned has no place; the growth may take 22 s (was 14, close to the scene's length on a slow phone); the start spot doesn't pull anybody off a bench.
15. **Accepted:** at share 0 a never-grown player who joins in a server's first 5 s may wait up to 5 s for Configs. Going back to v5026: a child who stopped between Ned and the shop has a step number v5026 doesn't know; the calm tutorial screen stays for them. Share 0 is the better way back.
13. **A scene waits for the bar:** the server counts a rep when it begins, so GROW and YOU WIN! come when the bar is up (0.8 s at most).

## What the first Plays changed (26 Dec)
| Seen | Now |
|---|---|
| The first reps from 12 studs away: the menu's camera was still busy when the child lay down | `near()` in the client: the lift camera comes the moment it can (`LiftView.On`) |
| Ned's laugh and the race outside a phone's picture | `LiftView.Beside`: the camera stands between the two, back to you at the shop |
| After STOP the camera kept looking straight down | `LiftView.Before(13, 18)`: a normal walking camera |
| No face of Ned on the race bar, then bald ones | `First` reads `AnimationConstraint` and `RigidConstraint` (hair). **Live 3D heads, nothing uploaded** |
| Coins flew to a counter nobody saw (the top bar is away on a machine) | `First.Purse`: our own counter under YOU WIN!, then beside the card |
| A second green button (TAP TO GROW) under GROW!, the old rep card, the NEW banner over the POWER BAR | away in the first minute; the banner waits 8 s more after it |
| Gym-goers in front of the camera, one inside the growth, your trainer in it too | they fade for this child only (`NpcLookClient`, `TrainerCameraFade`) |
| A gym-goer could take the bench beside the child | he doesn't while a child within 12 studs is in the first minute (`GymGoerService`) |

## What the fresh review changed (26 Dec)
| Seen | Now |
|---|---|
| After BUY the LIFT button was gone and the whole old lift screen came up at once | the server ends it with the child standing (`Core`, Done) |
| Then nothing said what to do next: the tutorial counts as done at that point | a line "Tap here to train BACK!", only for the new start at growth 1 and only when the tutorial is over (`IconMenus/Calm`). The line itself is the button: list, GO, next machine, played by hand |
| No free bench beside: back on a bench there was only STOP | LIFT is there in the Walk step too |
| The card could be tapped away after 3 s | 6 s |
| GROW! could be pressed by a leftover tap | it ignores taps for 1 s |
| The North Star stand's Robux price stood behind the growth | its screens are off during the growth |
| LIFT! was dead for 3.6 s after the 4th rep of the race: the 95 lb record's own big lift held the bar, unseen | no record scene during the first minute (`MachineClient.showPersonalRecord`). Runner: a rep at least every 2.2 s |
| Ned beaten with F: old win card and POWER BAR card together | the POWER BAR waits for the old card (it is `ArmResult`, not `ResultCard`: my first repair asked the wrong one, and so did my test) |
| Who trained elsewhere when a limit hit was thrown off | only from the card the child stands up |
| Ned's defeat came after the card | he stands beaten 0.8 s after the win, the card waits for it |

**Left for later (small):** "10 LB" of hidden dumbbells floats in the growth picture (every growth, old); TRAIN key flashes 0.2 s before the growth; the first view shows the child's face upside down.

**Decided:** next to a bench in the shop step both E TRAIN and the card are there: the card closes by itself after two reps, so neither is a trap. Joining again after GROW! was missed: GROW! waits at the start spot.

## Checked in Play (temporary data)
Whole minute on 568x320, 844x390 and PC, by taps, Space and mouse; joined again at 3 reps, 10 reps, grown, Ned beaten; got off in every step while tapping 14 times a second; 0.35 s delay added to the connection; an old save that never grew (sees today's start), one with 14 growths; sizes at 14, 17 and 21 as in the bodies' table. The check for it: block `newstart` in `GymArcCheck`.
**Not tested:** a real phone or tablet, a controller, several new children at once, how the voices sound, the split at 50 on real servers.

## Still open
SHOP, BODY, ITEMS, MORE one by one: now they all come when the minute is over (menus' `First.Pop` is ready). After the test.
