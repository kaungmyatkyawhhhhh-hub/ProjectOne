---
tags: [gymarc, progress, vfx]
---
# Record banner waits its turn (v4678, saved, not published)
**Fixed**
- A record made while a card or story line holds the top of the screen: the plates, sound and camera punch play at once, and the banner follows when the top is free (up to 10 s). If it never gets free, the 20 s wait is cancelled, so the next record can show.
- A story line now waits for the record banner to leave (about 3 s).
- Also found on the banner: the "You can afford" card and the "REP n" line. Both hide while a banner, card or story line is up.

**Checked in Play, temporary data**
- Before the fix: the 715 LB record during a story line showed nothing; the second story line sat on the banner for 125 frames.
- After: plates at 0 s, banner 1.8 s later when the line ended, no overlaps, 0 errors. An earned 255 LB record shows a clean banner with its lamps.

**Test help used**
- The 715 LB record and the story lines were sent from the server, not played.
- The lamps were forced with `TestRecordBand = 4` (Studio only); 255 LB does not earn them.

**Not checked**
- Phone size, a record while a growth spurt is ready, a banner that never gets its turn, the "You can afford" card arriving at the same moment as a banner.

Code: `MachineClient`, `StoryClient`, `PumpShopClient`, `RepFeel`, `LiftIron`, `LiftMoment`, Doctor `record`. Undo: place version 4674.
