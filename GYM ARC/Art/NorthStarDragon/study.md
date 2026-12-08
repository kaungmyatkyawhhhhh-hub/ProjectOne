---
tags: [gymarc, art, northstar, study]
---
# North Star Serpent Dragon: study (8 Dec 2026, worker north-star-pack)

The owner said: "wanna make north star have like a creature, like a north star serpent dragon". The founder's brief: the dragon is the North Star aura's centrepiece and replaces the wings. lift-vfx keeps the ground ring, tip glows and bursts.

## What I watched
- **Sol's RNG "LEVIATHAN"** (1 in 1.73B, Transcendent), a full showcase (YouTube ET98B4ln6VA, frames in `study/`). This is the best creature aura in a top aura game.
- **Blade Ball** aura showcase (rosyJI497NQ). Its auras are flames, horns and beams on the body; no creature. The Serpent event's "Serpent's Aura" emote hovers the player and draws energy beams, not a body. The Lunar update's "Dragon Guardian" ability puts 3 dragons round you as a shield (an ability, not an aura).
- **Blox Fruits Eastern Dragon** showcase. It is a transformation, not an aura: no help for us.
- Web/devforum: a segmented creature (worm/serpent) is a chain in which each segment follows the trail of the one in front. Orbiting things are client-side CFrame math (sin/cos), never welded to the player: a weld turns the player, and server-driven follow lags.

## Leviathan, measured from the frames
- **Size against the character:** the coil is about 2.5-3x the character's width and about 1.3x its height. The body is thick: about half a character width, much thicker than a ribbon.
- **Path:** a HELIX of about 2 turns around a vertical axis through the player, from the ground (inside a glowing vortex ring) up to just above the head. The head rests at the top, pointing out and slightly forward, and turns to face the camera at times. The tail and the fins at the bottom flick outward.
- **Speed:** the whole coil turns slowly, about one turn every 6-8 s. The head bobs about every 2 s. Nothing snaps.
- **How the body follows:** the segments slide ALONG the helix (they don't swing). The body reads as one smooth tube because the segments overlap.
- **Glow:** a dark body with bright cyan fins and edge lights. Glowing flecks drift. Under it sits a vortex ring and a cylinder of light (lift-vfx already has our ground ring).
- **Problem:** the coil HIDES the player almost completely. In an RNG game that's fine (the aura is the show). In ours the player must see their own muscles: our coil must be looser and sit at chest-to-head height (founder: never in front of the face for the owner's camera).

## What our dragon does (design)
- **Look:** an Eastern serpent dragon in the North Star style (white enamel + gold + candy-cane red stripe bands, gold horns, a gold star with a ruby centre on the forehead, emerald accents, star-dust glow tips on the tail and whiskers). Low-poly faceted like the North Star icon and the gauntlets.
- **Size:** coil radius = 1.25x the body's half-width (it always clears the arms and gauntlets). Body thickness is about 0.35x the torso width. Head length is about 0.6x the torso width. All of it scales with the character's visible size (MuscleMeshes bounds), like the gauntlet fit.
- **Idle:** 1.25 turns of a lazy helix from the waist to above the head, turning once every 7 s. The head rests above and BEHIND the shoulder line, facing outward along the path. Its height bobs ±0.15 studs every 2.2 s. The section crossing the front at face height is pushed outward and down (a dip in the helix on the camera side), so it never covers the face from the owner's camera.
- **Rep:** a surge. For 0.6 s the speed goes to 4x along the path, the head shoots ahead by a quarter turn and eases back, the emeralds and the forehead star flash, and the tail-tip star dust bursts.
- **Crit:** the head leaves the helix and REARS up over the head (rising 1.2 body-widths, chin up). At the top, a roar flash: the star flares and a gold shockwave ring plays. Then the head settles back along the path over 0.8 s.
- **Segments:** a head, 12 body segments tapering toward the tail, and a tail with a star-dust tip. Each is its own MeshPart, placed at a distance along the path with a fixed gap and facing along the path's tangent. Up is kept to the helix's outward normal, so the body never twists.
- **Budget:** 3k tris at most. Client-only, anchored, no collide, query or touch. Hidden past 60 studs and on low graphics quality. Other players see a lighter version (fewer segments, no glow lights).

Sources: [Sol's RNG auras (progameguides)](https://progameguides.com/roblox/all-auras-in-sols-rng-and-how-to-get-them-roblox), [Leviathan circles the character (beebom)](https://beebom.com/best-sols-rng-auras), [Blade Ball Serpent Aura emote (gosunoob)](https://www.gosunoob.com/guides/blade-ball-serpent-aura-emote/), [Blade Ball dragon abilities (progameguides)](https://progameguides.com/roblox/all-blade-ball-dragon-abilities-and-what-they-do/), [Worm-like behaviour (devforum)](https://devforum.roblox.com/t/worm-like-behavior/1538578), [Weld vs script follow for auras (devforum)](https://devforum.roblox.com/t/how-do-you-weld-a-part-onto-a-player-and-have-the-player-still-able-to-move/3354249).
