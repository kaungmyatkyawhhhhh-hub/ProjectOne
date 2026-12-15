---
tags: [gymarc, map, machines]
created: 2026-12-15
---
# GYM ARC: machines equalized per exercise (v4030)

Asked by the Replan session for the owner: every exercise in the main hall now has **2 stations**. Checked in Edit only, not Play-tested, not published.

The Replan session's counts included the separate Town gyms (MembersGym, VipGym), which keep 1 of each and were left alone. The real main-hall counts were already 2 for most starter lifts.

| Change | Exercises | Count |
|---|---|---|
| Cut | SquatRack (middle, x71), Treadmill (x70) | 3 -> 2 |
| Cut | ProSquatRack (x139) | 3 -> 2 |
| Cut | ProTreadmill (x102, x112) | 4 -> 2 |
| Added | BicepCurl, CableWoodchop, LateralRaise, ReverseFly, TricepPushdown (new row behind, z -67) | 1 -> 2 |
| Added | Shrugs, HipThrust, LegCurl, CalfRaise (new row in front, z -17; CalfRaise at x82 because the NPC Onyx stands at x52) | 1 -> 2 |
| Added | Dips, HangingLegRaise, ProPullUpBar, ProCrunchBench (new body-weight row, z -11) | 1 -> 2 |
| Added | ProInclineBench (bench row, x -41), ProOverheadPress (-25,-40), ProBarbellRow (-13,-39), filling the barbell grid | 1 -> 2 |

- **Unchanged:** the dumbbell spots (DBCurl 14 spots, ProDBCurl 8). They are a rack line, not machines.
- **Copies:** clones of the live models with all their attributes, marked `Eq15Added`.
- **Cuts:** moved to `ServerStorage.Backup_Equalize15Dec`, with their old parent in `Eq15From`.
- **Undo:** move the backups back and destroy the `Eq15Added` models.
- **Placement:** checked against every machine's bounds (3-stud clearance), the walkways and solid parts.
