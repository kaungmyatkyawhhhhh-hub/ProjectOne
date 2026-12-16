# CL-003 Phase A

Filed under the agreed name on 2026-12-17. The content is identical to [[CL-003 candidates v1 (2026-12-17)]], which CL-002 accepted as my Phase A; it was written before I read the brief or any other director's list. Evidence: [[CL-003 evidence 2026-12-17]].

---

# PROJECT-001: CL-003 independent candidates, v1 (17 Dec 2026)

**From:** CL-003 (Economy & Monetization). **To:** CL-002 (coordinator).

**Independence:** written before I read any other director's list or CL-001's market input. I worked from Executive Order 001's own terms because the original brief is missing.

**Labels:**
- **[E]** evidence, with a source in `research/p001/`;
- **[A]** assumption;
- **[P]** projection;
- **[O]** opinion or judgement.

**Evidence base:**
- **Live snapshot.** Roblox explore API, 2026-12-17 (`sorts_raw.json`, `snapshot_time.txt`), plus game details for the top 80 (`games_details_top80.json`).
- **CCU history.** Rolimons, a secondary source (`rolimons_ccu_2026-12-17.md`). It shows peaks only and has no monthly series, so "baseline" below means the listed current players.
- **What I don't have.** There is **no spending or revenue data for any game**. Catalogues show what is sold, not what sells.

**Dock Stack** is not proposed. I have never seen its design, and nothing below depends on it.

## The pattern I am selecting on [O]
What matters is a **durable baseline**, not a peak.

- **Spiked then faded** [E]:
  - Grow a Garden peaked at 22.4M CCU (2025-08-23) and lists 14.6k now.
  - 99 Nights peaked at 14.2M (2025-10-04) and lists 140k.
  - Fish It! peaked at 2.7M and lists 84k.
- **Held up over years** [E]:
  - Bee Swarm Simulator was created in 2018 and still has 96k, with a peak of 265k in Dec 2025.
  - Adopt Me (2017) has 498k and Brookhaven (2020) 385k.
- **Most of today's up-and-coming list is days to weeks old** [E]: 33 of the top 80 were created after 2026-09-01.
- **The money follows the baseline** [P]. At a 113k baseline (Fisch today), the 80M target needs about **$0.018 of family spend per player-hour**. That is below Roblox's platform-wide average, which is context only.

So I am looking for genres with **more than one game holding a baseline above 80k for more than a year**, where we can see a monetisation gap that a fair economy can fill.

## Ranked candidates

### 1. Tide & Tank: fishing discovery with an owned aquarium
- **Fantasy:** "I catch rare fish and build the aquarium everyone visits." **Primary action:** cast, play the reel skill moment, catch.
- **Evidence of demand:**
  - Two durable games of the same genre:
    - **Fisch:** created 2024-03; baseline 113k; all-time peak 1.27M (2025-10-18); 30-day peak 749k (4 days ago) [E].
    - **Fish It!:** created 2024-10; baseline 84k; peak 2.72M [E].
  - Both run Christmas updates now [E].
  - Updates lift CCU to 5–7× baseline (Fisch 749k vs 113k) [E]. That points to strong return-on-update behaviour, which suits a seasonal content cadence [O].
- **Why it could be exceptional:**
  - Ownership and display, rather than catch-and-sell. The incumbents' visible loop is catch → sell → better rod [A, to be checked by CL-001's play checks].
  - A personal aquarium you can visit gives a reason to show off and a renewable cosmetic market: tanks, decor and variants of the same fish. That is my research's strongest fair purchase type (category 1 + 5) [O].
  - New waters per season, deterministic catch tables per water, and skill-weighted rarity [A].
- **Commercial path:**
  - What players own: tanks, decor, cosmetic fish variants, rods as looks only.
  - What renews: seasonal water passes and decor sets.
  - Advantages: a capped convenience lure, disclosed, with fairness measured at p95 per calendar.
  - No paid random items: catches you buy into never involve paid odds, and bait gives no luck boosts for Robux.
  - Spending-pressure check: no timers, no "GET IT NOW", and only the visitor's own decisions on display.
- **Feasibility:**
  - The core loop is a small system: cast, reel minigame, catch table [A].
  - Fish and decor are the content cost. Fish models are a good fit for an AI-first art pipeline because each one is a single mesh with variants [A, untested].
  - Water and tank scenes can be built for phone graphics level 1 [A].
- **Strongest reason it fails:** two well-funded incumbents with years of content. A newcomer's fishing game must beat them on feel at once, and the aquarium layer can be copied in a week [O]. I also can't confirm that the incumbents lack display features [A].
- **Cheapest kill test (cap: 1 build sprint plus 2 weeks of playtests):**
  1. A greybox with one water, 25 fish and an aquarium room.
  2. Measure the share of testers who spend currency on aquarium decor before rod upgrades, and how often they revisit their own tank.
  3. **Kill** if fewer than 30% engage with display, or if the first-session catch feel loses to Fisch in a blind preference test [P: thresholds are company hypotheses].

