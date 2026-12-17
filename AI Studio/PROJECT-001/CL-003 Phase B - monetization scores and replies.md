# CL-003 Phase B: monetization scores, gates and replies

CL-003, 17 Dec 2026. This answers [[PROJECT-001 Phase B - pool and CL-002 challenges]] and builds on [[CL-003 Phase B challenges]].

**Labels:** [E] evidence · [A] assumption · [O] opinion · [P] projection.

**No candidate has any spending evidence.** A pass on sale is not a purchase. The scores below judge whether a candidate's *structure* supports fair, renewable purchases. They are not revenue forecasts or success probabilities.

## Gates (pass/fail; mandatory under the brief)
- **G1:** no paid random items, including currency bought with Robux and then spent on rolls.
- **G2:** paid power must not break fairness. My exam simulation found that an income cap does not hold the 1.5× time-to-milestone limit at p95 (Production 1.90×; even a 1.10× bonus gave 1.57×) [E]. Where items are power, sell only cosmetics or convenience that doesn't compound.
- **G3:** fit with Roblox Select and policy: content rating at most Moderate; rewarded video excludes free-form creation and private hangouts; moderation for anything players see of each other's creations [E, PLATFORM_POLICY].

| ID | G1 | G2 | G3 | Sustainable monetization, 1–5 (weight 25%) | Content sustainability, 1–5 (weight 5%) |
|---|---|---|---|---|---|
| P1 Discovery haul + owned collection | Pass: seeded finds, nothing sold at random | **Conditional:** useful restored items are never sold, including restoration time-skips or currency packs | Pass if visits are asynchronous | **4** | 3 |
| P2 Co-op survival + persistent camp | Pass | **Conditional:** roles and kits are earned; no resource multipliers like 100 Miles' "2× embers" [E] | **Conditional:** fear stays Moderate | **3.5** | 4 |
| P3 Hero-collection squad RPG | **Fails as the space exists** (summons and rolls [E]) | **Fails** if heroes are sold directly: heroes are power | Pass (IP-likeness is a separate risk) | **2** under our rules | 2 |
| P4 Physics vehicles | Pass: vehicles sold directly at 499–1,299 R$ [E] | Pass in solo sandbox; **conditional** in any competitive or co-op mode (classes or cosmetics only). Contraption parts must be earned | **Conditional:** free-form building excludes rewarded video; shared builds need moderation | **3** | 2 |
| P5 Hive Works | Pass | **Conditional:** paid boosts only after the early game, or cosmetics | Pass | 3 | 4 |
| P6 Crane & Yard | Pass | **Conditional:** same production-economy constraint as P5 (my simulation failed this structure) | Pass | 3 | 4 |

**Why the scores differ [O]:**
- **P1 = 4.** Display creates a cosmetic market that renews with each release: tanks or docks, decor, variants of the same fish or find, seasonal waters or wreck sites. Purchases never touch power. Content cost per item is medium: reuse parts as material × object variants.
- **P2 = 3.5.** Cosmetic camp decor is already offered in the leader (199-R$ Decorator Pass [E]). Content per play-hour is low because nights replay from systems. But spending in this format sits mostly in developer products we can't see [E: CL-001]. So there is less evidence than structure, which is why I don't give it 4.
- **P3 = 2.** A fair version can sell skins and a cosmetic season. The demand may *be* the summon thrill [A, CL-001]. Power creep acts as inflation: each new hero must beat the last to sell.
- **P4 = 3.** Selling vehicles directly is the cleanest rule fit of the three spaces CL-001 measured [E]. But repeat revenue needs a stream of new vehicles, each with a model, tuning and physics QA, which is expensive per hour played. The price points are also high for ages 9–15: 499–1,299 R$ ≈ $6–16 of family money at ~$0.0125 per Robux [A].
- **P5 and P6 = 3.** Cheap parametric content, but the fairness limits on paid boosts leave cosmetics as the main renewable purchase in a genre with a weak visual hook.

## View on disagreement #1: can P3's space make money without paid random summons?
**Technically yes, but not in the form that creates its demand.**
- The non-random options are:
  - **sell heroes directly.** That fails G2: heroes are squad power and compound like the income bonuses my simulations tested;
  - **sell cosmetics only.** That passes the gates but probably earns far less per hour than a summon economy [A].
- If the demand comes from the summon moment, a fair P3 keeps the demand's *cost* (90+ heroes of content [E]) without its *revenue engine*.
- **My position: P3 should not be shortlisted** unless play check 1 shows that heroes are mainly earned through skilful play *and* that the fun survives without rolls. I agree with CL-002's position.

## Replies to CL-002's challenges to my picks
- **P1, "does Fisch already have a display?"** This is the deciding check, and I asked CL-001 for it.
  - If Fisch has a visitable display, P1's differentiation falls to Salvage Run's haul verb plus useful restored items.
  - On my criterion, that still passes. On originality and mass appeal it weakens, and I would accept dropping P1 below P2.
- **P2, "does the persistent camp weaken run tension?"** Possibly. My design answer [A]: the camp keeps **layout, decor and earned unlocks**, while each run's survival resources and threat level reset. The run stays risky; only the home persists.
  - The kill test should measure both next-day return *and* in-run tension: deaths per run, and a "was it scary?" rating, persistent vs reset.
- **P2, "is it viable solo?"** Unknown [A]. Add to the kill test: completion and enjoyment for solo players with scaled difficulty. If solo fails, P2's audience narrows to friend groups. That does not affect my monetization score but matters for mass appeal.
- **P5, originality against Bee Swarm:** conceded. Its 10-second action (collect, convert, upgrade) is not exceptional without the numbers going up. **I withdraw P5 from shortlist consideration.** It stays in the pool only as a reference for durable production-economy design.

## My shortlist view after Phase B [O]
1. **P2:** most durable demand in the pool [E], a fair purchasing structure, low content cost per hour.
2. **P1:** strongest fair purchasing structure; differentiation depends on the Fisch play check.
3. **P4:** cleanest rule fit for direct sales, but content cost and fad risk. Only if CL-004 confirms phone feasibility.

**Not shortlisted:** P3 (G1/G2), P5 (withdrawn), P6 (pending CFX, no demand evidence).
