# The first growth you can see (body-limbs, 26 Dec 2026)

**Status, 26 Dec: the owner picked idea 1 ("For first growth i think 1 is better"). The patch is written and tested offline. Nothing is in the place; it goes in after the publish, when the coordinator says go.** No new shapes, no uploads. Part of the new first minute (notes folder of the coordinator, `first_minute/`; the picture `first_growth.jpg` is there, not in git: body picture).

## The patch (idea 1)
**What a player gets.** Before the first growth: the stock body, arms hanging. Growth Spurt 1: size 6 on every part and 5'4.3", in one moment. Growths 2 to 19 follow the table below; from 20 on every part wears the size of its growth. For everybody in the server, not only the test half of the new first minute, so that test compares the minute and not the body.

| Script | Change |
|---|---|
| `Config.GrowthSpurts` | the table, the switch, `GetHeight` with the new heights, no height creep before growth 1 |
| `Config.Muscles` | `GrowthLook`: a muscle is drawn as the bigger of today's rule and the table; a new player's first bar stays at size 0. The size curve keeps the old heights |
| `Config.PosingComp` | contest classes: two height limits move, so every growth stays in its class |
| `Server.BodyService` | uses `GrowthLook`; the ranks' old extra goes (next chapter); at a growth, size and height go out in one step (today the size comes .37 s later) |
| `VFX.GrowthFX` | at Growth Spurt 1 the gold figure stays until this screen has size 6 on, 2 s longer at most |
| `StageBodyClient` | loads size 6 ahead while size 0 is on; size 0's hanging arms 5 degrees further in; attribute `BodySizeOn` on your own player = the size this screen really shows |

**Switch, one for all of it:** number attribute `FirstGrowth` on the ModuleScript `ReplicatedStorage.Shared.Config.GrowthSpurts` = a second in `os.time()`. From the start everybody in a server with the attribute has the new sizes and heights. The number only says who counts as new: players who first joined at or after it keep size 0 until their first growth. In Studio, for a try: 1, set before Play. Taken off = the bodies, heights and the old extra of today again. If somebody takes `NewBodies` off, take this one off too.

## Out with it: the ranks' old extra (coordinator, 26 Dec; the owner can still object)
`BodyService.PublishData` made single muscle groups bigger by the save's rank counter (`data.alter.highest`): arms x1.12 from 10, legs x1.12 from 15, shoulders x1.13 and back x1.08 from 20. Since the replan that counter rises with the growths. So from growth 14 on players do not wear the row the owner approved, and parts shrink at two growths. It never showed in my tests: the counter stood at 0 there. Sizes right after the growth and with a full bar, trunk / upper arm / forearm / thigh / shin:
| Growth (counter) | Today, new bar | With the patch | Today, full bar | With the patch | Loses at most |
|---|---|---|---|---|---|
| 14 (11) | 14/16/17/14/14 | 16/16/16/15/15 | 15/18/20/15/15 | 16/16/16/15/15 | 4 |
| 15 (12) | 15/18/20/15/15 | 16/17/17/16/16 | 16/20/22/16/16 | 16/17/17/16/16 | 5 |
| 16 (13) | 16/20/22/16/16 | 17/17/17/17/17 | 17/23/25/17/17 | 17/17/17/17/17 | 8 |
| 17 (15) | 17/17/17/25/25 | 18/18/18/17/17 | 18/18/18/25/25 | 18/18/18/18/18 | 8 |
| 18 (16) | 18/18/18/25/25 | 19/19/19/18/18 | 19/19/19/25/25 | 19/19/19/19/19 | 7 |
| 19 (17) | 19/19/19/25/25 | 19/20/20/19/19 | 20/20/20/25/25 | 20/20/20/20/20 | 6 |
| 20 (19) | 20/20/20/25/25 | 20/20/20/20/20 | 21/21/21/25/25 | 21/21/21/21/21 | 5 |
| 21 (20) | 24/24/21/21/21 | 21 all | 24/24/22/22/22 | 22 all | 3 |
| 22 (21) | 24/24/22/22/22 | 22 all | 25/25/23/23/23 | 23 all | 2 |
| 23 (23) | 25/25/23/23/23 | 23 all | 25/25/24/24/24 | 24 all | 2 |
| 24 (24) | 25/25/24/24/24 | 24 all | 25 all | 25 all | 1 |
Growths 1 to 13 and 25 lose nothing. A part that is trained far past its goal keeps its size either way.

