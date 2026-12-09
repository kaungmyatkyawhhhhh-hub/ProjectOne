---
date: 2026-12-09
tags: [gymarc, study, proposal, bars, economy]
status: proposal v2 (owner's design: bar = load cap + bend). Study only, nothing built
---
# Upgradeable bars: study + proposal (9 Dec 2026, v2)

The owner asked: "wanna make bars upgradeable too like powerlifters".

The owner's design: "starter bar can only hold up a certain weight and it starts bending when theres a certain number of plates on it ... better bar can hold more plates and the bar can be stiffer so heavier plates too".

v1 of this note made the bar a perk (coins / PUMPED). **That idea is dropped.** The bar is a load limit, as the owner wants.

Played live on 9 Dec, 21:27-21:45:
- Power Lifters, twice;
- Gym Star Simulator.

Shots are in `Research/gym_games_play_2026-12-09/bars/` (01-16).

## 1. How Power Lifters does it (played)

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

**Gym Star.** No bars. Its gear is belts sold for Robux only (99-2,999 R$, x1.2 to x3) (12).

## 2. What we already have (the bar must fit this)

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

**LEGEND BAR (already built, 9 Dec).** At Hall of Fame ★1 your bar turns into a gold shaft with black sleeves. The bar tiers must not clash with it, so there is no "Gold Bar" tier.

## 3. Proposal: the bar is the load limit, and it bends as you near it

### One rule
A bar has:
- a **heaviest plate it takes** (stiffness);
- a **max plates a side** (capacity).

As your load nears the bar's limit, the bar **bends more**. At the limit it refuses the next plate and points you to the next bar.

### The tiers, placed on our plate ladder
Each new bar is needed exactly when the next band of forged plates opens. So the player meets the bar the moment they buy that plate, never earlier and never as a surprise later.

| Tier | Bar | Takes plates up to | Max a side | Max load | Bend starts | Needed when | Opens (free player) | Price (coins) | ≈ minutes of coins then |
|---|---|---|---|---|---|---|---|---|---|
| 0 | **Steel Bar** (free, today's) | 45 LB | 8 | 765 LB | 6 a side | start | 0 | free | — |
| 1 | **Iron Bar** | 140 LB | 8 | 2,285 LB | ~1,700 LB | your first 100 LB plate | ~124 min | 15,000 | ~15 |
| 2 | **Titanium Bar** | 180 LB | 8 | 2,925 LB | ~2,200 LB | your first 160 LB plate | ~196 min | 30,000 | ~25 |
| 3 | **Ember Bar** | 220 LB | 8 | 3,565 LB | ~2,700 LB | your first 200 LB plate | ~243 min | 45,000 | ~35 |
| 4 | **Frost Prism Bar** | 240 LB | 10 | 4,845 LB | ~3,600 LB | your first 240 LB plate | ~259 min | 60,000 | ~45 |
| ★1 | **LEGEND BAR** (exists) | like Frost Prism | 10 | 4,845 LB | same | Hall of Fame ★1 | — | earned | — |

**Why there's no wall.**
- Between two bars a free player earns about 60-90K coins: 72 min × ~1,200/min from tier 1 to 2, and about 47 min from tier 2 to 3.
- Each bar costs 15-60K. So at the moment a player needs a bar, they have usually already saved for it, or are a few minutes away.

**Two things to check before building:**
1. Bar price + the plate's own coin price ≤ the coins earned since the last bar. I couldn't read the live per-tier plate coin prices without Studio. Re-run `plate_wall_check.py` with a bar column.
2. The pre-plate weight ladder's top step must fit on 8 × 45 (765 LB). If any step needs more, the Steel Bar's max load moves up to that.

**Show it early.**
- The plate picker shows a "NEXT BAR" card as soon as the player can see the next locked plate band.
- Coach Dex says it once ("100 LB plates need an Iron Bar") when the 100 LB plate first appears.

### Frost Prism's 10 a side
This is the visible flex (Power Lifters shows ~25 a side). It needs a longer sleeve on the barbell machines: a geometry change to the 8 Dec bar parts.

If that's too costly: keep 8 a side, and Frost Prism is only the 240 LB stiffness + the look.

### What happens at the cap (our version)
- **The plate chip locks.** A plate heavier than your bar takes shows in the picker dimmed, with the lock glyph and "needs Iron Bar", in plain outlined text (UI kit; no code-drawn pill).
  - Tapping it: Coach Dex's toast "Your Steel Bar can't take 100 LB plates. Get the Iron Bar at my desk." plus a GO button to his desk.
- **Too many plates.** At the bar's max a side, the next tap is refused. The bar does one big bend-and-spring "creak" and the toast says "Your Steel Bar can't hold more. Iron Bar holds more."
  - This replaces today's BAR IS FULL wording for that bar.
- **Never a fail or a break.** The bar never snaps and never takes plates away. Just like Power Lifters, the limit only stops loading.
- **TOO HEAVY stays separate.** Strength limit: you can't lift it, red "TOO HEAVY!", grind and give way. Bar limit: you can't load it, creak and bend, "can't hold more". Different words and different feel, so kids don't mix them up.

### What the bend looks like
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

### Which machines it applies to: barbell lifts only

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

### Tier looks and rep VFX
Each bar is one Blender mesh set (shaft + sleeves + collars), made with the model-from-sheet skill. Each tier also gets one low-poly mesh VFX on a BIG REP (the owner's favourite style).

| Bar | Look | Rep VFX (BIG REP) |
|---|---|---|
| Steel | today's chrome | none |
| Iron | black matte shaft, steel sleeves | small grey dust puff at the collars |
| Titanium | blue-grey brushed steel, blue collars | blue glint ring at the collars |
| Ember | black shaft with glowing orange cracks, slow embers off the sleeves | ember burst |
| Frost Prism | clear ice crystal shaft, white sleeves, snow sparkle | snowflake burst (fits the winter event) |
| LEGEND BAR | existing gold shaft, black sleeves | existing; add a gold star burst |

- Other players see your bar on the machine. That is the STEP 3 visible flex.
- Each look is checked at phone size next to the plates, so it doesn't fight the rainbow plates. MASTER also asks for a calmer palette around machines.

### Where you buy it
- A **BARS** tab inside Coach Dex's existing PLATE SHOP window (copy the plate card; kit only). It shows:
  - **YOUR BAR**: name, max load, takes up to X LB;
  - the next bar, with its price;
  - the rest, locked, saying "needs Titanium Bar".
- No new screen.

### Robux (owner-gated)
- **No Robux skip for a tier.** The bar stays a coin goal.
- **Option for the owner:** put the Iron Bar into the Starter Pack (49 R$), the way Power Lifters puts its Golden Bar in the R$199 bundle.
  - It's bought at minute 1 and used at ~2 h, so it reads as "saves you 15K later".
  - Products are the owner's call.

## 4. Kid-sim gut check (Claude's quick check; the ChatGPT focus group hasn't been run)

- **Flex kid (11):** "My bar is BENDING, I'm so strong." Bend near the cap is pure flex: the bar shows how heavy you lift. ✅ The best part of the design.
- **Confused kid (9):** "Why can't I add the plate, is it too heavy?" There's a risk of mixing up the bar limit and TOO HEAVY. ⚠️ So use different words ("Steel Bar can't hold more" vs "TOO HEAVY!"), a different feel (creak and bend vs grind and fail), and the locked chip says the bar's name.
- **Impatient kid (8):** "I bought the 100 plate and now I need a bar too??" ⚠️ Show the bar BEFORE the plate:
  - the 100 LB plate card says "needs Iron Bar" from the first time it shows;
  - Coach Dex sells both side by side;
  - the price is already saved.
- **Grinder (13):** "Frost Prism with 10 a side of 240s." ✅ A real late goal, and it ends at the LEGEND BAR.

## 5. Where it goes in the MASTER list

**STEP 3 (longer sessions)**, next to "Status on the machine: more plates loaded = visible flex".

It waits for:
- the STEP 0 set-camera fix, since the rep whip moves the bar during the set;
- a plate-price check with a bar column.
