# Arm-wrestle ladder: 50 opponents + PvP tab (15 Dec, v3950)
Owner, 15 Dec: "also make the arm wrestle ladder like powerlifters". Powerlifters gave the system (shots 42–44 in [[2026-12-15 Powerlifters references (owner)]]); the look follows Silver's (our quiet glass window, no candy colours).

Saved v3950 in Team Create. Not published. Checked in Edit only (no Play test).

## The ladder (Config.ArmLadder)
- 50 opponents in 5 tiers of 10. Each tier has 8 gym regulars, the tier's **story boss** at ★9 and a **legend** at ★10. Benny is ★3 in tier 1.
- Every rung opens when the rung before it is beaten. A story boss only needs his Growth Spurt, same as the story. WRESTLE on a boss opens his card and walks you to the stage (the old flow).

| Tier | Growth Spurts | Regulars | ★9 boss | ★10 legend |
|---|---|---|---|---|
| 1 DAY ONE | 0–5 | Twig, Snack Break, (★3 Benny), Mirror Guy, Resolution Ray, Selfie Sam, Wrong Grip Greg, Curl Rack Kyle | Coral | ZAZZ, the Aesthetic Prince |
| 2 BULK SEASON | 5–10 | Shaker Steve, Loud Larry, Chalk Chad, Rack Hog, Bulk Bryce, Egg Crate Ed, Cheat Meal Mo, Grunt Gary | Dante | SAM SULKY, the Quiet Bulk |
| 3 GOLDEN ERA | 10–15 | Short Shorts Stan, Headband Hal, Tube Sock Ted, Beach Bod Bruno, Pose Down Pablo, Wristband Will, Iron Ivy, Chrome Dome Dom | Hank | ARNIE STRONGEGGER, the Golden Oak |
| 4 MASS MONSTERS | 15–20 | Vein Vic, Tank Top Ty, Trap King Kev, Plate Pat, Granite Gus, Anvil Ann, Boulder Bex, Fridge Fred | Magnus | RONNIE COLDMAN, the Mass Monarch |
| 5 TABLE KINGS | 20–25 | Bar Bender Bo, Chain Charlie, Wrist Wrecker Wes, Titan Tim, Hook Grip Hana, Elbow Grease Eli, Top Roll Tony, Last Wall Lars | Onyx | BARRY WHEELZ, the Arm-Wrestle King (final) |

All names are ours. "Gym Tourist" (a Powerlifters name in the old ladder) is gone. BARRY WHEELZ is the final boss because arm wrestling is his thing, and his record board is already in the room.

**Power:**
- A regular's power = 0.95 × a boss at that Growth Spurt.
- A legend's power = 1.15 × a boss at the tier's top Growth Spurt: 6.4, 11.6, 16.9, 22.2, 27.5.
- Legends push harder too: 6.2 taps a second, against 5.5 for a regular.

**Rewards** (part 2, v3954: money rework with the money session, lifting no longer pays cash, so arm wins are a main cash source):
- **Every win:** 100 + 10 × tier, with tiers of 5 rungs: 110 at ★1–5 … 200 at ★46–50.
- **First win:** 10× that (1,100 … 2,000). A legend's first win pays 20× (ZAZZ 2,400 … BARRY WHEELZ 4,000).
- Everything is × the player's coin boost (`BoostService.Coins`: 2x Coins pass, VIP, events), paid through `PlayerData.AddCoins(..., "Gameplay:ArmWrestle")`.
- (The first version used 15 + 3 × rung and 200 × 1.085^(rung−1); replaced.)
- **Arm XP:** a first win gives ×3 arm XP.
- **Story bosses** keep their own story coins and strength multiplier. The card shows them as "STRENGTH x1.10" and so on.

**Win chance:** the same curve as before (equal power = 50%). Tags: BEATEN, EASY (70%+), EVEN (40–69%), HARD (15–39%), BRUTAL, LOCKED, or GS10 on a boss you haven't reached yet.

## Saves
- New regulars progress: `stats.armLadderV2`. Legends beaten: `stats.armLegends` (a table of ids). New losses counter: `stats.armLosses`. Challenges switch: `stats.armChallengesOff`.
- **Old saves:** the old 30-rung number (`stats.armLadder`) is mapped to the highest new regular at the same Growth Spurt, rounded up one step so nobody loses a beaten opponent. This mapping is read every time until the player's first new win writes V2. The old key is left as it was.
- **Story bosses' BEATEN** comes straight from `Story.Beaten`, so it carries over. Legends are new, so everyone fights them fresh.

