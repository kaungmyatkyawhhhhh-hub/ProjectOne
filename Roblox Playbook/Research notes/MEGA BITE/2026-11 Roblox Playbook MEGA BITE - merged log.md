---
tags: [log, merged]
created: 2026-12-23
---
# 2026-11 Roblox Playbook MEGA BITE - merged log

Short notes from 2026-11 that few or no other notes pointed to, merged on 23 Dec 2026. Each `##` heading is the old note's name; a quoted status line is what that note said then and may be out of date. Originals: git commit `dea90f46e`.

## 2026-11-09 MEGA BITE - Notes - Fisch visual check

### Fisch models: direct visual check (screenshots viewed in the built-in browser, 9 Nov 2026)

The text-only researcher could not view images. These observations come from looking at in-game screenshots of Fisch (YouTube thumbnails / gameplay frames found via Bing Images, queries "fisch roblox megalodon fish model" and "fisch roblox bestiary fish models great white shark").

#### Takeaway
Fisch's sharks are **low-poly, flat-shaded (faceted) models with hard edges and 2-4 flat colour regions**, not smooth subdivided "Pixar" models and not painted textures. The quality comes from strong angular shapes, a clean two-tone colour split, a glowing eye and a big open toothy mouth, all of which read instantly in Roblox's lighting and on phones.

#### What the Megalodon looks like (gameplay frame, "Catching the new Megalodon fish on roblox Fisch", YouTube, ~1 yr ago)
- **Geometry:** low-poly; every face is visible as a flat facet (no smooth shading); hard edges everywhere. Few polygons but well placed.
- **Head:** a wedge with a flat top plane and an angular brow ridge that hoods the eye; the snout is a blunt faceted cone.
- **Eye:** a glowing cyan/light-blue emissive eye (the brightest point on the model), under the brow.
- **Mouth:** wide open, dark maroon/brown interior, a row of white triangular teeth on the top AND bottom jaw (a zig-zag), reaching back under the eye.
- **Colour:** two flat colours: deep navy/steel blue on top, white belly. The boundary is a **zig-zag / jagged line** (looks like the low-poly edge between two vertex-colour regions), running from the mouth corner along the flank to the tail.
- **Details:** dark gill slits as cut-in lines behind the mouth; fins are thin angular plates (dorsal tall triangle, long pectorals, angular crescent tail with the upper lobe bigger).
- **Scale:** huge next to the player's boat (a hunt/boss fish); seen from 20-60 studs.

#### What the Great White looks like (thumbnails "Fisch: How To Catch The Great White Shark", "GREAT WHITE SHARK (BEST ROD)")
- Same style: low-poly faceted, grey top / white belly in flat colours, long slender body, tall triangular dorsal, crescent tail, small mouth line; no texture detail at all.

#### Other Fisch-style notes
- Variants are recolours / material swaps (the Phantom Megalodon is a translucent/neon version; a red "Ancient"-style one appears in thumbnails), matching the DevForum Creator Spotlight (fish recoloured per part by script).
- The look fits Roblox's own plastic, sunlit aesthetic: SmoothPlastic-like surfaces with flat colours, so models look "native" and clean.

#### Implication for MEGA BITE (inference)
- Our smooth subdivided shark fights the Roblox look and still looks "inflated". The proven Roblox route is **low-poly + flat shading + per-region flat colours (or a tiny palette texture) + emissive eyes + a big toothy open mouth**, with angular planes on the head/brow/jaw.
- This is also much easier to do well by code: fewer vertices, deliberate facets, colour per face region instead of baked gradients.

## 2026-11-09 Research - Bite VFX (Gabriel Aguiar tutorial watched)

### Research: Bite attack VFX (video watched 9 Nov 23:20)

Video: "Unity VFX Graph - Pokemon Bite Attack" (Gabriel Aguiar Prod., 19:50, 21K views) https://www.youtube.com/watch?v=YtrOYF8r7lc
Watched: full transcript + key frames (original game reference, final effect, texture painting, sparks, flare). The effect idea (two rows of glowing teeth snapping shut) is generic; we make our own textures and shark styling, no Pokemon art.

