---
tags: [gymarc, progress, lighting]
---
# Low graphics look and new page text (30 Dec 2026)
**Owner:** "i tried lowest graphics and the game looks so bad" (PC, lowest graphics, live v5455).

## Cause
- On low graphics `LowGraphicsLights` turns lamps over the hall down to 10 %, because the OLD hall had light painted on its floor. The new brick gym (30 Dec, `Gym.WarmRoom`) has none.
- The lighter floor of 29 Dec was for phones only (`LowEnd.IsMobile`). A PC at graphics 1-3 kept the dark floor: black.
- Low graphics also got +0.40 brightness: skin and white shirts burnt flat.

## Fix (low graphics only, high graphics unchanged)
| What | Before | Now |
|---|---|---|
| `MobilePerfClient.brightFloor` | phones only | every low-graphics player |
| `GymMoodClient` LOOK_15DEC phoneExposure | 0.40 | 0.13 |
| phoneAmbient | 180,182,188 | 160,161,166 |
| Ceiling, ArmCeiling (`PhoneMidtone`) | #241a14 | #4A3B31 |
| Dark mats in the arm room (`PhoneMidtone`) | near black | #45484D |

Way back: undo the table. Same values on phones, so phones get less burnt skin too.

## Lesson
A new room must be looked at on graphics 1 on a PC AND as a phone before it is called done: they were two different looks.

## Game page text
Owner: "Yes, use it". Live since 30 Dec, about 23:15 PC time; the public page was read back. Old text promised a 7-foot giant, Winter Yard, new gyms, Hall of Fame.

## Later: v5465 saved, NOT published (31 Dec, 00:30)
- In it: skip button, low-graphics look, PC windows smaller (IconMenus `M.Big` 1.4 -> 1.08, Items 87% -> 57% of the width), 8 walking buttons in 2 columns x 4 rows (SHOP, MUSCLES, ITEMS, TRAINERS, GENES, POSES, QUESTS, MORE), Members and VIP rooms dressed (`WarmRoom.MembersLook`, `WarmRoom.VipLook`; old looks in attribute `Was30Dec`).
- Seen: 8 buttons on PC, Items and Genes windows on PC, both rooms on high graphics and as a phone on graphics 1, 15 of 15 windows open and close.
- NOT seen: 2 x 4 on a phone (the PC froze during that check), arm room mats on graphics 1.
- Open check: `phonefloor` FAIL (54 hall lamps at just over 0.08 on phones). FULL before the publish still to do.
- Never publish v5458 to v5464 (test switches on). Way back: v5455 (live).
- PC froze twice (30 Dec 23:48, 31 Dec 00:25): Windows logged RobloxStudioBeta at 48 to 50 GB during test Plays (43 GB on 29 Dec). Cause inside the game or Studio not known yet. Rule: before each Play read Studio's memory; over 12 GB = restart Studio first; one short check per Play; stop at 20 GB.
