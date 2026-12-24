# What an hour of play is worth, and what cash packs, bundles and boosts should hold

24 Dec 2026. Numbers come from our own files through `build/swarm/money/cash_value.py` (run it again from `Games/CityLegends` after any price change).

**How sure**
- **code** = read in our files. **sum** = worked out from the code. **sim** = my 30-day simulation. **estimate** = my guess about how kids play.
- Nothing here was played or tested live. The biggest guess is how busy a player is: I took 70% of an hour earning for a new player, 80% middle, 85% late. If they are 30% less busy, income drops 30% and the Premium crate takes 15 hours instead of 12.

**First, the owner's own rule.** `Config.lua:71` says "no cash for Robux, so the two cash packs are gone" (owner, 18 Nov). Cash packs only happen if the owner changes that. The passes, bundle and boost below need no change to it.

---

## Facts

### From our own game

| Fact | Number | How sure |
|---|---|---|
| Cars really on sale | 59 (20 at the dealer, 39 only from crates). `code_map.md` counts 78 dealer cars because it counts old rows that are no longer sold | code |
| Dearest dealer car | $1,900,000 (class S1) | code |
| Classes S2, R and X | Only from crates. Cash can't buy one directly | code |
| All 20 dealer cars together | $11,820,000 | code |
| 2x Cash and Double Pay together | x4 on jobs today | code |
| 2x Cash and Double Pay on races, duels, robberies | No effect | code |
| VIP's cash part | +10% on cut-ups only | code |
| Bail | 10% of ALL the cash you hold, or wait 60 s | code |
| Hotel suites | $2M to $25M, pay $18,000 to $270,000 an hour just for being in the game | code |
| Selling a crate car, or getting a double | 30% of its value back | code |
| Skyfreight crate | R$ 399, built, switched off | code |

### From the web

