---
tags: [gymarc, research, ui, store]
---
# Blade Ball shop buttons and labels: what they really are (7 Dec 2026)

**Why:** the owner rejected our perk chips and shop buttons. He was looking at the North Star board chips (`bladeball_limited_2026-12-07/owner_rejected_board_chips.png`) and said: "these look so bad, and the buttons in shop too. u see in blade ball, there is none of that and even if there is, it looks good ... our game style is good but that design that ur doing doesnt look good ... learn from blade ball."

- **Scope:** Kit.Tag (every perk chip / label plate), the Store's buy buttons and label frames, the North Star board.
- **Keep:** the game's overall style (navy panels, gold Store logo, anime card art).

## Screens studied (7)
| # | Frame | What it shows |
|---|---|---|
| 1 | `owner_clip_18-17/t0015.00s.jpg` | Limited Time Bundles: one Buy panel (1,749), Gift tile, 3 item cards, podiums |
| 2 | `owner_clip_18-17/t0025.30s.jpg` | Two tiers: blue Buy 399 + gold Buy 1,299 pack, each with TRY tabs |
| 3 | `owner_clip_18-17/t0009.00s.jpg` | Lobby stand: NEW! block, magenta item name, art board, green BUY pedestal |
| 4 | `bundle_pack_buy_1040_gone_in_6d.jpg` | Gold pack Buy 1,040, card strip with timers, LIMITED QUANTITY tag |
| 5 | `bundles_stock_counter_astral_3785of7500.jpg` | LIMITED QUANTITY + "3,785/7,500" on cards |
| 6 | `event_shop_limited_stock_out_of_stock_restocks.jpg` | Event shop tiles: yellow/teal tiles, icon + price, "Owned!", "Out of Stock!" |
| 7 | `bundles_jackpot_2469of5000.jpg` | Same card strip, gold pack names |

## What their pieces are
### The BUY button (one per screen, not one per card)
- A **big solid slab** in one colour: **blue** for the single item, **gold/yellow** for the full pack. A slight parallelogram (both sides slanted the same way), small or no corner radius.
- **2-4 diagonal light stripes** across it (lighter bands about 20-30° from vertical, low contrast). That's the only decoration: **no outline frame, no bevel ring, no inner rim.**
- Words: **"Buy" + Robux icon + "1,749"**, all one size, very big (about 45% of the slab's height), **bold rounded white with a thick dark outline** (about 3 px at 1080p, the slab's own dark shade). The price is *in* the button; no separate price plate.
- The items it buys sit in the slab as small square thumbnails, each with a **green TRY tab** under it: green fill, an eye icon + "TRY", white bold with a dark outline.

### GIFT
A square tile in the same colour as its Buy slab: a big white gift icon, "Gift" under it in the same outlined white. It sits beside the slab, not inside it.

### Item cards
- **The art is the card.** Full-bleed picture, square or no corners, **no frame, no border, no rarity ring.** The cards touch each other in a strip.
- **Name:** bottom-left on the art, **white bold with a thick dark outline**, plus a small type glyph before it (a sword). A pack's name is in **gold** instead of white. No plate behind it.
- **Timer:** top-right corner, **plain white bold numbers ("5d 05h") on a flat dark-blue box** that touches the card's edge: no border, no icon, no rounded pill.
- **LIMITED QUANTITY:** one **red slanted tag** (parallelogram), white bold italic caps. The count "3,785/7,500" is plain small white text under it, no frame.
- **Picked card:** a thick gold/orange outline around the whole card + a gold tab above it with a small notch pointing up.
- **Boost / stat words on a card: none.** Not one chip. The art and the name sell it.

### Event-shop tiles (the closest to our grid)
- One solid colour per tile (yellow, teal), a soft lighter glow in the middle, a thin lighter border.
- Name in small white bold at the top; the item icon big in the middle; **the price is just the currency icon + a number at the bottom, no button.**
- **"Owned!"** is red bold outlined text on the tile, no plate. The tile dims.
- **"Out of Stock!"** is big red outlined text across the card.

