---
tags: [gymarc, ranks, progress]
---
# Alter leftovers fixed (v4232, 16 Dec)

These are the full detail audit's ranks items 5, 6 and 11, plus REMOVE 5. Alters are off (`Config.Alters.Enabled = false`). Saved as v4232, not published; checked in Edit.

- **Maxed players' goal (StatsClient):** at the last Growth Spurt the % is now the full physique, not a dead alter goal. The line under it reads:
  - "MAXED · NEXT: ENTER THE HALL OF FAME" when they can enter;
  - "MAXED · NEXT: ★N ON THE STAR TRACK" for legends;
  - "% = YOUR FULL PHYSIQUE" otherwise.
  - The alter text comes back on its own if alters are turned on again.
- **Hall of Fame has a live path.** `HallOfFame.Qualified(data)` = Alter 15 (as before), or, while alters are off, the last Growth Spurt (25).
  - CanEnter and Training use it, so the next-goal card, the Hall screen and the auto invite follow on their own.
  - LEGEND entry resets nothing: the entry star, then endless training stars. So the Star Track, ★10 (Diamond Star aura) and the "Most stars" board can all be reached again.
  - The "Reach Alter 20/25" star sources are hidden while alters are off. Alter stars already earned still count.
  - Wording: "Reach the last Growth Spurt" (HallOfFameService, HallOfFameClient), "Spurt 25" (Star Track).
  - Edit check: a maxed save can enter; a save at Growth Spurt 10 can't; a ★3 legend lists 13 sources (plate tiers only).
- **Leaderboards:** the ALTERS board is now **LIFT TOTAL** ("Best lifts": the sum of your best lift on each machine, the TOTAL the bosses gate on). It uses a fresh store, LB2_LiftTotal, and shows as "12,345 lb".
  - Both panels changed: Town LeaderboardStand and ReplicatedStorage.IntroSet.
  - "Most stars" stays, because the Hall can be reached again.
- Backups: ServerStorage.AlterLeftovers_Before16Dec.
