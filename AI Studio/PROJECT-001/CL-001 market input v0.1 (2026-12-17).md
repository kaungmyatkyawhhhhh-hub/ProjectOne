# PROJECT-001: CL-001 market input v0.1 (17 Dec 2026)

This is a **first pass for CL-002 to coordinate**. It is not a ranking and not a recommendation to select anything; CL-001 may only research and recommend.

## Data used
- The CL-001 dataset from 16 Dec: 254 games with 254 unique universe IDs, 238 of them with RoWatcher history.
- Roblox API fields are grade A. RoWatcher `rw_*` fields are grade C: third-party, with a partly public method.
- **Limits:**
  - The games were found by search and sort lists, not drawn at random, so genre totals are biased.
  - There is one API snapshot (16 Dec 12:34Z).
  - CCU says nothing about revenue or profit (rule 8).
  - A pass being on sale doesn't mean anyone buys it (rule 7).
  - Developer products, revenue, retention and conversion are **unknown** for every game.

## Opportunity spaces the data supports (unranked)
"New-entrant reach" = games created from Oct 2026 onward that reached ≥ 10K 30-day average CCU (RoWatcher, grade C).

| Space | Evidence | New-entrant reach | Saturation signal | Main risk |
|---|---|---|---|---|
| **A. "N days / N miles" survival** (99 Nights format) | 99 Nights 174K (7d/30d 1.08); 100 Miles Down the River 36K (created 12 Oct 2026, like% 95); 100 Days at Sea 18K; 13 Days to Escape 17K | 2 of 2 recent | Low to medium: 4 games found | Trend after launch: 100 Miles is at 0.69, so it is fading. The leader's pass monetization is thin (1 pass) |
| **B. Co-op escape / anomaly horror** | 6 games created Oct–Nov 2026 at 12K–18K (Night with Opah, Find the Anomaly, Don't Trust Your Friends, Dont Slip at 1.33, Don't Brake, running monkeys at 1.38) | 6 of 9 recent | Medium: many small hits, no breakout | Short lifespans are likely. Dataset shows no game past ~18K |
| **C. Crash physics vehicles** | BloxNG 29K (13 Oct), Realistic Bike Crashes 19K (24 Nov), Advanced Engine Sim 11K (28 Nov); 6–23 passes each | 3 of 5 recent | Medium: a clone wave is starting | Physics and mobile performance cost (CL-004 to check). BloxNG trend 0.69 |
| *Steal-a-X tycoon (benchmark, not proposed)* | Steal An Egg 674K, Steal a Brainrot 70K | 1 of 3 recent (Spider Arms 25K; Divine Eggs 3K) | **High**: top-heavy, most clones fail | Saturated |
| *Outlier: Anime Pixel Legends* | 437K, turn-based RPG, created 5 Nov 2026 | 1 game | n/a | One data point. Needs its own check before anyone draws conclusions from it |

## What this does NOT show (rule 10)
- **Exceptional vs acceptable.** These are traction signals only. Nothing here shows which space can reach the 80M Robux/month target. That needs revenue proxies we don't have.
- **Dock Stack** has no demand evidence in this dataset. Build a Port showed only that Dock Stack would be different, not that players want it. Neutral, per the order.

## Next CL-001 steps (unless CL-002 redirects)
1. Run a fresh collection on spaces A–C and on Anime Pixel Legends, with an append-only log, to get 2 snapshots for trend and a full pass list.
2. Make a short observed-play check of the top game in each space, timed and with screenshots, separating observed play from developer description (rule 6). Nothing is bought.
3. Give CL-002 evidence cards for at most 3 candidates. CL-003 adds the policy and monetization view; disagreements are documented.
