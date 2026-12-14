---
tags: [gymarc, progression, design, plan, bosses, growth]
created: 2026-12-14
status: for owner approval
---
# Progression replan: one gym, 6 roaming bosses, 25 Growth Spurts (14 Dec 2026)

**Owner asked:** should there be one gym per world? Does that ruin the bosses? Is it 25 Growth Spurts now that alters are gone? Replan everything.

**Owner decision (14 Dec):** 25 Growth Spurts, one per body stage (GS1-GS25). Body Alters are out: their textures looked bad and were hard to make. Skins stay.

**This is a plan only.** Nothing was changed in Studio or the game files. The numbers below were read live (place 80031260599632, Edit, read-only) on save v3809.

## The answer in four lines
1. **Yes: one gym per world, plus that world's own Members gym and VIP gym.** World 1 = the GYM ARC main gym (Starter + Pro combined) + a new, bigger Members gym + a new, bigger VIP gym. Every other building leaves World 1.
2. **Fewer bosses: 9 -> 6, one every 5 Growth Spurts, and they are living NPCs** that roam the main gym, train, flex and rest like Silver's Gym's big guys. Each win gives a **bigger strength multiplier** (owner, 14 Dec).
3. **Yes: 25 Growth Spurts, one per body stage (GS0-GS25), 4'0" to 7'0".** Every alter reward moves to a Growth Spurt. (7'0" because every machine and lift pose was tuned for 4'0"-7'0" lifters.)
4. **Do World 1 first** (before the Christmas ads). World 2 comes after, also as one gym.

## What the live game does today (read from Studio)
| Thing | Live value | Where |
|---|---|---|
| Growth Spurts | **6**: 4'0" -> 6'0" (48 -> 72 in, 4 in each), ~2 + 5x5 = **~27 min** | `Config.GrowthSpurts.Stages`, `Targets {2,5,5,5,5,5}`, `MaxSpurts()` = 6 |
| Height cap | 6'0" from spurts (`MaxHeightInches` 72). The "7'0"" in some code comments is old (changed 26 Oct) | `GrowthSpurts` |
| Alters | 30 alters (6 tiers x 5), +0.8 in each, so **8'0"** (`TopHeightInches` 96). Pace 75-115 min an alter | `Alters.TargetMinutes {75,115}`, `AlterInches` 0.8 |
| Muscle look | `Muscles.LookCurve` x = spurts + alters: x0 = 0.10 ... x6 (GS6) = 0.55, then x11/16/21/26/31 = alters 5/10/15/20/25 -> **1.0 at Alter 25** | `Config.Muscles` |
| Body stages | 26 R15 rigs GS0-GS25. StageBodyClient maps the look (0.10 -> 1.0) onto them | `ReplicatedStorage.BodyStagesR15` |
| Alter tier rewards | title + aura + DNA tokens per tier (1,1,2,2,3,3) | `Alters.TierRewards` |
| Bar milestones | free bars at Alter 5 / 10 / 15 / 20 | `Alters.BarMilestones` |
| Hall of Fame | opens at **Alter 15**; extra stars at Alter 20 and 25 | `HallOfFame.RequiredAlter`, `StarAlters` |
| Gyms by alter | Strongman Yard Alter 2, Golden Era Alter 8 (x1.33 of PL = x2.0), Gem Mine Alter 15 (x1.67 = x2.5) | `Config.Strongman/GoldenEra/GemMine.UnlockAlter` |
| Gym gains | Starter/Beach x1, Pro x1.25 (GS3), Powerlifting x1.5 (GS5), then the two above | `Machines.GymUnlock`, `Members.BestGymGains` |
| Code that reads alters | **60 live scripts** (not counting backups) | grep `alter.highest` / `Alters.` |

### The 9 bosses today
| # | Boss | Needs | Stands in | Win opens | Coins |
|---|---|---|---|---|---|
| 1 | Benny | GS1 | Starter | Beach Gym | 900 |
| 2 | Coral | GS3 | Beach | Pro Gym | 1,450 |
| 3 | Dante | GS5 | Pro | Powerlifting Gym | 2,150 |
| 4 | Hank | Alter 2 | Powerlifting | Strongman Yard | 4,000 |
| 5 | Magnus | Alter 8 | Strongman Yard | Golden Era Gym | 8,000 |
| 6 | Vince (finale) | Alter 12 | Golden Era | (end of story part 1) | 15,000 |
| 7 | Flint | Alter 15 | Gem Mine (event `GemAlters`) | the Gem Mine | 25,000 |
| 8 | Ruby | Alter 17 | Gem Mine | Ruby Wraps | 40,000 |
| 9 | Onyx (finale) | Alter 19 | Gem Mine | Gem Champion | 60,000 |

