---
tags: [roblox, game-design, template]
created: 2026-12-11
---
# Minimalistic Modern

Reusable game design template for current and future projects. Duplicate this note into the project folder and link back to this master. See [[Build an AI - Reference study]] for a worked example.

## Working method

**Study first, then do it.** Review the reference in motion and in still frames. Record the action, feedback, timing, and player outcome. Label what you observed, what remains unverified, and what you propose to build. Carry over useful mechanics using original environments, interfaces, characters, art, and audio.

**Save newly learned important things in Obsidian.** Add durable findings, decisions, corrections, and owner preferences to the relevant project or shared playbook note. Include the source and verification status when they matter. Link the note where a future chat can find it.

## Project brief

- **Game / target devices** —
- **Player fantasy** —
- **Core loop** — Action → feedback → reward → next decision.
- **First success** — What can the player complete on their own?
- **First meaningful choice** — What do they gain, spend, or risk?
- **First playable scope** —
- **References and timestamps** —
- **Unknowns to verify in a playtest** —

## Design checklist

| Area | Fill in for this game |
|---|---|
| Physics and controls | Camera, targets, inputs by device, carry and drop behavior, placement preview, snapping and rotation, collision rules, recovery from invalid actions. |
| Animation | For each major interaction, specify start and end states, motion and duration, interruption behavior, and cues for success or failure. |
| GUI | HUD essentials, contextual prompts, opened panels, purchasing requirements, loading and error states, input hints, readability on small screens. |
| SFX | Give important actions recognizable sounds. Cover pickup, confirmation, warning, failure, and milestone. Specify what plays in the world and what only the acting player hears. |
| Music | Specify mood, loop and transition points, volume controls, and where effects need space in the mix. Record track provenance. |
| Graphics and VFX | Define palette, lighting, materials, silhouettes, interactable accents, and effects for state changes. Prioritize readable objects at gameplay distance. |
| Tutorial | Teach one action at the relevant object. Show the input and clear the hint on success. Explain the exact blocker and how to recover on failure. |
| Simplicity | List what players must understand now, what the world or interface can show at a glance, and which systems unlock after the first success. |
| Progression | Define the starter reward, first upgrade, visible tradeoff, and when complexity increases. |

For every important action, fill in this chain in the project note: **Input → validation → object state → animation / sound → UI feedback → recovery path.**

## First playtest

- [ ] A new player can identify and complete the first objective using the game’s cues.
- [ ] Every core action shows what happened, including one failure and its recovery.
- [ ] The first reward gives the player a clear next choice.
- [ ] Prompts and panels stay readable with intended inputs and screen sizes.
- [ ] With music muted, players can distinguish key action sounds. With all audio muted, they can still read every essential state.
- [ ] Motion communicates when an interaction begins and ends.
- [ ] Record findings and design decisions in Obsidian and link them from the project note.

## 3D modeling and textures

Read [[Brain/Skills/roblox-3d-model-from-sheet/SKILL|Roblox 3D model from a design sheet]] and [[Brain/Skills/roblox-custom-textures/SKILL|Roblox custom textures]] before modeling.

1. **Draw the asset from several angles.** Use the project's original art and references to make an orthographic turnaround and a labeled exploded diagram. Align the views to one scale and give each component its own panel. Mark attachment locations, pivots, thickness, clearances, and material boundaries. Add sections where a view hides depth, such as a port or a socket. ChatGPT can generate these 2D sheets. The vault's later workflow prefers Gemini first and keeps ChatGPT as a fallback.
2. **Measure before opening Blender.** Check that all views agree. Choose an overall scale and save each part's dimensions, proportions, offsets, and pivots in `build_spec.json`. Trace per-part silhouettes from the approved sheet. Cross-check generated measurements against the drawing and available source dimensions.
3. **Build the forms in Blender.** Model separate parts for anything that installs, opens, or moves. Include visible thickness, bevels, raised lettering, recesses, and seams where they affect silhouette, shadow, or motion. Reserve fine surface variation for the maps. Budget based on viewing distance and how often the asset repeats. Keep repeated pieces lean and give close-up interactables and showpieces the detail their framing needs.
4. **Finish the materials.** Author clean UVs and sharp custom textures, with consistent texel density and surface detail at the right scale. Carry patterns around visible edges without stretching or obvious seams. Use color, roughness, metalness, and normal maps where they improve the finish. Check matte faceted props in the game's lighting before choosing PBR.
5. **Verify the export.** Save orthographic sheet-versus-render comparisons per part in `gate/` and apply the skill's silhouette and landmark checks. Inspect backs, undersides, edges, intersections, export scale, pivots, and normals. Verify the imported mesh at actual gameplay distance in Studio **Play**, including close-up interactions and performance when copies repeat. Keep the sheets, build specification, Blender source, texture maps, and review renders with the project.

**Workshop example.** Start with a tower, its removable panel, a GPU, RAM, and cable connectors. Measure the socket spacing, card thickness, latch pivots, and connector reach on the sheets. Preview the panel opening, components seating, and cables attaching before adding surface wear or other small texture details.
