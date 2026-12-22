---
tags: [log, merged]
created: 2026-12-23
---
# 2026-11 GYM ARC - merged log

Short notes from 2026-11 that few or no other notes pointed to, merged on 23 Dec 2026. Each `##` heading is the old note's name; a quoted status line is what that note said then and may be out of date. Originals: git commit `dea90f46e`.

## 2026-11-01 GYM ARC Golden Era giants

### GYM ARC - Golden Era regulars made giants (1 Nov)

Owner: "the golden era gym npcs are so small".
- ServerScriptService/Server/GymGoerService GYM_GIANTS (height in inches; only NPCs with the GymNpc tag): added Vince 114 (9'6", the biggest in town and the storyline's last bully), Sal 108, Dolores 106, Gina 104. Already giants: Tank 94, Hank 96, Bruno 104, Magnus 108, Gunnar 100.
- Tested in Studio: model heights are now Vince 9.0 studs, Dolores 8.8, Sal 8.5, Gina 8.3 (Magnus 8.6, Dante 7.4). A 6'1" player looks small next to them. They don't clip the ceiling, and there were no console errors.

## 2026-11-02 GYM ARC Icons redrawn (kid-safe shapes)

### GYM ARC - muscle / stat icons redrawn (2 Nov)

Owner showed the 8 icons (shoulders, star+dumbbell, bicep, back, chest, coins, abs, legs) and asked "what look inappropriate here", then "redraw all the icons".
Problems found: BICEP = a long upright shape with a round tip and a bulge at the base (reads phallic, no hand); CHEST = two curves meeting in a U (reads as a butt / cleavage); LEGS = a slit at the crotch. GYM ARC already had a moderation warning (30 Oct, shirtless thumbnail).
Redraw (same look: dark dial with tick ring, coloured glow, beige carved emblem with dark outline, engraved lines). Files `GYM ARC\Assets\icons_2026-11-02\gymarc_icon_<name>.png` (512) + .svg + `make_icons.py`.
- Bicep: classic flex with a clenched FIST (knuckle lines, thumb) and a sleeve edge at the shoulder.
- Chest: collarbones + neck stub + two FLAT pec plates with a straight centre line and straight lower edges.
- Legs: SHORTS on top (no crotch gap), thick quads, knees, calves.
- Shoulders / back / abs / star / coins: redrawn in the same set so they match.
Rules for any body icon: no rounded tip + bulge combos, no U-shaped curves meeting at a centre line, clothes (tank top / shorts) cover chest-crotch areas, add a recognisable cue (fist, collarbones, shorts).
To do (owner): upload the 8 PNGs to the Myanmar Builders Club group, send the ids; Claude Code swaps them in (Config/UI icons / HudIcons).

## 2026-11-02 GYM ARC Progression Road review

### GYM ARC - Progression Road v1 review (2 Nov)

Owner: "this is the your road thing. is it good" (4 screenshots, saved in GYM ARC\Screenshots\road\).
Related: [[2026-11-01 GYM ARC Roadmap after the Gem update]] (MY ROAD moved up), prompt 91, [[2026-10-29 GYM ARC Why players stop grinding - research]].

#### Verdict: good base (~70%), 6 fixes before publishing
Works: YOU ARE HERE + NEXT with a % bar (goal gradient), height + EXP bonus on every stop, scrolls the whole road to Alter 15 + Hall of Fame, future tiers locked, alter cards in their colours.

1. **The bodies don't grow.** Every card has the same small default avatar, so the "Future You" fantasy (get huge and tall) isn't shown. Each stop must show the body at THAT stage: taller (scaled by height) and bigger muscles (the existing BodyStages), alter stops wearing their skin. The silhouette for locked stops is fine, but its SIZE must grow.
2. **Unlocks are unreadable.** Tiny grey icons; a kid can't tell what opens. Each card: one big icon + one word for the main unlock ("BEACH GYM", "ARM WRESTLING", "GOLDEN ERA GYM"); the rest in the details.
3. **Bottom banner** (corrected, owner: "the bottom banner is stuck on spurt 6 because i selected spurt 6"): it already shows the SELECTED card; my mistake. Real issue: the selected card has no visible highlight (Spurt 6 looks like every other card), so you can't see what the banner belongs to. Fix: the selected card gets a bright outline + slight lift. Also the "Opens:" text is grey on gold: low contrast.
4. **Too dark.** Locked cards are near-black; the future should look exciting. Locked = dimmed (60%), not black; alter cards show their skin texture as the card background (the AlterThemes art already exists).
5. **Wording.** Hall of Fame "TRAIN TO ITS GOAL" -> "REACH ALTER 15"; start card "YOU" button repeats YOU ARE HERE (remove). Gem card: "OPENS SAT" with the real countdown until the GEM event, then normal stops (16-20). Elements / Legend keep COMING SOON (dates can slip).
6. **Open on the player.** The road should open scrolled to YOU ARE HERE (check on an Alter 8 save), with the NEXT card fully visible.

## 2026-11-02 GYM ARC Prompt - HOTFIX avatar suspensions

