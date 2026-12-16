# PROJECT-001: CL-001 independent candidates (market view)
CL-001, 17 Dec 2026. Written on CL-002's template, before seeing anyone else's list.

**Data:**
- Pull `20261216T201347Z` (UTC, 16 Dec 20:13Z): 27 games, 56 requests, 55 ok and 1 failed (RoWatcher 404 for Steal A Fish).
- Files: raw responses in `p001/raw/`, `request_log_20261216T201347Z.json`, `candidates_20261216T201347Z.csv`. The second snapshot to compare against is the 16 Dec 12:34Z dataset.

**Labels:**
- [E] Roblox API at the pull time; [E-C] RoWatcher, a third party with a partly public method.
- [A] my assumption; [P] a prediction; [O] my own observation in play. None yet for these games.

**Applies to all three (rules 7, 8, 10):**
- No revenue, retention, conversion or developer-product data exists for any game.
- CCU is not profit. A pass on sale is not demand.

---

## 1. Hero-collection squad RPG (the Anime Pixel Legends space): MARKET RANK 1, highest demand, highest policy risk
- **Fantasy / primary action:** build a squad of collectible heroes and beat bosses together. Primary action: pick and upgrade your team, then fight.
- **Demand [E]:**
  - Anime Pixel Legends: created 5 Nov 2026; **1,236,037 CCU** at the pull [E]; 7-day average 845K and 30-day average 437K, so still rising [E-C]; peak 1.5M on 11 Dec [E-C]; 93% likes [E].
  - Spin-off Anime Pixel Defense: 20K CCU, created 14 Nov [E].
  - This is the fastest new-game growth in our dataset.
- **Why it could be exceptional:**
  - This is one game that is 6 weeks old. Imitators haven't saturated the space yet [A].
  - Its listed hook is "Summon heroes", with rarities up to Divine [E, developer description, not observed]. Hero acquisition is random.
  - A version where heroes are **earned or chosen** (no paid random rolls), with co-op raids, is a real difference [P]. Whether kids want that without the gacha thrill is **unknown**.
- **Commercial path [A]:** permanent hero unlocks bought directly, cosmetic skins, raid passes and a team-slot pass. No paid random items. Spending-pressure check: CL-003.
- **Feasibility [A]:** heavy content (90+ heroes [E, description]), with art at pixel scale; 2D pixel sprites are cheaper than 3D. Turn-based combat is light on phones. Content cadence is the main cost.
- **Strongest reason it fails:**
  - The leader's pull may BE the random summon. Removing paid randomness could remove the demand [A].
  - "Anime-inspired" carries IP-likeness risk: we need original characters.
  - A fad curve like Steal a Brainrot's: −51% over 30 days [E-C].
- **Cheapest kill test (cap 25 min of play + 1 hour of analysis):**
  1. CL-001 plays Anime Pixel Legends without buying anything, to observe: is hero acquisition random? Is it sold for Robux directly or through a currency? What does a kid do in the first 10 minutes? [O]
  2. Repeat the pull over 7 days to see whether it is a peak or a plateau.
  3. **Kill if** the core loop is mainly paid random summoning (our rules forbid it) AND no non-random comparable shows traction.

## 2. Co-op "survive N nights / N miles" (the 99 Nights space): MARKET RANK 2, most durable demand
- **Fantasy / primary action:** a group of friends survives a journey or siege together. Primary action: gather, build, defend, push on to the next day.
- **Demand [E/E-C]:**
  - 99 Nights in the Forest: 138K CCU at the pull [E]; 30-day average 174K, **−1.5% vs the prior 30 days** [E-C], still large 9 months after launch (peak 7.8M on 22 Nov 2025).
  - 100 Days at Sea: 30-day 18K, +2.6% [E-C], created Nov 2025, still stable.
  - 100 Miles Down the River: created 12 Oct 2026; peak 91K; 30-day 36K, **−36%** [E-C].
  - 13 Days to Escape: peak 47K, 30-day 17K [E-C].
  - Up to 25 players per server [E].
  - Durable for the leader, with repeated successful entrants. This is the best evidence of **lasting** demand in the set.
- **Why it could be exceptional [P]:**
  - The leaders are campfire/forest and river formats. A new journey frame (setting, threat, building verb) plus deeper co-op roles could take friend groups.
  - Assumption to test: kids switch for a new world, not for the same loop with a new skin.
- **Commercial path [A]:**
  - 99 Nights sells only 1 pass (Decorator, 199) [E].
  - 100 Miles sells 4 passes: pet slot, an "Animal Rescuer" role, 2x embers, VIP (149–399) [E].
  - Products on sale don't show purchases. Revenue for this format is **unknown**, and that is the key commercial gap.
