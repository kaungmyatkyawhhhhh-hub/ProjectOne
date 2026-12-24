# Subscriptions (checked 25 Dec 2026)

## Verdict
**Not now.** A subscription will not get us near 1M R$ a month. Our earlier sim said +1% to +2% on about 49k R$ ([[2026-12-04 GYM ARC - Monetization deep dive (100+ ideas, ranked)]]). It sells to players who keep coming back, and at D1 5-9% with 0.21-0.24% payers very few do. Build it after retention improves.

## The rules (official)
Source: [Creator Docs, Subscriptions](https://create.roblox.com/docs/production/monetization/subscriptions)

| Topic | Robux price | Local currency price |
|---|---|---|
| Price | any, 49 R$ or more | $2.99 / 4.99 / 7.99 / 9.99 / 14.99 |
| We keep | 70% every month | 70% first month, then 100% (of base Robux at $0.01 = 1 R$) |
| Where | all platforms and countries | web, iOS, Android only; not in India, Indonesia, Japan, Türkiye, Vietnam and others |
| Who can sell | any creator | ID or phone verified |
| Hold | about 5 days | 30 days |
| Regional pricing | on, cannot be turned off | none |

- Always auto-renews, monthly. No one-off version ([Help](https://en.help.roblox.com/hc/en-us/articles/20292312961556)).
- Up to 50 per game. No Bronze/Silver/Gold tiers.
- Benefits must last the whole paid term, be the same on every platform, and not be quietly removed.
- Robux price changes once per 60 days; rises need 30 days' notice.
- Deleting an active subscription refunds everyone. To retire it: take it off sale and let the term end.
- Sell with `PromptSubscriptionPurchase`; check status on the server; show the button only when `PolicyService` `IsEligibleToPurchaseSubscription` is true ([engine docs](https://create.roblox.com/docs/reference/engine/classes/PolicyService)).

A $2.99 local sub pays about 210 then 300 R$ (my arithmetic from the doc's $5 example). A 149 R$ sub pays 104. Local pays more, but needs a card or app store and excludes consoles.

## Cancel and children
From the [Help article](https://en.help.roblox.com/hc/en-us/articles/20292312961556):
- Settings > Subscriptions > open it > **Cancel Renewal**. Cancel at least 24 hours before renewal. Benefits stay until the term ends. No refunds.
- Under-18s can subscribe, subject to Apple/Google parental controls.
- Not enough Robux or a failed card ends the subscription automatically.

So **Robux is the safer choice for our ages**: it spends a balance the child already has and stops when that runs out.

UK: new subscription law applies to contracts from 1 Jan 2027 (reminder notices, cooling-off, easy online exit) ([CMA guidance](https://assets.publishing.service.gov.uk/media/6acf97da2de3184ccf8b814e/subscription-contracts-rules-guidance.pdf)). Who counts as the "trader" (Roblox or us) is not stated in anything I read. Not legal advice.

## Who sells them

| Game | Price | Inside | Source, strength |
|---|---|---|---|
| Adopt Me, Pets Plus | 299 R$ (was $2.99) | VIP, sticker pack (random), golden lettuce (random pet), 2nd-pet certificate, streak saver | [fan wiki](https://adoptme.fandom.com/wiki/Pets_Plus), medium |
| Bloxburg | 2 sizes, price not found | game currency, loyalty bonus growing in months 2 and 3 | [Roblox staff post, Mar 2024](https://devforum.roblox.com/t/subscriptions-within-experiences-welcome-to-bloxburg-and-slap-battles/2861569), may be outdated |
| Slap Battles, VIP Club | $2.99 | exclusive gloves, 2x slaps, passive gain, chat tag, gifting | same post |
| Pet Sim 99, MVP | about $2.99 | perks while subscribed; list not verified | search summary only, weak |

No confirmed subscription found for Blade Ball, Dress To Impress, Blox Fruits or Grow a Garden (searched, not proof of none). No gym simulator example found.

## Real results
- Roblox's claim (May 2024): developers who added subscriptions saw **+7% in-experience spend** on average; method not given ([DevForum](https://devforum.roblox.com/t/increased-payouts-for-subscriptions-within-experiences/2963619)).
- Bloxburg and Slap Battles monetize "at a consistently high level"; no figures.
- A Jan 2026 thread asking for stats got opinions, no numbers ([DevForum](https://devforum.roblox.com/t/how-well-do-subscriptions-perform/4263361)).
- Conversion, renewal and churn rates for Roblox subscriptions: **not found**.

## What 1M would need (arithmetic, not a forecast)
At 149 R$ (we keep 104), 100 subscribers = about 10.4k R$ a month. 10% of the goal needs about 960 active subscribers; our whole payer base today is far smaller than that would require. Plus subscribers' discounts are paid by Roblox, so they do not cut our take.

## If we build one later: "Gym Club"
Gate (my judgement): D1 8%+ held, D30 measurable, and someone commits to one new item every month.

- **99 R$ a month**, Robux only. Clearly below VIP (299 once). Raising later needs 30 days' notice.
- On joining: a fixed coin and supplement pack, shown item by item.
- While active: CLUB tag, small EXP bonus (not used in arm wrestling).
- Monthly: one new accessory with its small perk, **kept after cancelling**.
- No rolls, eggs or random packs. No daily claim that is lost if a day is missed. No offline coins.
- Card text: "Renews every month for 99 Robux. Cancel any time: Settings > Subscriptions, at least a day before renewal. You keep this month's perks."
- Never prompt it in the first session; one card in the shop.
- Measure: views, prompts, purchases, month-2 renewal.

## Manipulative tricks: do not use
| Trick | Seen | Why not |
|---|---|---|
| Loyalty bonus that resets to zero on cancel | Bloxburg | pressures a child to keep paying |
| Streak saver inside the subscription | Adopt Me | sells relief from our own pressure |
| Random packs as a sub perk | Adopt Me | paid random item: needs odds and policy blocking |
| Counting on people forgetting to cancel | a developer argued this in [2024](https://devforum.roblox.com/t/subscriptions-expansion-new-features/2846455) | takes money without consent in practice |

## Better use of time now
Roblox Plus pays **250 R$ a month for up to 3 months** per new Plus subscriber signed up through our in-game prompt ([docs](https://create.roblox.com/docs/production/monetization/roblox-plus)). Our PlusService button already exists. Count its prompts and sign-ups and make sure it works before building our own subscription. Also show live prices from `GetProductInfoAsync`, so Plus members see their discounted price.
