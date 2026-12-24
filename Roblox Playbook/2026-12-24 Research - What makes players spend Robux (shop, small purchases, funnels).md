---
tags: [roblox, playbook, monetization]
created: 2026-12-24
---
# What makes players spend Robux: shop, small purchases, funnels (24 Dec 2026)

The part of a big study for Myanmar City that holds for **every** game. Full reports with all links: [[00 Money study]]. How one game used it: [[2026-12-24 Money plan - passes, products, prices]].

**How sure:** O = Roblox says so. M = measured (a test, or read from public pages). D = one developer's own screen or claim. G = our guess.

## The 12 lessons
1. **Small purchases work, but they multiply players, they don't replace them.** Products (can be bought again) bring half to nearly all of the sales income in games built for them (D). The middle game earns about 0.15 Robux per player and day, a very good one about 1 (M).
2. **Cheap things make most of the sales, special things most of the money.** Four limited characters at 299 to 399 were 23% of the sales and 73% of the product income in one game (D).
3. **Don't start at 2 to 9 Robux.** Many buyers, few come back, less money for each buyer. A first buy at 25 to 49 is fine (D).
4. **A pass must fit a wallet.** Robux are sold as 400, 800, 1,700, 4,500. 399 can be bought with one pack, 499 can't. In 46 driving, crime and city games the middle pass costs 200, and 36 have one under 110 (M).
5. **Sell where the player is refused.** On "not enough cash": first the free way (how far, how long, start a job). An offer only from the third time, at most 3 a visit, 5 minutes apart, never after two closes. Always the smallest thing that covers the gap (one developer's rule, no published numbers; D and G).
6. **Before you sell cash, close every way to get it for nothing.** Test each cheat against the game's own server code, next to an honest player who must be paid as before. Check what the product gives when it is bought a second time.
7. **Never cut what play pays while selling cash.** Gran Turismo 7 did, and had to say sorry and pay players back (M).
8. **The biggest card in the shop sells a dear, honest bundle or the best special item,** never the cheapest thing (8 of 13 shops looked at). The saving is worked out from the live prices.
9. **Order:** dearest first gave about +4% a sale (M, in a bar, not a game). Cash packs go smallest first in most games. Bonuses of 6 to 29% on bigger packs are enough; 60 to 70% changed nothing for 14 million players (M).
10. **Paint sells nothing.** Button colour, size, new page look: 0.0 to 0.2% in 6,700 web shop tests (M). Translation raised income in 62% of tests (M). Better phone controls, with no shop change, gave +23% income (O).
11. **Honesty costs about 1.5 to 3%.** That is what countdowns and "few left" bring in web shops (M). We give it up: no false timers, no "was" price, no "last chance". Roblox forbids most of it anyway (O).
12. **More buyers is not more Robux.** Judge every change by Robux per 1,000 players.

## Funnels: count these from the first day
- **First minutes:** start at the moment the player arrives, before the save loads. Else everybody who leaves on the loading screen is invisible. Our 8 steps: Joined, Loaded, first choice made, in the world, first real action, first job started, first pay, second pay. The second pay is the player's own choice, so it says most.
- **Shop:** opened, prices seen (3 seconds), buy window, bought. A new try each time it is opened.
- **A sale counts when the receipt is saved,** never when the window closes. Sales also come from Roblox's own shop, with no window of ours: give them their own place name.
- **Short of cash:** what the player wanted, and how much was missing. This list says what to sell, and at which size, before you build it.
- Limits (O): 10 funnels, 100 event names, 3 fields, 120 + 20 x players requests a minute for each server. Counts only in a published game. A later step completes all earlier ones: no "stayed 5 minutes" steps. Never rename or reorder a step after release.
- **Once a week, 6 numbers:** loaded ÷ joined, first pay ÷ joined, back next day, buy window ÷ shop opened, bought ÷ buy window, the short of cash list. One change a week, with its date.
- Under about 1,000 players a day compare two full weeks. Above that use Roblox's Experiments, 14 days or more.

## Roblox facts worth knowing (Dec 2026)
- 1,000,000 Robux for us = about 1,430,000 spent = about $3,800 (O).
- One player from the US or Canada spends about 7 times as much as one from Asia (O). The mix of countries moves income more than any price.
- Regional and Plus prices: read every price live, never type one in. Managed Pricing on: 43 to 52% more passes sold in cheaper countries (O).
- On the first day only age-checked players of 16+ (and Trusted Friends) can play. The younger ones need the owner's ID, 2-step verification, 1,000 Robux (refundable) and 100 plays by active 16+ players (O).
- New products are hidden outside the game until somebody sets them to "Listed". Never list a once-only pack or anything random.
- Cash that can be bought with Robux makes every random thing bought with that cash a **paid random item**: show every prize with its %, hide it where it isn't allowed (O).
- A Share Link in every post: Roblox pays 35% of the first $100 a new player spends in 60 days (O).
- A refunded pass is taken back by Roblox. A refunded product is not.

## Traps in the code
- Only one place may hand things out, and it must survive the same receipt twice.
- After a purchase look at the screen **under** the offer: the money, the button and the red line must change by themselves, and what the pack promises must open by itself.
- What is owned goes dark and to the end, without a sale tag.
- An offer without its product id must simply not show. Then the shop can go live before every product exists.
- Asking Roblox "does this player own the pass?" can fail: ask again a few times.
- Test the shop with false ids and a test save, and take the test switches off before every save of the place.
