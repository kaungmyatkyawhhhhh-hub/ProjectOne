---
tags: [gymarc, vfx, auras, lift]
date: 2026-12-14
---
# Aura tier ladder + lift VFX cleanup (14 Dec 2026)

Owner: "our lifting vfx and aura vfx look like an abomination, it must be clean, cool looking, great to flex if harder to get, impressive, not weak in looks, reduce auras because rn theres soo sooo much auras in the game".

Part 2 of [[2026-12-14 GYM ARC - Lift presentation (Silver's Gym study)]]. Saved **v3862** (not published). Backups of the three scripts as they were: `ServerStorage.AuraLift_Before14Dec` (AuraVFX, LiftFX, MachineClient).

## Why it looked like a mess
- **Auras.** Every aura stacked 6-8 emitter layers: sparks, soft dots, theme-icon "mote" stickers, flame shell, wisp haze, ribbons and charms. The level came from rarity or unlock type (pass/xmas = full show), not from how hard it is to get. So a cheap Aura Pack aura looked as busy as a Mythic, and every aura looked like every other one.
- **Lifts.** One heavy rep fired all of these at once:
  - two stacked ForceField shells (the blue "wings");
  - a critical with two shock rings, a crater, a 3-layer crack and 5 shards;
  - three muscle flashes: `FEEL.MuscleFlash`, `MuscleRig.Flash` and the LiftVibe glow;
  - a set-done chalk puff of 20, plus steam.

## The tier ladder (`Shared.VFX.AuraVFX` v7)
The tier comes from `aura.tier` in Config.Auras, found through `Auras.ByLook[equipped look]`. The aura-roll session sets it to the roll tier; exclusives keep their own. `opts.tier` overrides it. Each step adds ONE clear thing:

| Tier | Roll | Adds | Particle rate × |
|---|---|---|---|
| 1 | Common | soft body glow (PointLight 1.2) + rising sparks. Nothing else | 0.55 |
| 2 | Rare | + a thin, faint flame shell behind the body (size 0.7) | 0.70 |
| 3 | Epic | + the full flame shell (0.9); dark smoke for Shadow / Blood Moon / Void; charms for the Christmas auras | 0.85 |
| 4 | Legendary | + 2 spiral ribbons + a soft rim outline (Highlight 0.5) | 1.00 |
| 5 | Mythic | + 3 ribbons + a bright rim (0.2) + star glints on the body | 1.10 |

- Cut for good: the soft "dot" layer, the theme-icon "mote" stickers and the wisp haze. These were most of the noise.
- Glow brightness rises each tier (1.2 → 2.8), and so does its range.
- Other players' auras get one ribbon fewer and half the rate. Phones and low graphics stay at half.
- The flare burst (star + pillar on equip or level-up) is unchanged.
- NorthStar still uses its own NorthStarFX mesh aura.

Preview (Edit, temp rigs, Common → Mythic left to right). Particles don't simulate in an Edit viewport, so only the rims and a ribbon show. Layer counts were checked by script: t1 = 1 layer, t2 = 2, t3 = 2-3, t4 = 2 + 2 ribbons + rim, t5 = 3 + 3 ribbons + rim.
![[refs_2026-12-14_aura_ladder/edit_preview_10_rollables.jpg]]

## Lift VFX changes
- `LiftFX.Drive`: heavy (non-crit) reps get no shell at all, so the blue wings are gone. A CRITICAL keeps one shell (was two), plus speed lines.
- `LiftFX.Critical` (no lift-kit set): one clean ring + the crack. The inner hot core ring and the crater are dropped, and there are 3 shards (was 5). A lift kit's own Critical is unchanged.
- `LiftFX.Steam`: 2 puffs (was 3).
- `MachineClient`:
  - `FEEL.MuscleFlash` on your lockout removed. The muscle now lights once, through MuscleRig's rep flash and the LiftVibe glow.
  - Set-done chalk puff is 8 (was 20).
- Unchanged: the rep pop for lift kits, sweat, sounds, the hype words and the pump bar (part 1).
- No camera kicks: `LiftCamera` stays off.

## Aura audit: 26 auras today and how they're got
Per the aura-roll session, the 10 **rollable** auras, in 5 tiers:

| Roll tier | Auras | Look | Got today (before the roll) |
|---|---|---|---|
| Common 60% | Ember, Frost | ember, frost | 10M / 50M EXP |
| Rare 26% | Storm, Toxic | storm, toxic | 300M EXP / 250K coins |
| Epic 11% | Shadow, Golden | shadow, golden | 750K coins / 1B EXP |
| Legendary 2.5% | Forged (AlterMetal), Gemstone (AlterGem) | forged, gemstone | Alter 15 / Alter 20 |
| Mythic 0.5% | Elemental (AlterElements), Living Legend (AlterLegend) | elemental, living_legend | Alter 25 / Alter 30 |

**Exclusive** (keep their own tier):
- NorthStar: limited, max 100.
- Royal: VIP.
- Inferno, BloodMoon, Void, Neon, Galaxy: Aura Pack.
- BlizzardAura (1,500 Candy Canes), CandyCaneAura (Xmas Pass level 25), FairyLightsAura (800 Candy Canes): Christmas.
- Titan: all Coach quests.
- StarDiamond: 10 Hall of Fame stars.

**Legacy** (hidden unless owned): AlterHuman (Alter 5), AlterStone (Alter 10), StarSilver (2 stars), StarGold (5 stars).

The listed count goes from 26 to 10 rollable + 12 exclusive. Config.Auras is owned by the aura-roll session; I didn't edit it.

**Tier values in Config today that don't match the roll yet** (for the aura-roll session): Shadow t2 should be t3, and AlterGem t5 should be t4.

## Not done / follow-ups
- **Not checked in Play.** Particles can't be seen in Edit, so the live look of the ladder and the trimmed lift hits still needs one Play check, PC + phone.
- **Bench bar dip** (from the body session): on FlatBench, at the bottom of a rep the bar sinks about 0.03-0.06 studs into the UpperTorso at the abs. Fix: raise the Press bottom about 0.08 and move it toward the chest in `LiftMotion`. This is out of my scope, so it's left as a follow-up.
- Event auras with charms at tier 3+ (Candy Cane, Fairy Lights) and Blizzard at tier 4: check that the charms don't crowd the ribbons.