### Header and close
- The title band is a plain dark-blue strip: title + "GONE IN" + a red clock icon + "5d 05h", **all plain outlined text, no pills.**
- Close: a red slanted square with a white X.

### Lobby stand
- "NEW!": a red block, white heavy caps. The item name floats above it in **big magenta outlined text**. The art board is a picture in a magenta rounded frame + the name in white. A **green BUY pedestal** with a prompt.

## The rules this gives us
1. **Few labels.** A card shows **art + name + price**, and at most **one** short boost line. The full perk list lives only in the tapped panel, as plain lines.
2. **No small framed chips.** A label is **outlined text** (white or gold, thick dark outline) with an optional small icon, **no plate**. When a frame is really needed (LIMITED, NEW!, a timer), it's **one** flat slanted tile with no border, in one strong colour (red / dark blue).
3. **One big BUY slab**, not little buttons: a solid colour, a slight slant, 2-4 soft diagonal stripes, "Buy ⬡ 799" in big outlined white. Blue = single, gold = pack. No outline ring, no gloss dome.
4. **Fonts:** one heavy rounded face (ours: Fredoka One / LuckiestGuy-like), white with a thick dark outline in the slab's own dark colour. Never small: nothing under 14 px on phone.
5. **TRY** = a small green tab with an eye icon; **Gift** = a square tile beside Buy.
6. **Owned** = the card dims + "OWNED" in green/red outlined text. No ribbon plate.

## What our rejected pieces did wrong (the North Star board, v3)
- Four little **framed chips** in four colours (gold, gold, green, red), each with a border, an icon and tiny words. That's 4 plates fighting the name.
- A tiny "500 / 500 LEFT" inside a thin bar, and two tiny corner labels (LIMITED AURA, STORE > AURAS).
- Blade Ball would show: **the name huge, one boost line, the stock count, the timer.** Nothing else.

## Next
1. Paintover: our Store Auras tab + the North Star board in this direction (ChatGPT). The image and the build recipe go below.
2. Build as kit pieces: Theme.Button "slab" buy style; a new label style replacing Kit.Tag plates (outlined text + icon, no frame; or one slanted tile).
3. Phone screenshots side by side with frames 1 and 2, before and after.

## Paintover (ChatGPT, 7 Dec)
- Store Auras tab: `shop_buttons_2026-12-07/paintover_store_auras_v1.png` (input `our_store_auras.jpg`; style from `ref_bladeball_bundles.jpg` + the event-shop frame).
- North Star board: `shop_buttons_2026-12-07/paintover_board_v1.png` (input `our_board_crop.jpg`; style from the lobby frame t0009).

![[paintover_store_auras_v1.png]]
![[paintover_board_v1.png]]

**What changed vs ours:**
- Every chip plate is gone.
- Cards: the art fills the card, with a thin edge in the rarity colour; the name and ONE gold boost line sit on the art; a slim flat green price bar.
- Feature: a red LIMITED slant tag, a dark-blue timer box, one gold boost line, a thin stock bar, a big gold slanted **Buy ⬡ 799** slab with a green TRY tab, and a gold GIFT tile.
- Board: LIMITED AURA tag, a huge name, one gold boost line, the stock, a big gold ENDS IN.

## Build recipe (from ChatGPT, checked against the images)
- **Global:**
  - font FredokaOne (heavy rounded); white #FFFFFF, gold #FFD43B;
  - text stroke #101019 at about **7% of text height**;
  - no bevels, no perk plates, no borders, no gloss.
- **Gold BUY slab:**
  - gradient #FFE654 → #FFC000, a **15° parallelogram**, corners 3 px, no lip, no border;
  - 3 white stripes at 35°, 10% opacity, each 12% of the width;
  - height about 14% of the feature card.
  - Text: "Buy ⬡ 799", 58% of the slab's height, stroke #452300 at 7%; the Robux icon at 90% of the text height.
  - Roblox can't skew a Frame, so the slant is a **9-slice parallelogram mask image** (made in Python), with the stripes as a second image.