How the gate works: `Machines.GymLevel(data)` = your Growth Spurts, but capped by `Story.GymCap` just below the first gym whose boss still stands. So **"Pro weights at GS3" really needs GS3 + Benny + Coral beaten.**

---

## Question 1: one gym per world?
| Option | Good | Bad | Verdict |
|---|---|---|---|
| A. Many gyms in World 1 (as before) | themed places | with 4-11 players, each room has under 1 player; new players never see big players; 234 machines that repeat | no |
| **B. One gym per world (chosen)** | everyone trains together; a new player sees the giants; one place to polish for the ads; Silver's Gym works this way | fewer "new place" moments, so the bosses and the body must carry the progress | **yes** |
| C. One gym for the whole game, no worlds | least to build | nothing big to come back for later | later, maybe |

**Recommendation: B.** One world = **one main gym + its own Members gym + its own VIP gym + one boss ladder + one weight ladder + one body ladder.**
- **World 1 = the GYM ARC main gym** (Starter + Pro combined, v3796) **+ a World 1 Members gym + a World 1 VIP gym.** Owner, 14 Dec: World 1's main gym is just Starter + Pro made into one; and "for every world there should be members and vip gym but not the same room as the one rn, like a bigger one".
- Everything World 1 needs lives inside the main gym:
  - **the 6 bosses roam it** (Q2), plus **one arm-wrestle stage** where every boss fight happens;
  - **meet platform + PR bell** (from the Powerlifting room) in the west power zone, so the 10-minute meet still pulls everyone together;
- **Members gym + VIP gym, rebuilt bigger, in every world:**
  - **New builds, not the old rooms** (Members today: 8 machines, VIP: 16). Each is a big gym of its own, opening straight off the main gym with a **glass front**, so everyone sees what the pass gets you (the best-converting look in the one-gym study). Breathable space, and the world's look with a richer finish (VIP richest: rarer = better-looking).
  - **Size target:** Members about half the main gym with every machine type once; VIP about the same size with every type twice, the best plates on show and its own posing spot. Layout table first, as every map change.
  - **Perk unchanged:** your best boost x1.10 (Members) / x1.20 (VIP) on their machines (`Members.Gains` / `VipGains`, `BestGymGains`), so pass value is unchanged. It multiplies your boss multiplier, so it stays worth it all game.
  - **One pass = every world's room:** a Members or VIP pass opens that gym in World 1 and in every later world. Buyers never pay again.
  - Bosses, the meet and the arm-wrestle stage stay in the main gym, so free and paid players still meet there.
- Every other place is closed off from World 1 (kept in the place file, not deleted). Their multipliers move into the boss ladder (Q2):

| Old place | New job | Why |
|---|---|---|
| Powerlifting | meet platform + bell move into the main gym; the room = **World 2 seed** | the main gym needs the meet, not the room |
| Members / VIP rooms (old, small) | replaced by the new, bigger World 1 Members and VIP gyms off the main gym | owner wants a Members + VIP gym in every world, bigger than now |
| Beach | closed; Gift Lift / Blizzard / posing run in the main gym | events shouldn't split 4-11 players |
| Strongman Yard | closed; **World 2-3 seed** (strongman events later) | its stations are unique, not "a better gym" |
| Golden Era | **World 2 seed** (reuse its build) | a whole themed gym ready for later |
| Gem Mine | gem plates join the Plate Shop (Onyx); the building = **World 3 seed** | the weights are the only unique thing a player trains for |

- **No more machine swapping (owner, 14 Dec: "we can just give them more strength multiplier"):** today MachineService `bestMainVersion` swaps a machine to your best copy of that lift (Starter -> Pro -> Powerlifting copies) to give heavier weights and more gains. That goes. Every machine in the main gym is just itself, and progress comes from:
  - **the boss multiplier** (Q2 table), and
  - **plates** for heavier weights (plates already are the only weights: Plate Shop, total-EXP gates; [[2026-12-09 Weight = plates only]]).
  So closing the Powerlifting room breaks nothing, and a kid only has to understand "beat the boss = stronger".
