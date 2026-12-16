---
tags: [gymarc, lifting, ui, progress]
---
# TRAIN key always on the machine (16 Dec 2026), saved v4269, not published

Owner, on a screenshot: "Make train button always on the machine". The E / TRAIN key floated on the player's back beside a bench.

**Why:** MachineKeyClient drew the key at the machine's bounding-box top, then clamped it into the middle of the screen (where the player stands in third person) and snapped it to the screen centre whenever the machine was off screen. Most machines also hung their prompt on a floor-level Base or Platform part (0.2 studs off the floor).

**Fix:**
- **MachineService.setupMachine:** each machine prompt on a part moves to a new `PromptAnchor` attachment, 2.5 studs over its seat or bar. The first match in this order sets the spot: Pad, Seat, BackPad, Bar, FootPlatform, Console, Platform. It is clamped 3-7 studs off the floor, so every copy uses the same spot. `RequiresLineOfSight = false`. Dumbbell `PromptAt` and Strongman `PromptPart` spots keep their own.
- **MachineKeyClient:** the key's bottom sits on that anchor point. It only gets a small nudge clear of the menus, and when the machine is off screen there is no key.

**Check (live server):**
- 336 machine prompts: 256 on PromptAnchor, 68 on PromptAt, 12 on PromptPart;
- 0 on a character, 0 more than 4 studs off their machine.

On the client, the key's bottom matched the bench anchor's screen point (after the 58 px top-bar inset). One shot shows E / TRAIN on the flat bench's bar. Arm-wrestle tables go through the same key code.

**Slip:** a `--` comment in a one-line table broke MachineKeyClient during another session's Play. It was hot-fixed in that client and fixed in Edit before the save.
