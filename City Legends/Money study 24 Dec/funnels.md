# What Myanmar City must measure from release day (24 Dec 2026)

**How sure:** OFFICIAL = Roblox docs or staff. MEASURED = counted over many games. CLAIM = one developer. SIM = our own pretend players, not real ones. GUESS = mine. "Not found" = I looked and there is no public number.

**Files with this report**
- `Track.lua`: the one module that talks to Roblox Analytics. Complete.
- `apply_track.py`: all 61 small edits in 18 files that call it. `python build/swarm/money/apply_track.py src` only checks; add `--write` to do it.

**Tested:** Track in plain Lua (17 checks: once-only steps, cash adding up, leaving, errors, a full server, a flood of 3,000 events). The new Offers.lua (13 checks). All 18 changed files pass `luau.py`, and the crate / Night Market test still passes (122 checks), on a copy of `src`. **Not tested:** nothing ran in Roblox or in Studio. **Update, 24 Dec evening:** the edits are in `src` and in Studio, and the "to go" card is built, so ShortCash has all 4 steps. Line numbers below are from before that.

---

## 1. Short answer

1. **Today's first-minutes funnel cannot tell us why people leave.** It starts only after the save has loaded, so everybody who leaves on the loading screen is invisible. It also follows the guide, not the player: whoever taps the guide's X looks like a lost player, even if he plays for an hour.
2. **Today's shop numbers are wrong in 4 ways** (section 3). The worst: "seen" is counted once in a player's life and "prompted" every time, so the ratio means nothing.
3. **The new set: 6 funnels, 8 custom events, 1 money chart.** That is 6 of 10 funnels and 8 of 100 event names. It uses about 40% of Roblox's request limit in a very busy full server.
4. **The most useful new event is ShortOfCash**: what the player wanted, and how much was missing. It tells us what to sell and at what size, before we build it.
5. **Do it before opening day.** Only new players walk the first-minutes funnel, and each player walks it once. What we don't log on day 1 can't be got back.

---

## 2. Facts

### Roblox's rules
All docs below say "last updated 18 Dec 2026". OFFICIAL.

