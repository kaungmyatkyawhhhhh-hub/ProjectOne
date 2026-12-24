# Funnels and money analytics (25 Dec 2026)

## Short answer
- Yes, we have funnels. The code logs **10** (onboarding + 9 named), which is Roblox's whole limit. To add money funnels we must remove some.
- Only one of them is really about money (Store), and it cannot say **which item** or **which card** sells.
- Our custom event names can exceed Roblox's limit of **100**. Fix this first.
- Funnels do not make Robux by themselves. They show where buyers stop.

## Roblox's limits (official docs, opened today)
| Thing | Limit |
|---|---|
| Funnels | 10 (dashboard tabs); 100 steps each |
| Custom fields | 3 per event (CustomField01-03, text only); 8,000 value combinations, then "Other" |
| Custom event names | 100 |
| Economy | 10 currencies (charts take 5); transaction types: 20 before "Other"; item SKUs: 100 before "Other" |
| Rate | 120 + 20 x players online, requests a minute |
| Recurring funnel | only the 10 newest session ids per user per funnel are tracked |
| Where | server only, published game; not Studio |
| Delay | charts about 24 h; "View Events" is near real time |

Funnel rules: only the first copy of a step counts; a skipped step marks earlier steps done; **filters and custom-field breakdowns apply to step 1 only**; a funnel is filed under the day the player entered; after changing steps, start the date range at the change. ([Funnel events](https://create.roblox.com/docs/production/analytics/funnel-events), [event limits](https://create.roblox.com/docs/production/analytics/event-types), [custom fields](https://create.roblox.com/docs/production/analytics/custom-fields), [custom events](https://create.roblox.com/docs/production/analytics/custom-events))

Calls: `LogOnboardingFunnelStepEvent(player, step, name, fields)`, `LogFunnelStepEvent(player, funnel, sessionId, step, name, fields)`, `LogEconomyEvent(player, flow, currency, amount, balance, type, sku, fields)`, `LogCustomEvent(player, name, value, fields)` ([AnalyticsService](https://create.roblox.com/docs/reference/engine/classes/AnalyticsService)). There is also a newer **Journey** tool for branching paths (2-10 stages, 1-10 nodes each), useful for shop browsing ([Journey events](https://create.roblox.com/docs/production/analytics/journey-events)).

## What we log now (read from the live place's scripts, read only)
Onboarding, FirstSession, Intro, Progression, NextGrowthSpurt, Store, PlateShop (coins), Advent (Christmas), Session, Loading. Also economy events for Coins and DNA, progression events, `FirstPurchase`, `SecondPurchaseWithin7Days`, `Offer_Shown/Tapped/Bought_<offer>`, `Product_Bought_<key>`, `Session_End`.

Problems:
1. **Names over the limit.** The offer list has 34 ids; x 3 prefixes = up to 102 names, before product, code, guide and load names. How many actually reached the dashboard, and what Roblox does with name 101, not checked.
2. **Store funnel** (opened, item tapped, buy tapped, bought) has no product or placement field.
3. **Purchases from offer cards** are in no funnel.
4. `Product_Bought_Pass_*` records the listed price, not what was paid.

## Recommended set (10)
| # | Funnel | Type | Steps | Fields (on step 1) |
|---|---|---|---|---|
| 1 | Onboarding | keep | as now | - |
| 2 | FirstSession | keep | as now | device comes built in |
| 3 | Progression | keep | as now | - |
| 4 | NextGrowthSpurt | keep | as now | spurt |
| 5 | Loading | keep while load leaves are a worry | as now | - |
| 6 | Store | keep | opened, item tapped, buy tapped, bought | entry button; stage; payer yes/no |
| 7 | **Offer** (new) | recurring, one id per card shown | shown, tapped, Robux prompt, bought | offer id; moment; product |
| 8 | **Checkout** (new) | recurring, one id per prompt | Robux prompt opened, bought | product; placement; stage |
| 9 | **FirstPurchase** (new) | one per player, new players | joined, saw any offer or Store, tapped a price, first Robux prompt, first buy | - (use built-in filters) |
| 10 | **RepeatPurchase** (new) | one per payer | first buy, opened Store or saw an offer on a later day, prompt, 2nd buy, 3rd buy | first product; stage; source |

Remove: **Advent** (season over), **Intro** (answered its question), **PlateShop** (coins, not Robux; use economy events), **Session** (`Session_End` plus Roblox's engagement charts cover it). Not found: whether a retired funnel frees its slot at once.

"Need moment" offers are funnel 7 with `moment` = stamina, record, spurt, boss, coin shortage. "Bought" must come from `ProcessReceipt`; Roblox says `PromptProductPurchaseFinished` does not confirm a purchase ([developer products](https://create.roblox.com/docs/production/monetization/developer-products)).

This set is my design. Roblox's only official money example is a shop funnel (opened store, viewed item, added to cart). A public studio standard for first-purchase, need-moment or repeat funnels: **not found**. Unity advises tracking 2nd and later purchases and the time between them ([Unity](https://unity.com/how-to/measuring-player-journey-new-user-payer), seen in search results only).

### Custom events after the change
- Drop `Offer_*` (funnel 7 replaces them).
- One `ProductBought` with field = product, value = `receipt.CurrencySpent`.
- One `Code_Redeemed`, one `Guide`, one `Load`, with the id in a field.
- Keep `FirstPurchase`, `SecondPurchaseWithin7Days`, `Session_End`.
- Economy: keep; log every Robux pack as `IAP` with its own SKU.

## What the dashboards give for free
- **Monetization:** revenue (products, passes, commissions), conversion rate (% of daily players who pay), paying users, ARPPU, ARPDAU ([docs](https://create.roblox.com/docs/production/analytics/monetization)).
- **Per product:** Monetization > Developer Products (or Passes) > Analytics: sales and net revenue, top 8 graphed, plus a data download ([docs](https://create.roblox.com/docs/production/monetization/developer-products)). Per-product views or conversion: not found; our funnels 7 and 8 supply that.

## A/B tests
**Experiments** ([docs](https://create.roblox.com/docs/production/experiments)): values from `ConfigService:GetConfigForPlayerAsync(player)` (not `GetConfigAsync`); control + up to 2 variants; 14-60 days; up to 10 running; default metrics D1, D7, playtime, ARPU, ARPPU, conversion; up to 3 custom metrics from custom, economy or funnel events. Ask for the config value only when the player reaches the feature. Roblox warns games under 1,000 daily players may struggle. The launch post lists shop UX, starter pack types and item prices as tests ([DevForum](https://devforum.roblox.com/t/live-now-use-configs-and-experiments-to-grow-your-game-faster/4051385)).

**Our limit (my arithmetic, 80% power, 95% confidence):** at 0.22% payers, detecting a 20% lift needs about 180,000 players per side; a 50% lift about 29,000; a doubling about 7,000. So test big changes only, and judge small ones by prompt rate (funnel 7), which has more events.

**Price optimization** (Managed Pricing) needs about **60,000 transactions in 30 days** ([docs](https://create.roblox.com/docs/production/monetization/price-optimization)). We have a few hundred, so it is closed to us. Regional pricing is in the same tab and has no stated minimum; prices must be read by script, not typed in ([announcement](https://devforum.roblox.com/t/managed-pricing-one-system-for-better-pricing-and-earnings-growth/4684738)).

## Order of work
1. Cut event names; add the product field.
2. Build funnels 7-10; remove the four.
3. Wait 7 days; read Offer by offer id and Checkout by product. Fix the worst step.
4. Then one big experiment (for example Store layout or starter pack), 14+ days.

Seen in passing: an offer id `TitanMaxOutFail` (a buy card after a failed lift). Offering at a failure is pressure: **do not use** (see need-moments note).
