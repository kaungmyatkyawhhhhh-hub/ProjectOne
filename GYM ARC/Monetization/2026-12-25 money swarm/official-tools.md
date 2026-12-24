# Official Roblox income tools (checked 25 Dec 2026)

Docs pages dated 18 Dec 2026. "Official" = Roblox docs or Roblox DevForum post. Nothing here was tested in our game.

## Do first
1. **Turn on the Shop button** and tidy the Shop (categories, List the products, custom icons). Off by default. Listed items also sell outside the game (homepage, search, after a Robux purchase). Needs a correct `ProcessReceipt`. [Shop](https://create.roblox.com/docs/en-us/production/monetization/shop), [launch post](https://devforum.roblox.com/t/introducing-shop-a-personalized-in-game-storefront/4701505). Only published number: Steal a Brainrot, over 5% more Robux per user (no method given).
2. **Code check before free trials.** During a trial `UserOwnsGamePassAsync` is true and `PromptGamePassPurchaseFinished` fires as success. Every permanent grant (and pass gifting) must use `GetPassOwnershipAsync(...).Owned`. Then switch trials on. [Passes](https://create.roblox.com/docs/en-us/production/monetization/passes)
3. **Get first sessions past 10 minutes.** Creator Rewards pays nothing under 10 minutes; our first session is 6-8.
4. **Add a Roblox Plus prompt** with a small cosmetic reward, not in the opening minutes.
5. **Make prices dynamic** (`GetProductInfoAsync`), or Plus and regional prices show wrong.

## Feature table

| Feature | Requirement / who switches it on | Pays | Published results / note |
|---|---|---|---|
| Shop button + `OpenShop()` | Us, Creator Hub > Monetization > Shop; `OpenShop` from our own buttons | Normal 70% | +5% (one game, above). [API](https://create.roblox.com/docs/en-us/reference/engine/classes/MarketplaceService.md) |
| Pass free trials (since 2 Dec) | Us, Shop > Free Trials, per pass; off on new passes. One game session, one per player per pass, shown in Shop only | Normal earnings if they buy | None yet. [Post](https://devforum.roblox.com/t/introducing-pass-free-trials/4995943) |
| Roblox-funded offers (test) | Roblox, automatic; no setup; no opt-out mentioned. Passes, products, avatar items | Paid on undiscounted price | None. [Post, 9 Sep](https://devforum.roblox.com/t/roblox-provided-discounts-on-in-game-items/4861443) |
| Plus discounts (10%, 20% from month 3) | Automatic | We earn the same; Roblox covers it | [Plus](https://create.roblox.com/docs/en-us/production/monetization/roblox-plus) |
| Plus sign-up prompt | Us, `PromptRobloxSubscriptionPurchase`. Plus is $4.99/month | 250 R/month for 3 months, max 750 per new paid subscriber; 60-day hold | None per game |
| Plus in paid private servers | Us, enable priced servers | Up to 100 R per subscriber per month (60+ min in their own server) | Same page |
| Robux transfers (gifting) | Us, `PromptRobuxTransferAsync`; sender needs Plus; 10-500 R | 10% to us, DevEx-eligible | [Transfers](https://create.roblox.com/docs/en-us/production/monetization/robux-transfers). Age/parent rules apply |
| Creator Rewards: Daily Engagement | Automatic | 5 R per Active Spender ($9.99+ spent in 60 days) who plays 10+ min and we are one of their first 3 games that day; 60-day hold | [Doc](https://create.roblox.com/docs/en-us/creator-rewards) |
| Creator Rewards: Audience Expansion | ID-verified; DevEx terms; 100+ average DAU for 60 days | 35% of a new or 60-day-lapsed user's first $100 spent anywhere, first 60 days | Comes through share link, direct link, or searching our name |
| Share links | Us, Creator Dashboard | Only through Audience Expansion; analytics free | [Doc](https://create.roblox.com/docs/en-us/production/promotion/share-links). Can carry LaunchData perks |
| Developer subscriptions | Us; Robux price 49+, or $2.99-14.99 (ID/phone verified) | Robux: 70% monthly. Local money: 70% first month, 100% after | [Doc](https://create.roblox.com/docs/en-us/production/monetization/subscriptions). Price change once per 60 days |
| Private servers | Us, Advanced Settings; under-13s may be unable to join; `PromptVIPServerPurchase` | 70% monthly | [Doc](https://create.roblox.com/docs/en-us/production/monetization/private-servers). Price change cancels all subscriptions |
| Paid access (Robux 25-1000, or $9.99/29.99/49.99) | Us | 70% Robux; 50/60/70% local | **Do not use**: blocks free play, kills private servers |
| Avatar items sold in game | Item creator adds our place ID, then we enable; or `AvatarEditorService` / inspect menu | Game owner 40% commission, creator 30%; 30-day hold | [Fees](https://create.roblox.com/docs/en-us/marketplace/marketplace-fees-and-commissions), [setup](https://create.roblox.com/docs/en-us/production/monetization/avatar-items) |
| Commerce (real merch) | 18+, ID, 2FA, Shopify; US buyers 13+ only | Shop money | [Doc](https://create.roblox.com/docs/en-us/production/monetization/commerce-products). Digital bonus needs 100k DAU + 1M R/month, or $50k ads. Skip |
| Rewarded video | 13+ verified creator, 2FA, 2,000 monthly visitors; reward = a dev product, not random | Per view (no rate published) | **Under-13s do not see it** ([post](https://devforum.roblox.com/t/rewarded-video-ads-are-now-available-to-all-ads-eligible-creators/4063278)), so little use for us |
| Pre-roll ads (from 15 Dec) | Automatic, no opt-out; free games, mobile first | 70% of ad revenue | No results yet. [Post](https://devforum.roblox.com/t/pre-roll-ads-a-new-way-to-earn-on-roblox/5032249). Watch retention |
| Immersive billboard/portal ads | Us, place units; 13+, 2,000 visitors | Per impression | [Doc](https://create.roblox.com/docs/en-us/production/monetization/immersive-ads). Portals send players away |
| Regional pricing | On by default for passes since 30 Mar; dev products opt-in (Managed Pricing) | Price 30-100% of default | Roblox's estimate, top 2,500 games: +4-10% Robux, +43-52% pass sales in discounted regions. Some replies report drops. [Post](https://devforum.roblox.com/t/enabling-regional-prices-for-all-passes-to-grow-your-global-audience/4471199) |
| Price tests | Managed Pricing. Usually needs 60,000 transactions in 30 days | n/a | We are far below (a few hundred sales). [Doc](https://create.roblox.com/docs/en-us/production/monetization/price-optimization) |
| U.S. 18+ DevEx rate | Eligible games, US age-checked adults | 0.0054 vs 0.0038 $/R | Tiny share for our audience |
| Gift cards | No creator feature found | Gift-card Robux spent in game is normal spend (assumption) | Redemption itself is not Earned Robux |

## What this means for 1M a month
- 1M a month is about 33,000 R a day. Daily Engagement alone would need about 6,700 rewarded Active Spenders every day, far above our whole daily player count. It is a side income. Real number: Dashboard > Monetization > Creator Rewards.
- The free official switches (Shop button, trials, listing, Plus prompt) are cheap but have no evidence of a big jump. The gap (about 20x from our best month) needs more players and more payers.

## Rules to keep (official)
- Paid random items: show odds summing to 100%, also for bought keys or luck boosts, and update odds when boosted. Honour `ArePaidRandomItemsRestricted` (offer direct purchase instead). [Policy](https://create.roblox.com/docs/en-us/production/monetization/paid-random-items)
- No fake or auto-restarting countdowns; no pressure wording. [Overview](https://create.roblox.com/docs/en-us/production/monetization)
- Cross-game pass and product sales ended May 2026.
