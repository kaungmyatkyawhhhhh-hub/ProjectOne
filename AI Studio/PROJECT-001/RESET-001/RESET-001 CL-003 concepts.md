# RESET-001: CL-003 concepts (economy & monetization lens)

CL-003, 17 Dec 2026. Written before reading anyone else's RESET-001 file. From the folder I read only the brief and CL-002's plan.

**Labels:** [E] evidence · [A] assumption · [O] opinion · [P] projection.

**Data limits:**
- CCU figures are the **17 Dec explore snapshot** (`CL-003 evidence 2026-12-17/games_details_top80.json`). They are single moments, not 30-day averages, so they count as context, not demand proof.
- CCU is not revenue. There is no spending data for any game.

## My starting point: where fair money already flows [O]
The reset asks for a compelling interaction. My lens adds one question: **which interactions make people want to pay even when nothing for sale gives an advantage?**

On Roblox the answer is **being seen**. The fair spending we can observe is identity bought because other people will look at it:
- Dress To Impress: created 2023, 75.7K in the snapshot, sells cosmetic sets [E].
- Catalog Avatar Creator: 58K [E].
- Adopt Me: 2017, 498K. Its pets are status, but they are obtained randomly, which we can't copy [E/A].

So each concept below is built on a **repeated spotlight moment**: a few seconds where every player in the server watches one player.
- That makes a cosmetic worth more than in a game where nobody sees you [A].
- It stays fair because the purchase changes how you look, not what you can do.

Each concept uses a different physical or social verb, and none is A or B.

---

## C1. Stunt Show: ragdoll launches judged by the lobby
**Fantasy:** "I'm the craziest stunt performer on the server, and everyone watches my launch."

**First 60 seconds:**
- Drop into an arena of 8–12 players. A 3-second tutorial: drag back, aim, release.
- Your ragdoll flies through a set piece (loops, fans, bouncy pads, breakable props).
- Mid-air, tilt to tuck or spread, and tap to grab a ledge. The landing is scored by physics: distance, spins, things broken, how it ends.
- Then you watch the next player, and the lobby taps 🔥 / 😂 / 😮.

**Core loop:** take a turn (about 10 s) → watch others (about 10 s each, with reactions) → round result (physics score + crowd reaction) → a new set piece each round. Rounds last about 3 min.

**Why players choose it over alternatives:**
- The ragdoll/fling cluster is large and fresh in the snapshot [E]: Hyper Realistic Ragdoll 80K (created 29 Oct 2026), Ragdoll Soccer 51K (Oct 2026), Ragdoll Prison 24K (Dec 2026), Fling Things 26K (since 2021).
- These appear to be sandboxes without a structured spotlight or audience [A, not played]. C1 adds **turns, an audience and a crowd score**: the "everyone watches me" moment that sandboxes lack [O].

**Return at 10 h:**
- master set pieces;
- stunt records per set piece;
- a stunt book: named combos discovered by physics, such as a "double-fan sling";
- friends' records to beat.

**Return at 100 h:**
- weekly set-piece rotations;
- a season of show "tours";
- your personal **stunt reel**: the best 3 replays, auto-saved and shown in the lobby;
- a show-host role: running private shows for friends.

**Purchase mechanisms (how money comes in):**
1. **Spotlight cosmetics:** suits, trails, landing poses, crowd-reaction effects. Their value scales with the number of viewers per turn (8–12) [A]. Sold directly at fixed prices, no randomness.
2. **Season tour track:** a free track plus a paid premium track. The premium track is cosmetic and **keeps its items after the season ends**, so there is no fake scarcity.
3. **Show hosting:** a Robux-priced subscription (creator gets 70% every month [E, PLATFORM_POLICY]) to run themed private shows with a custom set-piece order. Private servers are another option.
4. **Reel showcase:** a paid frame or stage for your saved replays. This is display ownership, the part of B's logic that survived the play checks.

**Fairness and policy:**
- The physics must be identical for every outfit: hitboxes and mass are normalised, and that is **tested** [A].
- Crowd reactions are emoji only, with no free text.
- Rating: ragdoll comedy should fit Minimal or Mild if there is no gore [A]. So the game can be in Select.

**Content and phone feasibility:**
- Roblox ships ragdoll physics. Set pieces are modular props, and one set piece is about one day of work [A].
- On a phone it is one drag and one tap.
- The risk is physics replication when 12 players watch a server-run ragdoll. Mitigation: the server simulates, and clients receive the replay [A].

**1–2 day greybox test (falsifiable):**
- Build 1 arena, 3 set pieces, turns and emoji reactions, no cosmetics. Test with 8 testers in 2 lobbies.
- **Kill if** under 60% voluntarily play a second round-set of 3 rounds, or reaction taps per watched turn average under 1 (nobody cares about watching) [P: company hypotheses].

---

## C2. Bumper League: a 3v3 physical team sport with clubs
**Fantasy:** "My crew and I are the best bumper team in the league."

**First 60 seconds:**
- Spawn as an inflatable bumper in a small arena with a giant ball.
- One thumb steers, and one button charges a bump: hold longer for a stronger, slower bump.
- Score by bumping the ball into the goal or bumping opponents out of the ring.
- Matches last 2–3 min.

**Core loop:** match → instant rematch or queue → a club point earned for your club → weekly club ladder.

