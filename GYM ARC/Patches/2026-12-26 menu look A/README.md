# Menu look A (owner 26 Dec: "Use A"), session gym-arc-older-look

**State 27 Dec: IN THE GAME and switched on, v5124 (saved, not published).** The owner chose "Yes, use row 3" (live brushed gold + dark steel, real pictures, strong letters) and "Yes, upload them" for exactly the 109 pictures in `Art/UIKit/look_a_26dec/ready` (all uploaded, no refusal, ids in `ids.json`). He had said NO to the flat colours of the first draft.

One switch: `Config.GlowUI.Switch.IconLookA` (Studio: Workspace attribute `TestIconLookA`). Off = exactly the look before. Everything central: `Shared/UI/IconMenus/LookA` (letters, how calm), `Paint` (the metal, unchanged), `Config/IconArt` (`Real` = the pictures, `As` / `Thing` = which thing has which).

Stays from the live game: brushed gold bar, dark brushed steel with its gradient, gold rim, green metal buttons, red X, rubber window (a bit clearer). New: real pictures, Oswald Bold in capitals, title bar with the word alone, a soft light instead of the weight plate, bright rim only on the picked card and the best thing, VIP perks on their own steel strip. Phones: no tilt.

**Done after his yes:** the older windows (`Dress.luau`) have the brushed steel, gold rim and gradients back; the big band too. One pass over 24 windows on PC and phone, one fresh viewer (7 one style, 7 colour, 6 easy to read, 6 calm, 6 finish), then fixed in one go: title size of Your Road, bigger notes in the title bar, no gold words on gold cards, calmer rare cards with white names, deeper gold bars, room for SAVE, 12,450 with a comma, "60 shoulder reps", the Pump picture in the Christmas present, capitals on the goal card and the sale clock.

**Look at in the first Play:** the older windows (empty D rows below: only the game can open them), the own character on the VIP card (no cut arm, nothing under the button), the Auto Rep page (two small lines in a big panel, painted by another script), lock picture. Not changed, on purpose: Road stars all look alike, the sale page has square pictures (that sale ends 27 Dec).

**Name AUTO MIX** (shown text only, id `MonsterMix` stays), all with the switch on: Boosts.name (bag, tool, messages), Monetization name, PumpShopClient short name, Items short name, the bottle label. By hand, only the owner: the product's own name in the Robux window (Creator Dashboard, "Monster Mix").

## Put it in again (only if it is ever lost)
1. Take the lock. `patch.luau` (130 exact pieces; if one does not fit, nothing is written), then `ids.luau`, then `after_install.luau` by hand (rank badges, Robux gap). `modules/` = exactly what is in the place.
2. Put `look_check.luau` in as `ReplicatedStorage.Tools.LookCheckTemp`, Play with FreshPlayer ON, close Coach Dex's card, `Run()` on the client. It must FAIL with `TestIconLookA` = false and PASS with the look. Take it out before a save.
3. Way back: `IconLookA = false` in `Config.GlowUI`.

## Fixed after the install (27 Dec)
- Lifting screen, Ranks, belts and the blue dumbbells still had old pictures: `IconArt.Old2New` now holds them too. Left on purpose: plain white symbols, aura pictures, worn hats and skins, trainer portraits (not in his upload yes).
- Main screen words taller than the old ones on PC and phone (first try was smaller). On phones 426 words did not grow with their window (Roblox leaves `MaxTextSize` alone under a UIScale): fixed once in `Paint.Write`.
- Dumbbell of Body bigger and steeper, soft light behind every main button. Empty bars have a steel edge. Even gap at the Robux price. Lighter blue and purple words. TOTAL line of Trainers off the window's edge.
- VIP gym floor `Workspace.Town.VipGym.Shell.Floor.Base` #757D89 (was #3D434D).

