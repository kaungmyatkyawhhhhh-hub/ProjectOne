---
date: 2026-12-06
tags: [gymarc, christmas, design, liveops, event]
---
# GYM ARC: WINTER LIFTS, the great Christmas event (design, 6 Dec)

**Why:** owner 6 Dec: the event "feels like a SIDE-SIDE quest". Study: [[2026-12-06 GYM ARC - Great Christmas event study]].
**The one rule from the study:** the event is a winter layer ON lifting, not next to it. Every rep in every gym is event progress you can see.
**Simple beats complex (owner 4 Dec):** no new currency, no new window, no new trip. We re-use Candy Canes, the CHRISTMAS window, the Advent calendar, the Mega Gift Lift, the Cane Shop and the decor, and make them ONE event.

## The event in one breath (what a kid hears)
"It's WINTER LIFTS! Every lift gives you Candy Canes. When the BLIZZARD hits, every lift gives 3x. Lift the MEGA GIFT with everyone. Get 750 canes for the FROST TITAN body before 7 Jan."

## The 6 parts (each pattern from the study)
| Study pattern | WINTER LIFTS part | Built today? | Change |
|---|---|---|---|
| 1. Event on the core loop | **Every rep earns Candy Canes** you can see: a cane pops off the bar every ~20 reps and flies to the XMAS tile | +1 per 60 reps (one cane every ~1.5 min, a kid never notices) | **Phase 1:** +1 per 20 reps (~120-150 an hour of lifting) |
| 2. World changes where you are + 6. timed server burst | **BLIZZARD** every 10 min in EVERY gym: snow blows across the screen for 60 s, a top banner "BLIZZARD! 3x CANDY CANES 0:45", wind sound; every rep pays 3x (a cane every ~7 reps). Halfway between two Mega Gifts (so every 5 min something happens) | decor + music in all gyms (worker winter-lifts) | **Phase 1:** new BlizzardService + client snow + banner |
| 3. One currency + one meter | Candy Canes on the XMAS tile (exists) + **the next reward line**: "FROST TITAN 320 / 750" on the explainer and the Rewards cards | count on the tile, prices on cards | **Phase 1:** progress bar on every Rewards card; **Phase 2:** goal chip on the HUD after the tutorial |
| 4. One showpiece at the top of a ladder | Santa Hat 40 → Gingerbread 200 → **FROST TITAN 750** (statue already spins in the Yard) | yes (3 items) | **Phase 2:** 3 more ladder items between (Candy Cane plates 120, Frost aura 400, Elf trainer 1,100: the owner's "limited grind" ask), all "LIMITED 2026" |
| 5. Advent calendar ends in the big gift | 24 days, day 24 = Frost Titan free, missed days stay claimable | yes | keep; explainer says "Day 24 = FROST TITAN FREE" |
| 7. Server goal together | MEGA GIFT LIFT every 10 min (Yard) | yes | **Phase 2:** first Mega Gift each day +25 (exists); **Phase 3:** global "SANTA'S SLEIGH" meter (all servers, MemoryStore): every cane earned anywhere fills it, milestones unlock 2x-cane BLIZZARDS for everyone |
| 8. Countdown | "ENDS IN 31 DAYS" on the explainer + window | ends line in the window | **Phase 1:** on the explainer |
| one screen that explains | **WINTER LIFTS card**: shown ONCE per player after the tutorial (never on a machine), 3 picture rows + the Frost Titan + ends date, button LET'S LIFT; again from a "HOW" button in the CHRISTMAS window | none | **Phase 1** (Kit.Modal, existing card pieces) |
| 9. Christmas Day surprise | 25 Dec: all-day BLIZZARD (3x) + a Frost Giant arm-wrestle NPC in the Yard | no | **Phase 3** |

## Numbers (Phase 1)
- `Advent.RepsPerCane` 60 → **15** (kid sims). ~1 rep/s with walking and breaks ≈ 3 canes a minute ≈ 150-180 an hour of lifting, more in Blizzards and with golden canes. Frost Titan 750 ≈ 4 hours (≈ 1-2 weeks of normal play; 18 days before the free day-24 one). Santa Hat 40 ≈ the first 10-15 minutes. Gingerbread 200 ≈ day 2. Phase 2's BLIZZARD CROWN 1,500 = the grind-only top.
- `Advent.FirstLiftCanes = 5` (the first rep of each session pops 5 canes at once). `Advent.Golden = { Chance = 1/25, BlizzardChance = 1/8, Canes = 10 }` (not paid, no Robux: a bonus pop).
- `Advent.Blizzard = { Every = 600, FirstAfter = 420, Length = 60, Mult = 3, Gains = 1.5 }`: it sits in the middle of each idle stretch of the Mega Gift (the gift's rounds drift with their length, so the Blizzard follows the gift, not a fixed clock); with no gift running, every 10 min. In a Blizzard a rep counts 3 (a cane every 5 reps) and EXP is x1.5 for everyone (BoostService global).
- Holiday Pass x2 and Rush Hour x1.5 stay. `Xmas_CaneMult` (Creator Hub) stays.
- No Robux in the event's core: nothing is skippable with Robux except the cane packs that already exist (shown only in the window). No FOMO words: "Ends 7 Jan" is a plain date.

## Kid checks (study → design → sims)
### Kid focus group (ChatGPT, 6 kids: Maya 11 PS99/GaG, Leo 12 Bee Swarm, Jayden 10 Brainrot/Blox Fruits, Ava 9 Adopt Me, Noah 8 cheap Android, Lily 9 Brookhaven/DTI)
| Round | Pitched | Votes | Main objections |
|---|---|---|---|
| live event | calendar, canes 1/60, Yard shop, Mega Gift | 1/6 | — |
| 1 | first plan (1/20, Blizzard, explainer, bars) | 3/6 | Maya: "750 canes for ONE skin, and it's free on day 24 anyway"; Noah: "twenty taps before anything happens", "if snow lags my phone I leave"; Jayden: "does the blizzard DO anything?"; Leo: "does it make me stronger?"; Lily: "everyone gets Frost Titan free, not special" |
| 2 | + first lift = +5 canes at once; golden cane 1/25 (1/8 in a Blizzard) = 10; Blizzard also +50% EXP; canes kept forever; Frost Titan bought = 18 days early; grind-only BLIZZARD CROWN 1,500 (next update); Mega Gift random presents with odds (next); Frost Giant on Christmas Day | **tonight 4/6, full plan 6/6** | Noah: "can I see when the next blizzard is?"; Lily: "the golden pop better look expensive"; Maya: "I can't see the crown yet"; Jayden/Lily wait for crown + giant |
**Acceptance tests from the kids:** canes start in the first 10 s; the next Blizzard time is visible; snow doesn't lag a cheap phone; the golden cane looks like a real reward; Blizzard gives real strength (EXP); the crown and Mega Gift presents must ship next (a kid judges what's live tonight).

### Impatient kid (Python, `Calc/winter_lifts_kidsims.py`, 3,000 returning kids, patience lognormal median ~30 s of no EVENT feedback)
| Version | still feels the event at 60 s | 180 s | 300 s | 600 s | longest gap (5 min) |
|---|---|---|---|---|---|
| A live (1 cane / 60 reps) | 10% | 0 | 0 | 0 | 29 s |
| B 1 / 20 reps | 52 | 8 | 1 | 0 | 20 s |
| C + Blizzard 3x | 56 | 12 | 3 | 0 | 20 s |
| D + first lift +5 | 62 | 13 | 3 | 0 | 20 s |
| E + golden canes | 64 | 16 | 4 | 0 | 19 s |
| F + explainer once | 75 | 16 | 4 | 0 | 20 s |
| **H + a cane bar on the XMAS tile that fills every rep** | 95 | 82 | 68 | 29 | 21 s |
| **I H + 1 cane / 15 reps** | **98** | **98** | **97** | **75** | 16 s |
Finding: single pops every 20 s are not enough on their own; a bar that moves on EVERY rep (the "about to fill" effect) is the biggest lever, then the faster rate. **Chosen: version I** (RepsPerCane 15, the cane bar on the XMAS tile). It's a model of the event layer only (the base game's rep juice is the same in every version); the real check is the Xmas funnel + canes per session after the update.