```text
GYM ARC URGENT HOTFIX: players get "Roblox suspended you from this game: Sexual Content - your avatar broke the rules". Happens to everyone. When you look through glass, everyone's shirt and pants disappear. Read GYM ARC\2026-11-02 GYM ARC Bug - players suspended for Sexual Content (avatar).md.
1) FIND: how the tank top and shorts are made on the muscle body (Shirt/Pants, meshes, textures, decals, SurfaceAppearance) and every way they can be see-through: Transparency > 0, LocalTransparencyModifier (WorldLodClient / NoHalfFade / camera scripts), alpha textures. List every part with Material = Glass in the map.
2) CLOTHES ALWAYS SOLID: shorts and tank top are real opaque geometry on the body (Transparency exactly 0, no alpha, never touched by any LocalTransparencyModifier script), shorts cover hips to mid-thigh front and back, tank top covers chest and back. No skin colour anywhere between waist and mid-thigh. Remove/flatten any glute or crotch muscle bulge shapes.
3) GLASS: Glass material hides transparent parts behind it. Change every window from Glass to SmoothPlastic (or Neon frame + SmoothPlastic pane) with Transparency ~0.4 and a light blue tint, so nothing behind it disappears.
4) NO SHIRTLESS for now: every player, NPC, trainer, statue (Hall of Fame), cutscene and mirror shows the tank top. Hide the MINE/shirtless option (keep the code behind a config switch, off).
5) TEST: Play as a player with a normal avatar and with an avatar that has no shirt/pants: look at them from every gym's windows, from outside, close and far, at night; phone too. Screenshots of each window view. Then publish right away (live players from ads).
6) Progress note in GYM ARC\Progress\ with what made the clothes disappear.
```

## 2026-11-03 GYM ARC Name and title tag

### GYM ARC name + title tag (3 Nov)
Owner asked: "GYM ARC", "Gym Arc" or "[HALL OF FAME] GYM ARC"? Based on [[Playbook notes - Names and descriptions]] + the owner's front-page screenshots (3 Nov).
- Front page (3 Nov): most top tiles carry a bracket tag with the update/event: "[UPD 21] Anime Adventures", "[UPDATE 5] Attack on Titan Revolution", "[🎃 HALLOWEEN PT 3] Grand Piece", "[EVENT!] Azure Latch", "[ALPHA] Practical Basketball", "[OG] All Star Tower Defense". Home tiles show 2 lines, so long tags fit there; only friends/"playing" views cut at ~15 characters.
- Rules: tag only for a REAL update/event (else misleading metadata); one emoji at most inside; keep the brand words unchanged; "Gym" is already the search keyword.
- Caps: no data either way; short 1-2 word brands in caps work on the front page (RIVALS, DOORS, MONOPOLY, BROOKHAVEN). GYM ARC matches the logo -> keep "GYM ARC".
- DECIDED: now (Hall of Fame launched 31 Oct): **[🏆 HALL OF FAME] GYM ARC**. From Sat 7 Nov 15:00 UTC: **[💎 GEM UPDATE] GYM ARC**, then a new tag each update (21-25 Elements, 26-30 Legends...). Drop extra trailing emojis.
- Description first line stays: "Lift to grow taller, from 4 feet to 7 feet, and enter the Hall of Fame!"

## 2026-11-03 GYM ARC Prompt - GEM update (7 Nov) full

> status: todo (Claude Code)

### GEM update (Sat 7 Nov 15:00 UTC) - one prompt with everything decided 1-3 Nov
```text
GYM ARC GEM UPDATE (Sat 7 Nov 15:00 UTC). Everything below is decided; read the notes, don't re-ask. Already done (don't redo): 108 save version + PolicyService, Run Cards, Run card icons v5, avatar hotfix, freezing fix.
Read: GYM ARC\2026-11-01 GYM ARC Plan - Hall of Fame repeat value and alters 16-30.md, 2026-11-01 GYM ARC Alter skins - every alter special.md, 2026-11-01 GYM ARC GEM update launch event (7 Nov).md, 2026-11-03 GYM ARC Storyline - Gem chapters 7-9.md, and my chat decisions pasted earlier today (Gem Mine east block + build down, exterior/interior passes, HoF agency discovery, Hall of Fame choice button, Star Track answers).
PRIORITY ORDER (if time runs out, the lower items slip to 14 Nov; nothing untested goes live):
1) ALTERS 16-20 (Jade, Ruby, Sapphire, Amethyst, Diamond): reachable after 15, heights +0.8"/alter, normal-player pace 80/85/90/95/100 min, ALL 4 skin layers from day one per the alter-skins note (SHAPE pieces from one reusable kit, LIGHT, MOTION idle+rep, TOUCH footsteps + sounds). Alter 20 rewards: "Crown Jewel" title, Gem aura, 2 DNA tokens. Hall of Fame: 16-19 = 1★, 20 = 2★ + 1 extra Legacy card. Progression Road + Inventory + Coach Dex show 16-20 names after the event.
2) HALL OF FAME CHOICE BUTTON + "keep going" messaging (as pasted), incl. the one-time card for players already at Alter 15.
3) GEM MINE GYM (east block, apartments to ServerStorage): exterior mountain + big entrance + big gems; interior dug DOWN into a ~100x75 cavern, gem equipment, crystal lighting, Flint's platform; x1.30 gains, Alter 15+. Covered + countdown sign until the event.
4) STORYLINE chapters 7-9 (Flint at 16, Ruby at 17, Onyx at 19) + the new chapter 6 ending, same system/voices/captions, rematch any time.
5) LIVE EVENT "Gem": countdown like the Hall of Fame launch, everything unlocks by itself at 15:00 UTC (Configs time), launch title + 30 min boost, NEW popup for late joiners, NEWS entry.
6) HALL OF FAME AGENCY discovery (unlock card, catch-up card, beacon, red dot, locked view, analytics).
7) STAR TRACK: Legacy cards shown on the track, faster runs per star, QoL rewards (auto-claim Growth Spurts), ★4 gold-star belt (look only, same stats as best belt), ★6 profile star frame + gold statue base. (Legend Form colours + ★10 LEGENDS wall may slip to 14 Nov.)
8) ALTERS 1-15 cheap layers (LIGHT, MOTION, TOUCH; no new meshes). SHAPE pieces for 6-15 are 14 Nov.
RULES: Settings toggle "Alter effects: All / Mine only / Off"; max 3 pieces + 8 idle particles per player, others past 60 studs material only, LowEnd = no particles, ReducedMotion = no shake. Never weaken what players own. No Glass. Tank top + shorts always on. Art by you, no AI images; any texture/mesh I must import goes in Downloads\gem_update_import\ with a list (group Myanmar Builders Club). Never loop game:GetDescendants().
TEST before Sat: fresh save + an Alter 15 test save through 16-20 (TestTime switch), the event flip with a test time, phone 667x375, FPS on PC with 10+ players simulated. Progress note per part + a final "ready to publish Friday" checklist. Don't publish; I publish Friday after checking.
```

