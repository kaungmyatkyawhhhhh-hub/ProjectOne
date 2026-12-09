---
tags: [gymarc, design, legend]
updated: 2026-12-10
---
# Endless LEGEND stars: the requirements (design only)

Owner picked an endless star ladder from training, with no resets: "it must not be ez. what is the requirements?"
**The problem today:** a new Legend tops out at ★11 (★1, plus 8 plate tiers, plus Alters 20 and 25), while the board's top players have 100+ stars from the old resets. Nobody can catch them, so the board is frozen.
**Status:** design only, nothing built. Live config read on 10 Dec (read-only): `Config/HallOfFame` (Legend Perks, PerksV1).
**Sim:** [[Calc/endless_stars_sim.py]], results in `Calc/endless_stars_sim_results.txt`. It is built on the calibrated [[2026-12-09 Number curve - start slow, speed up|number curve]] and the 9 Dec plate ladder.

## 1. What drives it: STAR POINTS
- **Star points** are the EXP your reps earn on machines after you become a Legend.
  - They are counted **without your star bonus**.
  - They are shown in the small unit (`Muscles.Small`), the same number players already see on their reps.
- **Each star needs six equal parts**, one per group (Chest, Back, Arms, Shoulders, Core, Legs).
  - A group's part only fills from reps on that group's muscles.
  - Extra points in a full part don't carry over to the other groups.
- **Auto Rep reps count half.**

**Why this one:**
- **Not lifetime EXP.** Lifetime EXP can be farmed on one cheap machine, and it snowballs. The star bonus raises EXP, more EXP gives more stars, and more stars give more bonus.
- **Not the sum of levels past 880.** Alters 16-25 keep only 25% of each muscle's EXP, so a level sum would drop at every Alter. It would also slow to a crawl because the level curve is squared.
- **Star points avoid all of that:**
  - They only grow.
  - They need every group, so one cheap machine can't do it.
  - They can't snowball, because the star bonus is left out.
  - They aren't idle-able at full speed, because Auto Rep counts half.
  - Passes and boosts still count. They are existing items, not a skip; no Robux buys a star directly.

## 2. The curve
**Rule:** star N needs `100,000 × N^1.05` star points, split into 6 parts of N^1.05 × 16,700 each.

Each star needs a bit more than the one before it, so it grows almost in a straight line. A geometric x1.10-1.15 per star was tested and rejected: it made ★101 take thousands of hours.

**Pace assumptions:**
- Alter-15 pace is about 600K star points per hour for a free strong player, across all 18 muscles.
- A top player plays at about x2.8: 2x EXP pass × Pumped +15% × boosts part of the time.
- A free player plays 1.5 h a day; a top player plays 4 h a day.

| star | points for this star | total from ★11 | free: hours this star | free: total hours / days | top: hours this star | top: total days |
|---|---|---|---|---|---|---|
| 12 | 1.4M | 1.4M | 2.3 | 2 h / 2 d | 0.8 | 0.5 |
| 15 | 1.7M | 6.2M | 2.9 | 10 h / 7 d | 1.1 | 1 |
| **20** | 2.4M | 16.8M | 3.9 | **28 h / 19 d** | 1.4 | 3 |
| 30 | 3.6M | 47M | 6.0 | 79 h / 53 d | 2.2 | 7 |
| 50 | 6.2M | 146M | 10.3 | 245 h / 5.4 months | 3.7 | 22 |
| 75 | 9.5M | 343M | 15.8 | 574 h / 13 months | 5.7 | 52 |
| **100 → 101** | 12.9M | 636M | 21.6 | 1,064 h | **7.8 h of play** | 96 |
| **150** | 19.6M | 1.4B | 32.8 | 2,401 h | 11.9 | **217 d (~7 months)** |

How this matches the targets:
- **★20** takes about 3 weeks of daily play for a free player.
- **A ★100+ top player** gets a new star every ~8 h of play: about 2 days at 4 h a day, or one long weekend day.
- **★150** is a long-term goal: about 7 months for a top player, and years for a free one.

## 3. Plate tiers and Alter 20/25 stars: keep them as bonus stars on top
- Each of these stars is something you **see**: a new plate on the bar, or a new Alter body. A new plate print in each weekly update adds one more, and that is the visible content road.
- Folding them into points would hide that road.
- They count toward your star total, so they also move you up the ladder: after a plate star, your next training star asks a bit more. It's one count and one rule.

## 4. Old 100+ star saves
- **They keep every star and their old, bigger EXP bonus** as a floor (live rule, `fame.expFloor`).
- **Their next star is priced from their count.** A ★100 save needs `need(101)` = 12.9M points, starting from an empty bar.
  - They don't get free stars and don't wait months: about 8 h of play with passes, or about 22 h free.
- **Their old floor bonus (up to about x18) does not speed up stars**, because points leave the star bonus out. So the old saves aren't handed a runaway, and new players aren't locked out.
- **The board unfreezes.** Leaders gain a star every couple of days, and newer players climb fast at the low end, about 1 star per session through ★15.

## 5. Star EXP bonus: soften it past ★20
- **Now:** +0.10 a star, which is x12 at ★100 and x16.9 at ★150.
- **Proposal:** keep +0.10 a star up to ★20 (x3.9), then +0.05 a star: x5.4 at ★50, x7.9 at ★100, x10.4 at ★150. Old saves keep `max(new, old floor)`, so nobody loses bonus they already have.
- **This can't break the curve**, because star points don't include the star bonus. The bonus only speeds the body, Alters 16-25 and coins.
- The softer slope stops a ★150 player's reps from making every other number in the game meaningless.

## 6. What the player sees
- **Star Track header:** "★23 → ★24", a kit progress bar with %, and under it six small group marks in the kit style (no pills). Each mark lights when its group's part is full.
- **One line:** "Train EVERY muscle group to earn stars. Stars never reset."
- **On a full part:** a short gold flash on that group's mark. **On a new star:** the existing star cutscene and title (★20 IMMORTAL), and the board updates.
- **Optional, data first:** a "stars this week" tab on the star board, so new players can top something.

## Build sketch (for later, needs a go)
- **Save:** add `fame.starPoints = { chest = n, ... }`. No field is removed.
- **Earning points:** the rep handler adds `raw small EXP / (1 + star bonus)` (Auto Rep × 0.5) to that machine's group.
- **Granting stars:** `HallOfFame.NeedFor(n)` = 100,000 × n^1.05. When all six parts reach `NeedFor(stars + 1) / 6`, the player gets +1 star and the parts reset to 0.
- **Bonus:** `Perks` = +0.10 a star up to 20, then +0.05.
- **Measure:** the events `StarEarned{source=train|plate|alter}` and star-board movement week on week.
