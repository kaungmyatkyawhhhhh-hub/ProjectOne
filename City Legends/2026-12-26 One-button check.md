---
tags: [city-legends, testing, tool]
created: 2026-12-26
---
# The one-button check (26 Dec 2026)

Ordered in [[2026-12-26 Work faster]]. One start in Studio, one script that waits and prints one table. Nobody presses Play. SHORT after every job, FULL before every publish.

## How to use it
**Before you take the Studio turn:** `python tools/one_check/city_check.py offline`, in the background (about 60 s, more on a busy PC). It runs every test that needs no Studio. What passes is remembered: the check right after it skips those rows and says so, unless a file in `src/` changed meanwhile.

Then send both calls in the same message. Studio must be in Edit, nothing else running.
1. `execute_luau`, Edit (`python tools/one_check/city_check.py call` prints this line):
   `local f = game:GetService("InsertService"):LoadAsset(75536435379607):FindFirstChild("CityCheck", true) return loadstring(f.Source)().Go(f.Parent, "SHORT")`
   For the big one: `"FULL"`.
2. `python tools/one_check/city_check.py` from `Games/CityLegends` (FULL: in the background).

The Play starts, ends and puts everything back by itself. Then read the table: `TOTAL PASS` = fine. A FAIL line says what is wrong and where.

## What it looks at
| Row | Fails when |
|---|---|
| place | store name is not the live one, test settings, helpers or materials left, `HttpEnabled` on, wrong clock or radius, a script near 200,000 letters |
| load | menu later than 25 s after the player's own side began (Studio's loading before that does not count), a new player not asked for the language, a returning one asked again |
| first drive | holding GAS alone does not end in a delivery that itself pays, the first car takes over 20 s |
| buy | a test receipt pays wrong, or pays again when it is sent twice |
| hud (TINY "+$225" now and then = the pay line under "LEVEL 3!", `PackKit.band`, too small on phones, not repaired yet) | one of the four buttons is missing, covered or off the screen, a word is cut |
| screens | one of 17 screens does not open by its real buttons, is half empty, has cut words, or does not close |
| sound (v15) | one of our own sounds did not load twice, so the built-in one plays. Somebody else's sound is only a note in the row: Studio may be refused it |
| save | any value in the save (about 90: cash, cars, levels, crates, plates, paint, goals, receipts ...) is not the same after leaving and joining |
| errors | any script error, or a part of the game that says it failed, on the player's or the server's side |
| put back | a script is not letter by letter what it was |
| words, names, upgrades | the offline tests: `strings_check.py`, `undeclared.py` and `few_values.py` (a call that gives a function too few values, made after the jail fault), `stages/run.py` |
| modules (31 Dec) | a script requires a module that is not there, uses a name nobody has, closes a new circle, or waits for a map part without a limit (`tools/arch_check.py`) |
| server start (offline and FULL, 31 Dec) | a broken map or market stops the saves from loading, a refused NEXT is lost (`tools/server_start_test.py`) |
| money (offline and FULL) | a known way to get money for free works again (`tools/market/money_holes/run.py`) |
| FULL: save 2, drive | the same with a real second join |
| FULL: crates | price, car waiting at the airport, SKIP and OK |
| FULL: guns (v12) | the crate gives the gun, it is in the hand |
| FULL: robbery | ATM by the hand game (12 flying notes, one red pack on purpose: alarm and star), its screen opens and closes, star, officer stand-in, jail, bail price, back on the street in your own car |
| FULL: chauffeur | it does not open or close on foot |
| FULL: save 3, weak phone, screens my | the save after crate and robbery, low-end mode is on, every screen again in Burmese on the turning glass |
| FULL: pc, screens pc | the PC layout with the turning glass windows: every screen again |
| FULL: crate phone, crate pc, scripts | the crate opening's own tests; every script in Studio = the repo |

Under the table stands one line about Studio itself (start, stop, least free memory). It is never a FAIL: high numbers mean a slow PC.

It plays in a save store and leaderboards of its own, never in `CityLegends_v1`; it checks that before every Play, and even a wrong publish in the middle would still use the real saves. It never touches a button that costs Robux. Only one check at a time: a second start is refused. If Studio was closed in the middle: start it with `{ force = true }`, that puts everything back first. A script that somebody else changed during the check keeps their text; only the test's own words are taken out, and the row "put back" names it.

## Results on 26 Dec
| Run | Time | Result |
|---|---|---|
| FULL, nothing planted | 8 min 18 s (limit 12 min) | **31 of 31 PASS** |
| FULL, five planted faults | 8 min 33 s | **5 of 5 caught**, each in its own row with the right words |
| SHORT, nothing planted | 2 min 6 s (limit 3 min) | **12 of 12 PASS** |
| SHORT, six planted faults | 2 min 22 s | **6 of 6 caught**, each in its own row with the right words |

