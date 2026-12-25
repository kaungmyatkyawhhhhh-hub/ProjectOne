# Lifting, before the publish (25 Dec 2026)

Step 5 of `Progress/2026-12-25 Everything before the publish.md`. In the game since v4954 (saved, not published).

| Item | Switch (true = on) | Script |
|---|---|---|
| PR attempt is the heaviest | ReplicatedStorage `PRHeaviest` | PlateRack + its Round2, PRAttempt, IntensityClient, MachineService |
| NPCs fade out of your view while you lift | ReplicatedStorage `NpcClearView` | NpcLookClient (it already faded NPCs at the lens) |
| Steel and gold stand boards | `Workspace.Gym.NorthStarStandV6` `SteelBoards` | StandBoards (new, Shared.UI), StandV6Client |

Undo: switch off, or go back to the scripts of v4946. `patch.luau` holds every edit, old text and new text.

## PR on paper
- Before: PR loads the working max, Heavy 1.15 x it. PR lighter than Heavy in 5,343 of 5,391 cases (every bar weight, three spurt levels, best bar).
- After: one plate step over Heavy (1.15 to 1.22 x the working max; the game's limit is 1.3 x). Checked again over all five bars, 23,115 cases: never lighter than Heavy; in 660 it ties, because the bar is full.
- One PR rep: EXP 1.6 x and stamina 3.4 x a working rep, before and after (paid by level, not by plates). Never over the stamina bar, never the 4 s rest lock.
- Coins: the PR rep counts 1.3 in its set of ten instead of 1.0 = at most +3% on that one set. It happens once per new weight, so well inside 5% a minute.
- After the attempt the working weight goes back on by itself. Without that the next reps would be Heavy reps (1.4 x EXP).
- The banner says the weight on the bar. The saved best stays the working max (4 Dec rule): saving the heavier one would unlock weights early and raise EXP.

## Played on temporary data (PC, and lifting at phone size)
| Check | Before | Now |
|---|---|---|
| New best against Heavy (working max 455) | 455 against 515 | 525 against 515 |
| Same new-best lift, switch off / on | +1,625 coins, +13.8 EXP, -30 stamina | the same |
| Won attempt | | record counted, bar back to 455 by itself; also after a miss |
| New best picked, then STOP | client stayed armed (found by the checker) | cleared |
| NPC between camera and lifter | body over the screen | gone, name tag too; back when he has passed or you leave |
| Stand boards | black, tiny words | steel and gold; three perks, big numbers |

A separate checker read the code and pictures and found: PR lighter than Heavy on a full smaller bar, the armed flag left after STOP, side-board words too small. All three fixed after that check, then played again by the author.

Not seen in Play: "Sold out" and "Over" boards; the two-perk board after its last layout change.
Known and left: a cheater can send PRArm before every rep (older than this change); an NPC whose body is rebuilt while faded can show a tag for a moment.
