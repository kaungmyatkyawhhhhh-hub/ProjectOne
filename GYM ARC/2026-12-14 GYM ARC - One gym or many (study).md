---
tags: [gymarc, map, design, study, retention]
created: 2026-12-14
---
# One gym or many? (14 Dec 2026)

**Owner asked:** "is having too many gyms ruining our game? look at other games, they have one gym only and all of them train together"

## Short answer
The number of gyms isn't the problem. **The problem is how many gyms we have for how few players.** The big gym games have *many* gyms, not one. But they have thousands of players, so every gym is busy. We have about 4-11 players online, spread over about 9 training places, and the game pulls every player away to their newest gym. So most players train alone, and new players almost never see a big player. In a gym game, seeing big players is the main reason to keep going.

## What the other games do
| Game | Players (when we looked) | Gyms | How you move on | Source |
|---|---|---|---|---|
| Muscle Legends | 3.1K (30 Nov) | **7 gyms**, plus "Gym Mastery" per gym (+50% for mastering all 7) | open world with a central plaza, statue and boards; PvP everywhere | our play, [[2026-11-30 GYM ARC - Rivals study (Silver's Gym, Gym Star, Muscle Legends)]] |
| Gym Star Simulator | 5.3K (30 Nov) | **several gyms/worlds** (Modern Gym 630k, Space Gym 2B, World 4 = 1.2T cash, World 6 via teleporter) | bought with cash at a teleport area | our play + [Sportskeeda beginner's guide](https://www.sportskeeda.com/roblox-news/gym-star-simulator-a-beginner-s-guide), [Update 8](https://www.sportskeeda.com/roblox-news/gym-star-simulator-update-8-world-6-halloween-pets), [Update 1](https://www.sportskeeda.com/roblox-news/gym-star-simulator-update-1-new-world-4-aura-system-more) |
| Gym League | 408 (30 Nov; was much bigger in 2024) | **5+ gyms** (Beach, Underground, The GYM, Golden, Cyber, later Pirate / Hidden / Prison / Divine) | each gym needs a Body Alter | [Gameleap](https://gameleap.com/articles/gym-league-how-to-unlock-new-gyms), [Sportskeeda](https://www.sportskeeda.com/roblox-news/how-unlock-underground-gym-gym-league), [Pro Game Guides](https://progameguides.com/roblox/how-to-unlock-all-gyms-in-gym-league/) |
| Silver's Gym | 93 (30 Nov) | **one gym**; the only other place is the event field you get teleported to every 15 min | ranks by lb total, all in the same room | our play |

So "they have one gym only" is true of Silver's Gym (small), not of the hits. The hits pair many gyms with:
1. **Thousands of players**, so every room is full.
2. **One shared hub** where everyone passes through: Muscle Legends' plaza with its statue and boards, Gym Star's main aisle and competition stage, Silver's single room.
3. **Big players visible from far away:** overhead rank logos, 3-4x bodies, auras.
4. **Timed events that pull the whole server together:** Silver's every 15 min, Muscle Legends' brawl about every 5 min.

## GYM ARC today
- **Players:** about 4-11 CCU ([[2026-12-10 Boredom + 1k CCU study]]). Server max 20, so almost everyone online is in one server.
- **Training places: 9** (Starter, Beach, Pro, Powerlifting, Strongman Yard, Members (pass), VIP (pass), Golden Era, Gem Mine). The Hall of Fame and town add more places to be.
- **Every new gym is an upgrade.** Beach at Growth Spurt 1 (~2 min), Pro at GS3, Powerlifting at GS5, Strongman Yard at Alter 2, Golden Era at Alter 8, Gem Mine at Alter 15 ([[2026-11-30 GYM ARC - Late game map from code]]). Players move to the best gym they own, so the strong ones leave the Starter Gym within minutes.
- **Result:** with ~8 players over 9 rooms, the average room holds **under 1 player**. A new player in the Starter Gym usually sees NPCs, not a big real player. The 24 Nov note already called this out: "At 2 CCU almost every player joins an empty server. In a gym sim that's a bounce reason by itself."
- **What already helps:** Starter, Pro and Powerlifting are one building with glass walls between them, and Members/VIP sit on the same street front. The far-off ones are Beach, Strongman Yard, Golden Era and Gem Mine.

## Recommendation: one main gym, the rest as rooms off it (hybrid)
Keep progression and the themed spaces, but make **everyone train on one floor** until CCU is in the hundreds.
1. **One main hall = Starter + Pro + Powerlifting as one open floor.** The glass walls between them come out or become open arches; the spawn is in the middle. This is where every player trains by default.
2. **Machines scale with the player, not the room.** A machine gives you your own tier's plates and EXP wherever it stands, so a strong player has no reason to leave the main floor. Unlocks stay: alters unlock *machine tiers, plates and skins*, not a far-away building.
3. **Themed gyms become rooms that open off the main floor, with glass fronts:**
   - Golden Era and Gem Mine become a "Golden Era wing" and a "Gem Mine pit" next to the main hall, so they're seen from it.
   - Members and VIP stay as glass-front premium rooms on the same floor. They were already the best-converting look: you see what paying gets you.
   - Beach and Strongman Yard become event spaces (outdoor meet, Showdown) rather than daily training spots.
4. **Pull the server together:** the Powerlifting meet (every 10 min) and the Hall of Fame ceremony run on the main floor. Big-player boards and the all-server records hang in the main hall.
5. **Grow back out later:** once CCU is steadily above ~150 (several full servers), separate gyms become a strength again, as in Muscle Legends and Gym Star. Bring them back as "worlds" then.

### What must not break
- **Paid passes (Members, VIP):** keep their rooms, perks and machines. Only their position changes (on the main floor, glass front).
- **Saves:** the "gym unlocked" flags stay; they now unlock the room or machine tier instead of a teleport.
- **Quests, tutorial, guide arrows, NPC bully fights and GymMood/lighting boxes** reference gym names and positions. Each needs a pass.
- **Christmas decor and the ad push:** don't move buildings in the last days before the Christmas ad spend. Do this as the first update after it, or do step 2 (machines scale with the player) first: it is code-only, cheap, and already keeps players together.

### Order (smallest first)
1. **(S, code)** Machines scale to the player's tier anywhere, so there's no reason to leave the main floor. The Starter/Pro/Powerlifting floor becomes the default. Teleport buttons to far gyms are kept but not pushed.
2. **(S)** Spawn and the meet in the middle of the main building. Boards and records in the main hall.
3. **(M, map)** Open the walls between Starter, Pro and Powerlifting into one hall.
4. **(L, map)** Rebuild Golden Era and Gem Mine as wings off the hall; Beach and the Yard become event spaces.
5. Measure: % of play-minutes in the main hall, D1, minutes per player, like ratio. Compare with the week before.

Not measured: real per-gym play-minutes (we have no zone analytics). Adding a "minutes per gym" event is worth doing in step 1 so the effect can be read.

## Step 1 done (v3790, 14 Dec): the main floor scales to the player
Owner: "Yes, start step 1".
- **What changed:** every machine in the Starter, Pro and Powerlifting gyms (not the Members/VIP/Golden Era/Gem Mine club machines, dumbbell spots or strongman stations) becomes **your best open copy of that same lift** while you're on it. Same pose, most weights: Starter → Pro → Powerlifting. It pays **your best open gym's boost** (`Members.BestGymGains`: Pro x1.25, Powerlifting x1.5, Golden Era / Gem Mine higher). So a strong player gets the same on a Starter bench as in their best gym. The machine goes back to its own id when free.
- **Kept:** gym locks (a Pro machine still needs Growth Spurt 3); Members x1.1 and VIP x1.2 on top of the best boost (pass value unchanged); the Gem Mine's 7 heavier gem weights (still only there); quests and saves (per machine id, as before).
- **Checked (Edit):** the pick for every main-floor lift at gym levels 0/3/5, e.g. a GS5 player on a Starter FlatBench → PLBench, SquatRack → PLSquat (never a Monolift or Block Pull: same pose only). Compiles. **Not Play-tested.**
- **Banner:** entering the Starter/Pro/Powerlifting gym now shows your best boost (GymBannerClient).
- **Analytics:** custom event `GymMinute` (value 1, field 1 = gym) once a minute for every player on a machine. Read it in Creator Dashboard > Analytics > Custom events, split by Custom Field 1, to see where training minutes go before/after.
- **Code:** `ServerScriptService.Server.MachineService` (`mainFloor`, `bestMainVersion`, the swap in `enter`, the reset on exit, the gains line, the GymMinute loop), `StarterPlayerScripts.GymBannerClient`. Backups: `ServerStorage.Backup_OneGym14Dec`.
- **Test:** with a high save, sit on a Starter Gym bench: the card should show your Powerlifting weights and the same EXP per rep as in the Powerlifting Gym. Get up, then a new player sits there: the starter weights. A pre-GS3 player on a Pro machine still gets "locked".

## Step 2 done (v3791, 14 Dec): the meet is the whole main gym's
Owner: "do step 2 too".
- **Spawn:** already on the Starter floor, in the middle of the main building (`Workspace.SpawnLocation` 6,0,-26). Kept.
- **Boards:** the leaderboard walls are already in the main building (Starter and Pro front walls), plus the town stand. Kept.
- **Meet (the change):** the Powerlifting meet, every 10 min for 60 s, used to be told only to players inside the Powerlifting Gym and paid +20% only on its competition platform. Now:
  - its countdown, start and end go to **everyone in the server** ("A MEET starts in 15 s: train in the main gym for +20% EXP!", "THE MEET IS ON · Every machine in the main gym: +20% EXP");
  - **every Starter / Pro / Powerlifting machine pays +20%** while it runs (the platform still does too).
  - So every 10 minutes the whole server has a reason to be on the main floor together.
- **Kept in the Powerlifting room:** the PR bell, the judge lights and countdown, and the record board.
- **Code:** `ServerScriptService.Server.PowerliftingService` (`tellAll`, `ExpBonus` main-floor line), `StarterPlayerScripts.PowerliftingClient` (texts). Backups in `ServerStorage.Backup_OneGym14Dec`. Compiles; **not Play-tested.**
- **Test:** in Studio Play set the Workspace attribute `TestMeet = true`. Anywhere on the map you should get the 15 s warning and then the toast. A rep on a Starter Gym machine during the minute should give +20% EXP.

## Step 3 done (v3792, 14 Dec): Starter, Pro and Powerlifting are one walkable hall
Owner: "do step 3 too", and mid-way: "remember people want breathable space".
- **Starter <-> Pro:** the 65-stud glass band in the shared wall is gone (glass, mullions, sills). The header above stays, so it reads as one big hall split by a beam. Pro's glass door is still there beside it.
- **Starter <-> Powerlifting:** 8-wide, 10-high doorways cut into both walls at z -43..-35. The alley between them gets a covered crossing (`Workspace.Gym.MainHallLink`): charcoal canopy, red neon edges, light, rubber walkway, and signs "POWERLIFTING GYM" / "STARTER GYM". The crossing is open at the sides, so the alley still leads to the Strongman Yard.
- **Breathable space:** the doorways and their approach are kept clear. The "CHALK UP" poster that hung where the wall was cut moved to z -24.7. 8 studs is as wide as the Starter doorway can go without moving the machines beside it.
- **Locks:** walking in is free now. ProGymService and PowerliftingService no longer teleport locked players out and no longer toast. The machines stay locked: sitting on one says "opens at Growth Spurt N" (MachineService GymLocked).
- **Lighting:** Starter (0.37) and Pro (0.39) already matched. The crossing gets its own GymMoodClient box with the Starter look, so it doesn't flash the town haze. Powerlifting keeps its own mood (0.1).
- **Undo:** removed parts are in `ServerStorage.Backup_OneGym14Dec.RemovedParts` (OrigPath attribute). Script backups: `ProGymService_Step3`, `PowerliftingService_Step3`, `GymMoodClient_Step3`. The moved poster has an OrigPivot attribute.
- Compiles. **Not Play-tested.** Graphics level 1 not checked (Edit captures only).
- **Test:** on a new player (Growth Spurt 0), walk from Starter into Pro through the open band and through the crossing into Powerlifting: you should stay inside with no teleport. Sit on a Pro machine: "opens at Growth Spurt 3".

## Step 3 fix (v3794, 14 Dec): the doorway became a 28-wide hall link
Owner: "the doors arent breathable space and i dont think they even fit".
- The 8-wide doorways are gone (walls restored from backup and cut again). Both walls now have one opening at z -54..-26, 28 wide and 12 high.
- `Gym.MainHallLink` is now an indoor link: the Starter tile floor and cast-concrete ceiling, 3 light strips, red neon edges, and glass sides on the alley, each with a 10-wide doorway so the alley still reaches the Strongman Yard. Signs sit on the lintels.
- Moved out of the opening: the Starter OverheadPress and SquatRack went to the free back-left corner (OrigPivot attribute on each). The Powerlifting middle column at z -40 was removed (backup in RemovedParts). The PL wreath, the in-room WallPaint and the alley Mural were moved or resized (Orig* attributes).
- The GymMoodClient link box now covers z -54..-26.
- Version: the place jumped 3792 -> 3794 (3793 was another save).

## Owner, 14 Dec: "why connect all gyms?" -> ONE big gym (next)
Owner: "why do we need to connect all gyms? all machines are same too, in silvers gym its just one big gym and our one looks like 5 small gyms combined together".
- Count today: **234 machines in 9 gyms** (Starter 30, Pro 39, Powerlifting 46, Gem Mine 28, Beach 27, VIP 16, Golden Era 15, Members 8, North Deck 5). The same machines repeat everywhere: DBCurl x38, Deadlift x13, SquatRack x11, FlatBench x9.
- Since step 1 (v3790) every main-floor machine already gives the player their best gym's weights and boost, so the Pro / Powerlifting copies of a machine add nothing new.
- Recommended next: rebuild Starter + Pro (one shell, x -44..154, about 200 x 87) as ONE big gym like Silver's Gym:
  - remove the header beam and the Pro door/sign;
  - one clean layout zoned by muscle (chest, back, legs, arms, cardio, platforms), with each machine type 2-4 times by how popular it is;
  - wide aisles;
  - Powerlifting keeps only what is unique (strongman events, meet platform, bell).
  - After that: retire gyms whose only difference is a multiplier, moving that multiplier into progression.

## ONE BIG GYM built (v3796, 14 Dec)
Owner: "Yes, build it". The Starter and Pro halls are now one gym, "GYM ARC": about 200 x 87 studs, x -44..154.
- **Divider gone:** `ProGym.GlassWall` (header, piers, glass door, lock sign) and the "GYM ARC PRO" sign moved to `ServerStorage.Backup_OneGym14Dec.OneBigGym`. A steel `ProGym.JoinBeam` covers the step where the two ceilings meet (26 vs 28.5). The street sign "PRO GYM" now reads "GYM ARC" (OrigText attribute).
- **One floor:** the Pro floors use the Starter tile (GA_GymFloorTile). Their 68 TileSeam lines are in the backup.
- **Zones, Silver's style (machines grouped by type):**
  - West = power: the Starter racks on the west wall, plus a new rack row at z -73 (3 Pro squat racks + Pro overhead press) and a platform row at z -52 (2 Pro deadlifts + Pro barbell row), next to the Starter platforms.
  - Middle = a pull-up row along the mirror (3) and crunch benches (3) at z -70; a bench row at z -55 (Pro flat x2, Pro incline, plus the Starter flat and incline); a leg row at z -33 (hack squat x4, leg press x4).
  - East = the 11 cable machines (unchanged).
  - Front = two cardio rows: the Pro treadmills at the window, then the Starter treadmills x3, bikes x2 and rower.
  - Centre aisle x 32..50 left clear.
- 25 machines moved (OrigPivot attribute on each). The Starter floor outlines were redrawn for the new spots (old set in the backup). The Pro floor mats and red lines were refitted to the new rows (OrigCF/OrigSize). Plate trees were moved.
- **Every machine opens from the start:** the 31 Pro machines have `Gym = Starter` (WasGym = Pro). The dumbbells are unchanged (already open).
  - MachineService `bestMainVersion` now picks only among versions the player has open, so a new player on a Pro copy gets the Starter ladder.
  - Growth Spurt 3 still gives the Pro weights and x1.25 (BestGymGains).
- **One name and one look:** GymBannerClient calls both halves "GYM ARC" and shows no banner when walking between them. GymMoodClient gives the Pro half the Starter look.
- **Still says "Pro Gym" (story, so a separate job):** the Story chapter 3 (Dante, "The Pro Gym is yours"), the Guides "PRO GYM is open! Tap GO TO PRO GYM", the GrowthSpurts reward list "PRO GYM", NextGoal, IntroCutscene, RetentionClient/ProGymClient lock texts. These should become a "PRO weights" level.
- Backups: `ServerStorage.Backup_OneGym14Dec` (`MachineService_BigGym`, `GymBannerClient_BigGym`, `GymMoodClient_BigGym`, the `OneBigGym` folder). Compiles. **Not Play-tested.** v3795 was another session's save.
- Shots: `Screenshots/map_style_2026-12-14/biggym_*.jpg`.
- **Test:** on a new player, sit on a Pro machine (e.g. a Pro squat rack in the west row): it should open, with Starter weights. Walk the hall end to end: no "PRO GYM" banner, no lighting jump.

## 15 Dec: "there is no wall" (v3887)
- Owner saw the hall open onto the winter yard with only the black beam on top. Cause: during a Studio Play test that another session left running, `ProGym.Shell.BackWall` (69.5x18 concrete, x 44.5..114, z -89.5) and `ProGym.Props.MirrorPanel` were sitting loose in ServerStorage, not in the map. No script moves them (grep), so it was a manual edit in that session's working copy.
- After Studio was reopened, both were back in place (BackWall at 79.25, 9, -89.5; mirror on it). A raycast sweep of every side of the hall at y 3..27 found no gaps except the CanQuery=false Lights58 headers (solid to the eye). Saved as v3887 so the closed wall is the latest version. Shot: `Screenshots/map_style_2026-12-14/wallcheck_pro_back_v3887.jpg`.
- **If it shows up again:** check `ServerStorage` for `BackWall` / `MirrorPanel` and move them back to `ProGym.Shell` / `ProGym.Props`. The live game only gets this after a publish.

## Next map pass (ChatGPT vs Silver's Gym, 15 Dec): not started
Source: [[2026-12-15 ChatGPT - why we look worse than Silver's Gym]] (sections 3, 4, 6). Do ONE full zone first (the west power zone is the best candidate: racks + platforms already grouped), get the owner's OK, then roll out.
- **Depth, not more machines:** concrete pillars, a dark brick accent wall, mirrors, thick ceiling beams, weight racks, raised platforms for the champion NPCs, clearer zone edges.
- **Palette:** walls #26282C, accent #393B40, ceiling #11151B, equipment #202226, floor #292929, metal #777D85, gold #C49A48 (fits the late-night premium spec; the gold is the one accent).
- **Equipment scale:** frames +30-50%, bench cushions +40%, bars +20%, advanced plates +50%, bases +20%; bevels, bolts, pins. New or rebuilt models go through the Blender skill (roblox-3d-model-from-sheet), never Part assemblies.
- **Ask for details:** the owner's ChatGPT chat that made the comparison: https://chatgpt.com/c/6b2050e8-35c0-83ec-a211-4aa589e05c39 (Claude in Chrome). Ask for a paintover of our own screenshot plus exact layout/sizes to build to. The bodies session uses the same chat: take turns, never type at the same time.
- Keep: the one-big-gym layout, the clear centre aisle (breathable space). Bigger frames need re-checked spacing between stations.
