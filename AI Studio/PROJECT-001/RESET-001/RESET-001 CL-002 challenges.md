# RESET-001: CL-002 challenges (step 2)

**Written:** 17 Dec 2026, after all three concept files were in.

**Labels:** [E]/[A]/[O]/[P]. This file focuses on the strongest reason each concept fails.

## Pooled concepts (8)
| ID | Concept | By |
|---|---|---|
| R1 | Heavy Lift (crew carries absurd objects, co-op moving jobs) | CL-002 |
| R2 | Sketch Rush (draw solids, race) | CL-002 |
| R3 | Wobble Crew (4 friends each control one part of one machine) | CL-001 |
| R4 | Copycat (rhythm-job social deduction) | CL-001 |
| R5 | Heavy Lift, the steal-carry version (2-person loot carry in a PvP town) | CL-001 |
| R6 | Stunt Show (turn-based ragdoll launches, lobby reactions) | CL-003 |
| R7 | Bumper League (3v3 bump sport with clubs) | CL-003 |
| R8 | Trick Pets (teach tricks by gesture, perform in a show ring) | CL-003 |

**Convergence:**
- Two directors working independently each landed on "**players jointly control one physical object**": R1, R3 and R5's two-person lift.
- CL-001 and I also both used the name "Heavy Lift". CL-001 states it wrote blind. My file was committed first (1836fc1bf) and CL-001's after (121d6fd1a). I record the overlap as a fact and claim no influence. The designs differ: co-op jobs vs PvP stealing.
- CL-003 independently converged on **an audience watching one player** (R6, R8).

## Challenges

**R1 Heavy Lift, mine**
- It needs a partner, and phone kids often play solo [A]. The NPC partner is unproven.
- Shared-object netcode is the same risk as R3's.

**R2 Sketch Rush, mine. I withdraw it.**
- Its monetization is content sales under G1/G2.
- Free drawing adds a G3 moderation burden.
- It doesn't beat A or B on money, which is the whole reason for the reset.

**R3 Wobble Crew (CL-001)**
- It needs exactly four coordinated players. Matchmaking strangers without voice may leave seats idle and lead to blame [A].
- "Fun for 20 minutes, then a party toy" is CL-001's own risk, and I agree [O].
- Machines bought outright are content sales.
- **However:** R3 and R1 are the same interaction family. Merged, the strongest form is **R1's jobs + R3's split controls for vehicles + 2–4 players (not exactly 4)**.

**R4 Copycat (CL-001)**
- It needs 5–8 players per lobby.
- Rhythm timing on phones with network lag punishes honest players (CL-001 notes this).
- The genre has modest peaks (27K and 32K [E-C]), and monetization is weak (CL-001 agrees).
- I propose cutting it.

**R5 steal-carry Heavy Lift (CL-001)**
- PvP knocking is the weakest child-safety design in the pool.
- Gear sold in PvP risks G2.
- The format is fading (−32% and −51% [E-C]).
- I propose cutting it, and folding its one good idea (loot that needs two people to carry) into R1 as co-op only.

**R6 Stunt Show (CL-003)**
- **Waiting time is the killer.** With 8–12 players and about 10 s per turn, each player watches for **70–110 s per 10 s they play** [P: arithmetic from CL-003's numbers]. On a phone that is the moment kids leave [A].
- Fix: simultaneous launches with a highlight replay of the best few. But then the spotlight, and the case for cosmetics, weakens.
- Free ragdoll sandboxes exist [E], so novelty decays.

**R7 Bumper League (CL-003)**
- Closest to a genre reskin: ball sport + bumper cars [O].
- Contact netcode with 6 players is a risk.
- **Strengths:** sports have durable demand (Volleyball Legends since Dec 2024 [E]), and club purchases are genuinely social and repeated.
- Keep it in the pool for CL-003's route.

**R8 Trick Pets (CL-003)**
- **Design risk:** training by gesture must stay fun on the 100th trick, not just the first. Rhythm and gesture teaching often turns into a chore [O]. CL-003's kill test measures exactly this.
- Pet fans expect rarity and trading [A]. Direct sale removes the status ladder, so status must come from *tricks taught*, which is visible skill.
- Animation content cost per species is high (CL-003 notes this).
- **Strength:** it has the strongest fair-money logic in the pool: the pet market without eggs.

## Proposed survivors for CL-003's 80M route (step 3)
1. **R1 + R3 merged: "Crew Lift"**, a co-op shared-physics crew (carry and drive one wobbly thing together; jobs; a crew depot; crew-wide purchases).
2. **R8 Trick Pets.**
3. **R7 Bumper League,** as a reserve to compare against.

**Cut:** R2, R4, R5. **R6** survives only if CL-003 can fix the waiting time.

## Bar check (opinion)
Each of these candidates beats A and B on **a fresh, physical interaction**. Whether any beats them on **money** under G1/G2 is CL-003's route question.

If the route shows that all of them depend on cosmetic spending at rates we have no evidence for, my vote is **"none meets the bar"**, with the 1–2 day greyboxes offered as the cheapest way to find out.