- **Owner, 14 Dec: Powerlifting, Golden Era and Gem Mine are not needed in World 1; they can come back in future worlds, which won't be added for about 3 months.** So:
  - they come **out of Workspace** and are stored whole in `ServerStorage.FutureWorlds` (Powerlifting, GoldenEra, GemMine; Strongman Yard and Beach too). They're not just closed: stored, they cost no memory, streaming or FPS, which matters on phones during the ads;
  - nothing is deleted, so each one can be put back as a world's main gym later.
- **World 2: about 3 months out (around mid-March 2027)**, not before. Until then every update goes into World 1 (bosses, body stages, Members / VIP gyms, events). World 2 = one main gym (Golden Era or Powerlifting rebuilt), its own Members + VIP gym, its own boss ladder, opened by beating Onyx at GS25.

## Question 2: the bosses with one gym
**What merging the gyms broke:**
| Broken | Today | Effect |
|---|---|---|
| Coral's prize | "The Pro Gym is yours" | the Pro Gym no longer exists; her win only opens the Pro copies of the machines, which nobody notices |
| Boss homes | Coral on the Beach, Hank in Powerlifting, Magnus in the Yard, Vince in Golden Era, 3 in the Gem Mine | players must leave the main gym to fight, which is what we just stopped |
| Story / guide texts | Story ch.3, Guides "GO TO PRO GYM", spurt reward list "PRO GYM", NextGoal, IntroCutscene, lock texts | they point to a place that is gone |
| **Bosses 4-9 need alters** | `need = {alter = 2/8/12/15/17/19}` | **with alters removed, 6 of 9 bosses can never be fought**, and the Yard, Golden Era, Gem Mine and Hall of Fame never open |

**Recommendation (owner, 14 Dec: "should we lower amount of bosses too, and also i think the bosses should be npcs that goes around gym and trains and flexes like the silver's gym bosses"): 6 bosses, living NPCs in the main gym, each win = a bigger strength multiplier.**
- **One rule a kid can say:** *"Beat the boss -> stronger multiplier -> grow faster."*
- **Why 6:** one boss every 5 Growth Spurts (GS1, 5, 10, 15, 20, 25) is a clear rhythm, and 6 NPCs fit the main gym without crowding it. With 9 there was a boss every 2-3 spurts, too many to tell apart. The multiplier curve is kept: it still ends at x3.00, and each step is bigger, so each win feels bigger.

| # | Boss | Needs | Multiplier after the win | Old curve at that GS | Body (smooth stage) / height | Roams | Signature lift | Also gives |
|---|---|---|---|---|---|---|---|---|
| 1 | **Benny** "THE NEW KID" | GS1 | x1.10 | x1.10 | GS4 stage, 6'6" | middle bench row | Flat Bench | first trainer |
| 2 | **Coral** "THE BEACH" | GS5 | x1.50 | x1.50 | GS9, 7'0" | east cables + pull-up row | Pull-Ups (grip) | - |
| 3 | **Dante** "THE PRO" | GS10 | x1.90 | ~x1.90 | GS14, 8'0" | west rack row | Squat | Dante's bar finish |
| 4 | **Hank** "DEX'S SECRET" | GS15 | x2.30 | ~x2.35 | GS19, 8'6" | west platforms | Deadlift | Hank's chalk hands + title |
| 5 | **Magnus** "THE MOUNTAIN" | GS20 | x2.70 | x2.75 | GS23, 9'0" | west platforms + front | Overhead Press | gold bar finish + gold aura |
| 6 | **Onyx** "THE CRYSTAL KING" (finale) | GS25 | x3.00 | x3.00 | GS25 giant + crystal skin, 10'0" | whole gym, walks the centre aisle | Leg Press (most plates in the game) | Gem Champion crown, gem plates join the Plate Shop, **World 2's door** (later) |

- **Cut:** Vince, Flint, Ruby. Their best rewards move: Vince's gold aura -> Magnus; Flint's gem plates -> Onyx. Players who own Ruby Wraps or beat them keep everything. Their voice lines and story chapters are retired; the story is re-cut to 6 chapters.
- **Old saves:** a boss counts as beaten if that same boss was beaten. Anyone who beat Onyx has beaten all 6.
- **Bosses are always bigger than you** when you can fight them (body stage = need + 3 or 4), so the next one is a visible goal across the gym. Rarer = later = bigger, better skin, better finish.