**Why players choose it over alternatives:**
- Physical team sports are a live cluster in the snapshot [E]:
  - Volleyball Legends 51K (since Dec 2024, durable);
  - Ragdoll Soccer 51K, Illegal Soccer 28K, Turbo Soccer 21K, Practical Basketball 20K, Realistic Street Soccer 15K.
- Most copy a real sport [O]. C2's verb (charged bumping, knocking players out) gives everyone a contact moment every few seconds. In football-style games a 9-year-old often never touches the ball [A].

**Return at 10 h:**
- bump timing and angles;
- positions (goalie or bruiser by playstyle, not by paid stats);
- your club's weekly rank.

**Return at 100 h:**
- clubs with crests, a home pitch, rivalries and seasons;
- organised friend leagues;
- spectator replays of top club matches.

**Purchase mechanisms:**
1. **Club identity:** the club founder buys the crest and kit pack. Members buy kits in club colours. Spending is **social and repeated across the group** [A]. Clubs have no power.
2. **Goal celebrations and bump effects:** spotlight moments after every goal, which is watched by 6 players.
3. **Season pass:** cosmetic and permanent.
4. **Club subscription:** monthly for a club home pitch and custom friendly matches. Robux-priced, 70% every month [E, policy].

**Fairness and policy:**
- **No paid stats, abilities or "styles" with power.** Some sports games sell those [A, not verified this round], so this is an explicit G2 line.
- Club chat follows Roblox defaults. Club names come from presets or a filtered field [A].
- Rating: Minimal.

**Content and phone feasibility:**
- Low content per hour: matches replay from the system [A]. Arenas are simple geometry.
- One-thumb controls suit phones.
- The risk is netcode for contact physics with 6 players. Mitigation: server-authoritative bumps with short input lag compensation [A]. CL-004 should review.

**1–2 day greybox test:**
- Build 1 arena, bump physics, a 3v3 match with bots filling empty slots, and a pretend club tag.
- **Kill if** under 60% of testers ask for, or start, a third match on their own, or if they mostly report not touching the ball or an opponent in a match. The test logs contact events per player per minute, and kills if the median is under 4 [P].

---

## C3. Trick Pets: teach your pet tricks by hand, then show them off
**Fantasy:** "My pet knows tricks nobody else's does, because I taught it."

**First 60 seconds:**
- Choose (do not roll) one of 6 starter pets.
- Teach "sit" by drawing a downward swipe at the right moment while the pet tries. The pet's attempts start clumsy and improve with timed repetitions: training as a rhythm and gesture minigame.
- First trick learned in about 40 s. Then perform it on a small stage for the 2–3 players nearby, who tap reactions.

**Core loop:** train (gesture timing) → the pet's skill rises → combine tricks into a routine → perform at a show ring (spotlight, crowd reactions) → unlock harder tricks and props.

**Why players choose it over alternatives:**
- Pets are among the most durable spending interests on Roblox [E: Adopt Me 498K since 2017; Creatures of Sonaria 24K since 2020; Raise a Baby 19K, new]. But the leaders hand out pets **by chance** (eggs).
- C3 makes **the bond the skill**: what you taught is visible, and it is yours. That is something a random egg can't give [O].
- It also passes G1 cleanly, which the pet leaders don't [A: Adopt Me's eggs are random; not checked this round].

**Return at 10 h:**
- trick trees: about 30 tricks per pet type;
- routines;
- daily show rotations.

**Return at 100 h:**
- several pets with different trick trees;
- championship shows;
- a pet that visibly reflects your history: a trick ribbons display.

**Purchase mechanisms:**
1. **Pet species and breeds, sold directly at fixed prices.** Every species learns the same number of tricks, so a species is identity, not power [O]. This is the pet market without eggs.
2. **Show props and stage sets:** these make routines look different, not score higher. The audience judges by reaction, and props sit outside the trick score.
3. **Grooming and outfits** for pets.
4. **Subscription:** a "Trainer's Club" with a monthly cosmetic pet item plus private show hosting.

**Fairness and policy:**
- Tricks are earned by training only. No "skip training" purchase: that would be paid power in a skill game.
- Shows score skill; reactions are separate.
- No trading at launch, which avoids scams and duplication.
- Rating: Minimal. Strong fit for Select.

**Content and phone feasibility:**
- Each new species needs a rig plus trick animations. That is the main content cost [A]. Reuse one rig per body type: about 4 rigs with many skins.
- Gesture input suits touch screens.

**1–2 day greybox test:**
- Build 1 pet (a box-dog), 3 tricks with gesture training, and a stage with emoji reactions. 8 testers.
- **Kill if** under 50% voluntarily teach the third trick, or testers rate "teaching" as a chore and not fun (a one-question 1–5 rating, median under 3) [P].

---

## My view of the three [O]
- **Strongest monetization structure: C3.** The pet-identity market without randomness. C1 is next, with spotlight cosmetics. C2 is third: club spending is social but more niche.
- **Strongest fresh demand signal: C1** (the ragdoll cluster created Oct–Dec 2026) [E, snapshot]. **C2** has a durable leader in Volleyball Legends [E].
- **Biggest risk:**
  - C1: novelty decay, like the fling and ragdoll fads.
  - C2: contact netcode, and a sports niche.
  - C3: training may feel like a chore, and pets need animation content.
- **None of these is proven.** The greybox tests above are cheap enough to find out. The step-3 route to 80M follows after the challenges, for the concepts that survive.
