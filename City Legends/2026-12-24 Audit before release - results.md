# Audit before release: results (24 Dec 2026)

One helper read all server code and the client's start, and proved the worst findings by running the game's own modules outside Roblox. This is the short version. **How each cheat is done is left out on purpose, because this vault is public.** The full report with file, line and proof is on the owner's PC: `Games/CityLegends/build/swarm/audit_report.md`.

The fixes count from the next publish.

## Fixed
| What was wrong | What it does now |
|---|---|
| One player could make everybody else's saves fail | Saves nobody waits for go out at once, then at most one every 6 seconds for each player |
| The place saved to a test store | The live store name is back; it is on the list to check before every publish |
| Races and number plates could be tricked for endless money | False values are refused, plates are bought one at a time, the bag is full at its limit |
| Cut-ups paid whatever the player's game said | At most $8,000 a minute and $200,000 an hour, then a tenth |
| A Robux purchase could be confirmed though nothing was saved | Roblox now asks again on the next visit, and the item is given then, once |
| A paid pass could be missing for a whole visit | Asked up to 5 times |
| Slow load: the player saw $5,000 and a car that doesn't exist | The game waits up to 60 seconds for the real save |
| One error at the start = loading screen for ever | The parts that aren't needed for playing can fail alone |
| Car spawn and house building without a pause | One car a second, one house every 3 seconds |
| Random plates were on sale where Roblox doesn't allow it | Hidden there, like the crates |
| Standing still for 18 minutes: an automatic rejoin | Off. Roblox has no rule for or against it |
| Wheel spins for cash that pay cash | Off. The free spins stay |

The money cheats found later the same day are in [[2026-12-24 Money plan - passes, products, prices]], part 7. Each has a test: `python tools/market/money_holes/run.py`.

## Not done, for after the release
About a dozen smaller points: mostly wrong values that only hurt the cheater, a missing message when a save is taken over by another server, loops that one error would stop. The table "Later" in the full report has them, with the smallest fix for each. Two need the owner:
- **Players on one server:** the place says 60, but the map has 42 house lots. On a full server up to 18 house owners find no lot.
- **There is no ban command yet.**

## Found in order
- **Saves:** one server at a time holds a save. When loading fails the player is sent out and never plays on with an empty save. Leaving in the middle of a purchase loses nothing. The biggest possible save is a quarter of what fits.
- **Robux:** one place hands things out, and prices are read live from Roblox. The crate and wheel odds shown are the odds used.
- **Rules:** players can type in only two places (plate search and reward code), so nothing needs a filter.
- **Test switches:** none of them works for players in a way that hurts.

## Still open questions
- **Music:** four DRIFT PHONK tracks, CLUB RUSH and MIDNIGHT FM: who owns them was not answered (Roblox's limit). The engine recordings come from Creator Store uploaders; I can't tell who really made them.
- **Age questionnaire:** robbery, police and paid random items must be answered truthfully. That can't be seen from the code.
- **What was not measured:** everything that needs real players or the live DataStore.