## Tested offline
| Check | Result |
|---|---|
| Switch off, 50 screens x 7 sizes | every value the same as today |
| Switch on, all text / overlap / tap checks | pass, also on top of three-fixes |
| Pieces drawn on phone windows (50 screens) | 9,554 -> 8,674, 9 % less |
| Changed base script | nothing written |
| Every thing its picture | 109 listed, 109 files, none empty |
| Old pictures (packs, Config/UI, HudIcons, Boosts, small stat icons) | swapped by one table, `IconArt.Old2New`; `look_check.luau` names any that is left |

Not measured: script time and real draw calls (Studio).

## Sound plan (27 Dec, owner: "sound is a crucial part of games"). Planned, nothing built or heard yet
Now every tap in the new windows is the same `Click`. All sounds are for the player alone (UI group). The picture always answers too, so it works without sound.

| Action | Sound (`Shared.Config.Sounds`) | When | Where in the code |
|---|---|---|---|
| Open a window | `Whoosh` (cloth swish) | once, as the window appears; not when it is drawn again | `api.open`, after the "already open" check |
| Close | `Whoosh`, lower and at half volume | X, a tap beside the window, controller B; replaces the click | `api.shut` |
| Change tab, pick a card | tab: `TabTick`; card: `Select` (both are the click, a bit higher or lower); plain `Click` for every other tap | on the tap | tab button in `IconMenus.luau`, card tap in `Items` |
| Claim (daily gift, task, Christmas day, road reward) | `QuestClaim` (coins) | when the server says yes, not on the tap | where the window shows the claimed state |
| Buy with coins | `ShopBuy` (cash register) | when the server says yes | same |
| Buy with Robux | `StorePurchase` (bright bell, in the list but unused) | when Roblox reports the purchase as done | purchase finished event, once per receipt |
| Put on | bar: `PlateClink`; aura: its own `LiftKit...Equip` if it has one; the rest: **new recording needed** (belt buckle or cloth) | when it is on you | `Items`, `Xmas` (Wear) |
| Take off | the same sound, lower and quieter | when it is off | same |
| Refused (too few coins, locked, not ready) | `Denied` through `Audio.Denied` (two falling notes) | on the tap, with the words or lock that say why; no click on top | the refusal branch of each button |

`MirrorOpen` is not used here: a 2 second magic chime is too much for something opened all the time.

Rules for building it:
- One helper in `IconMenus` (`api.sound(action)`) with this table, so every window has the same answer. It follows the switch `IconLookA`.
- **First check in the live scripts who already plays a sound** (`Kit.Modal`, the Store, Daily and Christmas scripts): one action, one sound, never two. A claim or buy keeps its soft click on the tap, then gets its own sound on success.
- At most one of the same sound per 0.1 s. "Open all" on Christmas = one `QuestClaim`.
- New recordings only from Roblox's Pro Sound Effects library, never made by code or AI. Measure the level beside `Click` and `QuestClaim`.
- Not done until the owner has listened for a minute: Claude can only measure.

**Order in Studio: Items first, completely** (look, movement, sound, phone size, Play on temp data). Items has open, close, tabs, put on, take off and refused; claim and buy come with Daily and Shop. Only when Items is right: the other windows.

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
- 27 Dec, a second fresh viewer liked the mix better than the live look (7, 7, 7, 6 against 5, 6, 4, 5) and put the ten highest rank badges in the right order at 60 px. Fixed after it: crown, dark bench and dumbbell, protein lid colour, VIP strip. Not changed: tree, candy cane and tick look a bit toy-like; real supplement names (creatine, pre-workout) are on the tubs.
- In the hand: new models are ready in `Art/HeldItems/v3`, not uploaded.
- North Star's three product pictures are the older dark squares (the sale ends 27 Dec 14:30).
- Aura cards use the pictures already in the game; they change with the "only light" auras (waits for the owner).
- Names an outside eye noticed, not changed: "Monster Mix" (energy drink), boss "Sam Sulky" (a real bodybuilder's name is close).
- Own live character: comes from the player, no body is baked into anything.

The new shaker, jug, tub, meal box, gift, bag and pins exist only as PICTURES. Before one becomes a thing in the game it goes through the 3D skill and model_gate.py.

`sheet_pc.jpg` and `sheet_phone.jpg` show the OLD flat colours (rejected); keep only to compare.