These runs were with versions 5 to 10. **Version 16 (sound row, new load time, two false alarms out) has not run in Studio yet:** it needs one SHORT with `{ plant = "short" }` (7 of 7) and one clean SHORT. The place online is still version 14.

**27 Dec, FULL on 3016 in a fresh Studio: 30 of 34, 610 s, no fault of the game found.** save 2 "XP was 97, after the rejoin 31": level 6 was reached at the join, the points start over (level-up cash paid, nothing lost). crates "a $90000 crate took $87600": the goal "Reach level 5" paid its $2,400 in the same second, the books say -90000. Both tests repaired in version 16. scripts: three study scripts only on disk. load 4 "menu after 30 s": the game's own part was 5.9 s and the PC had 0.5 GB of memory free, the three joins before took 10 to 12 s; probably the PC, not proven, look at it again in the next run.

**It found two real faults on its first day,** both in the live game, both fixed in Studio, not published yet:
1. **After jail no car.** Live since version 2833 (26 December): everyone who left the lockup (bail, time served, breakout) stayed there without a car: the server asked for a start point without naming the player and broke off. After a breakout the stars were missing too. Fixed in `server/Crime.lua` (`release`). Lesson: when a function gets a new argument, search every caller, also the ones that go through `ctx`.
2. **Menu > More > Dealer opened nothing** while the player sat in the car (since 24 December). The dealer asked "is a window open?" before the menu had finished closing. Fixed in `client/MainMenu.lua` (`outOfMenu`).

## The proof: planted faults
`Go(f.Parent, "SHORT", { plant = "short" })`; the last line then counts the caught ones. List: `tools/one_check/Plants.luau`.
| Planted | Caught by |
|---|---|
| `PreviewHour` left in the place | place |
| Shop button outside the driving screen | hud |
| Leaderboard card does nothing | screens |
| Script error behind the Houses page | errors |
| Receipt paid twice | buy |
| Level not written into the save | save |
| A sound number that does not exist | sound (not run yet) |
| FULL: first delivery pays nothing | first drive |
| FULL: crate takes the money twice | crates |
| FULL: no car after the lockup (this one was real) | robbery |
| FULL: low-end mode never starts | weak phone |

## When you change it
- Files: `tools/one_check/CityCheck.luau` (its head is the manual), `Plants.luau`, `city_check.py`, `known_names.txt`. After a change: `python tools/one_check/city_check.py pack`, then PATCH `imports/sync/city_check.rbxmx` onto asset 75536435379607.
- A new screen: one line in `Check.SCREENS`. A new row: one new planted fault that proves it.
- **`crates`: "a $90000 crate took $87600" is not a fault** (26 Dec): a Legends Path goal of $6,000 x 0.4 = $2,400 was paid in the same moment. Any other difference is one.
- **`save` in SHORT: goals `car2` and `house1` "not there, after the rejoin true", cash + $6,125, level 4 to 6 is not a fault** (26 Dec, twice, version 3001): `fill()` gives cars and a house, `Goals` looks every 5 s and pays in the middle of the row. Adds up to the dollar: 2,000 + 3,750 for the goals, 375 for two levels. To repair in the check: wait 6 s between `fill()` and `snapshot()`.
- A FAIL you did not expect: first read the measured value. Correct the game, or, if no player would see a fault, add it to `Check.KNOWN` with the reason.

- **v17 (27 Dec, packed, not uploaded, not run):** sets `FirstCellOff` so a new player drives instead of starting in the cell, and takes it out again. `few_values.py` no longer mistakes a parameter or another script's table with the same name for a wrong call (four false alarms gone, a planted one still found). `heard` lists new silent sounds until they get a recording: ParkBeep, ScreenWake and the other moving parts.

## What it can't see
A real finger (it calls the button's own code after checking that a finger could reach it), a real phone, two real players, a real purchase, how good something looks or sounds, a button without a sound.

## How it works, for the next tool
- `StudioTestService:ExecutePlayModeAsync(args)` starts a Play from Edit and waits; `EndTest(value)` on the server ends it and hands the value back. The tool call is cut when the Play starts, so start it in `task.spawn` and return first.
- Studio writes every print live into `%LOCALAPPDATA%/Roblox/logs/*_Studio_*_last.log`: that is how the script outside gets the rows.
- One start and stop of a Play costs about 58 s here, because the map is big. SHORT therefore has one visit and loads the save again inside it; FULL does the real second join.
- `ProximityPrompt:InputHoldBegin()` works only while the button is on the screen: turn the camera to it.
- Never press a button by the word "1x": three crates have one, and one costs Robux. By the price.
