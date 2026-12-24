# Platform: every way Roblox lets Myanmar City earn (24 Dec 2026)

**How to read this.** Every fact has a link and a date. "Docs, 18 Dec 2026" means Roblox's own Creator docs, last updated that day. How sure:
**[official]** = Roblox says it. **[measured]** = Roblox measured it over many games. **[dev claim]** = one developer said it, nobody checked. **[my sum]** = I worked it out from the numbers beside it. **[guess]** = my judgement. **Not found** = I looked and there is no public number.

Not read: Roblox's Help Center (Terms of Use, Advertising Standards, refund pages). It refused my page reader; one direct request did get an answer, but I did not read or use it. Where I needed those rules I used the Creator docs, the Community Standards page and DevForum staff posts instead.

---

## 1. The short version

1. **1,000,000 Robux a month in our pocket = about 1,428,600 Robux of sales** (we keep 70%) = **$3,800** at the normal cash-out rate. [my sum]
2. **On launch day only age-checked players 16 and over (and Trusted Friends) can play.** Under-16s come later, after 100 "highly engaged" players and a 1,000 Robux refundable fee. This limits income more than any price does.
3. **Roblox now sells our items outside our game** (home page, search, game page, after buying Robux), but new developer products are **hidden by default**. Somebody must switch ours to "Listed".
4. **Cash that can be bought with Robux turns every random thing bought with that cash into a "paid random item".** Our Starter Pack already contains $50,000, so our cash crates already count. The code already blocks them where the law says so. Keep it that way.
5. **Ads before the game are here (15 Dec 2026), we cannot switch them off,** and they pay us 70%.
6. **One new Roblox Plus subscriber through our game pays up to 750 Robux.** That is more than selling a 499 pass and a 399 pass together (about 629).

---

## 2. The table

