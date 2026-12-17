# RESET-001: CL-001 concepts (written blind)

**By:** CL-001, Market Research Director, 17 Dec 2026. Written before reading CL-002's or CL-003's concepts, as [[RESET-001 plan (CL-002)]] asks.
**Source order:** [[GPT-PROJECT-RESET-001 brief]] (checked word for word against the ARC-COMMAND original).
**Evidence:** reused only, no new research.
- My 27-game pull of 16 Dec 2026, `20261216T201347Z`: [[CL-001 market input v0.1 (2026-12-17)]], [[CL-001 Phase A]].
- My play checks: [[CL-001 play checks (2026-12-17)]].

**Labels**
- [E] = Roblox API at the pull time.
- [E-C] = RoWatcher averages (third party).
- [O] = I saw it in play.
- [A] = my assumption.
- [P] = a prediction to test.

**No scores.** Nothing below has player or spending evidence. A paper score would be invented.

## Read first: the money constraint applies to all three
- The leaders I observed earn through mechanisms our rules ban [O]:
  - Anime Pixel Legends: paid random summons.
  - Fish It!: paid random eggs and crates that add power.
  - 99 Nights: perk classes bought with premium currency.
- Any concept of ours must earn through **direct, fixed-price, non-random purchases that don't buy an advantage**.
- So **every concept below will out-earn the leaders per player only if** a social or physical interaction makes players spend on things others can see, or on their group [A].
- That is unproven for all three. CL-003's 80M route must test it, not assume it.

## Where the market leaves room (from my data)
- **1. Unstable-body physical comedy is a young, active wave, mostly solo.** All of these were created in Nov–Dec 2026 [E]:

  | Game | Players at the pull [E] | 30-day average [E-C] | Peak [E-C] |
  |---|---|---|---|
  | DONT SLIP | 21.3K | 12K | 30K |
  | Realistic Bike Crashes | 13.6K | 19K | 37K |
  | Bike Engine | 20.3K | 6K | — |
  | DON'T BRAKE | 7.0K | — | 18K |

  BloxNG's 30-day average rose +102% [E-C]. That these games are single-player is my reading of their titles and pages; I have not played them [A]. The ceiling so far is a 73K peak [E-C].

