---
tags: [gymarc, data, founder]
---
# 8 Dec: live data read + Saturday waves 3-4 plan (scheduled founder shift)

Studio was hung all shift: `RobloxStudioBeta.exe` shows "Not Responding" with 15 h of CPU time, and get_studio_state times out. The north-star worker's Edit-mode source scan froze it on 7 Dec at 21:05 UTC. The owner's rule is never to open or restart a Studio ([[never-open-own-studio]]), so this shift worked only on things that don't need Studio.

## Live build (v2872), Creator Hub, read 8 Dec ~13:35 UTC
**Retention (last 56 days):**
- D1 6.37% (benchmark line far above), D7 1.30%, D30 0.25%, DAU/MAU 15.1%.

**New-player cohorts:**

| Cohort | Players | D1 | D2 | D3 |
|---|---|---|---|---|
| 4 Dec | 603 | 6.97% | | |
| 3 Dec | 762 | 5.51% | 3.15% | |
| 2 Dec | 754 | 7.28% | 3.18% | 2.65% |
| 1 Dec | 689 | 7.26% | 2.61% | 2.47% |
| 30 Nov | 660 | 7.73% | 3.64% | 1.82% |
| 29 Nov | 806 | 4.83% | 1.36% | 1.12% |
| 28 Nov | 1,279 | 8.52% | 2.81% | 1.49% |

- **The ads gate is not met.** The live D1 is 5-8%; the gate in [[Founder queue]] is D1 >= 10%. The owner's 300 USD of ads should land on the new build (v2949 + workers), not on v2872. The live game never gets above ~8.5%.

**Error report (last 1 day): 2,098 rows.**
- The spike was 7 Dec 06:30-08:30 (~900 per half hour). It is the daily-reminder NotifyService flood, which is already fixed in v2948-v2949 (saved, not published).
- Every other row is old and known: WaitForChild infinite yield (Roblox ad scripts / slow phones), mesh / PBR / sound fetch fails, the 64 animation-track limit, BodyStages retry warnings.
- There are no new script errors on the live build.

## Saturday waves 3 and 4: no more titles (owner: titles are not rewards)
The plan had the Frost Giant title (26 Dec) and the "Class of 2027" title (2 Jan); both are gone. Each wave is now a different KIND of item, so every Saturday feels new (wave 1 aura, wave 2 trainer):

| Sat | Item | Kind | Price | Why |
|---|---|---|---|---|
| 26 Dec | **Frost Giant skin** (ice-blue skin, frost veins, white breath on reps) | SKIN (Alters variant, perk while worn: +5% EXP) | free on Boxing Day (the Christmas Day phase-3 gift) | Kids see their own body change, which is the core fantasy of the game. The SKINS tab and the skin perks already exist (v2985); FrostTitan skin art is a starting point (`Art/SkinTextures`). |
| 2 Jan | **Sparkler Dumbbells** (New Year sparkler trails on every rep) | GEAR (held, generic `gear` fields like the Gauntlets) | 300 canes | Burns the last canes before the event ends on 7 Jan; New Year look; a visible flex in every lift. Must not copy North Star's custom lift FX: sparks on the bar only, no body FX. |

- Both build with the Blender mesh method ([[vfx-as-blender-meshes]], roblox-3d-model-from-sheet), first studying how top games ran New Year / Boxing Day drops.
- Not built yet: Studio is hung. They are queued.

## Update 8 Dec ~02:10 UTC (second founder shift, Studio still hung): wave 3 = AURORA skin, not Frost Giant
**Bad detail found in the plan:** the game already has three ice-blue skins (FrostSkin, Frostbite, FrostTitan). A fourth one called "Frost Giant" would look like a copy in the SKINS tab, and a free copy is not a reward. So wave 3 is now the **Aurora skin**: northern-lights teal with soft violet patches, glossy (roughness 0.14). Same plan otherwise: free on Sat 26 Dec, +5% EXP while worn.
- Maps made with the clean-skin recipe (no lines, no drawn veins; owner 7 Dec: drawn muscle textures are ugly): `Art/SkinTextures/maps/skin_aurora_color.png` + `_rough.png` (`make_skin_maps.py`, mean #2F9C9A, alt #7A5BD6). Side-by-side check: `Art/SkinTextures/aurora_vs_frost_skins.png` (clearly not another blue, and not Jade/Toxic green).
- The "white breath on reps" idea is dropped with the frost theme. If the skin needs a moment, use a soft teal-violet shimmer on the body when a rep lands (Blender mesh VFX rule), never a particle cloud.

**Study (how top games ran New Year drops, 2025-26):**
- Grow a Garden: New Year event 27 Dec - 3 Jan, a 7-day login streak with firework-themed items and one grand prize.
- Plants vs Brainrots: a midnight countdown (ball drop) that spawns a limited item on the central island.
- Pattern: New Year = fireworks look + a countdown to midnight + "last chance" before the event ends. Sparkler Dumbbells (wave 4, 2 Jan, 300 canes) fit it: sparks on the bar only, ends with the event on 7 Jan.
- Sources: khelnow.com (Grow a Garden New Year rewards; Plants vs Brainrots New Year 2026), about.roblox.com Winter Spotlight 2024.

**Still needs Studio:** upload the 2 Aurora maps, add the Aurora variant to `Config.Alters` (+ `SkinPerks.Aurora = { exp = 0.05, text = "+5% EXP" }`), add waves 3-4 to `Config.Advent.Saturday` (read wave 1/2 entries for the exact fields first), Sparkler Dumbbells model (roblox-3d-model-from-sheet).