#### How the effect is built (4 layers, total ~0.5 s)
1. **Top teeth + bottom teeth**: ONE flat image each (lightest way; mesh/trail not needed). One particle per row, burst 1.
   - Lifetime **0.3 s**. Start offset **+-1.2** units above/below the centre, then velocity from a curve over the lifetime: **-1 -> 0** (fast at the start, stops at the centre), multiplier **7**. Bottom row = the same, negated.
   - Size 1 (sized against a character-size cube), scale constant.
   - Colour over life: gradient **deep red (H~5) -> orange**, HDR intensity **2.5-3**; alpha key pushed late so it fades only at the end.
2. **Teeth texture** (Krita, 2048 px, black bg): soft hair brush ~350 px, paint a short vertical stroke with a pointy end, erase 30% on top and sides, smear the tip down; **Motion blur 90 deg, max length** (the glowy streaked look). Row = 6 small teeth + a bigger fang each side + smaller ones outside; bottom row = copy rotated 180 deg and **shifted so the big fangs sit BETWEEN the top fangs** (interlock). Export top and bottom separately, alpha on.
3. **Sparks**: burst **30**, **delay 0.27 s** (the moment the jaws meet), spawn in a sphere r=0.1, velocity random **3-10**, aligned to velocity, stretched (scale X 0.15, Y 0.8), size random 0.1-0.8 shrinking over life, lifetime 0.1-0.8, gravity random -7 to -9. Colour: random between a saturated reddish-orange (intensity 3-4) and a less saturated one (2.5) = extra punch.
4. **Flare**: 1 particle, same 0.27 delay, size random 2-3 shrinking fast, lifetime **0.18-0.2**, random rotation 0-360, reddish orange. Texture = soft big dot + smaller brighter dot + a thin horizontal and vertical streak.
- Original game look (frame at 0:21): bright yellow-orange teeth, radial speed lines behind, dark slash shapes - bold comic punch.

#### MEGA BITE version (Roblox)
- Teeth: two BillboardGui ImageLabels (or Attachment ParticleEmitters with :Emit(1)), LightInfluence 0, tween Position from +-1.2*size to 0 with **Quad/Expo Out over 0.3 s**, ImageColor3 red->orange, fade ImageTransparency in the last 30%.
- Sparks: ParticleEmitter, LightEmission 1, Orientation VelocityParallel, Squash for the stretch, Speed 3-10 (x studs scale), Acceleration (0,-25,0), Lifetime 0.1-0.8, Size big->0, SpreadAngle 180, `task.delay(0.27, function() e:Emit(30) end)`.
- Flare: ParticleEmitter Emit(1) at 0.27 s, Size 2-3 -> 0 over 0.2 s, Rotation random, LightEmission 1.
- Shark style: white/cyan teeth glow for a normal bite, red/orange for a crit or a big creature; play on the Bite animation's "Snap" marker (frame 9), with the bite sound.
- Textures made by code the same way (soft strokes + 90 deg motion blur): `MEGA BITE\Art\VFX\bite_top_teeth.png`, `bite_bottom_teeth.png` (interlocking), `bite_flare.png`, `bite_spark.png`, preview `bite_preview.png`.

## 2026-11-09 Research - Sound skills for Claude

### Research - Sound skills for Claude (9 Nov 2026)

Owner: "so we need sound skill for u right, lets find it" (for the MEGA BITE shark animations).

| Found | What it is | Verdict |
|---|---|---|
| Owner's claude.ai skills / plugin directory | nothing for game SFX (only music generators, a web-UI sound pack, social-media tools) | none fit |
| zeveck/audiogen | ElevenLabs API: SFX, voice, music. Paid plan = commercial rights; free tier needs attribution | best AI option, but needs a paid ElevenLabs plan + the owner's API key |
| noizai sound-fx | Noiz text-to-sound API, cost and output licence not stated | skip (licence unclear) |
| popey game-audio | guidance only (mixing, ducking, categories) | the vault research already covers this |
| akillness game-sounds | sounds for the coding agent itself, not for games | not relevant |
| pyfxr / jfxr | sfxr-style synthesis libraries (code-made retro/UI sounds) | use for UI pops, bubbles, whooshes |
| Roblox Studio MCP `search_asset` (assetType Audio) | searches Creator Store audio from Claude | main source: licensed Roblox/partner SFX, free |

Decided: our own skill **roblox-game-sounds** (proposed 9 Nov): Creator Store audio via Studio first, own synthesis/CC0 second, ElevenLabs only after the owner approves a paid plan. Layering, variation, phone loudness (-16 to -18 LUFS), animation markers, a Sounds module.

