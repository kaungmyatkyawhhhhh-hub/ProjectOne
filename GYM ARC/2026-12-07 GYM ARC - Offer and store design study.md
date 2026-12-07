---
tags: [gymarc, monetization, ui, study]
created: 2026-12-07
---
# GYM ARC: offer and store design study (7 Dec 2026)

**Why:** owner on the reworked Store and the glass STARTER PACK card: "it still dont look tempting. starter pack is even worse now. u need to study about those details". Methods: [[Brain/Methods/Owner eye]] + [[Brain/Methods/Reference study]].

**Images:** `Research/offer_design_2026-12-07/` (22 references from 12 games + our before shots in `ours/`). Per-image breakdown: `Research/offer_design_2026-12-07/_breakdown.md`. Older vault refs used too: `Research/Pro UI study 2026-11-26/` (PS99 pass grid, Gym League shop + BEST DEAL, Steal a Brainrot).
Games: PS99, Blox Fruits, Grow a Garden, Adopt Me, Dress To Impress, Fisch, Anime Vanguards, Toilet Tower Defense, Brawl Stars, Clash Royale, Royal Match, Gym League. No TDS store screen was findable.

## The 10 details that make an offer tempting
1. **The product is the biggest thing on the card.** 55-90% of a card (PS99 pass grid ~45% icon + huge number; Grow a Garden seed pack 75%; DTI weekly 90%). Our old cards: ~35% icon with the name printed over it.
2. **The art breaks the frame.** Adopt Me cash rises out of the popup, Blox Fruits fruits cover their own title band, the Clash Royale goblin pops over the panel, Grow a Garden's pile spills over the tiles. A boxed-in icon reads as a list item; a spilling one reads as a prize.
3. **A themed light behind the product, not a coloured card.** Soft rays or a radial burst plus 2-4 four-point sparkles (PS99, Grow a Garden, Brawl Stars, Clash Royale). The card body stays dark or neutral so the art glows; colour is in the light and the rim.
4. **Contents = icon + BIG number + a word.** "x300", "+$250,000", "60K COINS"; the number is often as big as the price (Gym League BEST DEAL "+$250,000" is the biggest text in the whole shop). Never a code ("x3", "2x 30m") with no noun.
5. **One price button language, green, with the Robux icon.** Bright green plate, white heavy number, Robux glyph, dark outline/lip (PS99, Blox Fruits, Grow a Garden, Gym League). The price is never smaller than item names, never raw "R$ 27" text.
6. **One hero, the rest step back.** Gym League's BEST DEAL is a full-width bar with art on both sides; Grow a Garden makes the x10 tier gold; Blox Fruits makes the hero fruit cut the frame. Eight equal shouting cards = no hero.
7. **Badges live on the frame edge.** "LIMITED OFFER!" on the top border (Anime Vanguards), DTI's OWNED ribbon on the portrait ring, Clash Royale's x4 VALUE square on the corner. Never a tilted sticker over the art.
8. **Type hierarchy is 3 steps:** title (biggest, thick dark outline, caps) -> number/price -> one short selling line in a contrast colour. No paragraphs on a card.
9. **Same template, new light.** PS99 uses one banner for every pack, only the hue, items and title change. Consistency reads as "real shop"; our 8 different saturated fills read as noise.
10. **Gentle motion only on the hero:** a slow bob, a shine sweep, a twinkle. Never everything moving.

## What they never do
- No offer card without art; no grey/dull product art; no paragraphs; no price smaller than the names.
- None of the 22 shows a "BEST VALUE / MOST POPULAR" ribbon; the hero is made by size, light and a value number instead.
- They DO use timers and crossed-out prices a lot. **We don't** (kid-safe rule, Roblox guidance, Decisions: no fake timers, no fake discounts). We get the same pull from size, light and real numbers.

## Applied to GYM ARC
- **Store:** dark steel cards, colour only as a glow behind the icon + a dimmed rim; icon ~55-60% of the card breaking the top edge; name UNDER the art; benefit line never cut; ribbons (MOST BOUGHT, 1ST BUY +2 ROLLS) flat on the top edge; hero panel = big icon on a lit stage (spotlight, rays, pedestal) + name + hook + 3 check rows + big green price plate.
- **Starter Pack card:** product hero (art ~half the card, gold backlight, breaks the top edge), STARTER / PACK title, a ONE-TIME ribbon (true: it can be bought once), 4 content tiles (4 ROLLS / 60K COINS / 3 SHAKES / 2X EXP 30 MIN), the green Robux price plate.
- **Lesson:** calm glass is for INFO cards; SALES cards need a product hero and visible value ([[Brain/Methods/Owner eye]] section 2, Lessons note 7 Dec).

## Targets (paintover, ChatGPT: Gemini was at its limit)
- Store: `Research/offer_design_2026-12-07/targets/store_target_chatgpt.png` + `store_recipe_chatgpt.md`
- Starter card: `Research/offer_design_2026-12-07/targets/starter_target_chatgpt.png` + `starter_recipe_chatgpt.md`
- Prompts: `Research/offer_design_2026-12-07/paintover_prompts.md`

## Built (v2910, 7 Dec ~00:40 UTC, saved, not published)
- Store PASSES: dark steel cards, colour only as the light behind the icon + a dimmed rim (full rim on the picked card), the icon is the biggest thing, the kit's green Robux button on every card, flat ribbons (MOST BOUGHT only on Monetization.BestSeller, +1 SLOT, 4TH SLOT), the hero on a stage (pedestal, gold light) with the kit BEST SELLER chip top-left, a gold hook + 3 green-check rows and a flat red "1ST BUY +2 ROLLS" ribbon top-right. Row 1 starts 9 px down so the icons/ribbons above it never clip.
- Starter card: steel, the product (roll token + coins + shakes) breaking the top edge on a gold glow with slow rays, ONE-TIME ribbon, STARTER / PACK, four tiles (picture + big number + word), the kit's green Robux button.
- Sheets: `Research/offer_design_2026-12-07/compare_store_v2910.jpg`, `compare_starter_v2910.jpg` (target | before | ours | reference).
- Quality-nerd pass (by eye): Store 2 small tells (hero rays faint; icons poke out less than the target), Starter 2 (no warm glow behind the product; a blind noob may not know "ROLLS" = trainer rolls). Wows: big icons, green Robux prices, check rows, product breaking the frame.
- Not checked: real phone sizes (Studio viewport was 1354x801 PC; the Store and card are fixed-px layouts under a UIScale, so they shrink as one piece), the Premium Pack mode of the card, the 1ST BUY ribbon on a never-paid account.
