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


## Part 3 (v3964, 15 Dec): mechanics plan items 7–8 (owner approved)
**Opponent styles** (Config.ArmLadder `Styles`, `StyleFactor`). Each style averages about a normal push, so power still means the same; only the shape changes.

| Style | His push | How to beat him |
|---|---|---|
| BEGINNER (★1–2) | slow and steady (×0.8) | anything works |
| SPEED | ×1.3 for 4 s, then ×0.85 | hold on, he tires |
| ENDURANCE | starts ×0.75, +5% a second | pin him early |
| TECHNICIAN | pulses ×1.45 / ×0.6 on a changing beat | push in his soft beats |
| POWER | ×0.6 with a ×2.4 SHOVE every ~1.8 s | hit circles between shoves |

The regulars cycle through the last four styles. Story bosses keep their own story tug.

**Legend phases (the tier capstones):**
1. Power style.
2. When you first reach the pin zone: SECOND WIND. He shoves the bar 0.3 back and switches to technician ×1.1.
3. From 9 s: LAST STAND, power ×1.2.

Both phase changes pop a red word in the middle of the screen.

**Rival lines:** a short line under the bar at GO, when you win and when you lose (SocialClient's "Line" event, about 2.6 s). There are 1–2 lines per style.

**Tier clear:** the first time all 10 rungs of a tier are beaten, that win pays a bonus of the tier's every-win coins × 15 (1,650 … 3,000), × coin boost. It's saved in `stats.armTierClears`.
- Honest gap: if the story boss is the tier's LAST rung you beat, the bonus only comes with the next ladder first win in that tier. There may be none, because the story flow pays the boss.

**Fairness:**
- **Taps:** they count ×0.6, at most 9 a second (was 12, which an autoclicker always hits).
- **Circles:** PERFECT = 4.5 taps (was 4). The server judges every circle from its own clock minus the player's round trip (PERFECT within 0.17 s, GOOD within 0.35 s), and the client's grade can only lower it, so a faked "perfect" does nothing.
- **First 3 s:** ladder matches hold the bar at ±0.9, so nobody gets pinned in the opening seconds.
- **Sim (15 Dec), all styles:**
  - at 0.75–0.9× power, 6 taps/s + perfect circles wins;
  - at even power, tapping alone loses;
  - at 0.6× power, he's too strong unless you tap 9/s and hit every circle perfectly.
- **No more fake win %.** The window and the plates show a MATCH-UP word from power vs power (`ArmLadder.Odds`):
  - EASY "YOU'RE STRONGER" (1.25×+);
  - EVEN "TIMING DECIDES" (0.9×+);
  - HARD "NEEDS PERFECT TIMING" (0.72×+);
  - BRUTAL "TOO STRONG · TRAIN FIRST".
- **PvP divisions** (`ArmLadder.Division`, named after the tiers: ROOKIE / DAY ONE … TABLE KINGS):
  - shown on the PLAYERS list and on your card;
  - FIND MATCH only picks your division or the next one;
  - direct challenges still go to anyone.
- **Streak anti-farm:** the streak only grows against someone at ≥ 0.7× your power and, in PvP, not the same player again within 30 min. Otherwise it holds, with a "STREAK HELD" line. Wins and coins still count.

**Window:**
- Silver's style (Silver.SkinModal + Skin tiles + Silver buttons/bar, Titillium, names in caps).
- The mechanics row is now STYLE / HOW TO BEAT HIM / PIN ZONE.
- Rewards now show TIER CLEAR instead of TRAINS.
- The PLAYERS tab has `lock = "ArmWrestle/PvP"` for the unlock-pacing session.
- Checked in Edit with the preview harness (PC); the preview's header is a stand-in, since SkinModal draws the real one in game.

**Not done:**
- Silver has no toggle yet, so the TAKE CHALLENGES toggle is still Kit.Toggle.
- Incoming challenge popups while PvP is locked belong in ProfileClient (told the unlock session).
- Nothing is Play-tested. The owner should test every style, a legend's 3 phases, a faked/late circle, the streak hold, and FIND MATCH with 2 players.

Backups: ServerStorage.ArmLadder_Before15Dec_part3.


## Part 4 (v3996, 15 Dec): the window moves to LOADLINE
The owner rejected Silver's look as a copy, so the ARM WRESTLING window now uses `Shared.UI.Loadline`, GYM ARC's own look:
- carbon cards with one clipped corner;
- ember on the ONE main action per panel (Wrestle, Find match), secondary for VS player and the row Challenge buttons;
- brass only on cash (Every win / First win / Tier clear);
- a green bar for power;
- a selected row is a tinted card (`UI.Select`), with no glow or outline;
- sentence case for labels and names (tier names and the BEATEN / HARD tags stay caps).

Checked in Edit with the preview harness (PC); the preview's header is a stand-in. No other script was changed, and nothing outside Silver.lua calls Shared.UI.Silver now. Backup: ServerStorage.ArmLadder_Before15Dec_part3.ArmLadderClient_SilverV3964.


## Part 5 (v4015, 15 Dec): money review (owner approved)
- **Ranked PvP:** FIND MATCH marks the pair, and their next match within 3 min is RANKED. Both sides get equal strength, so paid boosts and gear can't decide it; taps (max 9/s) and server-judged circles do. A "Ranked match" line shows at GO.
- **Casual PvP:** challenges and walk-ups keep real power.
- **MOST WINS:** `ArmWrestleWon` sends `fair = false` for every non-ranked PvP win (and `ranked = true` for ranked ones), so only ranked PvP wins and fair NPC wins count.
- **Coin boost:** 2x Coins / VIP no longer boost PvP wins (plain amount); NPC wins keep `BoostService.Coins`.
- The PLAYERS tab line under FIND MATCH says it's ranked with equal strength.
- **Honest gap:** a FIND MATCH challenge someone declines leaves the mark for 3 min. If that same pair then meets by walking up within 3 min, the match counts as ranked.

Backup: ServerStorage.ArmLadder_Before15Dec_part3.ArmWrestleService_beforePart5. Compiles. Not Play-tested.

## Part 6 (v4067): mechanics review + hall wiring + training partners
- Loss tip after a ladder loss (Notify): weaker of Biceps/Forearms while below the look cap ("Train FOREARMS: Hammer Curls or Farmer's Walk"), else the next unbeaten boss ("Beat X for xN strength"), else the next Growth Spurt.
- Rematch: stats.armLostAt = { r, p }; every 20 s, when strength >= p x1.12 (not seated) a Notify "You're stronger now (+N%). Rematch NAME: <odds>". Cleared when the rung is cleared.
- Visible style: info.push (the opponent's StyleFactor right now); SocialClient shows "Pushing hard!" (>=1.3, ember) / "Tiring..." (<=0.75, green).
- Window: "Next up" on the next rung's sub line; legends read "Main stage only" when seated at a hall table (server refuses too).
- Hall: ArmLadderNpcClient puts the 2 next opponents at the 2 HallTable tables nearest the entrance; "In use" / "1 waiting · sit to wrestle" LOADLINE text billboards over hall + stage tables (AwState).
- Training partners + crew weekly goal: Server.PartnerService, PartnerClient, Shared.UI.PartnerPanel (in the Crew window's My Crew page). Numbers in Decisions.
- Boss multipliers audited: no stacking, no fix.
- Owner should test (2 players): Train together prompt -> invite -> 100 reps -> reward; Find partner; crew goal line in Crew; lose a ladder match -> tip; legend at a hall table -> "Main stage only".

## Part 7: hall moved (map-restyle v4119)
- ArmLadderNpcClient's DOOR now reads ArmRoom.EntranceGantry's position at runtime (was hard-coded at the old room, -105, 7.3). Next opponents now stand at ArmTable_02 and ArmTable_01. Nothing else in the arm, partner or crew code hard-codes the old room.

## Part 8: R6 ready (v4200, 16 Dec)
- ArmWrestleClient picks the rig per character (Torso + "Right Shoulder" = R6). R6: the lean turns the RootJoint (no Waist), each one-piece arm aims from its top centre straight at the grip / peg (no elbows), the practice opponent's hips sit with the R6 joint form. R15 path unchanged.
- CourtClient (basketball court; not the arm ladder's, done anyway): R6 joint names (RootJoint, Neck, Right/Left Shoulder, Right/Left Hip); setJoint turns every move into the R6 joint's axes with q * R * q^-1 (checked on real R15 + R6 rigs: shoulder, hip, root lift and neck land the same); elbows / wrists / knees / waist are skipped on R6; R6 legs keep the jump but not the crouch; the dribble hand falls back to the arm.
- CourtService bots load AnimIds.For(humanoid) (R6 idle / walk on an R6 bot).
- Nothing is tied to Config.Rig: both scripts read each character's own rig, so the flip needs nothing more from here. Backups: ServerStorage.ArmLadder_BeforeR6_16Dec.
- Owner should test after the flip: sit at an arm table (lean, arm meets the opponent's hand, peg hand), a ladder NPC, and a court match.

## Part 9: match feel (v4239, 16 Dec; owner via Replan: polish the core loop, no new features)
New `ReplicatedStorage.Shared.VFX.ArmFX`, called from SocialClient's arm part.

| Moment | How often | Effects | Length | Sound |
|---|---|---|---|---|
| Tension (live) | every match | camera leans in up to 1.4 studs as either hand nears the table (self-undoing CameraShake offset) | whole match | table creak (TruckCreak, >=0.55, every 1.7 s max), strain grunt (LiftGrunt, >=0.35, every 2.4 s max) |
| Slam, tier 0 (rungs 1-10) | frequent | toon dust puff off the table (DrinkFX inked puff, chalk colour) | 0.7 s | ArmSlam thud (everyone) + small CourtCheer |
| Slam, tier 1 (11-29, PvP) | common | + shake | 0.4 s | + full CourtCheer |
| Slam, tier 2 (30+, ranked) | rare | + impact frame 0.07 s (desaturated, wrestlers as black silhouettes) | | RecordCheer |
| Slam, tier 3 (legends, bosses, king) | rarest | + second impact frame, warm wash, title "Champion pinned" | 0.45 s | HofCheer |
| Result card | every match | one LOADLINE window card: title, how it ended, reward in brass, first win / tier clear in green, Next up = next ladder rung (main stage for legends); one Continue (ember) | 6 s or Continue (0.6 s tap lock) | |
| Loss | every loss | "Almost! You had them in the pin zone." / "Close: you were ahead for a moment." / "They were stronger this time." + Next step = the server's tip (weaker arm muscle / next boss / spurt); a crowd ooh on an almost | | CrowdOoh |

- Throttles: Reduced Motion = no camera lean, no shake, no impact frame, the wash is a 0.1 s fade. One card at a time (the old ResultCard is closed; the loss tip no longer comes as a separate toast, it's on the card). Card is never wider than the screen.
- Server: result info now carries `ladder.tip` on a loss and `ranked`. Backups: ServerStorage.ArmLadder_BeforeFeel_16Dec.
- Checked: all parse; win and loss cards previewed in Edit (screenshots in this session). Not seen: the slam VFX and camera lean need a real match (Play) - owner should test a low rung, a rung 30+ and a legend, plus one loss.

## Part 10 (17 Dec): "there is no arm wrestling prompt" fixed

Owner screenshot: standing at a hall table facing TWIG (★1), no prompt at all.

**Cause** (both in the unlock-pacing lock code, UnlockGateClient v4368, plus MachineKeyClient):
1. Changed signals are deferred. UnlockGateClient wrapped its own `prompt.Enabled = false` in a `writing` flag, but the flag was already cleared when the change event ran, so it stored its own "off" as the server's value. Result: the locked twin ("Unlocks at Growth Spurt 1") was born OFF, and when a player reached GS1 mid-session the real prompt was put back OFF (no prompt until rejoin).
2. The twin copied the real prompt's reach, which MachineKeyClient had already set to 0 (it zeroes every prompt it isn't showing). MachineKeyClient then cached 0 as the twin's reach, so it could never be picked.

**Fix:**
- UnlockGateClient counts its own writes (`pending`) and skips their events.
- MachineKeyClient stores each prompt's real reach as the `BaseReach` attribute, and the twin copies that.
- The key on a locked table says UNLOCKS AT GROWTH SPURT 1 in red, instead of WRESTLE.
- Arm tables keep **E** (a station, drawn by MachineKeyClient). F stays for NPCs.

The SAM SULKY boss-table "locked but F starts it" bug is StoryClient's BossPrompt, which the tutorial-audit session is fixing.

**Checked** in Play on a FreshPlayer (throwaway) save:
- GS0 at ArmTable_04: an E key with "Unlocks at Growth Spurt 1" in red.
- Admin `spurts 1` in the same session: the twins were removed, the real prompts came back on, the key said E / WRESTLE, and pressing E seated the player on Stool1.

Backups: ServerStorage.ArmPrompt_Before17Dec.

Saved: the fix survived the Studio restart and is in v4401 (checked 18 Dec).
