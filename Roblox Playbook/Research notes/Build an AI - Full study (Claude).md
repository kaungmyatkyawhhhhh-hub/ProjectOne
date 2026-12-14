---
tags: [roblox, reference-study, game-design, fix-a-bot]
created: 2026-12-14
---
# Build an AI - Full study (Claude, 14 Dec 2026)

Source: [ItsChalls full guide](https://www.youtube.com/watch?v=zXQOIaiLmcA) (8:04, uploaded 9 Dec 2026, about 14k views). Watched as contact sheets at one frame per 2 s plus sharp frames of key screens. The narration was transcribed afterwards (Whisper, on CPU). It adds a few facts: the first training run takes about 40 s; the narrator closes the garage door "so people don't look in and rob us"; he walks into other players' bases while training runs; and he calls memory the part "AI primarily uses". Game sounds and music aren't covered. Codex's earlier note: [[Build an AI - Reference study]] (it also has my computer/store section).

## The loop in one line
Build a PC from parts → train your AI on it (a timer you can walk away from) → it's tested and graded, and the grade sets your $/min → buy better parts on the store website → they arrive as boxes you carry in and install → train the next generation → hire the electrician for more power → buy a bigger place → more rigs.

## First 90 seconds (tutorial)
- First person, inside a warm wooden garage with pegboard tools, a desk, a monitor, a PC case and shelves. You start with $150.
- **One sticky-note task at a time**, top right, in a yellow paper style: title, a "1 of 2" counter with a bar, one line to do ("Pick up the processor"), one line on how ("Aim at the processor, then Click"). Done steps get a tick and strike-through.
- **Click prompt at the aim point:** a small dark tag next to the object with the key and the verb ("Click Pick up"). When holding something, the tag lists several options (Plug in / Drop / Rotate).
- Steps are physical: put the processor in the case, cooler, memory, drive, power supply. Then open the garage door; packages arrive; carry the boxes in and open them (the part pops out); flatten the empty box (E) and drop it in the recycling bin by the door; plug the power cable into the wall socket and the blue network cable into the router; press the power button. The PC case lights up.
- Every part is a recognisable real object. Nothing is abstract.

## Training (the core wait)
- Use the computer → the Terminal app. It says what this run gives: "GEN 0 Autocomplete, Smarts 0 to 100, about 1 min on your 1 TF of compute". Press "WAKE IT UP".
- The training screen has a Smarts number climbing with a mini line graph ("Was 0. This run ends at 100"), stat bars (Talk, Homework; a locked "Code" says it "arrives with Gen 3"), a countdown "DONE IN 0:53", and a **next rival** ("Repeat Pete, 109 Smarts to go").
- Orange callout boxes with arrows teach: "Your model is training. It keeps going while you are away" and "Leave the computer →" pointing at Close.
- On the left, the model types funny broken answers to fake users (e.g. "SK8R_POTATO: how do i make toast"). The answers get better each generation. This is the personality and the joke engine.
- **The world screen mirrors it:** the monitor on the desk shows the big Smarts number and "DONE IN 0:09" / "FINAL STRETCH 1:13" / "TEST IN 5:55" in huge text, so you can watch it from across the room.
- The HUD top centre shows Smarts, a progress bar labelled with the current step ("Start the Gen 1 run on the computer"), and a **rank (#22)**.

## The test (the payoff)
- When training ends, the model takes **5 questions from fake users**, each shown as PASS (green) or FAIL (red), e.g. "4 of 5". Then a **letter grade** (A) in a big box, "+500 this run (+40 from the A)", and stat gains ("+2 from the A").
- **The grade sets income:** "Pays $27.50 per TF of compute (a B pays $25)".
- **Leaderboard:** "#19, up 3 places", rival bubbles, "Captain Guess is 101 Smarts ahead. Gen 2 gets you past." It's always one clear next goal.
- **Ship the model:** a "NEW GENERATION" reveal plays on the screen: a glowing smiley mascot in a ring of light, the name CHATTERBOX and "Full sentences, confidently wrong". The text "Gen 1 shipped: Chatterbox. You know the basics now. The rest is up to you." marks the end of the tutorial.

## Things going wrong (light failure)
- Mid-run, the blue network cable pops loose: the monitor turns yellow "PLUG THE BLUE CORD BACK IN", the task note says "The network cable popped out", and the narrator says to keep an eye on it. You walk over and plug it back in.
- Power is limited by circuits: the HUD shows "POWER 180 / 3,600 W" split per circuit ("Bench wall", "Shelf wall"). A breaker box on the wall, a whiteboard explaining "Garage net: circuit 1 = bench, circuit 2 = shelf, 1800W max each", and the narrator warns not to trip your outlets.
- Failures are small, visible and fixed with your hands, never game over.

## The computer (see the reference study for detail)
A desktop of app tiles: Terminal (train), Browser (RIGSTOCK store), Property (LINTEL listings), Electrician (Brightwire Electric), My rigs, Top models, Access (friends can help), Interiors (looks for the next place), plus a clock, cash and $/min. Store cards have stat chips, "needs" chips, locked reasons and a deliveries tracker. Orders land on a driveway pad in 20-60 s.

## Upgrades and the money ladder
- Prices seen: GPUs $120 / $600 / $2,500 / $9,000 / $30,000 / $120,000. RAM $25 / $60 / $140 / $320. Power supplies $30-$420. Electrician: extra outlet $300, third circuit $2,500, heavy circuit $6,000. Loft apartment $25,000. Small warehouse $750k, big warehouse about $35M (owner's notes).
- Income seen: $7.50/min (Gen 0) → $30/min → $110/min with better parts and an A grade.
- Unlock rules are spelled out on every card ("Unlocks at Gen 1: Chatterbox", "Unlocks in the apartment", "fits a rack node").

## World and social
- Night city street with neighbours' garages and warehouses. Every player's base is visible and labelled ("BIG TIM'S GARAGE", "DRAVEN2033'S BIG WAREHOUSE"). You can walk in and visit ("VISITING BIG TIM'S GARAGE").
- Late game is a cyan-lit server warehouse with rows of racks: aspirational, seen early by visiting others.
- The Access app lets friends help.

## Monetisation seen
- Starter Pack (99 R$: "A gaming card, the supply and RAM to run it, and $3,000") on a poster in the garage.
- 2x Compute (299 R$) poster.
- Paid cosmetic fit-outs for properties (99 R$ each).
- Owner noted earlier: double offline earnings on return (99 R$).

## Why it works (for kids)
1. Real objects and a real-feeling computer: nothing to learn that kids don't already know (boxes, plugs, websites, a power button).
2. One task at a time, with the how in one line, and orange arrows on screen.
3. Waiting is made watchable: big countdown on the world monitor, funny model answers, a rival to beat.
4. Every run ends in a test with a grade, a rank change and money. That's a reveal moment every few minutes.
5. Visible next places (neighbours' warehouses) give a long-term goal on day one.
6. Small fixable problems (a loose cable) keep you checking in.

## What Fix a Bot should take (my recommendations)
1. **A sticky-note task card** (one step, how-to line, "1 of 3") instead of only the 2-4 word pill. Real art in the art pass.
2. **Click tags at the aim point** with verbs, like now, but show several verbs when holding something.
3. **Delivered boxes you carry and open**, and a recycling bin for the empty box: the hands-on buying moment.
4. **Each repaired bot gets a short test with PASS/FAIL ticks and a grade** that sets the pay ("A pays $60, B pays $40"). That's our version of the training test, and it adds skill to the repair queue.
5. **A rival / leaderboard line** ("Rusty Repairs is $120 ahead") for one clear next target.
6. **Loose-cable style problems** on running bots (a route bot breaks down mid-route and smokes until you fix it).
7. **Visible neighbour shops** on the street for the long-term goal.
8. **The world monitor shows the big number** (cash per minute, bots fixed today) so the room tells the story.
