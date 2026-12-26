# Menu look A (owner 26 Dec: "Use A"), session gym-arc-older-look

**State 26 Dec: written and tested offline. NOT in the game, no picture uploaded, never seen in Play.** Own version, after three-fixes and speed. Pictures: `sheet_phone.jpg`, `sheet_pc.jpg` (drawn from the real code; grey circles = the live character or a picture the drawing tool cannot show).

One switch: `Config.GlowUI.Switch.IconLookA` (Studio: Workspace attribute `TestIconLookA`). Off = exactly the look before. Everything central: `Shared/UI/IconMenus/LookA` (colours, letters, lines), `Config/IconArt` (`Real` = the pictures, `As` / `Thing` = which thing has which).

What makes it A: flat blue-grey cards, Oswald Bold in capitals, one gold bar with the word alone, gold only for bar + chosen card + best thing, green = go, red = close, blue-grey progress bars, no wheel, noise or glow. Phones: flat windows, no tilt.

## Put it in
1. Take the lock. Check that the live scripts still fit: `patch.luau` says so itself (103 exact pieces; if one does not fit, nothing is written). It also fits on top of three-fixes (tried).
2. Upload `Art/UIKit/look_a_26dec/ready/*.png` (108, plain objects only, seen by fresh eyes). One refusal or warning = stop everything, tell the coordinator.
3. Ids into `ids.json`, `python put_ids.py ids.json`, run `ids.luau`.
4. `TestIconLookA` = true, Play, run `look_check.luau` on the client. It must FAIL without the look and PASS with it.
5. Picture every window (list below) on phone and PC size, fresh viewer, GymArcCheck FULL, then set `IconLookA = true`, save as its own version. Remove Test attributes.

## Tested offline
| Check | Result |
|---|---|
| Switch off, 50 screens x 7 sizes | every value the same as today |
| Switch on, all text / overlap / tap checks | pass, also on top of three-fixes |
| Pieces drawn on phone windows (50 screens) | 9,554 -> 6,253, a third less |
| Changed base script | nothing written |
| Every thing its picture | 108 listed, 108 files, none empty |
| Old pictures (packs, Config/UI, HudIcons, Boosts, small stat icons) | swapped by one table, `IconArt.Old2New`; `look_check.luau` names any that is left |

Not measured: script time and real draw calls (Studio).

## Windows to tick off (D = drawn offline, S = seen in the game)
| Window | D | S | Window | D | S |
|---|---|---|---|---|---|
| Shop: Best, Boosts, Packs, Chances | x | | Trainers, Agency | | |
| Items: Bag, Auras, Bars, Ranks | x | | Trainer roll | | |
| More | x | | Genes | | |
| Daily: Gifts, Workout | x | | Crew | | |
| Xmas: Days, Prizes, Climb, Present | x | | Stats | | |
| North Star page | x | | Poses | | |
| Your Road, stars | x | | Codes, Updates | | |
| Walking screen: buttons, item bar, goal card | x | | Sound, Settings | | |
| Lifting screen (LiftSoul) | | | Coach Dex's shop + Skins | | |
| Body | | | Plate shop, Meal shop | | |
| Pass (XmasPass) | | | Starter pack, Gift picker, Winter lifts | | |
| Top / leaderboard | | | Arm ladder, arm result | | |
| Aura roll + reveal | | | Dumbbell picker, Spurt needs, Like reward, Launch info | | |
| Boss card, Coach's words, Guide, Tutorial, Tour | | | Toasts, chips, rare pull banner, rank up | | |
| Prompts in the world, machine key | | | Titan mode, perfect rep, spotlight | | |

The empty D rows are older windows: `IconMenus/Dress` paints them, and the offline test cannot open them.

## Open
- Fresh eyes 26 Dec on all 108: no person, skin, blood, brand logo. Fixed after it: gift ribbons, shop bag, crew, stamina drink, wipes, x3 and x10 genes, the green jug now says AUTO MIX (green MONSTER looked like the real energy drink).
- A fresh viewer gave the drawn windows 6.5 of 10: clear and consistent, but a bit grey and flat next to the top simulators. Fixed since: gold, bars, North Star title, look-alike tubs, Codes.
- In the hand, not changed (list for later): Titan (gold lantern), Beast (horned globe), Monster (reactor) do not match their pictures; Shake (black lid) only partly.
- North Star's three product pictures are the older dark squares (the sale ends 27 Dec 14:30).
- Aura cards use the pictures already in the game; they change with the "only light" auras (waits for the owner).
- Names an outside eye noticed, not changed: "Monster Mix" (energy drink), boss "Sam Sulky" (a real bodybuilder's name is close).
- Own live character: comes from the player, no body is baked into anything.

The new shaker, jug, tub, meal box, gift, bag and pins exist only as PICTURES. Before one becomes a thing in the game it goes through the 3D skill and model_gate.py.
