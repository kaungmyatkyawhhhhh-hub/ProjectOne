---
date: 2026-10-21
tags: [gymarc, progress]
status: done
---
Back to [[00 GYM ARC Home|GYM ARC Home]]

# 2026-10-21 GYM ARC Trainer rolls and the new trainers 5-8

Prompts: [[2026-10-21 GYM ARC Prompt - 24 Trainer rolls]], [[2026-10-21 GYM ARC Prompt - 25 New trainers 5-8]] (with the owner's decisions on 24). Feature: [[GYM ARC - Personal Trainers]] (section "Trainer rolls"). Odds and boosts below are the 21 Oct values; they were changed on 22 and 23 Oct, and the free trainer slots ended 28 Oct (slots: [[GYM ARC - Personal Trainers]]; odds: see [[2026-10-23 GYM ARC Trainer odds and group gift]]).

## Roll system
- 8 trainers in 8 rarities; the 4 coaches are Common to Epic. Coins only, odds shown everywhere, pity (Epic every 100 rolls). Old saves keep their coaches.
- Trainer Agency window, Auto Roll, auto-delete, Roll x3 from Growth Spurt 2, roll animation (rarer = bigger), server-wide announcements, odds boards over the 3 desks.
- Inventory > Trainers: slots 1 / 2 at Spurt 2 / 3 at the first alter / +1 pass; duplicates can fill several slots; Golden from 5 copies (1.5x). Boosts capped at +400%.
- Price = 1.6 min of coins at your stage.

## The trainers 5-8
**Duke Ironside** (Legendary powerlifting coach), **Volta** (Mythic strongwoman), **The Shadow** (Secret, hood with glowing eyes), **Atlas** (Eternal, living white marble statue with gold veins). They replaced the placeholders Coach Atlas / Blaze / Shade / Aeon; ids unchanged, so saves keep working.
- Own idles (chalk clap + neck crack; bouncing + shadow-boxing; watching you; double biceps every 8 s), equip lines for all 8, small auras (max ~15 particles, no shadows).
- Rendered icons + reveal pictures for all 8 (and the Secret silhouette) on the Agency list, boards, Trainers tab and roll reveal.
- Owner decisions (21 Oct): odds Mythic 0.6%, Secret 0.15%, Eternal 0.035%, Common 50.215%; Coach Nia +15% stamina regen; gains cap +1 per alter tier and a MAX BOOST tag.

## Measured 21 Oct (`lune run tests/trainers`, all 19 suites pass)
First Epic+ ~20 min, Legendary ~57 min, Mythic ~3.4 h, Secret ~14.6 h, Eternal ~76 h. 400,000 simulated rolls matched the odds (first version).

## Tested (Studio, fresh test player, nothing saved)
All 8 on stage, the new four as followers, forced Legendary / Secret / Eternal rolls, 200 server rolls with pity reset, Golden Sam (+7.5% EXP), slots with pass, Agency at 667 x 375. No script errors.

## Open (as of 21 Oct)
- Volta uses Roblox's "Chill" face with a ponytail and side locks (no lashes face in the list). OK, or pick a face id?
- 32 new images uploaded (7 clothing templates, 8 marble maps incl. a retake, 17 pictures): check the group owns them in the Creator Dashboard.
- Atlas's gold veins are a texture pattern (MaterialVariant, 6 studs a tile): look at him up close.
- MAX BOOST tag only checked by hand (the cap needs very big boosts). The gains boost still goes through the overall gains cap (`Config.Gains`), so very high trainer boosts can hit it.
- The old Cardio Coach (stamina refill) and Pump Coach (pump) perks are gone. OK?
- The 3 Agency boards stand behind the old desks: check in each gym.
- (The rolls note asked whether to raise the price to 2 min a roll for slower Mythic / Secret; later odds changes superseded that.)

## Screenshots
![[GYM ARC/Screenshots/trainers_5_8/all_8_lineup.jpg]]
![[GYM ARC/Screenshots/trainers_5_8/agency_board.jpg]]
![[GYM ARC/Screenshots/trainers_5_8/agency_window.jpg]]
![[GYM ARC/Screenshots/trainers_5_8/reveal_duke.jpg]]
![[GYM ARC/Screenshots/trainers_5_8/reveal_shadow.jpg]]
![[GYM ARC/Screenshots/trainers_5_8/reveal_atlas.jpg]]
![[GYM ARC/Screenshots/trainers_5_8/inventory_trainers.jpg]]
![[GYM ARC/Screenshots/trainers_5_8/following_shadow_atlas.jpg]]
![[GYM ARC/Screenshots/trainers_5_8/max_boost_tag.jpg]]
![[GYM ARC/Screenshots/trainers_5_8/icons_and_reveal_pictures.png]]
![[GYM ARC/Screenshots/trainer_rolls/agency.jpg]]
![[GYM ARC/Screenshots/trainer_rolls/agency_phone.jpg]]
![[GYM ARC/Screenshots/trainer_rolls/pull_common.jpg]]
![[GYM ARC/Screenshots/trainer_rolls/pull_legendary_phone.jpg]]
![[GYM ARC/Screenshots/trainer_rolls/pull_eternal.jpg]]
![[GYM ARC/Screenshots/trainer_rolls/inventory_trainers.jpg]]
![[GYM ARC/Screenshots/trainer_rolls/followers_eternal_mythic.jpg]]
