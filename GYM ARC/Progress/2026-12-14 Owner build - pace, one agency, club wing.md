# 14 Dec 2026: owner build: pace retune, one Trainer Agency, new Members + VIP gyms

Owner asked for: "build the Power Lifters-style arm wrestle and its 30-opponent ladder; the raised arm-wrestle stage; the new, bigger Members and VIP gyms; the late-night premium look; the pace check". Also: "combine all the trainer agency to the hall agency and they can select which agencies to choose", without the names Powerlifting gym, Golden Era gym or Starter gym.

Who built what:
- **The replan build session** built the arm wrestle + 30-rung ladder (v3820) and the raised stage, the walk to it, the meet and the PR bell (v3821). See [[Progress/2026-12-14 Replan build]].
- **The same session** is doing the late-night look (lighting grade, night sky, chill music, Christmas end on 27 Dec; "replan 5d" in the scripts).
- **This note covers the other three:**

| Part | Saved | Undo |
|---|---|---|
| Pace retune | v3822-v3824 | ServerStorage.PaceRetune_Before14Dec |
| One Trainer Agency | v3824 | ServerStorage.AgencyMerge_Before14Dec |
| Club wing (new Members + VIP gyms) | v3826 | ServerStorage.OldClubRooms_14Dec |

## 1. Pace check (GS7-25)
- **Problem:** the replan's +18-levels-a-spurt rule took GS1 to GS25 in about 20 minutes of lifting, while the target is about 28 hours.
- **How it was checked:** a sim on a fresh copy of the live configs, using the real gains formula plus the boss multipliers. Only the main-gym machines are open. It was calibrated to the GS1-6 target (sim 6.3 min = 27 min of normal play, so factor x4.29).
- **Fix:** `GrowthSpurts.Stages` requiredLevel for each spurt was solved to match its `Targets` minutes.

| GS | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 | 20 | 21 | 22 | 23 | 24 | 25 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| level (was) | 65 | 83 | 101 | 119 | 137 | 155 | 173 | 191 | 209 | 227 | 245 | 263 | 281 | 299 | 317 | 335 | 353 | 371 | 389 |
| level (now) | 115 | 191 | 277 | 344 | 420 | 480 | 555 | 623 | 689 | 762 | 832 | 903 | 988 | 1071 | 1164 | 1254 | 1342 | 1428 | 1512 |
| minutes of play | 20 | 25 | 30 | 36 | 41 | 41 | 60 | 65 | 71 | 75 | 80 | 91 | 121 | 132 | 140 | 151 | 162 | 171 | 180 |

GS1-6 are unchanged. Not counted: Muscle of the Day, PUMPED, boosts bought, trainers (trainers and 2x EXP make it faster).

## 2. One Trainer Agency with a pool picker
- **One agency, four pools.** Every desk opens the same Trainer Agency window. A row of four chips under its title picks the pool:

  | Pool | Saved id | Opens at |
  |---|---|---|
  | ROOKIE | Starter | always |
  | IRON | Powerlifting | GS5 |
  | ELITE | GoldenEra | GS10 |
  | HALL OF FAME | HallOfFame | GS17 |

  The ids are unchanged, so saves (`state.agencies`, `trainer.agency`) keep working.
- **Chips:** gold = the pool you're on, quiet = open, grey with "GS10" = locked. Tapping a locked chip shows a toast saying when it opens.
- **Desk:** the desk opens on the pool you picked last, or on your best open pool. The server checks the pool is open on every roll.
- **Rules kept:** prices, pity and odds are unchanged, and free rolls still draw from your best pool.
- **Signs and the old desk:** the desk board says TRAINER AGENCY. The Town Hall of Fame desk is stored in FutureWorlds. AgencyClient (the old ★3 card) is off. The Hall of Fame screen's VISIT AGENCY now says to pick HALL OF FAME at the gym desk.
- **Code:**
  - `Config.Trainers` (Agencies titles/short/open.spurts, `AgencyOpen` gets `spurts`), `Config.Progression`, `TrainerService` (every desk = the agency; `agencyOpen` passes growthSpurts).
  - `TrainerClient`: the picker. The script is at Luau's 200-local limit, so its state lives on `modal.pool`.
  - `HallOfFameClient`, `AgencyClient` (disabled).

## 3. New, bigger Members + VIP gyms (the club wing)
- **Where:** in the main gym's west wall, the old Powerlifting doorway (28 wide) is open again into **Gym.ClubLobby** (x -64.5..-45, z -55..-26, oak floor, "THE CLUB" sign). The lintel and PR bell stay.

  | Gym | Where | Size (studs) | Was | Look | Machines |
  |---|---|---|---|---|---|
  | **Town.MembersGym** | north of the lobby, x -121..-47, z -100..-55 | 74 x 45 | 37 x 30 | rubber floor, oak lifting platforms, oak wainscot, warm wall wash | 12 (8 old + LegPress, PullUpBar, HackSquat, CrunchBench) |
  | **Town.VipGym** | west of the lobby, x -152..-65, z -55..2 | 87 x 57 | 67 x 29 | black marble floor, brass inlay, marble wainscot + brass rail | 19 (16 old + Deadlift2, BarbellRow2, InclineBench2), plus the 2 plate trees |

- **Both gyms:** glass fronts on the lobby with brass mullions, a glass door with the old prompt (JoinPrompt / VipPrompt), a brass sign (MEMBERS / VIP), warm 3000K pendants (SpotLights, no shadows), and an open strip by the door.
- Same child names (Zone, ExitSpot, Door, Machines, Lighting, Shell), so the door lock, guard, x1.10 / x1.20 perk, zone music and zone lighting all work as before. `Config.Town` footprints are updated.
- **Old front rooms:** stored in ServerStorage.OldClubRooms_14Dec, with one street tree. The entrance hall's two side openings and the hall's old Members back door are filled with matching wall / street window.
- **Checked:** MapAudit on both Machines folders is CLEAN with the doors open (no crowding, sinking or unreachable machines). In Edit the doors block pathfinding, as they should.

## Owner should test in Play
1. **Agency:** at GS0 only ROOKIE opens. At GS5 IRON opens. Rolling at each pool charges its price and gives its trainers. A locked chip says when it opens.
2. **Members:** walk west through the hall's side doorway into the lobby. A non-member at the Members door gets the join prompt. A member walks in and gets x1.10 on its machines.
3. **VIP:** the same at the VIP door with x1.20. A non-VIP is pushed back to the lobby.
4. **Pace:** GS7 is about 20 min of play, getting slower toward GS25.
5. **The front of the gym:** where the old rooms stood, there are no holes in the entrance hall or the hall's front wall.

Not Play-tested by Claude (owner rule). Not published.