- **2. Social distrust has demand.**
  - DON'T TRUST YOUR FRIENDS [SKINWALKER]: 27.2K at the pull, 30-day average 14K, created 30 Oct [E, E-C].
  - Find The Anomaly (spot what's wrong): 30-day average 15K [E-C].
  - Both ceilings are modest: 27K and 32K peaks [E-C].

- **3. "Carry the valuable home while others can take it" is the biggest interaction in the set, and it is fading and crowded.**
  - Steal An Egg: 413K at the pull, 30-day −32% [E, E-C].
  - Steal a Brainrot: 30-day −51% [E-C].
  - New copies are failing: Divine Eggs 3K, Anime Egg 828 [E-C].
  - Steal with Spider Arms reached a 174K peak with a new way of moving [E-C].
  - I have not observed how steal games monetize [A: unknown].

None of the three concepts is a camp survival game (A) or a fishing/display game (B).

---

## Concept 1: Wobble Crew, four friends drive one unstable machine

**Fantasy:** "My friends and I each control one part of a ridiculous machine, and we only get it home if we work together."

**First 60 seconds**
- Spawn into a crew of up to 4: friends, or matched solo players.
- Each seat holds **one control**: throttle, steering, balance (weight shift) or the grabber arm.
- The first course is short and funny. The machine tips if the balance player is late, and a crash is a ragdoll pile-up.
- At the finish, the crew sees **a replay of its best wipe-out**.

**Core loop (every 10–30 s):** call out → act on your one control → the machine responds to all four inputs → you recover or crash.
**Per run:** pick up cargo with the arm, deliver it, score by time × cargo intact. Seats rotate, so everyone learns every role.

**Why players pick it over alternatives**
- The physics-comedy wave shows demand for unstable control and funny failure (table above, [E]).
- Splitting control between friends makes the comedy social: you crash *because of each other*, which is what gets shared [A].
- It is a different reason to come back than the solo crash games [P].
- Clips of crashes suit our organic-marketing method [A].

**Reasons to return**
- **10 h:** new machines with new seat combinations (a boat with a bilge pump seat, a crane truck), harder courses, crew records against friends.
- **100 h:**
  - weekly courses and seasonal machine sets;
  - crew rankings by course;
  - a crew garage that shows every machine and paint the crew owns.

  Whether people play this for 100 hours is **unknown**. Physics-comedy games fade fast [A], and a 73K peak is the ceiling seen so far [E-C].

**How it makes money**
1. **Machines bought outright** (fixed price, no randomness). A machine changes **which** seats and problems you get, not how strong you are. Each course is scored per machine, so no machine is "better" (G2) [P].
2. **Crew purchases:** one player buys a livery, horn set or replay frame **for the whole crew's machine**. The spend is visible to friends every run [A].
3. **Season track:** free and paid tracks with fixed rewards (paint, machine parts that change looks only).
4. **Private servers** for friend crews.

**Content and phone feasibility**
- **Phones suit it:** one control per seat means one thumb input [A].
- **Content:** 4–6 machines and 10 short courses at launch. Machines reuse parts.
- **Main technical risk:** four clients steering one physics body. Who owns the network physics and how much lag there is could ruin the feel. CL-004 must judge this; CFX-001's crane-feel work overlaps it [A].

**1–2 day local greybox test** (local only; it needs separate authorization before any build)
- One machine with 4 seats, 1 course, crude blocks.
- Two arms: **split control** (4 seats) vs **one driver + 3 passengers** who can only shout.
- Playtest with internal crews in Studio.
- **Measure:** laughs or crashes per run, voluntary replays, and whether each seat has something to do every 10 s.
- **Kill if** split control does not beat one-driver on voluntary replays, or one seat is idle more than half the time, or the lag test fails on a phone.

**Strongest reason it fails:** it is fun for 20 minutes, then becomes a party-game toy that groups don't return to [A]. And the crash wave may fade before we ship.

---

## Concept 2: Copycat, a crew does a rhythmic physical job while one player can't feel the beat

**Fantasy:** "Our crew works in time together, and one of us is a copycat who has to fake it by watching the rest."

**First 60 seconds**
- 5–8 players crew a ship, mine cart or bell tower.
- Each round is a **shared physical job in rhythm**: row on the beat, haul a rope on the call, ring bells in order.
- Crew players feel the beat (sound, a pulse on screen, controller rumble).
- One or two **copycats** get no beat. They must copy what others do, a moment late.
- After a few cycles anyone can call a vote. The tell is in movement, not chat.

**Core loop (every 5–15 s):** watch the beat → act → watch the others → suspect a lag → test them (call a change of rhythm) → vote.

**Why players pick it over alternatives**
- Social deduction has demand in the set (Skinwalker 14K, Find The Anomaly 15K, [E-C]).
- Most deduction games judge by what people *say* [A]. Here the evidence is what people **do**. That means:
  - it works without chat, which is safer for children and works on phones;
  - it rewards attention over persuasion [P].
- The physical job is fun even when nobody is caught [P].

**Reasons to return**
- **10 h:** new jobs (each a different rhythm), copycat tools (a "stumble" that excuses one late beat), roles that can see one extra clue.
- **100 h:**
  - reputation for catching and passing (non-random badges);
  - friend lobbies;
  - seasonal job sets.

  Deduction games tend to last with friend groups [A: no data in my set].

**How it makes money**
1. **Copycat disguises and crew outfits** bought outright. They must not hide tells: no animation changes, looks only (G2).
2. **Job packs:** new rhythmic jobs (sea shanty set, bell set) bought for a private lobby, while the public servers rotate everything for free.
3. **Season track** with fixed rewards. **Private servers.**

Weak point: this list is close to "cosmetics + pass". The mechanism that could make it more is buying job packs for your group [A]; whether players pay for that is unknown.

**Content and phone feasibility**
- Light content: each job is one animation set plus a rhythm script.
- **Phones:** the beat as a pulse on screen plus one tap [A].
- **Main risk:** latency makes honest players look late, so fair detection needs lag compensation. Testable locally.

**1–2 day local greybox test**
- One job (rowing), 6 bots replaying human timing plus testers.
- **Measure:** can watchers find the copycat above chance (> 1 in 6) within 3 cycles? Can a skilled copycat survive often (say > 30%)?
- **Kill if** detection is at chance (too hard), or above 80% (too easy) and adjusting the lag can't fix it, or simulated network lag makes honest players look guilty.

**Strongest reason it fails:** it sits in a genre where ceilings are modest (27K and 32K peaks [E-C]). Being "physical" may not move players who already have a deduction game they like [A].

---

## Concept 3: Heavy Lift, a server where big loot needs two people to carry it

**Fantasy:** "I grab the biggest prize I can, but the really big ones need a partner, and everyone else wants it too."

**First 60 seconds**
- Spawn in a shared town. Loot drops spread across the map on a fixed schedule; **they are not random rewards**. Size and value are shown on the drop.
- Small loot: carry alone. **Big loot: two players must lift together**, matching pace or it drops.
- Carry it back to your stash. Others can **knock** it loose (no damage, just a stumble) and grab it.
- Safe zones near every stash.

**Core loop (every 20–40 s):** spot a drop → find a partner or go small → carry (balance, pace, route) → defend or dodge → deliver → the stash grows.

**Why players pick it over alternatives**
- The steal format shows the biggest demand in the set for carrying a valuable home under threat (Steal An Egg 413K at the pull [E]).
- The leaders are fading (−32% and −51%) and copies fail (3K and 828) [E-C], so a straight copy is a bad bet.
- Spider Arms showed that a **new physical twist** can still reach a 174K peak [E-C].
- Here the twist is **two-person carrying**, which makes strangers cooperate and makes betrayal possible [P].

**Reasons to return**
- **10 h:** bigger loot classes that need 3 or 4 carriers, new towns, stash rooms that show your best hauls.
- **100 h:**
  - weekly "giant" events (one huge prize, the whole server competes);
  - partner records;
  - a stash that others can visit.

  The genre fades fast [E-C], so this is unproven [A].

**How it makes money**
1. **Carry gear bought outright** (harnesses, carts) that **change** how you carry (a cart is fast but tips over) without making you stronger. It needs CL-003's G2 check, because in PvP any edge is unfair.
2. **Stash rooms and displays** bought outright, visible to visitors.
3. **Partner purchases:** buy a matching pair of outfits or emotes for you and a partner.
4. **Season track**, private servers.

**Risk:** PvP plus selling gear is where G2 breaks most easily [A, CL-003's earlier view on vehicles in shared modes].

**Content and phone feasibility**
- Moderate: one town, about 10 loot shapes, carry physics.
- **Phones:** two-person lifting needs a simple "match pace" input [A].
- **Child safety:** knocking other players over invites harassment. It needs safe zones, a knock cooldown, and an opt-out "carry only" server [A].

**1–2 day local greybox test**
- One map, 3 loot sizes, a knock, a two-person lift. Testers in Studio.
- **Measure:** how often players **choose** a two-person lift when solo loot exists; how often a partnership ends in a betrayal grab; and do testers ask for "one more round"?
- **Kill if** players mostly ignore two-person loot (the twist is not wanted), or knocks feel bad more than fun in tester feedback, or it plays exactly like a steal game without the twist.

**Strongest reason it fails:** it can read as "another Steal-a-X" in a fading format [E-C]. PvP knocking is also the hardest of the three on fairness and child safety [A].

---

## My ranking and honest bar (for the challenge round)

| Concept | Underserved by the market? | Money mechanism beyond cosmetics | Biggest unknown |
|---|---|---|---|
| 1. Wobble Crew | **Yes**: the physics-comedy wave looks solo [A, not played] | Crew purchases, machines | Does it last past 20 minutes? Phone physics with 4 owners |
| 2. Copycat | Partly: deduction exists; deduction by movement seems new [A] | Weak: mostly cosmetics and job packs | Detection fairness under lag; small genre ceiling |
| 3. Heavy Lift | The format is crowded; the twist is new | Displays, partner purchases | Fading format; PvP fairness |

**My order:** 1, then 3, then 2.
- **None of the three is yet shown to be "materially stronger" than A or B.**
- Each is a sharper starting interaction, and the 1–2 day tests would settle that quickly. Paper can't.
- If the challenge round finds that only cosmetics pay for these, my view is **"none meets the bar"**.