## 2026-11-03 GYM ARC Prompt - Thumbnail action poses (LIFT + CRUSH)

### Prompt: action poses for thumbnails B (LIFT) and C (CRUSH)
Pipeline that worked (HEIGHT final, 3 Nov): Studio pose -> .obj export -> Claude renders in owner's Blender -> owner ChatGPT paint-over. Front-page rule: ACTION mid-motion + big faces (see Research notes 3 Nov).

```text
GYM ARC: add 2 action poses to the THUMBNAIL SCENE (ServerStorage.ThumbnailScene, edit mode only, never published, never change gameplay). Same bodies/clothes/hair as BACON_4ft and GIANT_7ft (tank top + shorts always on, opaque). Pose with Motor6D Transforms, anchored, each its own Model.
B) LIFT:
- GIANT_lift: the 7'0" giant lifting the 4'0" bacon OVER HIS HEAD with both arms straight up, like a barbell (hands under the bacon's back/hips), chest out, slight lean back, legs wide and strong.
- BACON_lifted: the 4'0" bacon lying flat on the giant's hands, arms and legs flailing out (panic), head tilted toward the camera. Place them together so the hands touch the bacon.
C) CRUSH:
- BARBELL_falling: the heavy barbell tilted ~20 degrees, mid-air, about 6 studs up.
- BACON_run: the 4'0" bacon running away toward the camera: big step (one knee high, other leg back), arms pumping, body leaning forward, head turned back looking at the barbell.
- GIANT_drop: the giant behind, arms down after letting go, confident pose.
Screenshot each from the front and say "ready to export".
NO-CRASH RULES: never loop game/workspace:GetDescendants(); one model per call; edit mode only; no particles/lights/scripts/sounds/SurfaceGuis inside the models; ask me to File > Save first.
```

Owner export: drag ThumbnailScene to Workspace -> right-click each new model -> Export Selection -> Downloads\thumb_export\ (GIANT_lift.obj, BACON_lifted.obj, BACON_run.obj, BARBELL_falling.obj, GIANT_drop.obj) -> back to ServerStorage -> tell Claude "exported".

## 2026-11-05 GYM ARC GEM update - announcements (Discord, description, Roblox event)

### GYM ARC - GEM update announcements (5 Nov)

Owner: "do events and countdown and notifications that announce the new update and write me a discord announcement… do automatically for me for events and notifications that announce update and games description too".

#### Done in Studio by Claude (5 Nov, Edit datamodel; needs File > Save to Roblox + publish)
- Config/LiveEvents "Gem": countdownHours 24 -> 48 (the in-game countdown card + window starts Thu 5 Nov 15:00 UTC). Everything else of the event was already built (warm-up 2x EXP hour, 10..1, cutscene, GEM RUSH title + 30 min x1.5, NEW popup 3 days, NEWS entry, auto unlock at 0).
- Countdown window lines + later-joiner lines now mention the PLATE FORGE; "Run Cards after every alter" -> "Run Cards" (run cards v2 = odd alters).
- Config/UI.Updates "The Gem Update" NEWS: added the Plate Forge line.
- Not in game yet: the GEM update code (decided 1 Nov, not in Codes.Default; needs a start time).

#### Game description (991 chars, paste in Creator Dashboard > Configure > Basic settings)
See chat 5 Nov (also Studio: File > Game Settings > Basic Info when not in Play).

#### Roblox Experience Event (Creator Dashboard > Engagement > Events): players tap "Notify me" and get a Roblox notification at the start
- Title: GEM UPDATE · The Gem Mine opens
- Start: Sat 7 Nov 2026 15:00 UTC, end: Sun 8 Nov 15:00 UTC
- Description: see chat.

