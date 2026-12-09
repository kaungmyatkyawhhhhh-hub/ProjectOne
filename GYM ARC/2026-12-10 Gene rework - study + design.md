---
date: 2026-12-10
tags: [gymarc, genetics, design, study, monetization]
status: study + design (nothing built). Owner approved the rework (batch 3); prices are the owner's call.
---
# Gene rework: study + design (10 Dec 2026)

**Decision:** [[Decisions]] "10 Dec (late): Gene rework". Today's system: [[Features/GYM ARC - Genetics]]. Token supply: [[Calc/2026-12-10 DNA token sources]].

**Goal:** Genetics becomes ONE named gene per roll, with a rarity. The gene gives a muscle multiplier AND a visible change on our own body. Rolling is a ~2.5 s spin on your own character, with a pity bar. Legendary+ gets one server chat line, and the gene name shows under your title. The first free roll comes after Growth Spurt 1. No new HUD piece: Genetics stays in MENU.

**Sources:** our own play shots only. No new play, no Studio, no code read.
- Power Lifters, 29 Nov: `Research/Popular games study 2026-11-29/06 Power Lifters/genetics.png`.
- Power Lifters, 9 Dec: `Research/gym_games_play_2026-12-09/power_lifters/` (`pl_gene_roll_frames.jpg`, `pl_gene_result.jpg`, `pl_shop1.jpg`).
- Silver's Gym, 30 Nov: [[2026-11-30 GYM ARC - Rivals study (Silver's Gym, Gym Star, Muscle Legends)]].
- The maths: `Calc/gene_rework_check.py` and its results file.

## 1. What the top games do
| | **Power Lifters** (played 29 Nov + 9 Dec) | **Silver's Gym** (played 30 Nov) |
|---|---|---|
| Screen | Full-screen room: your character on a pedestal in front of a glowing DNA helix. CURRENT GENE on top. GENE SLOTS + ACTIVE EFFECTS (Boosts / Body) on the left, GENE CHANCES on the right, PITY SYSTEM under it | GENES screen with 3 tabs: TRAITS / HEIGHT / BODY (a separate roll for each) |
| Genes + odds | 16-17 genes, coloured by rarity, odds always shown:<br>- **Common:** Baseline 24.65%<br>- **Uncommon:** Metabolic Boost 19.25%, Endurance 19.25%<br>- **Rare:** Fast-Twitch 10%, Elasticity 10%<br>- **Epic:** Ironbone 4%, Hypoxia 4%, Pack Instinct 4%<br>- **Legendary:** Oxygen Surge 1.25%, Rapid Recovery 1.25%, Silverback 1.25%<br>- **Mythic:** Myostatin Deficiency 0.3%, Cellular Overdrive 0.3%, Adrenal Fury 0.3%<br>- **Top:** Titan Genome 0.1%, Aeon Heart 0.1%; "Secret" 0.25% added by 9 Dec | Trait gacha; list not captured |
| Pity | Legendary 0/75, Mythic 0/150, each a bar | "EPIC IN 12 · LEGENDARY IN 50" |
| Roll | ~2.5 s. The panels hide, gene names flash through the title in their rarity colours (rare ones like Secret / Myostatin flash too, to tease), then it lands: "BASELINE · COMMON 24.6%". The panels come back and the pity bar ticks. FAST ROLL toggle | 3 SPINS shown, "0 LUCKY", AUTO ROLL that "STOPS ON LEGENDARY+" |
| Status | Gene name under the rank title over your head ("Untrained / BASELINE GENE"; top players "CELLULAR OVERDRIVE GENE", "TITAN GENOME GENE") | (not seen) |
| Free rolls | 5 at the start ("ROLLS LEFT: 5") | 3 spins |
| Selling | **GET ROLLS** button next to ROLL GENE.<br>Store hero card **ROLL BUNDLE: 75 rolls + $125,000 cash, 2599 R$**, "ENDS IN 3d 15h", "2 LEFT!".<br>Extra gene slots: slot 2 $50,000 cash, slot 3 R$199 | Slots: slot 2 $50,000 cash ("LIMITED OFFER"), slots 3-4 R$129 / R$159, UNLOCK ALL R$199 |
| Body change | An ACTIVE EFFECTS "BODY" column exists, but the baseline body didn't visibly change in our roll | Separate HEIGHT and BODY rolls |