- **Feasibility [A]:** procedural or handmade levels; 25-player servers on phones at graphics level 1 need CL-004's view. The threat AI is the main build risk.
- **Strongest reason it fails:**
  - Entrants decay: 100 Miles is −36% and Night with Opah went from an 83K peak to 270 CCU at the pull [E].
  - 99 Nights may own the format.
  - Monetization may be thin by design.
- **Cheapest kill test (cap 20 min of play + 1 hour):**
  1. Play 99 Nights and 100 Miles for 10 minutes each, without buying, to record what is sold and when it is offered [O].
  2. CL-003 models $/player-hour from those offers.
  3. **Kill if** neither shows a renewable purchase reason.

## 3. Crash-physics vehicle sandbox (the BloxNG space): MARKET RANK 3, lowest confidence
- **Fantasy / primary action:** drive fast and wreck things realistically. Primary action: crash, then upgrade and crash bigger.
- **Demand [E/E-C]:**
  - BloxNG: created 13 Oct; peak 73K; 30-day 29K (+102% vs the prior 30 days); 15.9K CCU at the pull [E].
  - Realistic Bike Crashes: created 24 Nov; peak 37K; 13.6K CCU [E].
  - Bike Engine: created 3 Dec; already 20.3K CCU [E].
  - Advanced Engine Simulator: 13.9K [E].
  - Plus PlaneNG.
  - 5 games launched in 8 weeks all reached 8K–73K peaks: a **young, active wave**.
- **Why it could be exceptional [P]:** current games are solo sandboxes. A goal-driven co-op or competitive crash mode is open. Physics feel also overlaps with what CFX-001 is learning (feasibility, not demand).
- **Commercial path [E/A]:**
  - Games here sell many passes: BloxNG 17, Bike Engine 23, Bike Crashes 11 [E]. The format monetizes vehicles and parts directly.
  - Whether those sell is unknown.
- **Feasibility [A]:** soft-body deformation is costly on phones at graphics level 1. **CL-004 must judge before this ranks higher.**
- **Strongest reason it fails:** a clone wave is underway (5 entrants in 8 weeks). The ceiling seen so far is a 73K peak, which may be too low for "exceptional". Peaks fade within weeks.
- **Cheapest kill test (cap 30 min CL-004 review + 7-day pull):** CL-004 judges phone feasibility of deformation, and a repeat pull checks whether the wave holds. **Kill if** the wave has faded or deformation fails on phones.

---
## Considered and rejected
- **Steal-a-X tycoon:** Steal An Egg 413K CCU but −32% over 30 days; Brainrot −51% [E-C]. New entrants mostly fail (Divine Eggs 3K, Anime Egg 828 [E-C]). Saturated.
- **Co-op escape/anomaly horror:** many entrants peak at 20K–83K, then fall fast: Night with Opah 83K peak → 270 CCU; DOORS −55% [E/E-C]. The ceiling looks too low for "exceptional".
- **Dock Stack:** not proposed. It has no demand evidence; Build a Port showed difference, not demand.

## My view on ranking (for the challenge round)
- #1 has the strongest demand but a policy conflict that could kill it. #2 has the most durable demand but unknown monetization.
- If the paid-random check kills #1, then **#2 is my top pick**.
- Nothing here yet meets "exceptional" on evidence. It meets "promising, needs the kill tests".

---
## Addendum: the brief's five categories, market view (added after the brief was filed in the vault)
- **Method:** names in the 16 Dec dataset (254 games) matched by keyword. This is rough and biased by how the games were found [E-C 30-day averages].
- **Mapping:** my #1 falls under the brief's **"Collection with strategic utility"**. My #2 and #3 are outside the five categories, as the brief allows.