| Feature | What we must build | Share / pay | Requirement | Evidence it raises income | Verdict |
|---|---|---|---|---|---|
| **Passes** (bought once) | Have them (2x Cash 499, VIP 399, Double Pay 499) | 70%. 499 gives us 349, 399 gives 279 | Game published. Icon max 512x512, picture inside the circle | Main income of Roblox games [official]. Always listed outside the game too | **Day 1** |
| **Developer products** (bought again and again) | Have them (Starter 49, Garage 49, Spin 25). Set each one Listed or Not Listed | 70%. 49 gives us 34, 25 gives 17.5 | Correct `ProcessReceipt` (ours is). Price 1 to 1,000,000,000 | Same as passes [official] | **Day 1** |
| **Selling outside the game** (home, search, game page, after buying Robux) | Set safe products to Listed, give each its own icon | Same 70% | Listed + correct `ProcessReceipt`; Roblox keeps checking it | No number published. One developer's listed product with 37+ sales still did not show after 2 weeks [dev claim] | **Day 1** |
| **Roblox's own Shop in the game** | Nothing: it is already in the Roblox menu. Check names and categories. Optional button top left | Same 70% | None | Its ranking gave one top game +5% Robux per user [official]. Another game: 3M visits, only 155 through the Shop [dev claim] | **Day 1** in the menu; the extra button **later**, as a test |
| **Managed Pricing: regional prices** | Never type a price in the game (we already read them live) | Same 70% of the lower price | On by itself for new items | **+4 to 10% Robux spent, +1 to 6% players, +43 to 52% pass purchases in cheaper regions** [measured, top 2,500 games, 2025] | **Day 1**, leave ON |
| **Managed Pricing: price tests** | Nothing | Same 70% | About **60,000 sales in 30 days** | **+4% average**; best case over 15% [measured / one game] | **Later** |
| **Creator Rewards: daily** (replaced Premium payouts 24 Jul 2025) | Nothing | **5 Robux per Active Spender per day** | They play 10+ min, we are one of their first 3 games that day, they spent $9.99+ in the last 60 days. 60-day hold | Pays without selling anything [official] | **Day 1**, automatic |
| **Creator Rewards: new players** | Use a **Share Link** in every TikTok / Facebook post | **35% of the first $100** a new or returning player spends anywhere on Roblox in 60 days | They join from our link or by searching our name, play 10+ min that day; we keep 100+ daily players for 60 days; ID-verified | No average published | **Day 1** |
| **Pre-roll ads** (video while the game loads) | Test once in Studio (PlayerEmulator); hold the player on the menu until the ad ends | 70% of the ad money, paid even if skipped | Automatic. Phones first. Not shown to Plus members. No opt-out | Rate not found. First reports mid-January, first payout by 25 January 2027 (the post says 2026, clearly a typing mistake) | **Day 1**, forced |
| **Private servers** | A "Private server" button that calls `PromptVIPServerPurchase` (new, 3 Dec 2026) | 70% every month. If a Plus member makes one free: 70% of our price, **max 100 Robux** a month, if they spend 60+ min in it | Price set once: **changing it cancels everyone's subscription**. Not with paid access | Not found | **Day 1**, at 149 |
| **Roblox Plus sign-up** | One quiet row in our shop that calls `PromptRobloxSubscriptionPurchase`, plus a small gift | **250 Robux a month for 3 months = 750** each. 60-day hold | Only sign-ups through that prompt count; free trials don't | Not found | **Soon after launch** |
| **Plus discount** (member pays 10% less, 20% less from month 3) | Nothing if prices are read live | We still get the full 70%: Roblox pays the difference | Item under 1,000,000 Robux | Not found | **Day 1**, automatic |
| **Roblox's own discount offers** (test since 9 Sep 2026) | Nothing | We are paid on the full price | Passes and products only | Not found | **Day 1**, automatic |
| **Robux subscription** (our own monthly pass) | A monthly benefit list, one new grant, status check | 70% every month (199 gives 139) | At least 49 Robux. Price change once in 60 days, a rise needs 30 days' notice. Benefits can't be taken away. No refunds | Not found for games like ours | **Later** (month 2) |
| **Real-money subscription** | Same | 70% first month, **100% after** ($5 = 350, then 500 Robux a month) | Only $2.99 / 4.99 / 7.99 / 9.99 / 14.99. 30-day hold. Not sold in 12 countries (India, Indonesia, Japan, Vietnam...); Myanmar is not on that list | Not found | **Later** |
| **Pass free trials** (live 2 Dec 2026) | Read ownership with `GetPassOwnershipAsync`; don't count a trial as a sale | 70% when they buy | Off until we switch it on. One session, once per player per pass | None yet. **Broken now**: players start a trial and get nothing (18 to 22 Dec); staff say a fix is coming | **Later**, when fixed |
| **Rewarded video ads** (watch, get a gift) | One button + one cheap product as the gift | Pay per view, rate not published | **2,000+ visitors a month**, ID + 2-step, full questionnaire. Never under 13s. Gift must be a normal product, never Robux, never random | 600 views paid 171 Robux in a month = **0.29 a view** [dev claim, May 2026]. 81% of players prefer gameplay rewards [official survey, 423 people] | **Later** |
| **Billboard ads in the city** | Put Roblox ad units on some of our billboards | Per view, rate not published | Same as above. All ages since 4 May 2026 | Not found | **Later** (suits a city) |
| **Brand deals** (a real shop pays us to be in the game) | Register each one, label it as an ad, add Roblox's view counter | What the brand pays, **minus a Roblox share from 1 Mar 2027** | Registered in Ads Manager before players see it | Not found | **Later** |
| **Bonus pass on the Buy Robux page** | One special pass (picture, 50 to 800 Robux or off sale) | **0 Robux** | Works as described, nothing random | Roblox's test: more time and Robux spent in the game [official, no number] | **Later**, as free advertising |
| **Bundles** | One developer product per bundle. No native bundle exists for passes | 70% | A true saving | Not found on the platform pages | **Later** |
| **Buying a gift for a friend** | Build it ourselves: product + friend picker + price-level check | 70% | Roblox has **no gift button** for passes or products. Block gifts from cheap-price to full-price countries | Not found | **Later** |
| **Player-to-player Robux** (Plus members only) | A "send Robux" prompt | We get 10% | Sender has Plus; limits 5,000 a day, 10,000 a month | Not found | **Never** for now: scam risk with children, tiny income |
| **Avatar items sold in the game** | A clothes shop | 70% if we made the item; 40% if someone else did | Plus or Premium, 80 Robux per upload, 30-day hold | Not found | **Later** (a Myanmar shirt or longyi fits the city) |
| **Bulk purchase window** | | | Avatar items only, **not** passes or products | | **Never** |
| **Paid access** (pay to enter) | | Robux: 25 to 1,000. Real money: 50 / 60 / 70% at $9.99 / 29.99 / 49.99 | Turns off private servers | None for us; it would keep most phone players out [guess] | **Never** |
| **Real goods (Shopify)** | | | Seller 18+, buyers in the US only | | **Never** for now |

