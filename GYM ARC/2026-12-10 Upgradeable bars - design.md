---
date: 2026-12-10
tags: [gymarc, design, bars, economy]
status: built 10 Dec (v3615-v3617); this note is the study and design behind it
---
# Upgradeable bars (design 10 Dec 2026)

## What was built (10 Dec, v3615-v3617; overrides the design below)
| Bar (id) | Price (coins) | Rep speed | Bought (sim) |
|---|---|---|---|
| **GYM BAR** (Steel) | free | - | start |
| **POWER BAR** (Iron) | 3,600 | +5% | ~20 min |
| **BLACK IRON BAR** (Titanium) | 44,000 | +10% | ~90 min |
| **TITAN BAR** (Ember) | 110,000 | +15% | ~242 min |
| **JUGGERNAUT BAR** (Frost) | 320,000 | +20% | ~602 min |

- Sold from the start, in order. Ids Iron / Titanium / Ember / Frost kept in `Config/Bars`. Names and prices changed because the owner asked for "tuff and realistic" names and slower progress.
- **Max load, bend and whip are built** (not a later phase). Barbells and the sled machines have a max load; dumbbells and body-weight stations have none. The JUGGERNAUT BAR has no limit. Past the max the plate stays off; nothing ever breaks.
- There is no x1.6 speed ceiling. Old saves got the bar their plates need, free.
- Source: [[Decisions]], "UPGRADEABLE BARS" parts 1 and 2 and "bar names + slower ladder" (10 Dec). Everything below is the design as written before the build.

**The ask.** 9 Dec, owner: "wanna make bars upgradeable too like powerlifters". The owner's design: "starter bar can only hold up a certain weight and it starts bending when theres a certain number of plates on it ... better bar can hold more plates and the bar can be stiffer so heavier plates too". The owner then approved upgradeable bars that add one new part: "buy better bars that train faster".

Numbers: `Calc/bars_economy.py`, `Calc/bars_impatient_kid.py` (+ `_results.txt`).

## Questions asked before the build (all answered, see above)
- **Prices / speeds as above?** (15K / 60K / 150K / 350K; +5 / +10 / +15 / +20% rep speed.)
- **The bend is phase 2:** OK?
- **Old saves get their needed bar free:** OK?

## The bars (design; names, prices and limits were changed in the build)

