---
tags: [gymarc, progress]
---
# One-button check (26 Dec 2026)
`Roblox Playbook/Tools/GymArcCheck.luau` plays GYM ARC by itself in one Studio Play and prints one PASS/FAIL sheet of at most 40 lines. How to use it: skill `verify-gymarc`. The game (v5027 in Studio) was not changed or saved.

## The faults it was shown (planted in Play only, each PASS again after removal)
| # | Fault | Block that says FAIL | Planted by |
|---|---|---|---|
| 1 | a dead machine | machines | author |
| 2 | the Ranks window throws an error | windows + errors | author |
| 3 | the Codes window does not close | windows | author |
| 4 | a card lies over the HUD | hud | author |
| 5 | a server error on every rep | reps + errors | author |
| 6 | VIP shows 999, Roblox says 299 | shop | author |
| 7 | boss Coral is gone | bosses | author |
| 8 | a body without its left foot | people | author |
| 9 | a test flag left ON | place | author |
| 10 | the menu bar 300 px off the screen | hud | second checker, **missed first** |
| 11 | 14 arm wrestling prompts off | prompts | second checker, **missed first** |
| 12 | the Shop has no X | windows | second checker, **missed first** |
| 13 | your own face is gone | people | second checker, **missed first** |
| 14 | a finished set pays no coins | reps (FULL only) | second checker, **missed first** |

**Second checker (not the author), last version, fresh Play:** SHORT 66 s, 9 of 9 PASS; faults 10 to 14 all caught, PASS again after each.

**FULL:** the last whole FULL took 205 s: 15 of 17 blocks PASS. `windows` and `christmas` failed because the new X check looked in the wrong place; after that fix both PASS in the same Play. No whole FULL sheet yet on the very last file.

**Known limits:** the X is looked at, not pressed (the CLICK list asks a person for it). A switched-off machine prompt is excused while a machine of the same name is in use. Several HUD faults at once can end as "hung", which is still a FAIL.

Faults 1 to 9 were shown on earlier versions of the file (1, 4 and 8 again later); 10 to 14 on the last one.

## Time
| | Hand check, 25-26 Dec | GymArcCheck |
|---|---|---|
| Time | 170 min | SHORT about 1 min, FULL about 4 min, plus 1 to 2 min for Play to start |
| Studio calls | 1,032 | 3 |
| Plays | about 42 | 1 |

Not one to one: the hand check also fixed things and looked at more screen sizes.

## For the next session that saves the place
Add `GymArcCheck` as a ModuleScript in `ReplicatedStorage.Tools`, and refresh the Doctor modules there. Until then it has to be pasted into the Play (two pastes).

## Follow-ups (seen, not fixed)
- The small GO arrow stays on while you lift, and can lie on the E key of the machine beside you.
- Before the trainer desk opens, its locked prompt can show E instead of F.
- 148,000 instances in the place; the Doctor warns over 120,000.
- The Doctor measures OVERLAP and SPILL without the cut of a clipping box; the runner takes those lines out itself.
