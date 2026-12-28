---
tags: [gymarc, patch, gui]
created: 2026-12-28
---
# Plates at the side of the lifting screen (ON, v5349)

Owner, 28 Dec, with a deadlift picture: "remove the change button and make it like powerlifters with the weights on the sides because people are lazy to click on change button and they want to directly add / remove plates."

**Switch:** `GlowUI.Switch.IconSide = true` (owner saw the pictures: "Yes, switch it on"). Set false to get the CHANGE screen back.

## After the yes (v5345)
Count in its own corner, REMOVE word smaller, the small extra barbell hidden, whole buttons only, "LIFT MORE!" instead of "1 EXP".

## Separate checker, 29 Dec (repaired in v5349)
- With Auto Rep on, taps never went on: reps ran back to back. Now no new rep starts while a plate waits (`PlateSide.Waiting`, MachineClient beginRep).
- The first-minute guide said "Tap Change Weight": it now points at the plate ("Add plate").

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
- Real phone and touch.
- FULL not run after the two repairs (SHORT 16 of 16).
- Supplements window wider than 568x320; quest card covers the bottom of the big number on 844x390.
- HallOfFameClient:240 errors if that window is opened by the test hook (no in-game way found).
- TricepPushdown camera hides most of your body behind the stack (not known if new).

Pictures (not in the vault): side-session-notes `local_8a77ca2e...\side_plates_28dec\`.

## Round 2, 29 Dec: after Power Lifters' layout (v5366, switched OFF)
Owner on the live column: "This is not like powerlifters". Then: "make our stamina bar like theirs with the cash like theirs too ... dont forget the auto train button."

- `GlowUI.Switch.IconSidePanel` (`Shared.UI.PlatePanel`): panel lower right, six plates and a seventh peeking, Remove Weight above, reps and total left of it, AUTO above them, STOP small in the corner.
- `GlowUI.Switch.IconStatCard` (`Shared.UI.StatCard`): stamina pill, coins and + bottom left; + opens the Store's Coins tab; replaces the round face and the coin pill. On a phone it steps right of the left buttons while walking, and above TRAIN on small phones.
- Both on: set true. Studio look: `workspace.TestIconSidePanel` / `TestIconStatCard`.
- Checked: short test 16 of 16 switched off; layout block passes switched on. Not checked: real phone and touch, FULL.
- Lesson: match a rival by measuring their screen (share of width and height, button shape, text size), not by describing it.
- v5368, Device Simulator (Galaxy A06), 3 faults the hand-sized window never showed, fixed: card on the walking stick, STOP touching Remove Weight (now top left on phones), timing bar under the reps (column raised on phones).
- Lesson: take phone pictures with `StudioDeviceSimulatorService:SetDeviceAsync` (Client), not `TestPhoneSize`. The MCP mouse tool's clicks don't land while the simulator is on: click on the normal view.

## Round 3, 29 Dec: lined up, switched ON (v5376)
Owner on the a06 picture: "Whys our one here looks like the positions are random"; to the drawing: "Yes, like that"; "also u forgot remove button in the phone version".
- One margin and one gap for every piece (`StatCard.Margin`, `LiftSoul` `ui.box`): STOP and card on one left line, card, bar, AUTO and panel on one bottom line, STOP top = top of Remove Weight.
- Remove Weight always there, grey on an empty bar. Flame hidden at 0 %. A locked treadmill speed says RUN MORE!.
- Walking on a phone the card sits between the left buttons and the walking stick (bottom middle it hid the word TRAIN).
- Lesson: place a screen's pieces from one margin and gap; never one hand number per piece.
- Small, left: Shop opened by the card's + while lifting leaves the lifting controls drawn over it; a new coach card covers the lift screen.

