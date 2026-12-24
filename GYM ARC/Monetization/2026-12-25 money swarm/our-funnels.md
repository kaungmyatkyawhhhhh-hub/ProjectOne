# Our funnels and money events (25 Dec 2026)

Read only. Code read from the open Studio place (Edit copy of `Server.Analytics`, `SessionAnalytics`, `ActionService`, `MonetizationService`, client callers). That is the saved copy, not proof of what is published. Data from vault notes; I did not open Creator Hub.

## The short answer

- Funnels exist, but they mostly measure the tutorial and growth. Only **Store** follows a Robux purchase, and only from the Store window.
- We cannot answer "how many who see an offer buy, then buy again".
- Two measuring problems matter more than a new funnel: far more custom event names than Roblox allows, and several offers that log nothing.

## Funnels in the code

| Funnel | Steps | Data ever read? | Verdict |
|---|---|---|---|
| Onboarding (Roblox's onboarding type) | 29: joined, bench, first muscles, first Growth Spurt (GS) 15, chapter 1 to GS2 | Yes, 4-11 Dec | Keep |
| FirstSession | 15: joined, loaded, machine, rep, 10 reps, 1 min, rank, GS1, arm wrestle, arm win, first coin spend, bar, 10 min, Christmas reward, 15 min | **No reading found** (built 15 Dec) | Keep, read it |
| Progression | 25: joined, GS1-6, Alter 1-15, stars 1-3 | Yes, 4 and 8 Dec | Keep |
| NextGrowthSpurt | 6 per spurt: 25/50/75%, goal, done | Yes, 4 and 8 Dec | Retire (question answered: leak is spread along the bar) |
| Store | 4: opened, item tapped, buy tapped, bought | Once, 8 Dec (early data): 91 / 7 / 1 | Replace with a purchase funnel |
| PlateShop (coins) | 3: opened, buy tapped, bought | 8 Dec: 197 / 72 / 1 (found a bug, fixed) | Retire |
| Advent | 4: calendar, claim, shop, reward | 8 Dec: 431 / 410 / 226 / 167 | Retire now (Christmas is today) |
| Intro | 3 | 4 Dec: loses only 2-3% | Retire |
| Loading | 3 | 4 Dec: 97.5% reach Playing | Retire (Load_ timings stay) |
| Session | 9: 0, 3, 5, 10, 15, 20, 30, 45, 60 min | No reading found | Retire (dashboard already has a first-session curve) |
| FirstGrowthSpurt, FirstMinutes, GrowthSpurt2-6 | switched off in code | read 4 Dec | Already retired |

That is 9 custom funnels plus Onboarding = our 10. Roblox says "up to ten funnels" ([event types](https://create.roblox.com/docs/production/analytics/event-types), [funnel events](https://create.roblox.com/docs/production/analytics/funnel-events)). Whether Onboarding counts, and whether a retired name frees its slot at once: not found. Check in Creator Hub before adding names.

## Money events

| Event | What it records | Read? |
|---|---|---|
| `Offer_Shown/Tapped_<id>`, `Offer_Bought_<id>` (supplement shop only) | offer cards | Yes, 4 and 8 Dec |
| `Shop_Opened` | store opens | 506 a day (4 Dec) |
| `Product_Bought_<key>` (value = Robux) | every product and pass | about 0 per day each |
| `FirstPurchase` (Robux; product, spurt, minutes) | first buy | no reading found |
| `SecondPurchaseWithin7Days` | second buy, once | no reading found |
| Economy events | Coins and DNA sources and sinks (not Robux) | no reading found |

## Problems found

1. **Too many event names.** Roblox's limit is 100 custom event names ([event types](https://create.roblox.com/docs/production/analytics/event-types)). Our event list showed **206** on 4 Dec ([snapshot](../../Progress/2026-12-04%20GYM%20ARC%20-%20Analytics%20snapshot%20(system%20audit).md)). The page does not say what happens past 100. Newer events (FirstPurchase, SecondPurchase, Session_End) may be missing. Check before trusting any zero.
2. **Silent drops.** The server logs only offer ids on a fixed list. Sent by the client but not listed: `TableNorthStar`, `TablePremium`, `KeepIt_*`, `LiftBoost`, `GetRolls`. Also `StandPrompt` and `LimitedShopPrompt` (limited items) have no handler at all. The same bug hid the most-seen card before 5 Dec.
3. **Prompts outside the Store are blind.** Robux prompts also open from machines, aura rolls, Alters, trainers, skins, daily reroll, Christmas pass, Advent, supplement shop, crews, limiteds, gifts and offer cards. Cancelled prompts are never logged.
4. **Store step 4 can overcount:** any purchase within 15 min of a cancelled Store prompt counts.
5. **Repeat buying stops at two**, and only within 7 days.
6. FirstSession step "First purchase (coins)" is a coin spend, not Robux.

## Offer cards, last reading (6-8 Dec, shown to tapped)

HUD slot 6.5%, Starter sticky 7.6%, Out of stamina 3.8%, Auto Rep chip 3.3%, Invite 0.9%. On 4 Dec: SuppPR 14.8% (best), StarterPackLimited and AutoRep 0.2%. A tap is not a sale.

## What is missing between "sees an offer" and "buys again"

saw → tapped → **Roblox prompt opened** → **bought or closed** → received → **used** → **saw next offer** → **bought again** → **third**

Bold = not logged today (prompt and bought exist for the Store only).

## Proposed set (my recommendation)

**Funnels (6 used, 4 spare):**

| # | Funnel | Steps |
|---|---|---|
| 1 | Onboarding | as now |
| 2 | FirstSession | as now |
| 3 | Progression | as now |
| 4 | Purchase (one session per offer or prompt) | 1 offer or item tapped, 2 prompt opened, 3 bought |
| 5 | Payer (once per player, after first visit) | 1 first offer seen, 2 first prompt, 3 first buy, 4 second buy, 5 third buy |
| 6 | Pass (season/event pass) | 1 opened, 2 track claimed, 3 buy tapped, 4 bought |

Rules:
- Roblox marks earlier steps complete if a later one is logged first ([funnel events](https://create.roblox.com/docs/production/analytics/funnel-events)). Guard each step server-side, as Store does now.
- Only the 10 most recent session ids per user per funnel are tracked (same page). So "seen" is counted by the event below, not by funnel 4, or card views would push real buys out of the 10.
- Log "prompt opened" and "closed" with one shared client helper around every `Prompt...Purchase`, checked on the server.

**Events:** replace the per-id names with one name, `Offer`, with three fields: offer id, action (seen, tapped, prompt, bought, closed), where or which spurt. Roblox allows about 8,000 combined field values, far more than we need. Do the same for Guide_ and HallOfFame_ names to get under 100. Drop `Product_Bought_*`; Creator Hub already reports sales per product.

**Limits to keep:** global rate is 120 + 20 x CCU AnalyticsService calls per minute ([event types](https://create.roblox.com/docs/production/analytics/event-types)); charts take about 24 hours to appear. I did not measure our call rate.

**Order of work:** (1) add the missing ids, or move to the `Offer` event; (2) free the slots; (3) build Purchase and Payer; (4) read after 3 days. This changes no price and adds no pressure.

## Not found
- Which of these builds is published.
- Any reading of FirstSession, Session, FirstPurchase, SecondPurchase or Economy data.
- What Roblox does with event names past 100.
- Whether Onboarding counts against the 10 funnels.