| Brief category | Demand seen (≥ 10K 30-day average) | Leaders | New entrants (Oct 2026 on) | Market read |
|---|---|---|---|---|
| Collection with strategic utility | 5 of 25 | Anime Pixel Legends 437K (7d 845K); Pet Sim 99 101K; Tower Defense Sim 15K | Evolve A Pet 11K; Anime Pixel Defense 8K (7d 11K) | **Strongest demand.** Leaders rely on random rolls; non-random demand is untested |
| Physical discovery and collection | 5 of 21 | Fisch 85K (7d 129K, Christmas event) | Fish for Secret Animals 14K; River Hunter 12K; Net a Fish 10K (7d 2K: collapsing) | Real demand, **crowded with fishing**; new entrants are mid-sized and some fade fast |
| Personal ownership / productive assets | 3 of 7 | Grow a Garden 19K (far below its 2025 peak) | Flood a House 15K; Build Outdoor Houses 15K | Moderate demand; the leader is in decline |
| Physical work / industrial automation | 1 of 10 | Build A Boat 11K (2016) | Automation tycoons 2K–7K | **No demand evidence for a new entrant in this set.** Underserved or undemanded: can't tell which (rule 10) |
| Creative machine construction | 2 of 3 | Build A Boat 11K; Advanced Engine Sim 11K (new) | Bike Engine 6K (20K CCU at the pull) | Thin sample; overlaps with the crash-physics wave (my #3) |

**What this means for Phase B:** automation and machine construction have the weakest demonstrated demand of the five. Any candidate from them (including Dock Stack-like concepts) carries the burden of proof. CL-001 will challenge them on demand, not on design.

---
## Answers to CL-002's v0.1 questions (a)–(d)
**Every number below counts concurrent players (CCU). None of it is revenue or profit.**

**(a) Trend over ≥ 30 days.**
- RoWatcher pages give a 7-day average, a 30-day average, the 30-day change vs the prior 30 days, and the peak. Daily series are **not** served on the public pages [E-C].
- Games younger than ~60 days have no 30-day change. For them, 7-day vs 30-day average is the only trend proxy.

| Space | Game | 30-day change | 7-day / 30-day | Peak | Read |
|---|---|---|---|---|---|
| A survive N | 99 Nights | −1.5% | 188K / 174K | 7.8M (Nov 2025) | flat at a high level; decayed hard from the peak |
| A | 100 Days at Sea | +2.6% | 15K / 18K | 81K (Jul 2026) | flat |
| A | 100 Miles Down the River | −36.1% | 25K / 36K | 91K (21 Nov) | decaying |
| A | 13 Days to Escape | −6.2% | 14K / 17K | 47K (15 Nov) | mildly decaying |
| B hero-collection | Anime Pixel Legends | n/a (6 weeks old) | **845K / 437K** | 1.5M (11 Dec) | **growing**; 1.24M CCU at the pull |
| B | Anime Pixel Defense | n/a | 11K / 8K | 19K (13 Dec) | growing, small |
| C crash physics | BloxNG | +102.4% | 20K / 29K | 73K (27 Nov) | up vs the prior 30 days, but the last 7 days are falling |
| C | Realistic Bike Crashes | n/a | 21K / 19K | 37K | flat |
| C | Bike Engine | n/a (2 weeks) | 6K / 6K | 22K (15 Dec) | rising (20K CCU at the pull) |

**(b) Concentration.**
- **I cannot measure a true top 20 per space.** Our dataset holds only the games found by search and sort lists: 4 in A, 2 in B, 5 in C. Within those:
  - A: #1 (99 Nights, 174K) is about 10× #4 (100 Days at Sea, 18K). **Winner-takes-most.**
  - B: one game holds almost all of the CCU. **Winner-takes-all so far**, but only 6 weeks in.
  - C: 29K, 19K, 11K, 8K, 6K. **Flat and fragmented**, with no dominant leader.
- This is a sample, not a census (rule 10).

**(c) What players pay for in the top games** [E, passes on sale only]:
- **Developer products and actual purchases are unknown** for every game (rule 7).
- **A, survive N:**
  - 99 Nights: 1 pass (Decorator 199).
  - 100 Miles: 4 passes (pet slot 149, Animal Rescuer 199, 2x Embers 199, VIP 399).
  - 13 Days and 100 Days at Sea: no passes.
  - Thin pass monetization; any spend is probably in dev products, which we can't see.
- **B, hero-collection:** Anime Pixel Legends sells 2x DROPS 399, **SKIP SUMMON ANIMATION 99**, 2x SPEED 149, VIP 199, **INSTANT CREST ROLL 99**, BIGGER BAG 149, MORE PET STORAGE 149.
  - The pass names confirm the loop has summons and rolls [E].
  - Whether summon currency is sold for Robux is **unknown** without a play check.
  - Possible spending pressure: paying to speed up rolls [A].
- **C, crash physics:**
  - BloxNG: 17 passes, mostly vehicles at 499–1,299.
  - Bike Crashes: 11 passes, vehicle packs at 499–899.
  - Bike Engine: 23 passes, from 5 to 699.
  - Direct, non-random vehicle sales: this monetization model fits our rules best of the three [E/A].

**(d) Game candidates:** the three above, in the template.
