# Menu look A (owner 26 Dec: "Use A"), session gym-arc-older-look

**State 27 Dec: offline only. NOT in the game, no picture uploaded.** The owner said yes to the pictures ("YES, those are so good") and NO to the flat colours: "These colourings are bad. The 2nd pic's colouring and gradients & textures are better" (2nd = the live game). So this is now **the live metal + real pictures + strong letters**. **27 Dec, on the picture of Items and Shop: "Yes, use row 3".** The look is now in every window. The upload of the 109 pictures still needs his yes, the rest a turn in Studio.

One switch: `Config.GlowUI.Switch.IconLookA` (Studio: Workspace attribute `TestIconLookA`). Off = exactly the look before. Everything central: `Shared/UI/IconMenus/LookA` (letters, how calm), `Paint` (the metal, unchanged), `Config/IconArt` (`Real` = the pictures, `As` / `Thing` = which thing has which).

Stays from the live game: brushed gold bar, dark brushed steel with its gradient, gold rim, green metal buttons, red X, rubber window (a bit clearer). New: real pictures, Oswald Bold in capitals, title bar with the word alone, a soft light instead of the weight plate, bright rim only on the picked card and the best thing, VIP perks on their own steel strip. Phones: no tilt.

**Done after his yes:** the older windows (`Dress.luau`) have the brushed steel, gold rim and gradients back; the big band too. One pass over 24 windows on PC and phone, one fresh viewer (7 one style, 7 colour, 6 easy to read, 6 calm, 6 finish), then fixed in one go: title size of Your Road, bigger notes in the title bar, no gold words on gold cards, calmer rare cards with white names, deeper gold bars, room for SAVE, 12,450 with a comma, "60 shoulder reps", the Pump picture in the Christmas present, capitals on the goal card and the sale clock.

**Look at in the first Play:** the older windows (empty D rows below: only the game can open them), the own character on the VIP card (no cut arm, nothing under the button), the Auto Rep page (two small lines in a big panel, painted by another script), lock picture. Not changed, on purpose: Road stars all look alike, the sale page has square pictures (that sale ends 27 Dec).

**Name AUTO MIX** (shown text only, id `MonsterMix` stays), all with the switch on: Boosts.name (bag, tool, messages), Monetization name, PumpShopClient short name, Items short name, the bottle label. By hand, only the owner: the product's own name in the Robux window (Creator Dashboard, "Monster Mix").

## Put it in
1. Take the lock. Check that the live scripts still fit: `patch.luau` says so itself (131 exact pieces; if one does not fit, nothing is written). Compared on 27 Dec with everything written on disk for v5102 and gym-arc-speed's later changes: none of them touches a script of this patch, except the bag pictures of three-fixes (tank tops, shorts and headbands ask for `gymbag`: that is the gym bag now, not the tubs). A tab (`TabTick`) and a picked card (`Select`) have their own sound; the sounds are in the game already.
2. Upload `Art/UIKit/look_a_26dec/ready/*.png` (109, plain objects only, seen by fresh eyes). One refusal or warning = stop everything, tell the coordinator.
3. Ids into `ids.json`, `python put_ids.py ids.json`, run `ids.luau`.
4. `TestIconLookA` = true, Play, run `look_check.luau` on the client. It must FAIL without the look and PASS with it.
5. Picture every window (list below) on phone and PC size, fresh viewer, GymArcCheck FULL, then set `IconLookA = true`, save as its own version. Remove Test attributes.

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