### How a living boss works (Silver's Gym standard)
- **Daily loop:** walks to a machine in their zone -> does a real set on it with real plates (`Shared.LiftMotion` families, real plate loads from PlateLook) -> flexes (their own pose) -> rests or drinks -> walks on. Their signature lift comes up most often, with their heaviest plates.
- **Never in the way (breathable space):** walk paths stay in the aisles; never stops in the 10-stud centre aisle; leaves a machine if a player waits beside it for 3 s; avoids groups of 3+ players; only one boss on a machine row at a time.
- **Readable on a phone:** a name + title tag over the head. The **next boss for you glows** (soft outline in their colour + "NEXT BOSS" chip). Bosses you beat show a **crown** on their tag. Bosses you can't fight yet are normal, with a lock chip "GS10".
- **Personality:** 3-4 idle lines each (from their old taunts), a signature lift, a flex pose, a win line and a lose line (`defeat` / `taunts` already in `Story.Bullies`). They react when a player beats a big PR near them (clap or nod).
- **Challenge:** walk up -> prompt "ARM WRESTLE" (only when you meet the need; else their `early` line, e.g. "Come back at Growth Spurt 10"). The match is the Power Lifters-style one below. The boss then **walks with you to the ARM-WRESTLE STAGE**: one raised table at the edge of the centre aisle, seen from the spawn. One fixed table reads clearest on a phone: a known camera (the story table cameras already handle it), fixed light, and everyone nearby watches. If it's busy, the boss says "After this one" and you're next.
- **Animations:** walk / idle / rest / drink / flex / reaction to Silver's level; lifts use the existing per-family setup -> idle -> rep -> strain hold. Bodies = the smooth growth-stage rigs (StageBodyClient already dresses Blocky NPCs).

### Arm wrestling, Power Lifters style (owner, 14 Dec: "make the arm wrestling system like powerlifters arm wrestling")
Studied from the owner's recording (`Videos/Captures/Roblox 2026-12-14 00-13-16.mp4`, 2:30-3:07). Frames: `Research/2026-12-14 Power Lifters arm wrestling/aw_sheet.jpg`.

**What Power Lifters does:**
- An ARM WRESTLING window with a **ladder**: Tier 1 "The Warm-Up", opponents 1-50, "beat every 10th to face an S rank". Opponents are small named NPCs (Noodle Arms, Couch Potato, Gym Tourist, Spaghetti Wrists, The Regular, Weekend Warrior, Protein Pete).
- Each opponent card shows:
  - your power vs theirs (219 vs 30) on one bar;
  - "YOUR CHANCE TO WIN 100%";
  - rewards: every win, a first win (+$210), and a first-win bonus.
- Two buttons: **WRESTLE** and **VS PLAYER**.
- The match, about 15 s at the table, side camera:
  - a 3-2-1 countdown;
  - a tug bar at the bottom, "You VS ★1 NOODLE ARMS", blue against red, with "6/7 CPS · TIMING 75% · PIN TO WIN";
  - **tap anywhere for power** (a big round button: READY -> MAX! -> POWER);
  - **timing circles** pop up around the arms with a closing ring: press as it closes for "PERFECT!" ("green = next");
  - near the end, the **PIN ZONE** (x1.5): taps are weak there and the gold circles decide it. "FINISH THEM!" shows;
  - YOU WIN card: "+6.9 Upper Body Strength, +$210 Cash, FIRST WIN!" with confetti.

