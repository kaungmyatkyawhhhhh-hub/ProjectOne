---
tags: [gymarc, design, legend]
updated: 2026-12-10
---
# Endless LEGEND stars: the requirements (design only)

Owner picked an endless star ladder from training, with no resets: "it must not be ez. what is the requirements?"
**The problem today:** a new Legend tops out at ★11 (★1, plus 8 plate tiers, plus Alters 20 and 25), while the board's top players have 100+ stars from the old resets. Nobody can catch them, so the board is frozen.
**Status:** BUILT 10 Dec, saved v3532 (not published, compile-checked, not Play-tested by owner rule). Same-day changes: v2 made the time per star flat; then the owner pointed out the old resets gave a top player a star every ~4.5 min, so the founder set it to **~10 min of free play a star (~5 min with 2x EXP)** and the star bonus to +1% a star past ★20. The 2.5 h tables below are the earlier versions, kept for the record.

## As built (v3532)
- **Cost:** a star needs `HallOfFame.StarPointsBase` 80,000 × Pace. Pace = best lifted step's pay × Alter bonus ÷ (1 + average level / 50), divided by 46.2 (a fresh Legend), never below 1. You can tune the base live in Creator Hub Configs as `Stars_PointsBase`.
- **How long a star takes, at any star count (sim v3):** free 10 min, 2x pass 5 min, top (2x + Pumped + boosts) 3.6 min.
- **Points:** a rep's raw EXP ÷ (1 + star bonus) ÷ RepUnitXp, ×0.5 for Auto Rep. They split into six group parts, and each part stops at cost ÷ 6. When all six are full, `fame.trainStars` goes up by 1, the parts reset, and the next star's cost is read once.
- **Stars:** `HallOfFame.TargetStars` = base + plate/Alter stars + trainStars. The existing Hall of Fame check raises the count and shows the reward card.
- **Bonus:** +10% a star up to ★20 (×3.9), then +1% a star: ★50 ×4.2, ★100 ×4.7, ★200 ×5.7. Old saves keep their bigger floor.
- **Logging:** the `StarTrainMinutes` event records wall-clock minutes per training star.
- **Star Track:** the right column (now 240 px) shows "★23 → ★24", a kit bar with %, six group words in plain outlined text that turn gold when full, and "Train EVERY muscle group to earn stars. Stars never reset."
- **Code:** Config/HallOfFame (StarPace, StarCost, TrainProgress, TrainGroups, Perks), PlayerData.AddStarPoints, MachineService (rep hook; Lift's 3rd argument is the auto flag), MachineClient (sends the AutoLiftOn flag), StarTrackClient. Live config read on 10 Dec (read-only): `Config/HallOfFame` (Legend Perks, PerksV1).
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

## 2. The cost: flat TIME per star (v2, owner: "if the 100 star player gets 1 star slower than the 1 star player, they will lose motivation")
**Rule:** every star costs about **2.5 h of normal free play**, at any star count. The points needed grow only as fast as your own earning power grows.

- **Cost of your next star:** `1.5M × your Pace`.
  - **Pace** is your earning power read from your save: your best liftable plate step's gains × your Alter bonus ÷ (1 + your average muscle level / 50).
  - Pace is measured against a fresh Legend (Alter 15, level 880, all plates). It never goes below 1.
- **Not counted in Pace:** the star bonus (points already leave it out) and passes or boosts. Paying players simply finish faster.
- **Why Pace comes from your save, not a measured rolling average:** a measured average could be farmed by playing slowly to make the next star cheap. Pace from your save only goes up as you get stronger, and lifting it takes real progress.

**Is a flat cost enough? Checked with the sim (raw pace compared with a fresh Legend):**

| state | pace |
|---|---|
| Alter 15, level 880 (entry) | ×1.00 |
| Alter 18, level 1,000 | ×1.01 |
| Alter 20, level 1,200 | ×0.92 |
| Alter 25, level 1,631 | ×0.94 |
| level 2,500 | ×1.30 |
| level 5,000 | ×2.37 |
| level 13,111 | ×5.64 |

Pace stays flat through Alter 25, then rises as the high plate steps open. With a flat cost, late stars would come up to 5× faster. That's why the cost follows Pace, with a floor of 1 for the dip at Alter 20-25.

**Table.** Hours are flat by design. The states for each star count are estimates for a free player.

| star | likely state | requirement | free (1.5 h/day) | 2x pass | top (2x + Pumped + boosts) |
|---|---|---|---|---|---|
| 12 | Alter 15, level 880 | 1.5M | 2.5 h | 1.25 h | 0.9 h |
| 20 | Alters 15-20 | 1.5M (Pace floor) | 2.5 h (22 h total, ~2 weeks) | 1.25 h | 0.9 h |
| 50 | Alter 25, level ~1,600-2,500 | 1.5-1.9M | 2.5 h (~98 h total) | 1.25 h | 0.9 h |
| 101 | level ~5,000 | ~3.5M | 2.5 h | 1.25 h | 0.9 h |
| 150 | level ~8,000+ | ~5-6M | 2.5 h (~348 h total from ★11) | 1.25 h | 0.9 h |

- **"Not easy":** every star is a real 2.5 h session of training all six groups. ★20 takes a free player about 2 weeks of daily play, and ★150 is about 8 months free, or about a month for a top player.
- **The board then ranks who trains the most.**
- **Guard:** log hours played per star (`StarEarned`). If the median drifts outside 2-3 h, tune the 1.5M base live (LiveConfig `Stars_PointsBase`).

## 3. Plate tiers and Alter 20/25 stars: keep them as bonus stars on top
- Each of these stars is something you **see**: a new plate on the bar, or a new Alter body. A new plate print in each weekly update adds one more, and that is the visible content road.
- Folding them into points would hide that road.
- They count toward your star total. They don't change the training star's cost, which depends only on Pace.

## 4. Old 100+ star saves
- **They keep every star and their old, bigger EXP bonus floor.**
- **Their next star costs the same as anyone else's in time:** `1.5M × their Pace`, starting from an empty bar.
- Their ×18 floor doesn't speed up stars, because points leave the star bonus out. So: no free stars, no months of waiting, and about 2.5 h per star, the same as a ★12 player.
- **The board unfreezes.** Everyone gains stars at the same rate per hour trained, so hours trained decide who climbs.

## 5. Star EXP bonus
- **It can't snowball stars:** points leave it out and the cost doesn't depend on it.
- **Softer slope past ★20 is still recommended:** +0.10 a star up to ★20 (×3.9), then +0.05 a star (×7.9 at ★100, ×10.4 at ★150). This keeps a ★150 player's body and Alters from outrunning everything else.
- **Old saves keep `max(new, old floor)`**, so nobody loses bonus they already have.

## 6. What the player sees
- **Star Track header:** "★23 → ★24", a kit progress bar with %, and under it six small group marks in the kit style (no pills). Each mark lights when its group's part is full.
- **One line:** "Train EVERY muscle group to earn stars. Stars never reset."
- **On a full part:** a short gold flash on that group's mark. **On a new star:** the existing star cutscene and title (★20 IMMORTAL), and the board updates.
- **Optional, data first:** a "stars this week" tab on the star board, so new players can top something.

## Build sketch (for later, needs a go)
- **Save:** add `fame.starPoints = { chest = n, ... }`. No field is removed.
- **Earning points:** the rep handler adds `raw small EXP / (1 + star bonus)` (Auto Rep × 0.5) to that machine's group.
- **Granting stars:** `HallOfFame.StarCost(data)` = 1.5M × max(1, Pace(data)). When all six parts reach `StarCost / 6`, the player gets +1 star and the parts reset to 0. The cost is read when the star starts, so it doesn't move under the bar.
- **Bonus:** `Perks` = +0.10 a star up to 20, then +0.05.
- **Measure:** the events `StarEarned{source=train|plate|alter}` and star-board movement week on week.