Sources: skillsmp.com/skills/zeveck-audiogen-claude-skills-audiogen-skill-md, tessl.io/registry/skills/github/popey/claude-code-skills/game-audio, openskillindex.com/skills/noizai-skills-sound-fx, skills.sh/akillness/jeo-skills/game-sounds, pyfxr.readthedocs.io


#### Update (owner 9 Nov, 15:07): "we can upload our own sounds too ... not elevenlabs lets use fish audio"
- Main source = **Fish Audio** sound effects, made in the web app (fish.audio/sound-effects) in the owner's Chrome. Its API and MCP (api.fish.audio/mcp, 47 tools) only cover speech, voices, images, video and Story Studio, with no sound-effect tool (docs checked 9 Nov). Paid plans include full commercial rights; confirm the owner's plan.
- We upload our OWN processed audio to the game's group. Creator Store audio is only a reference or stand-in. ElevenLabs is dropped.
- The skill roblox-game-sounds is updated to match.
Sources: https://fish.audio/sound-effects/ , https://docs.fish.audio/overview/mcp/tools.md , https://docs.fish.audio/overview/platform


#### Fish Audio test (9 Nov, 15:17), checked in the app
- The owner's team is on the **Free plan**: 8,000 credits a month (7,944 left before the test).
- **One sound-effect generation costs 5,000 credits** whatever the length (1-60 s), steps (25-50) or guidance. One generation gives one take.
  - So the Free plan = 1 sound a month.
  - Plus ($5.5/mo billed yearly in the 9 Nov 50%-off offer, about $66 for the first year) = 250,000 credits, about 50 sound takes a month.
  - Pro ($37.5/mo yearly offer) = 2M credits.
- Commercial rights are only on paid plans, so free-plan takes are for testing only.
- Test take: "Cartoon shark bite ... CHOMP with a sharp teeth click ... bubbles ..." at 1.0 s. Measured result:
  - quiet (peak -26 dBFS);
  - flat noise for 0.45 s, with no transient spike (no real "chomp" hit);
  - energy 1-5 kHz.
  - Raw file: `MEGA BITE/Audio/raw/fish_bite_take1.wav`.
- Code-made chomps for comparison: `MEGA BITE/Audio/mb_bite_synth_v1-3.wav` (`synth.py`). Each has three layers: a teeth click, a falling jaw thump with crunch, and a low-passed bubble tail, at -15 LUFS. Comparison file: `MEGA BITE/Audio/bite_compare.mp3`.
- Plan: make the high-repeat sounds (bite, swim, dart, bubbles, UI) in code, and keep Fish Audio for a few signature sounds once there's a paid plan.

## 2026-11-11 MEGA BITE - Red Trench ring map

### MEGA BITE: Red Trench becomes a ring around the map (11 Nov 2026, 18:10)

Owner at 17:59 (with a sketch): "for the map it should be surrounded by the red trench area like the picture".

#### Built (Studio, not published)
- **Layout:** the Safe Reef and Open Sea disc (r ≤ 400, walled by the border rocks) sits inside. Four red gates (N, E, S, W) at r 425 open corridors (half-width 56) into a deep red **ring** at r 470–740 that surrounds the whole map.
- **Config:** `C.Trench` gets Shape "ring", GateR, Gates {-90, 0, 90, 180}, CorridorHW, RingIn 470, RingOut 740.
  - New functions: `C.TrenchGate`, `C.InTrenchCorridor`, `C.TrenchPoint`, `C.TrenchClamp`.
  - `C.InTrench` and `C.InPlayArea` were rewritten for the ring. `C.TrenchHalfWidth` is kept as a stub that returns nil.
- **Trench food:** 8 Tuna, 8 Squid, 8 Mackerel and 5 Puffer groups, up from 3/3/3/2 because the ring is about 8x the old basin. The schools wander along the ring.
- **Scripts changed:**
  - MB_Swim: corridor side walls, plus the ring's inner and outer walls.
  - MB_PvPClient: the red mood now goes by radius.
  - MB_FishServer: ring spawns, clamp and wander.
  - MB_HUD: the minimap shows a red ring band and the 4 gate corridors. The toast now says "swim out through any red gate".
- **Map:**
  - TrenchRingFloor (a dark red cylinder disc, top at y -8).
  - Gates E, S and W are clones of the north gate, and each gate has a slope.
  - 15 border rocks were slid out of the new gate lanes.
  - The 34 old basin rocks were scattered around the ring.
  - An OuterWall of 75 scaled border-rock clones.
  - 16 red vents.
