---
tags: [gymarc, progress]
---
# Shop pages, one road, small faults: v4945 (gui-modern, 25 Dec 2026)

Step 3 of [[2026-12-25 Everything before the publish]]. Saved, **not published**. FreshPlayer ON, no Test flags. Next: auras.

## In the game, each with its own switch in `Config/GlowUI`
- `IconShopPages`: the Shop's BEST, BOOSTS and PACKS pages. Own character on the VIP card. Starter shows Roblox's own price (29). All five "new" pictures are pack icons by id, nothing uploaded.
- `IconRoad`: Star Track is part of YOUR ROAD. Before spurt 25: no star, Star Track or Hall goal. HALL OF FAME comes right after Spurt 25. Old players with stars keep them.
- `SmallFixes`: VIP gift message, WRESTLE, calendar day 24, top tiles gone while a window is open. The word sizes have no switch.

## Seen in Play on temporary data (phone 667x375 and PC 739x596)
| What | Before | Now |
|---|---|---|
| VIP daily gift | no message | "VIP gift: +1 free trainer roll" |
| Boss card | 10 px words, grey on gold | 12 px, dark on gold |
| Christmas Pass | "Gingerbread" 8 px | no word under 12 px |
| Physique | empty box over the % | dumbbell picture |
| Locked plates | names touched | apart |
| WRESTLE | grey, no reason | green when you sit |
| Flat bench | card over the bar and hands | clear |
| Music row | over the top right buttons | clear |
| Boost labels (PC) | "1.12x Stamina" ran past its strip | fits |
| BOOSTS tab | last S on the edge | fits |

Test buy of Starter: server log Shown, Tapped, Window; no Robux window opened.

## Not done or not seen
- 11 to 11.6 px still: three lines in Pump Shop, Trainers "+12% Stamina Regen", one Daily line, Dex's message.
- Not staged: talking bubble over the growth card; the orange "You can afford" bar next to the Gym Buddy card.
- The way back (switches off) was checked offline only, not in a Play.
- From the separate checker, left for later: locked plates don't say what the EXP number means, and the first one lost its name when scrolled; the PACKS word "Apart"; the boss card's flat strength boxes and thin X; Gym Buddy card is plain navy.
- Startup warning, once each: event growth in `Paint` (label fitting) and `MachineHud` 515. The screen is steady afterwards.

Receipt: Goal: a shop and one road a child gets in 2 seconds | Check: table above | Verified by: a separate checker on 13 pictures (prices, sums, road right; it found the boss subtitle, BOOSTS and boost strip faults; those three fixes were then seen only by the author) | Buffer: 3 lines | 3D gate: no 3D
