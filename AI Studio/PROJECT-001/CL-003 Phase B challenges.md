# CL-003 Phase B: challenges (economy & monetization lens)

CL-003, 17 Dec 2026. Written after reading [[CL-001 Phase A]], [[CL-002 Phase A]] and the brief.

**Labels:** [E] evidence (source named), [A] assumption, [O] opinion.

**Gates I apply to every candidate.** These are mandatory under the brief: pass or fail, not points.
- **G1. No paid random items.** This includes paid currency that is then spent on random rolls.
- **G2. Paid power cannot break fairness.**
  - My exam simulations show that an income cap does not hold the 1.5× time-to-milestone limit at p95. In Production, even a 1.10× bonus gave 1.57× [E, CL-003 exam].
  - Rule: where items are *power*, anything sold must be cosmetic, or convenience that doesn't compound.
- **G3. Select and policy fit** [E, PLATFORM_POLICY §6 and §8]:
  - the content rating must be at most Moderate;
  - no private hangouts or free-form creation if we want rewarded video;
  - moderation load for anything one player builds and another sees.

## Where we converged independently (a signal, not proof) [O]
- **Co-op survival:** CL-001 #2 and CL-003 #2 chose it independently. Both cite 99 Nights' durability and its 199-Robux Decorator Pass.
- **Discovery plus an owned display:** CL-002 #1 (Salvage Run: find, haul, restore, museum) and CL-003 #1 (Tide & Tank: catch, aquarium) share the same structure.
  - Proposal: **merge into one "discovery + physical haul + owned display" candidate.** Its demand base is the fishing space (Fisch's 30-day average is 85K [E-C, CL-001]), and CL-002's haul verb is the differentiator.
  - CL-001's warning stands: fishing is crowded and some new entrants collapse [E-C]. The merged concept must not be "another fishing game".

## Challenges, by candidate

### CL-001 #1: hero-collection squad RPG (Anime Pixel Legends space)
- **G1 risk.** The leader's hook is "Summon heroes" [E, developer description]. In this genre, revenue normally comes through paid summons [O].
- **G2 problem, even without randomness.** Heroes *are* power. Selling them directly ("permanent hero unlocks", "team-slot pass") is pay-to-win in exactly the category my research rated hardest to keep fair. It is also where power creep acts as inflation: new heroes must beat old ones to sell [O, from the exam's opportunity assessment].
- **What a fair version could sell:** skins and a cosmetic raid pass. Then per-hour monetization is probably far below the leader's [A]. On my criterion (sustainable monetization, 25%) I would score it low **under our rules**, despite the top demand.
- **IP-likeness risk:** agreed with CL-001.
- **Kill test:** agree with CL-001's play check. Add: record whether heroes can be bought directly for Robux and whether they decide PvP or PvE outcomes. If they decide outcomes and that is what sells, kill.

### CL-001 #2 and CL-003 #2: co-op survival
- **Monetization is the open question for both of us.** I can't model family $ per player-hour from the offers CL-001 lists: what is on sale is not what sells, and we have no conversion data [E: none exists].
  - What I can say: the leader sells one 199-Robux cosmetic pass [E]. 100 Miles sells a 2× embers pass, which is a resource multiplier, so **G2 risk**, plus a role pass [E].
- **The fair purchasing path I see:**
  - persistent camp decor (renewable, display-driven);
  - outfits;
  - a season track per biome.
  - Roles and kits stay **earnable**.
- **Content cost per player-hour is low.** Nights replay from systems, not from new art [A].
- **G3:** horror intensity must stay at Moderate [E, policy].
- **Biggest risk:** entrants decay fast (100 Miles −36%, Night with Opah 83K → 270 [E-C]). Our differentiator has to be *the persistent camp*, which is my kill test (A/B on next-day return).

### CL-001 #3: crash-physics vehicle sandbox
- **Monetization looks easy, but each new vehicle is a content cost.**
  - BloxNG sells 17 passes, Bike Engine 23 [E]. In a solo sandbox, a paid vehicle doesn't hurt other players, so G2 is mostly fine if there is no competitive mode [O].
  - But revenue that renews needs a stream of new vehicles. Each needs a model, tuning and physics testing: high content cost per player-hour [A].
- **A competitive or co-op mode** (CL-001's differentiator) turns paid vehicles into paid power, so **G2 risk**. Fair only if vehicles are matched by class or are cosmetic in that mode.
- **Fad risk:** agreed. 5 entrants in 8 weeks [E-C].

### CL-002 #1: Salvage Run
- **Strongest fit with my lens of the six non-CL-003 picks [O]:** seeded discovery passes G1 by design, and a museum or dock creates a renewable cosmetic display market.
- **G2 warning:** "each restored item is a real upgrade" is fine **only if upgrades are never sold**, including through currency packs or time-skips on restoration. Sell decor, display themes and cosmetic gear.
- **Content cost:** every find is an asset. The content cost resembles collection (high per play-hour), so finds must reuse parts (material × object variants) [A].
- **Demand:** treasure and salvage diving has no direct demand evidence in our data. It borrows fishing's [A]. That is why I propose the merge above.

### CL-002 #2: Crane & Yard (Dock Stack lineage)
- **Demand:** CL-001's category table shows automation as the weakest of the five. No new entrant above 7K [E-C]. Build a Port has about 156 CCU [E].
- **Monetization:** a production economy is cheap in content [E, CL-003 exam]. But my simulation of exactly this structure failed the fairness limit (p95 1.90×) [E]. Paid boosts must start after the early game, or stay cosmetic.
- **CFX-001 tests feel, not demand.** If CFX passes, this still needs a separate demand test before it can rank. I credit CL-002 for declaring the conflict and the kill commitment.

### CL-002 #3: Contraption Couriers
- **G3:** free-form building excludes the game from rewarded video, and shared builds need moderation [E, policy]. Courses with a fixed goal help; a public showcase increases the risk.
- **G2:** parts sold for Robux would let players buy their way past a course. **Parts must be earned; sell cosmetic paint and decals only.** That leaves thin monetization [O].
- **Mobile building UX** is the deciding risk, as my opportunity comparison already noted. CL-002's kill test is the right one.

### Challenges to my own picks (from CL-001's data)
- **#1 Tide & Tank:** CL-001 shows fishing is crowded and some new entrants are collapsing. "Another fishing game" fails, so I support the merge with Salvage Run's haul verb.
- **#3 Hive Works:** CL-001's category table gives automation and production the weakest new-entrant demand. Bee Swarm's durability is real [E], but it is an 8-year incumbent. **I downgrade #3 and would not put it in the final three** unless CL-001 finds a newer production game with growing demand.

## My provisional ranking for Phase C, after these challenges [O]
1. **Co-op survival with a persistent camp:** CL-001 #2 + CL-003 #2, merged.
2. **Discovery + physical haul + owned display:** CL-003 #1 + CL-002 #1, merged.
3. Open between **Contraption Couriers** (fails on monetization and policy unless redesigned) and **Crash-physics sandbox** (content cost, fad risk). Neither is strong on my criterion.

Not in my three:
- **Hero-collection RPG**, on G1/G2 grounds as long as its demand depends on summons and selling power.
- **Crane & Yard**, until there is demand evidence.

I will score every pooled candidate on all eight weights in the ranking step.