**Takeaways:**
- One gene name is easy to read and to brag about. Kids keep rolling because of the long tail of rare names, odds you can see, and pity bars.
- The money is in roll bundles sold right at the roll button, plus a big anchor bundle.
- Neither game makes the body you see clearly change. **That is our edge:** the gene shows on your own MuscleRig body.
- Slots and combining are left out (Decision: "later, only if data shows heavy rolling").

## 2. Our gene list (16 genes)
**Rules:**
- **No gene below x1.0.** Today's D grade (x0.75) disappears, so a roll never makes you slower.
- **Top multiplier x1.5 on any group.** That is today's S grade, so the gains maths and the plate pace stay inside today's range.
- The founder's example "Myostatin all x2" is capped to **all x1.5**. x2 on every group would beat today's best possible roll (all-S = x1.5) and break the pace tables.

| Rarity | Gene | Chance | Multiplier | Body change (MuscleRig) |
|---|---|---|---|---|
| Common | Baseline | 30% | x1.0 all | none |
| Common | Dense Chest | 12.5% | Chest x1.15 | chest a little thicker |
| Common | Sturdy Legs | 12.5% | Legs x1.15 | quads a little wider |
| Uncommon | Peak Biceps | 8.5% | Arms x1.25 | taller biceps peak |
| Uncommon | Wide Clavicles | 8.5% | Shoulders x1.25 | shoulders 1.05 wider |
| Uncommon | Washboard | 8% | Core x1.25 | abs show earlier and sharper |
| Rare | Wide Lats | 4.5% | Back x1.3 | lat flare (V-taper) |
| Rare | Tree Trunks | 4.5% | Legs x1.3 | big quad sweep + calves |
| Rare | Barrel Chest | 4% | Chest x1.3 | deep chest |
| Epic | Fast-Twitch | 2% | all x1.1, Arms + Legs x1.32 | fuller arms and legs |
| Epic | Silverback | 2% | all x1.1, Back + Shoulders x1.43 | traps rise toward the jaw, wide back |
| Epic | Mesomorph | 1.5% | all x1.2 | balanced, every group a bit fuller |
| Legendary | Titan Frame | 0.65% | all x1.3 | shoulders 1.10 wider + V-taper |
| Legendary | Freak Density | 0.65% | all x1.25, Chest + Arms x1.5 | thick, dense look, visible veins |
| Mythic | **Myostatin Deficiency** | 0.1% | all x1.5 | everything fuller + faint gold veins |
| Mythic | Celestial Genome | 0.1% | all x1.5 | gold-white sheen on the skin + shoulders 1.10 |

**Totals by rarity:**

| Rarity | Chance | About 1 roll in |
|---|---|---|
| Common | 55% | 1.8 |
| Uncommon | 25% | 4 |
| Rare | 13% | 7.7 |
| Epic | 5.5% | 18 |
| Legendary | 1.3% | 77 |
| Mythic | 0.2% | 500 |

**Pity:** Legendary+ guaranteed by roll 60, Mythic guaranteed by roll 200. The counters are shown as two bars, like Power Lifters. With pity, the median first Mythic is roll 200 and 10% get it by roll 53 (sim).

**Maths check (`Calc/gene_rework_check.py`):**

| | Today (grade × frame × body) | New genes |
|---|---|---|
| Average multiplier | x1.097 | **x1.039** |
| Best group | x1.90 (all-S + Wide/V-Taper + Stocky on Back/Legs) | **x1.5** |
| Worst roll | x0.75 (D grade) | **x1.0** |

The new list is a bit less generous on average and never punishes. Every pace sim that assumed starter genetics (x1.0) or all-S (x1.5) stays valid.

**From which stage the body change shows:**
- **Width changes** (Wide Clavicles, Titan Frame, Celestial shoulders) read at once, from GS1, like today's frame widths (0.9-1.1).
- **Shape changes** (biceps peak, lats, quads, chest depth, traps) scale with that group's current fill on the MuscleRig: barely there at GS1, clear by GS4, full from Alter 1. A kid sees "my lats are flaring", not a sudden jump.
- **Veins and the gold sheen** (Freak Density, the Mythics) show from GS4 on, when the body has enough mass for them to read. Before that, the gene name and its colour carry the moment.
- The worker checks the exact MuscleRig parameter names. The rule stays: one offset per gene, multiplied by fill.

