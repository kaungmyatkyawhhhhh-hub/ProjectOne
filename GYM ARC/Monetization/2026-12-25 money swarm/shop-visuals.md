# Shop visuals: what sells (25 Dec 2026)

## Short answer
No public test shows that any one shop look earns the most Robux on Roblox. I found no published A/B result for hero cards, price order, tabs vs scroll, item art, try-on, animation or world shops. What exists: Roblox's guidance and rules, two large currency-pack findings, and what top shops actually do (copying, not proof). So: build the strong common patterns, then A/B test them with Roblox Experiments ([newsroom](https://about.roblox.com/newsroom/2026/08/optimize-testing-live-updates-roblox-analytics-experimentation-platform), seen in search only).

## Evidence, by strength

### Measured
| Finding | Source | For us |
|---|---|---|
| 14 million+ players: 9-70% quantity discounts on large currency packs barely changed revenue and brought almost no new buyers. Some sign that extreme big-pack deals put off small buyers. Infrequent buyers reacted more to discounts. Candy Crush, 2016, not Roblox | [King experiment, PNAS](https://pmc.ncbi.nlm.nih.gov/articles/PMC4941432/) (abstract read through Europe PMC) | Do not count on "huge value" big packs for new money. Keep discounts modest |
| Roblox's Shop personalisation: "over 5% increase in Robux spend per user" in Steal a Brainrot. One game, Roblox's own claim | [Shop announcement](https://devforum.roblox.com/t/introducing-shop-a-personalized-in-game-storefront/4701505) | Turn on the Shop button and list products. No art work needed |

### Official Roblox guidance (advice, no numbers)
- Name and price alone give a new player no sense of value; organise items so they can compare. Season pass rewards should be previewed. The shop should be easy to find, easy to leave, and pleasant to browse. [Monetization foundations](https://create.roblox.com/docs/production/game-design/monetization-foundations)
- Bigger reads as more important (their example: Dragon Adventures enlarges its top coin bundle). Vivid colour for key items, muted for the rest. Tabs and search for large catalogues. Phones: keep it minimal. Animate sparingly. [UI and UX design](https://create.roblox.com/docs/production/game-design/ui-ux-design)
- Shop button is off by default; Roblox recommends turning it on. [Shop](https://create.roblox.com/docs/production/monetization/shop)
- Roblox-funded one-time discounts can show in its Shop; the creator is paid on the full price. No setup beyond listing items. [Announcement](https://devforum.roblox.com/t/roblox-provided-discounts-on-in-game-items/4861443)
- Pass free trials add a "Try" button in Shop, then "Buy" before the session ends. No results published. [Announcement](https://devforum.roblox.com/t/introducing-pass-free-trials/4995943) This is the closest thing to "see it on yourself" for passes like Auto Rep and VIP.

### What top games do (observation, not proof)
From 22 shop/offer pictures in 12 games, collected 7 Dec (`GYM ARC/Research/offer_design_2026-12-07/_breakdown.md`; wiki images and video thumbnails, some older than today):
- Big saturated art with a glow or rays; hero art breaks the card edge.
- One strong buy button, usually green, price in heavy white type.
- Quantity as "x3", "x10" on the art; art grows with tier (one coin to a pile).
- Ladders of 1 / 3 / 10, the big one in gold ([Grow a Garden](https://growagarden.fandom.com/wiki/File:New_super_seed_offer.png)).
- Bundles drawn as item + item, short contents, no paragraphs.
- [Dress To Impress](https://dress-to-impress.fandom.com/wiki/File:In-Game_Shop_-_Image.png): tabs, search, featured cards, a View button and a mannequin preview.
- [Blox Fruits](https://blox-fruits.fandom.com/wiki/File:Bundles.png): two large bundle cards, art, price, contents list.
- Grow a Garden and Dress To Impress put a Gift button beside the price.
- Timers and struck-through prices are very common. Common does not mean allowed or wise for us.

### Weak or indirect
- Own-avatar preview: studies link avatar likeness and identification to wanting virtual items, but they are surveys, not preview tests (seen in search summaries only, e.g. [HAL](https://hal.univ-lorraine.fr/hal-04528063v1/document)). Treat preview as a good bet, not a fact.
- Personalised offers: a vendor reports +11% revenue in an unnamed mobile game ([SuperScale](https://www.casestudies.com/company/superscale/case-study/growing-revenue-by-11-with-personalized-special-offers), search summary only). Not a visual test.

## Rules that limit visuals
- Discounts must be genuine; no always-on or very short sales; no inaccurate or restarting countdowns; no false stock claims; no pushy wording to minors. Use "View Item", "See Price", "Open Shop". [Roblox monetization](https://create.roblox.com/docs/production/monetization)
- Paid random items: numeric % odds that total 100%, before purchase. A bare (i) icon is not enough; label it "Info" or "Details". Applies to aura rolls, including rolls paid with Robux-bought tickets. [Paid random items](https://create.roblox.com/docs/production/monetization/paid-random-items)

## Do not use
- Fake or restarting timers, "was" prices that never applied, false "limited" or stock counters.
- "BEST SELLER" or "MOST BOUGHT" labels not backed by real sales.
- Silhouette "?" top prizes without odds, near-miss reel animation, pop-ups in the first minutes.

## Check our shop now
The only shot I saw is `Monetization/screens/2026-12-07 store-passes-after.jpg`; the shop may have changed since.
- AUTO REP shows twice (hero and grid), labelled both "BEST SELLER" and "MOST BOUGHT". Check the sales data. If untrue, remove. Either way, use one label and give the second grid slot to something else.
- Passes show small flat icons and no before/after or character.

## Recommended build (my judgement; test each)
1. **One hero card** at the top: large, one offer, lit art of the player's own character using it, one-line benefit, price. Real rotation only.
2. **Tabs kept, three or four**, short scroll inside each. On a phone the hero and at least two cards must be visible without scrolling. No evidence either way on tabs vs one scroll.
3. **Size = importance.** Hero biggest, passes medium, boosts small. For pack ladders, show all three together with growing art and "x5"/"x10". Order is untested: test big-first against small-first and judge by Robux per shop opener.
4. **Value labels that are arithmetic:** "Separately 398" beside a bundle, computed from live prices. "Save 16" on x5 supplements. No "best value" without the maths.
5. **Preview on the player's own character** for auras, accessories and body items: a rotating 3D view with a "View Item" button. 3D effects must be worn as 3D, never a flat picture.
6. **Before/after for effects**, honest and to scale: "2x EXP" as two real progress bars over the same minute; Auto Rep as a short looping clip. Never show a body growth the item does not give.
7. **Price button:** one green style everywhere, Robux icon, big number, "Owned" state after purchase. Read prices from the product info so Roblox discounts or regional prices are not contradicted.
8. **Motion:** slow rays or sheen on the hero only.
9. **Physical display** near the training area: the aura or accessory worn on a mannequin, opening the shop card on tap or prompt. No direct purchase prompt on touch. No measured data for world shops; it is there so players discover items.
10. **Contextual doors** into the same card (locked machine, out of rolls). Card art stays identical so players recognise it.

## How to test
Measure per variant: shop opens per player, card taps per open, purchases per tap, and **Robux per daily player** (the deciding number). At roughly 0.2% payers and 1,500-3,000 daily players there are only a few buyers a day, so small differences will not show for weeks. Test big changes (hero vs none, preview vs icon), not button colours. Visuals alone are unlikely to take 45,000 to 1,000,000 a month; that is a 22x gap.

## Not found
- Any published Roblox shop-layout A/B test with revenue numbers.
- Tests of price order, decoy cards, tabs vs scroll, animation, or world shop vs menu in game shops.
- A measured lift for preview on own avatar.
- Fresh screenshots of today's (25 Dec) top-earning shops; I used the 7 Dec set.
