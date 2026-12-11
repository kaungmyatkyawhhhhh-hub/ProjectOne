---
date: 2026-12-10
tags: [gymarc, retention, ccu, study, founder]
status: study (offline only: vault notes + public Roblox API + Roblox docs; no Studio, no Play)
---
# Boredom + 1k CCU study (10 Dec 2026)

**Owner asked:** "find what can fix the boredom and does the long grind still makes people play game and can we get 1k ccu+ with our game loop"

**Sources:**
- Vault data:
  - [[Data - 8 Dec (after v2780)]]
  - [[2026-12-09 Growth levers - data check]]
  - [[2026-12-07 GYM ARC - Playtime study]]
  - [[2026-12-07 GYM ARC - Benchmarks vs top games (owner numbers)]]
  - [[2026-12-09 After Hall of Fame - why it's tiring and the fix]]
  - [[2026-12-09 Competitor - Winter Arc (Hypertrophy Studios)]]
  - [[2026-11-30 GYM ARC - Rivals study (Silver's Gym, Gym Star, Muscle Legends)]]
  - [[Research/2026-12-09 Gym games played - HUD, reps, bodies, store, rebirth]]
- Public Roblox API, read 9 Dec 22:39 UTC.
- Roblox Discovery docs and the June 2026 newsroom post.

**Not used:** no code was read; Studio was not touched.

## Short answers
- **Is the long grind fine?** Yes. Every gym game above 700 players is LONGER than ours. Arm Wrestle Sim says "Built for long-term grinders" and runs 29 worlds; Muscle Legends players do 22k-62k rebirths. Kids don't quit because the grind is long. They quit when **nothing new happens for 5+ minutes** and **nothing happens with other players**. Our grind has both gaps.
- **Can we get 1k CCU?** Not with today's numbers: we would need about 100x the player-minutes we have now. It's possible in the genre: Gym Monster was made 11 days after us and has 2,535 players. But it only comes from Roblox's Home recommendations, and those reward per-player numbers (first 3 minutes, D1, days 2-7, playtime per player, playing with friends). Ads don't count for ranking. Fix those numbers first; then traffic follows.

## 1. Boredom map of our loop (live v3532)
"Reward" = something the kid can feel or see: a new weight, a spurt, a roll, a gift, an event, a new body. Per-rep numbers don't count; they come every 1-2 s in every phase.

| Phase | What the kid does | Time between real rewards | Dead stretches | What the data says |
|---|---|---|---|---|
| **First 10 min** (tutorial → GS2 → start of GS3) | Bench, pick muscles, GS1 at ~1:50, Benny ~2:30, Beach chest, GS2 ~4:50, menu tours, Blizzard | **~60-90 s** in min 0-5. Then **4-6 min** once the GS3 bar starts (~min 7) | (a) Join → bench: 20-24% leave before they ever sit (8-9 Dec cohorts). (b) Beach lessons after Benny: 30% of Benny winners stop there. (c) The min 5-6:30 menu-tour pile-up | First session: 47% still there at 5 min, 26% at 10, 15% at 15 (28-day curve). 5-min stay 37.5% (gate 45%) |
| **10-60 min** (GS3 and GS4 bars) | Same machines, filling one bar | Bar quarters ~3 min (fast tapper) to ~6 min (phone kid). Gifts 10-15 min apart by then. Blizzard every 10 min (60 s long) | **The whole GS3 bar** (~min 7-20 for a phone kid): small toasts only. A coin pile with nothing to buy where you stand | GS2 → GS3 only 28.7%. Inside the bar players leak evenly (75/60/46/31% at each quarter). GS3 → GS4 36.6% |
| **GS3-GS6** | Bigger bars, plates start, trainers | A spurt every ~15-30 min, plate tiers 2-26 min each | Long bars with no event in them; reps feel the same (owner, 4 Dec) | Committed players: GS4 → GS5 51%, GS5 → GS6 62%. People who get here mostly stay |
| **Alters 1-15** | 15 alters: skin + 15% EXP each | ~35 real min per alter (224 lifting min ÷ 15 × 2.35) | Each alter = the same machines again; the skin is the only new thing | No alter funnel read yet. D7/D1 = 0.19 (median 0.16): returners do come back |
| **Hall of Fame / stars** | LEGEND: nothing resets; stars from plate tiers + Alter 20/25 (built 9 Dec; check it's in the live build) | A star per plate tier (minutes to an hour) | Content ceiling = the last plate tier. Until a weekly tier is added, the top player has nothing left | No HoF numbers. Owner (★2): "i get tired of training after i hall of fame" (that was the old reset) |

**Pattern:**
- Our early game is fine: a reward every ~1-1.5 min.
- The fall comes at **minute 5-20**: the reward gap jumps from ~90 s to 4-6 min, and nothing happens with other players.
- That minute 5-20 window is exactly where 74% of new players are gone (26% left at 10 min).
- The late game is OK for the few who reach it.

**Cross-check (public API, about a day apart):**

| Game | Visits gained | Players now |
|---|---|---|
| Winter Arc | ~7,500 | 80 |
| GYM ARC | ~2,900 | 4-9 |

Winter Arc keeps ~10x the players per visit, so its visits last much longer. Rough number: the read times are ~20 h apart, so treat it as a direction, not a measurement.

## 2. How the big gym games keep kids playing
**Live numbers (public API, 9 Dec 22:39 UTC):**

| Game | Playing | Visits | Likes | Created | Loop in one line |
|---|---|---|---|---|---|
| Gym Star Simulator | **6,432** | 752M | 92% | Aug 2024 | train → trainers + **pets (eggs)** → new gyms → **competitions** → ranks; updates ~weekly, Advent |
| Muscle Legends | 2,583 | 2.33B | 88% | 2019 | train → **rebirth (seconds)** → pets → **Brawl every few min + boss every 109 min**, PvP punching, clans |
| Arm Wrestle Sim | 2,585 | 1.33B | 95% | 2023 | train → **fight NPCs/players** → rebirth → 3,000+ pets/arms, 29 worlds, **update every Saturday** |
| **Gym Monster** (MJ-STUDIO) | **2,535** | 3.47M | 94% | **14 Oct 2026** | lift → **"invite your gym buddy, get stronger together"** → **eggs/pets** → coaches → new worlds → boss competitions → rebirth + auras; x2 every weekend |
| Strongman Simulator | 771 | 1.66B | 93% | 2021 | drag objects → stronger → new zones → pets |
| Gym League | 467 | 837M | 96% | 2024 | train → **competitions** (main income) → bodies → auras → rebirth; weekly updates; "Like the game for rewards" |
| Winter Arc | 80 | 40K | 85% | 4 Oct 2026 | lift → film → FlexTok followers → **1v1 lift-offs** → season pass with 6 swap-able quests |
| **GYM ARC** | **4** | 192K | **68%** | 3 Oct 2026 | lift → spurts → alters → plates → trainers → stars |

**What every game above ~700 players has:**
1. **A collectible you open every few minutes:** pets from eggs, or trainers. It's a reward that can surprise you, and it's the 3-5 min heartbeat. Ours already exists: the trainer roll. It's our most-used system (10,626 rolls a day), but it sits in a menu instead of being the heartbeat.
2. **A timed thing everyone in the server waits for:**
   - Silver's Gym: an event every 15 min on the clock, paying ~100x a rep.
   - Muscle Legends: a Brawl every few minutes, a boss every 109 min.
   - Gym Star / Gym League / Gym Monster: competitions on a stage.
   - Ours: the Blizzard is 60 s every 10 min and is solo.
3. **Strength meets other players:**
   - Muscle Legends: PvP punching, clans, Brawl.
   - Arm Wrestle Sim: fights.
   - Winter Arc: 1v1 lift-offs and spotting.
   - Gym Monster: gym buddies.
   - Ours: NPCs only, plus an invite card that 0.47% of players tap.
4. **Short goals inside the long one:**
   - Gym Star: rank-up needs all 6 stats.
   - Muscle Legends: gym mastery 0-5 by minutes trained.
   - Winter Arc: 6 quests with swaps and double-point dailies.
   - Ours: spurt quarters pay coins, which mean nothing after ~6K.
5. **A weekly update rhythm stated on the game page** ("UPDATE EVERY SATURDAY", "x2 every weekend", "BACK TO WEEKLY UPDATES").
6. **A Rebirth that is short and frequent** (seconds to minutes). Ours is the Body Alter (~35 min). LEGEND took away the long reset.

**Daily hooks they use:** 7-day login with a pet on day 7 (Muscle Legends), Advent calendars (everyone this month; ours works: 410 of 431 openers claimed), quests that reset daily, streak freeze for sale (Winter Arc).

## 3. CCU math
**How CCU is made:** average CCU = DAU × minutes per player per day ÷ 1,440. Peak is about 1.3-1.5x the average (kids' evening hours).
- Check on ours: 1,285 DAU × 9.2 min ÷ 1,440 = 8.2 average. We see a 4-11 peak, so the formula fits.
- **1,000 peak CCU ≈ 700 average ≈ 1.0M player-minutes a day.** We have ~12K, so we need ~85x.

**What DAU is made of:** DAU ≈ new players a day × (1 + the sum of every later day's retention).
- Ours: 781 new a day → 1,285 DAU, so each new player is worth ~1.65 DAU-days.
- A good genre game (D1 15%, D7 5%, D30 1.5%) is worth ~3-4.

**What 1,000 CCU needs (any one row):**

| Minutes per player per day | DAU needed | New players a day at our retention (x1.65) | New players a day at good retention (x3.5) |
|---|---|---|---|
| 9 (now) | ~112,000 | ~68,000 | ~32,000 |
| 20 | ~50,000 | ~30,000 | ~14,500 |
| 30 (owner target) | ~34,000 | ~20,000 | **~9,600** |

We get ~780 new players a day. Even the best row needs **~12x our traffic**.

**Where that traffic comes from:** Roblox Home. Roblox ranks games on **averages per player, not totals**, so a small game with great numbers gets tested on more players.

| Signal | Weight | Ours | Genre good | Gap |
|---|---|---|---|---|
| Play-through rate (thumbnail → play) | Most important | qPTR 2.0-2.7% (best thumbnail) | 3%+ | about 1.2x |
| First-play bounce (<60 s, 61-180 s) | Most important (bad) | 15.7% under 60 s, 21% at 61-180 s; 20-24% leave before the bench | well under half of that | **big** |
| Play days (D1, D2-7, D8-28) | Most important | D1 6.4-8.7%, D7 1.3% | D1 median 7.6%, top 10% 14.7% | **2x on D1** |
| Playtime per player (counted up to 60 min a day) | Most important | 9.2 min a day | 25-30 (top 10% = 30) | **3x** |
| Intentional co-play days (joins, invites, private servers) | Important | almost none (invite card 0.47% tapped, ~0 a day since 7 Dec) | | **big** |
| Qualified sessions, spend days, Robux per player | Important | payers 0.21% | 0.35% median, 1.7% top 10% | 1.5-8x |
| Like ratio | Not a ranking signal, but the first thing a kid sees on the page | 68% | 88-96% | **20+ points** |

- **Ads can't do it.** Players whose first play came from an ad never count for ranking, even when they come back through Home. Ads only fill a server for a moment: $20 gave a 31 CCU peak for 3 min on 9 Dec.
- **New and small games get tested:** Roblox shows them to small groups and checks retention daily. Doing badly early isn't held against you; fix onboarding and it keeps testing.

## 4. Ranked fix list (biggest CCU impact first; S = hours-1 day, M = 1-3 days, L = a week+)
Each one is one change to the loop. They reuse what we already have.

| # | Fix | Why (which signal) | Size |
|---|---|---|---|
| 1 | **Server Lift-Off every 10 min.** The Blizzard becomes a 90-s server event: everyone in the server lifts on a stage or at their machine, a live top-3 board, the winner gets a crown + ~50x a rep, everyone gets a roll. Countdown always on the HUD. | Fills the minute 5-20 hole with a timer kids wait for. First real "strength meets players". Playtime + co-play. Every top game has one | M |
| 2 | **The trainer roll is the heartbeat.** Every bar quarter = a free roll where you stand (ROLL NOW, already built). Coins buy rolls right there (coin sink: only 46% of coins are spent). Coach Dex shows the collection % ("12 / 40 trainers"). No new system. | Turns each 3-6 min gap into a surprise. The rolls are already our most-loved system. Playtime | S |
| 3 | **First 3 minutes, no bounce.** Start at the bench (built in v3441, check it's live). Cut the forced beach lessons after Benny (keep CHEST). One hint at a time; no menu tours before GS3. | First-play bounce + D1 are the top ranking signals. 20-24% leave before the bench; 30% of Benny winners leave in the lessons | S |
| 4 | **Gym buddy.** Two friends training in the same server both get x1.5 EXP and see each other's reps ("Training with Rong +50%"). The invite card says this, and it gets fixed (taps fell to ~0 a day: test the tap). | Co-play is a ranking signal. Gym Monster's top line is exactly this | S-M |
| 5 | **3 daily quests + a streak chip.** 3 short, swap-able quests (Winter Arc style: "2 pull sets", "train 8 min", "4 muscle groups"), a 7-day streak with a trainer on day 7, a countdown chip on the HUD. | D1 + days 2-7. The Advent calendar proves daily claims work (95% of openers claim) | S-M |
| 6 | **Weekly update, said on the page.** One new plate tier (= a new LEGEND star) or a gym each Saturday, plus "x2 EXP weekend". Put "UPDATE EVERY SATURDAY" in the title/description. | Days 8-28 + returning players. The late game's ceiling is "the next tier" | S per week |
| 7 | **Like ask + remove dislike causes.** A small reward for liking the game (Gym League does this), shown after the first GROW, not at join. Keep fixing what annoys (pile-ups, bugs). | 68% → 85%+ on the game page = more clicks from the same impressions | S |
| 8 | **Real 1v1 lift-off / arm wrestle vs players.** Challenge any player, both accept, weekly board. | Status + co-play for mid/late players | M |
| 9 | **Hide side systems until they matter.** Basketball, skate, crews, genetics quiet until GS3+. One goal on the HUD. | Owner: simple beats complex. Less "you always give me tutorials" | S |
| 6b | **SHARE MY LIFT (filming, section 6).** A REC/SHARE button at the big moments (GROW, a new record, an alter, a Lift-Off win). It takes a screenshot of the moment and opens Roblox's own share sheet, with a join link that gives both players a gift. | Gets players and friends in from outside Roblox Home, plus co-play when a friend joins through the link. Guess: a small DAU gain (+1-3%) only if the share rate is above ~2% of moments. It's a "show off" button, not a heartbeat | M |
| 7b | **EAT = one timed growth buff (food, section 6).** One EAT button next to the plate list. A meal costs coins (scaled to your level so it stays a coin sink) and gives x1.5 EXP for 10 min, with a timer chip. Most of it already exists (`Config/Meals`: Protein Shake, Chicken & Rice at the Smoothie Bar). The work is putting it where you lift and pricing it so coins matter again. | Coin sink + a small "I'm growing faster" reason to keep lifting for the next 10 min. Guess: +0.5-1 min playtime a day, ~0 on CCU by itself | S |

**Not on the list:**
- **Shorter bars:** the sim said it barely helps (mean 9.1 → 9.2 min).
- **A season pass:** that's money, not retention; it's in the payer proposal.

## 5. The honest 1k CCU answer
- **Today:** about 4-11 CCU. The loop's numbers (D1 ~7%, 9 min a day, 37% at 5 min, 68% likes) put us in the bottom half of the genre. Roblox won't send 12x the traffic to that.
- **Possible?** Yes for the genre and for this loop's skeleton. Gym Monster (same age, same idea: lift → coaches/pets → worlds → competitions → rebirth, plus gym buddies) is at 2,535. What it has and we don't: a server timer, friends, and a collectible every few minutes.
- **What it takes:** top-10% per-player numbers first:
  - 5-min stay 55%+;
  - D1 14%+;
  - 25+ min a day;
  - co-play.
  Then Home tests us on more players by itself, and one small ad push after that only adds a spike. Fixes 1-5 above aim at exactly those numbers.
- **Realistic timing:** fixes 1-5 are about 1-2 weeks of work. Read the numbers 3-5 days after each publish. If D1 and playtime don't move, more features won't help, and the next step is the first 3 minutes again.
- **1k by Christmas is unlikely.** 1k in January is possible only if the numbers above are hit.

## 6. Food and filming (owner add-on, 10 Dec)
Owner: "winter arc have filming, food and we dont have those". He also described Power Lifters' and Winter Arc's calorie system (bulk over maintenance, fat gain, cutting). Then the founder (for the owner): **too complicated. Rank only the simplest food.**

**How this was found:**
- The vault has Winter Arc's food and filming from the 9 Dec playtest and the owner's shots.
- The vault has nothing on Power Lifters' food. A web search found nothing either: public guides cover only the real-life Winter Arc trend and Gym League's food shop.
- I did not join Power Lifters, because workers don't live-join now. Its system below is the owner's own description, not played.

### a) Their food systems
**Winter Arc (seen 9 Dec):**
- **HUD:** two bars on the player card, FUEL (kcal, green) and PROTEIN (g, blue), plus a Stamina button. Buff chips sit at the bottom centre with timers, e.g. "Carb Loaded -10% stamina per rep 9:54".
- **Drain:** every rep drains FUEL and PROTEIN.
- **Penalty when low:** "Low protein - muscle growth 75% slower".
- **Tutorial:** sends you to a café counter ("You need FOOD. Go to TONY") at minute ~3, and gives a free Whey into the hotbar.
- **Robux items:** Chef's Meal 4 R$, Stamina Refill 2 R$, Physio Session 2 R$.
- **Body:** body weight in kg rises per rep (60.8 → 61.7).
- **Not seen in 4 min of play:** maintenance numbers, fat visuals, cutting.

**Power Lifters (owner's description, not played):**
- Above maintenance calories = bulk: faster muscle.
- A big bulk also adds fat over time.
- Under maintenance = you lose fat and some muscle.

**For comparison, Silver's Gym (played 30 Nov):** a FAT 28% stat on the player card and "Body fat %" on its Stats screen.

**How often you eat:** Winter Arc drains per rep, so a kid eats every few minutes of lifting. That's a constant chore (Winter Arc's tutorial "forces a long food detour by minute 3").

### b) Their filming (Winter Arc FlexTok)
- **On screen:** a big red REC button by the right thumb, a "REC 00:02" overlay while you lift, then "POST TO FLEXTOK".
- **Followers:** a FOLLOWERS 0/100 bar top right is your first goal. The follower count shows on your name tag ("4,699 followers").
- **Shop:** a Viral Boost (9 R$) is sold.
- **What it gives the player:**
  - a fantasy (gym influencer);
  - a second number that only goes up;
  - status others can see on your name tag;
  - a reason to do heavy lifts in front of other players.
- It's an in-game feed only: nothing leaves Roblox.

### c) Simple GYM ARC versions (our rules: EXP and muscle never drop; one meter at most; simple)
**Food: one EAT button = a timed growth buff.**
- **Where:** an EAT button by the plate list on the machine HUD.
- **What it does:** one tap buys a meal for coins → x1.5 EXP for 10 min, with a timer chip in the existing boost row. Eating again adds time, up to a 30-min cap.
- **Price:** scales with your level (e.g. ~2 min of your current coin income), so it stays a coin sink at every stage.
- **No calories:** no maintenance, fat, cutting or drain.
- **We already have this as code:** `Config/Meals` has Protein Shake (60 coins, x1.2, 300 s), Chicken & Rice (90, x1.1 + regen, 600 s), Energy Smoothie and Coconut Water, sold at the Smoothie Bar and carts. So the change is:
  1. put it where you lift;
  2. one meal instead of four;
  3. x1.5 for 10 min;
  4. scale the price.
- **Watch out:** the 16-item boosts inventory and the meals share names ("Protein Shake" is both), which the 4 Dec rework already flagged. Keep ONE food item.
- **Impact guess:** coin sink + a small session nudge. CCU: ~0 by itself. **Cost S.**

**Rejected: too complex (owner, 10 Dec).** The full calorie version: a calorie meter, a maintenance line, bulk speed, a fat layer on the body that grows on a big bulk, and cutting to remove fat (muscle never lost). It's realistic, but it means a second meter, a chore every few minutes, and a new body layer to model. Not built.

**Filming: SHARE MY LIFT.**
- **When:** at the moments worth showing (GROW, a new record lift, an alter, a Lift-Off win), a small SHARE button shows for ~8 s.
- **What it does:** `CaptureService:CaptureScreenshot` takes the moment, then `CaptureService:PromptShareCapture` opens Roblox's own share sheet. The share carries launch data, so a friend who joins through it lands in your server.
- **Gift:** both players get a gift: the sharer once a day, the friend on first join.
- **No followers system, no in-game feed.**
- **Optional later:** count successful shares as "fans" on the name tag (one number, only goes up). Only if share data says kids use it.
- **Measure:** events `Share_Shown`, `Share_Tapped`, `Share_Joined`.
- **Check before building:** which capture types `PromptShareCapture` accepts, and whether launch data works on all platforms.
- **Impact guess:** brings new players from outside Home + co-play (a friend joining you). A small DAU gain (+1-3%) only if ≥2% of moments get shared. **Cost M.**

**Where they rank** (added to the section 4 table as 6b and 7b):
- Both sit below the top 5.
- Filming helps more than food, because it brings in friends.
- Food is the cheapest coin sink.
- Neither is a minute 5-20 boredom fix by itself; the Lift-Off and the roll heartbeat are.

## Sources
- Roblox, "Optimizing discovery" (June 2026): https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox
- Roblox Discovery docs: https://create.roblox.com/docs/discovery and FAQ: https://create.roblox.com/docs/discovery-faq
- Public Roblox API (games.roblox.com/v1/games, /votes), 9 Dec 2026 22:39 UTC. Universe ids:

  | Game | Universe id |
  |---|---|
  | GYM ARC | 10769199336 |
  | Winter Arc | 10769412740 |
  | Gym League | 5972059550 |
  | Gym Star | 6443367640 |
  | Gym Monster | 10770904982 |
  | Muscle Legends | 1268927906 |
  | Strongman Simulator | 2564505263 |
  | Arm Wrestle Simulator | 4582358979 |
- GameAnalytics 2025 Roblox report (via the playtime study): 19-24 min sessions → D1 11.5% vs 7.9% for 7-12 min games.
