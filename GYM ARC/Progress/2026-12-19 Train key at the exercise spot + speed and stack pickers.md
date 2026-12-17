---
tags: [gymarc, lifting, ui, progress]
---
# TRAIN key at the exercise spot, speed and stack pickers (19 Dec 2026), saved v4372, not published

## 1. The key sits where the exercise happens
Owner on a treadmill: "the train button should always be at the exercise's location". The key had floated up near the console top.
- **MachineService.setupMachine:** the PromptAnchor now goes over the spot where the body is on that machine, 3 studs off the floor (a 5'0" chest). Every prompt uses it, dumbbells and Strongman included. The spot is:
  - a standing or sitting pose's `position`;
  - a lying pose's `body`;
  - a hip thrust's `padEdge`.
- **MachineKeyClient:**
  - the key's centre sits on the anchor (the holder's AnchorPoint is 0.5, 0.3), so it adds no extra height;
  - `ours()` skips prompts tagged `NpcPrompt`;
  - an ObjectValue `MachineKey.Picked` names the machine the key is showing for.
- **MachineSignsClient:** for that machine the sign's name hides. The diamond hides only when it would be within 70 px of the key.
- **Check (live server):** 240 of 240 machine prompts are on a PromptAnchor, none on a character, none more than 1.5 studs off the use spot, all 2-5 studs off the floor. Shots: the far treadmill's belt; a flat bench at chest height, with the name hidden and the diamond above.

## 2. Speed and weight pickers (they were lost, now restored)
Owner: "cant change how fast i go in the machine, cant change weight in cable machines".
- **Cause:** on 10 Dec the Power Lifters-style lift card replaced the old weight card. `MachineHud` now forces `panel.Visible = false` (line ~1357), and that card held the - / + stepper. Barbells got the plate rack in its place and dumbbells have their own picker, but cardio and pin-stack machines were left with nothing. There's also a leftover `pinStack` in PlateRack that was never defined (always nil) and does nothing.
- **Fix:** a steps mode in `Shared.UI.PlateRack` for every machine with no plates to load (cardio, pin stacks, Strongman), using the same column and rows as the plates.
  - The button reads CHANGE SPEED on cardio and CHANGE WEIGHT elsewhere.
  - Rows show the last 6 usable real steps (light to heavy) and the next 2 locked, each with the EXP it needs.
  - A tap sends the same SelectTier the - / + used. The server keeps the choice per machine.
  - There's no Remove or Load Best button in this mode.
- **What already existed, unchanged:**
  - EXP and coins per step rise with speed or weight (the tiers' gains);
  - the belt scroll, run stride and console readout follow the tier's mph;
  - the stack's selector pin moves to the chosen block (MachineService.updateStack, StackCount).
- **Play check** (temporary data: TestExisting + TestMuscleExp 20000, both cleared afterwards):
  - treadmill: 2 MPH, then 4 MPH (Tier 3, readout 4 MPH, longer stride);
  - ProGym Lateral Raise: 10 LB, then 30 LB (Tier 3, StackCount 3).
- **Backup:** ServerStorage.KeyPicker_Before19Dec.