- **Backup:** `ServerStorage.MB_Backup_TrenchRing_11Nov` holds the old RedTrench folder, the Border folder and the 5 old scripts.
- **Play test:** an Evo 5 shark swam out through the east gate into the ring. The PvP HP bar, red mood and trench fish all showed. A quarter loop of the ring worked with no script errors.

#### Notes
- The reef sand plate is square, so its corners stick into the ring at the diagonals as ledges.
- A future idea: a crown bounty marker on the ring.

#### 18:13 owner: "it should not be with a gate, it should just say RED TRENCH on screen and a sub text that says the PVP X4 EXP FAIR FIGHT. and the transition between the red trench and spawn area should be smooth and look realistic"
- **Gates removed, and the rock wall is gone.**
  - The square reef plate (SandFloor MeshPart) was replaced by smooth Terrain. Inside r 400 the terrain copies the old plate surface exactly (sampled on an 8-stud grid into `ServerStorage.MB_PlateHeights`), so every reef prop still sits right.
  - From the reef rim (about +15 at r 400) the terrain slopes smoothly (smoothstep over 135 studs) to the trench floor at about -38 (noise ±5) between r 535 and 690. It then climbs a cliff to +78 at r 810, which is the edge of the map.
- **Materials:** Sand, then dithered Sand/Ground, then dithered Ground/Basalt, then Basalt, with CrackedLava glowing cracks around the vents and in patches. Colours: Sand 150,190,214; Ground 128,140,176; Basalt 92,32,46; Rock 70,46,66; Lava 255,62,62.
  - The generator is in `ServerStorage.MB_TrenchTerrainGen`: `require(clone)(x0, x1)`.
- **Rocks:** the old border-wall rocks past r 385 were spread down the slope as scattered boulders. The trench rocks and 16 vents sit on the floor.
- **Rules:**
  - `C.Trench.Start = 440`: past this radius you're in PvP. The trench fish ring runs from 480 to 690, at y -30..12.
  - `Swim.BorderSoft/Hard` are now 715/750, the outer cliff.
  - The server's low-Y check is now -90.