**Ours (same system, our bosses on top):**
| Part | GYM ARC version |
|---|---|
| Where | the ARM-WRESTLE STAGE in the main gym (one raised table at the edge of the centre aisle). Its prompt opens the ladder window; a roaming boss's prompt jumps straight to his rung |
| Ladder | **30 rungs, every 5th is a boss**: 4 small NPC opponents (our own names, e.g. Twig, Snack Break, Gym Tourist, Mirror Guy), then Benny; 4 more, then Coral; ... up to Onyx at rung 30. Small opponents need only arm power; a boss also needs his Growth Spurt (GS1/5/10/15/20/25) |
| Power | **your arm power** = your arm + forearm muscle levels (what you train) x your boss multiplier, vs the opponent's fixed power. The card shows "YOUR CHANCE TO WIN 85%" before you start, so a kid knows whether to train first |
| Match (~15 s) | 3-2-1, then **tap for power** (PC: click / any key; phone: tap anywhere) plus **timing circles** (PC: SPACE; phone: tap the circle itself, so a tap on a circle counts as timing and anywhere else as power). The last 30% of the bar is the **PIN ZONE**: taps count half, a perfect circle counts x1.5. "FINISH THEM!" |
| Bar | bottom of the screen: "YOU vs ★5 BENNY", blue vs red, "CPS 6/7 · TIMING 80% · PIN TO WIN". Kept small and calm (the calm GUI kit) |
| Win | YOU WIN card: "+ARM STRENGTH" (arm muscle EXP), coins, and for a boss the new multiplier ("STRENGTH x1.50!") + crown on his tag. First win of a rung = big reward; repeat wins = small coins (worth replaying, not farmable) |
| Lose | "SO CLOSE! Train arms and come back" + GO TRAIN (forearms / curls). No cost to retry |
| VS PLAYER | challenge any player standing at the stage (both accept); the same match, tug bar between two players' powers. The crowd watches (one gym = always people) |
| Camera / feel | side shot at the table, both bodies in view, a small shake on PERFECT, slam + dust + table thud on the pin (layered VFX, roblox-vfx-reveal), a crowd "ohh" |

**What changes in code:** the arm-wrestle match today is a short tap race (SocialClient / StoryService). It becomes the tap + timing-circle + pin-zone match, with a ladder window (`Config.ArmLadder`: 30 rungs; bosses = `Story.Bullies`). Replan step 5c covers it.


- Code: `Story.Bullies` keeps 6 rows (Benny, Coral, Dante, Hank, Magnus, Onyx) with `need = {spurts = 1/5/10/15/20/25}`, no `event`, a `zone`, a `signature` machine and a `stage`; a new BossRoamService drives them (GymGoerService / TrainerMotion as the base). The multiplier = `Machines.LadderGains[bosses beaten]` (one table), used by MachineService for every machine; `bestMainVersion` and the per-gym `GymGains` / `GymCap` weight levels are removed. Members / VIP = that x1.10 / x1.20.

## Question 3: growth after alters
**Yes, 25 Growth Spurts, one per body stage.** The body you see = your Growth Spurt number. No hidden "mean look" maths. Kids understand "GS12 = body 12".