| Fact | Link |
|---|---|
| Events count only from the **server** of a **published** game. Nothing counts in Studio | [Funnel events](https://create.roblox.com/docs/production/analytics/funnel-events) |
| 10 funnels, 100 steps each, 100 event names, 3 custom fields (up to 8,000 combinations, the rest becomes "Other"), 10 currencies, 20 transaction types, 100 item names | [Event types](https://create.roblox.com/docs/production/analytics/event-types) |
| 120 + 20 x players requests a minute. Staff, 2 Aug 2024: "The limit is per server instance" | [Event types](https://create.roblox.com/docs/production/analytics/event-types), [DevForum](https://devforum.roblox.com/t/analytics-track-funnel-and-economy-events-to-grow-your-experience-faster/3060398?page=6) |
| Too many event names: the extra ones are **dropped**. Too many field values: "Other" (staff, 20 Sep 2024). Extra funnels are dropped without a message (staff, 26 Jul 2024) | [DevForum](https://devforum.roblox.com/t/analytics-track-any-custom-event-you-want-and-use-custom-fields-for-segmentation/3163688?page=3), [DevForum](https://devforum.roblox.com/t/clarification-on-funnel-analytics-limits/3084051) |
| A later step **completes all earlier ones**. A repeated step is ignored but still uses a request | [Funnel events](https://create.roblox.com/docs/production/analytics/funnel-events) |
| Filters look at a try's **first step only**: item and place must be known at step 1 | same |
| Charts take about 24 hours. The **View Events** button shows events almost live | [Event types](https://create.roblox.com/docs/production/analytics/event-types) |
| The "window closed" signal of a product is no proof of a sale: count products on the saved receipt | [Developer products](https://create.roblox.com/docs/production/monetization/developer-products) |
| Roblox's own Shop is in the game menu by default, so sales arrive without our window | [Shop](https://create.roblox.com/docs/production/monetization/shop) |
| Discovery counts a new player from Home who leaves in **under 60 s** (and 61 to 180 s) against the game | [Discovery](https://create.roblox.com/docs/discovery) |
| Age, country, language, phone / PC, payer or not, traffic source are **already built in** as breakdowns. Don't spend our fields on them | [Dashboard](https://create.roblox.com/docs/production/analytics/analytics-dashboard) |

### New in 2026, and whether we need it
| Feature | Verdict | Why |
|---|---|---|
| **Progression events** | **No** | The docs page is gone (404) and the event list no longer names it. A "Levels" funnel does the same job |
| **Journeys** (3 Nov 2026, [post](https://devforum.roblox.com/t/analytics-understand-complex-player-funnels-with-journeys/4973876)) | Later | A map of paths. Needs setup by hand; good for "what do they do after the first pay?" |
| **Experiments** ([docs](https://create.roblox.com/docs/production/experiments)) | From about 1,000 daily players | Roblox warns that smaller games may not get useful results. They can use our events as the score. Don't change event code while one runs |
| **Alerts** ([docs](https://create.roblox.com/docs/production/analytics/alerts)) | From 100 daily players | Crashes, memory, FPS, play time; not funnels. Make 3: crash rate, out of memory, session time on phones |
| **Player segments** (`GetPlayerSegmentsAsync`, 3 Apr 2026, [post](https://devforum.roblox.com/t/personalize-player-gameplay-new-platform-spender-active-payer-and-tenure-api-calls/4556228)) | Later | Tells the server if somebody pays on Roblox. Never for a different price or pressure |
| **Free trials of passes** (2 Dec 2026) | Off | A trial also says "bought". Before switching on: check `GetPassOwnershipAsync` in Offers and Store |

### What is normal elsewhere
| Number | Value | How sure |
|---|---|---|
| Official healthy step rate | **Not found.** Staff advice only: fix the biggest and earliest drop first ([12 Jul 2024](https://devforum.roblox.com/t/improving-onboarding-through-funnel-events/3064458)) | OFFICIAL |
| Roblox's own example game | Step 1 to 2 kept 30%; under 3% reached the last of 9 steps (same post) | OFFICIAL example |
| Leave without pressing one button | about 50%, and 30% finish onboarding ([14 Aug 2026](https://devforum.roblox.com/t/4810040)) | CLAIM |
| Come back next day (D1) | Middle game 10.3%, top 1% 22.2%, over 1M monthly players ([GameAnalytics](https://gamedevreports.substack.com/p/gameanalytics-key-roblox-and-roblox), Aug 2025 to Jul 2026) | MEASURED |
| Dashboard's D1 band, example in the docs | 12.1% (middle) to 18.7% (top tenth) | OFFICIAL example |
| Visit length | 9.8 min middle, 16.6 top 5% (GameAnalytics) | MEASURED |
| Players who pay | 3.8% in a whole **year** (GameAnalytics). 1.2% on one **day** in one game ([24 Mar 2025](https://devforum.roblox.com/t/very-low-arppu-in-floor-race/3566999)) | MEASURED / CLAIM |
| Robux shop opened, window opened, bought | **Not found** anywhere for Roblox. Our first 2 weeks are the baseline | |
| Our own pretend kids (guide version G) | Still there after 60 s 94%, 180 s 88%, 300 s 70%. With less patience (7 s): 71 / 60 / 39 | SIM |

---

## 3. Today's 5 steps: keep, drop, add

| Today (`server/Guide.lua:27`) | Decision | Why |
|---|---|---|
| 1 Joined | **Keep, but earlier** | Logged at line 117, after the save loads. Must be the moment the player arrives |
| 2 Got a car | **Split in two** | "Picked" is a choice, "on the road" is a loading wait. Today one drop hides both |
| 3 Delivery started | **Keep, from the server** | The client reports it today and could send anything. A taxi job counts too |
| 4 Delivered | **Keep, as "First pay"** | A first race is just as good |
| 5 Next goal seen | **Drop** | A message shown for 12 seconds. Nobody does anything. Finishing or skipping the guide sets it |

**New: 8 steps.** 1 Joined · 2 Loaded · 3 Car picked · 4 On the road · 5 Drove · 6 First job started · 7 First pay · 8 Second pay

"Second pay" matters most: the guide leads to the first one, the second is the player's own choice.

No time steps ("stayed 5 minutes"): a later step completes the earlier ones, so somebody who stood still for 5 minutes would count as "First pay". The dashboard already has a first-visit chart by minute.

**Mistakes in today's counting (all fixed by the edits)**
1. `Offers.lua:131`: shop "seen" is logged once in a life, "prompted" every time.
2. `Offers.lua:170`: a product counts as bought when the window closes, not when the receipt is saved.
3. `Offers.lua:161`: a sale from Roblox's own Shop is counted as "store". A closed window is never forgotten, so a later sale goes to the wrong place.
4. `RewardsClient.lua:830`: the wheel's spin (R$ 25) is never counted at all.
5. `Guide.lua:70`: `GuideSkipped` puts the step in the value, so the chart shows an average ("step 2.6").

---

## 4. The full list

"S" = server sees it itself. "C" = the client tells the server, which checks it and logs it. Line numbers are today's `src`.

### Funnels (6 of 10)

| Funnel, steps | Fields on step 1 | Where, at which moment | How often |
|---|---|---|---|
| **Onboarding** | game version | | once in a life, each step |
| 1 Joined | | S `Track.lua`, PlayerAdded, before the city and the save load | |
| 2 Loaded | | C `client/Main.client.lua:1392`, the menu is on screen | |
| 3 Car picked | | S `server/Main.server.lua:985`, `ClaimStarter` said yes | |
| 4 On the road | | C `client/Main.client.lua:861`, loading screen gone, car in hand | |
| 5 Drove | | S `server/Goals.lua:267`, first 0.1 mile (from `Main.server.lua:1183`) | |
| 6 First job started | | S `server/Activities.lua:510` (parcel picked up), `server/Jobs.lua:496` (any other job taken) | |
| 7 First pay, 8 Second pay | | S `server/Goals.lua:267`: delivery, job, race or robbery. Two at least 3 s apart (a delivery reports twice) | |
| **Shop** | menu, level group, version | | a new try each opening |
| 1 Shop opened | | S `server/Offers.lua:131` | |
| 2 Prices seen | | C `client/MenuShop.lua:260`, page still open after 3 s with a price on it | |
| 3 Buy window opened | | S `server/Offers.lua:150` | |
| 4 Bought | | S pass: `Offers.lua:158`. Product: `server/Store.lua:211`, after the save | |
| **Offer** (Starter card, Double Pay link) | item, place, version | | a new try each time it is shown |
| 1 shown, 2 buy window, 3 bought | | S `Offers.lua:146`, `150`, `158` / `Store.lua:211` | |
| **ShortCash** | what, gap, version | | once per thing per visit, 15 at most |
| 1 Short of cash | | C the 7 refusals below | |
| 2 Offer shown, 3 buy window, 4 bought | | S, **wired 24 Dec evening:** `server/Offers.lua` (`Track.step(player, "ShortCash", slot, ...)`, `slot` = the wish the card was shown for); the card is `client/ShortCash.lua` | |
| **Crates** (cash crates) | version | S `server/Crates.lua:283` opened, `306` paid, `310` result seen, `355` collected at the airport | once in a life |
| **Levels** 1, 2, 3, 5, 8, 12, 20, 35, 50 | version | S `Main.server.lua:985` (1), `server/PlayerData.lua:897` | once in a life |

### Custom events (8 of 100)

| Event | Value | Fields | Where | How often |
|---|---|---|---|---|
| **ShortOfCash** | cash missing | what (Car, Part, Crate, House, NightMarket, Trailer), gap group, level group | C `client/DealerMenu.lua:1172` car, `1046` trailer; `Workshop.lua:711`, `986`; `CrateShopUI.lua:136`; `NightMarketUI.lua:149`; `HousingClient.lua:558` | once per thing per visit |
| **LoadTime** | seconds | "Start" or "First car" | with Onboarding 2 and 4 | 2 a visit |
| **OfferPrompted** | 1 | item, place, level group | S `Offers.lua:150`; wheel: `RewardsClient.lua:830` | each window |
| **OfferBought** | 1 | item, place (store, card, paylink, wheel, **roblox** = no window of ours), level group | S `Offers.lua:158`, `Store.lua:211` | each sale |
| **Tried** | 1 | activity (14: delivery, race, cut-up, robbery...), level group | S `Goals.lua:267` | once per activity per visit |
| **JobTaken** | 1 | job, level group | S `Jobs.lua:496` | each time |
| **GuideSkipped** | 1 | step, version | S `Guide.lua:69` | once in a life |
| **Visit** | minutes | last thing done, level group | S PlayerRemoving | once a visit |

**Why the refusals come from the client:** these screens refuse by themselves and never ask the server. The server checks the cash again before it counts.

**Visit is a risk.** A developer saw Roblox refuse events for a player who has just left; no staff answer found. If "Visit" is missing in View Events, ignore it: the dashboard has visit length anyway. Only the "last thing done" is lost.

### Money chart (1 currency, "Cash")

One line in `PlayerData.addCash` (`PlayerData.lua:867`) sees all 73 places where cash moves.
- **Name:** by itself, from the script that called. Named by hand only: driving, cut-ups, cars, houses, crates, the Starter Pack, garage space, daily gift, starting cash.
- **Batched:** driving pays up to twice a second. Track adds up each kind for 60 s and sends one event.
- **An undone purchase** (failed save) takes its own cash back out before anything is sent.
- **Not counted:** test cash from the console (`Main.server.lua:1228`).
- About 33 names of 100, 6 transaction types of 20. Field 1 = exact item, field 2 = level group.

### The limits

| | Roblox allows | We use |
|---|---|---|
| Requests, full server of 31, very busy | 740 a minute | 279 measured in the test. Track never sends more than 60 + 12 x players = 432, plus a start reserve of 30 |
| Alone on a server | 140 a minute | 72 at most, plus 30 |
| Funnels / event names / currencies | 10 / 100 / 10 | 6 / 8 / 1 |
| Field combinations | 8,000 | about 1,200 (cars, parts and houses x 4 level groups), GUESS |

Too much at once waits in a queue of 400. After that events are dropped and the server log says so once.

---

## 5. How to put it in, and the 10-minute check

1. `python build/swarm/money/apply_track.py src`: must say "0 not found".
2. The same with `--write`. Then `luau.py` on the changed files, then sync to Studio. `Track` is a **new** ModuleScript beside PlayerData.
3. Play in Studio. The Output prints every event as `[Track] name: Onboarding | 1 | Joined`; nothing is sent. Do: load, claim a car, drive, one delivery, open the shop, press BUY on a car that costs too much.
4. After publishing, do the same on a phone. Creator Hub > Analytics > Funnel, Economy, Custom > **View Events**. All of it should be there in minutes.
5. Look for "Visit" after leaving.

**After release:** never rename or reorder steps. Add new ones at the end only, or start the chart's dates on the day of the change. You may see a "Step 0" in the first-minutes chart: a known Roblox bug since 22 Feb 2026 ([post](https://devforum.roblox.com/t/4435411), no staff answer).

---

## 6. For the owner: 6 numbers, once a week

Creator Hub > your game > Analytics. Same day each week, last 7 days.

**First: how many new players?** With 100, a number can be 10 points off by pure luck. With 400, 5 points. Under 100, change nothing because of a number.

| # | Number | Where | Good | If it is low |
|---|---|---|---|---|
| 1 | **Loaded ÷ Joined** | Funnel > Onboarding | 85% or more (GUESS) | Loading is too long. Look at LoadTime, then phone against PC. Nothing else matters until this is fixed |
| 2 | **First pay ÷ Joined** | same | 40% or more (GUESS; one developer had 30%) | Find the biggest drop between two steps, fix only that. "On the road" low: the car loads slowly. "First job" low: the arrow is not clear |
| 3 | **Back next day (D1)** | Retention | 12% is fine, 18% is very good | Look at "Second pay". Low: after the first job they don't know what is next. Good, but D1 still low: no reason to return tomorrow (daily gift, next car) |
| 4 | **Buy window ÷ Shop opened** | Funnel > Shop | Not known. Weeks 1 and 2 are your start line | They looked and wanted nothing. Change the first card or its text, not the price |
| 5 | **Bought ÷ Buy window** | Funnel > Shop; per item: Custom > OfferPrompted and OfferBought | Not known. Under 1 in 4 is weak (GUESS) | They wanted it and stopped at the price, or had no Robux. Try a cheaper item next to it. Check it on a Myanmar phone |
| 6 | **Short of cash: what, and how much** | Custom > ShortOfCash, by field 1 and field 2 | There is no good or bad: it is a wish list | The top line says what to sell. Mostly Cars, "$10k-50k": the Starter Pack ($50,000) belongs in that message. Mostly "over $1M": prices are far away, look at the money chart |

**One rule: change one thing a week, and write down the day.** Two changes at once teach nothing.

**Once a month, the money chart (Economy).** Cash in and cash out should be near each other. If the average wallet keeps growing, there is nothing left worth buying: add things, don't cut pay.

**ShortCash steps 2 to 4 (wired since 24 Dec evening):** 2 = the "to go" card with something for Robux on it was shown, 3 = Roblox's buy window opened from it, 4 = bought, counted when the receipt is saved. Step 2 is always much lower than step 1, and that is meant: the first two tries show only the free way (START A JOB), and a player gets at most 3 Robux cards a visit. So read 3 ÷ 2 (did the offer fit?) and 4 ÷ 3 (did they pay?), not 2 ÷ 1.

**Don't worry about:** a bad single day; charts empty on the first day (24 hours' delay).

---

## 7. What this means for us

*Since then (24 Dec evening): Track is in, cash packs of 49 to 1,699 exist, and the "to go" card offers the smallest one that covers the gap (points 1 and 2 are done).*

1. **Put Track in before 31 Dec.** Without it week 1 teaches nothing about why people leave or what they want.
2. **Don't guess cash prices or pack sizes yet.** ShortOfCash gives the real gaps after 1 week. Until then the only fitting offer is the Starter Pack at the dealer (`code_map.md`, offer 1). Count it with ShortCash steps 2 to 4.
3. **Compare offers by place.** Field 2 tells store, card, paylink, wheel and Roblox's own Shop apart. Under 1 sale per 100 cards shown after 300 cards: take the card away (GUESS for the limit).
4. **No price experiments at the start.** Roblox asks for about 1,000 daily players. Before that, change by hand and compare weeks with the version field.
5. **Loading comes first.** Every other number is a share of the people who got past it, and Discovery punishes leaving in the first 60 s.
6. **Nothing here watches a child more than Roblox does.** No names, no chat, no ages: only game actions, inside Roblox's own dashboard.

## 8. Gaps
- Healthy shop rates for Roblox: not found. Healthy first-minutes rates: only single developers.
- Whether events sent while a player leaves are counted: no official answer.
- `debug.info(2, "s")` gives the caller's script path in Roblox. Not run here; if it fails, the Studio print shows "Other" as the name.
- Jewellery, plates, looks, suites and penthouses are not in ShortOfCash yet: their buttons are only grey, so there is no press to count.
- Two tools that load the server files alone (`store_test.luau`, `chauffeur_refund_test.luau`) need lune, which is not on this PC. Store works without the new part, so I expect no change there.