## The window (StarterPlayerScripts.ArmLadderClient, new)
- Opens when you sit alone at any arm-wrestle table (it replaces SocialClient's small bottom picker). X or a tap outside stands you up; it closes by itself when a match starts.
- Built like the RANKS window: Kit.Modal, glass cards, kit fonts, the kit's Gold and Quiet buttons and its tabs.
- **LADDER tab:**
  - Left: the 50 opponents by tier, each with its tag. The selected row gets a gold outline plus a soft glow.
  - Right, top: the star in a glass square, the name and "OPPONENT 8 / 50 · DAY ONE", then the win % and the difficulty word.
  - Right, middle: CIRCLES one by one / about 15 s / PIN ZONE last 30%; then YOUR POWER vs THEIR POWER with a bar; then EVERY WIN, FIRST WIN, TRAINS, FIRST WIN BONUS.
  - Right, bottom: WRESTLE (or REMATCH, CHALLENGE, LOCKED, Needs GS…) and VS PLAYER.
- **PLAYERS tab:**
  - Challenge anyone in this server; players with challenges off or mid-match show that instead of the button.
  - FIND MATCH: the closest arm power in **this server**.
  - YOUR POWER, WINS / LOSSES, WIN STREAK · BEST, and a TAKE CHALLENGES on/off toggle.
  - A challenge uses the profile card's ACCEPT popup. If you're sitting alone at a table, the other player is seated across from you.
- Server: RemoteFunction `Remotes.ArmLadder` ("Get", "Players", "Challenge", "FindMatch", "SetChallenges", "Look") in ArmWrestleService; `ProfileService.SendArmChallenge` is shared with the profile card.

![[refs_2026-12-15_armladder/01_ladder_pc_v1.jpg]]
![[refs_2026-12-15_armladder/02_players_pc.jpg]]
![[refs_2026-12-15_armladder/03_ladder_phone_844x390.jpg]]
(The first shot is before the fix for "4 vs 4" (power now shows one decimal, "4.2") and the gap above WRESTLE. The red X shows without its icon only in the Edit preview.)

## Opponents in the room (StarterPlayerScripts.ArmLadderNpcClient, new)
Each player sees **their own** next two opponents standing at the ARM WRESTLING room's two tables. Story bosses are skipped, since they roam and have the stage. Each opponent has a plate (part 2, owner ref: Silver's "Rookie Rico"): a flat dark panel with a coloured side tab (gold = legend, green otherwise), the name (gold for a legend), "★8 · DAY ONE", the state on the right (READY · 42% WIN / LOCKED · 2.3 TO GO / LOCKED · BEAT ★N FIRST / BEATEN) and a thin bar of your power against theirs (green when you're stronger, red when not). Flat on purpose: no gradient, no outline. Opponents get 3% taller per tier, and legends a bit more, so the low tiers stay ordinary guys.
- While a match runs at a table, its standing opponent hides, because the server seats the real one.
- The looks are built once per rung on request by the server (NpcService, no label) into `ReplicatedStorage.ArmLadderLooks`. Legends have their own colours and are 1.04× height (under 6'0").
- Nothing is placed in the map: they're client-only models in `Workspace.ArmLadderOpponents`.

| zone | object | position (x, z) | ground y | facing | size | why here |
|---|---|---|---|---|---|---|
| ArmRoom | current opponent (client) | -116.6, 10 | 0.29 (floor) | +X, toward the entrance gantry (-105) | R15, 5.2 tall | far side of the table nearest the door; the table sits between him and the player; stools are clear |
| ArmRoom | next opponent (client) | -140.1, 6 | 0.80 (stage) | +X | R15, 5.2 tall | same rule at the second table |

![[refs_2026-12-15_armladder/04_room_table1.jpg]]
![[refs_2026-12-15_armladder/05_room_table2_legend.jpg]]

## Backups and tools
- Backups: `ServerStorage.ArmLadder50_Before15Dec` (ArmLadder, ArmWrestleService, ProfileService, SocialClient).
- `ServerStorage.Tools.ArmLadderPreview` draws the window in Edit from the client's own layout code with sample data. Usage: `require(clone)(tab, pick, phone)`. Delete `StarterGui.ArmLadderPreview` afterwards.

## Owner should test (Play)
1. Sit alone at a table: the window opens on your next opponent. WRESTLE, win, then the row says BEATEN and the next one opens (first-win coins).
2. An old save that had climbed the 30-rung ladder starts at the matching new rung, and story bosses already beaten show BEATEN.
3. ★10 ZAZZ after Coral: harder push and the legend payout.
4. Two players: PLAYERS → CHALLENGE → the other gets ACCEPT → seated across. FIND MATCH. Challenges OFF hides you from the list.
5. The arm room: your next two opponents stand at the tables with plates, and the one at your table hides during your match.
6. Phone: the window fits and the rows can be tapped.

## Not done / honest notes
- **FIND MATCH is this server only.** Powerlifters' is any server, which needs MemoryStore matchmaking plus a teleport to a reserved server. That's a bigger system and can't be tested without Play.
- The room opponents stand still (no idle animation), with the default face. Legends have no special physiques yet: they wait for the body session's boss presets (AESTHETIC / QUIET BULK / GOLDEN OAK / MASS / IRON WHEELER).
- No new wall boards. The room already has MOST WINS and WIN STREAK boards (map session).
- Not Play-tested (owner rule).
