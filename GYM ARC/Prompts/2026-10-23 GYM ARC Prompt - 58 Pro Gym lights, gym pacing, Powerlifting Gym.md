---
date: 2026-10-23
tags: [gymarc, prompt]
status: done
---
# 58 + 62 Pro Gym lights and windows, gym pacing, Powerlifting Gym and its front

Back to [[00 GYM ARC Home|GYM ARC Home]]

Both prompts are built. What exists, with script names, backups and open points: [[2026-10-23 GYM ARC Pro Gym lights and Powerlifting Gym]] (prompt 58, commit 1716bc7), [[2026-10-23 GYM ARC Powerlifting front and Pro Gym view]] (prompt 62, commit f34ba11), [[GYM ARC - Powerlifting Gym]], [[GYM ARC - Pro Gym expansion]]. Follow-up: [[2026-10-23 GYM ARC Prompt - 62b Far city and valley ground]]. This note keeps the owner's intent and design rules.

Design source: `GYM ARC\2026-10-20 GYM ARC Gameplay plan.md` (Gyms and machines, Gym bro details). Standing rules in both: follow CLAUDE.md Speed rules, mobile first, never undo the owner's manual Studio changes, back up before changing.

## Gym ladder (owner, 23 Oct: not a new gym every spurt)
| Growth Spurt | Gym | Note |
|---|---|---|
| Start | Starter Gym | |
| 1 | Beach Gym | |
| 2 | none | trainers, arm wrestling, Regional Show stay here |
| 3 | Pro Gym (moved from 2) | players who had unlocked it keep access |
| 4 | none | National Show and other planned non-gym unlocks |
| 5 | Powerlifting Gym | new |
| 7'0" | Golden Era Gym + Body Alters | later |

Garage Gym and Strongman Yard are cut for now (idea kept under "Later" in the gameplay plan). The +10% gym bonus steps go per gym in order (Starter, Beach, Pro, Powerlifting). A spurt without a gym must still feel big: the popup lists what unlocks.

## Pro Gym
- Light colour is white (cool, ~5500-6500K). Gold is only a material accent on machines and trim, never a light colour. Bright, even, premium light; no dark corners or orange tint; only a few lights cast shadows (phone speed).
- No welcome counter or front desk.
- Big floor-to-ceiling windows looking DOWN on a city that reads as a city from every window (posing mats and cardio row too): ground plane, streets with lights, buildings low near and tall far, lit windows at night, landmarks, soft haze and hills. Cheap: far low-poly blocks, no collisions or shadows, anchored, drawn only near the Pro Gym. Cover the cliff edge with greenery and rocks; hide the backs of town buildings.

## Powerlifting Gym
- A serious, loud, raw strength gym ("Chalk, deadlift platforms, heavy bars, record board"): big old brick + steel warehouse, dark rubber floor, chalk dust and bowls, black and steel with RED accents, white industrial lamps (no yellow neon), original slang banners, no brands. Full-server size, wide paths for 7'0" players. Heaviest weight tiers so far, starting at the Pro Gym's top with the same step and unlock rule. All numbers in config.
- Feature: RECORD BOARD + PR BELL (server best per lift plus saved all-time top 3; bell and toast only inside this gym; beating a record turns three judge lights white "GOOD LIFT"). Optional "MEET" every ~10 min: 60 s where competition-platform PRs give +20% EXP.
- **Front (owner review of 58):** it was a plain black box hidden behind town buildings, reached by a narrow alley with a small rusty door. It needs a real street front like the other two, so the three read as one "gym row" (Powerlifting - Starter - Pro): brick below, ribbed steel above, tall lit windows, roll-up door, big lit "POWERLIFTING" sign with "GYM ARC" under it, sawtooth roof, no blank black walls, not taller than the tallest neighbours.
- **Locked state:** roll-up door down with a black + white "UNLOCKS AT GROWTH SPURT 5" sign and padlock (white text, not red "LOCKED"), toast with progress on tap; rolled up when unlocked.