**Which old saves land there** (`PlayerData`, replan step: growth = 6 + round(alter x 19 / 25)): alter 10, 11 -> growth 14; 12 -> 15; 13 -> 16; 14, 15 -> 17; 16 -> 18; 17 -> 19; 18, 19 -> 20; 20 -> 21; 21 -> 22; 22, 23 -> 23; 24 -> 24; 25 -> 25. A save with growths only, up to 6, or with alter 9 or less stays at 13 or below. In the old game alter 10 was about 5.5 hours of play and alter 15 about 8 (note of 29 Oct). **How many players that is can't be read from code:** `count_high_saves.luau` counts them from the board `LB2_Alters` (read only, no names, about 5 s in Studio). Known so far: 885 saves had reached any alter at all by 5 Nov. Whoever has not been back since the publish never saw the extra on the new bodies and does not see it go.

## How to put it in
1. Lock held, own turn after money (onboarding's README has the order). `dry_run.luau`: changes nothing; every line must say `0 bad, compiles`. `count_high_saves.luau` in the same hold.
2. `install.luau`: the scripts change, the switch stays off. Everything is as before.
3. Attribute `FirstGrowth` = 1, Play on temporary data. `GymArcDoctorFirstGrowth.luau` (its head says how): `Body(out, 0)` standing still; `Watch(out, 1, 60)` and do the growth; `Watch` for 2; then the walk: `Step(n)` on the server, 4 s, `Body(out, n)` on the client for 0 to 25. The body checks of the client Doctor at 0, 6, 17 and 25. One look at normal distance at 0, 1, 14, 17 and 21.
4. For the publish: `FirstGrowth` = the planned publish + 20 minutes, saved with the place, and the owner does **Restart Servers (outdated only) right after publishing**, within those minutes. Else somebody who begins on an old server counts as new and goes from size 1 back to 0, and somebody who gets from a new server into an old one is smaller there. Whoever begins in the first 20 minutes keeps today's first bar and gets size 6 at the growth like everybody. If the publish slips, set a new time. Not in a version without onboarding's patch: it keeps a tap from skipping the first growth.
`remove.luau` takes everything out again and clears the switch.

**For the growth scene** (onboarding, auras): the new shapes get ready from the moment `GrowthFX` puts `GrowthCharge` on the character; that takes about 1.9 s, and the gold figure goes after about 2.3 s (`GrowTransformSeconds` 4). Don't make that shorter: a tap that skips the three pushes brings the body back after about 1.4 s, still in the old shape. Onboarding blocks that tap for Growth Spurt 1 (`order_edits.luau` in their folder). "NOW!" can wait for `BodySizeOn` >= 6. "You grew! Muscle tier N" at 25, 50, 75 % of the first bar would be untrue now.

## Tests
In `test/`, `LUNE=<path to lune>`:
- `numbers.luau`: the server's rules and the client's size rule on thousands of made-up saves. `numbers.luau today` asks today's scripts for the same and must FAIL. `numbers.luau losers` prints the lists above.
- `run_scenes.sh`: the real client script in a stand-in world (growth, table, arms, doctor). `run_scenes.sh today` must FAIL.
- `fits.luau [folder]`: every edit goes in next to the other sessions' patches, compiles and comes out letter for letter.
- `../../2026-12-26 body v19/test/run_all.sh` with `FIRST=on` and `FIRST=off` in front: the 57 older body scenes.
- `make_live.luau` puts the two live texts together (v4988).

**Results, 26 Dec:** `numbers.luau` 16 of 16 (today's scripts: 8 FAIL): a new player keeps size 0 in 400 ways of training; growth 1 = size 6 everywhere and 5'4.3"; 0 to 25 with a real rank counter, no part gets smaller at any of 286 looks; 20,000 made-up old saves, nobody smaller or shorter but for the ranks' extra, 12,600 of them bigger by up to 5; switch off = today letter for letter (6,000). Scenes ALL PASS (today: growth, arms and doctor FAIL). `reveal.luau` 7 of 7 (today 3 FAIL). The 57 older body scenes: 0 with a FAIL, with the switch on and off.

**Second agent (not the author), two rounds:** could not break the size, height and extra rules (3,224 saves with every rank counter, 400 made-up lives with 10,000 growths, odd and broken saves, respawns, other players' growths on my screen). It found and I repaired: the arm code could wind arms into the body if the engine hands a pose back with a rounding error; the old body could show again at the first growth after a tap or on a slow connection; the in-game check let crossed arms pass. Left: whoever grows within seconds of joining on a slow download still sees the pop; a tap at growths 2 and later shows the old size for about half a second, as today.

**Only the game can tell:** the arms of size 0 (does the engine hand a pose back exactly; the code now holds either way), the first growth on a real phone, once with constant tapping, and growths 14, 17 and 21 at normal distance.

## Known and left
- A muscle trained far past its goal still gives a size back at a growth: at 1.1 times the goal on every muscle growths 2 to 7 take nothing away any more (today 36 % of them), at 1.3 times 11 % (today 96 %), at 1.6 times 44 % (today 100 %). Growths 8 to 19 as today from 1.3 times on.
- The price of "the bigger of both": in growths 1 to 10 a muscle must be trained much further past its goal before it shows alone (biceps at growth 1 about 3 times, today 2).
- **Growths 20 to 25 change no shape in the growth itself:** the next size comes on at 60 % of the bar before it, as today; the growth moves only the height. Making those visible as well would take that early size away from people who have it.
- 6'0" is reached at growth 16, one earlier: the dunk and the title "Grow to 6'0"" with it.

## Why today's first growth looks like nothing, or like shrinking
1. **Size 0 holds its arms out, size 1 lets them hang.** Over the hands size 0 is wider. Game picture of 25 Dec, measured by me: hands 174 px at size 0, 162 at size 1; upper arms 145 and 150 (auras' count: 175 / 162, 144 / 149). The stock arms are modelled leaning out 11 degrees. **The row the owner approved shows size 0 with its arms 5 degrees further in than the game does. That was my mistake in the drawing tool.**
2. **The new shape does not wait for the growth.** Trained evenly, the body puts on size 1 at 60 % of the first bar, in the middle of a set, and the growth itself moves only the height: 0.7 inch, 1 pixel on a phone (`curve.luau`, settings of 23 Dec). Trained on bench and squat only, the parts change anywhere from 15 to 91 % of the bar; at the growth forearms, hands and shins go 0 to 1 and the thighs even go back from 2 to 1 (found by the checker, by the code).

**So with either idea: size 0 stays on until the growth, and the new shape comes on in the growth.** Checks to write first, both fail today: "at Growth Spurt 1 every part's shape changes, none gets smaller" and "after it the body is wider over hands and upper arms than before".

## The two ideas, measured in the game's pose
The drawing now gives the widths of the game pictures at sizes 0, 1 and 5 to within 3 % (`pose_fit.py`). Against size 0 as the game stands now:
| | Over the hands | Arms and shoulders | Outline that changes | Fresh viewer, phone / near, 0 to 10 |
|---|---|---|---|---|
| Now, size 1, 5'0.7" | **-5 %** | +4 % | 13 % | 3 / 4 and 4 / 5: "too weak", "slightly narrower" |
| **1: size 6 at once, 5'4", for good** | +12 % | +28 % | 35 % | 7 / 8 and 8 / 9: "proud" |
| **2, first step: wide like size 9, still 5'0.7"** | +8 % | +25 % | 28 % | 8 / 8: "proud" |
| **2, about 30 s later: size 6, 5'4", for good** (against the first step) | +3 % | +2 % | 13 % | 3 / 4: "fine", "needs a clear signal" |
Both end with the same body. In idea 2 no width goes down at any step: the wide look turns into height. A good moment for the second step is the win against Ned. One viewer called 2 the best over the whole minute and 1 "a close second". My pick is 1: nearly as strong, one moment, much less to build and to go wrong.

Viewers = two fresh ones, unnamed pictures, phone size first, stills without motion or effect; a third saw an earlier drawing with the wrong pose (not counted here).

**Tried and dropped**
- Pumped, then back to size 1, or to 5: "plainly feels like losing something", even though he gets taller (pumped 10 to 5: 4 of 10 the wrong way).
- Size 4 and under: too small in the game's pose (+4 % over the hands).
- Only the arms further ahead (9 or 10 on body 6): hardly changes the outline (35 to 37 %).

## The way to 6'6" stays as long (the same for both ideas)
The goals (EXP) of growths 2 to 25 stay. Only which size belongs to which growth changes, until it meets today's row at growth 20. Arms, trunk and legs take turns, so every growth has a new shape; never more than one size apart (all pairs were measured to fit).
| Growth | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 | 20 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| arms | 6 | 7 | 8 | 9 | 9 | 10 | 11 | 11 | 12 | 13 | 14 | 14 | 15 | 16 | 17 | 17 | 18 | 19 | 20 | 20 |
| trunk | 6 | 7 | 7 | 8 | 9 | 10 | 10 | 11 | 12 | 13 | 13 | 14 | 15 | 16 | 16 | 17 | 18 | 19 | 19 | 20 |
| legs | 6 | 6 | 7 | 8 | 9 | 9 | 10 | 11 | 12 | 12 | 13 | 14 | 15 | 15 | 16 | 17 | 17 | 18 | 19 | 20 |
| height, inches | 64.3 | 64.9 | 65.4 | 65.9 | 66.4 | 67.0 | 67.5 | 68.0 | 68.6 | 69.1 | 69.6 | 70.2 | 70.7 | 71.2 | 71.7 | 72.3 | 72.8 | 73.3 | 73.9 | 74.4 |

**The price:** growths 2 to 20 show about a quarter less. Outline step: mean 5.0 % today, 3.7 % then; smallest 3.7 % today, 2.5 % then.

**Old saves, so that nobody gets smaller:**
- Every part wears the bigger of the table and what today's rule gives it. A muscle trained far past its goal is ahead of the table today (forearms at 1.5 times the goal at growth 11 wear about size 15), and past 60 % of a bar everybody already wears the next size.
- "Size 0 until the growth" only for players who start after the update; someone halfway through the first bar keeps size 1.
- From rank 10 (growth 14) on the ranks' old extra goes, see above; nobody below that gets smaller.
- Players at growth 1 to 19 get bigger once, by up to 5 sizes. If they must keep exactly today's body, a mark on old saves can do that; then a new player looks stronger than an old one with more growths.
- Growths 20 to 25 don't change. Heights stay between 5'0" and 6'6"; the numbers in between move, which is the owner's call too.

## Fits both
- **Size 0 with its arms hanging, as in the approved row** (a pose, no new shape): size 0 is then 9 % narrower over the hands, so any first growth shows more, and even today's size 1 is wider than size 0.
- **Pumped arms while lifting** (not drawn, not measured): one or two arm sizes up during a set, back down after it. The hands belong to the forearm's size, so the grip must be tested on every machine.

## Files of the drawings
`measure.py` (outline per size, the drawing tool's old pose), `pose_fit.py` + `game_pose.py` + `sink.py` (the game's pose), `spread.py` (later growths), `curve.luau` (when the shape changes today), `pic.sh` + `pic_first.py` + `sheet.py` (the picture: `pic.sh k zafi 1,1,1,0.91336 3800x900 400 6.7`, AIR=2.6 MZ=2.95). They import each other from, and write to, the session's scratch folder `scratchpad/first`. Run the Python from `Art/BodyAI/out/stock_grow_20dec/sw_v21z`.
