# 28 Dec: full-size top bar + muscle-view boxes off the name (saved v5323, both switched off)
Way back: v5319.

| What | Switch (Shared/Config/GlowUI) | Studio test | Files |
|---|---|---|---|
| Size 25, walking: top bar shows face, MAX 6'6", gold bar, next rank + LB missing; tap = RANKS | IconMaxBar = false | workspace.TestIconMaxBar | StarterPlayerScripts/ProgressClient (maxBar, tap), Shared/UI/IconMenus/Calm (rankWords, draw) |
| Muscle view: Strength and Stamina step off the rank / name tag (above, beside or under it) | IconFont = false | workspace.TestIconFont | StarterPlayerScripts/StatsLabelsClient (tagBox) |

Notes:
- The live walking HUD is the OLD ProgressClient + IconMenus/Calm (GlowUI "Hud" is off). ProgressClient.Round2 and GlowHud are not what players see.
- Check: at Growth Spurt 25 with the switch off the strip is hidden (fails); on: GODSLAYER 9,500 LB at 16,000; THE UNKILLABLE fits; last rank = full bar, TOP RANK. At 24 the GROW bar is unchanged.
- Secret ranks: LiftRanks.Revealed always shows the NEXT rank, so the bar never says SECRET.
- On a machine the bar is not shown (as today).
- Boxes: 72 camera views (6 heights, 4 distances, 3 sides), 0 overlaps with the tag or among the boxes; the old place for the row would have hit the tag in 71.
- SHORT switches off: 16 pass, 0 fail. TestFlags PASS.
