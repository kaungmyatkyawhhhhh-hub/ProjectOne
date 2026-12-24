# Gifting, trading, private servers, group perks (25 Dec 2026)

## Short answer
- Gifting is normal in big games and GYM ARC already has it (built 7 Dec). Do not rebuild it. Fix two weak spots and make it easier to see.
- No trustworthy number shows how much extra Robux gifting brings. Treat it as a small extra, not a road to 1M a month.
- Paid private servers: cheap to switch on, small gain in our own sim (0 to +2.5%).
- Trading, Robux transfers and group perks: skip as money makers.

## 1. What top games do (measured 25 Dec, Roblox public product lists)
A pass cannot be bought for someone else, so games make a "gift copy" as a developer product.

| Game | Gift-named products | Examples (Robux) |
|---|---|---|
| Steal a Brainrot | 86 | Admin 7,999, VIP 375, 2x Money 299, cash packs 59/379/659 (same as the pass for the three passes) |
| Adopt Me | 80 | currency packs, eggs, paint |
| Gym League (our closest rival) | 20 | Extra Cash 487, Auto Train 450, VIP-style passes, all at pass price (Cosmic Weight 1,500 vs 1,499) |
| Blox Fruits | 6 | every one of its 6 passes, same price |
| Fisch | gift copies of passes (32 names match "gift", including test items) | Double XP 289 = pass; Appraiser Luck 499 vs pass 299 |
| Grow a Garden | 12 name matches | premium seeds gifted only at purchase time |

Name matching also catches in-game "gift" items, so counts are rough. Sources: `apis.roblox.com/developer-products/v2/universes/{id}/developerproducts` and `apis.roblox.com/game-passes/v1/universes/{id}/game-passes`. Blox Fruits later allowed gifts to players outside the server, with a message ([wiki](https://blox-fruits.fandom.com/wiki/Gifting)).

**Extra income evidence: not found.** Developers argue one buyer makes two sales ([DevForum request](https://devforum.roblox.com/t/allow-users-to-gift-other-users-game-passes/1471155)), with no figures. Our 4 Dec sim said about +1% and that it cannot model social effects.

## 2. Our gifting today (read from vault code, not play-tested by me)
Every pass has a gift product at pass price; products are gifted with their own id plus a saved "pick"; offline inbox and pass credits exist (`patches/2026-12-07 gift everything/`). Live build is past that version by the vault's publish notes. Gift sales count: not found (look for `Gift_Sent_*` analytics events).

Weak spots to check in the live script:
1. **A product gift can land on the buyer.** The pick lives only in server memory, expires after 120 s and is cleared when the buyer leaves. A child buying Robux inside the prompt, or a receipt that arrives next session, then gets the item for themself. Pass gifts are safe (they become a credit).
2. **Buyer policy check is client-only for products.** Server `Giftable` calls `Allowed(key)` with no player, so a restricted buyer is not blocked server-side from gifting aura rolls, DNA or coin packs. The recipient is checked.
3. **Regional prices.** Gift copies have managed pricing off (safe against reselling), so a gift can cost more than the pass costs that player. Always show the live price of the gift product. If any product gifted by its own id has managed pricing on, Roblox says to compare `GetUsersPriceLevelsAsync` and allow gifts only from a higher or equal level to a lower one ([regional pricing](https://create.roblox.com/docs/production/monetization/regional-pricing)). I found no such call in our code.

### Safe developer-product gift (checklist)
- One separate gift product per item, consumables too. Then a lost pick can only become a credit, never a self-purchase.
- Server saves {item, recipient} to the buyer's data before prompting.
- Grant only in `ProcessReceipt`, never in the "prompt finished" event; return PurchaseGranted only after the save; record PurchaseId so retries never double ([docs](https://create.roblox.com/docs/production/monetization/developer-products)).
- Recipient gone: offline inbox or credit. Already owns it: credit.
- Check both players' policy flags for random items; show odds before the prompt ([paid random items](https://create.roblox.com/docs/production/monetization/paid-random-items)).
- Keep gift products off the game page's external store (no recipient there).

### Making it sell (honest)
- A GIFT button next to BUY on every card, and on tapping another player.
- Picker: avatar, name, "has it" greyed out. Then a calm server message "X gifted Y VIP".
- A Christmas gift wrap on the received popup, today.
- **Do not use:** begging prompts, "your friend is waiting", gift streaks that expire, pop-ups asking a child to gift, rewards for gifting a stranger.

## 3. Private servers
- Creator gets 70% of each paid sale; `PromptVIPServerPurchase()` (3 Dec 2026) sells it inside the game ([announcement](https://devforum.roblox.com/t/offer-private-servers-right-inside-your-game/5014427)).
- Roblox Plus members get them free; we earn up to 100 per member per month if it is in their top five and they spend 60+ minutes there ([Plus](https://create.roblox.com/docs/production/monetization/roblox-plus)).
- Changing the price cancels all subscriptions; some under-13s cannot join ([docs](https://create.roblox.com/docs/production/monetization/private-servers)). Choose the price once.
- Prices seen: Blox Fruits 200 ([wiki](https://blox-fruits.fandom.com/wiki/Private_Servers)); Fisch 199 (secondary guide, unverified); Adopt Me free ([Uplift FAQ](https://upliftgames.helpshift.com/hc/en/3-adopt-me/faq/143-private-servers-faq), search summary).
- Share of income: one large game in a developer video showed about 11%, another about 1% (vault note "Tizzy"; video figures).
- **Advice:** ours were free as of 4 Dec (vault sim note). Paid at 100/month is reasonable if the owner accepts losing free servers for friends; 100 also matches the Plus cap. Expected gain: about 0 to +2.5% (our sim), roughly 0 to 1,100 Robux a month at 45,000. Add the in-game button in the friends/social menu, never in the first visit's opening minutes.

## 4. Trading and Robux transfers
- Trading earns nothing by itself. Games earn around it: Blox Fruits sells extra fruit storage (400) and Blade Ball a "Trading Sign" pass (112).
- Trading paid items must be blocked for users where `IsPaidItemTradingAllowed` is false ([docs](https://create.roblox.com/docs/production/monetization/virtual-items)). It brings scams (PS99 warns about mail scams, [wiki](https://pet-simulator.fandom.com/wiki/Mailbox_(Pet_Simulator_99))) and dupe bugs (Grow a Garden switched pet gifting off for a time). **Do not build now.**
- Transfers API: Plus senders only, 10-500 Robux each, game gets 10% ([docs](https://create.roblox.com/docs/production/monetization/robux-transfers)). Little use in a gym game for 8-13s. Skip.
- **Do not use:** donation systems that pass Robux through developer products; one such game was reported and removed in Dec 2026 ([thread](https://devforum.roblox.com/t/5016069)). Cross-game pass and product sales ended 29 May 2026 ([announcement](https://devforum.roblox.com/t/4618396)).

## 5. Group (community) perks
- A small join reward brings followers, not direct Robux. No revenue evidence found.
- I found no rule against it on the [Community Standards page](https://about.roblox.com/community-standards) (read through a summariser, so weak).
- **Do not use:** "like the game to get the reward". The game cannot check likes; DevForum users describe games checking group and favorite to fake a like check ([thread](https://devforum.roblox.com/t/4495969)).

## Do, in order
1. Fix weak spots 1 and 2 (check live code first).
2. Put GIFT where buyers see it, for Christmas week.
3. Count gift prompts and sales for 14 days before doing more.
4. Owner decides paid private servers (100/month) or free.
