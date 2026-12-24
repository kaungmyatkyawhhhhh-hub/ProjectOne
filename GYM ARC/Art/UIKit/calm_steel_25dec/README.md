# Calmer steel menus: the colours of our own weight plates (25 Dec 2026, owner said yes)

Owner, 25 Dec: "we dont have studs in our game, so we need to get another texture and not studs. and also the guis are colorful but our map isnt so we can evenly balance it out".

Our menus have no studs but a repeated tread plate pattern, which reads the same. And their colours were much brighter than anything in the gym. To `NOW and NEW.jpg`: **"Yes, both"** (25 Dec; the other one is `Art/VFX/pack/auras_now_beside_new.jpg`). Judged by the coordinator's eye only; not in Studio, not shown to blind viewers.

## What changes: only the table `LOOK` in `IconMenus/Paint.luau` and one picture
| Colour | light | main | deep |
|---|---|---|---|
| Orange | `#F0A24A` | `#CF6A14` | `#6A3008` |
| Blue | `#4A8FEA` | `#1152B8` | `#092658` |
| Purple | `#A474DA` | `#6A37A6` | `#30164E` |
| Red | `#DF5645` | `#A8221A` | `#4E0E0A` |
| Gold | `#F0D468` | `#D2A320` | `#6E4E08` |
| Green | `#52CC70` | `#14923E` | `#07451E` |
| Green button | `#4FE06A` | `#149A3C` | `#0A5A25` |

Blue, green, yellow and red follow the plates measured in a game picture (`#004BBC`, `#0FAD44`, `#D4BB4D`, `#8C1D16`); orange and purple are toned to fit. The red X button and the red dots stay bright.

**Surface:** `brushed.png` (our own, made in code, 512 x 512, repeats without an edge, tile 256 px of the drawing) takes the place of the tread plate, same strengths (card 0.75, bar 0.6, button 0.5, walking screen buttons 0.32). One upload, a plain pattern.
**Stays:** icons, letters, weight plate behind the icon, black rubber window, outlines, places, motions.
**To look at in Studio:** the hotbar and the Christmas red beside the new colours, the pattern while the window tilts, words on gold.
**Tried and dropped:** the same with much darker steel cards: too dull for kids of 8 to 10.

## Then: a colour style with fewer colours (same day)
Owner, right after the yes: "also we can reduce how colorful our gui is too, we need to have liek a colorstyle". So six card colours, even calm ones, are too many. Picture: `COLOUR STYLE A or B.jpg`. **"Use A"** (25 Dec). A replaces the six plate colours above, in every window. The brushed steel stays in both.

| Colour | light | main | deep | A: dark steel + gold (my pick) | B: gold + blue |
|---|---|---|---|---|---|
| Steel | `#6B7386` | `#343A47` | `#14171E` | every card, tile, slot and the growth card, with a thin gold rim `#D9A93A` | plain things: Sound, Settings, slots |
| Gold | `#F3D25E` | `#D79F1C` | `#6B4906` | every title bar, and the ONE best thing in a window (VIP) | title bars, money, rewards |
| Blue | `#4A8FEA` | `#1152B8` | `#092658` | not used | your body and training |
| Green | `#4FE06A` | `#149A3C` | `#0A5A25` | only: buy, go, claim | same |
| Red | bright, as now | | | only: close, alert dot | same |

All other colour comes from the pack icons. Aura and trainer rarity keeps its colours, because there the colour is information. Christmas windows may keep a red title bar until 7 January.
Judged by the coordinator's eye at big and small phone size, on our gym. The growth card and the item slots are recoloured by hand in an older game picture.

## VIP card: no flat crown on a 3D head (same day)
Owner: "It looks bad, it looks like u just put a 2d crown on a 3d characters head". It was in the game too (`IconMenus/Shop.luau`, `live()` and the head picture above it). Picture: `VIP card before and now.jpg`.
- Card is 306 x 308: crown icon 50 px on the V of "VIP", turned 16 degrees left, sticking out over the card's top edge. Nothing on the head.
- The player's live character fills the freed space: head from about 45 px below the card's top, about 1.3 times as big, body down behind the price button.
- **Rule for every screen: a flat icon never sits on a 3D character as if it were worn.** Worn things are real 3D items, or the icon goes on the words or the card's corner.

## In the game: v4912
Built as drawn (style A). Pictures: `v4912 smallest phone.jpg`, `v4912 PC.jpg`, `v4912 VIP card close-ups.jpg` (the small and middle body were taken one save earlier, before the arms ran on behind the button). People are covered with grey boxes. `brushed.png` is uploaded: 105731980167091.