#### Discord announcement
Uses Discord timestamps (<t:1794063600:F> = everyone's own local time, <t:1794063600:R> = live countdown).

## 2026-11-05 GYM ARC Mutations - brainstorm

### GYM ARC - Mutations brainstorm (for the update after next)

Owner (5 Nov): "remove tints permanently cuz there's skins now", "wanna add mutations on the next next update and we need to brainstorm about mutations".

#### Research: how the hits do it
Plants vs Brainrots (Sportskeeda, Nov 2025), which copies Grow a Garden / Steal a Brainrot:
- A mutation = a visual change + a multiplier. Mostly luck on creation; some only during a weather/event.
- Ladder (Brainrots, income): Gold 2x (4.45%), Diamond 3x (0.45%), Frozen 3x (7.5%), Ruby 4x, Neon 5x (0.1%), Rainbow 6x (0.8%), event ones 6-8.5x (Magma, Underworld, Upside Down, Pumpkin), Galactic 8x (0.005%, Galactic weather only).
- Why it works: you SEE it on the thing (show-off), rare = chase, events bring players back for event-only mutations.

#### GYM ARC options
- **A. Muscle mutations (recommended core):** on a Growth Spurt, one muscle group can mutate. The muscle visibly changes (gold veins, diamond skin, magma cracks, neon glow) and that group gets an EXP multiplier. Shows on your body to everyone; fits lopsided builds; ties to skins (mutations show over any alter skin).
- **B. Trainer mutations:** personal trainers mutate (Gold/Rainbow trainer + aura + bonus). Proven pet-sim pattern; good second layer.
- **C. Event mutations:** some only during live events / gym "weather" (Heatwave -> Scorched, Blackout -> Neon, Gem event -> Ruby/Diamond). Brings players back.
- Rules: earnable only, not sold for Robux (paid random-item rules); odds shown; never removed on Hall of Fame? (decide); cards/genetics still stack.

#### Owner decision (5 Nov)
- No trainer mutations: "trainers dont need mutations since they have evolutions". Option B dropped.
- Direction: A (muscle mutations) + C (event-only mutations). Open: Hall of Fame keep/lose, how they roll, one per muscle or several.

## 2026-11-05 GYM ARC Prompt - ChatGPT thumbnails + icon

### GYM ARC - ChatGPT prompts: icon + 2 thumbnails

Owner (5 Nov): "our logo looks too good compared to the thumbnail now", "we can tell chatgpt to make it you know".
Attach to EVERY prompt: our render as the layout + character reference (thumb1_v4 / thumb2_v4 / icon_v3) and the final logo (logo_nov\gymarc_logo_final_v6.png) as the STYLE/quality reference.
Rules: keep the blocky Roblox look (no realistic humans), keep the faces/hair/build from the render, nothing that misleads about the game, no fake numbers, real transparent/alpha not needed (16:9 / 1:1 full images).

#### #1 thumbnail (attach thumb1_v4.png + logo)
Create a 1920x1080 Roblox game thumbnail in the same ultra-detailed, glossy GFX style and red-gold colour quality as the attached GYM ARC logo. Use the attached render as the exact layout and character reference: a blocky Roblox avatar with a giant muscular body (huge arms and traps, charcoal tank top), orange bacon/pal hair, an angry straining face with gritted teeth, holding a heavy barbell overhead, seen from a low angle. On the barbell: big glowing faceted RUBY crystal plates on the left and clear sparkling DIAMOND crystal plates on the right. Keep him clearly a Roblox character (blocky head, simple Roblox face), not a realistic human. Dark gym behind, a red-gold energy burst and speed rays behind him, gold sparks, ruby shards, lens flares, lightning at the edges (never over his face). Bottom-left the big text "1,735 LB" in white with a thick dark outline. Leave the bottom-right corner clear for the logo. No other text.

#### #2 thumbnail (attach thumb2_v4.png + logo)
Create a 1920x1080 Roblox game thumbnail in the same ultra-detailed, glossy GFX style as the attached GYM ARC logo. Use the attached render as the exact layout and character reference: in front, a normal blocky Roblox avatar with orange bacon/pal hair, a confident smirk and glowing eyes (left purple, right teal), white tank top, black shorts, holding a small glowing pink gem dumbbell, stepping toward the camera from a low angle. Behind him, filling the frame, a huge dark muscular SHADOW of his future self (matte black silhouette, massive arms and traps) with glowing purple and teal eyes and a purple-left / teal-right rim glow. Background: purple left, teal right, speed rays, halftone dots, sparkles, crystal shards, a little lightning at the edges. Three small "+1 STR" stickers (white, dark outline) near the edges. Leave the top-left corner clear for the logo. Keep both characters clearly Roblox, no realistic humans, nothing that looks like an existing character. No other text.

#### Icon (attach icon_v3.png + logo)
Create a 1024x1024 Roblox game icon in the same ultra-detailed, glossy GFX style as the attached GYM ARC logo. Tight close-up: a blocky Roblox avatar's face filling most of the frame, orange bacon/pal hair, confident smirk, one raised eyebrow, glowing eyes (left purple, right teal). Behind his head, a huge dark muscular shadow silhouette with two glowing gem eyes looking down. Purple light from the left, teal from the right, sparkles. No text, no logo. Must still read at 50 px.

#### After ChatGPT
Send results to Claude: check faces/hair still look like our game, no garbled text, then add the logo + compare A/B at real sizes.

## 2026-11-05 GYM ARC Prompt - Icon + thumbnails v2 fixes

### GYM ARC - Prompt: icon + thumbnails v2 fixes

Reviewed v1 (`Assets\thumbs_nov\preview_sheet_v1.png`) against [[2026-11-05 Research - What the owner clicks on Roblox (10 min watch)]].
Verdict v1: #1 is closest (big number reads, plates glow, traps/arms look heavy). Icon and #2 have the right layout but the shadow giant is GLOSSY black (reads as latex/plastic and drifts toward the Venom look we must not copy), and the eyes/smirk are too weak to read small.

```text
GYM ARC – ICON + THUMBNAILS v2 (same Blender file/scene Thumbs_Nov, same rules: don't touch other files, don't upload, don't publish)

ALL:
- The shadow giant: MATTE near-black (roughness ~0.8, no glossy highlights), shape shown only by a strong thin rim light (purple left, teal right) + soft edge glow. Not shiny, not liquid, no tendrils (must never look like Venom).
- Eyes: solid saturated colour (purple #A64DFF left eye, teal #2EE6D6 right eye) with a bright white-hot centre + a bloom halo bigger than the eye. Must read as glowing at 50 px.
- Smirk: one corner of the mouth clearly up + the eyebrow on that side raised, the other lowered (confident, a bit cocky). Not a neutral line.

ICON:
- Bacon face same size; eyes + smirk as above.
- Giant's eyes: 2-3x bigger, gem-coloured glow (not white), the brightest things after the bacon's eyes. Make his head/traps visible as a shape above the bacon's head.
- Background: stronger purple-left / teal-right split behind the giant so the silhouette pops from the black.
- Test at 50 px: you must see a face, two coloured eyes, and a big shape behind. Send a 50 px crop.

#1 THUMBNAIL:
- Tank top: dark charcoal (not white), or shirtless; the brightest things must be the plates and the number, never the shirt.
- Camera a bit closer/lower so the face is ~2x bigger; keep the angry gritted-teeth face, add sweat shine.
- Diamond plates: CLEAR faceted crystal (visible facets, refraction, light-blue/white sparkle, platinum rim), not a white disc. Ruby: deep red faceted crystal, gunmetal rim. "M WEIGHTS" readable on the nearest plate (white, dark outline). Bar visibly bending.
- A hint of our gym behind (dark brick wall, a rack edge, a light strip), very dark, so it's a place, not a void.
- Keep 1,735 LB (real Gem Mine Crystal Deadlift Diamond top).

#2 THUMBNAIL:
- The bacon = clearly the BEGINNER: default skinny/starter body (no big arms), plain t-shirt; stepping/lunging toward the camera (one foot forward, body leaning in, low angle), the gem dumbbell held up toward the lens.
- The giant fills the frame behind, matte black with rim light (as ALL), his face/eyes VISIBLE above the bacon (gem eyes), his head bigger in frame.
- 3 "+1 STR" stickers (not 5), smaller, around the edges, never over faces.
- Same eye/smirk rules.

Output icon_v2.png, thumb1_v2.png, thumb2_v2.png + preview_sheet_v2.png (icon 150 + 50 px, thumbs 384x216 + 192x108). Send the preview. Progress note.
```

## 2026-11-05 GYM ARC Prompt - Legs max look 80 percent

### GYM ARC - Prompt: legs max look = 80% of the mass monster (players)

Owner (5 Nov): "set max legs to 80% of the mass monster only" / "no i meant for player not for thumbnail".

```text
GYM ARC – LEGS MAX LOOK = 80% OF THE MASS MONSTER (players) – visual only

1. For player characters, the LEG muscles (quads, hamstrings, glutes, calves) grow visually only up to 80% of the mass monster size: cap their look value at 1.6 (look 0..2, 2 = mass monster) in the place that turns a muscle's level into its look (MuscleRig / BodyStages / LimbStages / MuscleMeshes). Scale the leg curve so it reaches 1.6 at the level where it used to reach 2 (smooth growth all the way, no flat stretch at the end).
2. VISUAL ONLY: never lower anyone's levels, EXP, strength gates, weights, coins, grades or leaderboard numbers. Stats screen grades (Muscles.LookG, mass monster counts as 100%) still read 100% at max.
3. Apply everywhere a player's body is drawn: your own live body, other players, mirror / ShowPotential, Hall of Fame statues, trainers built from player data, the genetics camera. Gear (belts, shorts) re-fit to the smaller legs.
4. Check PoseData poses at the new max (feet on the floor, no clipping), and walk/run/squat animations.
5. Test: a player with max legs before/after (front + side screenshots), a lopsided build (max arms, 80% legs). Progress note + screenshots. Don't publish.
```

## 2026-11-05 GYM ARC Prompt - New icon + 2 thumbnails (Blender)

### GYM ARC - Prompt: new icon + 2 thumbnails (Blender)

Research: [[2026-11-05 Research - What the owner clicks on Roblox (10 min watch)]]. Owner (5 Nov): "ok lets do new icon new #1 thumbnail second thumbnail", "give prompt for claude code then, also dont crash the studio".
Note: my glTF export (4 rigs, Skinning on) crashed Studio on 5 Nov; nothing was saved. Use OBJ, one model at a time.

```text
GYM ARC – NEW ICON + 2 THUMBNAILS (read vault first: Roblox Playbook\Research notes\2026-11-05 Research - What the owner clicks on Roblox (10 min watch).md)

0. DON'T CRASH STUDIO (glTF export with Skinning crashed it on 5 Nov):
   - File > Save to Roblox first. Never Play mode during this.
   - Export as .OBJ only (no glTF/skinning), ONE model per export, wait for each to finish.
   - Make a temp folder Workspace._ThumbExport_TEMP with clones from ServerStorage.ThumbnailScene (BACON_4ft, GIANT_7ft + BARBELL_875lb together, GIANT_7ft_flex), moved +4000 Y. Select one model, File > Export as .obj, save to C:\ObsidianOne\Claude+Obsidian\GYM ARC\Assets\thumbs_nov\<model>.obj. Delete the temp folder at the end and confirm it's gone. Never touch the originals or anything else in the place.
   - GIANT BUILD (owner 5 Nov), for BOTH giants only (GIANT_7ft, GIANT_7ft_flex); BACON_4ft stays as he is. % = of the MASS MONSTER (muscle look 0..2, 2 = mass monster, look = % x 2): arms (biceps, triceps, forearms) MAX, traps MAX, rhomboids MAX, lower back MAX, lats 25% (look 0.5), legs 50% (quads, hamstrings, glutes, calves = look 1.0); everything else as today's giant. Build it with the game's OWN body/muscle-stage system (MuscleData / BodyStages / LimbStages / the module that dresses players) on the temp clones, so it matches exactly what a player with those levels looks like in-game; don't hand-scale parts. Screenshot the clone front + back in Studio and send it before exporting. Lopsided is wanted.
   - Head (123480233606534) and Pal Hair (29938421) won't export (permissions): model our own Roblox-style head, hair and faces in Blender.

1. BLENDER: new scene "Thumbs_Nov" only; never edit the owner's other scenes. Import the OBJs. Our own art, polished render look (rim light, skin shine, depth), NOT painted / AI-looking. No emojis, no known characters, no copied art. Cycles or EEVEE with bloom.

2. ICON (512x512, must read at 50 px): tight crop. Front: the bacon player's face filling ~60% of the frame, confident smirk, eyes glowing purple/teal. Behind him: the giant flex silhouette as a dark shadow with two glowing gem-coloured eyes, purple left / teal right rim light. No text except optionally one small "+1". No logo.

3. #1 THUMBNAIL (1920x1080): GIANT_7ft holding the barbell, low camera angle, the plates swapped to big glowing M WEIGHTS Diamond (clear crystal, platinum rim) + Ruby (red crystal, gunmetal rim) plates in front, near the lens (like Power Lifters' 300 KG). Straining/angry face, veins. Dark gym (use our gym look), the plates are the main light source. ONE huge number: the real Diamond top weight in lb from the game data (no fake number), white with a dark outline. Small GYM ARC wordmark top corner.

4. SECOND THUMBNAIL (1920x1080): BACON_4ft in front stepping toward the camera (low angle), smirk, glowing eyes, holding a small dumbbell or gem plate. Behind him, filling the frame: GIANT_7ft_flex as a huge dark shadow silhouette with glowing gem eyes and purple/teal edge glow (= what you become). 3-5 small "+1 STR" stickers (white, dark outline). Purple left / teal right light split, light debris/sparks.

5. Output PNGs to GYM ARC\Assets\thumbs_nov\ (icon_v1.png, thumb1_v1.png, thumb2_v1.png) + a preview sheet with each at real Roblox sizes (icon 150 px and 50 px, thumbnail 384x216). Send me the previews. Don't upload, don't publish.
6. Order after approval: new #1, Halloween temple #2 until Halloween ends, thumb 2, gym screenshots last, drop 7'0". A/B test thumb1 vs thumb2.
```

## 2026-11-05 GYM ARC Run Cards - future update roadmap

### GYM ARC - Run Cards: what to add in future updates (5 Nov)

Owner: "for future updates what should we do for cards". Builds on [[2026-11-05 GYM ARC Prompt - Run Cards v2 FULL (talents, unique, every 2 alters)]].
Pattern from Deepwoken (talents grow every update; Oaths = class-defining talent sets) and roguelite deckbuilders (new cards each update, synergies, a collection to complete).

1. **2-3 new talents every update, themed on that update** (Plates update -> plate talents, Gem update -> gem talents). Cheapest way to make every run feel new. Each needs an icon in the same style + a prerequisite web.
2. **Card Book (collection)**: every card you've ever found, greyed until found, rarity counts, small rewards for completing a rarity (title, badge, card back). Gives long-term goals.
3. **Event-only talents**: drop only during a live event; can be kept as legacy forever (the "mutation" chase, without a new system).
4. **Paths (big update, Deepwoken Oath-style)**: at the first card of a run choose Bodybuilder / Powerlifter / Strongman; each unlocks 3-4 path-only talents. Gives runs a direction. Do when there are ~35+ cards.
5. **Mythic tier (1-3 cards)**: ~0.5%, its own Sol's-RNG-style reveal cutscene + server message. Only after the talent pool is big.
6. **Cosmetic card styles**: foil/holo frames and card backs (earned from the Card Book; could be sold as cosmetics later - never cards, picks or rerolls for Robux: paid random rules).
Order: 1 every update · 2 next · 3 with the next event · 4 + 5 later. Never: selling cards/rerolls, removing cards players own, stacking boosts back in.

## 2026-11-11 GYM ARC - TikTok ad (collage trend-edit style) - cut list, sources, files

### GYM ARC - TikTok ad in the collage trend-edit style (11 Nov 2026)

Owner (11 Nov, after the FlexiToys ad): "that video is VERY good ... edit another one" with the recording
`[🏋️STRONGMAN] GYM ARC 💪 - Roblox Studio 2026-10-28 21-31-08.mp4` (Downloads, 1920x1080, 48 fps, 140 s).
Method: skill `pro-video-editing` section 5c (collage trend-edit style) + [[Brain/Methods/Reference study]]. Style study: [[2026-11-11 Research - 5 viral TikToks watched (Claude motion design + Roblox) + trending sounds]].

#### What it is
- 1080x1920, 12.6 s, same beat grid as the reference sound "the kill 2" (beat 0.5825 s, first hit 0.086 s, DROP 4.746 s).
- Two files: sound effects only (add the trending sound in the app) and one with our own beat.
- Everything on screen is the game's own: the recording, its UI, its logo (`GYM ARC LOGO.png`), its thumbnails (`GYM ARC THUMBNAIL v2.png` = the lifter, `THUMBNAIL 2 v2.png` = the head), and words that appear on its own screens.

#### Source map of the recording (game view = crop 1912x832 at x 4, y 158; Studio bars outside it)
| Time (s) | What |
|---|---|
| 7-17 | loading screen, key art, "Everyone starts tiny." |
| 17-27 | menu over the city fly-over; taglines "Everyone starts tiny." / "No days off." / "Get HUGE." |
| 30-33 | quests, Coach Lou card |
| 42-62 | Pro gym, PRO FLAT BENCH 455 LB, REP button |
| 63-64 | "READY TO GROW! Growth Spurt 6: grow to 6'0\"" + TAP TO GROW |
| 65-70, 76-81, 84-89 | growth flash, 5'8" -> 7'0", "Muscles start fresh · Gains x3.00" |
| 97-101 | VOLTA reveal, LEGENDARY 0.6%, card: +35% EXP, +35% COINS, +9% PROGRESS |
| 104-109 | body alter: "ALTER 15: GOLD · Gains x3.25 · TIER 3 COMPLETE · +2 DNA" |
| 112-126 | strongman yard: atlas stones, "NEW PERSONAL RECORD 540 LB · ATLAS STONES", "STRONGMAN SHOWDOWN, every 15 minutes" |
| 127-139 | Hall of Fame building, Pump Shop |

#### Cut list (beat = 0.5825 s)
| Beat | Scene | Words (all from the game's screens) |
|---|---|---|
| 0 | paper: the lifter (thumbnail art) | GET HUGE · 5'8" -> 7'0" |
| 1 | paper: the real logo, REP button, head, 455 LB panel | PLAY ON ROBLOX |
| 2, 2.5, 3, 3.5 | prints: bench clip, growth clip, VOLTA card, atlas-stone clip | LIFT, GROW, EVOLVE, COMPETE |
| 4 | logo again, TAP TO GROW panel | NO DAYS OFF |
| 5-6 | type scene | NO DAYS OFF. / EVERYONE STARTS TINY |
| 7, 7.5 | panels | R-E-P in marker / 455 LB · PRO FLAT BENCH |
| 8 DROP | ribbon: gold growth flash, head, REP button | (GYM ARC on the ribbon) |
| 9 | poster with the bench clip | FLAT BENCH · 455 LB |
| 10 | 4 cards with live clips | BENCH, DEADLIFT, ATLAS STONES, HALL OF FAME |
| 11 | VOLTA card | ALTERS · LEGENDARY · 0.6% |
| 12 | ribbon 2 + atlas-stone card | STRONGMAN SHOWDOWN · New record · 540 LB |
| 13 | poster with the growth clip | GROWTH SPURT · TAP TO GROW · 5'8" -> 7'0" |
| 14 | 4 cards | ALTER 15 (Gold · Gains x3.25), VOLTA, NEW RECORD, THE CITY |
| 15 | crumpled paper | HOW BIG CAN YOU GET? |
| 16 | Hall of Fame card | HALL OF FAME · WILL YOU MAKE IT? |
| 17-end | dark end card, logo in light | NO DAYS OFF · Search GYM ARC on Roblox · PLAY NOW |

#### Rules kept
- The platform's menu button (top-left of the game view) is never on screen: clips are cropped below the top 76 px and away from that corner. No platform logo or currency icon in our art.
- No invented numbers: every stat is read off the recording.
- Gameplay is shown inside cards and posters, never stretched to fill the vertical frame.

#### Learned (for the next game video)
- A game recording in the collage style = gameplay as 1 s clips (30 jpg frames, speed-ramped 1.3-3.2x) inside prints, posters and stamp cards. 9 clips were enough for 12.6 s.
- In-game characters are too small to cut out sharply. Use: the game's own key art for the hero, its real UI panels as stickers (REP button, 455 LB panel, VOLTA card, TAP TO GROW), and one colour-keyed cut-out (the gold growth flash, masked by its flat colour).
- rembg on the thumbnail art returned only the head for one and the upper body for the other: look at every cut-out.
- Display fonts have no arrow glyph: draw the arrow as a shape.
- The Studio recording has the window bars in it: next time record the live game full-screen (pipeline skill section 1) so the whole 1080p is game.

#### Files
- Build: `Roblox Playbook\Tools\Video kit\footage-kit.zip` -> `Gy.tsx`, `gy_assets.py`, `score_gy.py` (+ shared `fin.sh`).
- Output: Downloads `GYM ARC - TikTok ad collage style (13s, sound effects only, add the TikTok sound).mp4` and `... (13s, with my music).mp4`.

## 2026-11-12 GYM ARC - Does the intro make players leave (funnel)

### GYM ARC: does the intro make players leave? (12 Nov)

Owner: "does the intro also matter? is it why players leave"

#### Data (vault: [[2026-11-10 GYM ARC - Why the like ratio fell (74 to 69) + fix prompt]], Creator Hub funnel, 7 days, 26,902 new players)
| Step | Reached | Lost at this step |
|---|---|---|
| 01 Joined → 02 Genetics kept | 100% | 0% |
| **03 Walked to the Flat Bench** | 84.3% | **15.7% (the biggest single drop)** |
| 05 Bench reps | 73.0% | 13.3% |
| 09 Crunch step | 61.6% | 14.5% |

**Where the intro sits:** step 02 fires at join, before the intro (checked in today's Studio console). So the 15.7% lost before step 03 is three things together:
1. the intro cutscene;
2. the first walk / GO TO (it failed silently when the bench was taken; fixed 10 Nov);
3. plain bouncing.

The funnel has no step between them, so the intro's own share can't be separated yet. The Creator Hub funnel page failed to load today ("Request failed"); read it again after publishing.

#### The intro (today's playtests)
- About **35-45 s** before the player can move: Benny scene, the membership sign, a flyover of the whole town.
- SKIP is there, but small, and kids don't read it as "start playing".
- **Rule of thumb for Roblox kids:** the first 30-60 s decide it. A 40 s cutscene at the very start is a real risk. It is part of the step-03 drop, but probably not the whole of it (the GO TO bug was the confirmed one).

#### Recommended (not built yet)
1. **Measure it:** add funnel step "02b Intro finished" (with skipped yes/no and its seconds), so the next 7 days show the intro's own drop.
2. **Shorten it to ~15 s:** keep Benny shoving you, the "One day YOU'LL be the big one" line and the gym door. Drop the town flyover (the Progression Road and the gym signs teach the map later). Show SKIP as a bigger "PLAY" pill after 3 s.
3. **Target:** the step-03 drop from 15.7% to under 8%.

## 2026-11-12 GYM ARC - ELEMENTS storm icon + thumbnail

### 2026-11-12 GYM ARC - ELEMENTS storm icon + thumbnail

Made with /roblox-icon-thumbnail in the same ChatGPT chat ("Create Roblox Icon"). Files in `GYM ARC/Assets/thumbs_elements/`.

#### Files
- `icon_elements_storm_v1.png` (1254², graded) – A/B **variant**; the pink v6 winner stays live as the control.
- `thumb_elements_storm_v1.png` (1672x941, graded, pink brand logo top-left) – the new ELEMENTS thumbnail.
- `thumb_elements_storm_v1_nologo.png`, `*_raw.png` (ChatGPT originals), `elements_size_tests.jpg`.

#### Test numbers (64 px)
| | mean lum | corners | near-white | near-black | face/corners |
|---|---|---|---|---|---|
| Winner v6 pink | 0.28 | 0.02 | 11.7% | 56.7% | 24x |
| Storm raw | 0.39 | 0.11 | 12.5% | 37.6% | – |
| **Storm graded** | **0.32** | **0.02** | **11.8%** | **48.5%** | **30x** |
| Thumb storm (graded) | 0.35 | 0.19 | 3.8% | 36% | – (old lunge thumb 0.32 / 0.19) |
Reads at 60 px (white half + white teeth + cyan eye) and survives the blur test. Thumbnail reads at 384x216.

#### Prompts
Icon: winner icon attached + "copy its composition, framing and finish EXACTLY, only the element changes", storm right half (slate skin, cyan cracks, white square teeth, one cyan eye, not Venom), cyan glow + forks behind, near-black corners, no red/pink.
Thumbnail: bacon render + lunge thumb as style ref only; lunge with storm-skin fist, storm titan behind in clouds, white face key light, cyan rim, orange sparks only, top-left empty for the logo.

#### Upload (owner)
- Icon: Creator Dashboard > Experience Icon **experiment** (storm vs current winner). Don't replace the winner.
- Thumbnail: add to Thumbnails with the ELEMENTS publish (Saturday); keep the lunge thumb 2-3 days as the baseline.

#### Live thumbnail stats (checked 12 Nov 23:10, Home page, Nov 5-12, personalization on)
| Thumbnail | Impressions | Qualified plays | QPTR | Session |
|---|---|---|---|---|
| Old bright cartoon (big vs small, "70") | 553,795 (93%) | 11,948 | **2.16%** | 9.7 min |
| Pink lift "1,735" | 39,658 | 811 | 2.04% | 9.9 min |
| Pink "+1" (new Nov) | 1,086 | 6 | 0.55% | 6.4 min |
| Red/blue split (new Nov) | 681 | 3 | 0.44% | 3.7 min |
- The two new Nov thumbs are really losing, not just unlucky: at 2.16% they'd expect ~23 and ~15 plays, they got 6 and 3.
- Lesson: the old bright, clear "small vs huge" story still beats the dark GFX thumbs for clicks-to-play. The storm thumb is dark GFX too, so treat it as a test: swap it in for the two losers, keep the cartoon + "1,735" running.
