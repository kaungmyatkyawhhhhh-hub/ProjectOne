---
tags: [gymarc, map, overhaul]
created: 2026-12-15
---
# West zone pass: Silver's-style depth, first zone (v3898, 15 Dec)
Owner: "start?" on the ChatGPT-vs-Silver's map plan. Scope: the Starter half of the one big gym (x -44..44, z -4..-90) + the back hall's rear wall. **One zone first; roll out after the owner's OK.**

**Recipe source:** a NEW ChatGPT chat (not "Silvers Gym References", which the bodies session was using): https://chatgpt.com/c/6b20561a-20d8-83ec-9cd8-a2b9b93643fc. Paintover picked: `Screenshots/west_zone_2026-12-15/chatgpt_paintover_2.png`. Its numbers were used as given, mapped to our coords (its Z = -4 - ours).

## Done
- **Palette:** west/front walls #26282C, low window walls #393B40, ceiling #11151B (hall + back hall), floor #292929, west zone mats (FreeWeights, Power) #1F2022. Back hall side walls #26282C. Old values on each part (`WZ_OrigColor` / `WZ_OrigMat`).
- **Brick feature wall:** back hall rear wall (all BackWallN* + YardDoorFill) = Brick #1B1C20. (#393B40 rendered tan under the wall washers; #1B1C20 reads as dark brick.)
- **Beams** (`Gym.StarterGym.WestZonePass.Beams`): 3 primary 88 x 3.5 x 3 along X at z -18.25, -44.5, -71 (bottom y 22.5, placed between the pendant rows and ceiling panels), header beam at z -89.3, 2 secondary 1.8 x 2.5 along Z at x -12, 18. #11151B GA_PaintedSteel.
- **Pillars** (`.Pillars`, 6): wall pilasters 3.5 wide x 2.5 deep, concrete #393B40, dark base 1.5 high, cap, gold band at y 22, warm sconce (FFF0D6, 0.6, range 12, up) at y 11. West wall z -5.75, -24.25, -56, -87.25; front wall x -7.5, 7.25 (door). No freestanding columns.
- **Mirror bank:** the existing `WallDecor.MirrorPanel` (PhotoMode path kept) resized to 15 x 11 (y 1.5..12.5, z -22.5..-7.5) between two pillars, metal frame + 2 mullions, #56606A reflectance 0.3. The poster that was there is in `ServerStorage.Backup_WestZone15Dec`; the wall fan moved up 7.5.
- **Champion stage** (`.ChampionPlatform`): back hall east of the Winter Yard door, 12 x 9 x 1.6, gold edge trim, "GYM ARC CHAMPION" nameplate, 14 x 15 brick backdrop, gold #1 emblem, warm spotlight. **Empty on purpose:** `ChampionSlot` part marks where the champion stands (facing +Z, 8-10 tall, max 7.5 wide). The old puffy GIANT rig was tried and removed. The bodies session was told.
- Backups: `ServerStorage.Backup_WestZone15Dec` (Shell, CleanVibey, WallDecor copies + poster). 60 new parts. Edit-mode shots only, **not Play-tested**; runtime look depends on GymMoodClient/lighting session values.

## Not done (next)
- **Second champion stage** (no free side-wall bay in this half; maybe in the Pro half).
- **Plate racks:** 4 horizontal wall racks + plate trees need new Blender models (roblox-3d-model-from-sheet). ChatGPT sizes: horizontal 6.5 x 2 x 3.5, tree 2.5 x 2.5 x 5.5, large plate 2.0 dia.
- **Equipment scale** (frames +30-50%, cushions +40%, bars +20%) left to the lifting/equipment sessions: touches lift animations.
- **Floor:** ChatGPT wants per-machine pads #202226 + broken gold CORNER marks instead of full lines; not done.
- **Coach Dex shop** is still a cartoon stall (spec: real counters).
- Wainscot (2.5 high #393B40 + #777D85 cap) skipped: almost no plain wall left after windows/mirror.
- ChatGPT's Lighting numbers (Brightness 2, exposure 0.10, bloom 0.12/18/1.4, grade contrast 0.08 sat -0.06) NOT applied: the lighting session owns Lighting.
- Roll the palette, beams and pillars out to the Pro half once the owner likes this zone.
