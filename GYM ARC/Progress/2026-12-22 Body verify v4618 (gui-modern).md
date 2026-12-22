# Independent check of the v4618 bodies (gui-modern, 22 Dec 2026)

Bodies are body-limbs' v4618. Tested in the place at v4624; saved v4625 (only change: the Doctor's `NpcStage` check added to the place copy). Two Plays, temp data, not published. Pictures: `GYM ARC/Progress/2026-12-22 body verify/`.

| Check | Result | Evidence |
|---|---|---|
| Doctor bodies / clothes / npcstage, old save | PASS | Steady at 144 PASS, 0 FAIL (run 1: Benny NPCSTAGE, a hidden body still loading) |
| Same, spurt 25 | PASS | 124 PASS then 146 PASS, 0 FAIL |
| Same, fresh player | PASS once steady | Runs 2-3: 133 PASS, 0 FAIL. Run 1: 2 FAILs on MoneyCoach, both REAL (next rows) |
| Old save (TestExisting, 4 spurts, all muscles grown, save version 0 -> 3) | PASS | Migrated to 6 spurts, 5'4.3"; head, clothes, shorts and fists right |
| First seconds: missing heads | PASS | Frame watcher, 14 bodies, both Plays: none |
| First seconds: naked NPCs | PASS | None. My own body has bare thighs only behind the loading screen (ends 10.7 s, screen lifts 13.8 s; old save 14.4 / 15.5 s) |
| **First seconds: trainer, fresh** | **FAIL** | MoneyCoach is the thin plain body (yellow top, black trousers) for about 9.5 s after PLAY (26.6-36.2 s), then turns into the GS17 body in tank + shorts in front of the player |
| **First seconds: trainer, old save** | **FAIL** | MoneyCoach had no legs in the shot about 4 s after PLAY. Legs there later. Seen once; probably meshes still downloading, not proven |
| Hands: bench | PASS | Largest gap, fist centre to bar: stage 0 0.03, GS6 0.09, GS25 0.16 studs |
| Hands: deadlift | PASS | GS6 0.00, GS25 0.17 |
| Hands: biceps curl | PASS | GS6 0.08, GS25 0.16 |
| **Hands: leg press** | **FAIL** | Fists 1.43 (GS6) and 2.07 (GS25) studs from the Grip, hanging outside the frame beside the plates |

- Leg press cause: `MachineClient` POSE_ANIMS.LegPress uses fixed `frontArms` angles and never aims at the handles, though its comment says the hands hold them. The pose is not from v4618, so this may be older than the new bodies.
- The small stage was GS6 for deadlift, curl and leg press. Stage 0 was tested on the bench only.
- Not tested: phone, FPS, publish.
- Doctor gap: the body rows pass on a body whose mesh is not drawn yet. They read size and transparency, not whether the mesh has loaded.
