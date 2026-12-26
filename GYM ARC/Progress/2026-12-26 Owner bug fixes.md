---
tags: [gymarc, fixes]
created: 2026-12-26
---
# The owner's bugs of 26 Dec: skins, skating, NPCs, Physique, Bag, ranks

Session gym-arc-three-fixes. Saved in the place: v5086 (first repairs), v5094 (NPCs), **v5102** (all of it). Not published. Patch: `Patches/2026-12-26 three fixes/`.

| Owner saw | Why | Now |
|---|---|---|
| "how do i take off this ugly skin", "i dont see gingerbread", a gold body left over | Skins had no card in Items, and under the Christmas skin an old Body Alter skin was still worn | Every skin you own is a card in Items > Bag, the worn one first with WEARING. One tap on Take off = your own body. Nothing is lost |
| "also i can skate in gym" | The list of buildings was older than the big gym (239 of 1,066 indoor spots allowed) | No skating in any building; riding in through a door stops the board. Outside as before |
| Ronnie Coldman and ZAZZ inside each other | A walk that gave up, or a machine, could put one down on top of another, and nothing parted them | He steps to a free place; bigger distance between them |
| "They always run into some stuff, walk in place, gets stuck" | Four causes, below | Nobody walks in place, nobody gets stuck, they go round people and machines |
| A dumbbell in Physique | Picture stood in for the body | Your own lit body (on slow phones your head picture) |
| Coral Deck, Black Tank Top without picture | Old kit had only a thin dark icon | 35 cards show the nearest picture we have, in the item's colour |
| GOLIATH with 3,274 LB: "Lift 4,659", empty bar | The bar counted from the rank's own total; a kept rank can be above your total | "This is your rank", bar = your LB out of the next rank's. No rank taken away |
| Hard red line round the body | Own outline drawn strong, through everything | Faint, never through things. (The red RING is the Candy Cane aura you wear: Items > Auras > take off) |

## Why the NPCs walked in place (27 Dec)
1. **The boxes that keep them out of machines never worked**, since 17 Dec: `CanTouch` and `CanQuery` were both off, and Roblox then leaves a PathfindingModifier part out of its walking map. 264 points of 66 ways went through machines, now 2. Touch is on (query stays off: camera and floor rays).
2. **The finish line was too near:** Roblox stops a walker 1 stud before his point, our code wanted 0.9. He "didn't arrive", stood with walking legs and planned again, up to 12 s.
3. **Legs were switched on by the order to walk**, not by walking: also while he planned, waited or was frozen. Now `NpcPath.Walk` tells `onLegs` from his real speed.
4. **Two walks at once** after a chat: one froze him, the other kept his legs going (Hank, over 40 s). Now one walk at a time; a newer one ends the older.

Also: side step and last step only where nothing solid is; round a person without planning a new way; no headway for 2.5 s = new way, a second time = another goal, three failed walks = moved while no player can see it.

| | Before | After (310 s, a player stepping in their way) |
|---|---|---|
| Walking legs on the spot | 55 s in 180 s | 0 s |
| No headway | 23 s | 0 s |
| Gliding with standing legs | not measured | 0 s |
| Ways planned per walk | 3.0 | 1.1 |

Server time the same within the noise (0.05 ms). Check: block `roam` in GymArcCheck (FULL).

## Part 6 (27 Dec, v5102): the October body and its things
| Seen | Why | Now |
|---|---|---|
| "from top view, the shirt isnt there" (owner) | The tank's picture has no cloth on top of the shoulders, so skin showed | The trunk under the tank is the shirt's grey (`DarkOutfit.Trunk`). Off under a skin, back when it comes off. Not with a bought gym fit. Trainers keep their white tank and bare shoulders |
| Dragon in front of the face, star far off the back | Numbers measured on the old, thicker body | Head beside your head, star 0.8 to 0.9 studs off the back (was 2.4 to 2.8) |
| Belt sank into the lower back from size 12 | One depth for every size | Depth follows the size: 1.12, 1.48, 1.98 half depths at sizes 0, 12, 25 (the back needs 1.0, 1.3, 1.73) |
| After the offer's end: stand, page and card stayed | Nothing looked at the end time | Stand leaves, an open page closes, no card for who doesn't own it. A new offer brings the stand back |

Off switch for the shirt: attribute `TopOff` = true on `Shared.DarkOutfit`. Checks: `wear`, `offer` (FULL). The squat bar sat right already.
The NPC loop now catches an error in one turn, so one NPC can't stop for good.

## Bag pictures
| Items | Before | Now |
|---|---|---|
| Decks (5), wheels (3) | thin dark icon | skateboard, tinted |
| Shakers (5) | thin dark icon | shaker, tinted |
| Tank tops (10), shorts (4), headbands (5), gym bags (3) | thin dark icon | gym bag, tinted: **not really the item** |
| Bars tab: all one barbell; Ranks tab: all one trophy | same | same (drawn rank badges exist in `LiftRanks.Ranks[i].image`) |

## Left open
- Not looked at: sizes 5 and 20, other skins and accessories on the October body, the full route rebuild for NPCs (owner's list: later).
- `roam` counts way points inside machine boxes: 2 of 691 in the last run, 6 of 599 in the one before (limit 1%), so it can fail now and then. It names the machine now. No NPC walked into or got stuck in one.
- An NPC you talk to in the middle of a chat with another: the other one stands still about 5 s.
- The narrow alley west of the gym (x -170, z below -2) refuses skating. Whether a player gets there: not checked.
- gym-arc-speed's two changes are in v5102, but its own proofs (tilt, slow phone, SPEED TEST lines) were not run here.
- Old skins from growing: somebody far into the game can have up to 25 "old skin" cards, at the end of the Bag. All with the same red dumbbell picture.
- White outline (players without Body Glow) is as strong as before.
- Own pictures for tank tops, shorts, headbands, bags.
- How many saves wear an old skin: not counted (it would mean reading every save).
