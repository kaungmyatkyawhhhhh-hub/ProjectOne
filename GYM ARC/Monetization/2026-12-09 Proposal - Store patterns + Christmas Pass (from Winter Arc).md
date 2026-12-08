# Proposal: Winter Arc's Store patterns that fit GYM ARC + a Christmas season pass (9 Dec 2026, payer-conversion)
Proposal only, nothing built. Source: [[2026-12-09 Competitor - Winter Arc (Hypertrophy Studios)]] (Their Store, Winter Arc Pass). Sim: `Calc/revenue/store_patterns_sim.py` / `.txt`. The base is the v2929 levers plus the lift boost (15 R$). Each pattern was added alone. Totals are noisy (about ±20% today); read the order, not the R$.

## The 4 patterns that fit (ranked)
| # | Pattern | Our honest version | Price | Sim, today / ad peak |
|---|---|---|---|---|
| 1 | Season pass | **Christmas Pass** (below) | Premium **399** (Holiday Pass folded in) or 299; +1 level 49, +5 levels 199 | 399: +30% / +17%; 299: +17% / +9%; 199: +14% / +6% |
| 2 | Cosmetic plate skins everyone sees on your bar | Robux plate skins on our plate system: Candy Cane, Frost, Gold Chrome. Look only, seen by the whole gym. They sit below the lift-FX sets (149-999) as the cheap cosmetic. | **99** (149 for the rarest) | 99: +12% / +5%; 149: +14% / +6% |
| 3 | Cheap timed boost at the moment of lifting | The **lift boost** (in progress): 2X EXP 15 min above PUMP | **15** | built in now |
| 4 | "Every pass" bundle as the anchor | **ALL PASSES**: every pass in one, priced at what you're MISSING (the price drops by what you own; never pay twice). Shown first in PASSES. | **999** (sum ~1,260) | +6% / +5%, almost all from the anchor effect (single passes look cheaper). Few buy it: most payers buy PUMPED 39 first. |

**Dropped:**
- **More 2-9 R$ consumables** (e.g. a 5-9 R$ FULL PUMP): +0%. They share the same few micro-buyers as the lift boost.
- **Their Starter Pack 79:** we already have a Starter Pack.
- **Cash packs:** we have coin packs.

## Christmas Pass (our version of a season pass)
### Points: only from playing (rolling quests from our systems)
- **4 quest slots, always full.** A finished quest is replaced at once. One free SWAP every 10 min (never paid).
- **The quests** (our machines, muscles, plates, LIFT-OFF, Christmas):

| Tier | Points | Examples |
|---|---|---|
| Easy | +5 | 30 reps on any machine; PUMP x2 once; train 5 min |
| Medium | +12 | 100 reps on LEGS (a muscle group); load your BEST weight 3 times; earn 50 candy canes |
| Hard | +25 | train 4 muscle groups; enter a LIFT-OFF; reach a new plate on any machine |
| Extreme | +50 | win a LIFT-OFF; 500 reps; finish all 3 daily quests |

- **One DAILY CHALLENGE at x2 points:** open today's Advent present + 15 min of training = +50.
- **Christmas tie-in:**
  - canes from reps also give pass points (1 point per 10 canes);
  - the Saturday Drop and the community goal give a one-time +50;
  - the pass ends with the event (6 Jan).

### Levels and pace
- **Pace** (our numbers: about 9 min per active day; few kids stay a week):
  - **40 levels.** Level 2 = 15 points, rising to about 70 points per level by level 30 (about 2,200 points in all).
  - **Points per minute:** about 2 from quests, plus the daily challenge (~50 a day).
- **What each kind of player reaches by 6 Jan** (about 28 days left):

| Player | Play | Level reached |
|---|---|---|
| Daily | ~20 min/day | about 40 (the whole free row) |
| Regular | ~15 min every other day | about 20 |
| Casual | a few short visits | about 6-8 |

- **Tuning rule:** a daily player must finish the FREE row without paying. If the live data says they can't, lower the level costs. Never sell the fix.

### Rows
- **FREE row (worth having by itself):**
  - coins;
  - Gains and Stamina Supplements;
  - candy canes;
  - DNA Tokens;
  - Shakes;
  - an earned Christmas skin at level 20;
  - a free capstone at level 40.
- **PREMIUM row:**
  - double the coins and canes;
  - Titan Serum and Monster Mix;
  - 2 Robux-only plate skins (Candy Cane, Aurora);
  - an aura at level 30;
  - the premium capstone at level 40.
  - It includes the current **Holiday Pass** (x2 canes): Holiday Pass owners get Premium automatically.
- **No titles** (owner removed titles on 7 Dec). No random crates without odds; better, no crates at all, so every reward is shown.

### Capstones (permanent) against the EXP curve
- **Free level 40:** "Frost Grip", **+10% EXP forever**.
- **Premium level 40:** "Christmas Crown", **+20% EXP forever** + the crown look.
- **Curve check** (reference pace 1k at 2 min, 10k at 10 min, 250k at 1 h):
  - **+20%:** 250k at about 50 min.
  - **Both (+30%, they add):** about 46 min.
  - Smaller than one 2X EXP pass (+100%: about 30 min) and in line with PUMPED (+15% for 39).
  - **No cap is needed:** the boosts add, and there is no gains cap since 29 Oct. The curve stays in the range the passes already make.
- **Honest limit:** level skips can buy the premium capstone. That's fine if the card says so ("skip levels: 49"). The capstone is the chase, so don't price skips to make that the main way.

### Robux and honesty
- **What's for sale:**
  - Premium (399 with the Holiday Pass folded in; price-test 299);
  - +1 level for 49;
  - +5 levels for 199.
- **Not for sale:**
  - no "restart season";
  - no paid swaps or quests;
  - points never for Robux.
- **The countdown** is the event's real end (6 Jan). No fake timers. The free row is shown in full, next to premium.
- **Sim:** with skips 299 = +17%, no skips 299 = +28% today (noise). Skips aren't the money; Premium is.

## Order if the owner says yes
1. **Plate skins:** small; uses existing plates and the skin pattern.
2. **Christmas Pass:** biggest upside, but only ~4 weeks of the event left. Worth it only if it ships this week.
3. **ALL PASSES anchor card:** Store only.
