---
date: 2026-12-10
tags: [gymarc, design, bars, economy]
status: design for founder approval (no Studio yet). Lock chain #4 after approval; that hold sets READY TO PUBLISH
---
# Upgradeable bars: design (10 Dec 2026, plates-vip)

**The ask.** The owner approved upgradeable bars: "buy better bars that train faster".

**What it builds on.** [[2026-12-09 Upgradeable bars - study + proposal]] has the 9 Dec study:
- Power Lifters was played live.
- The owner's own idea there: "starter bar can only hold up a certain weight ... better bar can hold more plates and the bar can be stiffer".

This design keeps that bar ladder and adds the owner's new part, **trains faster**.

Numbers: `Calc/bars_economy.py`, `Calc/bars_impatient_kid.py` (+ `_results.txt`).

## 1. What the top games do

| Game | Equipment upgrade | What it gives | How you buy |
|---|---|---|---|
| **Power Lifters** (played 9 Dec) | 7 bars in a strict chain: Golden 4,820 kg → … → Singularity 24,020 kg | **Load limit only.** A bar holds up to X kg; bigger plates need a minimum bar. A side bar (Legion) adds +50% gains and +15% rep speed (likely paid). | Cash. Only the next bar shows a price (Golden $40K ≈ 20-40 min). Shop NPC > Bars, plus locked bars at the bottom of every plate picker. Robux only through a bundle. |
| **Gym League** (guides) | Better equipment in each new gym; a Gear system (Update 3) | Faster gains / faster training: one gear is listed with **Training Speed +60%** and Stamina Regen +100% | Gyms unlock by progress; gear from the gear system / store |
| **Gym Star** (played 9 Dec) | No bars. Belts. | x1.2 to x3 | Robux only, 99-2,999 R$ |

**What we take:**
1. Power Lifters' **strict chain, with only the next bar priced** and shown inside the plate picker.
2. Gym League's **training speed** as the bonus. It is what "trains faster" means, and it pays coins back, so it can't wall the plates (section 4).
3. Gym Star's Robux-only gear is out: coins only.

Sources: Power Lifters live play (shots `Research/gym_games_play_2026-12-09/bars/`). Gym League: [progameguides gear list](https://progameguides.com/roblox/all-gears-in-gym-league-and-how-to-get-them/), [sportskeeda Update 3 gear system](https://sportskeeda.com/roblox-news/gym-league-update-3-new-gear-system-gym-body-alters), [progameguides gain strength fast](https://progameguides.com/roblox/how-to-gain-strength-fast-in-gym-league-roblox/). Muscle Legends: no reliable tier data online; its "weights" are plain power steps (our plate ladder already covers that).

## 2. The bars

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

## 3. How the bonus stacks (no economy break)

- It is **rep speed**: the bar is a multiplier on `BoostService.RepSpeed(player)`, the same value Pre-Workout uses.
  - Reps get faster, so EXP and coins per minute rise together, by the same share.
  - The server's rep guard already scales with RepSpeed (`MaxRepsPerSecond * repSpeed`), so no anti-cheat change is needed.
- **Trainers, boosts, skins, auras and genetics are untouched.** They multiply EXP per rep; the bar multiplies reps per minute.
- **Total effect:** the best bar adds +20% per minute on top of everything. That is less than one Pre-Workout, and less than the Hall of Fame ★1 (+25% EXP).
- **Gains cap:** there has been no EXP cap since 29 Oct (Decisions). The MAX BOOST tag is not affected, because rep speed isn't EXP per rep.
- **Build check:** total RepSpeed (Pre-Workout × bar × talents) gets one ceiling, x1.6, so the 0.75 s rep never drops below ~0.47 s. Animation frames and the PERFECT window stay readable.
- **Auto Train gets the speed too.** It is the same rep loop.

## 4. Economy check (live curve: number_curve_sim FADE, live coin_step coins, x1.5 plate prices, total-EXP gates)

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

## 5. Impatient-kid check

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
- **Confused kid (9):** mixes up the bar limit and TOO HEAVY. ⚠️ The fix is in section 7.

## 6. Where you buy it (no new HUD piece)

**Plate Shop window: one BARS row** at the top of the existing PLATE SHOP (Coach Dex's desk), copied from the plate cards (kit art only).

| Card | What it shows |
|---|---|
| YOUR BAR | name + "Reps +X% faster" |
| The next bar | its price and BUY |
| Later bars | dimmed with the lock glyph, plain outlined "needs Titanium Bar" |

**The top-right PLATE SHOP card (the 10 Dec rule)** shows the next thing you can afford and are allowed to buy. When the next plate needs a bar first, it reads "IRON BAR · GO TO PLATE SHOP" (same card, other words).

**Plate picker on the machine.** A plate band your bar can't take shows dimmed with the lock and "needs Iron Bar", in plain outlined text. Tapping it toasts "Your Steel Bar can't take 100 LB plates. Get the Iron Bar at the Plate Shop." with GO.

No new screen, button or pill.

## 7. How it fits with plates and TOO HEAVY

There are three different limits, each with its own words.

| Limit | What it means | Words | Feel |
|---|---|---|---|
| **Plate owned / EXP gate** | can't buy it yet | the shop's EXP + coins lines | — |
| **Bar limit** | can't load it | "needs Iron Bar" (dimmed chip) | no bar fail; it simply won't go on |
| **TOO HEAVY** | can't lift it | "TOO HEAVY!" | grind and give way (unchanged) |

- **Plates a side:** 8 stays. The 9 Dec idea of 10 a side for Frost Prism is dropped: it needs new sleeve geometry and adds nothing to "trains faster".
- **The bend from the 9 Dec proposal** (sag near the load limit, whip at lockout) is **phase 2**. It is not in this hold: a separate look pass after the owner sees the bars.
- **Leg press, hack squat, cables, dumbbells, bodyweight:** no bar limit. They get the rep speed (section 2).

## 8. How it shows on the machine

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

## 9. Build (lock chain #4, after approval)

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

## 10. Open for the founder
- **Prices / speeds as above?** (15K / 60K / 150K / 350K; +5 / +10 / +15 / +20% rep speed.)
- **The bend is phase 2:** OK?
- **Old saves get their needed bar free:** OK?
