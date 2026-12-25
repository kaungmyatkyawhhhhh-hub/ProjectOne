---
tags: [brain, method]
created: 2026-11-09
---
# Impatient kid simulation

**Owner's words:** "run an simulation as an impatient kid and keep improving the first 60 seconds until they stay engaged without getting bored of the game" (9 Nov)
**Use when:** checking or fixing the first minutes of any game; "players quit early"; before every launch (it's in the [[Launch gate]]).
**Skill:** impatient-kid-sim

## Steps
1. Read the LIVE game in Studio (config, tutorial, start values, timers, server gates), never the plan.
2. Model kids: follow the arrow, else tap the cheapest green button; reaction 0.6-2.2 s (+3-6 s to walk to a pad); a boredom meter that fills when nothing happens and empties on rewards (NEW things count most, repeats wear off); patience median 11 s, also test 7 s and 16 s.
3. Run 1,500-3,000 kids per version; measure stay % at 15/30/60/120/180/300 s, time to first buy, longest dead stretch.
4. Change ONE thing per version (starting gift, cheaper first items, early discounts, earlier tap events...). Keep only what moves the numbers. Check the first big moment doesn't move.
5. Goal: 100% past 60 s, something to do every ~3 s in the first 30 s, ~95% at 5 min.
6. Save the note + a Claude Code prompt (config values) + the code in the game's `Calc` folder.

## Tools
- Python; reference code `Roblox Playbook/Tools/kid_sims/kidsim.py` + `variants.py`.

## Used on
- 2026-11-09 Galaxy: live 80% stay 60 s → 100% (5 changes) → [[2026-11-09 Galaxy Incremental - Impatient kid simulation + first 60 seconds fix]]

- 2026-11-09 MEGA BITE map (design stage, planned numbers): 5-min stay 0% (DEVOUR-like map) → 83% (11 versions; empty swims were the killer) → [[2026-11-09 MEGA BITE - Map plan + kid simulations]]

- 2026-11-09 Galaxy Sat 21 update (crew heists, jetpack, Forge rolls): physics + human timing (reaction, Hick's-law choice, Fitts' aiming, thumbstick speed, AFK odds) for 3 kid types → 9 config changes (tackle loop 5.9 → 0.5 per duel, gather 50% → 99%) → [[2026-11-09 Galaxy Incremental - Sat 21 balance sim (physics + human timing)]]

- 2026-11-24 City Legends first 5 minutes (driving game, live numbers): stay 5 min 3% → 70% (guide: job taken for you + arrow + nearest first drop + next goal + extra delivery time below level 5) → [[City Legends/2026-11-24 First 5 minutes for new players]]

- 2026-12-26 Myanmar City, the tutorial rebuilt as a drive: 5-min stay 20% as first built → 68% (one more parcel, straight ahead, and the job stays on) → [[City Legends/2026-12-25 First minute - playable tutorial]]

## Learned
- 26 Dec (Myanmar City): a brilliant first 25 seconds hid that NOTHING came after them. Run the sim on the full 5 minutes before calling a tutorial finished, and always put the old live version in the same table.
- 24 Nov (City Legends): in a driving game the driving itself is the "tap": model it as a slow boredom rate (0.2-0.35/s), not zero; model the LOOP after the first reward (the job keeps pointing to the next dispatch) or every version collapses at 2 min; and replace the sim's guessed waits with the Play test's measured ones (car out after CLAIM was 6.7 s, the sim guessed 2-4). The Play test found 6 things the sim can't see (hint over the sign it names, toast spam, a card on the pedals): always Play-test the guide at phone size after the sim.
- 9 Nov (balance sim): simulate the KID, not only the maths: reaction time and phones' slower thumbs decided the tackle race (PC re-grab 1 s beat the 1.5 s wait), and AFK kids, not seconds, made the gather fail.
- Read the server code, not just the config: the "no comets in tutorial steps 1-5" gate was the hidden cause.
- It's a model: confirm with the real onboarding funnel after publishing.
- 9 Nov, after building F in Studio: `py variants.py` (run from the Calc folder, not `-I`: it imports kidsim) reproduced 100% stay 60 s / 95% at 5 min.
- 2026-11-11 Stomp Evolution, at DESIGN stage on plan numbers (no build): 74% → 100% stay 5 min; the fix was more NEW things (8 evolves, pads on the street), not a faster first second → [[TITAN ARC/2026-11-11 Stomp Evolution - Three kid simulations (impatient, quality nerd, debate)]]
- Learned 11 Nov: a pacing bot's times are too fast for kids (first evolve 57 s for the bot, 97 s for a kid at 1.25-1.7x). And when the core action is instant (a stomp every 2 s), measure the longest stretch with nothing NEW, not the gap between actions.