**4 bars to buy.** The Steel Bar (today's) is free, and the LEGEND BAR (built 9 Dec) stays the Hall of Fame look. There is **no Gold tier**, so nothing clashes with the LEGEND BAR.

| Tier | Bar | Price (coins) | Trains faster (rep speed) | Takes plates up to | Needed for | Shown from | Bought (free player, sim) |
|---|---|---|---|---|---|---|---|
| 0 | **Steel Bar** | free | — | 45 LB | — | start | — |
| 1 | **Iron Bar** | 15,000 | **+5%** | 140 LB | the 100 LB plate | 60% of the 100 LB gate | ~98 min |
| 2 | **Titanium Bar** | 60,000 | **+10%** | 180 LB | the 160 LB plate | 60% of the 160 LB gate | ~294 min |
| 3 | **Ember Bar** | 150,000 | **+15%** | 220 LB | the 200 LB plate | 60% of the 200 LB gate | ~662 min |
| 4 | **Frost Prism Bar** | 350,000 | **+20%** | 240 LB | the 240 LB plate | 60% of the 240 LB gate | ~1,364 min |
| ★1 | LEGEND BAR (exists) | earned | = Frost Prism's +20% | 240 LB | Hall of Fame ★1 | — | — |

- **One bar at a time.** The best bar you own is the one you use. The bonus doesn't stack between bars, and it never goes down.
- **It works everywhere.** The rep speed applies on every lift, dumbbells and cables too.
  - Otherwise kids would skip non-barbell machines, which would fight NEEDED MUSCLE.
  - The load limit and the look are barbell-only (9 Dec table).
- **Prices.** Each bar is about 15-30% of the plate band it opens (plates are 100K..1.14M). It's the small step before the big buy.

## How the speed bonus stacks (no economy break)

- It is **rep speed**: the bar is a multiplier on `BoostService.RepSpeed(player)`, the same value Pre-Workout uses.
  - Reps get faster, so EXP and coins per minute rise together, by the same share.
  - The server's rep guard already scales with RepSpeed (`MaxRepsPerSecond * repSpeed`), so no anti-cheat change is needed.
- **Trainers, boosts, skins, auras and genetics are untouched.** They multiply EXP per rep; the bar multiplies reps per minute.
- **Total effect:** the best bar adds +20% per minute on top of everything. That is less than one Pre-Workout, and less than the Hall of Fame ★1 (+25% EXP).
- **Gains cap:** there has been no EXP cap since 29 Oct (Decisions). The MAX BOOST tag is not affected, because rep speed isn't EXP per rep.
- **Build check:** total RepSpeed (Pre-Workout × bar × talents) gets one ceiling, x1.6, so the 0.75 s rep never drops below ~0.47 s. Animation frames and the PERFECT window stay readable.
- **Auto Train gets the speed too.** It is the same rep loop.

## Economy check (live curve: number_curve_sim FADE, live coin_step coins, x1.5 plate prices, total-EXP gates)

A plate that needs a bar waits for it. The plate's coins come after the bar's.

| Plate | No bars (min) | With bars (min) | Change |
|---|---|---|---|
| 100 LB | 120 | 119 | -1% |
| 120 LB | 145 | 154 | +6% |
| 140 LB | 254 | 258 | +1% |
| 160 LB | 393 | 417 | +6% |
| 180 LB | 584 | 590 | +1% |
| 200 LB | 852 | 895 | +5% |
| 220 LB | 1,228 | 1,222 | 0% |
| 240 LB | 1,761 | 1,809 | +3% |

**Plates arrive at most 6% later**, because each bar pays itself back through faster reps.

Rejected options (same run):

| Option | Plates delayed by |
|---|---|
| A flat EXP bonus (+5..20% EXP), same prices | up to +16% |
| Rep speed with dearer bars (25K/80K/200K/450K) | up to +12% |

## Impatient-kid check

New things to buy between hour 1.5 and hour 30:

| | Count | Longest gap with nothing new |
|---|---|---|
| Without bars | 8 | 533 min (180 → 200 LB) |
| With bars | 11 | 327 min |

**Kids whose patience runs out in a gap:** 88% → **40%** (patience 20-90 min per goal over several sessions, ages 7-13).

**Friction risk:** "I bought the plate and now I need a bar too??" The fix:
- The bar shows at 60% of the plate's gate, long before the plate.
- The plate card always says "needs Iron Bar".
- The bar costs a fraction of the plate, so in the sim it is always bought first.

**What kids would say (quick check):**
- **Flex kid:** "my bar is on fire" (Ember). The bar is visible to everyone. ✅
- **Impatient kid:** feels the faster reps right away; +5% is small, so the first bar also brings the new look the same second. ✅
- **Confused kid (9):** mixes up the bar limit and TOO HEAVY. ⚠️ The fix is in "Three limits, three wordings".

A 9 Dec gut check also found: the grinder (13) has a real late goal ending at the LEGEND BAR, and bend near the cap is pure flex ("My bar is BENDING, I'm so strong."). The ChatGPT focus group has not been run. The confused kid (9) asks "Why can't I add the plate, is it too heavy?": use different words, a different feel (creak and bend vs grind and fail), and the bar's name on the locked chip.

## Where you buy it (no new HUD piece)

**Plate Shop window: one BARS row** at the top of the existing PLATE SHOP (Coach Dex's desk), copied from the plate cards (kit art only).

| Card | What it shows |
|---|---|
| YOUR BAR | name + "Reps +X% faster" |
| The next bar | its price and BUY |
| Later bars | dimmed with the lock glyph, plain outlined "needs Titanium Bar" |

**The top-right PLATE SHOP card (the 10 Dec rule)** shows the next thing you can afford and are allowed to buy. When the next plate needs a bar first, it reads "IRON BAR · GO TO PLATE SHOP" (same card, other words).

**Plate picker on the machine.** A plate band your bar can't take shows dimmed with the lock and "needs Iron Bar", in plain outlined text. Tapping it toasts "Your Steel Bar can't take 100 LB plates. Get the Iron Bar at the Plate Shop." with GO.

No new screen, button or pill.

Coach Dex also says it once ("100 LB plates need an Iron Bar") when the 100 LB plate first appears.

## Three limits, three wordings

There are three different limits, each with its own words.

| Limit | What it means | Words | Feel |
|---|---|---|---|
| **Plate owned / EXP gate** | can't buy it yet | the shop's EXP + coins lines | — |
| **Bar limit** | can't load it | "needs Iron Bar" (dimmed chip) | no bar fail; it simply won't go on |
| **TOO HEAVY** | can't lift it | "TOO HEAVY!" | grind and give way (unchanged) |

- **Plates a side:** 8 stays. The 9 Dec idea of 10 a side for Frost Prism is dropped: it needs new sleeve geometry and adds nothing to "trains faster".
- **The bend from the 9 Dec proposal** (sag near the load limit, whip at lockout) is **phase 2**. It is not in this hold: a separate look pass after the owner sees the bars.
- **Leg press, hack squat, cables, dumbbells, bodyweight:** no bar limit. They get the rep speed (see "How the speed bonus stacks").

At the cap the bar never snaps, breaks or takes plates away; the limit only stops loading (a creak and bend).

## How it shows on the machine

**v1: no new meshes.** The barbell's existing shaft and sleeve parts take the tier's material and colour (client-side, like PlateClient; other players see your bar on your machine).

| Bar | Look |
|---|---|
| Steel | today's chrome |
| Iron | black matte shaft, steel sleeves |
| Titanium | blue-grey brushed metal, blue collars |
| Ember | black shaft with an orange Neon inner strip, plus slow ember particles from the sleeves (8 a second, phone-safe) |
| Frost Prism | pale ice Glass shaft, white sleeves, a light snow sparkle (fits WINTER LIFTS) |
| LEGEND BAR | unchanged (gold shaft, black sleeves); it wins over any bought bar |

- **Dumbbell handles** take the tier colour.
- **New meshes** (a cracked Ember shaft, a crystal Frost shaft) are phase 2 only if the owner wants more. They would be low-poly Blender via **roblox-3d-model-from-sheet**, strictly.
- **Each look is checked** at phone size next to the plates, against the calmer machine palette.

## Phase 2 in the design (the bend was built the same day): the bend and BIG REP VFX (from the 9 Dec proposal)
- **Bend = load ÷ bar max load.**
  - Nothing below 60%.
  - From 60% to 100%, the ends sag smoothly: about 0° → 6° per side at rest.
  - A stiffer bar with the same plates bends less. That is exactly the owner's "the bar can be stiffer".
- **On each rep, the whip.**
  - At the bottom the sleeves lag. At the lockout they overshoot up, then settle in 2 small bounces (a spring with damping, ~0.4 s).
  - The whip grows with the bend. Plates move with their sleeve.
  - Real deadlift-bar whip looks like this, and kids read it as "that's HEAVY".
- **Tech, recommended: no new mesh.**
  - Split the shaft into **centre + 2 sleeves** (the collar hides the joint).
  - Each rep, rotate each sleeve group (sleeve, collar and its plates) a few degrees around its collar point with CFrame. Do it client-side, only for machines in view (the same culling as PlateClient).
  - **Phone cost:** about 2 CFrame writes per visible lifter per frame while a rep plays, and nothing at rest after the sag is set. Near zero.
- **If the straight-segment kink looks stiff:**
  - Use a **skinned shaft mesh with 4-5 bones**, made in Blender with the model-from-sheet skill. The sleeves, plates and collars follow the end bones (Bone is an Attachment, so they can be constrained to it).
  - It looks smoother, but it adds a skinned mesh per bar and changes how the plates hang. Try it on one machine on phone first.
- **Not a mesh swap** (straight / bent models). It pops, and it can't whip.

Waits for the STEP 0 set-camera fix, since the whip moves the bar during the set (MASTER list: STEP 3, next to "Status on the machine: more plates loaded = visible flex").

BIG REP VFX per tier (low-poly mesh): Steel none; Iron small grey dust puff at the collars; Titanium blue glint ring; Ember ember burst; Frost Prism snowflake burst; LEGEND BAR gold star burst. Each tier mesh set (shaft, sleeves, collars) would follow model-from-sheet.

## Which machines

| Machine type (our table, Decisions 6 Dec) | Bar matters? | Why |
|---|---|---|
| Barbell lifts (bench, incline, squat, deadlift, OHP, row, monolift, block pull, all copies) | **Yes** | A real bar carries the plates. This is the only place a bend can be seen. |
| Leg press, hack squat (plates on the sled) | No | The machine's own sled holds the plates, not a bar you own. Forged plates still go on (no bar gate). |
| Pin-stack cables (lateral raise, leg curl, bicep curl, pushdown, shrugs, calf raise…) | No | No plates, no bar; the stack is the machine. |
| Dumbbell spots | No | Fixed dumbbells. The dumbbell handle could take the bar tier's colour, looks only. |
| Bodyweight + added weight (pull-up, dips, crunch… one resting plate) | No | Belt / vest, no bar. |
| Treadmill, Strongman implements | No | Own implements. |

**Why only barbells:**
- "Plates on a bar" is the rule players can see.
- Everywhere else the bar would be invisible, so a limit there would feel random.
- It also keeps the change to one family of machines.

**Fairness note:** a player can put forged plates on the leg press without the bar. That's fine. The bar is the barbell flex, and the plates themselves are still gated by EXP and coins.

(From 9 Dec. The 10 Dec design changes one thing: the rep-speed bonus applies on every lift; load limit and look stay barbell-only, and dumbbell handles take the tier colour.)

## Build (lock chain #4, after approval)

**Code:**
- `Config.Bars` (new): tiers, prices, speed, plate cap, looks.
- `PlayerData`: `bar` (0..4), default 0.
- `PumpShopService` / the Plate Shop buy path: buy the next bar only (coins, in order).
- `BoostService.RepSpeed` × `Bars.Speed(data)`, with the x1.6 ceiling.
- `Machines.LoadTier`: barbells refuse plates above the bar's cap.
- `PlateRack` / `PlateForgeUI`: the BARS row and the locked-chip text.
- `NextGoalClient`: the bar wording on the card.
- `PlateClient`: the bar look.

**Old saves:** anyone who already owns forged plates gets the bar their best plate needs, for free (no one loses a loaded weight), the same rule as the plates' "owned is never re-checked".

**Checks:** compile-check, save, then set **READY TO PUBLISH** (founder). No Play tests (owner rule).

**Owner checks after publish:**
- the BARS row in the Plate Shop;
- buying Iron makes reps faster and the bar black;
- the 100 LB chip is locked without it;
- TOO HEAVY is unchanged.

Before building, also check: bar price + the plate's coin price ≤ coins earned since the last bar (re-run `plate_wall_check.py` with a bar column), and the pre-plate weight ladder's top step fits 8 × 45 LB (765 LB), else raise the Steel Bar's max.

## What we already have

**Sleeve cap.** A barbell sleeve holds up to 8 plates a side (`Machines.MaxPlatesPerSide`). The 9th tap gives "BAR IS FULL" (Decisions, 7 Dec).

**TOO HEAVY.** This is a separate strength limit: "bar dips, grinds up, gives way, no rep". It must stay different from the bar limit.

**The plate ladder.**
- Free bumpers: 5-45 LB.
- Forged plates: 100 / 120 / 140 / 160 / 180 / 200 / 220 / 240 LB.
- The forged plates sit on the alter ladder (live v3441, Fix B).
- When each tier opens, for a free player (`Calc/fixb_gate_results`, `plate_wall_check`, FADE curve):

| Plate | Opens at |
|---|---|
| 100 LB | ~124 min |
| 120 LB | ~147 min |
| 140 LB | ~166 min |
| 160 LB | ~196 min |
| 180 LB | ~219 min |
| 200 LB | ~243 min |
| 220 LB | ~255 min |
| 240 LB | ~259 min |

**Coins.**
- Totals earned (`Calc/number_curve_sim_results`): 73K at 2 h, 216K at 4 h, 529K at 8 h.
- That's about 1,200 coins a minute in hours 2-4.

**LEGEND BAR** (built 9 Dec): at Hall of Fame ★1 your bar turns into a gold shaft with black sleeves; no bar tier may clash, so there is no Gold tier.

## Study: how other games do it

| Game | Equipment upgrade | What it gives | How you buy |
|---|---|---|---|
| **Power Lifters** (played 9 Dec) | 7 bars in a strict chain: Golden 4,820 kg → … → Singularity 24,020 kg | **Load limit only.** A bar holds up to X kg; bigger plates need a minimum bar. A side bar (Legion) adds +50% gains and +15% rep speed (likely paid). | Cash. Only the next bar shows a price (Golden $40K ≈ 20-40 min). Shop NPC > Bars, plus locked bars at the bottom of every plate picker. Robux only through a bundle. |
| **Gym League** (guides) | Better equipment in each new gym; a Gear system (Update 3) | Faster gains / faster training: one gear is listed with **Training Speed +60%** and Stamina Regen +100% | Gyms unlock by progress; gear from the gear system / store |
| **Gym Star** (played 9 Dec) | No bars. Belts. | x1.2 to x3 | Robux only, 99-2,999 R$ |

**What we take:**
1. Power Lifters' **strict chain, with only the next bar priced** and shown inside the plate picker.
2. Gym League's **training speed** as the bonus. It is what "trains faster" means, and it pays coins back, so it can't wall the plates (see "Economy check").
3. Gym Star's Robux-only gear is out: coins only.

Sources: Power Lifters live play (shots `Research/gym_games_play_2026-12-09/bars/`). Gym League: [progameguides gear list](https://progameguides.com/roblox/all-gears-in-gym-league-and-how-to-get-them/), [sportskeeda Update 3 gear system](https://sportskeeda.com/roblox-news/gym-league-update-3-new-gear-system-gym-body-alters), [progameguides gain strength fast](https://progameguides.com/roblox/how-to-gain-strength-fast-in-gym-league-roblox/). Muscle Legends: no reliable tier data online; its "weights" are plain power steps (our plate ladder already covers that).

### Power Lifters in detail (played 9 Dec 21:27-21:45; shots `Research/gym_games_play_2026-12-09/bars/` 01-16)

**A bar is only a load limit.** Every bar has a "holds up to" number. A plate size can also need a minimum bar.

| Bar | Holds up to | Plates it allows |
|---|---|---|
| Standard (free) | 2,400 kg | 2.5-100 kg plates |
| LV1 Golden | 4,820 kg | — |
| LV2 Titanium | 7,000 kg | 200 kg plate |
| LV3 Molten Obsidian | 9,620 kg | — |
| LV4 Anti-Matter | 14,420 kg | 300 kg plate |
| LV5 Legion (side branch, +50% gains, +15% rep speed; likely paid) | 17,000 kg | — |
| LV5 Stellar Prism | 19,220 kg | 400 kg plate |
| LV6 Singularity | 24,020 kg | 500 kg plate |

**At the cap.** I loaded the free bar 100 kg a side at a time: 20 → 2,220 kg.
- The next tap is refused.
- A red toast repeats on every tap: "Your Standard Bar holds up to 2,400 kg. Get a stronger bar in the Shop (Bars)!" (14)
- Tapping a plate the bar can't take: "The 200 kg plate needs the Titanium Bar or a better one (Shop > Bars)!" (05-06)
- **The bar never fails or breaks.** You just can't add more.

**No bend.** The bar stays straight from 20 kg to 2,220 kg at rest (13). It also stays straight during a lift that's too heavy (15).
- A lift that's too heavy (a strength limit, which is separate from the bar) fails with 0 reps and puts you off the machine with the plates reset (16).
- So **the bend is the owner's own idea.** Power Lifters doesn't have it. That gives us something they lack.

**Where you buy it.**
- At the spawn counter NPC, under SHOP → Bars (02-03).
- Locked bars are also listed at the bottom of every plate picker (04), and under Inventory → Bars (01).

**Order and price.**
- A strict chain. Only the next bar shows a price: the Golden Bar is $40,000.
- That's about 20-40 minutes of quest cash for a new player. It's an estimate: lifting pays no cash; quests pay about $200 each (09).

**How the bars look.**

| Bar | Look |
|---|---|
| Golden | gold |
| Titanium | blue steel |
| Molten Obsidian | black with orange embers |
| Anti-Matter | glowing white with sparkles |
| Stellar Prism | purple crystal |
| Singularity | black hole with rings and sparks |

Each card's frame gets louder by tier.

**Robux.** You can't buy a tier directly. The R$199 Starter Bundle includes the Golden Bar (07).

## History
- **9 Dec, v1:** bar as a perk (coins / PUMPED). Dropped: the owner wants the bar as a load limit.
- **9 Dec, v2 proposal:** load limit + bend, four bars at 15,000 / 30,000 / 45,000 / 60,000 coins, Frost Prism 10 plates a side (4,845 LB max load; loads 765 / 2,285 / 2,925 / 3,565 LB from Steel to Ember), option to put the Iron Bar in the Starter Pack (49 R$, owner's call; no Robux skip otherwise).
- **10 Dec design:** adds rep speed, new prices, 8 a side stays (10 needs new sleeve geometry and adds nothing), bend moved to phase 2.
