---
tags: [gymarc, research, vfx, northstar]
date: 2026-12-10
---
# Study: what makes a top Roblox aura read as "insane" (for North Star VFX v2)
Owner, 10 Dec: "the 2 star spinning model in north star looks so bad. the north star needs WAY better vfx".

## Sources
- Our own watch study of 40 Sol's RNG 100M+ aura cutscenes: [[2026-11-05 Research - Sols RNG 100M+ aura cutscenes (40 watched) + Immortality and Regrowth videos]].
- Aura playbook: [[Playbook notes - Loading, auras, trainers, retention (29 Oct 2026)]] section 3; [[Playbook notes - Visual effects]].
- Web, 10 Dec:
  - Beebom's Sol's RNG best auras: https://beebom.com/best-sols-rng-auras
  - DevForum, "How do y'all make auras": https://devforum.roblox.com/t/how-do-yall-make-auras/1383893
  - DevForum, open-source mesh flipbook pack: https://devforum.roblox.com/t/open-source-mesh-flipbook-pack/3635032
  - DevForum, feedback on a first aura: https://devforum.roblox.com/t/feedback-on-first-aura/2939951
- Owner taste: lift VFX = low-poly Blender meshes + timing keys, his favourite (memory: vfx-as-blender-meshes).

## What the top ones do
1. **ONE signature shape, big and simple.**
   - Gargantua: one golden star that approaches, turns, grows, then a 6-ray starburst ("simple and huge").
   - Atlas: a warm star inside rotating armillary rings.
   - Apostolos: a compass-star sigil revealed in waves.
   - The best auras are recognisable from a single silhouette at phone size.
2. **The aura frames the character, never buries it.** DevForum critique: "an aura should highlight the character", not the particles.
   - Top auras sit BEHIND or AROUND the body (halo, back emblem, ground sigil), not over the face.
3. **Motion has a rhythm:** a slow idle (rotate / breathe) plus rare big hits.
   - Sol's RNG cutscenes build, then hit once. Constant flashing reads cheap, and the kid-sim rule is no more than 3 flashes a second.
4. **Layers by distance:** a strong silhouette (seen from 60 studs), mid detail (rings, rays), small sparkle (close up only).
5. **A creature or a companion is a hero feature.** Equinox: "a creature appears and circles around your character". Our serpent already is that, so the new piece must SUPPORT the serpent, not compete with it.
6. **Colour discipline:** 2 to 3 colours. North Star = warm gold + ice white + a red accent (the serpent's palette).
7. **Mesh over sprite** for premium. Sprite / flipbook auras got "the vfx sucks" from our owner; mesh pieces (rings, shells, shards, blades) with scale and alpha on timing keys got "the best one in game".

## Why today's 2 spinning stars fail
- Two small same-size stars orbiting the head: no hierarchy and no hero. They read as "two things spinning" (a placeholder look).
- They cross in front of the face and compete with the serpent's head on the shoulder.
- They have no state change between idle and lifting, so nothing reads as power.
