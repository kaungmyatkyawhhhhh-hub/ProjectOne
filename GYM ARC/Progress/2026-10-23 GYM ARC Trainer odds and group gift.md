---
date: 2026-10-23
tags: [gymarc, progress, trainers]
status: done
---
Back to [[00 GYM ARC Home|GYM ARC Home]]

# 2026-10-23 GYM ARC Trainer rarities, odds, boosts, roll reveal and group gift

Feature: [[GYM ARC - Personal Trainers]]. Prompts: [[2026-10-23 GYM ARC Prompt - Trainer rarities, odds and group gift]], [[2026-10-22 GYM ARC Prompt - 27b Rarity roll reveal and trainer boost fix]], [[2026-10-22 GYM ARC Prompt - 27c Trainer boost numbers]]. Before: [[2026-10-22 GYM ARC Trainer Agency redesign]]. Game commit c97fbbc. Values here are as of 23 Oct.

## Odds and BASE boosts (Config/Trainers, adds up to exactly 100%)
| Trainer | Rarity | Chance | BASE boost |
|---|---|---|---|
| Coach Sam | Common | 30% | +5% EXP |
| Coach Nia | Uncommon | 25% | +8% coins, +12% stamina regen |
| Coach Lou | Rare | 20% | +12% EXP, +8% max stamina |
| Coach Rex | Epic | 17% | +20% EXP and coins |
| Duke Ironside | Legendary | 5.75% | +35% EXP and coins, +9% progress |
| Volta | Legendary (was Mythic) | 1.5% | +35% EXP and coins, +9% progress (was +50% / +14%) |
| The Shadow | Mythic (was Secret) | 0.6% | +50% EXP and coins, +14% progress (was +65% / +18%) |
| Atlas | Secret (was Eternal) | 0.15% | +65% EXP and coins, +18% progress (was +75% / +25%) |

