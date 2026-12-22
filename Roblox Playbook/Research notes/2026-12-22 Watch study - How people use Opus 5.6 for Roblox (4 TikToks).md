---
tags: [research, watch-study, opus-5-6, vfx, blender, cutscene]
date: 2026-12-22
---
# How people use Opus 5.6 for Roblox (4 TikToks, every frame)

Owner, 22 Dec: "These people use opus 5.6 very greatly and i want to do like these too."
Method: all 2,435 frames at 30 fps were captured and looked at as small pictures, key moments enlarged. Sound was **measured, not heard**. Tool: `Tools/Video kit/tiktok_every_frame_30fps.js`.

**None of the four shows a prompt, a chat or code.** SAW = on screen. CLAIMED = the creator's words.

| Video | Shows | Frames | Plays | Claimed method |
|---|---|---|---|---|
| [renzoku_dev](https://www.tiktok.com/@renzoku_dev/video/7721932821622820135) | Water-world ability in Roblox Studio | 440 | 8,190 | "New Opus 5.6 and one prompt". Other posts mention a skill, a reference, "train your Claude" |
| [lustingness](https://www.tiktok.com/@lustingness/video/7721889766551145735) | Opus vs Sonnet, same gun picture | 729 | 23,000 | Gemini reference sheet, Blender, "my method" (sold, not explained) |
| [axe_hmmm](https://www.tiktok.com/@axe_hmmm/video/7722011211923016980) | "STARBORN" galaxy cutscene | 798 | 12 | "Opus 5.6 + VFX + cutscene skills" |
| [floatingguyss](https://www.tiktok.com/@floatingguyss/video/7721910398819126561) | Sword finisher cutscene | 468 | 57,100 | 30 min of VFX research into an Obsidian vault first, then Claude Code + Blender, high effort, "oneshot, 20 mins" |

"One prompt" leaves out the preparation: references, a skill, or half an hour of research.

## The method (put together from all four)
1. **Research first**, rules saved in the vault.
2. **One labelled reference sheet** of the thing: side, top, game camera, part close-ups.
3. **Blender for the model**, in phases with a look after each: grey shape, colour and glow, idle, attack, special.
4. **Moving parts stay separate meshes**, so it can assemble, burst apart and animate.
5. **A shot list for the cutscene**: time, camera, subject, effect, sound per beat.
6. Check a screenshot of every beat.

## The cutscene recipe (SAW)
renzoku, exact times: normal view 0-1.07 / cut to black 1.10 / flat blue silhouette with only the sword glowing 1.13-1.5 / bright ring grows and the new world appears inside it 1.5-2.4 / horizon, clouds, light rays 2.4-3.5 / colour returns to the character 3.5-4.1 / push in to the face 4.1-5.0 / hold 1.8 s / cut to behind, camera pulls out 6.8-9.2 / splash ring 9.27 / white fade 10.8-11.1 / normal world.

Shared by the three cutscenes:
- **Dark or still right before the biggest hit.**
- **Impact frames:** 1 flat red frame with silhouettes for a big hit; 2 black + 2 white, or 5 alternating, for the finisher.
- **The world changes** (ring, tear, slice) and changes back.
- **One small palette** (blue + white; black, red, pink, white; purple + near black).
- **Hold the hero shot 1 to 2 s.** Shots around it are about 1 s.
- Effects are solid shapes that break, not only soft particles.
- Sound hits line up with only some of the picture hits.

## Weak points to avoid
Empty baseplate, cluttered bright middle, glitch bars over the action, Claude-picked sounds ("they are horrible", creator). All are cutscenes; none proves it works as gameplay.

## Correction (owner, 22 Dec)
"theyre plain characters because its a placeholder, it can be the player's character or a npc character." The grey dummy is **not** a weakness: it is a stand-in. The cutscene is built once on a standard rig, and any character (the player's own avatar or an NPC) can be put in it.

## For our legends tower defense
- **Cutscenes take a character as an input:** build and time them on a dummy, then swap in the player's avatar, a unit or a boss. The player's own avatar can be in the boss entrance and the win scene.
- El Silbón is not a standard rig (far taller), so his own moves need their own animation; only camera, light, effects and the player's part are shared.
- El Silbón: reference sheet, then Blender model with separate parts.
- Boss entrance 5-6 s, skippable: black, silhouette with glowing eyes, dusk world opens in a ring, slow stand-up, face, name. Same recipe, longer, for winning him.
- Impact frames only for the boss and top units. Honour reduced motion: no flashing.
- Units on the field need far fewer triangles than their one hero gun (about 9,000).
- No anime characters: they belong to somebody.
