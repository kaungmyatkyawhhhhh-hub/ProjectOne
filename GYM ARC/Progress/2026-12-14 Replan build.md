---
tags: [gymarc, progress]
---
# 14 Dec: replan build (Studio v3811-v3818, saved, NOT published, NOT Play-tested)
Plan: [[2026-12-14 Progression replan]]. Every changed script is backed up in `ServerStorage.Replan_Before14Dec` (boss models + old tables in its `BossModels` folder).

| Step | Version | What changed |
|---|---|---|
| 1 texts | v3811 | No "Pro Gym" in story / guide / title texts; the Pro front sign says GYM ARC |
| 2 spurts | v3812 | 25 Growth Spurts, 4'0 -> 7'0 (84"); look curve by GS so body stage = GS; Unlocks lose Beach / Pro / Powerlifting / Body Alters |
| 3 bosses | v3814 | 6 bosses on GS 1/5/10/15/20/25 with one strength multiplier x1.10/1.50/1.90/2.30/2.70/3.00 (`Story.Multiplier`, `Machines.LadderGains`); no machine swapping; Vince/Flint/Ruby cut |
| 4 alters | v3815 | Alters off; alter rewards (skins, DNA, titles, auras) come with spurts (`PlayerData.SyncAlters`); old saves with alters moved to spurts once (`replanV`) + "SpurtsMigrated" card; BodyRank toasts |
| statue | v3816 | Owner: "remove strongest lifter statue": StatuePedestal + PedestalTrim in `ServerStorage.Removed_14Dec`; ShowOffService skips the statue (boards unchanged) |
| 5/5c stage + roaming | v3817 | See below |
| 7 FutureWorlds | v3818 | See below |

## 5/5c: one arm-wrestle stage + 6 roaming bosses (v3817)
- **Roaming:** Benny, Coral, Magnus train in the Starter half, Dante, Hank, Onyx in the Pro half, as GymGoerService regulars (attribute `BossRoam=<id>`, `Bully` removed): real sets on free machines, 65% of the time their signature lift, heavy weights, plus water / chat / rest like the regulars. Vince / Flint / Ruby models are in `ServerStorage.FutureWorlds.CutBosses`.
- **One stage:** `Story.Stage` = Benny's old table by the spawn (-6.9, 0.15, -28); every `Story.Spots` boss entry points there; every `StoryTables.BullyTable_*` sits on that table's pivot.
- **Server:** StoryService stashes a COPY of each boss as the clients' template (the boss keeps roaming); card + wrestle range counts the stage OR the roaming boss (wrestle range 40); opening his card holds the roaming boss facing you for 10 s (`GymGoerService.Hold`).
- **Client (StoryClient):** your next boss (need met) waits at the stage; the roaming copy is hidden only on your screen so he is never there twice. Others roam. Matches put the boss at the stage, then he goes back to roaming. Roaming bosses carry an "Arm Wrestle" prompt (unbeaten only) and a tag: name, title, and a chip: NEXT BOSS (gold, plus a gold outline glow), NEXT · GS10, GS10, or BEATEN. The empty stage keeps a table.
- **Not built yet:** the Power Lifters-style match (tap + timing circles + pin zone, 30-rung ladder: Decisions 14 Dec), the walk to the stage (a camera cut instead), a raised stage platform (Blender), the meet platform + PR bell move (they were in the Powerlifting Gym and are now stored with it), new Members / VIP gyms (old rooms stay).

## 7: FutureWorlds (v3818)
- **Moved to `ServerStorage.FutureWorlds`** (each has a `StoredFrom` attribute): PowerliftingGym (with the Strongman Yard, meet judges, PR bell), Town.GemMineGym, Town.GoldenEraGym, Town.BeachGym, Town.Beach, the Starter<->Powerlifting corridor (MainHallLink), 9 NPCs of those gyms, the Powerlifting NPC spots, 3 Beach street arrows (`TownSigns`).
- The main gym's west doorway is closed with a copy of its own wall (`Shell.WestWallPlug`) and a mirror like the others on that wall. Bus stop sign: "Bus · Arc Ave".
- **Code:** GoldenEra / Strongman `Unlocked` = false; Gem plates still come with Onyx; GymUnlock Beach / Powerlifting = 99; Progression has no Yard / Golden Era stops; Guides retire Yard / Golden Era; NEXT GOAL no longer says "NEW GYM OPEN"; the intro flyover shows GYM ARC + Hall of Fame only; Coral's title text has no beach.
- **Tutorial:** the Beach steps (GoBeach, MeetCoral) finish by themselves (step numbers kept); Benny's line says "STRENGTH x1.10!"; the CHEST step goes to the main gym's benches.
- Checked: every script compiles, no script waits forever on a moved place (PowerliftingService waits 10 s and then skips).

## Owner should test in Play
1. New player: tutorial from the bench through Benny (at the stage by the spawn) to Growth Spurt 2, never sent to the Beach.
2. Bosses roam and lift; the next one glows with NEXT BOSS; ARM WRESTLE on a roaming boss -> card -> match at the stage; after the win the tag says BEATEN and the card shows the multiplier.
3. Old save with alters: the one-time "SpurtsMigrated" card, right height, skins kept.
4. 25 spurts: heights to 7'0, body stage = GS.
5. West wall where the Powerlifting corridor was: closed, no gap; town where the Beach, Golden Era and Gem Mine stood: no holes or floating bits.
6. Leaderboards still update without the statue.