- **Green price bar (cards):**
  - #65ED32 → #23B817, not slanted, corners 5 px;
  - 2 stripes at 35°, 8%;
  - about 18% of the card's height;
  - text at 65% of the bar's height, stroke #10270B.
- **TRY tab:** flat #79F126, 15° slant, an eye icon + TRY in #10270B. 32% of the slab's width, 38% of its height, overlapping the slab's top-left edge.
- **GIFT tile:** #FFE654 → #FFBA00, corners 5 px, as tall as the slab; icon 48%, word 28%, stroke #452300.
- **LIMITED tag:**
  - flat #FF1828, 15° slant, square corners, no stroke;
  - heavy italic white at 65% of the tag's height;
  - 44% x 7.5% of the card, top-left, touching the card's edges.
- **Timer box:**
  - flat #142F5C, not slanted, square corners;
  - 36% x 7.5% of the card, top-right, touching the card's edges.
- **Name and boost line:**
  - name: white, stroke 7%, left-aligned, about 10% of a small card's height (8% on the feature card);
  - boost: gold, stroke #201507 at 6%, 6.5% of the card's height (4.5% on the feature card), icon = text height;
  - padding 5% of the card's width;
  - a black gradient over the bottom 35% of the art, up to 80% dark.
- **Card edge:**
  - one UIStroke at 1.5% of the card's width, corners 5 px;
  - colour per aura: North Star #FFE052, Inferno #FF9138, Blood Moon #FF3848, Void #A64DFF, Neon #FF39D9, Galaxy #9160FF, Royal #FFD340;
  - no glow, no corner gems, no double border.
- **OWNED:**
  - a 25% black layer over the art;
  - "OWNED" in #78F54A with stroke #10270B, 10% of the card's height, where the price bar was;
  - no price bar.
- **Board face** (positions on the inner navy face):

  | Line | Centre Y | Text height | Colour |
  |---|---|---|---|
  | LIMITED AURA | 10% | 8% | white, on a red #FF1828 tag 46% wide, 14% tall, 15° slant |
  | NORTH STAR | 30% | 19% | white |
  | +100% EXP · 2X COINS | 51% | 11% | gold |
  | 100 / 100 LEFT | 66% | 8% | white |
  | ENDS IN | 90% | 12% | gold |

  - The bar is at 76%: 80% wide, 4% tall, track #303747, fill gold, round.
  - Face gradient #14203A → #0D1428; stroke #090C14 at 7%.
- **Motion and sound:**
  - card pick: scale 1 → 1.035 → 1 in 0.18 s, with a soft click;
  - BUY / TRY / GIFT press: 1 → 0.95 → 1 in 0.14 s, with a chunky pop;
  - feature opens: one gold shine sweep, 0.65 s, with a chime;
  - nothing loops or flashes;
  - Reduced Motion off = no sweep.

## Build plan (after the founder OKs the direction)
1. **Kit pieces** (in Theme / Kit, used everywhere):
   - `Kit.Slab` (slanted buy slab: gold / blue / green, stripes image, "Buy ⬡ N");
   - `Kit.Label` (outlined text + icon, **no frame**), replacing Kit.Tag's plate look;
   - `Kit.SlantTag` (one flat slanted tile: LIMITED / NEW!);
   - `Kit.Timer` (a flat dark box).
   - 2 images: a parallelogram 9-slice and a stripes overlay (Python).
2. **Store:**
   - cards as in the paintover: one boost line, a green price bar, OWNED;
   - the feature card with the slab + TRY + GIFT;
   - full perks only in the tapped panel, as plain lines.
3. **North Star board:** the face re-laid as in the table above (it belongs to north-star: I'll hand them the spec, or do it if the founder says so).
4. **Check:** phone shots before/after next to Blade Ball frames 1 and 2, then save.
