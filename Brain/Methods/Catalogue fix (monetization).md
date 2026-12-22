---
tags: [brain, method, monetization]
created: 2026-12-07
---
# Catalogue fix (monetization)

**Owner's words:** (via founder, 7 Dec 2026, GYM ARC at 0.24% payers vs 1.71% for the top 10% of games, ~500-600 R$ per payer) "study ALL of monetization deeply before fixing the weak items, so you know how to fix them, not just guess."
**Use when:** payer conversion is low, the shop "looks basic / not tempting", items don't sell, or before adding any new paid item.
**Skill:** `robux-revenue-sim` for the numbers; `impatient-kid-sim` / `overstimulated-kid-sim` before shipping an offer.

## Steps
1. **Data first:** split revenue = payer % x spend per payer. Low payer % with high spend per payer = a REACH / FIRST-BUY problem, never a price problem. Don't raise prices or add expensive items to fix it.
2. **List every item** (passes, products, bundles, hidden shops): price, real sales, where and when a kid FIRST meets it, its picture, what its card says.
3. **Judge each item** with the rules below and give it one call: **FIX** (need moment / benefit line / own art / bundle), **MERGE** (into a bundle or ladder), **CUT** (hide from the shop grid, keep it in config for old receipts) or **ASK OWNER** (it would overturn an owner decision; check Decisions first).
4. **Sim the top changes** one at a time against the calibrated base. Report p10-p90, say which inputs are guesses, and treat anything under ~10% as noise.
5. **Build the biggest-reach fixes first**, kid-safe. Log Offer_Shown / Offer_Tapped / bought for each. Read the data 3 days after publish.
6. **List the Creator Hub settings** (free pass trials, Roblox's Shop button, Roblox-funded discounts) for the owner: they're often the biggest lever and need no code.

## Rules (proven; sources in `GYM ARC/Monetization/research/`)
- **First buy is everything:** first-time payers repeat (28.8% buy again within 30 days, Unity 2024). Have a cheap first buy (25-99 R$), shown after the first minutes (never on the first load or in the tutorial), on sale until bought, with honest "what's inside" at a glance. A first-purchase bonus is fine when it's true and permanent.
- **Need moments beat shop space:** every offer sits where the need is felt: the locked button on the machine, the Robux price next to the coin price in the shop the kid is already in, the "slots full" moment. Problem-solving items only sell when the problem is FELT.
- **Cards sell benefits:** own hero art per item (never shared), one benefit line ("Reps for you, hands-free"), the price in a fixed green tag, at most 1-2 honest labels (MOST BOUGHT only for the real best seller, BEST VALUE only when the math says so). A detail panel with a hook and 2-3 benefit lines with numbers. A little life (bob, shine on pick), never flashing.
- **Fewer, better items:** cut what solves problems nobody feels; a small featured set up front, the rest behind. Keep a single item when it makes a pack's honest saving true (anchor).
- **Ladders and bundles:** 3 steps (cheap / mid / big), bigger = better value per Robux, a true BEST VALUE worked out in code.
- **Locked paid buttons:** show the feature WORKING (an animated preview), the name, one line of benefit and the real price; after buying, the same button is the toggle.
- **Prices:** Roblox says most creators price too high; read prices from Roblox in code (needed for price optimization).
- **Kid-safe (Roblox policy + FTC / UK Children's Code / EU):** genuine discounts only, no permanent sales, no fake stock, no restarting or pressure countdowns, neutral words ("See Price", never "GET IT NOW"), paid random shows every outcome's % odds and has a non-random path for restricted players, no chained "each step unlocks a pricier step" offers.
- **Red is not for buying:** green = go / buy (owner, 7 Dec).

## Output
- `<game>/Monetization/<date> ... Monetization study (how to fix the catalogue).md`: the study, the item-by-item table with calls and reasons, the sim table, built / next.

## Used on
- 7 Dec 2026, GYM ARC: [[2026-12-07 GYM ARC - Monetization study (how to fix the catalogue)]], [[2026-12-07 GYM ARC - Monetization study (how to fix the catalogue)]].

## Learned
- (7 Dec) The sim moved spend more than payer % for catalogue fixes; payer % moved with first-buy reach (Starter visibility, first-buy bonus, playtime). Use the right lever for the right number.
- **7 Dec 2026 (owner, GYM ARC v2900):** the reworked Store and the glass Starter card "still dont look tempting. starter pack is even worse now".
  - Adding sell features (benefit lines, a label, shine, bob, chips) onto the old card layout does not make it tempting.
  - Copying another card's style (NEXT BOSS glass) onto an offer made it worse: a calm info panel is not a sales card.
  - **Fix:** before restyling an offer, do the visual study first: close-ups of top games' shop and starter cards (big hero art, value shown as an object, colour and size hierarchy). Then a paintover target (Gemini / ChatGPT) the owner can judge. Build only after that.
  - A logic or monetization worker must not also own the offer's visuals: a design worker owns them.