### Overstimulated kid (same file, 2,000 kids, ages 7-12)
Version F/G: 0.0 s overload per 10 min, KEY missed 0-0.1%, no collisions: the Mega Gift card and the Blizzard chip are 5 min apart, cane flies are small, the explainer waits for 10 calm seconds off the machine. Rules kept: the Blizzard chip holds the top lane (TopClaim, steps aside for moments and windows), no screen flash at the start (gust + bells only), golden pops ≤ 1 per ~2 min.

### What changed because of the kids
RepsPerCane 20 → **15**; **first lift +5**; **golden canes** (1/25, 1/8 in a Blizzard, 10 canes, gold burst); **+50% EXP in a Blizzard**; **"BLIZZARD SOON 0:15" warning** in the chip; **cane bar** on the XMAS tile; light snow (45 flakes/s, 15 on Reduced Motion); grind-only **BLIZZARD CROWN** moved to phase 2 top.

## Build plan
**Phase 1 (this session, biggest impact):**
1. RepsPerCane 15, first lift +5, golden canes, Blizzard reps count 3 (`AdventService.OnRep`); the player attribute `CaneRing` (0-1) drives a cane bar on the XMAS tile.
2. `BlizzardService` (server): schedule from `Advent.Blizzard`, ReplicatedStorage attributes `BlizzardEnds` / `BlizzardNext`; Studio `FastEvents` = first after 20 s, every 90 s.
3. `BlizzardClient`: snow blowing past the camera (one emitter, 45/s; Reduced Motion 15/s), a top chip (kit `hud_box`, snowflake tile, gold timer) that says BLIZZARD SOON 0:15 then BLIZZARD! 0:45 · 3x CANDY CANES · +50% EXP, gust + bells; holds the top lane via UIBus.TopClaim.
4. WINTER LIFTS explainer card (Kit.Modal) once after the tutorial + a HOW button in the CHRISTMAS window; progress bars on the Rewards cards.
5. Test at 844x390 in Play: a full Blizzard, canes popping, explainer, 0 new errors.
**Phase 2 (next):** 3 more ladder items (owner's limited grind list), HUD goal chip, weekly wave: each Saturday one new item turns on (12 / 19 Dec).
**Phase 3:** SANTA'S SLEIGH global meter; Christmas Day all-day Blizzard + Frost Giant; New Year end show.

## Built (phase 1, saved v2835, 6 Dec, not published)
All 5 phase-1 steps built and tested in Play at 844x390 (see [[Decisions]] 6 Dec ~17:40). Fixed during the test: explainer hero layout on phones, HOW? moved to the tab row (it covered a cane pack), snow flakes moved under the gym roofs and made soft/round. Open: snowflake icon (cane picture stands in), golden cane seen on screen, real 20-min timing, real-phone FPS.

## Blind kid check (7 Dec, owner correction: "an average new noob player wouldnt even know what canes are")
The 6 Dec focus group was told what canes are, so it couldn't find this. Re-run BLIND (ChatGPT temporary chats, nothing explained, only the screen second by second with its exact text). Kids: Mia 8 (first time in a gym game, Brookhaven, cheap Android), Noah 8 (cheap phone, bored in 10 s), Ava 9 (Adopt Me), Jayden 10 (Blox Fruits / Brainrot), Maya 11 (PS99 / Grow a Garden).
| Round | What was on screen | Understood | Keep playing | Main "don't know" |
|---|---|---|---|---|
| 1, v2835 as built | canes fly to XMAS during the tutorial, tile turns into a cane + 5, thin red bar, no words | earning 5/5, the bar 1/5, the +5 0/5, **why canes matter 0/5** | — | "what do I do with my candies?", "why did five turn into one?", "does candy make me stronger?", "what's the reward?" |
| 2, the fix pitched | no canes in the tutorial; first lift after it = a **CANDY CANES!** card (+5 FIRST LIFT BONUS, lift = canes / full bar = 1 cane, trade for rewards, Santa Hat 5/40 + Frost Titan 5/750 with bars, tap to continue); the goal + bar at the top | counter 5/5, bar 5/5, cane flies 5/5, goals 5/5 | **4/5** | where do I trade (Mia, Ava), Frost Titan = power or looks? (Jayden), Christmas starts at 3 min (Noah), "how many lifts per cane?" (Maya) |
| 3, Blizzard + golden, blind | BLIZZARD SOON / Get on a machine: 3x Candy Canes! 0:15, then BLIZZARD! LIFT NOW, snow, GOLDEN CANE! +10 CANDY CANES | warning + boost 5/5, golden 5/5 | **5/5** | "when's the next one?" (Noah, Maya, Mia: "did I do something wrong?"), golden odds (Maya), what's EXP (Mia) |

**Fixed in the game, not the pitch:** no canes before the tutorial ends; the CANDY CANES! card on the first cane (replaces the WINTER LIFTS card popping by itself; HOW? still opens it); the XMAS tile shows the goal (canes / next reward's price + its picture) and a gold "!" when you can trade; card row "Tap the XMAS button at the top" (where to trade); "FROST TITAN SKIN" (looks, honest); "Full bar = 1 cane"; Blizzard end says "BLIZZARD OVER · next in 9:00"; golden odds on the HOW? card (1 in 25, 1 in 8 in a Blizzard); "+5 FIRST LIFT BONUS" words on later sessions' +5.
**Left:** Noah's "3 minutes before Christmas" is the tutorial's length (not this event): a tutorial task. Mia's "what's EXP" is game-wide.
**Sims after the fix (`Calc/winter_lifts_kidsims.py` version J):** impatient 99/99/99/97% still feel the event at 60/180/300/600 s (I was 98/98/97/75); overstimulated 0.0 s overload, key missed 0.2%, no collisions (the card replaces the 10-s explainer, flash off, flies merged).

## Phase 2 built (7 Dec, saved v2870, not published)
- The Blizzard Climb (400 / 1,500 / 3,000), the Star Present sink (100, odds shown), the Blizzard Crown.
- Climb pictures preloaded.
- The WINTER GOAL card in the right column (on top when a trade is READY).
- The snowflake icon.

**Saturday waves (planned):**

| Sat | Item | Price |
|---|---|---|
| 12 Dec | Candy Cane Aura | 800 |
| 19 Dec | Elf Trainer | 900 |
| 26 Dec | Frost Giant SKIN (was a title; 8 Dec) | free (Christmas Day phase 3) |
| 2 Jan | Sparkler Dumbbells GEAR (was a title; 8 Dec) | 300 |

- They live in one SATURDAY tab.
- The ladder + waves = 7,890 canes. A median free regular earns ~8,890 by 7 Jan ([[Decisions]] 7 Dec phase 2 rest).
