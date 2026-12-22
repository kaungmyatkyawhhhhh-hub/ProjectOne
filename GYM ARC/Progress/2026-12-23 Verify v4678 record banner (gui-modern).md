---
tags: [gymarc, progress]
---
# Verify v4678, the record banner (gui-modern, 23 Dec 2026)

**PASS**, temporary data, place unchanged. Lifting's note: [[2026-12-23 Record banner waits its turn (v4678)]]. Records and story lines were sent from the server, not lifted.

| Case | Result |
|---|---|
| Record while a story line is up | Plates at 0.00 s, banner 3.5 s later, never both. Doctor `record`: 8 PASS, 0 script errors |
| Story line sent while the banner is up | Waits; shows as the banner leaves |
| The top never frees | No banner after 10 s; the next record, 17.5 s after the first, gets one |
| Growth Spurt ready | Plates light, no banner (as designed) |
| "You can afford" card already up | Gone 0.05 s after the banner appears, back when it leaves |
| Phone layout (844x390 test size) | Banner, lamps and story line fit; nothing overlaps. Lamps forced with `TestRecordBand` |

**Small things left (lifting)**
1. Two records while a line is up: the banner shows the first one (750 LB), not the newer, heavier one (760 LB).
2. From reading the code, not tested: a record made while a spurt is ready still starts the 20 s wait, so one just after the spurt gets no banner. The timed-out case already cancels it.
3. The Doctor `record` check can mislead. It passes when no story line was up (my first run: a trainer card hid it). It can also fail falsely when it starts under 20 s after a banner.

**Seen on the way, not lifting's**
- After an admin jump in muscle, the torso was invisible for over 6 s while its new mesh loaded, then came back. Worth a look by bodies: can it happen on a normal stage change?
- The first click on CLOSE in the trainer card did not close it, and a rep was counted around then. The second click worked, and it closed first time in the next run. Not proven.