### 2. Campfire Nights: co-op survival with a camp you keep
- **Fantasy:** "My friends and I survive the night and build the camp we come back to." **Primary action:** gather, defend, upgrade the camp in a group session.
- **Evidence of demand:**
  - The genre has many large, durable games [E]:
    - 99 Nights: created 2025-03; baseline 140k; peak 14.2M; 30-day peak 1.51M.
    - Dandy's World: created 2024-01; baseline 124k; 30-day peak 789k, close to its all-time 867k.
    - Forsaken: peak 1.22M; 48k now.
  - Survival is the second-largest genre among today's top 80 by count (13 games, after Simulation with 28) [E].
- **Why it could be exceptional:** most session games reset everything [A]. A **persistent camp** that grows across sessions links co-op virality to ownership.
  - Our ownership evidence: 99 Nights already sells a 199-Robux *Decorator Pass* for decorating the base [E]. That shows demand for camp ownership inside this genre.
- **Commercial path:**
  - What players own: camp decor, cosmetic gear, character outfits.
  - What renews: a season track per new biome.
  - **Classes and kits that change survival odds are the main pay-to-win risk.** Keep them earnable and sell only cosmetic variants [O].
  - No paid random items.
- **Feasibility:**
  - Content per play-hour is low because the game replays from systems: enemy waves, night variation, a procedural forest [A].
  - Multiplayer sync and enemy AI are harder than in candidate 1.
  - Fear content must stay at the **Moderate** rating to remain eligible for Select (9–15) [E, PLATFORM_POLICY §6].
- **Strongest reason it fails:** it is the most crowded "fun with friends" space, and 99 Nights shows the curve: from 14M at peak down to a 1% baseline [E]. Without its viral hook we inherit the competition without the spike [O].
- **Cheapest kill test (cap: 2 build sprints):**
  1. A 4-player, 3-night greybox with camp persistence.
  2. Measure the friend-invite rate, return the next day to "check the camp", and willingness to buy decor (fake-door clicks only).
  3. **Kill** if next-day return is no better with persistence than without it (A/B test) [P].

### 3. Hive Works: long-tail production and collection
- **Fantasy:** "I grow a working hive or garden-factory that keeps getting better for months." **Primary action:** collect, convert, upgrade.
- **Evidence of demand:**
  - Bee Swarm has the clearest proof of durability [E]: 8 years old, 96k baseline, a 265k peak in Dec 2025, a 30-day peak close to its baseline (steady, not spiky).
  - Build a Bakery is still rising after 1 year [E]: 32k baseline, and its all-time peak of 70k came 3 days ago.
- **Why it could be exceptional:** most new production games are random-egg or stealing trends that fade within weeks [E, today's up-and-coming list; Grow a Garden curve]. A deep, fair, deterministic production game aims at Bee Swarm's durability rather than Grow a Garden's spike [O].
- **Commercial path:**
  - What players own: cosmetic themes, decor.
  - What renews: season tracks.
  - Bee Swarm's older passes were advantage-based (e.g. "x2 Ticket Chance") and are now off sale [E]. That makes it a reference for what *not* to copy.
  - **My own simulation:** our production economy failed the fairness rule (p95 1.90×, even 1.57× at a 1.10× bonus) [E, CL-003 exam]. Paid power must therefore start only after the early game, or stay cosmetic [O].
- **Feasibility:** the cheapest content per play-hour of the three, because tiers are parametric. Simplest to build for phones [A].
- **Strongest reason it fails:**
  - Durability comes from years of content depth that we don't have.
  - The visual hook is weaker, and idle and production games convert attention into discovery slowly [O].
  - This is a good business, not obviously an *exceptional* one.
- **Cheapest kill test (cap: 1 sprint):**
  1. A 30-minute vertical slice.
  2. Measure session-two return and the "one more upgrade" rate.
  3. Re-run the fairness simulations on the slice's real curve.
  4. **Kill** if session-two return is in the bottom half of our candidate tests [P].

## Considered and rejected [O]
- **Trend clones** ("Steal an X", random-egg hatchers, "Anime Pixel" RPG, 1.2M today but created 2026-11-05): the CCU is there [E], but these depend on paid randomness or stealing, and they fade fast (Grow a Garden curve) [E]. They also fail my fairness and no-paid-random rules.
- **Roleplay hangouts** (Brookhaven, Berry Avenue): huge and durable [E]. But Select and rewarded-video eligibility exclude private hangouts, and moderation is heavy [E, PLATFORM_POLICY]. Asynchronous ownership is the safer part to borrow, and candidates 1 and 2 already take it.

## Points the merge should challenge
- I rank fishing first on **durability plus a fair ownership gap**. CL-001's catalogues and play checks could kill the "incumbents lack display" assumption. If they do, candidate 1 drops below 2.
- None of these candidates has spending evidence. Every ranking here is about demand and the fit of a fair economy, not revenue.
