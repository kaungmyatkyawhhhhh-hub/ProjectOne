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

## Part 2 (after "keep building")
### Arm wrestling, Power Lifters style (v3820)
- **Ladder:** `Config.ArmLadder`, 30 rungs; every 5th is a boss (Benny 5 ... Onyx 30), 24 small opponents with our own names (Twig, Snack Break, Gym Tourist, Mirror Guy, ...). Small rungs open in order; a boss only needs his Growth Spurt (the story is never blocked). Progress = `data.stats.armLadder`. Power climbs 0.9 -> 23.9 (boss powers from `Story.BullyPower`).
- **At the tables:** sitting alone shows the ladder: "ARM WRESTLE LADDER ★7/30 · YOU 32 vs 28 GYM TOURIST", one card for the next rung (★, % WIN in green/gold/red, coins, FIRST WIN) and one for the last small rung (replay). A boss rung opens his card (he waits at the stage). "Or wait here: a player who sits across = VS PLAYER" (the existing two-player match).
- **Match (every match: ladder, bosses, PvP, tutorial):** 15 s; tap for power; TIMING CIRCLES every 1.1-1.6 s with a closing ring (PC SPACE, phone tap the circle; PERFECT = 4 taps of push, GOOD = 2, MISS); PIN ZONE = the last 30% of the bar on your side (gold line on the bar, "PIN ZONE · FINISH THEM!"): taps x0.5, PERFECT x1.5. Status line "TIMING 80% · PIN TO WIN". The server checks every circle (real, once, not late).
- **Arm power** now includes the boss multiplier (`Story.Multiplier`).
- **Rewards:** first win of a rung = coins x5 and arm XP x3; repeats = the usual coins. Result card chips: coins, "★7 FIRST WIN!", "TIMING 85%"; a ladder loss says "SO CLOSE! Train your arms, hit the circles, and come back."
### Stage, walk, meet, PR bell (v3823)
- **Raised stage:** `Workspace.Gym.ArmWrestleStage`, Blender low-poly dais (60 tris, Open Cloud model 100222507739964, `Art/ArmWrestleStage/`): 16.2 x 0.6 x 23.2, charcoal concrete, 45-degree walkable edges, a brass trim ring. It holds Benny's (boss) table and the practice table (moved from 18,-31 to -2,-38.5). Everything raised 0.6: `Story.Stage` (-6.9, 0.75, -28), every StoryTables table, `Social.ArmWrestle.TableSpot`.
- **Walk to the stage:** ARM WRESTLE on a boss card walks you to your side of his table (up to 5 s), then the match starts.
- **Meet + PR bell:** PowerliftingService runs in the main gym when the Powerlifting Gym is stored (bounds = the whole main hall); before this fix the meet clock never started. A PR on any main-floor machine rings the PR bell, now on the main gym's west wall above the mirror (x -44, z -40). Judges' table stays stored (judge lights need it).

### Late-night premium look, replan 5d (v3825; hall-night box widened to the club wing in v3827)
- **Grade:** `Config.GymLighting.Look` = warm 3000K (tint #FFF0E0, contrast 0.14, saturation -0.03), not darker overall (owner 13 Nov: dark = sleepy). GymMoodClient's indoor fill is warm (152,141,128).
- **Night windows:** DayNightClient eases the sky to 21:30 while the camera is in the main hall or the club wing, so the big windows show the city after dark; outside, the shared sky as before. The hall window SurfaceLights are a cool night blue.
- **Palette (Workspace.Gym + ProGym, machines untouched):** white concrete walls -> charcoal #3A3C40, slabs/floors dark rubber and concrete, lifting platforms dark oak #6B4A32, floor outlines and zone lines brass #8A6A3E, red neon -> amber #FFB257, red accents -> brass, red carpet -> walnut runner, white neon -> warm #FFE2C0. Plants, green 10 lb plates and product colours kept. Every recoloured part has a `Was14Dec` attribute with its old colour|material (undo).
- **Lights:** cool spots/panels/fills -> warm 3000K (#FFC896 spots x1.25, softer fills x0.8).
- **Counter:** Coach Dex's shop restyled from a red-and-gold stall to a real counter: dark oak, matte black awning, brass trim, charcoal back; its garland stored.
- **Christmas, tasteful:** one tree inside the entrance (ProGym.Xmas.Tree, moved to -15, -10) + one run of string lights (ProGym.Xmas.Lights, the other run stored). Stored in `ServerStorage.Xmas_Interior14Dec`: the hall Makeover (1,107 parts), window dressing, Showroom trees + stage garland, Pro garlands + wreath, the shop garland. **`ServerScriptService.XmasInteriorEnd`** moves the rest of the interior Christmas (tree, lights, window/wreath dressing, club-room Christmas) to `ServerStorage.XmasEnded` from **27 Dec 2026 00:00 UTC**. The Winter Yard, landmark tree and free gift are the Christmas update's own content (Advent / pass) and go with the next update.
- **Chill music:** main hall `AreaMusic.Starter` = APM Sunset Chill (Bed Version), City Lights, Violet Clouds, Poolside + DistroKid Morning; Christmas list = LoFi Christmas Chill Beats, Jingle Bells (jazz piano), Winter Holidays. Pro = "Starter" (one hall, one list, no restart). Picked by name, not heard; new tracks have no `MusicGain` entry yet (play at 1).
- Not built: real Blender counters for the other desks (only Coach Dex restyled); a 10/10 reviewer pass on screenshots (owner rule: no Play screenshots by Claude).
### Members + VIP gyms
Built by the replan-owner-build session (v3826): see [[Progress/2026-12-14 Owner build - pace, one agency, club wing]]. My own wing build ran at the same time and was dropped (theirs is live); nothing of it is left in the place.
### VIP pass text (v3827)
"VIP gym in every world (x1.2 on your strength)" in the Store card perks (`StoreClient`), the pass text and perks list (`Config.Monetization`), and the VIP-open toast (`MembersClient`). The Members toast says "x1.10 on your strength, in every world". The Roblox pass page description itself is not changed (that's the owner's, on the Creator Dashboard).

## ALL BUILT (v3827): owner test list
1. Tutorial start to Benny (Beach steps skipped, CHEST = Flat Bench).
2. Roaming bosses: tags (NEXT BOSS / GS / BEATEN), card, ARM WRESTLE walks you onto the raised stage, then the match.
3. Ladder at the stage's practice table: % WIN cards, timing circles (SPACE / tap), pin zone, first win x5 coins, a player sitting across = VS PLAYER.
4. Meet every 10 min in the main hall; a PR rings the bell on the west wall.
5. The look: warm grade, night city in the windows, charcoal/oak/brass, amber accents, chill music; one tree + one light run; nothing red except the logo.
6. Members + VIP gyms through the west lobby: doors, guard, x1.10 / x1.20; the VIP card text.
7. 25 spurts + migration card; leaderboards without the statue; town holes.
Not Play-tested by Claude (owner rule). Not published.
