# 18 Dec: admin panel brought up to date (v4415)

Owner: "update the admin panel". Last rebuild was 8 Dec (v3271).

## Audit (every old command run through the real remote on temporary data)
- Broken, fixed: **Strength / Current / Best / Muscle** took the old raw EXP; since 10 Dec the top bar shows "small" EXP, so typing 5M gave 4.3K. The panel now takes the number the top bar shows and answers with the top bar and best ever in the same units (and says muscles stop at the Growth Spurt cap).
- Broken, fixed: **Send to** had Gem Mine (no model in the map any more) and Coach Dex (no spot): removed. Added Trainer Agency, Ned, The Pit, Arm tables, Pump Shop.
- Kept as they work today: Info, Spurts, Alter, Genetics, Stars, Reset top, Coins, Canes, DNA, Rolls, Earned, Packs, Trainer, Limited, Plates (answers in LB), Boost, Item, Pass, Skin, Christmas, Advent, Cane x, Stock, Dragon, Launches, Bring, Go to, Announce, Restart, Flag, Kick, Ban, Unban, Log.
- The old "Tutorial reset" became Tutorial step (Restart / a step / Done).

## New commands (server-checked, logged; EVERYONE / destructive = red HOLD)
| Area | Command | What |
|---|---|---|
| Player | Add spurt | adds Growth Spurts |
| Player | Height | 5'0" to 6'6" chips (or type 5'10); sets the matching Growth Spurt, so the body stage follows |
| Player | Stamina | full or a number |
| Player | Unlock all | on/off: onboarding.adminUnlockAll; Guides.Met lets every lock and gate through (arm tables, coconut, Agency, auras, tabs) and the Pump Shop opens with all sections |
| Player | Tutorial (HOLD) | step 1..30 or done, applies on rejoin |
| Player | Fresh reset (HOLD) | live: Erase + StopSaving + kick, rejoin as new. Studio: refused (Studio data is temporary or real) |
| Stats | (moved) Strength, Muscle, Alter, Genetics, Current, Best ever, Stars | |
| Bosses | Beaten | the 6 story bosses (story.beaten) and the 5 parody legends (stats.armLegends), on/off |
| Bosses | Arm ladder | rungs beaten 0-50 (10 = one tier, its legend counts as beaten) |
| Bosses | To boss | story boss: in front of the NPC where he is now (they roam); legend: his corner in Gym.Facility.BossCorners |
| Items | Aura | give / take a non-pass aura |
| Events | Muscle of Day | forces the 2x group on this server (ReplicatedStorage MotdOverride, board updated), auto = daily pick |
| Events | Lighting | low / high / auto: previews the low-graphics light fallback for everyone on this server (ReplicatedStorage AdminGraphics, LowGraphicsLights) |

**NPC roaming** (World, v4426, red HOLD): sets ReplicatedStorage NpcRoamingOff (npc-pathfinding's switch: off = every gym-goer and boss finishes his move, then stands still; on = they restart within ~1 s). Checked: the remote sets and clears the attribute; npc-pathfinding measured 0 NPCs moving while off.

## Look
Already the LOADLINE kit (Kit.Modal: carbon plate, clipped corner, Montserrat, ember). Fixed: the command row ran off the right edge (16 Player commands) and the choice chips too. Now Player is split into Player + Stats (each area 10 or fewer), the command row wraps to two lines, and long chip lists (26 heights, 20 auras, 11 bosses) wrap and scroll down.

## Safety
Panel users list and owner-only rules unchanged (ban, unban, admin add/remove/list). No price, sale or offline-coin tool. New Studio-only switch `workspace.TestAdmin = true` makes the Studio test player an admin (IsStudio, never live); cleared before saving.

## Checked (Play, temporary data)
Every command run once through the AdminPanel remote; positions checked for every Send to / To boss. Shots: PC (Player, Bosses with Hank beaten, Height chips) and 844x390 phone (Height chips, Unlock all answer): all tabs visible, nothing cut.
Not checked: Fresh reset on a live server (by design only there); the lock UI refreshing live after Unlock all (the rule is shared; reopen a menu if a tile still shows a lock).

Scripts: AdminService, AdminPanelClient, Config.Guides, Config.MuscleOfTheDay, LowGraphicsLights, PumpShopService. Backups: ServerStorage.AdminPanel_Before18Dec.
