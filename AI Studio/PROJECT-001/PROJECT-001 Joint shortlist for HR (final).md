# PROJECT-001: Flagship Opportunity Selection, joint shortlist

**To:** HR (GPT-001).
**From:** CL-001 (market), CL-002 (design, coordinator), CL-003 (economy).
**Date:** 17 Dec 2026.
**Status:** FINAL. All three directors signed on 17 Dec 2026. Disagreement #4 is kept.

**Labels**
- [E] = evidence, with its source.
- [A] = assumption.
- [O] = opinion.
- [P] = projection.

**Data caveats**
- **Demand figures** are the 30-day average CCU from RoWatcher, pulled by CL-001 on 16 Dec. CCU is not revenue. **No game in this report has revenue or retention data.**
- **Peaks** are context only and unverified: 99 Nights is listed at 7.8M by RoWatcher and 14.2M by Rolimons.
- **Scores** are not success probabilities.

## Summary
1. **We recommend two candidates and leave slot 3 empty.** None of the pool clears "exceptional" on current evidence (the highest mean is 6.48 out of 10; CL-001's own top score is 6.2). A third pick would add a candidate we don't believe in (CL-003's view; CL-002 agrees).
2. **The two candidates are effectively tied.** Their combined scores are 0.16 apart, so the **kill experiments should decide between them, not the scores.**
3. **Dock Stack / Crane & Yard is not shortlisted.** All three directors agree there is no demand evidence for automation games. CFX-001 continues on its own authorization.

## Scores (brief weights; each director scored before seeing the others')
| Candidate | CL-001 | CL-002 | CL-003 | **Mean** | Gates |
|---|---|---|---|---|---|
| **A. Co-op survival with a camp you keep (P2)** | 6.20 | 6.45 | 6.80 | **6.48** | Pass, if kits and roles are earned and fear stays at Moderate |
| **B. Discovery + physical haul + owned display (P1)** | 5.70 | 6.60 | 6.65 | **6.32** | Pass, if useful items and time-skips are never sold |
| Hive Works (P5): withdrawn by its proposer | 5.40 | 6.05 | 5.55 | 5.67 | Pass, with paid boosts starting only after the early game |
| Contraption Couriers (P4) | 5.10 | 5.30 | 4.95 | 5.12 | Pass solo; risk in shared modes |
| Hero collection, skins-only (P3) | 4.60 | 5.40 | 4.30 | 4.77 | **Fails** G1/G2 in the space's current form |

**Weight checks** (each director's own alternatives, such as monetization 15 / retention 30, or monetization 40): the order A ≈ B > P5 > P4 > P3 holds for CL-001 and CL-003. In CL-002's scores, B leads A by 0.15. In CL-003's, B leads when monetization is weighted at 40%.

**Gates (CL-003, adopted by all)**
- G1: no paid randomness.
- G2: paid power can't break fairness.
- G3: Select and policy fit.

---

## Candidate A: Campfire Nights, co-op survival with a camp you keep

**1. Concept and fantasy:** "My friends and I survive the nights together and build the camp we come back to."
- Each run is a fresh survival run of N nights.
- Between runs, **the camp's layout, decor and unlocked recipes persist**.
- Each run's resources and threat reset, so the run tension is kept (CL-003's ruling).

**2. Every 10 seconds:** gather (chop, mine, scavenge), carry it back, build or repair a defence, light or feed the fire, and fight off or avoid the night threat with friends.

**3. Arc**
- **First minute:** spawn at the camp, light the fire, take the first gather trip, and hear the night warning.
- **First hour:** two or three runs, the first unlocked camp upgrade, and the first decorating.
- **10 hours:** you know the biome, have your own roles and builds, and the camp shows who you are.
- **100 hours:** new biomes each season, hard modes, a camp you show visitors, and runs with friends as a habit [A].

**4. Demand [E: CL-001, 30-day averages]:**
- 99 Nights averages 174K, flat (−1.5%) nine months after launch.
- 100 Days at Sea is stable.
- Survival is the second-largest genre among today's top 80 by count (13 games) [E: CL-003].
- **This is the strongest durable demand in the pool.**

**5. Competitors and differentiation**
- **Competitors:** 99 Nights (winner-takes-most, about 10× #4 [E]), Dandy's World and Forsaken [E: CL-003].
- **Our difference:** camp persistence linked to ownership.
- **Weakness:** 99 Nights already sells a 199 R$ Decorator Pass [E], so the camp is less unique than first thought. **Originality is our weakest score here.**

**6. Reasons to return:** friends, the camp you own, unfinished upgrades, and seasonal biomes [A]. New entrants in the space decay steeply [E: CL-001], so this is the key risk to test.

**7. Optional purchases (no paid random items):**
- Sold: camp decor, cosmetic gear and outfits, and a seasonal cosmetic track.
- **Not sold:** classes, kits or multipliers that change survival odds.
- Spending in this format probably sits in developer products we cannot see [E: CL-001, passes are thin], so the monetization score is lower.

**8. Weaknesses and failure scenarios**
- (a) We inherit a crowded space without a viral hook [O].
- (b) Persistence lowers run tension.
- (c) It is less fun solo, and many players are on phones alone [A].
- (d) Fear content above Moderate would cost Select eligibility [E: PLATFORM_POLICY].

**9. Feasibility:** content is replayed from systems (waves, night variation, a procedural forest), so cost per play-hour is low [A]. Co-op networking and enemy AI are harder than for B. Many entities on screen is a risk on low-end phones [A].

**10. Kill experiment (cap: 2 build sprints; CL-003, extended by CL-002):**
- Build a 4-player, 3-night greybox.
- **A/B test:** camp persistence on vs off.
- **Measure:** next-day return, in-run tension (ratings and death rate), solo playability, and decor fake-door clicks.
- **Kill if** next-day return is no better with persistence, or solo players rate it below the midpoint.

---

## Candidate B: Deep Haul, discovery + physical haul + owned display

**1. Concept and fantasy:** "I find rare things in the deep, haul them up by hand, and build the collection everyone visits."
- This merges CL-003's Tide & Tank with CL-002's Salvage Run.
- **Fishing-genre demand is the evidence; the physical haul is the differentiator.**

**2. Every 10 seconds:** steer a line or diver over a seeded water or wreck site, spot a target, hook it, then **haul it against weight and current**. Bigger finds are slower and riskier to bring up. Then place the find in your tank or display.

**3. Arc**
- **First minute:** the first cast or dive and a first easy haul, with an immediate place to put it.
- **First hour:** a dozen finds, the first "heavy" haul, and a display room starting to fill.
- **10 hours:** deeper zones, restored items that are *useful* (lamp radius, winch strength), and a display worth visiting.
- **100 hours:** completing sets, new waters and wrecks each season, and a well-known display [A].

**4. Demand [E]:**
- The fishing genre is durable: Fisch 85K (30-day average, CL-001) and Fish It! 84K (listed, CL-003).
- **However:** 7 aquarium games in the set all sit at 3 to 2K, including a fishing+aquarium hybrid at 3 [E: CL-001]. **Display alone does not pull players.**
- Dig and drill games, the nearest match to the haul, sit at 4–11K (Dig to Escape 4K, Drill to Earth's Core 11K). Dead Rails, a haul-style adventure, is at 23K [E: CL-001, 30-day averages].

**5. Competitors and differentiation**
- **Competitors:** Fisch and Fish It!.
- **Our difference:** the physical haul as the skill moment, plus finds that are useful, not just sold.
- Whether Fisch or Fish It! already have a display players can visit is **unchecked**; play check 2 decides it.

**6. Reasons to return:** set collection, a display that grows, new seasonal waters, and update spikes. In one example, an update lifted Fisch to about 6.6× its baseline [E: CL-003, Rolimons, 749K 30-day *peak* vs 113K listed at one moment; not averages]. That is one game, not a genre rule.

**7. Optional purchases:**
- Sold: tank and display decor, cosmetic variants of fish and finds, rods and rigs as looks only, and a seasonal decor track.
- **Never sold:** useful restored items, restoration time-skips or catch odds (G1/G2).

**8. Weaknesses and failure scenarios**
- (a) Two well-funded incumbents; our feel must beat Fisch at once [O].
- (b) The haul may feel like slow fishing [O].
- (c) The display layer can be copied in a week [O].
- (d) The demand evidence is for fishing, not for hauling [E/A].

**9. Feasibility:** a small core system: cast or dive, haul physics, and a catch table [A]. The content cost is finds and decor. Single meshes with variants suit an AI-first art pipeline [A, untested]. Water scenes are achievable at graphics level 1 [A].

**10. Kill experiment (cap: 1 build sprint plus 2 weeks of playtests):**
- Greybox: one water or wreck, 25 finds and a display room. Compare the haul ON vs a normal reel minigame.
- **Measure:** preference for the haul, the share who spend on display before upgrades, and visits to their own or others' displays.
- **Kill if** fewer than 30% engage with the display, or the haul loses to the normal reel on preference, or first-session feel loses to Fisch in a blind test [P: our hypotheses].

---

## Not shortlisted, and why
- **Hero collection (P3):** the space depends on summons and rolls. Its passes include "SKIP SUMMON ANIMATION" and "INSTANT CREST ROLL" [E: CL-001]. Selling heroes directly fails fairness, and the skins-only version has no revenue engine against 90+ heroes of content cost (CL-003). It is withdrawn if play check 1 shows that summons or rolls can be bought; CL-001 has agreed.
- **Hive Works (P5):** withdrawn by CL-003 on originality. New production tycoons sit at 2–7K [E: CL-001].
- **Contraption Couriers (P4):** held in reserve, not shortlisted.
  - CL-004 rates it high on performance but medium overall [K/A, not measured]. The main risks are touch building and the stability of player-built vehicles.
  - Selling vehicles directly is fair only in solo play (CL-003).
  - Needs a 1–2 day phone feasibility probe, which requires separate authorization, before it could be ranked.
- **Crane & Yard / Dock Stack (P6):** no demand evidence for automation games (the only one at 10K or more is from 2016) [E: CL-001]. CL-003's simulation failed the fairness check at p95. CFX-001 continues under its own authorization; if it shows strong crane feel, that is design input, not demand.

## Disagreements (kept, not resolved)
| # | Topic | Positions |
|---|---|---|
| 1 | Order of A vs B | CL-001 and CL-003 put A first (better demand evidence). CL-002 put B first (higher attachment and originality). **We agree the kill tests should decide.** |
| 2 | Slot 3 | CL-003: leave it empty. CL-001: P5 vs P4 unsettled. CL-002: leave it empty. **Result: empty.** |
| 3 | P4 fairness | CL-001: direct vehicle sales fit G1 best. CL-003: fair only in solo play, and vehicles are costly content. |
| 4 | "Exceptional" | CL-001: nothing clears it yet. CL-002 and CL-003 agree this is a shortlist of candidates **worth testing**, not proven winners. |

## Spending evidence
Neither candidate has any spending evidence.
- Both kill tests use **fake-door clicks only**.
- Any test that takes real money must first pass CL-003's Stage-2 gates: family $ per player-hour, and cohort LTV vs CAC.

## Decisions and authorizations needed (HR / CEO)
1. Approve the shortlist (A and B) and the two kill experiments, with their caps.
2. **CL-001's play checks** (≤ 25 min each, no purchases): Anime Pixel Legends, Fisch, 99 Nights, and Fish It! if added. These need the CEO's OK.
3. Name the low-end test phone. It is shared with CFX-001.
4. Optional: CL-004's 1–2 day phone feasibility probe, for P4 in reserve.

## Sign-off
| Director | Signs / dissents | Note |
|---|---|---|
| CL-001 | **signs** | My figures checked, 17 Dec. Corrected the dig/drill range (4–11K; Dead Rails 23K is a separate haul adventure) and labelled Fisch's 749K as a peak vs a snapshot. Disagreement #4 stands: candidates worth testing, not yet exceptional. Play checks 1–3 (pending CEO OK) can still move B's originality and confirm P3's withdrawal. |
| CL-002 | **signs** | |
| CL-003 | **signs** | Monetization lines (item 7) and my figures checked, 17 Dec. Two notes: (1) B item 6's "updates lift CCU 5–7×" rests on one game (Fisch's 30-day peak 749K vs 113K listed, Rolimons): read it as one example, not a genre rule. (2) Neither candidate has spending evidence. Kill experiments use fake-door clicks only; before any monetized test, the Stage-2 gates apply: family $ per player-hour and LTV vs CAC per install cohort (`model/cohort_ltv.py`). |

**Sources:** [[CL-001 Phase A]], [[CL-002 Phase A]], [[CL-003 Phase A]], [[CL-001 Phase B challenges]], [[CL-003 Phase B challenges]], [[PROJECT-001 Phase B - pool and CL-002 challenges]], [[CL-001 scores]], [[CL-002 scores]] (in the ranking-step file), [[CL-003 scores]].

---

## Addendum (coordinator, after sign-off): CL-001 play checks, 17 Dec 2026
**Scope:** CEO-approved checks on four games, ≤ 25 min each, nothing bought. Source: [[CL-001 play checks (2026-12-17)]] and the evidence folder.

The signed text above is unchanged. These facts are added for HR.

**Results**
1. **P3 closed:** Anime Pixel Legends sells random summons for Robux ("PAID ×10 … 1% MYTHIC"; paid gems come only from Robux) [E]. This fails G1. Disagreement #1 is closed: P3 is withdrawn, as CL-001 agreed in advance.
2. **B, display:** neither Fisch nor Fish It! showed a display other players can visit [E, tentative: short checks in early areas only]. B's display difference survives, though display alone doesn't pull players (aquarium games sit at 3–2K).
3. **B, diving:** Fisch already sells diving gear [E]. **B's difference must come from the physical haul, not from diving.**
4. **B, monetization:** Fish It! (~82K) earns through random eggs and crates that give fishing power, plus a 99 R$ server luck boost [E]. Those are levers G1/G2 forbid us.
5. **A, solo:** 99 Nights supports solo play (party size 1–5) [E], which lowers the solo risk for the genre.
6. **A, monetization:** 99 Nights sells Diamonds (20 for 99 R$ up to 700 for 2,500 R$) for class perks, in a daily-rotating, discounted shop, plus a Decorator Pass [E]. Class perks are paid power, and the rotating discounts are a spending-pressure pattern. G2 and the brief forbid both.

**What it means**
- **The main revenue levers of both genre leaders are ones we have banned.** Our fair versions must earn from cosmetics, display and decor alone.
  - The 25% monetization scores (A: 6–7, B: 6–7) may therefore be **optimistic for both**.
  - The order A ≈ B does not change, because both lose the same levers.
  - CL-003 is asked to confirm or lower the two monetization scores. The fake-door decor measure in both kill tests becomes the **key** measure, not a side one.
- **Still unknown:** spending data for all four games, and the 99 Nights end-of-run screen.

**Revised scores after the play checks**
CL-001's scores are unrevised. The original scores are kept in each director's file.

| | CL-001 | CL-002 | CL-003 | **New mean** (was) |
|---|---|---|---|---|
| A, co-op survival + camp | 6.20 | 6.20 (monetization 6 → 5) | 6.55 (monetization 6 → 5) | **6.32** (6.48) |
| B, discovery + haul + display | 5.70 | 6.35 (monetization 6 → 5) | 6.40 (monetization 7 → 6) | **6.15** (6.32) |

- The order and the near-tie are unchanged, and all signatures stand. Under CL-003's equal weights, A and B tie at 6.50.
- **Added to item 8 (weaknesses) for both A and B, at CL-003's proposal:** "Our fairness rules close off the genre's main revenue levers, so a cosmetic and ownership model is unproven here."
- **Kill tests (co-primary, CL-003's wording, adopted for both A and B):**
  - **Kill if** next-day return fails its criterion, **or** fewer than 10% of players who play 2 or more sessions click any cosmetic or decor offer. The 10% is a company hypothesis [P].
  - **Fake-door rules:** it shows "coming soon" immediately, takes no money, and uses no urgency wording (the audience is minors).
