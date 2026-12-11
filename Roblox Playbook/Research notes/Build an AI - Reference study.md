---
tags: [roblox, reference-study, game-design]
created: 2026-12-11
---
# Build an AI - Reference study

Worked example for [[Minimalistic Modern]]. Source: [ItsChalls gameplay walkthrough](https://www.youtube.com/watch?v=zXQOIaiLmcA). Studied the transcript and sampled gameplay frames and motion. Findings describe the walkthrough. The prototype below is a proposed original design.

## Observed gameplay

Assemble the computer, including processor, cooler, RAM and GPU. Open deliveries, install the hardware, connect power and Ethernet, boot the rig, and train a simulated model. Training improves earnings. Spend the earnings on faster parts, additional rigs and circuits, then move from a garage toward a warehouse. Better GPUs improve compute and have RAM and power requirements. Power and connectivity issues appear in diagnostics. The model can train while the player steps away from the terminal. The guide does not establish offline persistence after leaving the game.

| Time | Detail |
|---|---|
| 0:05–0:30 | First-person workshop tutorial. Point at the object and click to pick up components. One current instruction appears in a checklist. Door has an aim-and-use prompt. |
| 0:30–1:24 | Garage door moves, packages are carried in the foreground, a placement outline and turn input appear, opened boxes reveal components, and power and Ethernet are visibly connected before boot. |
| 1:30–1:50 | Terminal shows a countdown, score trajectory, capability bars and sample model output during training. |
| 2:14–3:38 | Shop cards show price, compute, wattage, RAM requirements and unlocks. A delivery panel shows order status and arrival. The player unpacks the new GPU, installs it and powers up again. |
| 4:11–5:38 | Extra circuits support more hardware. A loose connection needs attention. The monitor shows the final seconds, then reports score, grade and progression. |
| 6:20–7:52 | The workshop whiteboard diagrams network and circuit limits. At 6:26 the board reads **1,800 W per circuit**, and the HUD shows **3,600 W total**. The caption missed the leading digit. Later spaces show larger installations and rack-style hardware. |

## Craft details

- **Physics and controls** — Targeted first-person pickup, visible carrying, put-down preview, rotate, distinct open action, and visible cables. The footage does not verify collision rules, loose-object physics, cable simulation, or mobile controls.
- **Animations** — Garage door travel, transition to foreground carry, package states and live terminal changes are visible. Exact animation curves, timings, and component snap behavior remain unverified.
- **GUI** — Contextual prompts near the aim point, a small HUD for cash, compute, and power, separate terminal and store views, countdown and capability bars, and requirements and delivery states in the store.
- **SFX** — Individual interaction sounds are difficult to isolate from narration and editing. No specific in-game cues confirmed.
- **Music** — Music appears in the video. Its source, loop and in-game mixing remain unverified.
- **Graphics** — Warm overhead lights, wood, concrete, visible conduit, recognizable hardware and color-coded connectors. A whiteboard conveys systems information in the room.
- **Tutorial and simplicity** — The player handles one clear action at a time while learning assembly. Hardware constraints and expansion become meaningful once one rig is running.

## Proposed first playable

An original workshop with one workbench, a starter rig, a package delivery, power and networking, a training terminal, passive earnings, and one GPU upgrade. Show the GPU’s speed benefit and power draw before purchase. Let the player trip and recover the breaker through a visible diagnostic. Start with one circuit and introduce expansion once the player understands the constraint.

Give pickup, unpacking, component installation, cable connection and boot short original animations and readable end states. Design distinct sounds for seating a part, breaker failure and training completion. Use a quiet original music loop with independent volume. Keep cash, compute and power visible and put detailed information on the terminal. Use original names, art, interface layouts and audio.

**Playtest:** A new player can unbox, install, boot, finish training, buy an upgrade, and recover from an overloaded circuit using the game’s cues. Studio had no connected session during the study, so the observations are from footage and the proposed design has yet to be playtested.