### Height: 4'0" -> 7'0" in whole inches (updated 14 Dec)
The top is **7'0"**, not 8'0". The machines and lift poses (MachineClient: ROM, bench feet, kid-size bar where 7'0" = full size) and the loading-screen ruler (4'0" -> 7'0") are all built for 4'0"-7'0" lifters, so 8'0" would mean re-checking every machine before the ads. 36 inches over 25 spurts, alternating +2 / +1:
| Spurts | Inches each | Height after |
|---|---|---|
| GS1-GS22 | +2 on odd spurts, +1 on even (11 x 2 + 11 x 1 = 33) | 6'9" |
| GS23, GS24, GS25 | +1 each | **7'0" (MAX)** |
- The size change you *see* comes from the body stage, not the inches: GS25 is the giant, so the last spurts still feel the biggest (rarer = better) even though they add 1 inch each.
- `MaxHeightInches` 72 -> 84 and `TopHeightInches` 96 -> 84. Once `Stages` has 25 rows, `MaxSpurts()` returns 25 without further changes. The early hook gets smaller (GS1-GS6 now add 9 in, was 24), but it is quicker to see because the body stage changes every spurt.
- **Every save follows the new table, no exceptions** (owner, 14 Dec: "dont keep their height, just change it according to the new system"). Your height = the height of your new Growth Spurt. Alter players now at 7'1"-8'0" drop to 7'0" at most, so 7'0" is the MAX for everyone. No old height is kept.

### Pace (a target to tune with tests/pacing and the impatient-kid sim)
| Spurts | Minutes each | Running total |
|---|---|---|
| GS1-GS6 | 2, then 5 (as live) | ~27 min |
| GS7-GS12 | 20-40 | ~3.5 h |
| GS13-GS18 | 60-90 | ~11 h |
| GS19-GS25 | 120-180 | **~28 h** |
Today Alter 25 takes ~31-48 h (25 x 75-115 min), so the new top comes a little sooner and no step feels endless. Plates (total-EXP gates) and Hall of Fame stars (~10 min each, endless) keep running past GS25.

### What replaces each alter reward
One rule for everything that waited for an alter: **Alter a -> GS (6 + round(a x 19 / 25))**. So Alter 2 -> GS8, Alter 5 -> GS10, 10 -> GS14, 15 -> GS17, 20 -> GS21, 25 -> GS25.
| Alter thing | Replaced by |
|---|---|
| +0.8 in per alter | the height table above |
| alter EXP bonus | the spurt `bonus` grows on (`ExtraPerStage` +0.72 a spurt; retune with tests/pacing so GS25 roughly equals today's Alter-25 speed) |
| 6 alter tiers (title + aura + DNA tokens) | **5 body ranks** at GS5 / 10 / 15 / 20 / 25: same titles, auras and tokens, named for the body (e.g. ROOKIE, ATHLETE, PRO, TITAN, GIANT) |
| `BarMilestones` Alter 5/10/15/20 | free bar at **GS10 / 14 / 17 / 21** |
| Hall of Fame at Alter 15, stars at 20/25 | Hall of Fame at **GS17**, stars at **GS21 / GS25** |
| `LookCurve` x 0-31 | x = Growth Spurt, 0 -> 25 (0.10 -> 1.0); one point per stage |
| Strongman Yard / Golden Era / Gem Mine unlock (`Alters.Progress` >= `UnlockAlter` 2 / 8 / 15; lock text "Grow to 6'0", then BODY ALTER to get in") | **no unlock: they are not in World 1.** Their entrances close, `Unlocked(data)` returns false, and their teleports, guides and lock texts come out. Their gains live in the boss multiplier curve (x1.50 -> x3.00, Q2); the gem plates come with Onyx (GS25). |
| alter skins (30) | **skins stay**: skin n unlocks at the mapped GS (the 25 tier 1-5 skins); the 5 Legend skins (26-30) come with Hall of Fame stars 1-5. Perks (`Alters.SkinPerks`) unchanged |

### Old saves (must not lose anything)
- New GS = max(their spurts, 6 + mapped alter.highest). Height = the new table's height for that spurt (no old height kept). Bosses beaten, skins, bars, auras, titles and stars are all kept; height is the only thing that can go down.
- A one-time card: "Your alters became Growth Spurts. You're GS 17!" Height isn't mentioned on the card; the body stage (the bigger body) is the reward they see.

---

## The look of World 1: realistic, premium, chill (owner, 14 Dec)
Owner: "our gym rn doesnt look good ... some are white, some are black, some are red, some are green and theres like some christmas lights and shop that look too childish ... most of our audiences are gonna be kids and gym-goers so they want a realistic premium experience while having fun and chill, yeah people wanna chill". Benchmark: Silver's Gym's underground gym, where the lighting and every prop fit one place (frames: `Research/2026-12-14 Power Lifters arm wrestling/silvers_gym_sheet.jpg`; ours today: `gymarc_now_sheet.jpg`).

**Today:** white walls, blue plates, yellow floor lines, a red carpet, green zones, Christmas trees and string lights, and cartoon shop stalls, all under one bright flat light. It reads as a kids' play gym, not a real gym. (The 14 Dec map-style pass made the walls one grey and added one red neon line, but the mix of colours and the toy props are still there.)

**One direction: "the late-night premium gym".** A real high-end gym after dark, our own place, not a copy of Silver's underground:
| Part | Rule |
|---|---|
| Palette | charcoal concrete + dark oak + matte black steel + brushed chrome; ONE warm accent (amber/brass) for signs and our logo. No white walls, no yellow lines, no green, no red carpet. Red only on the brand logo |
| Light | warm 3000K pendants over each station, soft pools of light, darker aisles between them (calm contrast, no flat brightness). Low bloom, a little atmosphere haze. Big windows with a night city outside. One lighting preset for the whole gym (roblox-game-lighting skill), checked at graphics 1 and 10 |
| Floor | dark rubber tiles, oak lifting platforms, chalk marks; no painted lines except thin white platform edges |
| Machines + plates | matte black frames, chrome bars; plates black with a coloured rim only for weight (real gyms), never toy-bright |
| Shops / desks | real counters: a supplement bar (fridge, shaker shelf), a pro shop with glass shelves, Coach Dex's desk in oak. No cartoon stalls, no balloons |
| Christmas | tasteful only: one real tree at the entrance and warm string lights along one wall. Everything goes on 27 Dec |
| Chill | lo-fi / chill gym music (calm by default, hype only in the meet and boss matches), seating spots (bench by the window, a smoothie bar), fewer pop-ups (calm GUI) |
| Members / VIP | the same style, richer: Members = warmer oak, VIP = black marble + brass, its own posing spot |

**How to check it:** low-poly style props stay faceted (house rule), but the colours and light become realistic. Use quality-nerd-kid-sim + the reviewers (ChatGPT / Gemini to 10/10, with a paintover) on screenshots from the spawn, the bench row and the arm-wrestle stage. A "kid + gym-goer" panel must call it "a real gym I'd hang out in".

**Order:** this is a map + lighting pass on the main gym (M-L). It comes before the ads (the ad must show this look), right after the gyms are stored away (step 7). It replaces the red-neon accent from the 14 Dec map-style guide.

## Order of work

**Build status (14 Dec, from the build session, [[Progress/2026-12-14 Replan build]]):** steps 1-5c and 7 are built in Studio, saved v3811-v3818. Not published and not Play-tested.
- Bosses roam as gym regulars and fight at ONE stage: Benny's old table by the spawn. That replaces "edge of the centre aisle"; fine while it keeps the spawn view clear.
- The other places are in `ServerStorage.FutureWorlds`. The strongest-lifter statue is removed (owner, v3816).
- **Still open:**
  - the Power Lifters-style match + 30-rung ladder;
  - the raised stage (Blender);
  - **the meet platform + PR bell** (they went into storage with the Powerlifting gym, so the daily meet has no platform in the main gym yet);
  - the new Members / VIP gyms (5b);
  - 5d, the late-night look;
  - 6, the pace check.
| # | Step | Size | Before Christmas ads? |
|---|---|---|---|
| 1 | Story / guide / lock texts: no "Pro Gym" anywhere; Coral's line "You've got grip. You're stronger now: x1.25!" | S, text | yes |
| 2 | 25 spurts: `Stages` 25 rows, height table, `MaxHeightInches` / `TopHeightInches` 84, `LookCurve` by GS, StageBodyClient stage = GS | M, code | yes |
| 3 | Bosses on spurts (table in Q2), Gem bosses out of the event, one `LadderGains` multiplier, machine swapping removed | M, code | yes |
| 4 | Alter rewards moved (body ranks, bars, Hall of Fame, skins), Yard / Golden Era / Gem Mine on boss gates, alter UI hidden behind a switch, save migration | L, 60 scripts | yes, the biggest risk: back up first, keep a switch to turn it off |
| 5 | Main gym: arm-wrestle stage, meet platform + bell (layout table, MapAudit, BoardPlacer) | M, map | yes |
| 5c | 6 roaming bosses: BossRoamService (zones, sets, flex, rest, aisle rules), glow / crown tags, walk-to-stage challenge, animations to Silver's level | L, code + anim | yes: the main new thing players see |
| 5b | New, bigger World 1 Members gym and VIP gym off the main gym, glass fronts (layout table, low-poly props, MapAudit) | L, map | yes, if time before the ads; else the old rooms stay open until it's done |
| 5d | **The look:** late-night premium gym (palette, warm light, real counters, tasteful Christmas, chill music), reviewed to 10/10 | M-L, map + lighting | yes: the ads must show it |
| 6 | Pace check: tests/pacing + impatient-kid sim on GS1-GS25; owner Play-tests (Claude doesn't) | M | yes |
| 7 | Move every other place out of Workspace into `ServerStorage.FutureWorlds` (Powerlifting, Beach, Yard, Golden Era, Gem Mine; the old Members / VIP rooms once 5b is built). Remove their entrances, teleports, guides, GymMood boxes and NPC spots; check the town has no holes | M, map | yes (after 5) |
| 8 | World 2 (one main gym + Members + VIP, own bosses), about 3 months out | L | ~March 2027 |

**Must not break:** Members / VIP pass value, saves (`gymAccess`, `story.open`, `alter.highest` are read by the migration and never deleted), Hall of Fame stars, plate gates.

Not checked: real play-minutes per spurt (needs the `GymMinute` / funnel data after publish); the pace numbers are targets until tests/pacing runs on the new table.

**Next plans (owner said yes):** [[2026-12-14 Launch plan - test, ads, days 2-7, calendar, money]] (test pass, ads, days 2-7, update calendar to World 2, money).

Related: [[2026-12-14 GYM ARC - One gym or many (study)]], [[2026-12-14 GYM ARC - Silver's Gym body study + smooth Blocky growth + one focus]], [[2026-11-30 GYM ARC - Late game map from code]], [[Decisions]], [[Current State]].
