---
tags: [gymarc, research, vfx, monetization]
created: 2026-12-07
---
# LIFT FX: exclusive lifting VFX sets (study + design, 7 Dec 2026, worker lift-fx)

Owner, 7 Dec: "u know vfx on lifting and stuff like this? we can make exclusive vfx change these lifting vfx and also more 3d modeled vfx in blender". He showed the default lift VFX meshes in Blender (shock ring, speed lines, sweat drop, slab shards, 2 flame-bulb aura shells, crack, crater).

## 1. What we have today (Studio, read 7 Dec)
`ReplicatedStorage.Shared.VFX.LiftFX` plays Blender meshes (`GymAssets.LiftVFX`, built by `Art/VFX/lift_vfx.py`) with Blender keyframe curves. Triggers in `MachineClient`:
| Moment | Call | Who sees | How often |
|---|---|---|---|
| Every rep | `repFlash` + EXP pops (UI, not LiftFX) | you | every rep |
| Drive of a heavy / grind rep | `LiftFX.Drive(char, false)`: 2 faint blue aura shells | everyone near | heavy tiers |
| Drive of a CRITICAL | `LiftFX.Drive(char, true)`: gold aura + speed lines | everyone near | 1 in 12 |
| CRITICAL lockout | `LiftFX.Critical`: ring + crack + crater + 5 shards + 0.3 s camera kick | ring/crack: everyone; shards + kick: you | 1 in 12 |
| Heavy lockout | `LiftFX.Sweat` | you | 60% of heavy reps |
| Set done | `LiftFX.Steam` | you | every 10 reps |
CRITICAL = `Gains.BigRep` (Chance 1/12, Multiplier 3), rolled by the server.

## 2. How top games sell effects (study)
| Game | What they sell | How it's shown | Price |
|---|---|---|---|
| Blade Ball | "Explosions" (the hit/kill effect) | crates with odds 50 R$, themed bundles of 2 or 4 items | bundles 399 / 799 |
| RIVALS | "Finishers" (the kill effect) | inside skin bundles and key bundles, never alone | 800 (skin bundle) to 2,199 / 4,999 (key bundles) |
| Murder Mystery 2 | knife "effects" | crates + event shop | crates ~100+ |
| Lift Rock For Eggs (gym genre) | trails with a TRAINING BONUS (+0% to +300%) | Trails menu, coins or Robux | Robux tier ~199 |
| Gym League | auras with big multipliers, packs of aura + gauntlets | pack stand at spawn, live stock counter, preview in glass cases | 1,350-2,199 packs |
| Gym games (Gym Star, Power Lifters) | crits are only a coloured number | n/a | n/a |
Sources: [eldorado RIVALS](https://www.eldorado.gg/blog/?p=13283), [timesaver RIVALS Ultra Key](https://timesaver.gg/products/roblox-rivals-ultra-key-bundle), [Sportskeeda Blade Ball Valentine bundle](https://sportskeeda.com/roblox-news/is-valentine-s-bundle-worth-buying-blade-ball), [Twinfinite Blade Ball crates](https://twinfinite.net/?p=1104783), [allthings.how Lift Rock For Eggs trails](https://allthings.how/lift-rock-for-eggs-how-to-get-trails-and-increase-luck/), our [[2026-12-07 GYM ARC - Gym League monetization study]].

**What sells (our takeaways):**
1. The effect is the **"I hit hard" moment** (Blade Ball explosion, RIVALS finisher). Ours = the CRITICAL lockout: it should be the hero of each set.
2. **Shown in motion, on your own character, before buying** (preview / try-on). Static icons alone undersell an effect.
3. **Themes kids know:** fire, lightning, ice, galaxy/void, gold. Each set has ONE colour idea.
4. In the gym genre, cosmetics with a **training bonus** sell; look-only does not (owner rule 7 Dec: "players wont buy if its look only").
5. **Seen on others** = the shop window (others' CRITICAL rings are visible to everyone near).
6. Tiers step up in price AND spectacle; the top one is the anchor.

## 3. Design: 5 sets (one theme each, every set = 4 moments)
Same timing grammar as the default (anticipation in the drive, white-hot impact at lockout, short fade; ring gone by 0.4 s, floor mark by 0.75 s). All under 1 s. Never covers the face, never over the UI.
| Set | Tier | Heavy drive (aura) | CRITICAL impact (ring + ground) | Debris | Set-done burst | Colours |
|---|---|---|---|---|---|---|
| **FROST SHATTER** | Rare | frost mist shells | ice-crystal ring, frozen floor star | ice spikes burst up + shards | snowflake puff | ice #BDE6FF/#7FC6F0, deep #3E86C8 |
| **INFERNO STOMP** | Epic | flame tongues | fire ring, lava crack | ember rocks | flame burst | orange #FF6A1A, deep red #B3201A |
| **THUNDER SLAM** | Epic+ | electric shell | lightning bolts strike down + blue ring | sparks | bolt burst | cyan #7FE6FF, white, violet #6A5CFF |
| **GALAXY RIFT** | Legendary | starry void shell | rift ring + star shards | star shards | nebula burst | violet #8B5CF6, pink #FF6BD5, white stars |
| **GOLD TITAN** | Mythic | gold flame shells | gold crown ring + gold slab crater | gold coins/slabs | gold burst | gold #FFC94D, white-gold |
**Reduced Motion:** no camera kick, no flash, effects play at 0.6 speed with 60% size, never frozen (stills read as bugs).
**Others:** others see the drive aura and the CRITICAL ring + ground mark (as today); debris and kick are yours only. Cap: max 6 set effects at once per client (oldest dropped), others' sets beyond 60 studs play the default.

## 4. Perk (real boost, only while equipped, one set at a time)
Perk axis = **CRITICAL chance** (base 8% = 1 in 12, crit = x3 EXP). It is not another EXP% that stacks with PUMPED / 2x EXP / auras / North Star, and it makes the bought effect show more often.
| Set | Price | CRITICAL chance | Avg EXP gain |
|---|---|---|---|
| Frost Shatter | 149 | 10% | +3% |
| Inferno Stomp | 299 | 12.5% | +7% |
| Thunder Slam | 449 | 14% | +10% |
| Galaxy Rift | 699 | 17% | +14% |
| Gold Titan | 999 | 20% | +20% |
Avg gain = (1 + 2p) / (1 + 2/12). Free progress is never blocked (default effect + 8% crit stay for everyone).

## 5. Sim (robux-revenue-sim)
`Calc/revenue/liftfx_sim.py` → `liftfx_sim.txt`. (results below)
Base = tricks_sim (high-ARPPU calibration, PUMPED / bundle / North Star built, every lever at its LOW guess). 16 runs, so ranges are wide: read the rank.
| Ladder | Today | Ad peak (new x5, 21 d) |
|---|---|---|
| **A 149/299/449/699/999 (picked)** | **+21% (-26..+39)** | **+7% (-12..+22)** |
| B 99/199/349/499/799 | +18% | +7% |
| C 4 sets 149/349/599/999 | +5% | +3% |
| D 3 sets 199/499/899 | +9% | +2% |
| A, low reach (buried in the Store) | +10% | -1% |
| A, look only | +20% | +2% |
**Pick A.** Reach matters most (buried = no gain at the peak), so the Store tab + PREVIEW on your own character + others seeing your CRITICAL ring are the levers. Look-only loses most of the peak gain (owner rule confirmed). Confirm with a real price test later.
