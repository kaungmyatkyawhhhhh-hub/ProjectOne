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

## Claude's study (14 Dec 2026): the computer, store and deliveries
Watched the same walkthrough (8:04, uploaded 9 Dec 2026) as frame sheets plus sharp frames. The audio is the YouTuber talking; it wasn't transcribed.

- **The computer is a real object.** It sits on the desk; aim at the screen and press E ("Use computer"). The HUD also has left-side shortcut buttons: Shop (G), Terminal (T), Browser (B).
- **Desktop home** looks like a phone or tablet home screen: big coloured app icons with a one-line caption under each (Terminal, Browser, Property, Electrician, My rigs, Top models, Access, Interiors), plus a clock, cash and $/min on the right.
- **Store = a fake website** ("RIGSTOCK, Parts for people who build", URL bar `rigstock.shop/graphics-cards`, "Delivered to your door in 20 to 60 s", balance top right). There are category tabs with counts and product cards: picture, name, type, grey stat chips, yellow requirement chips ("needs 8 GB RAM"), red price, then an Order button with a quantity, or "Locked" with the reason ("Unlocks at Gen 1", "Unlocks in the apartment"). The first card is tagged STARTER PICK. A side panel shows "Deliveries, 1 on the way" with a progress bar from ORDERED to AT THE DOOR and a countdown, plus a "Your garage" summary.
- **Tutorial inside the UI:** big orange callout boxes with arrows, e.g. "Your order lands on the driveway →" and "Ordered. Leave the computer and meet it at the driveway →" pointing at Close. A sticky-note checklist sits top right ("1 of 2: Your graphics card is on the way. It lands on the pad in the driveway").
- **Delivery:** the HUD top right shows "ON THE WAY, Varro Pulse 4, 23 s" with a bar. The box lands on a marked pad by the garage door. Open it and the part comes out. The empty box gets flattened (E) and dropped in a recycling bin.
- **Property app = a real-estate listing site** ("LINTEL, Homes worth moving for"). It shows a photo, price, "One payment. The movers are included." and a "Buy and move in" button, blocked with a reason while training runs. There's a "What you get" checklist and a "Compared with your garage, Now / There" table (power, outlets, room for rigs). Paid cosmetic fit-outs (99 R$) sit under the photo.
- **Electrician app = a contractor site** ("Brightwire Electric", van photo) with services as cards: Extra outlet $300, Third circuit $2,500, Heavy circuit $6,000.
- **Takeaway for Fix a Bot:** every purchase is shopping on a believable website, then something physical arrives and you handle it. Menus look like real sites/apps kids know, never a plain list. Locks always say why. The next step is pointed at with a big arrow callout.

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
