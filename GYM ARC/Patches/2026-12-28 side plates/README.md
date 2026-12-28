---
tags: [gymarc, patch, gui]
created: 2026-12-28
---
# Plates at the side of the lifting screen (v5344, switched OFF)

Owner, 28 Dec, with a deadlift picture: "remove the change button and make it like powerlifters with the weights on the sides because people are lazy to click on change button and they want to directly add / remove plates."

**Switch:** `GlowUI.Switch.IconSide = false`. Studio test: `workspace.TestIconSide = true`. Turn on only after the owner's yes to the pictures.

## What it does
- Bar machines: one button per plate (our plate colour), light to heavy, locked ones dark with what unlocks them. One tap = one more on each side. REMOVE above takes the last one off; its room is kept while hidden so the plates never move under a finger.
- Stacks, dumbbells, treadmill: + , the weight or speed, - .
- A tap during a rep waits for that rep to end. A tap still waiting is dropped if you get off the machine.
- The server's checks are unchanged (PlateRack's own add and remove).
- REPS moves up beside STOP, smaller.

## Lost compared with the CHANGE screen
LIGHT / NORMAL / HEAVY / NEW BEST faces, MAX, and UNDO (REMOVE does undo's job).

## Last weight
The machine already loads it: getting back on in the same visit brings the same plates; after rejoining, the weight the server remembers. On a fresh bench the bar shows empty until the first rep, then the plates appear (as before this change).

## Code
`Shared.UI.PlateSide` (new), `Shared.UI.LiftSoul` (column built in place of CHANGE), `Shared.UI.PlateRack` (Soul.color, Soul.repLeft), `MachineClient` (repLeft for PlateRack), `Shared.Config.GlowUI`.

## Not done
- No second pair of eyes yet; give it a checker and FULL before the switch goes on.
- Not tried on a real phone or with touch.
- A locked row is cut at the bottom edge on a phone; it scrolls into view.
- On a new player the line under + and - can read "1 EXP" (old line, same on the CHANGE screen).

Pictures (not in the vault): side-session-notes `local_8a77ca2e...\side_plates_28dec\`.