- **On screen:** "RED TRENCH" (red gradient) with "PVP · X4 EXP · FAIR FIGHT" under it. It fades in every time you cross into the trench (with hysteresis so it can't flicker) and fades out after about 3 s. There's no dark overlay and nothing to tap.
- **Lost:** the scrolling caustic light net. It was a Texture on the old plate, so MB_Caustics now exits if the plate is gone. TODO: bring the water light back another way.
- **Backups** are in `ServerStorage.MB_Backup_TrenchRing_11Nov`: SandFloor, RedTrench_GateRing, the original RedTrench and Border folders, and the old scripts.
- **Play test:** an Evo 5 shark swam down the slope, the title showed at r ≈ 445, and the HP bar, shield, red mood and trench fish all worked. No errors.

## 2026-11-11 Research - Hungry Shark Evolution inspiration

### Research: Hungry Shark Evolution as inspiration for MEGA BITE (11 Nov 2026)

Owner at 17:13: "take inspiration from the hungry shark evolution mobile game". This came right after the owner rejected the Tap REBORN restyle ("i think the old style was better", 17:09) and restored the v1 low-poly sharks.

Rule: we borrow the **feel and design principles**. We never copy HSE's names, characters, tattoos, scars or art. Everything we make is original.

#### What HSE does (sources below)
- **Each shark has its own personality, silhouette and style.** The Ubisoft and Future Games of London concept work states this as the goal for every shark. The sharks are designed to read in a swimming pose.
- **The ladder is the same family scaled up.** The Megalodon is "virtually identical" to the Great White, just much bigger, with one extra mark: a crack-like scar from the snout to the gills and oversized gills. Size is the reward you can see.
- **Colour:** the Great White is ocean-blue instead of a real grey. The Megalodon has a slate-grey back and a lighter belly. Flat readable colour blocks; the countershade line reads at phone size.
- **Faces:** a permanent toothy grin with a row of big triangular teeth, pink gums and a dark mouth. Small mean eyes under a heavy brow. The mouth is the main feature, and the eyes carry the attitude.
- **Character marks:** a tattoo on the Great White's fin, a scar on the Megalodon, notched fins. Small story details make a shark feel like a character, not a stock fish.
- **Tiers:** Common, then Titan, Special (Electro, Ice, Robo, Pyro, Ghost), then Evolved forms of earlier sharks. It's a long unlock ladder, with element "skins" as separate sharks.
- **Gameplay hooks:** a hunger meter that always drains, so you must keep eating. Gold Rush is a frenzy multiplier (x64 for the Megalodon at 125,000 points). Baby-shark pets protect against hazards (for example, a Lava Baby protects from mines). Accessories (hats, jetpacks, lasers). The big shark gets stuck in tunnels and is an easy target, which balances size against agility.

#### What MEGA BITE takes (decisions)
1. **Art (pilot: Megalodon):** keep our own shark line and colours, but move from faceted low-poly to a **smooth, muscular, semi-real body with a big head and grin**. Keep round glowing pupils (owner: no slit eyes), an angry brow from the Barracuda up, original claw scars, and notched fins on the boss. No blood.
2. **Same family, scaled up:** the Reef Shark, Great White and Megalodon share one body plan. Each step up adds marks (scars, glow cracks, bigger gills), so the Megalodon reads as the "final form" of the line.
3. **Personality marks per shark (original):** the Piranha gets an underbite, the Barracuda a pointed snout and silver stripes, the Hammer a wide head with dots, the Great White a notched dorsal, the Megalodon claw scars and glow cracks.
4. **Gameplay ideas to check against the live game later** (not built):
   - A frenzy mode in the style of Gold Rush.
   - Baby-shark pets that give one protection each (cosmetic or utility only, never paid PvP power).
   - Hats and accessories as fixed-price cosmetics, at most 449 R$.
   - A "big shark is clumsy" trade-off: slower turning at the top evolutions.

#### Pilot status
- 17:15: a ChatGPT turnaround sheet for the HSE-inspired Megalodon was sent. It uses the old v1 Megalodon views as the reference. Next: the owner judges the 2D sheet. If approved, build it in FishKit, then roll it out to the Reef Shark and Great White as one family.

#### Sources
- [Hungry Shark High Poly Conceptual Work (ArtStation, Ubisoft/FGOL)](https://ichidan.artstation.com/projects/nY9WmE)
- [Megalodon (HSE), Hungry Shark Wiki](https://hungry-shark.fandom.com/wiki/Megalodon_(HSE))
- [Great White Shark (HSE), Hungry Shark Wiki](https://hungry-shark.fandom.com/wiki/Great_White_Shark_(HSE))
- [Hungry Shark Evolution, Ubisoft](https://www.ubisoft.com/en-gb/game/hungry-shark/evolution)

## 2026-11-11 Research - RNG Battlegrounds VFX (mojangopa, 6 videos watched)

### RNG Battlegrounds VFX (@mojangopa): what makes them look pro (watched 11 Nov 19:00)

Owner at 18:41: "our vfx SUCKS, just look at those RNG Battleground tiktok videos". At 18:43: "cant u use /ytdlp-video-watch to watch it".
Downloaded with yt-dlp on the owner's PC (run through Blender's Python) into `MEGA BITE\Ref\rng_tiktok\`, with mp4 and info.json. Contact sheets were made with ffmpeg.

| Video | What |
|---|---|
| 7705457877497990422 "Making Roblox auras" (10.6K views) | ROOT ACCESS (red hacker: floating glyph code columns, a red HUD ground ring), NOVA (violet: white-hot loop arcs swirling up, a white starburst core, a runic ground circle), THALASSOR (teal jellyfish + bubbles + a ghost manta), CHRONOS (teal clock face + gears + a ground clock dial, "1 in 2,000"), DREADNOUGHT (gold mech + an ornate gold ground circle + sparks) |
| 7705525549464030486 "Part 2" (15.3K) | AXIOM ZERO (blue gyroscope rings around the player, white lightning cracks on the floor, a glyph ring), RIMEHEART (ice crystal crown + aurora), RAZORBLOOM (teal crystal flower halo + roots), SAUM (monochrome black/white: a broken ring + floating serif words + shards), GILDED HOURGLASS (a gold hourglass + an orbiting light ribbon + an ornate base with candles) |
| 7705961352082230550 "Part 3" (20.8K) | CELESTIAL (gold wings + halo + a light column + a gold rune ring), MIDNIGHT LOTUS (pink lotus + petals + white needle spikes + a floral floor), ECLIPSE (black sun with a fire corona + a huge red-gold shockwave ring), UNBOUND (white swirling smoke + a rune circle), CHRONOS V2 (violet crystal fan crown), UNWRITTEN (black ink shards + crescents) |
| 7705869022247570710 "insane cutscenes" | THALASSOR sea monster rising in a storm, SAUM monoliths slam down, DREADNOUGHT mech, NOVA burst |
| 7705095621400726806 "ultimate" | GIANT 3D mesh blades and arcs (dark metal + blue neon + yellow stripes) sweep around the player; ground shockwave rings; a white-out flash; huge crescent rings slam into the ground |
| 7706610542370196758 "Top 5 tools" (41K) | (tools list, not watched for VFX yet) |

#### The rules (the reasons it reads as "pro")
1. **Built from 3D meshes, not flat sprites.** Every aura is a little sculpture: a glowing ground circle plus a hero object (wings, clock, sun, hourglass, crystals) plus orbiting thin rings and arcs plus star glints plus motes.
2. **A ground circle under EVERY effect:** concentric glowing rings, tick marks, runes or numerals, slowly rotating.
3. **One hero colour on darkness**, emissive with a white-hot core and bloom. White and black only for the special ones.
4. **Slow constant motion** (rings rotating, objects bobbing, motes drifting) **plus one burst** (a flash, a shockwave, a starburst).
5. **Scale:** big effects are huge next to the character (the ultimate's arcs are 5–10x the player).
6. **A name card on every reveal:** clean white caps (sometimes "1 in 2,000").

#### For MEGA BITE (original, ocean-themed, no copying)
- **VFX kit:** a ground glyph circle (ocean runes: waves, scale arcs, shark-tooth ticks, a compass rose), thin neon rings and broken arcs (MeshParts, Neon), a ring of teeth (the "jaw halo"), 4-point star glints, motes, light columns, shockwave rings.
- **Use it in:**
  1. Evolve cutscene: an aura per evolution in its hero colour.
  2. Abilities (Roar = shockwave rings; Ram = giant crescent arcs; Frenzy = red spiral rings).
  3. Skins as real auras.
  4. The bite.

#### Built from it (19:10–19:45): MB_VFX.AuraKit + 3D ability layers
- **Kit art** (`MEGA BITE/Art/VFXKit/`, made by code so it's original):
  - Images: an ocean rune circle (shark-tooth ring, ticks, wave/shell/fish/bubble/compass glyphs, an 8-point compass star) 108734722465875; a 4-point star glint 87315468959310; a soft glow 98257710242776; a shock ring 132453573028089; a beam streak 103771105778948.
  - Meshes (bpy → FBX; in `ReplicatedStorage.MB_VFX.Kit`, Neon): RingThin 139335930830038, ArcBroken (3 tapered arcs) 86205609819340, ToothHalo (a ring of 18 shark teeth) 129305855949568, Crescent blade 79695177185212.
- **`MB_VFX.AuraKit`:**
  - `Aura(model, {colour, size, life, resolve})`: a rotating rune circle + a counter-rotating inner circle under the shark, a 3-ring gyroscope (2 thin rings + a broken arc band), a floating crown of teeth, a light column (Beam), star glints, rising motes, a glow core, a point light, and a burst (glint + shockwave). It follows the new model when evolving swaps the shark.
  - Also: `Shockwave`, `Glint`, `RingTunnel` (neon rings punched out along a direction, growing as they fly) and `Crescent` (a giant neon blade sweeping an arc).
- **Evolve cutscene:** an aura in one hero colour per evolution (cyan, red, mint, blue, gold, white, violet) on the darkened water.
- **`AbilityVFX` gets 3D layers on top of the sprites:**
  - Frenzy: twin crescent jaws snapping.
  - Torpedo: a ring tunnel and a glint.
  - Shark Sense: neon sonar shockwaves.
  - Hammer Ram: a glint, two crossing gold crescents and a ring tunnel.
  - Breach: a white shockwave and rings shooting up.
  - Tidal Roar: a glint, a 6-ring tunnel and shockwaves.
  - Big bite: neon crescent jaws.
  - Others evolving: a short gold aura.
- Checked in Play: the real Tidal Roar (F) fires the tunnel, with no script errors.
- **Found:** the image 119101480444141 (the "flare" used by the old cutscene glow and the trench intro) fails to load ("No asset content representation"), so that glow never showed. To fix: replace it with the kit's glow.