| Fact | Number | Source and date | How sure |
|---|---|---|---|
| Cash bought with Robux makes cash crates a "paid random item" | "This includes random items purchased with paid in-game currency." | [Roblox docs](https://create.roblox.com/docs/en-us/production/monetization/paid-random-items), 18 Dec 2026 (date from `platform.md`) | official |
| Driving Empire cash packs | $10,000 = R$ 50, $50,000 = 200, $100,000 = 350, $250,000 = 800, $1,000,000 = 2,450. The biggest gives about 104% more per Robux than the R$ 50 one | [wiki](https://drivingempire.fandom.com/wiki/Currencies), about Nov 2026 | medium: read in a search summary. The page itself refused our reader |
| Jailbreak cash packs | 10,000 = R$ 125, 100,000 = 1,250, 1,000,000 = 11,000. Biggest gives about 14% more | [wiki](https://jailbreak.fandom.com/wiki/Cash), about Nov 2026 | medium: same reason |
| Robux people can buy at once | 400 / 800 / 1,700 / 4,500 / 10,000 | [rowatcher.com](https://rowatcher.com), 14 May 2026, through our Playbook | medium |
| What an hour earns in those two games | | | Not found |

So packs at 399, 799, 1,699 and 4,499 fit what players have in their wallet.

---

## What this means for us

### 1. Cash per hour

**One activity for a whole hour, no passes** (sum; robbery uses my guess of 5 tries an hour)

| Activity | New | Middle | Late |
|---|---|---|---|
| Delivery (best job) | $37-48k | $61-77k | $99k |
| Taxi, police | $35-46k | $57-73k | $93k |
| Bank and ATM robbery | $25k | $42k | $56k |
| Races | $12k | $56k | $85k |
| Cut-ups and driving | $7k | $15k | $31k |
| Tea shop (away from keyboard) | $12k | $20k | $20k |

**A normal mixed hour** (jobs, races, robbery, cut-ups and time spent looking round)

| Player | Free | 2x Cash | Double Pay | VIP | Both passes today (x4) | Both if they add (x3) |
|---|---|---|---|---|---|---|
| New (under 3 h played) | **$23,000** | $44,000 | $43,000 | +$100 | $83,000 | $63,000 |
| Middle (3 to 30 h) | **$46,000** | $78,000 | $75,000 | +$180 | $137,000 | $107,000 |
| Late (over 30 h) | **$66,000** | $105,000 | $102,000 | +$260 | $178,000 | $142,000 |

- Jobs give more than half of all cash at every stage.
- Gifts, goals and level-ups add about $29,000 a day on top.

**Hours to the main goals**, from a new save, 1.5 hours a day, saving everything (sim)

| Goal | Free | 2x Cash | Both, x4 |
|---|---|---|---|
| Cheapest house, $150,000 | 3 h | 2 h | 1 h |
| First better car, $320,000 | 6 h | 4 h | 3 h |
| Premium crate, $750,000 | 12 h | 9 h | 6 h |
| First sports car, $940,000 | 14 h | 10 h | 7 h |
| Class S1 car, $1,700,000 | 25 h | 17 h | 11 h |
| Class S2 or better (crates, on average) | 54 h | 38 h | 24 h |
| Class R or X (crates, on average) | 121 h | 83 h | 53 h |
| A Hypercar (crates, on average) | 163 h | 111 h | 70 h |
| A class X car (crates, on average) | 274 h | 186 h | 117 h |

### 2. The cash pack ladder (only if the owner allows packs)

| Pack | Cash | More per Robux than the R$ 49 pack (label to print) | Saves a new / middle / late player |
|---|---|---|---|
| R$ 49 | $40,000 | - | 1.7 h / 0.9 h / 0.6 h |
| R$ 149 | $130,000 | 6% more | 5.6 h / 2.9 h / 2.0 h |
| R$ 399 | $375,000 | 15% more | 16 h / 8 h / 6 h |
| R$ 799 | $800,000 | 22% more | 34 h / 18 h / 12 h |
| R$ 1,699 | $1,800,000 | 29% more | 77 h / 40 h / 27 h |
| R$ 4,499 (**not at launch**) | $5,000,000 | 36% more | 214 h / 110 h / 76 h |

- **Percentages are rounded down**, so they are always true. No "best value" badge without the number.
- **No pack buys a top car.** The R$ 1,699 pack stops just under the dearest dealer car. S2, R and X stay in crates.
- **Start low.** A pack can be made bigger later. Making it smaller feels like a trick.
- **Leave out R$ 25.** Fair cash for it is about $20,000, under an hour of play even for a new player. A boost is a better R$ 25.
- **Fix one mismatch:** the Starter Pack bought twice, or Garage Space with no house, pays $50,000 for R$ 49. Both should pay the R$ 49 pack's $40,000.

**Should packs grow with level? No.**
- Our prices never change with level, and a late player earns only about 3 times a new one.
- In the sim, packs growing up to double took the sports car from day 15 to day 12 and made crates cheaper in Robux for older players.
- It also tells a child "wait, it gets better", which is pressure.
- Honest alternative: on "not enough cash", show the smallest pack that covers the gap **and** the play time that also covers it, for example "or about 40 minutes of deliveries".

**Crate maths**

| For R$ 1,000 | Crates | Value of the cars | Hypercars, on average |
|---|---|---|---|
| Skyfreight | 2.5 | $7.4M | 0.080 |
| Premium through the R$ 799 pack | 1.3 | $2.5M | 0.070 |
| Premium through the R$ 1,699 pack | 1.4 | $2.7M | 0.074 |

- One Premium crate costs about **R$ 710-800** through packs. Skyfreight costs R$ 399 and its cars are worth more, so per Robux Skyfreight gives about **3 times** the car value.
- For a Hypercar they are nearly equal: about R$ 12,600 by Skyfreight, R$ 12,400 to 14,000 by packs. That is a lot of money for a child. Neither should be advertised as "the way to a Hypercar".
- **Skyfreight is a hidden cash pack.** Selling its cars at 30% gives about $885,000 for R$ 399, more than twice our R$ 399 pack. Before it is ever switched on: its cars can't be sold, and a double becomes a car you don't own.
- **Cash crates count as paid random items once cash is sold.** The Starter Pack's $50,000 already does this. The country block is built. Odds and the guaranteed-prize counter must show before paying.
- **Basic crate problem:** 70 of 100 give the AE86, which many players already have. They then get $33,000 back for $90,000. With paid cash that feels like cheating a child. Idea: $150,000, 85% Uncommon and 15% Rare. The average car is then worth about $297,000 (198% of the price, against 187% now).

### 3. Starter, mid offer, big bundle

| Offer | Price | Holds | Real worth |
|---|---|---|---|
| **Starter** (keep) | R$ 49, once | $50,000 + 1 of 3 starter cars | R$ 196-318 at the R$ 49 pack's rate. Very good already: don't make it bigger |
| **Second car** (new) | R$ 249, once, shown after about 3 hours of play | $100,000 + 1 of 3 class B dealer cars (CT9A, Supra MK4 or GC8, $320,000-350,000) | $420,000-450,000, about 1.8 times the cash the R$ 399 pack's rate gives. Saves a middle player about 9 to 10 hours |
| **All passes** (new) | R$ 999 | 2x Cash + Double Pay + VIP for good | 1,397 one by one today, so an honest "28% less". If VIP drops to 249, it is "19% less" |

- The "less" text must follow the live prices. Hide the bundle from anyone who already owns one of the three.
- No S1 or faster car in any offer. That would be paid speed.
- Races should be grouped by class before the Second car goes on sale.

### 4. Boosts

| | New | Middle | Late |
|---|---|---|---|
| 30 minutes of 2x cash adds | $10,000 | $16,000 | $20,000 |
| Worth at the R$ 49 pack's rate | R$ 13 | R$ 20 | R$ 24 |

- **Sell 1 hour for R$ 25**, not 30 minutes. At 1 hour even a new player gets fair value (+$21,000).
- **The pass stays better:** 20 boosts cost the same as the pass and give 20 hours. The pass is for good.
- Rules: the clock runs only while in the game; hidden from 2x Cash owners; adds to Double Pay (x3, never x4); no effect on races, duels or robberies; the first one is earned free.
- **Don't sell:** airport pick-up skip, job rank boost, repairs. They save minutes (the top job rank takes about 3 hours).
- **Spin at R$ 25 is poor value.** One spin is worth about $3,100, or R$ 4 of cash. Sell 5 spins for R$ 25, or drop it.

### 5. After 30 days (sim, 1.5 hours a day, middle of 400 runs)

| Idea | Cash earned + bought | Cars | First sports car | Has a Hypercar | Verdict |
|---|---|---|---|---|---|
| Free | $3.3M | 5 | day 21 | 0% | Free play stays worth it |
| 2x Cash | $5.0M | 6 | day 15 | 0% | Good |
| Both passes, x4 | $8.2M | 9 | day 10 | 1% | Strong |
| Both passes, x3 | $6.6M | 7 | day 11 | 0% | Good |
| 30 boosts of 30 min | $3.9M | 6 | day 18 | 0% | Safe |
| One R$ 399 pack | $3.7M | 6 | day 18 | 0% | Safe |
| R$ 399 pack every week | $4.8M | 6 | day 15 | 0% | Safe |
| One R$ 1,699 pack | $5.1M | 6 | day 5 | 0% | OK, the upper limit |
| One R$ 4,499 pack | $8.3M | 9 | day 3 | 1% | Skips the first month |
| R$ 4,499 pack every week | $23.3M | 24 | day 3 | 100% | **Hurts** |
| Skyfreight, 1 a week | $3.3M | 9 | day 21 | 12% | S2 or better by day 8, free player: none in 30 days. **Hurts** |
| Skyfreight, 4 a week | $3.3M | 19 | day 15 | 39% | **Hurts** |

If 3.5% of players buy packs (my guess), packs are about 2% of all cash in the game. So packs don't flood the city. The harm is to the single buyer, who runs out of things to want.

**Fix before any pack is sold**
1. **Bail:** cap it at $5,000. Today a child who just bought $1,800,000 can lose $180,000 with one tap.
2. **Hotel suites:** a $25M suite pays $270,000 an hour for ever, 4 times what a late player earns by playing. Big packs would buy that. Cut suite pay to about a third, or pay for 1 hour a day.
3. **Friends repeating duels:** about $125,000-155,000 an hour each by my and `code_map.md`'s sums. Full pay only for the first 3 per pair an hour.
4. **Basic crate** as above.

**Would hurt the game:** the R$ 4,499 pack at launch, Skyfreight as it is now, packs that grow with level, any S2 / R / X car sold directly, a paid Night Market refresh.

### 6. Are today's prices right?

| Item | Now | Right? | Do |
|---|---|---|---|
| 2x Cash | 499 | **Yes.** Adds $21,000-40,000 an hour and beats R$ 499 of packs after 12 to 23 hours | Keep |
| Double Pay | 499 | **Yes, just.** Gives 93% of what 2x Cash gives, and alone it doubles the tea shop | Keep. Say clearly how it differs: "jobs only, also while away" |
| Both together | x4 | Too strong beside everything else | Make them add up to x3 and write "both = 3x job pay". Only now, before anybody owns them. Never after release |
| VIP | 399 | **No.** Its cash is worth $100-260 an hour, almost nothing | R$ 249 and +10% on all driving, cut-up and job cash (about +$170,000 in 30 days, worth R$ 181), plus the tag, the bays and good looks |
| Starter Pack | 49 | **Yes** | Keep |
| Garage Space | 49 | **Yes.** The first space costs $50,000 in cash | Keep |
| Spin | 25 | **No** | 5 for R$ 25, or drop |
| Skyfreight | 399, off | **No** | Stay off at launch |

### For the owner to decide
1. Cash packs: yes or no (this changes the 18 Nov rule). If yes, start with the five up to R$ 1,699, after the four fixes.
2. x4 or x3 for both passes. It can only be changed before release.
