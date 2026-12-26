---
name: roblox-game-lighting
description: "Use for ANY Roblox lighting or 'make my game look better' work: setting up Lighting, Atmosphere, Bloom, SunRays, ColorCorrection, DepthOfField, sky, time of day, biome/zone moods, underwater or night looks, retro player outlines (Highlight) and random surface textures. Gives tested presets with exact numbers (incl. the Develuper 'look 10x better' stylized day), a backup-first apply script, a read-only lighting audit, and a Studio MCP loop that screenshots the look on phone and PC before calling it done. Use it even when the user only says 'the game looks flat', 'make it prettier', 'it's too dark', or 'add a sunset'."
---

# Roblox Game Lighting

Lighting is the cheapest big win in a Roblox game: five objects under `Lighting` decide whether a map looks like a default baseplate or a finished game. Three jobs, in order: **readable** (players can see the path, enemies and pickups on a cheap phone), **mood** (it feels like this game's place and time), **crafted** (contrast, depth and colour that look chosen, not default). Never trade readability for mood.

Reference files (read when the step needs them):

| File | Read when |
|---|---|
| `references/presets.md` | Picking or tuning a look. Exact values for: Develuper stylized day, golden hour, overcast, night, horror, neon/sci-fi, underwater reef (MEGA BITE's live look), cartoon/kid simulator. |
| `references/lighting-api.md` | Writing any lighting code: every property that matters, its default, its useful range and what it really does. Checked live in Studio (Nov 2026). |
| `references/look-check.md` | Before saying a look is done, or when the user says it looks flat, washed out, too dark, too blurry or "default". |
| `scripts/lighting_snapshot.luau` | Always first: read-only dump of the current lighting + a list of risks. Paste its output into the change log so the old look can come back. |
| `scripts/apply_preset.luau` | Applying a preset. Backs the current look up to `ServerStorage.LightingBackups` first, then applies; `RESTORE` mode brings a backup back. |
| `scripts/random_textures.luau` | Big flat map areas look copy-pasted: puts a random texture from a small set on every face and nudges each part's colour. Has an undo mode. |
| `scripts/retro_highlight.luau` | The "retro / Block Tales" look: an outline Highlight on every character that does not show through walls. A LocalScript to install. |

## 1. Read the game first

- **Snapshot.** Run `scripts/lighting_snapshot.luau` in the Edit datamodel. It lists the Lighting properties, every post effect (incl. ones under the Camera), sky, light count and shadow casters, and flags risks.
- **Find who else changes lighting at runtime.** `script_grep` for `Lighting`, `Atmosphere`, `ColorCorrection`, `ClockTime`, `Bloom`, `TweenService:Create(.*Lighting`. Many games have a zone/biome mood script, a day-night cycle, a cutscene grade, or a hit flash that tweens ColorCorrection. Editing the Lighting service alone is wasted if a script overwrites it on spawn, and it can break those scripts (they often cache the start values). Change the script's base table instead, or both together.
- **See it.** Start Play, `screen_capture` from the player's real camera in 2–3 typical spots (spawn, the busiest area, the darkest area). Edit-mode camera views lie: no runtime moods, no character.
- **Note the owner's rules** in the game's notes (e.g. "lighting never dark", a palette, an art style guide). They win over any preset.

## 2. Plan the look in one paragraph

- **Time and place:** e.g. "late morning, clean tropical island", "midnight graveyard, moonlit", "shallow reef, sun from above".
- **Key colour pair:** the light colour (OutdoorAmbient / sun / Atmosphere.Color) and the shadow colour (Ambient). Warm light + cool shadow, or cool light + warm shadow. Never both grey.
- **Where the eye goes:** the bright, saturated, contrasting thing should be the thing players need (path, goal, enemy, shop). The background is calmer, hazier, less saturated.
- **Zones:** if the game has biomes or areas, decide each zone's tint and fog *as a change from one base*, so the transitions stay coherent.
- **Device budget:** kids play on cheap phones. Plan for shadows and post effects that still read when the phone drops quality.

## 3. Apply it (backup first)

1. Pick the closest preset in `references/presets.md`, copy it into `scripts/apply_preset.luau`'s `PRESETS` table (or use the built-in ones), set `PRESET` and `TAG`, run it in the Edit datamodel. The script backs up the current look first (`ServerStorage.LightingBackups.<TAG>`); `MODE = "RESTORE"` brings it back.
2. Tune **in this order** (the Develuper order, which matches how much each step changes the picture):
   1. `LightingStyle` (Realistic = crisp shadows, Soft = gentle, cartoon) + `Technology` (Properties panel only, see below)
   2. `Brightness`, `Ambient` (shadow tone), `OutdoorAmbient` (lit-side tone), `ClockTime`, `GeographicLatitude` (sun angle)
   3. `Atmosphere`: Density 0.3–0.4, Offset 0, a little light Glare, a little darker Haze: depth without grey fog
   4. `Bloom` (bright things pop) and a touch of `SunRays` (strongest at sunrise/sunset)
   5. A `Sky` that matches the time (the toolbox is fine)
   6. **`ColorCorrection` last and most important:** contrast up (0.15–0.3), saturation to taste (0.1–0.5), a soft tint. "Contrast is what makes your game look sharp and clean."
3. If a runtime script owns some values (zone moods, day-night), change its base table so the new look survives Play, and keep a backup of the script (`<Name>_pre<Change>_<date>` in ServerStorage).
4. Extras, only when they fit the art style:
   - **Retro outlines** on characters: `scripts/retro_highlight.luau` (Highlight, `DepthMode = Occluded`, fill off). Max 31 Highlights render at once; fine for players, not for every NPC.
   - **Random textures + tone variation** on big flat map areas: `scripts/random_textures.luau`. Best on blocky Parts. On low-poly MeshPart art the textures barely show, so keep only the tone nudge there.
   - **Studs material variant** on the baseplate for a classic stylized look (MaterialVariant on Plastic, or a Studs `Texture` at ~0.78 transparency, StudsPerTile 8).

`Lighting.Technology` cannot be read or written by the Studio plugin (no capability). Set it by hand in the Properties panel and say so in the report. **Future** = the best lights and shadows from point/spot lights; **ShadowMap** = sun shadows only, cheaper. Phones may drop to lower quality on their own.

## 4. Verify in Studio (the loop)

When the Roblox Studio MCP is connected, do this before calling a look done:

1. Start Play. Screenshot the same 2–3 spots as step 1 (before vs after, same camera).
2. Run `scripts/lighting_snapshot.luau` in the **Client** datamodel during Play: the runtime look can differ from Edit because of mood scripts.
3. Device matrix: switch the Device Simulator mid-Play (`StudioDeviceSimulatorService:SetDeviceAsync("samsung_galaxy_a06")`, `"iphone_17_pro"`, then `StopSimulationAsync()` for PC). Check: UI still readable over the brighter/darker world, the darkest area is still playable, bloom does not wash out white UI-adjacent things (neon signs, white sand).
4. `references/look-check.md` against the screenshots. Fix the top problems.
5. Check the console for errors, stop Play, reset the device, and say "Studio reset to default viewport."

Do not save the place, publish, or spend Robux without the owner's OK. Play sessions are fine.

## 5. Report

- The look in one line, the preset used, and every value changed (old → new), or the backup name.
- Before/after screenshots (PC and a phone).
- What is not done: `Technology` set by hand?, night/day cycle checked?, real phone not checked, toolbox sky picked or still default.
- Save the change log + screenshots to the game's notes (the vault) like any other change.

## Do / don't
- **Bloom and exposure: judge at MAX graphics.** Studio MCP captures run at a lower quality, and scripts can't set the quality level (it needs RobloxScript capability). MM Outfit Catalog, 17 Nov: bloom 0.42/22/threshold 1.15 looked fine in Studio captures but blew white clothes and neon into blobs at the owner's full graphics. What worked: bloom 0.22/20/**threshold ≥ 1.6** (only neon glows), ExposureCompensation ~0.06, and pad spotlights ×0.6 over white outfits. Ask the owner for a max-graphics screenshot before calling a glowy grade done.
- **Glass hides particles:** windows that must show rain, snow or VFX outside use SmoothPlastic with Transparency 0.85+ and Reflectance 0.1–0.15, not Glass.
- **Light warm-up after joining** is engine-side (all Lighting values stay constant; the room is black for ~10–14 s in Studio). Fixes: fewer lights, Persistent streaming for the play area, a short branded loading screen, and the owner trying `Lighting.Technology = ShadowMap` (not script-writable).

- **Do** keep the Atmosphere Offset at 0 and the Density ≤ 0.45 on land maps: higher turns the horizon into a grey wall and hides the world you built.
- **Do** raise contrast before saturation. Saturation > 0.5 looks cheap fast, especially on green grass and red parts.
- **Do** give shadows a colour (blue-ish `Ambient` for day, purple-blue for night). Black shadows look unfinished.
- **Do** keep night readable: Brightness ≥ 1, Ambient no darker than ~(40,45,70), and real light sources (PointLights, neon) where players walk. "Dark" mood comes from contrast and colour, not from not seeing.
- **Don't** stack two ColorCorrections or two Blooms that fight. Name yours (`<Game>_ColorCorrection`) so runtime scripts find the right one.
- **Don't** leave `DepthOfField` strong on a gameplay camera: it blurs enemies and pickups at range. Keep FarIntensity ≤ 0.2 or use it only in menus/cutscenes.
- **Don't** use Bloom Threshold < 1 with Intensity > 0.6: everything white glows (sand, UI-coloured parts, snow).
- **Don't** set `ExposureCompensation` to fix a dark map: fix Ambient/Brightness. Exposure moves everything, including what was already right.
- **Don't** turn `GlobalShadows` off to "brighten" a map. It removes all depth. Raise Ambient instead.
- **Don't** apply a land preset underwater. Underwater looks come from Atmosphere colour/decay and a tinted ColorCorrection, not sun rays and sky (see the reef preset). Tested: the stylized-day preset on MEGA BITE's reef turned the water pale and milky, and the depth was gone.
- **Don't** write `Lighting.LightingStyle` (or `Technology`) from a game script. It needs the PluginOrOpenCloud capability, so a LocalScript errors. In the MM Outfit Catalog viewer that error left players on a black screen. Set them in Edit only, and wrap every runtime lighting write in `pcall` so one bad property can't break the flow (16 Nov).
- **Do** use a ViewportFrame + WorldModel for close-up "studio" shots (character viewers, shop previews, reveal stages) instead of flying the camera to a lit room. Lights after a camera jump take **4–12 s to warm up** on low graphics quality, so players see a dark silhouette first. A ViewportFrame lights instantly with its own `Ambient`/`LightColor`/`LightDirection` and ignores the map's mood. Set its `BackgroundColor3` to the darkest scene colour: see-through parts blend against it even when the background is hidden. Tested MM Outfit Catalog 16 Nov: lit at 0.5–0.8 s on PC and phone.
- **Do** neutralise the look when a screen must show true colours (clothes, skins): Atmosphere Density 0, `EnvironmentDiffuseScale`/`SpecularScale` 0 and grade/bloom off while it's open, then restore. Atmosphere and environment light tint white clothes blue.
- **Note:** a short `ColorCorrectionEffect` added for 2–5 frames (Saturation −1, Contrast 1, a tint) plus AlwaysOnTop Highlights is the "impact frame" VFX. See the `roblox-vfx-reveal` skill. Name it, add it, and destroy it; never leave it on or edit the game's own grade for it.
- **Don't** swap lighting objects for new ones at runtime (Destroy + Clone). Mood scripts hold references to the old Atmosphere/ColorCorrection and keep tweening a dead object. Change properties on the existing objects; `apply_preset.luau` restore does this.

## Tested (14 Nov 2026, MEGA BITE in Play)
- `lighting_snapshot`: read the full look, the 4 runtime scripts that touch lighting, 49 lights / 555 Neon parts, and 0 risks.
- `apply_preset` stylized_day: applied with a backup of 18 properties + 6 objects. Restore put every value back on the same objects and removed an added extra effect.
- `random_textures`: 528 parts / 3,168 textures, the video's 4 IDs load, and UNDO restored all 528 colours.
- `retro_highlight`: an Occluded outline on the player's fish, visible in the screenshot.


## Owner lesson (30 Nov 2026, GYM ARC Gem Mine): energy, not cozy, where players grind
Owner: "the lighting in the gem mine has to not be cozy or chill because thats what makes players feel sleepy or bored".
- A training / grinding room is lit like a sports arena, not a lounge: bright neutral-white key light on the machines and the players (white SpotLights over the aisle in front of the stations, so faces and plates are lit), cool-white fixtures, saturated accent colour from the theme (crystals), glowing interactables, a strong coloured landmark.
- What made it sleepy: a darker fill, warm amber pools, slow flicker, dim pads, low saturation. Two AI reviewers rated that version higher; the owner's rule wins.
- Numbers that worked (inside one gym only, through the per-gym mood script): Ambient #8995C2, exposure +0.16 over the cozy version, contrast 0.12, saturation 0.18; key spots #F2F7FF 2.4 range 26 angle 110; lanterns #D5EDFF 1.5; accents cyan #24DFFF 1.8 / magenta #EB38FF 1.4 / violet #8054FF 1.2, range 11 to 14, beside a cluster, about 12 in a 140-stud room; landmark core 3.2.
- Movement gives energy: accent lights breathe 12% in a wave along the room every 2.4 s. Never a strobe; off with `GuiService.ReducedMotionEnabled`.
- Neon violet with a lot of red blooms pink (#7A3DF0): use a bluer violet (#6A2FE0).
- To see whether lights cost frames, measure fps with them on and off in the same Play run; here it made no difference.
- Get the target first: ask ChatGPT for a lighting-only paintover of our own screenshot, then its recipe in numbers.

## Lesson (owner, 6 Dec 2026, GYM ARC): "everything white color is glowing"
- Never raise bloom or exposure for an event mood. Get the season from colour (ColorCorrection tint, warm/cool lights), not brightness.
- When whites glow, check these before anything else: EnvironmentSpecularScale (white smooth parts mirror the bright sky), per-zone exposure that scripts add at runtime (GYM ARC: GymMoodClient adds +0.30 to +0.55 in some gyms), Neon parts and auras, and the Bloom threshold. Compare the runtime values in Play, not the saved Lighting values.
- Ask which place, which device, and live game or Studio, plus a screenshot, before re-tuning. The owner has asked both "brighter" (13 Nov) and "too bright" (29 Nov).

## Lesson (owner, 8 Dec 2026, GYM ARC): "fix the game lighting" = a new room outside the mood box
- The new back hall (North Star stand, dumbbell windows) was built past the Starter Gym's hard-coded GymMoodClient box, so it got the town's look: 0.55 less exposure and the full outdoor haze (milky windows, brown and dim). Nothing in Lighting was wrong.
- Whenever the map grows, check every per-zone box in lighting scripts covers the new rooms: stand in each room in Play and print the runtime ExposureCompensation / Atmosphere.Density. Different numbers in two rooms of one building = a box gap.
- Indoors, thin the Atmosphere (Density ~0.2, Haze ~0.6) so windows show the outside clearly; outdoor haze through glass reads as fog.
## Lesson (owner, 15 Dec 2026, GYM ARC on a phone): "the lighting absolutely sucks!" at graphics 1
- **Multiply every grade in the stack before you judge one.** Three ColorCorrections were each only "slightly warm": the base grade 255,243,230, the per-gym grade #FFF0E0 and the phone grade 255,252,248. Together they made an amber cast that turned grey concrete brown and white strips orange. Their contrasts also add up (0.05 + 0.14 + 0.12 = 0.31), which crushed black machines and a black ceiling into one mass. Keep the **total** tint near 255,246,236 and the **total** contrast around 0.2 at graphics 1. Put the warmth in one grade only; the phone grade stays neutral.
- **With GlobalShadows off (low end), OutdoorAmbient lights indoor surfaces too.** A navy or dark night outdoor fill darkens a lit gym on phones. Tested: OutdoorAmbient set to red turned the whole hall red.
- **Never darken low end "for shape".** Phone exposure -0.15 and a fill ×0.72 made the street dim and brown. At graphics 1 there are no lamp pools, so the fill and exposure ARE the lighting. What worked inside: phone exposure total about +0.45, Ambient 206,204,204, outdoor fill 124,124,130.
- **Test values live in Play before baking them in:** set the Lighting attribute the mood scripts pause on (GYM ARC: `PreviewLighting`), then write the values on the client and capture. Force ClockTime with `BindToRenderStep(..., Last)`.
- **Studio gotchas:** setting `settings().Rendering.QualityLevel` from a Play client changes Studio's own graphics level, so set it back. The Studio MCP `multi_edit` `replace_all` reported success but changed nothing, so verify with script_grep. `ScriptEditorService:UpdateSourceAsync` + gsub worked.

## Lesson (owner, 15 Dec 2026, GYM ARC, round 2): "not vibey, moody and it has no creativity"
- **Bright and even is not "fixed".** Lifting the whole room evenly (fill 206, exposure +0.45) made it readable but flat: walls and floor as bright as the lamps, nothing pulls the eye. The owner wants low-key (Silver's Gym): black ceiling, dark walls, bright white panels, pools of light, deep shadow between them.
- **At graphics 1, build the light into the map.** Roblox draws almost no lamps there, so pools and wall glows have to be gradient decals: a white radial PNG on a thin invisible part over the floor under each downlight, and a cone "scallop" PNG on the wall at each wall washer. Make the PNGs with PIL, serve them with `python -m http.server`, upload with the Studio MCP `upload_image` (http://127.0.0.1 URLs work). Then dim the even fill lights and darken walls and floor a step, so the pools read on PC too.
- **Check graphics 1 in Edit** by turning every hall light off (store and restore), setting the phone values, GlobalShadows off and bloom off. The Edit viewport still draws lamps at quality Level01, so the quality setting alone proves nothing.
- **"Same at night and day":** pin one clock (`FixedClock`) in the shared day/night module that the server lamp switcher uses too, not only the client sky, and turn off any first-session daylight hold.
- **Players read in a dark room by outlines:** one Highlight per player (fill off, thin outline, a colour per player, yours white and AlwaysOnTop), never on NPCs (31 Highlights max).
- **When the owner says they will test, stop Play-testing:** check in Edit and hand it over.

## Lessons: baked floor light for graphics 1 (15 Dec 2026, GYM ARC)
- Graphics 1 draws almost no Lights, shadows or bloom, so bake light pools and machine contact shadows into RGBA Decals on invisible carrier parts above each floor (tiles of 40 studs or less, 256 px). A Top-face decal on an unrotated part puts image row 0 at the +Z edge; bake with X flipped.
- **Z-fighting:** a carrier 0.025 studs above the floor flickered into hard bands and triangles at a distance wherever it ran under a raised mat. Mask every tile to alpha 0 where a higher floor covers it, and keep carriers at least 0.1 studs above their own floor.
- **A MaterialVariant ColorMap multiplies Part.Color.** A near-black variant map renders black at graphics 1 whatever the Color is. Check the map's mean colour.
- **Never run a graphics-1 test (all Lights off, night values) without restoring in the same call chain.** Team Create keeps the state if Studio drops, and nothing records which lights were already off. Before the test, save the list of lights that were already off to an attribute.
- **Uploads:** an image of a near-naked person got the account moderated, and Studio closed. Never upload such images, and keep any person in an image clothed.
- Check the other sessions with list_sessions before editing map parts that another session may be changing.

## Lessons: making a dark "Silver's Gym" mood (15 Dec 2026, GYM ARC)
- **A light's Range must reach the floor.** A ceiling SurfaceLight or SpotLight with Range less than or equal to its height lights almost nothing below it. Check `Range > height + 6` before tuning Brightness.
- **Lit bays, dark aisle:** lights above the walkway (spine diffusers) flatten the room. Dim them to about 0.3 and put the strong warm light in the equipment-bay lamps.
- **Indoors, cut the sky light:** EnvironmentDiffuseScale and EnvironmentSpecularScale at 0.65 / 1 leak daytime sky into the hall and turn dark walls navy. Use per-zone values of about 0.12 / 0.3, plus a cool dim Ambient (about 46,47,54) for the shadows and warm lamps (#FFE2BC) for the light.
- **Baked-light decals are only for low-end devices.** On PC they paint a cream layer over the floor and erase the real lamp pools. Save them hidden and show them from the low-end client script.
- **Floor value order:** aisle darkest, the lit equipment floor lighter only through light. A light porcelain walkway rendered lighter than the lit mats and killed the mood. Use dark cast concrete for the walkway and plain dark rubber for the mats (a high-contrast crumb texture reads as sand).
- **Debug a flat room with an A/B:** switch off every Light (tagged so they can be restored), then only one group, and screenshot each, to find which lights actually make the floor light.
## Lesson (owner, 24 Dec 2026, legends tower defense): "Lighting of the lobby sucks", "packed tight and compressed"
- A closed round hall with a roof was lit flat and brown, however the lamps were tuned. Light cannot fix a closed room: take the roof and walls away first, then set the sun.
- What worked outdoors: ClockTime 15.4, latitude 46, Brightness 3.2, Ambient (98,94,134), OutdoorAmbient (124,126,166) (shadows bluer than the light), warm ColorShift_Top (100,60,6), contrast 0.17, saturation 0.17, haze 0.8, one lawn colour. Two fresh judges, opposite orders: lighting 6 -> 7.5 and 6 -> 8.
- Check a place people stand in with numbers: share of spots under a roof, nearest wall, free directions, gap between things.
