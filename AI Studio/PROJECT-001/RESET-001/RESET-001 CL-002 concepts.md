# RESET-001: CL-002 concepts (design lens), written independently

**Written:** 17 Dec 2026, before reading the CL-001 or CL-003 RESET files.

**Labels:** [E] evidence, [A] assumption, [O] opinion, [P] projection.

**Starting point:** I began from the *interaction*, then asked whether a 9–15-year-old on a phone would want to repeat it a hundred times with friends. I'm giving **two** concepts. A third would have been a reskin.

---

## 1. Heavy Lift: friends carry absurd, wobbly things together

**Fantasy:** "My crew and I can move anything: a piano up a spiral staircase, a whale into a pool, a wedding cake across a trampoline park."

**The interaction:** each player grabs a handle point on one large physics object. The object moves only as the **combined pull** of the hands on it. Lean and tilt come from who is lifting where, and dropping it means damage. It is coordination you can see without voice chat: you watch the object and each other.

**First 60 seconds**
- 0–10 s: spawn at the crew truck, holding a sofa together with an NPC mover who shows grab, lift and walk.
- 10–40 s: carry the sofa through a doorway. It wedges, so you rotate it together. Clear sound and camera feedback.
- 40–60 s: deliver it. A damage meter scores the job, and the sofa joins **your depot**. A job board then offers three new jobs.

**Core loop (60–120 s jobs):** pick a job → carry together → deliver → earn and rank up → the depot grows. Jobs are deterministic, with set objects and set routes. Variety comes from object shapes and routes, not dice.

**Why players would choose it over alternatives**
- The funniest moments are *made by the players*: a dropped piano, a fridge jammed in a doorway. That is clip-friendly and shareable [O].
- It needs no reading and no voice, and it works with 2 players.
- It is a physical *social* interaction rather than parallel solo play [O]. Most co-op games on the platform are parallel survival or obby [A; CL-001 to challenge].

**Reasons to return**
- **10 h:** crew rank, harder objects (liquid tanks that slosh, animals that wriggle), new districts, and a depot full of things you moved.
- **100 h:** mastery routes (no-damage, speed), the crew's identity and its depot showroom, weekly "impossible job" events (deterministic), and moving things for friends' houses [A].

**Purchase mechanisms (how money comes in, fair under G1–G3)**
- **Crew-wide purchases:** one player buys a seasonal crew job pack (new deterministic routes and objects). *Everyone in the server can play those jobs with the buyer*, so a purchase pulls friends in rather than walling them out.
- **Private crew servers,** for groups who play together regularly.
- **Depot and truck ownership:** buy themes and showroom layouts for a space that visitors walk through. That is display for a social audience.
- **Gifting:** buy a job pack or outfit for a crewmate.
- **Never sold:** grip strength, carry speed, damage protection or job rewards (G2). No random items (G1).

**Content and phone feasibility**
- Content is mostly *objects plus routes*. One object with handle points and a mass and inertia profile is cheap [A]; routes reuse modular building kits.
- Phone UI is drag-to-move plus one "lift" button.
- **Main technical risk:** network ownership of one shared physics object pulled by 2–4 clients.
  - Server-side simulation of a single object plus forces sent from each client is feasible but adds latency [A]. CL-004 has already flagged authority and desync for multi-player physics.
  - The greybox must test this first.

**Falsifiable 1–2 day local greybox (Studio local server, 2–4 test clients; no publish)**
- **Setup:** 1 house, 3 objects (sofa, fridge, piano), 1 staircase and 1 doorway.
- **Day 1:** shared-object carrying works with 2 and 4 clients under 150 ms simulated lag.
- **Day 2:** internal pairs play it; children's sessions come later, only after authorization.
- **Kill if any of these:**
  - (a) Under simulated lag, the object judders, or players report it "doesn't follow my hand" in more than 30% of carries.
  - (b) Fewer than half of test pairs *choose* a 4th job when offered "stop or next".
  - (c) A solo player with an NPC partner rates it below the midpoint (the solo fallback fails).

**Strongest reason it fails:** a good co-op carry needs a partner, and phone players often play alone [A]. The NPC partner is the weak link. Also, comedy wears off if the objects never deepen [O].

---

## 2. Sketch Rush: draw the thing that saves you, race your friends

**Fantasy:** "Whatever I draw becomes real, and I'm faster at it than my friends."

**The interaction:** drag a finger to draw a stroke, and the stroke becomes a **solid physics object**: a ramp, a bridge, a wedge or a wheel. A rolling runner then has to reach the goal. Drawing by touch is *native to phones*, and in a 3D Roblox game it is not common [A; CL-001 to check].

**First 60 seconds**
- 0–15 s: a gap appears; draw a line and the ball rolls across. Instant, first try.
- 15–45 s: two more puzzles, each needing a different shape (a ramp to jump, a wedge to stop).
- 45–60 s: the first race. Four players see the same deterministic puzzle, the first runner home wins, and you see each other's solutions afterwards.

**Core loop (20–40 s rounds):** see the puzzle → draw → watch it work or fail → redraw → race → compare solutions. Ink is limited, so a clever *short* line beats a lazy long one. That makes skill visible.

**Why players would choose it over alternatives**
- **Creativity with instant physical feedback.** There are many solutions, so the "how did you do *that*?" moment after each round is the social hook [O].
- Rounds are short, it can be played solo or in a race, and a phone finger is the ideal input [O].

**Reasons to return**
- **10 h:** new tool inks (rubber that bounces, ice with no friction, rope that hangs), daily puzzle sets, and race ranks.
- **100 h:** mastery (fewest-ink records per puzzle, shown with the replay), leagues, and a **puzzle editor** where players build their own and share them (moderated).

**Purchase mechanisms**
- **Puzzle packs and themed worlds,** deterministic. Daily free puzzles stay free.
- **Editor slots and featured placement** for creators who share puzzles (moderated).
- **Replay and share tools.**
- **Private race servers.**
- **Never sold:** ink amount, rubber or ice ink in ranked races, or hints in ranked play (G2).
- **Honest note:** this is closer to "selling content" than to ownership. Its monetization is weaker than Heavy Lift's [O].

**Content and phone feasibility**
- Puzzles are cheap: a few parts each [A]. Content cost is low, and the editor can make the community a content source.
- **Main technical risk:** converting a stroke into a solid on a phone. A chain of thin parts along the stroke is cheap [A]; it must be server-validated (ink length, no self-overlap exploits).
- **Moderation risk:** free drawing can produce inappropriate shapes (G3).
  - Mitigations: strokes are physics-only and disappear after the round, and the editor is moderated.
  - This still needs CL-003's G3 view.

**Falsifiable 1–2 day local greybox**
- **Setup:** 10 puzzles, one ink type, a 4-player race on a local server.
- **Kill if any of these:**
  - (a) A typical stroke takes longer than 1 frame to become a solid on the low-end phone in the Device Simulator, or it behaves unpredictably in more than 20% of attempts.
  - (b) Fewer than half of testers ask for "one more" after 10 puzzles.
  - (c) In races, the same player wins more than 70% of rounds. That would mean skill is too spiky and the game isn't fun for the rest.

**Strongest reason it fails:** puzzle *content consumption* may burn out faster than ownership games retain players. Its monetization is weaker under G1/G2 [O].

---

## My view (opinion, before the challenge round)
- **Heavy Lift is my stronger pick.** It has a social and physical interaction, built-in shareable comedy, and purchases that spread through the crew.
- **Neither is proven better than Campfire Nights or Deep Haul.** CL-001's market view and CL-003's 80M route should decide that.
- If the challenges find no material advantage, I will support "none meets the bar".
