# Code clean-up: who owns what (31 Dec 2026)
Owner: "Analyze my entire codebase, identify tightly coupled systems, duplicated logic, unnecessary dependencies... implement a modular architecture... Do not break existing functionality."

**Measured first:** 338 files, no hidden globals, one circle, 235 lines of exact copies. So no rewrite and no framework: five small modules with one owner each, a safety net at the start, the proven bugs, and a check that keeps it so.

| New module | Owns |
|---|---|
| `client/Windows.lua` | which window is open, who holds the driving keys, Backspace |
| `client/Ask.lua` | asking the server for something, with a time limit |
| `shared/HourCap.lua` | every "so much cash per hour" limit |
| `shared/Who.lua` | finding a player's car, body and place |
| `shared/Money.lua` | how money is written ("$1,234", "-$500") |

Gone (nobody used them): `Cutscene`, `DealerArt`, `GlassFilm`.

**Bugs found and repaired:** a fault while the map is built no longer keeps everybody at the loading screen; a robber can't slip into a race; GG Fest measures the player, not the car park; Backspace that closes a petrol pump or market window no longer puts the car back on the road; police tickets have an hour limit ($60,000 per officer, then a tenth).

**Keeps it so:** `python tools/arch_check.py` (part of the one-button check), `python tools/server_start_test.py`, `python tools/ui_pack/test_windows.py`.

**Undo:** commit 2abcf0cb5, or saved version 3401.
**Open:** a robber left out of a race still sees the 0:00 card; `tools/sound/test_layers.py` fails now and then (it did before too).