## 3. Converting today's D-S grades
**Rule:** nobody loses. Each old save gets the gene whose 6-group average multiplier is the closest one **not below** its old average (grades × frame × body), plus one free "NEW GENES" roll.

| Old average | Becomes | Rarity |
|---|---|---|
| ≤ 1.04 (starter B saves, most players) | Baseline | Common |
| 1.04-1.10 | Wide Clavicles (or the Uncommon matching the old best group) | Uncommon |
| 1.10-1.20 | Mesomorph | Epic |
| 1.20-1.30 | Titan Frame | Legendary |
| > 1.30 (all-S style, e.g. the owner's save) | Myostatin Deficiency | Mythic |

- **One honest gap:** a save with one S group and bad others (e.g. Chest S, rest C) can drop on that one group, from x1.5 to the converted gene's value, while its average holds or rises. That's acceptable because no save loses on average and every save gets a free roll.
- DNA tokens stay and become "rolls" (same item: 1 token = 1 roll).
- Pity starts at 0.
- The old frame and body type are removed from the screen. Their widths fold into the genes (Wide Clavicles / Titan Frame).

## 4. The one moment-of-need offer (prices are the owner's call)
**Where and when:**
- On the Genetics screen, when ROLL is tapped with 0 rolls. The button turns into GET ROLLS (like Power Lifters).
- It opens one small kit card, never a popup elsewhere.
- If pity is close, the card says so: "Legendary in 4 rolls".

| Option | What's in it | Note |
|---|---|---|
| A | 1 roll: coins (today 25,000) or Robux (today 99) | today's two-button choice, kept |
| B | 3 rolls (249 R$) / 10 rolls (**699 R$, owner OK'd 10 Dec**) | a 10-pack is the usual "best value" middle |
| C | A big Roll Bundle anchor (e.g. 50-75 rolls + coins, limited-time) | Power Lifters sells 75 rolls + $125K for 2599 R$ with "ENDS IN" + "2 LEFT!". Lower our count so it stays under ~60% of the pity-to-Mythic (200) |
| D | Coin price for 1 roll lowered (e.g. 25,000 → ~5,000) | gives free players a steady trickle; the DNA audit found the 60x price rise is why "lots of tokens" stopped |

- **My pick to show by default:** A + B, with C only in the Store.
- **Free supply stays as today:** +1 per spurt, login days 4/7, alter tiers, Christmas, and the unpublished ★5.
- **First free roll:** right after Growth Spurt 1, through the moment gate (the same gate as ROLL NOW), on its own beat, never stacked with the GROW toast.

## 5. Build steps and who builds them
| # | Step | Touches | Size | Worker |
|---|---|---|---|---|
| 1 | Config: 16 genes, odds, multipliers, pity 60/200, conversion function, `Genetics.GetMultiplier` reads the gene | `Config/Genetics`, `PlayerData` load (convert once, keep the old table as `geneticsOld`) | S | dup-systems (it owns config clean-ups) |
| 2 | Server roll: pity counters, token → roll, Legendary+ server chat line (TextChatService system message, once per roll), gene id saved | `Server/ActionService` (reroll), `DNA` | S | dup-systems |
| 3 | Body: per-gene MuscleRig offsets × group fill; veins/sheen from GS4 | MuscleRig / body builder, look code | M | north-star (did the body look by proportions) |
| 4 | The screen + roll: the existing 3D Genetics screen keeps its kit pieces; a 2.5 s name spin over the player's own body (camera on the character, names flash in rarity colours, the body snaps to the gene), pity bars, odds list, GET ROLLS card | `GeneticsClient`, kit card | M | ui-polish |
| 5 | Gene name under the title on the overhead tag (one line, outlined text, rarity colour) | overhead tag code | S | post-hof (owns the 3-line tag) |
| 6 | First free roll after GS1 through the moment gate | `SpurtMilestoneService` / moment gate | S | playtime |
| 7 | Checks before publish: kid sims (impatient + overstimulated) on the roll; revenue sim on options A-D; then the owner tests | `Calc/` | S | founder |
| 8 | Measure: `Gene_Rolled{rarity}`, `Gene_PityHit`, `Offer_Shown/Tapped_GetRolls` | Analytics | S | dup-systems with step 2 |

**Order:** 1 → 2 → 4 → 3 → 5 → 6. The screen can ship with the name, the multipliers and the width changes first; the shape offsets follow.

**Not doing:** gene slots, combining, a gene book (Decision: later, only if data shows heavy rolling).

## 6. Free-roll income (founder add-on, 10 Dec; proposal only, nothing changed)
**The problem** ([[Calc/2026-12-10 DNA token sources]]):
- Free tokens fell from ~12-45 an hour (the 400-coin desk era, to 14 Oct) to ~0.8 an hour at Alters (now).
- A kid who rolls once every ~75 min never learns to love rolling, so the buy offer has nothing to stand on.
- The owner's memory "DNA sales were high when tokens were plenty" fits: the habit comes first, the sales follow.

**Target:** like Power Lifters' 5 free rolls, a burst at the start, then a steady ~3 rolls an hour while lifting. That's enough to feel the pity bar move, but not enough to reach Legendary pity (60) for free in one sitting.

| Stage (typical free player) | Now (live) | Proposed | Where from |
|---|---|---|---|
| First roll moment (right after GS1) | 1 free reroll | **5 free rolls** (one "STARTER DNA" gift) | new, one-time |
| GS1-6 (~30 min) | ~12/h (+1 per spurt) | ~12/h, unchanged | +1 per Growth Spurt (keep) |
| Alters 1-15 (~8 h) | ~0.8/h | **~3/h** | +1 every alter (~1.9/h) instead of tiers only, + coin roll at 8,000 (~1/h for kids who spend coins), + daily quests ALL 3 = +1, + login days 4/7 |
| LEGEND / stars | ~0.3/h (login); ~1.5/h with the unpublished ★5 token | **~3/h** | ★5 token (built v3569) + coin roll at 8,000 + daily quests + login |

**What that gives a free kid** (odds from section 2; Legendary+ 1.5%, Epic+ 7%, Rare+ 20% a roll):

| Free rolls | When | Rare+ at least once | Epic+ | Legendary+ |
|---|---|---|---|---|
| 5 | the GS1 burst | 67% | 30% | 7% |
| 16 | by the end of GS6 (~30 min) | 97% | 69% | 21% |
| 28 | ~4 h into Alters | ~100% | 87% | 35% |
| 45 | ~10 h | ~100% | 96% | 49% |

- **Free kids** get a real gene (Rare/Epic) in their first half hour and a Legendary chance through the Alters.
- **Mythic** (pity 200) stays a long chase: ~55-60 h free. That's where bundles have value.
- **The buy offer** (section 4) then meets kids who already roll several times an hour and can see "Legendary in N rolls".

**Which existing sources to tune** (smallest first; all are one number or one line):

| # | Change | Now | Proposed | Why |
|---|---|---|---|---|
| 1 | One-time STARTER DNA at the first roll moment | 1 free reroll | 5 free rolls | Power Lifters' 5; ~2/3 of kids see a Rare+ in the first burst |
| 2 | Alter reward (`Alters.TierRewards`) | +1 at Alter 5/10, +2 at 15/20, +3 at 25/30 | **+1 every alter**; keep the tier bonus on top at 5/10/15… | biggest stretch (~8 h) goes from ~0.5/h to ~1.9/h |
| 3 | Coin price (`DNA` shop price) | 25,000 | **8,000** (founder 10 Dec; waits for the owner's final word) | **Same price either way:** the coin packs work out to the same as the roll packs. Huge 80,000 coins = 10 rolls = the 10-pack at 699 R$ (owner OK'd); Large 25,000 = ~3 rolls = the 3-pack at 249. So neither path is a cheaper way to buy rolls. At Alter coin rates (179-328/min) a roll = ~24-45 min of coins, not 75-140. It is also the coin sink the boredom study asked for. Not 400 again (that let kids roll freely and made a gene worthless) |
| 4 | Daily quests: ALL 3 done | (no DNA) | +1 roll a day | a daily reason (boredom fix #5) |
| 5 | Keep as is | +1 per spurt, login days 4/7, ★5 token, Christmas sources | n/a | n/a |

**Revenue check before building:**
- Run the revenue sim (robux-revenue-sim) with free supply ~3/h against today's ~0.8/h.
- A pure "more free = fewer sales" read would cut sales. The 14 Oct history says the opposite (sales were high when rolls were plenty).
- If the sim disagrees, raise ONLY the coin roll price (#3) above 8,000. The coin-pack sizes are fixed (owner rule, 29 Oct: "make the coins fixed values") and never change; the packs then simply buy fewer rolls, which is fine. Keep #1 and #2: they are the habit.

## Contract (dup-systems, 10 Dec; every batch-3 step builds on these exact names)
**Save (server, `data`):**
- `data.genetics.gene`: gene id string, e.g. `"TitanFrame"`. Always set after load: new players get `"Baseline"`, old saves are converted once.
- `data.genetics.grades / frame / bodyType / overall`: kept for old readers. After conversion: grades all `"B"`, `frame` = the gene's `frame`, `bodyType = "Standard"`, `overall = "B"`. Don't build new UI on them.
- `data.geneticsOld`: the pre-rework genetics table (undo / support). Never read in gameplay.
- `data.genePity = { leg = n, myth = n }`: rolls since the last Legendary+ / Mythic, reset on a hit (a Mythic resets both). Replicated like other data keys.
- `data.freeReroll = true` after conversion: the one free NEW GENES roll.
- `data.dnaTokens`: unchanged. 1 token = 1 roll.

**Config (`ReplicatedStorage.Shared.Config.Genetics`):**
- `Genetics.Genes`: list in display order (Common first).
- `Genetics.GeneById[id]` = {
  - `id` (string), `name` ("Titan Frame"), `rarity` (a `Theme.RarityColor` key: Common / Uncommon / Rare / Epic / Legendary / Mythic);
  - `chance` (percent, e.g. 0.65; all 16 sum to 100);
  - `mult = { all = number?, groups = { [groupId] = number } }`. Muscles.Groups ids: Chest, Back, Shoulders, Arms, Core, Legs. A listed group uses its own value, others use `all`, else 1. Never multiplied together;
  - `frame` (`"Standard"` | `"Wide"` | `"VTaper"`): shoulder width through the existing `Genetics.ShoulderWidth(frame)` (1.0 / 1.05 / 1.10);
  - `body = { [groupId] = 0..1 }`: north-star's per-group shape offset strength (multiplied by that group's fill);
  - `veins` (bool): visible veins from GS4 (Freak Density, Mythics);
  - `sheen` (bool): gold-white skin sheen from GS4 (Celestial Genome; Myostatin gets faint gold veins = `veins` + `goldVeins = true`);
  - `line` (short text for the card: "Chest x1.15") }
- `Genetics.Rarities`: list `{ id, chance }` (totals: Common 55, Uncommon 25, Rare 13, Epic 5.5, Legendary 1.3, Mythic 0.2).
- `Genetics.Pity = { Legendary = 60, Mythic = 200 }`: Legendary+ is guaranteed on roll 60, Mythic on roll 200.
- `Genetics.GeneOf(genetics) -> gene` (Baseline if missing); `Genetics.GetMultiplier(genetics, muscleId)` reads the gene when `genetics.gene` is set.

**Gene ids (exact):** Baseline, DenseChest, SturdyLegs, PeakBiceps, WideClavicles, Washboard, WideLats, TreeTrunks, BarrelChest, FastTwitch, Silverback, Mesomorph, TitanFrame, FreakDensity, Myostatin, CelestialGenome.

**Remotes / events:**
- Rolling stays the existing Genetics reroll action (PlayerData.RerollGenetics). Its result adds `gene`, `rarity` and `pity` for ui-polish's spin.
- Legendary+: one server chat line, sent to all clients as PlayerEvent `"GeneChat"` with `{ name = player.DisplayName, gene = id }`; the client shows it in RBXSystem.
- Player attribute `"Gene"`: set by the SERVER (dup-systems, batch-3 #1) = `data.genetics.gene` on join, after conversion and after every roll. Baseline or missing clears it (nil). north-star's body offsets and post-hof's tag both read it.
- Analytics: `Gene_Rolled` (field = rarity), `Gene_PityHit` (field = "Legendary" | "Mythic").
