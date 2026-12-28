---
tags: [city-legends, performance, settings]
created: 2026-12-28
---
# Automatic quality: 60 fps on every device

**Status: first part written and tested offline (28 Dec). Not in Studio, not live. Then: make LOW lighter, and the hard test.**

## The owner's words
"Most players will be playing on low end devices with like 2gb of ram free and most will be on mobile too so their devices cant handle much and they want to play on 60 fps. We need to maintain the highest quality that doesnt disturb or bother the players while having 60+ fps. For my pc, its good and i have 100 fps on the highest quality and i wanna keep playing on the HIGHEST quality, but as default, people should have 60+ fps even on low end devices because most people will be on that and fps matters more than quality to them. and people with average device should have average quality as a default (only if they get 60 fps). and people with high end pc should have the HIGHEST quality if they still maintain 60+ fps"

## What that means
| Device | Default | Rule |
|---|---|---|
| Weak phone, about 2 GB free | low | 60 fps comes before quality |
| Average | average | only while it holds 60 fps, else down |
| Strong PC | HIGHEST | only while it holds 60 fps, else down |

- What a player picks by hand always wins (the owner keeps HIGHEST).
- Cars are never simplified (standing rule). Memory counts as much as fps: a phone with too little memory closes the game.
- Real proof needs a real cheap phone. Studio's phone view does not show a phone's speed.

## The order after the cars (owner, 28 Dec, same evening)
1. **Guns:** "Guns should be realistic and super high quality and identical to where if i post on social media, they wont know if its a game, the sounds too. Also for sounds, do not replace handpicked sounds. Also if a sound is from real life, then find the real life audio, then get it into the game because ai-produced-audio is inaccurate and bad quality. MEGA SWARM"
2. **60 fps** (above).
3. **Hard test:** "after everything, guns, fps optimization, do the ultimate fps test checker on a 2gb free ram simulation in roblox studio"
4. **Trailer, with the best rendering:** "after having good optimization fixed, do the trailer with the Upgrade the entire rendering pipeline to AAA standards" (image lighting, real materials, contact shadows, depth in the air, reflections, tone mapping, subtle bloom, anti-aliasing, motion blur; same on everything; keep gameplay and speed).

## Part 1, written 28 Dec: AUTO
- **One row in Settings:** Quality: AUTO / LOW / MEDIUM / HIGH / ULTRA. The old row "Performance" is gone (LOW is the low-end mode).
- **AUTO** measures every 5 s: fps, memory, how long the graphics chip works per frame. Under 57 fps for 10 s = one step down, under 45 after 5 s, under 30 two steps. 20 s of 60 with room to spare = one step up, only while standing or slow. A step up that did not hold is left alone for 5 minutes, the second time for the whole visit.
- A phone starts on LOW (loading is when memory runs out) and may climb to HIGH. A PC starts on HIGH and may climb to ULTRA.
- **A level picked by hand stays.** An old phone save with a Graphics choice does not count (low-end mode never obeyed it), or weak phones would suddenly start on High.
- Before: a step down only under 28 fps, and a strong PC never went to ULTRA by itself.
- Files: `shared/AutoQuality.lua` (decides), `client/LowEnd.lua` (measures), `MainMenu`, `WorldFx`, `Main.client` (traffic follows a step down). Test: `python tools/perf/auto_quality_test.py`: 10 made-up devices, half an hour each, PASS.

## Honest: what is still open
- The devices in the test are made up. A **very weak phone that needs 24 ms on LOW stays at 40 fps**: AUTO can't fix that, LOW itself must cost less. That is part 2.
- "2 GB free" can't be switched on in Studio: Roblox has a function for a memory limit (`Stats:SetHarmonyMemoryTarget`), but only for its own tests. The hard test measures what the game needs on LOW (memory, triangles, draw calls, slow frames) against the limits of a weak phone. The last proof is a real cheap phone.

**First Play (28 Dec):** it judged the PC during a loading freeze (0 fps) and went to Low. Now frames over half a second don't count, and a window that was mostly frozen is measured again. Still to test: a PC that isn't busy must climb back to the highest level.