**Links for the table (docs are all dated 18 Dec 2026)**
[Shares](https://create.roblox.com/docs/en-us/monetize) · [Passes](https://create.roblox.com/docs/en-us/production/monetization/passes) · [Products](https://create.roblox.com/docs/en-us/production/monetization/developer-products) · [Shop](https://create.roblox.com/docs/en-us/production/monetization/shop) and [its launch post, 24 Jun to 22 Sep 2026](https://devforum.roblox.com/t/introducing-shop-a-personalized-in-game-storefront/4701505) · [Items outside the game, 22 Sep 2026](https://devforum.roblox.com/t/players-can-now-find-in-game-items-outside-your-game/4888425) · [Managed Pricing, 15 Jun 2026](https://devforum.roblox.com/t/managed-pricing-one-system-for-better-pricing-and-earnings-growth/4684738) · [Regional price study, 5 Mar 2026](https://devforum.roblox.com/t/enabling-regional-prices-for-all-passes-to-grow-your-global-audience/4471199) · [Price tests](https://create.roblox.com/docs/en-us/production/monetization/price-optimization) · [Creator Rewards](https://create.roblox.com/docs/en-us/creator-rewards) · [Pre-roll ads, 14 Dec 2026](https://devforum.roblox.com/t/pre-roll-ads-a-new-way-to-earn-on-roblox/5032249) · [Private server prompt, 3 Dec 2026](https://devforum.roblox.com/t/offer-private-servers-right-inside-your-game/5014427) · [Private servers](https://create.roblox.com/docs/en-us/production/monetization/private-servers) · [Roblox Plus](https://create.roblox.com/docs/en-us/production/monetization/roblox-plus) · [Roblox discounts, 9 Sep 2026](https://devforum.roblox.com/t/roblox-provided-discounts-on-in-game-items/4861443) · [Subscriptions](https://create.roblox.com/docs/en-us/production/monetization/subscriptions) · [Free trials, 18 Nov 2026](https://devforum.roblox.com/t/introducing-pass-free-trials/4995943) and [the bug, 18 Dec 2026](https://devforum.roblox.com/t/5037718) · [Rewarded video](https://create.roblox.com/docs/en-us/production/promotion/rewarded-video-ads), [who may use it, Nov 2025 / Feb 2026](https://devforum.roblox.com/t/rewarded-video-ads-are-now-available-to-all-ads-eligible-creators/4063278), [the 171 Robux claim, 20 May 2026](https://devforum.roblox.com/t/boost-your-game-earnings-with-rewarded-video-enhancements/4645335) · [Billboards](https://create.roblox.com/docs/en-us/production/monetization/immersive-ads) · [Ad rules by age and brand deals, 20 Mar to 4 Dec 2026](https://devforum.roblox.com/t/new-advertising-policies-standards/4527365) · [Bonus pass, 12 Nov 2025](https://devforum.roblox.com/t/opt-in-your-passes-for-the-buy-robux-page/4065622) · [Bundles package](https://create.roblox.com/docs/en-us/resources/feature-packages/bundles) · [Price levels for gifts, 1 Oct 2025](https://devforum.roblox.com/t/introducing-regional-pricing-for-developer-products/3971235) · [Robux transfers](https://create.roblox.com/docs/en-us/production/monetization/robux-transfers) and [their limits, 15 May 2026](https://devforum.roblox.com/t/update-on-roblox-plus-transfers-and-community-gifting/4637912) · [Avatar items](https://create.roblox.com/docs/en-us/production/monetization/avatar-items) · [Paid access](https://create.roblox.com/docs/en-us/production/monetization/paid-access-robux) · [Real goods](https://create.roblox.com/docs/en-us/production/monetization/commerce-products)

---

## 3. When the money arrives, and what it is worth

| What | Number | Sure? |
|---|---|---|
| Cash-out rate | **$0.0038** per Earned Robux: 100,000 = $380, 1,000,000 = $3,800 | [official](https://create.roblox.com/docs/en-us/production/monetization/developer-exchange), 18 Dec 2026 |
| Higher rate | **$0.0054** (+42%) for spending by age-checked adults in the USA, since 8 Jun 2026. Player characters must be **R15 all the time**. It covers passes, products, Robux subscriptions, private servers | [official](https://create.roblox.com/docs/en-us/production/monetization/18-plus-devex-rate), 18 Dec 2026 |
| Smallest cash-out | 30,000 Earned Robux, once a month, verified email, tax form. First time about 10 working days, then about 5 | official, 18 Dec 2026 |
| Hold on passes, products, Robux subscriptions | **About 5 days** says the [subscriptions page](https://create.roblox.com/docs/en-us/production/monetization/subscriptions); the [money page](https://create.roblox.com/docs/en-us/monetize) also speaks of a **30-day** hold. **Roblox's own pages disagree.** Plan for 30 | official, conflict |
| Hold on Creator Rewards and Plus sign-ups | 60 days | official |
| Ads | Paid on the 25th of the next month | official |
| Roblox Wallet (paid in dollars daily) | Only US adults working alone, no groups. **Not for us** | official, Dec 2026 |

**What Roblox counts when it recommends games:** "days a player spends Robux" and "Robux per player" are second-row signals, behind clicking, not leaving at once, coming back, and play time. Players who came from ads do not count. ([Discovery](https://create.roblox.com/docs/en-us/discovery), 18 Dec 2026, official.) So many small buys on different days help us more than one big one.

---

## 4. Rules that bind us

### 4a. Who can play on launch day (the biggest one)

| Step | Who gets in | What we need |
|---|---|---|
| Publish + answer 1 question | **16+ age-checked, and Trusted Friends**, in most countries. Shown as "Content May Vary" | Age-checked owner |
| + full questionnaire | Every country, and our real rating | About 15 min to 1 hour |
| + Roblox Select (ages 9 to 15) and Kids (5 to 8) | **Everyone our rating allows** | Group owner's ID, 2-step verification, **1,000 Robux refundable fee** (or 2 months of Plus / Premium), and **100 plays by "highly engaged" age-checked 16+ players in 60 days** |
| Quick way | Same | **50,000 Robux**, refundable, checked in up to 48 hours |

Sources: [Kids and Select](https://create.roblox.com/docs/en-us/production/publishing/kids-and-select), [Publishing](https://create.roblox.com/docs/en-us/production/publishing/publish-games-and-places) (18 Dec 2026); [the 250 to 100 change, 19 Nov 2026](https://devforum.roblox.com/t/a-simpler-path-to-publish-plus-invite-early-testers/4930524). The free waiver of the 1,000 fee [ended 19 Dec 2026](https://devforum.roblox.com/t/weekly-recap-october-26-30-2026/4966810). All official.

- **A "highly engaged" player must have bought something on Roblox in the last 60 days** (anywhere, not from us). Myanmar players who never buy do not count towards the 100. This could be slow for us. [official rule; the worry is my guess]
- **Rating:** Minimal and Mild = all ages. **Moderate = 9 and up.** Any casino look (chips, roulette, a casino building), even one nobody can play, is **Moderate at least**; another line on the same page says such games are for **13 and up** only, so expect to lose everyone under 13. Playable betting or slot machines are banned. Alcohol = Restricted, 18+ only. ([Content ratings](https://create.roblox.com/docs/en-us/production/promotion/content-ratings), 18 Dec 2026, official.)
- **Robbery:** the questionnaire asks about realistic crime *methods*. Keep ours game-like (hold a button, fill a bag), never a lesson.
- Answer "yes" to: digital purchases, and paid random items (the Spin; the Skyfreight crate if it goes on). A wrong answer can get the game removed. New random item = send the form again.

### 4b. Paid random items (wheel, crates, luck)

Rule text: [docs](https://create.roblox.com/docs/en-us/production/monetization/paid-random-items), 18 Dec 2026; [clarified 26 May 2026](https://devforum.roblox.com/t/clarifying-requirements-for-paid-random-items/4654622). Official.

- It counts if you pay Robux, **or pay cash that can be bought with Robux**. Free or earned-only random gifts don't count.
- **Every possible prize with its % before buying**, adding up to 100%. A long list may sit behind a button that says "Info" or "Details" in words. A bare "i" is not enough.
- Luck boosts and pity must show the changed number, live. If a prize can be won only once, the odds shown must change for that player.
- **Every result must be worth something.** A 30% refund for a duplicate car is fine; "nothing" is not.
- Paying to refresh a random shop is itself a random item. So **never sell a Night Market refresh** without odds and the block.
- Restricted places named by Roblox: **Australia, Belgium, Netherlands, United Kingdom (under 18), Brazil.** The post does not say whether adults there are blocked too (for the UK it is under 18 only). The list changes; Roblox's check (`ArePaidRandomItemsRestricted`) keeps it right for us.
- For blocked players: hide it, or sell the prize directly at its fair price (10 Robux at 5% = 200 Robux).
- If players may ever trade such items, a second check is needed (`IsPaidItemTradingAllowed`).

### 4c. Timers, "only today", old prices

([Docs](https://create.roblox.com/docs/en-us/production/monetization), 18 Dec 2026, official.)

- A discount that is always on is "not genuine". A discount that lasts only a very short time is "not fair".
- No countdown that restarts for the same item. No "almost sold out" if it isn't true. A "deal of the day" shown every day is named as a bad example.
- Avoid words like "LAST CHANCE". Use "View item", "See price", "Open shop".
- Paying to skip a waiting timer is "not recommended": players dislike it.
- **The only honest crossed-out price is one Roblox sends us** (a Plus or Roblox discount, in `PriceDiscountDetails`).

### 4d. Refunds and chargebacks

- A refunded **pass** is taken back by Roblox by itself. A refunded **product** is not: the player keeps the cash or car unless we remove it. ([Refund webhook, 23 Sep 2026](https://devforum.roblox.com/t/new-transaction-refunded-webhook-notifies-when-a-purchase-is-cancelled/4890339), official.)
- Roblox can now tell us at once, but only by sending a message to a web address we own, set up by the **group owner**. We have no such web server.
- Too many chargebacks can stop our Creator Rewards. Share of sales that are refunded: not found.
- We may not take away something people paid for without fair notice. ([Community Standards](https://about.roblox.com/community-standards), read 24 Dec 2026.)

### 4e. Ads and age

- **Rewarded video: never for under 13s.** Billboards and brand deals: all ages, with food, cosmetics, medicine and finance brands kept away from under 13s. ([20 Mar 2026](https://devforum.roblox.com/t/new-advertising-policies-standards/4527365), official.)
- Whether pre-roll ads are shown to under 13s: not said.
- A real brand that **pays** us (or gives us something) for its sign is an ad: register and label it. Real signs shown only for realism, unpaid, are not described as ads there.

---

## 5. What this means for us, with numbers

### Before 31 December (no new art, little code)
1. **Get past the 16+ gate.** Group owner: ID, 2-step, full questionnaire, pay the 1,000 Robux fee. Then watch Creator Hub > Publish Settings > Manage Audience for the 100. The 50,000 fast lane is refundable, but I would wait and see how fast the 100 fills first. [guess]
2. **Creator Hub > Monetization > Shop:**
   - **Garage Space 49: Listed**, with its own icon.
   - **Starter Pack: Not Listed.** It is once per player; bought a second time it gives only the cash.
   - **Spin and any crate: Not Listed.** Outside the game, our own country check and odds window do not run. Whether Roblox checks there is not found.
   - Products made after 7 Jul 2026 start as Not Listed, and ours were made on 18 Nov, so today they are most likely all hidden.
3. **Leave Managed Pricing ON** for all passes and products. Regional price is 30 to 100% of ours, so a 499 pass may show anywhere from about 150 to 499. The exact Myanmar price is not published; look at it on a Myanmar phone. At the lowest price we earn about 105 on a 499 pass, and that is right for our first players. [my sum]
4. **Private server: 149 Robux, set once.** 70% of 149 = 104 from a normal buyer, and it reaches the 100 maximum Roblox pays for a Plus member. At 100 Robux we would get only 70 from both. Button text: "Play with friends only".
5. **Pre-roll ad check:** in Studio's PlayerEmulator, see that the player waits on our menu until the ad ends, and that music doesn't start under the ad.
6. **One Share Link for TikTok and one for Facebook**, never a plain link. A new player who comes through it can pay us 35% of their first $100.

### In the first month
7. **Roblox Plus row in the shop:** 750 Robux per new member, against 349 for a 499 pass. Say plainly what Plus is and that it costs real money each month. Give a small gift such as a plate frame, never speed in races. **Our +10% pay bonus checks only the old Premium; Plus members get nothing today** (`server/Store.lua`, `checkPasses`). One line fixes it (`HasRobloxSubscription`).
8. **Pass free trials when Roblox's bug is fixed.** Start with 2x Cash: a player feels it in one session. Our `Offers.lua` would count a trial as a sale, so fix that first.
9. **One monthly pass, 199 Robux** [guess for the price]. 1,000 members = 139,300 Robux a month for us. Think hard first: its benefits cannot be taken away later.
10. **One rewarded video**, once we have 2,000 visitors a month: for example "2x cash for 15 minutes", made as a cheap product (about 9 Robux [guess]). Switch on "Exclude likely purchasers". Never the wheel.

### What each source can bring towards 1,000,000 a month [my sums]

| Source | What it takes for 1,000,000 Robux in our pocket |
|---|---|
| Pass at 499, full price | 2,863 sales |
| Pass at 499, cheapest region (about 150) | 9,524 sales |
| Garage Space at 49 | 29,155 sales |
| Creator Rewards, daily | 6,667 Active Spenders a day, every day |
| Private servers at 149 | 9,588 a month |
| Plus sign-ups | 1,334 new members every month, each staying 3 months |
| Rewarded video at 0.29 a view [dev claim] | about 3.5 million views: **a small extra, not a plan** |

Myanmar players rarely count as Active Spenders ($9.99 in 60 days) [guess], so Creator Rewards becomes real money only when players from richer countries come.

### How the shop must look, because of Roblox's rules
- Every Robux price comes live from Roblox. Ours do already (`MenuShop.lua`, `OffersClient.lua`, `RewardsClient.lua`). If Roblox gives a discount, show the old price crossed out and the new one, because that one is true.
- Keep our own SHOP button. Leave Roblox's extra button off at first: it sits top left, where our phone HUD already has cards, and the one public result for the Shop is poor. Test it later with Roblox's Experiments tool. [guess]
- "Odds" next to every random buy, as a word, before the buy button.
- No clocks on Robux items, except a real event with a real end.

### Decisions only the owner can make
- **Cash packs.** They are allowed. They would make the cash crates "paid random" beyond any doubt (the Starter Pack's $50,000 already does it once per player). The country block is already built (`Crates.lua`), so the cost is only that some countries see no cash crates.
- **Skyfreight crate (399):** allowed with odds, the country block and the questionnaire updated. Blocked players (UK under 18, and some or all in Australia, Belgium, the Netherlands and Brazil) bring nothing unless we also sell the cars directly to them.
- **The Rewards building:** if it still looks like a casino (chips, roulette, the word "casino"), our rating is Moderate at least and we lose ages 5 to 8, perhaps everyone under 13 (Roblox's page says both). A prize hall without those keeps the door open. Nobody has checked the models yet. (No slot, roulette or betting code was found in `src`.)

### Not sure, please check
- Whether the thin R6 driver arms in first person (`client/Driving`) break the "R15 all the time" rule for the $0.0054 rate. The docs say 100% of active play time.
- Which countries can see ads; whether Myanmar can. Not found.
- How many Myanmar players have done the age check. Not found.
- The real hold time on our sales: 5 or 30 days. Our first sale will show it.