- Each trainer has his own chance; a rarity's chance is its trainers' added up (Legendary 7.25%). The Eternal rarity is gone (no trainer uses it).
- Chances always show as percentages, with decimals where needed ("5.75%", "0.15%").
- **Pacing** (minutes of coins at the player's stage; the tests measure it):

| First ... or better | Rolls | Time |
|---|---|---|
| Epic | ~4 | ~6 min |
| Legendary | ~12 | ~20 min |
| Mythic (The Shadow) | ~134 | ~3.6 h |
| Secret (Atlas) | ~674 | ~18 h |

## Stages, levels and cap (prompt 27c)
- Stages: BASE x1, IRON-BORN x1.25, BEAST-MODE x1.5, COLOSSUS x1.75, LIMITLESS x2. Levels: LV 1 +0% up to LV 20 +10%. So LIMITLESS LV 20 = 2.2x the BASE boost. Second boosts scale the same way (BASE proportions from prompt 25).
- Total cap: +400% per kind.

## Rolling
- **Pity:** "LEGENDARY GUARANTEED IN 100 ROLLS" (Legendary or better). Everyone's pity count was kept.
- **Auto Roll:** stops on Legendary or better. **Auto-delete** toggles: Common / Uncommon duplicates.
- **Hidden:** "???" until owned applies only to Atlas. The Shadow shows his name and silhouette.
- **Server-wide message:** only for The Shadow and Atlas.
- **Free rolls** (`freeRolls`) are used before coins (ROLL shows "FREE"; Auto Roll uses them too).

## Roll reveal, first version (27b; replaced the same day)
**Prompt 49 was built on 22 Oct and replaces this reveal:** see [[2026-10-22 GYM ARC Roll reveal screen]] (`Config/RollReveal`). Kept as history:
The card back and flip are gone; backdrop, full-body art, rarity pill, NAME, boost, speech bubble and TAP TO CONTINUE stay.
- Common / Uncommon: card drops in with a small bounce and pop (~0.6 s).
- Rare: an orb in the rarity color floats in, pulses twice, bursts into the card with a small shake and sparks (~1.2 s).
- Epic: slower, bigger pulses, purple tint from the screen edges, bigger burst (~1.8 s).
- Legendary and better: screen darkens around the orb, pulses slow almost to a stop, hard white flash, light rays and shockwave ring, card lands with an overshoot (1.2 -> 1.0), NAME slams in last (~3 s). Rays and ring in the rarity color (Legendary gold, Mythic red, Secret grey). Old extras stay (Mythic lightning, stars and cheer).
- Textures from the aura VFX set (shockwave_ring, spark_star, rim_glow); sounds from the Body Alter set (pulse = thump + rising chime).
- X3: one card at a time in the middle, best last, then all three. A tap skips straight to the three.
- Auto Roll: quick drop, except Epic or better (full reveal, and Auto stops on Legendary or better, see above; on 22 Oct it stopped on Epic or better).
- Reduced Motion: no shake, shorter softer flash.
- Duplicate line: "x2 · 2/3 to IRON-BORN" (3 or more: "x3 · READY: EVOLVE TO IRON-BORN"), always the real stage name (prompts 48 / 49 drop "???"). NEW! comes from the server: only the first copy of that trainer at any stage.

## MY TRAINERS
The picked trainer's stat pills show his real boost (stage x level). Next to EQUIP: the real total of the trainers following you, after the cap ("TOTAL +177% EXP (MAX +400%)", other kinds under it). EVOLUTIONS note reads the current multipliers.

## Rebalance gifts
- A player who already owned trainers gets, once at join, +500 coins and 1 free roll, and after the menu the popup "TRAINER BOOSTS WERE REBALANCED / A gift for you: +500 coins and 1 free roll". Saved as `rebalance` (0 not checked, 1 given, 2 seen). Players with no trainers are just marked done.
- Owners of Volta, The Shadow or Atlas keep trainers, levels and evolutions but their boosts went down, so they get the popup and gift once more (`trainers.rebalance2`).

## Group welcome gift (`GroupGiftService`)
- Members of group 33151111 (owns GYM ARC), once (saved in `groupGift`): 1,000 coins, 1 free roll, the CREW MEMBER title (Rare, Social) and Coach Lou at BASE LV 1.
- "WELCOME, CREW MEMBER!" toast, then the normal reveal ("NEW!" or a dupe). Waits until the player is really playing and the tutorial is over. A brand-new player never also gets the old rebalance gift.

## Studio test hooks
`TestTrainers` (takes a level, e.g. "AeonCoach@5#20,PumpCoach@3#12"), `TestRebalanceGift` = true (replays the gift when `TestTrainers` is set), `TestRollTrainer = "BlazeCoach"` (forces a trainer), `TestGroupGift = true` (acts as a group member). Logic tests: `lune run tests/trainers`, all pass.

## Tested / not tested
- Studio 844x390: Agency grid with new odds; forced Volta, The Shadow, Atlas (server message for Shadow and Atlas, not Volta); group gift on a fresh save (+1,000 coins exactly, Coach Lou NEW!, free roll, title).
- 27b was tested at PC size only (1215 x 730); the reveals were tested at 844 x 390 on 23 Oct, and prompt 49 also at 667 x 375.
- Not tested live: a real group account; the second rebalance popup for an old Volta / Shadow / Atlas save (checked by reading code; the test hook adds trainers after the join check).

## History
- 22 Oct (27b): fixed the boost bug where each stage doubled (x1, x2, x4, x8, x16) times level, so a LIMITLESS Atlas at LV 1 was +2424%. New stages x1 to x4 with LV 20 +25% and lower BASE boosts (Atlas +30%, top +150%).
- 22 Oct (27c): owner found +30% too low for an Eternal and asked to lower what evolving adds, not the starting boost. Gave the stages and BASE values above (Atlas +75%, LIMITLESS LV 20 +165%).
- 23 Oct: rarities moved down, Atlas BASE +65%, new odds, group gift.

## Screenshots
![[GYM ARC/Screenshots/reveal27b/common_drop_final.jpg]]
![[GYM ARC/Screenshots/reveal27b/epic_orb_purple_edges.jpg]]
![[GYM ARC/Screenshots/reveal27b/epic_final.jpg]]
![[GYM ARC/Screenshots/reveal27b/legendary_orb_darkening.jpg]]
![[GYM ARC/Screenshots/reveal27b/legendary_rays_landing.jpg]]
![[GYM ARC/Screenshots/reveal27b/x3_mythic_last.jpg]]
![[GYM ARC/Screenshots/reveal27b/x3_all_together.jpg]]
![[GYM ARC/Screenshots/reveal27b/x3_skipped.jpg]]
![[GYM ARC/Screenshots/reveal27b/my_trainers_total.jpg]]
![[GYM ARC/Screenshots/reveal27b/rebalance_gift_popup.jpg]]
![[GYM ARC/Screenshots/reveal27b/my_trainers_27c.jpg]]
![[GYM ARC/Screenshots/trainer_odds/01_agency_new_odds.jpg]]
![[GYM ARC/Screenshots/trainer_odds/02_roll_volta_legendary.jpg]]
![[GYM ARC/Screenshots/trainer_odds/03_roll_shadow_mythic.jpg]]
![[GYM ARC/Screenshots/trainer_odds/04_roll_atlas_secret.jpg]]
![[GYM ARC/Screenshots/trainer_odds/05_group_gift_coach_lou.jpg]]
