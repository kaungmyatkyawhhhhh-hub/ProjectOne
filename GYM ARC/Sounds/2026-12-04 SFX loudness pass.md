---
tags: [gymarc, sound]
date: 2026-12-04
---
# SFX loudness pass (4 Dec 2026)
Owner: "dont be weak on sound & sfx too. and also u have to verify if the sfx is too quiet or too loud ... some sfx are like too quiet and i cant hear".

## Method (repeatable, no Studio needed)
1. Read every entry of Config/Sounds: ids, volume, group. Group volumes in Shared/Audio: Gameplay 0.9, UI 0.55, Music 0.22.
2. In Chrome on create.roblox.com: `assetdelivery.roblox.com/v2/assetId/<id>` (with cookies) gives a CDN url, then fetch and `decodeAudioData`.
3. Loudness = the loudest 100 ms RMS window (inside maxLength), in dBFS.
4. Effective level = loudness + 20·log10(volume × group volume). That's what the player hears at full settings before 3D distance.
5. Music reference: the menu/starter track sits at about **-23 dB** effective.

## What was wrong (effective dB, before)
| Sound | Before | Problem |
|---|---|---|
| SetComplete (every 10 reps) | -64 | silent: the file itself is -50 dB |
| RepTick (every rep) | -77 | silent |
| GrowthSpurt | -36 | a big moment 13 dB under the music |
| LevelUp | -48 | can't hear |
| TitleUnlocked | -50 | can't hear |
| AuraBurst / GeneticsBurst | -50 / -52 | can't hear |
| QuestComplete / StorePurchase / ShopBuy | -37 / -40 / -39 | too quiet for rewards |
| GoodLift, PumpFull, PlateKnock | about -36 | buried under the music |
| Click / Select / TabTick | -32 to -36 | soft |
| DialogBlip, ArmTap, SpotPush, CameraShutter, MirrorOpen, PosingCue | -54 to -73 | silent |
| GeneticsShimmer | -77 | silent |

## Targets (effective, after the SoundGroup)
- Big moments (spurt, PR, level up, unlocks, purchases, quests, wins): **-18**
- Lifting feedback (set done, good lift, pump full, crowd, out of stamina, clank, chalk): **-22**
- Repeating per-rep sounds (plate knock, grunt, breath, rattles): **-27**; the rep tick **-30**
- UI clicks / dialog: **-28**
- World sounds (court, skate, Hall of Fame): raised only when under -32, to -30.
- Raise only when more than 3 dB under the target. Lower only when more than 6 dB over (to the target + 3). Volume is capped at 4.

## Swaps (file too quiet even at volume 4)
- SetComplete: 9116750726 (Metal Plate Impact) at basePitch 0.85, a heavy plate set-down
- RepTick, ArmTap, SpotPush, DialogBlip: 15675059323 (the UI click; the blip at pitch 1.25)
- GeneticsShimmer: 9126073302
- TitleUnlocked: 1841173364
- AuraBurst, GeneticsBurst: 9125484526 (the Hall of Fame boom)

Status: applied 4 Dec night (74 entries changed, 9 swaps); 0 console errors in Play. Backup: ServerStorage.UIFix_Before4Dec.Sounds.
