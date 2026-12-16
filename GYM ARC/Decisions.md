---
tags: [gymarc, decisions]
started: 2026-12-04
---
# GYM ARC: decisions log

Why each choice was made, so a later session never undoes it without knowing. Newest at the top. Format (from the 4 Dec YouTube study, 30dev): **Decision / Reason / Where in the game / How it was checked / Don't (the future restriction)**.

## 17 Dec 2026: the join sequence copies Silver's Gym 1:1, only our logo and map differ (tutorial-audit)
- **Decision:** the logo is v3: an ornate liquid-chrome GYM over red-chrome ARC with a barbell and star between the lines (asset 108478921900905, mask 88087012987232). Layout, timing and type copy Silver's frames, measured: logo centred at 39% height, 48% tall; Michroma LOADING caps at 74.5% height; a 3 px white bar 15.6% wide at 77.3%; on READY! the gym fades in behind the logo while the letterbox (10.9%) and a cream serif "Skip »" come in at once, the logo goes 0.25 s later. Walk-in is 14 s with a short JOLT on each footfall (flat between steps), alternating side/roll, a slow 2.5° Dutch lean and small looks only. Title: unblurred hall, shade 0.18, the logo in the same place, "Play" in Merriweather Bold at 80% with a 22%-wide underline and a running light, gold on hover; Play = black cut.
- **Reason:** owner: "the loading screen is still not like silvers gym". Frame analysis of the owner's clip (20-26 s) shows Silver's camera holds still and jolts about 2 times a second with a slight roll, so the step stays (as a jolt), unlike the parent's "remove bob".
- **Where:** ReplicatedFirst.LoadingScreen, Shared.UI.TitleFly (PoseAt does the motion), Shared.Config.TitleFly (Step.Jolt, Lean). Sheet: Art/ChromeLogo_16dec/v3/side_by_side.jpg. Backup: Backups/2026-12-17 join before Silver 1-1/.
- **Checked:** Edit mocks of all 5 beats next to Silver's frames, pixel-measured; all scripts compile; saved v4312, v4314. Not Play-tested.
- **Don't:** add blur, halos, spaced caps or a sans-serif Play back; no big head turns in the walk.

## 17 Dec 2026: backups go to the vault as .rbxm/.rbxl, never inside the place (map-restyle, save fix)
- **Decision:** No more `*_Before*`, `Backup_*`, `Archive_*` or `Removed_*` folders inside the place. Before a risky change, save the piece (right-click > Save to File) or the whole place (File > Save to File As) into `GYM ARC/Backups/<date>/`.
- **Reason:** Team Create saves failed with "Internal server error" from 16 Dec 16:01 UTC. By then the place had 109K instances and 50 MB of script text, half of both in 126 backup folders in ServerStorage.
- **Done 17 Dec:** the owner saved the full place first (`Backups/2026-12-17/GYMARC_17Dec_before_cleanup.rbxl`, 31 MB; every removed folder was checked to be in it).
  - Removed 123 backup folders and the second, unused `ServerStorage.Shared`: 109,404 -> 73,282 instances, script text 49.7 -> 24.5 MB.
  - All 781 live scripts compile.
  - Kept: `Layout14Dec_Stored` (read by `ServerStorage.Tools.Layout14Dec`) and today's two working backups (`BodyStagesR15_v6_Before17Dec`, `GuiGroup2_Before17Dec`), until those sessions finish.
- **Still broken:** the save failed after the cleanup, and also with FutureWorlds and ThumbnailScene set aside (52K instances; both put back). So size was NOT the cause. The Output says "Failed to download place file. Save failed.", which points at the Team Create server's own copy of the place.
- **Don't:** put backups back into ServerStorage. Don't destroy FutureWorlds: NextGoalClient and the Machines/Strongman/GoldenEra/Progression configs name it.

## 17 Dec 2026: the GYM ARC logo is brushed steel + red, not 80s chrome (tutorial-audit)
- **Decision:** the wordmark keeps the owner's letterforms, re-made as machined metal: one key light from the top-left, a narrow flat 45-degree chamfer (no pillow bevel, no bright points at inner corners), a satin brushed face with a soft gradient (no hard horizon line), a bright 1-px top edge. GYM = steel, ARC = red #E0201B with a #8A0F0C shaded chamfer. A slightly wider word gap. Asset rbxassetid://85823692034846, shine mask 133936904931895 (group 33151111). Made by `Art/ChromeLogo_16dec/logo_v2.py owner metal`.
- **Reason:** owner: "we can change our logo style, game is in beta". The blind review of v1 chrome (16 Dec) called it "a stock Photoshop chrome bevel with a hard horizon-line reflection", 3/10. In a blind 4-way comparison (v1 chrome, steel on owner letters, steel on Bahnschrift Condensed, flat white/red), steel on the owner's letters won with 7/10: "reads like plate steel or gym iron, holds up small". Its fixes are in.
- **Where:** `ReplicatedFirst.LoadingScreen` (LOGO + Shine image ids). The old chrome (98497600412475) is retired.
- **Don't:** go back to a horizon-band chrome; don't use thin condensed letters (they "go spidery on a phone"); don't use a flat Canva-look white/red (4/10).

## 16 Dec 2026: the join sequence is Silver's Gym's, with our art (tutorial-audit, NOT SAVED: Team Create save fails)
- **Decision:** loading = pure black, the chrome GYM ARC wordmark, spaced "L O A D I N G . . ." and a thin white line bar, then "READY!". Returning players get a first-person walk-in (street, crosswalk, front doors, runway; a step dip, sway and roll, the head looking left and right), then stand in the hall: blurred hall, chrome logo, spaced "P L A Y" (gold on hover), a quick black cut into the game. New players (AutoPlay) skip the walk-in, so it never doubles up with their intro. The v4217 bench-press figure is retired.
- **Reason:** owner: "for loading screen, we should do like silvers gym", then "first person view ... he walks in the gym ... the camera shakes like real life person view when it takes a step and the head looks around too". v4217 was based on Silver's teleport screen, which was the wrong one.
- **Where:** `ReplicatedFirst.LoadingScreen`, `StarterPlayerScripts.MenuClient` (TitleStage attribute: fly / skip / hold), new `Shared.UI.TitleFly` + `Shared.Config.TitleFly` (path, glances, step numbers, hide list). Chrome logo rbxassetid://98497600412475, shine mask 80531762578389 (group 33151111). Backups: `ServerStorage.Backup_16Dec_JoinSequence`.
- **Checked:** 769 scripts compile; Edit mock-ups of both screens; 4 blind reviews (5 → 6 → 6.5 → see Progress note). No Play run.
- **Don't:** put a big kit button or a pill on the title (Silver's minimal "Play" is the target; the reviewer asked for one, refused). Don't let the hall's own GYM ARC halo or NPC name tags show behind the logo (TitleFly.HidePaths / HideNear). Don't change the logo's letterforms here: it is the owner's logo, only made chrome.

## 16 Dec 2026: the legs start higher, so the shirt stops at the waist (body-ai-stages, v4280)
- **Decision:** In every AI stage mesh (0.4-1.4, GS6-25), the leg pieces start 55% of the way from the crotch to the waist (fit_ai.py LEGUP). Before, they started at the crotch.
  - LowerTorso is now a band at the belt, and the tops of the quads belong to the upper legs.
  - New meshes and 30 normal maps: cloth_models.json / cloth_normals.json (old ids kept in *_before_legup.json).
  - The BodyAIData v6 rigs were rebuilt, then BodyScale and BodyProportions were re-applied and Box collision set.
  - The North Star figure was rebuilt from the new GS24.
- **Reason:** owner, 16 Dec: "it look like the shirts are fitted alll the way to below the quads and pants too". On big bodies the thighs touch, so the crotch gap starts low and the quad tops sat in LowerTorso, where Roblox draws the Shirt over the Pants.
- **Checked in Play:** the default tank ends at the waist and the shorts cover the hips and quads, front and back, on stages 1.4 and the mid stage. No script errors.

## 16 Dec 2026: owner's tank + shorts default, longer legs, North Star figure and Coach Dex at 6'0" (body-ai-stages, v4275)
- **Default clothes (owner-picked):**
  - Tank top (catalog 17424992678, template 17424992648) and Shorts (catalog 91812183024408, template 97403092995181) replace our tee + shorts in Config.Body.SafeClothes.
  - They go on players without their own classic clothes and on NPCs without a set.
  - Config.Body.BareParts lists the parts each template leaves bare: the tank leaves the arms and hands; the shorts end above the knee, leaving the shins and feet. Those parts keep the muscle normal map; covered parts can't, because a SurfaceAppearance turns the clothes off.
- **Proportions:** owner: "This guy look long necked with short legs".
  - The AI stages' legs fell from 51% of sole-to-neck (Robloxian 2.0 start) to 40% at the top.
  - ServerStorage.ClaudeTools.BodyProportions stretches the upper and lower legs to 47% (x1.05 at 0.6 up to x1.33 at 1.4) and sinks the head 0.12-0.18 into the traps.
  - It is idempotent; re-run it after any BodyAIBuilder rebuild.
- **North Star figure:** owner: "Fix the north star stand display character using old muscle meshes and make him 6'0".
  - The Mannequin is now the max stage (GS24) at 6.76 studs, which is 6'0" (a 5'0" player on the max stage = 5.63).
  - He wears the default tank + shorts, has his classic head, and keeps the stand attributes and gear attachments.
  - AuraStandClient skips the old MuscleRig dress for a StageBody mannequin.
  - The old figure is in ServerStorage.ClassicCloth_Before16Dec.
- **Coach Dex:** owner: "make coach dex 6'0 too". COACH.heightInches 88 -> 72, the same scale as players. He measures 6.94 studs (his classic head is bigger), still fits behind his counter, and his TalkPrompt is on his root.
- **Idle (preview only):** a Silver's-style idle is in ServerStorage.ClaudeTools.GymArcIdle_SilversStyle_v1, with a clip at Art/Anim/IdleSilvers/idle_v1.mp4. It has two slow breaths per side, weight from hip to hip, a glance to the left, and arms down. It is not wired in until the owner approves; the other animations come after that.

## 16 Dec 2026: the starter body is stock Robloxian 2.0 (body-ai-stages, v4270)
- **Decision:** Players now wear the stock Robloxian 2.0 body (Config.Body.Parts) instead of Blocky. BodyService no longer zeroes the body parts for stage rigs.
  - BodyStagesR15 GS0-5 (stage 0.2) are the stock Robloxian 2.0 parts.
  - From GS6 the AI muscle stages take over, each muscle on its own.
- **Reason:** owner, 16 Dec: "Can we not just use the robloxian 2.0 as the starter character and put on muscle on it". Muscle stays inside the part meshes, never pieces stuck on top, because the classic clothes draw only on real body parts.
- **Fixes on the way:**
  - The stage meshes now use Box collision; precise collision timed the client script out.
  - The old "stock feet" lift is 0 now, because the stage's own feet are drawn; it floated bodies about 0.8 studs.
  - Each GS0-5 root sits at its Root joint.
- **Checked in Play:**
  - beginner Robloxian 2.0 in the tee + shorts;
  - arms-only training (big arms on a beginner body);
  - stages 0.6 and 1.4;
  - feet on the floor at every stage;
  - no script errors.
- Old AI GS0-5 rigs: ServerStorage.ClassicCloth_Before16Dec.

## 16 Dec 2026: bodies wear classic Shirt + Pants (body-ai-stages, v4267)
- **Decision:** Players, other players and NPCs wear Roblox classic Shirt + Pants on the muscle body. Skin shows where the clothes don't cover.
  - The player's own classic clothes stay. Body.ApplyTo no longer strips them with stage bodies.
  - Players without their own get the GYM ARC default: a carbon tee with an ember stripe, and carbon shorts to mid-thigh (Config.Body.SafeClothes: 102208338846296 / 95378559378596).
  - NPCs get a set on each client.
  - The old fabric layers (the tank collar and the baked shorts) are gone.
- **How it works:**
  - Every stage mesh is re-UV'd to the stock R15 classic template (vault Art/BodyAI reuv.py, tpl_bake.py, build_tpl.sh).
  - StageBodyClient puts the stage mesh onto the character's own body parts with MeshPart:ApplyMesh. Before, it welded pieces over hidden parts, and Roblox draws classic clothes only on real body parts.
  - Each part still follows its own muscles.
  - Normal maps: 5 per stage (torso, each arm, each leg). Only parts with no clothes on them carry one, because a SurfaceAppearance on a body part turns its clothes off.
- **Reason:** owner, 16 Dec: "For shirt and pants we should just make the character wear classic shirt and classic pants". Later: "the shorts should be shorter, rn its covering half of calves" (now mid-thigh).
- **Checked:**
  - In Edit: a stock shirt and our tee + shorts on stage 1.0, front and back.
  - In Play:
    - own clothes on the max body, front and back;
    - the default set on stages 0.2, 0.6 and 1.4;
    - 11 NPCs dressed and swapped;
    - no script errors after the yield fix.
  - Old client: ServerStorage.ClassicCloth_Before16Dec.
- **Not done:** NPCs all wear the same default set (no colour variants yet). Skins (Alter) still cover the clothes on the parts they skin.

## 16 Dec 2026: the Growth Spurt is one felt moment that grows with the spurt number (tutorial-audit, v4237)
- **Decision:** TAP TO GROW runs build-up, impact, grow, then one title card, in ~4 s; a tap skips it only after 1 s.
  - Build-up: a thin Kit.Bar under the height surges full while a low Riser climbs (with the old heartbeat and swell).
  - Impact (on the GrowthSpurt action): a bass hit (ImpactSub), a gold impact frame (its own ColorCorrection, destroyed after), gold floor shockwave rings, and a camera punch (FOV kick and a short shake through CameraShake).
  - Grow: the gold figure grows in its 3 pushes, as before. It is a clone of the body you have now, so it works with today's bodies and the coming new meshes.
  - Card: "GROWTH SPURT n" in the Display font over one line: 4'4" -> 4'7" · GAINS x1.60 · NEW: (unlock). It replaces the old result line plus the second "NEW:" card.
- **Escalation (one axis per tier):**
  - spurts 1-5: a soft gold wash and 1 ring, no shake;
  - 6-12: + an impact frame and a 0.35 shake;
  - 13-24: 2 rings and a bigger punch;
  - the last (MaxSpurts 25): gold then white impact frames, 3 rings, FinaleBoom, "FINAL GROWTH SPURT" and "MAX HEIGHT", held 0.6 s longer.
- **Reason:** owner, 16 Dec: polish the core loop's feel, with no new features. Before, the moment had no impact beat and showed two result cards one after the other (2 x 2.8 s).
- **Where:** ReplicatedStorage.Shared.VFX.GrowthFX only. Backup: ServerStorage.Backup_16Dec_Tutorial.GrowthFX.
- **Throttles:**
  - Reduced Motion: no shake, no FOV punch, and the impact frame is a 0.1 s soft wash.
  - The HUD and popups stay hidden for the whole moment, as before.
  - Phone-safe: the card line wraps to 2 lines, 12-22 px.
- **Checked (Edit only):**
  - 764 scripts compile, and a fresh require works;
  - Kit.Bar was called for real;
  - 2 half-size screenshots of the card plus rings (desktop and phone width);
  - no leftover ColorCorrection, Test* attributes cleared.
  - Not Play-tested, not published.
- **Don't:**
  - add a second result card back (the unlock rides on the one line);
  - let a tap skip before 1 s (it cut the impact);
  - put a pill or plate behind the title (owner rule).

## 15 Dec 2026: GYM ARC's UI look is LOADLINE, not Silver's (simplify-inventory, v3993)
- **Decision:** Shared.UI.Loadline is the one UI module (matte graphite, one cut corner on main windows and buttons, ID strip, Montserrat + Builder Sans, ember = the one action, brass = cash only). Theme/Kit/UIFonts draw it. Silver is a retired stand-in that warns.
- **Reason:** owner: "this is too close to silver's gym one, it will look like we are copycat". Spec: Progress/2026-12-15 Original UI identity - LOADLINE (ChatGPT).
- **Don't:** use white L-brackets, smoky metal, white outlines, an all-caps condensed font or underlined tabs; use more than one ember button per panel; put cut corners on everything.

## 15 Dec 2026: the old UI style is removed by changing Theme/Kit's look functions, not by deleting them (simplify-inventory, v3961)
- **Decision:** Theme.SetPiece / SetButtonStyle / Overlay, Theme.Colors, UIFonts, Kit.Bar / IconTile draw Silver's look (SILVER_LEVER / SILVER_FONTS / SILVER_KIT blocks at the end of each module). Painted overlay art is forced empty. Silver failing to load warns loudly.
- **Reason:** owner: "remove the old styles because sometimes it just uses the old one". Theme (~130 users) and Kit (~86) can't be deleted without breaking every screen; changing the few look functions turns every screen at once.
- **Where:** RS.Shared.UI Theme, Kit, UIFonts, Silver; hook UIBus.SetHudShown in UIBus/SideMenu/TopBar. Backup ServerStorage.OldUI_Backup_15Dec.
- **Checked:** all compile; Theme panels + 4 button kinds previewed in Edit. Not Play-tested.
- **Don't:** remove the SILVER_* blocks; add new painted overlays or rounded glossy pieces; build UI that bypasses Silver / Theme.

## 15 Dec 2026: Silver's UI style for every screen; one HUD size rule (simplify-inventory, v3956)
- **Decision:** every GYM ARC screen uses Shared.UI.Silver (sharp brushed-metal panels, thin white corner brackets, Titillium Web caps, flat bar buttons with an accent line, grey/white text, gold only for cash/highlights, calm motion). Windows are a Kit.Modal + Silver.SkinModal. Every HUD piece has one UIScale = Kit.HudScale(ref, smallestTextSize) (smallest word >= 13 px PC/tablet, 10 px phone).
- **Reason:** owner 15 Dec: "this UI style doesnt fit our game anymore, we need to stick to a different one" (Silver's Gym refs) and "in my laptop resolution, my leaderstats are so small" (the player list shrank itself twice: 12/10 px on laptops).
- **Where:** RS.Shared.UI.Silver (new), InvCards, InventoryClient, Kit (HudScale at the end), LeaderboardClient scaleNow. Backup ServerStorage.Backup_Silver15Dec.
- **Checked:** all compile; Edit preview at PC + phone proportion. Not Play-tested.
- **Don't:** build new rounded glass / glossy pill UI; give a HUD piece its own extra shrink factor without the HudScale floor; style a button that isn't Silver.Button.

## 15 Dec 2026: the inventory shows only what you own, 4 tabs, one button per card (simplify-inventory, v3953)
- **Decision:** INVENTORY = ITEMS / AURAS / BARS / RANKS. Cards: name, picture, one main button, a HIDE/SHOW chip where it applies; a hover/tap tooltip with at most 3 stat bars. No filters, counters, empty slots, prices or unowned tiles. Physique has no GENES tab.
- **Reason:** owner 15 Dec, Powerlifters: "their inventory is simple too, they dont have so many things like our one". The old ITEMS tab mixed 3 lists; AURAS was a shop and collection book; ALTERS/SKINS were dead.
- **Where:** StarterPlayerScripts.InventoryClient (new, replaces TitlesClient), RS.Shared.UI.InvCards, PlayerData INVENTORY_TABS (+Bars, Ranks), StatsClient tabs. Backup: ServerStorage.Backup_InventorySimple15Dec.
- **Checked:** 4 scripts compile; window drawn in Edit at PC and 844x390. Not Play-tested.
- **Don't:** put shop tiles, running boosts or "???" teasers back into the inventory; add filters; show a value twice on a card; rebuild the ALTERS/SKINS tabs unless those features come back on.

## 15 Dec 2026: ranked PvP = FIND MATCH at equal strength; no coin boost on PvP (arm-ladder part 5, v4015)
- **Decision:** FIND MATCH matches are ranked (both strengths = 1); only ranked PvP + fair NPC wins count for MOST WINS; 2x Coins / VIP boost NPC wins only.
- **Reason:** owner-approved monetization review (money session): paid boosts must not decide PvP or daily prizes.
- **Where:** ArmWrestleService (rankedPairs, startMatch, finish coins + ArmWrestleWon payload, FindMatch), ArmLadderClient FIND MATCH line.
- **Don't:** apply BoostService.Coins to PvP; count casual PvP for MOST WINS.

## 15 Dec 2026: arm wrestling = power + timing, judged by the server; no win % (arm-ladder part 3, v3964)
- **Decision:** opponent styles shape the NPC push (same average); legends have 3 phases; the server grades circles (client can only lower); taps x0.6, max 9/s; the window shows MATCH-UP words, not a %; FIND MATCH within +-1 division; the streak grows only vs >= 0.7x power and not the same PvP player within 30 min.
- **Reason:** owner-approved mechanics plan items 7-8 (fairness 5 -> 9): faked circles and autoclickers decided matches, the % didn't match a dice-free match, and the bar just slid one way.
- **Where:** Config.ArmLadder (Styles, StyleFactor, Lines, Odds, Division, TierClearX), ArmWrestleService (PL, hit, tap, startMatch, finish), SocialClient ("Line"), ArmLadderClient (Silver), ArmLadderNpcClient.
- **Checked:** sim of every style x power ratio x tapping; 5 scripts compile; window previewed in Edit. Not Play-tested.
- **Don't:** trust the client's circle grade again; show a win % again; let the streak grow off much weaker players.

## 15 Dec 2026: arm-wrestle pay is flat by tier, x coin boost (arm-ladder part 2, v3954)
- **Decision:** every win 100 + 10 x ceil(rung/5); first win 10x; legend first win 20x; story bosses keep their story coins; all x BoostService.Coins. Room plates: flat dark panel + side tab + state + power bar.
- **Reason:** the money session removed lift cash, so arm wins carry the economy; owner ref Silver's "Rookie Rico" plates.
- **Where:** Config.ArmLadder (every/first/scale), ArmWrestleService finish, ArmLadderNpcClient makePlate/paintPlate.
- **Checked:** Edit only (plates previewed, removed), 6 scripts compile. Not Play-tested.
- **Don't:** go back to the curved 1.085^rung first wins; don't add a gradient or outline to the plate.

## 15 Dec 2026: arm-wrestle ladder = 50 opponents, 5 tiers, story boss ★9 + legend ★10 (arm-ladder, v3950)
- **Decision:** Config.ArmLadder is 50 rungs in 5 tiers of 10: 8 regulars, the tier's story boss at ★9 (Benny ★3), a legend homage at ★10 (ZAZZ, SAM SULKY, ARNIE STRONGEGGER, RONNIE COLDMAN, BARRY WHEELZ last). Fixed coins: every win 15+3×rung, first win 200×1.085^(rung-1) (legend ×4). Progress in stats.armLadderV2 + stats.armLegends; old stats.armLadder mapped by Growth Spurt (+1 step). The ARM WRESTLING window (ArmLadderClient) replaces the small table picker; PLAYERS tab challenges go through ProfileService.SendArmChallenge (the profile card's ACCEPT popup). Each player's next 2 opponents stand at the arm room's tables (client-only, ArmLadderNpcClient).
- **Reason:** owner 15 Dec "also make the arm wrestle ladder like powerlifters"; legends from the owner's gym-bro boss idea; every-win coins stay under the training rate so the ladder isn't a farm.
- **Where:** RS.Shared.Config.ArmLadder; Server.ArmWrestleService (ladder wins, legends, armLosses, Remotes.ArmLadder, Challenge seats the other player at your table); Server.ProfileService (SendArmChallenge); StarterPlayerScripts ArmLadderClient (new), ArmLadderNpcClient (new), SocialClient (small picker hidden for the ladder). Backup: ServerStorage.ArmLadder50_Before15Dec. Preview tool: ServerStorage.Tools.ArmLadderPreview.
- **Checked:** all 6 scripts compile; window drawn in Edit from its own code at PC and 844x390; room opponents placed in Edit (NpcService looks) and removed. Not Play-tested.
- **Don't:** give legends away in migration (they're new content); make FIND MATCH claim "any server" until cross-server matchmaking exists; use Powerlifters' opponent names.

## 15 Dec 2026: the building exterior follows ChatGPT's flagship spec (one-main-gym, v3917)
- Owner: the exterior was "a flat black box". ChatGPT's spec sets the look: architectural concrete pilasters, glass bays, dark standing-seam upper cladding, a raised entrance crown at x -22..22, and a parapet roof with equipment.
- One roof height everywhere (top y 30.6) instead of ChatGPT's 29.5/30 split, so the parapet is one clean line.
- The canopy stops at z 24 and there is no street furniture: the sidewalk is only 4.5 deep, and ChatGPT said not to build into the road.
- Architecture textures are our own procedural maps (Art/Architecture). Machines are left for the Blender remodel.

## 14 Dec 2026: Auras are a tiered RNG roll; exclusives stay apart (aura-roll)
- **Decision:** 10 rollable auras in 5 tiers: Common 60% (Ember, Frost), Rare 26% (Storm, Toxic), Epic 11% (Shadow, Golden), Legendary 2.5% (Metal, Gem), Mythic 0.5% (Elements, Legend). A roll costs 1,000 coins, or 5,000 for x5. Free rolls: 3 to start, +1 per Growth Spurt, and up to 10 back-filled for veterans. Pity: Legendary+ by roll 50, Mythic by roll 300. A dupe pays coins back. Pass, event, limited and leaderboard auras are exclusive and not in the roll. 4 old auras (Human, Stone, Star Silver, Star Gold) are legacy: owners keep them, nobody else sees them. Robux: +3 rolls 49, +10 rolls 149, LUCKY AURAS pass (x2 Legendary/Mythic) 199. These only show where PolicyService allows paid random items.
- **Reason:** owner, 14 Dec: there were far too many auras ("soo sooo much auras"), and the owner asked for an RNG roll with exclusives kept apart. A roll is also a repeatable reward for every spurt. The prices come from the robux-revenue-sim sweep, and the free-roll pacing from the impatient/overstimulated kid sims (94-99.8% of kids finish the free rolls).
- **Where:** Config.Auras (RollTiers/Roll/Legacy/RollPick), AuraService (AuraRoll action, AddRolls), MonetizationService + Config.Monetization, StarterPlayerScripts.AuraRollClient, TitlesClient (ITEMS > AURAS: ROLL button). Note: [[2026-12-14 GYM ARC - Aura Roll (tiered RNG, exclusives apart)]].
- **How it was checked:** RollPick was run 200k times in a server copy: 59.7/25.5/10.9/3.26/0.64%, and pity always hit at 50/300. All scripts compile in Edit. Not Play-tested.

## 10 Dec 2026: The music player is back on phones, glyph only (ui-polish, v3598)
- **Decision:** on narrow screens (under 1000 px) the MUSIC pill shows only its glyph (speaker / mute, label ""), instead of hiding. A tap opens the same player and VOLUME card.
- **Reason:** owner live phone bug: no music player on mobile. The 9 Dec hide (`setEnabled(not narrow())`) was our own check, not TopbarPlus.
- **Where:** StarterPlayerScripts.MusicPlayerClient (refresh + the volume card). Backup: ServerStorage.MusicPhone_Before10Dec.
- **Checked:** compile-checked; no Play test. TopBar.makeRoom keeps the left pills and the tile row apart (it moves TOP / XMAS / SHOW / PASS into MENU; DAILY and SETTINGS never move).
- **Don't:** hide the music pill on phones again. If the row is too full, a ranked tile steps aside into MENU instead.

## 10 Dec 2026: The arm-wrestle match bar always goes away after a match (v3597)
- **Decision:** SocialClient has ONE `teardown()`: live off, TAP / wait / result hidden, the result timer cancelled, the screen off. Three things call it:
  - **A safety check every 0.5 s while the screen is on.** It tears the bar down when:
    - the last State is idle or result and the 4 s result window is over;
    - a countdown or live state got no server update for MaxTime + 15 s;
    - the state is "waiting" for over 3 s while you aren't seated.
  - **CharacterAdded** (reset, death, respawn).
  - The existing result/idle paths, which are unchanged.
- **Reason:** Owner (live, phone): the red YOU / RUBY bar stayed up in the Gem Mine after a match. Two ways a match ends left it on:
  1. **Reset or death mid-match:** ArmWrestleService's CharacterRemoving does `leaveAll(player, true)`, a silent leave with no "idle" sent.
  2. **A story match:** GuiGuard holds the screen during the DEFEATED scene. SocialClient's 4 s timer then set `Enabled = false` on a screen that was already off, which fires nothing. GuiGuard then switched it back on with the stale bar when the scene ended.

  The stuck screen also kept ProximityPrompts off and the camera's min zoom forced.
- **Where:** StarterPlayerScripts.SocialClient: `teardown`, `curState` / `curAt`, the safety loop, CharacterAdded. The server is unchanged.
- **Checked:** Compile check only. Owner tests; no Play test.
- **Don't:** Never trust a single server message to close a HUD screen. Any screen that GuiGuard can hold needs its own "is this still true?" check.

## 10 Dec 2026: the serpent unleashes while lifting, and spam reps never snap it to rest (north-star, v3595)
- **Decision (`Shared.VFX.DragonAura`):**
  - (1) While reps keep coming (one in the last 1.5 s), the serpent stays powered up:
    - steady light glow (3);
    - every 2.5 s a soft unleash: one gold star flash + a ring of 10 star sparks (4 for others near you), never while rearing. That is 0.4 flashes/s.
    - The rep crackle is at most every 0.35 s.
  - (2) Spam fix:
    - `Crit` continues the rear from its current height (it restarted at 0: one-frame drop to the coil + a fast spin back up);
    - `Rep` turns a falling surge back to the same speed instead of restarting it;
    - the awake time only extends. Rest still comes 3 s after the last rep, eased over 0.8 s (MIX_TIME).
- **Reason:** owner's v3593 test: "serpent dragon should unleash aura when player is lifting too"; "when i spam lift on exercise, the serpent dragon teleports back to the resting position then spins again in like 100 millisecond".
- **Checked:** compiles. NOT Play-tested (owner rule).
- **Don't:** reset rearT / surge to their start while one is running. Don't make the unleash per rep (flash rule).

## 10 Dec 2026: Gene spin passes the kid-sim flash rule; STARTER DNA hook; pass + 10-roll ids (fix #8b, ui-polish, v3592)
- **Decision:** the spin's names change in ONE steady white; the only colour is one rarity bloom (Theme.SetGlow) on the final gene.
  - Spin 1 = 2.5 s, spins 2+ = 1.0 s, tick at most every 0.15 s, tap skips.
  - GeneticsClient reads the player attribute StarterDnaRolls (playtime): the first roll auto-spins, then ROLL N MORE / LATER; close clears it.
  - Monetization ids set: XPass_Premium, XPass_Skip1, XPass_Skip5, DnaTokenPack10 (id only).
- **Reason:** kid sims hard-failed rarity-coloured names (>3 flashes/s); founder fix hold #8b.
- **Where:** StarterPlayerScripts.GeneticsClient (vault Art/UIPolish/gene_spin_10dec/GeneticsClient_v2.lua), Config.Monetization. Backups: ServerStorage.GeneScreen_Before10Dec (GeneticsClient_v3585, Monetization_before8b).
- **Checked:** compile-checked; no Play test. Moment: Genetics sets the camera to Scriptable, and UIBus.MomentOn already counts that (MomentBusy calls it), so no new code.
- **Don't:** colour the spinning names per rarity again. Don't set WindowOpen by hand (Kit counts it).

## 10 Dec 2026: PR ATTEMPT moment (plates-vip, batch-3 #7, v3590)
- **Decision:** the first manual PR lift at a newly owned plate tier (2..8) becomes a moment. The camera eases in (FOV x0.84). The card's Reps line reads "LOCK IT OUT! N%". Each tap pushes the bar up in the hands: +0.20 per tap, -0.02/s drain, a 5 s window from the first tap. Full = lockout, then the real rep (the existing NEW PERSONAL RECORD banner, sound, sparkle). Not full = the existing TOO HEAVY drop and "So close!", then a plain lift; nothing is lost.
- **Limits:** once per tier per player (data.prAttemptTiers, lower tiers marked too: at most 7 in the game). At most 1 per 3 min. Never in the first 3 min, under Auto Train / Auto Rep, or in the tutorial. It starts only when UIBus.MomentFree; otherwise it's a plain lift and stays armed.
- **Gate:** UIBus.MomentOn is true while it runs and through its result (UIBus.OwnMomentUntil), so RANK UP, the perfect window, toasts and cards wait.
- **RANK UP fold (kid sims V8):** a rank-up within 3 s of any NEW PR goes into the banner line ("135 LB · RANK X"), with no card and no toast. A first rank keeps the card.
- **Others:** plate tier 4+ sets the lifter's "PRAttempt" attribute. PRAttemptAlertClient toasts "Name is attempting 875 LB!" within 40 studs, at most 1 per 5 min per viewer.
- **Reason:** owner-approved feature. Owner rule 10 Dec, "new features = not always good": no new HUD piece, the one moment gate, staged. The batch-3 kid sims failed the first spec (ungated, RANK UP stacked on it, 71% missed by kids 7 and under) and passed with these fixes. Sim: Calc/pr_attempt_sim.py (98.6% of normal tappers lift it).
- **Where:** new Shared.UI.PRAttempt and StarterPlayerScripts.PRAttemptAlertClient. MachineClient beginRep (1 inline line; it is at the 200-local limit). MachineService action PRAttempt, DataTemplate prAttemptTiers, UIBus.MomentOn (1 line), LiftRankClient foldIntoPR. Patch: Patches/PRAttempt/apply_prattempt.luau. Backup: ServerStorage.PRAttempt_Before10Dec.
- **Checked:** all 7 scripts compile (loadstring); saved v3590. Not Play-tested (owner rule), not published.
- **Don't:** add a meter/bar GUI for it; let it fire on every PR; make a miss cost anything.

## 10 Dec 2026: gene body offsets in MuscleRig (north-star, batch-3 #3, v3586)
- **Decision:** built on dup-systems' Contract fields.
  - Each muscle's shown size x (1 + 0.12 x `GeneById[gene].body[group]` x fill ramp). The ramp runs on the muscle's drawn look: 0 at 10%, full at 55% (6'0"), so it is barely there at GS1 and ~70% by GS4. Body strengths are 0.3-0.8, so +3.6% to +9.6%.
  - `veins` -> 0.25 and `goldVeins` -> 0.30 from GS4 (drawn look >= 38%). The vein channel is geometry only, so the "gold" veins are skin-coloured.
  - `sheen` -> skin and skin-map tint 12% toward #FFF1C9 from GS4 (mean drawn look), repainted by the existing skin-colour check.
  - Gene = Player attribute `Gene` (StyleFrom). MuscleClient re-styles on a change, so a roll snaps the body (ui-polish's spin relies on it).
  - The shoulder frame stays BodyService's `Genetics.ShoulderWidth(frame)`.
- **Reason:** gene rework (founder, owner-approved): width at once, shape with fill, veins/sheen from GS4.
- **Checked:** both scripts compile; Config.Genetics only requires Muscles (no cycle). NOT Play-tested (owner rule).
- **Don't:** stack gene veins over the pump's 0.35 / the monster's 1.0. Don't change a body outside MuscleRig on a roll.

## 10 Dec 2026: Genetics = a spin on your own body; shops sell from anywhere (batch-3 #2, ui-polish, v3585)
- **Decision:** GeneticsClient rewritten (v2).
  - The camera goes to a front 3/4 view of the real character, with no stage and no ViewportFrame. One kit card on the right shows the gene name in its rarity colour, rarity · chance, what the gene gives, the LEGENDARY+ n/60 and MYTHIC n/200 pity bars, the odds, and ROLL / DONE.
  - ROLL is a ~2.5 s name flash that slows down and lands with a pop. Tap or Space skips it; Reduced Motion turns it into a fade.
  - At 0 rolls, ROLL turns into GET ROLLS. Its card shows 1 roll for 8,000 coins and 1 / 3 / 10 for R$, plus "Legendary in N rolls" when 10 or fewer are left. The 10-pack (DnaTokenPack10) stays hidden until it has an id.
  - Shops: the PLATE SHOP / PUMP SHOP MENU tiles open the window in place. PumpShopService.buy no longer checks the counter for the Pump / Coach / Forge shops.
- **Reason:** founder batch-3 #2 and the gene Contract. Owner: "let those shops sell from anywhere".
- **Where:** StarterPlayerScripts.GeneticsClient (vault source: Art/UIPolish/gene_spin_10dec/GeneticsClient_v2.lua), ServerScriptService.Server.PumpShopService.buy, PumpShopClient drawer tiles. Backups: ServerStorage.GeneScreen_Before10Dec.
- **Checked:** compile-checked (loadstring); every Kit/Theme/UIBus/sound name checked to exist. No Play test (owner tests).
- **Don't:** add a ViewportFrame or a 3D stage back. Don't remove the IsOpen / spurt gates, prices, coin checks or rate limit (only the distance check went). The Coconut and Boosts stands still need you at the counter. The Store's teleport links stay.

## 10 Dec 2026: the pump shows veins from Growth Spurt 3 (north-star, batch-2 #8, v3581)
- **Decision:** `MuscleRig.veinFor` also takes the pump's veins:
  - strength = 0.35 x that muscle's pump (0..1: +1/10 per rep, helpers half, fades over 45 s) x a ramp (half at drawn look 30% = the start of GS3, full at 55% = 6'0");
  - none below 30% (GS1-2 bodies are too thin).
  - It is the same vein channel as the mass monster: no new meshes, no attribute.
- **Reason:** owner approved (founder, batch 2).
- **Checked:** compiles. The cap 0.35 is under PUMPED's 0.4 and the monster's 1.0. NOT Play-tested (owner rule).
- **Don't:** raise PUMP_VEIN over VEIN_PUMPED: late-game monster veins must read as more.

## 10 Dec 2026: batch-2 hold #6, small UI fixes + 3 live error loops (ui-polish, v3579)
- **Decision:**
  - **Physique shows your real character:** no ViewportFrame (owner rule: laggy, bad light). Opening the window swings the camera to a front 3/4 view of you (35 degrees, aimed so you stand on the left). The window slides to the right edge. No dim / vignette / blur over you, and the drawn grey figure hides. All restored on close. Not on a machine or during a cutscene. Reduced Motion: no camera swing tween.
  - **STATS labels:** one size step bigger (name Small→Body, number Body→Large), and a darker backing (75%→42% transparent), so they read as labels over the world, not text on the machines behind.
  - **Swap:** MUSCLES is a side button (ColumnIds + HudIcons order 4), STATS moves into the MENU drawer (order 5). The side button count stays the same. Tutorial: the "Tap Muscles" step now points at the side button directly; the STATS step points at MENU with "Open Menu, tap Stats".
  - **Two MENU drawer tiles:** PLATE SHOP goes to Coach Dex's desk (his shop opens on PLATES). PUMP SHOP goes to the boost shop entrance; it is locked, with a toast, until the shop is open for you. Both use the existing 10 s teleports, because the server sells only at the counter.
  - **Growth Spurt "needs" rows:** the red Kit.Tag group label is now plain outlined text in the group's own colour (HudIcons.MuscleGroups).
  - **Live error loops** (~539 + ~539 + ~600 a day): Theme.Overlay fit, the PlateRack refit, the Kit gift-tile size, the Kit modal fitTitle, and the StatsLabels fitAll now run in the Layout step (once per frame, depth 0), not inside size events or chained task.defer.
- **Reason:** MASTER list step 2 (owner), owner swap request, the zero-sales check's client error list.
- **Where:** StatsClient, StatsLabelsClient, SideMenu (ColumnIds), Config.HudIcons (Muscles 4, Stats 5, PlateShop), TutorialClient, PumpShopClient (tiles), ProgressClient (needs rows), Theme (Overlay), Kit (tile, fitTitle), PlateRack (refit). Backups: ServerStorage.Batch2UI6_Before10Dec.
- **Checked:** compile check (loadstring) on every script. No Play (owner rule).
- **Don't:** use a ViewportFrame for the physique; write sizes inside a size / TextBounds event (use Layout.Dirty).

## 10 Dec 2026: front-loaded muscle look + the pump after sets (north-star, v3568)
- **Decision:**
  - (1) `Muscles.LookCurve` = the drawn look at each stage END: GS1 22, GS2 30, GS3 37, GS4 43, GS5 49, 6'0" 55, A5 68, A10 80, A15 89, A20 95, A25 100% (a fresh body 10%).
    - Each stage's slice is climbed by its own EXP share. The spurt step (StepKeep 0.98) only guards the 2% dip.
    - The frame stays k(F) (thin / lanky).
  - (2) THE PUMP (`MuscleRig`):
    - every rep adds 1/10 of a +6% swell to the trained muscles (helpers half), each step rising in 0.3 s;
    - it holds while on the machine (SetTraining) and fades over 45 s after;
    - applied like TITAN's size (`currentShown`);
    - every client sees it: it rides Flash / SetTraining.
- **Reason:** owner: "the muscles grow super super slowly"; the founder chose the numbers.
- **Checked in Studio (fresh Config copy):** the in-stage climb is most of each slice (GS1 10->22, GS2 24->30 ... A10 78->80). Widths <= the old max build at all 31. Worst after/before at a spurt: shoulders 0.985, depth 0.980, arms 0.968, legs 0.971. Compiles. NOT Play-tested (owner rule).
- **Don't:** make the pump a stat, or replicate a new attribute for it: the rep pulse already reaches every client.

## 10 Dec 2026: The top bar stays on during story arm-wrestle matches (v3566)
- **Decision:** During a story match, StoryClient's `hideHud` now leaves these on:
  - TopbarPlus's `Topbar*` screens (EXP pill, music);
  - our `TopTiles` row (TOP, PASS, DAILY, SETTINGS).

  This uses a new `TopBar = true` keep flag. The rest of the HUD still steps away for the match, as on a machine.
- **Reason:** Owner: "while arm wrestling, the top bar shouldnt disappear". The match's `hideHud` (StoryClient startMatch) switched off every ScreenGui except the match's own. Normal table matches (SocialClient) hide no screens.
- **Where:** StarterPlayerScripts.StoryClient, `hideHud` (the TopBar flag) and the startMatch call.
- **Checked:** Compile check only. Owner tests himself; no Play test.
- **Don't:** Never give a full-screen hide sweep that can run during gameplay without the TopBar keep flag.

## 10 Dec 2026: the player list opens while seated (ui-polish, v3564)
- **Decision:** Leaderboard is out of GuiGuard's LIFT_ASIDE. Sitting on a machine closes the list once (LeaderboardClient watches OnMachine); after that, Tab and the top-bar Players pill open and close it as usual, over the weight picker if it's there.
- **Reason:** owner: "i cant open leaderstats when im in an exercise". Cause: GuiGuard's lift rule put the Leaderboard screen aside while OnMachine and its Enabled watcher switched it straight back off every time Tab or the pill turned it on.
- **Where:** ReplicatedFirst.GuiGuard (LIFT_ASIDE), StarterPlayerScripts.LeaderboardClient (OnMachine → setOpen(false)). Backup: ServerStorage.PlayerListSeated_Before10Dec.
- **Checked:** compile check only (no Play, owner rule). The rest of LIFT_ASIDE is unchanged.
- **Don't:** put a toggle window the player opens on purpose back into LIFT_ASIDE.

## 10 Dec 2026: Store AURAS tab: the red square becomes the red "!" chip (ui-polish, v3559)
- **Decision:** The small red square between the flame icon and AURAS was the "a LIMITED aura is on sale" marker: a 10 px kit tile in the red gradient, parented to the icon. Replaced with the game's red "!" chip (the side menu / NEWS one: filled red circle, dark rim, white "!", 15 px) on the tab's top-right corner, in a Folder so the tab layout ignores it. It shows only while a limited aura is on sale and not yet owned, as before. No other Store tab had one.
- **Reason:** owner: "remove this red thing in the store". A bare red square reads as a bug, not a notice.
- **Where:** StarterPlayerScripts.StoreClient (tab icons block, LimitedDot). Backup: ServerStorage.StoreRedSquare_Before10Dec.
- **Checked:** compile check only (no Play, owner rule).
- **Don't:** draw a notice dot as a plain tile/square, or put it between a tab's icon and its word.

## 10 Dec 2026: stand head 1.4x (serpent size pinned), North Star path ring off, serpent turns slowly (north-star, v3558)
- **Decision:**
  - (1) Stand Mannequin head is x1.4 of the original (1.842 wide; was x2.109), with Pal Hair and the ClassicHead (Know-It-All Grin) refitted.
    - The serpent sizes itself from the head height, so the Head carries `DragonHeadH` = 2.791 (the old height) and DragonAura's measure reads it.
    - The stand/preview serpent stays exactly as big as the owner liked it.
  - (2) `NorthStarFX.ShowPath = false`: the PATH ring (16 beams with the stardust ribbon + gold core line, tilted round the head) is not built: stand, preview, wearers. Stars, star trails, spiral, sparkles, serpent and gauntlets stay.
  - (3) DragonAura's anchor yaw:
    - tau 0.12 -> 0.5 s, at most 180 deg/s, shortest way round;
    - yawOf has a band (lying in < 0.3, out > 0.45);
    - the camera dip uses the anchor's yaw.
- **Reason:**
  - Owner: "he have giant head now"; "i like how big the north star serpent is now".
  - Owner circled the band: "that thing that goes around the character look ugly".
  - Owner: "the serpent dragon is turning like 45 degrees everytime and maybe even 3 times in a single second": Roblox snaps the facing in 45-degree steps on key changes and the coil followed in 0.12 s.
- **Where:** `workspace.Gym.NorthStarStand.Mannequin` (Head, ClassicHead, Pal Hair, HeadFit), `Shared.VFX.NorthStarFX`, `Shared.VFX.DragonAura`.
- **Checked:** compiles; the feet are unchanged. NOT Play-tested (owner rule).
- **Don't:** size the serpent from a stand head without pinning DragonHeadH. Don't turn the path ring back on without the owner.

## 10 Dec 2026: spurt steps allow a 2% torso dip (founder: middle way) (north-star, v3557)
- **Decision:** `Muscles.StepKeep = 0.98`. The F step at a spurt / alter keeps the torso's girth / height at >= 98% of before; the limbs are not held.
- **Reason:** with no dip allowed (v3554) the full look came at ~A17, and the owner's first complaint was "looks very jacked quickly".
- **Checked in Studio:**
  - The drawn look at stage start: GS1 16% (curve 10%), 6'0" 28% (25%), A5 40%, A10 60%, A15 80%, A20 90%, full at A25.
  - Widths <= the old max build at all 31 stages.
  - Worst after/before at a spurt: shoulders 0.985, depth 0.980, arms 0.967, legs 0.971.
  - Compiles. Not Play-tested (owner rule).
  - 3% would give the curve exactly (GS1 10%).
- **Don't:** set StepKeep back to 1 (full look at A17).

## 10 Dec 2026: wide early body fixed (k by F + spurt steps), Store safe exit, stand head 2.1x + classic face (north-star, v3554)
- **Decision:**
  - (1) `BodyService.WidthFactors` for players before Alter 25: f = 1 + k(F)(s - 1) + the monster part. k is blended Skinny -> Maxed by the drawn share F = `Muscles.DrawShare(x)`.
    - F follows `Muscles.DrawKnots`: at each spurt / alter, F steps up just enough that the TORSO's visible girth / height (frame x stage-mesh girth / height; shoulders + chest depth) is not lower right after than right before.
    - Within a stage F climbs at least half the curve's own climb. A25 = 1.
    - The drawn muscle looks use the same DrawShare.
  - (2) `LimitedShop` safe exit (11 edits, `Art/LimitedShop/safe_exit_10dec`).
  - (3) Stand Mannequin:
    - the head is x2.109 (1.316 -> 2.775 wide), so the shoulder span (6.66, muscle meshes on) is 2.4x the head;
    - head attachments, OriginalSize and Pal Hair (re-fitted by HairAttachment) scaled with it;
    - a `ClassicHead` (SpecialMesh Head) with the Roblox "Know-It-All Grin" face (rbxassetid://26424652) is welded over the hidden dynamic head (NpcService.ClassicFace's way).
- **Reason:**
  - Owner: "why am i so wide while i have 29.3k xp only". v3535's s x R / M from the 4'0" ratio widened every region with the full height.
  - Founder: no ratio dip at a spurt.
  - Owner: "im stuck as this guy" (the preview held the camera).
  - Owner: "the guy face should be another face ... or is his head just small?" (shoulders were 5.06x the head).
- **Where:** `Config.Muscles` (MeshGirth, FrameWidth, GirthRatio, StageHeights, StepRegions, DrawKnots, DrawShare), `BodyService.WidthFactors`, `Shared.UI.LimitedShop`, `workspace.Gym.NorthStarStand.Mannequin` (Head, ClassicHead, Pal Hair, attribute HeadFit).
- **Checked:**
  - All 4 scripts compile. DrawShare runs from a fresh Config copy.
  - Widths <= the old max build at all 31 stages.
  - Worst ratio after/before at a spurt: shoulders 0.9992, depth 0.9962 (only once F is capped at 1, A17+), arms 0.9825, legs 0.9946.
  - NOT Play-tested (owner rule).
- **Cost of the steps:** the drawn look runs ahead of the founder's curve: GS1 23% (10%), 6'0" 54% (25%), A5 66% (40%), A10 81% (60%); full look by ~A17 instead of A25. `Muscles.StepRegions = {}` turns the steps off (curve exact, 3-7% ratio dips at spurts).
- **Don't:** go back to s x R / M. Don't hold the limbs' ratio with F steps: it pushes the full look to ~A12.

## 10 Dec 2026: North Star stand viewer look switched OFF (north-star, v3552, URGENT)
- **Decision:** `AuraStandClient` has the flag `VIEWER_LOOK = false`. With it off, the stand doesn't dress as the viewer and doesn't hook the viewer's character or attributes. The fixed body is back to its own hair, skin and face. The serpent smoothing and the 60% waist (v3550) stay.
- **Reason:** owner on v3551: "found a bug, im stuck as this guy" (his hair on the giant stand body, can't get out).
- **Cause (offline read, not Play-confirmed):**
  - The 10 Dec code only cloned accessories ONTO the stand Mannequin; it never moved, welded or re-parented anything on the player.
  - BUT the stand's prompt opens the Store, and `LimitedShop.avatarCopy` clones that Mannequin (now wearing the viewer's hair) as the preview body.
  - The preview then takes over the camera (Scriptable, framed on the copy, dark studio lighting).
  - So "me as the big black-shirt guy, can't get out" fits the preview stage that did not close or restore its camera. The likely trigger is an error in showOnStage / frameCamera / the RenderStepped pose on the new body: the copy has the viewer's accessories with double welds (our WeldConstraint + the Humanoid's auto AccessoryWeld).
- **Where:** `StarterPlayerScripts.AuraStandClient` (VIEWER_LOOK), `Shared.UI.LimitedShop` (avatarCopy line 200, showOnStage 786, restoreCamera 859).
- **Checked:** compiles; saved v3552. NOT Play-tested (owner rule).
- **Don't:**
  - Turn VIEWER_LOOK on again as it is. Rebuild it as a pure appearance-data clone made in its own model, and keep the shop preview's source separate from the stand.
  - Leave a camera takeover without a pcall-protected restore.

## 10 Dec 2026: North Star serpent rides a smoothed anchor; the stand wears YOUR look (north-star, v3550)
- **Decision:**
  - DragonAura places the coil on a smoothed root anchor (Y tau 0.25 s, XZ 0.05 s, yaw 0.12 s; snaps on show / spawn / > 12 studs) instead of the root's raw frame.
  - The FixedBody stand Mannequin is dressed on each client as the viewer: their skin (body and muscle style), face decal and head accessories (hair, hats, face items), scaled by the head ratio. It is rebuilt on appearance, skin or accessory changes. The fixed max build stays.
  - The stand's hips factor goes 1.528 -> 1.390 (waist ~60% of the shoulders).
- **Reason:** owner: "north star serpent ... sometimes goes up and down very quickly". The coil lives in root space, so every quick root move (rep / seat snap, jump, landing, replicated root) moved it in one frame. Owner: "the display character should use the player's character so client sided". Founder: waist 66% -> 60%.
- **Where:**
  - `Shared.VFX.DragonAura` (anchorCF, place(r, h), setVisible resets the anchor).
  - `StarterPlayerScripts.AuraStandClient` (viewerSkin, dressViewer, DressedSkin rebuild, redress hooks).
  - `workspace.Gym.NorthStarStand.Mannequin` widths.
  - Vault: `GYM ARC/Art/NorthStar/serpent_and_stand_10dec/`.
- **Checked:** both scripts compile. The LowerTorso is 2.777 -> 2.526 wide with the feet unchanged. NOT Play-tested (owner rule).
- **Don't:** go back to placing the coil with the raw root frame. Don't let the stand copy body (WrapLayer) items or the viewer's height: the build stays fixed.

## 10 Dec 2026: Power-Lifters-style seated HUD details (ui-polish, v3549)
- **Decision:** One small hand-made detail per piece, built from the founder-approved mock (Art/UIPolish/pl_details_10dec/) with its 3 fixes.
  - **Plate rows:** a small real plate picture at the left (PlateArt.ImageFor, our own render). It has a clear edge so it never melts into a same-colour row: a darker copy of the same picture just behind it (the rim) and a tight dark shadow. The weight is centred in the room left. "x2" has its own fixed slot at the right edge, 30% of the row vs the weight's 42%. Locked rows show the kit lock and one plain "need" line (as before) instead of the picture. BAR FULL greys the picture.
  - **Best:** the kit's star in front of the word, centred as one group, dropped if it doesn't fit.
  - **Stamina bar:** the kit gloss overlay as a soft top shine (no notches: founder, they read as a ruler on phones).
  - **Coins:** a rise counts up over 0.3 s with a quiet TabTick (35%).
  - **Readout:** adding plates counts the LB up (0.25 s); a personal record (UIBus.PersonalRecord) shows a gold "NEW PR" in front of the LB for 2 s (TOO HEAVY keeps its red word otherwise; one word at a time).
  - **Reduced Motion:** no count-ups (the numbers jump).
- **Reason:** owner: "add some details to make the GUIs that we took from powerlifters look better ... make sure it doesnt look ai generated or awful".
- **Where:** ReplicatedStorage.Shared.UI.PlateRack (makeRow: Art / ArtRim / ArtShadow, relabel layout, count slot, nudge homes re-read at rest; LoadBestRow star), MachineHud (readout lbState: count-up + NEW PR; LiftCard: gloss overlay, coin count-up). Backups: ServerStorage.PLDetails_Before10Dec.
- **Checked:** compile check (loadstring) on both. No Play (owner rule).
- **Don't:** add the 10% notches back; put "x2" back inside the weight's text box; draw rings around the plate picture.

## 10 Dec 2026: the top-left NEXT card is back (seated + walking); the top-bar coins pill opens the Store on COINS (ui-polish, v3544)
- **Decision:** The top-left Growth Spurt / Alter card ("NEXT: IRON · 62%", its bar and "Needs ...") shows again. Seated: always (as before 9 Dec). Walking: whenever the right column isn't showing the same goal card, so there's always one NEXT card on screen and never two. The side buttons start under it (SideMenu: walking and seated). The top-bar coins pill is a button now: TopbarPlus' own hover / press / gamepad selection, a click, and the Store opens on its COINS tab (like the stamina card's green +).
- **Reason:** owner (live v3532): "the top left growth spurt or alter thing that says like NEXT: IRON thing is not there"; "make it so that when they click on coins on topbar, it leads them to the store coins section".
- **Cause:** 9 Dec v2-A (GuiGuard LIFT_ASIDE, "machine UI right side only") put SpurtStrip in the list of screens hidden while lifting. The strip only ever turns on while seated, so it never showed. Walking, the same goal lives in the right column, which shows one card at a time, and Grow has the lowest priority (10, under Daily 50 / Coach 20 / Legend 40), so walking it was outranked most of the time.
- **Where:** ReplicatedFirst.GuiGuard (SpurtStrip out of LIFT_ASIDE), ProgressClient (stripGui.Enabled: seated or right card not showing; refresh on the slot / gui changes), SideMenu (topLimit under the strip + relayout on its Enabled), TopBarClient (coins unlock + selected -> UIBus.OpenShop "Coins"). Backups: ServerStorage.NextCard_Before10Dec.
- **Checked:** compile check (loadstring) on all 4. No Play (owner rule). The strip shows % and needs, no EXP number, so the EXP-bank total doesn't apply there.
- **Don't:** put SpurtStrip back in LIFT_ASIDE; show the strip AND the right-column Grow card at once.

## 10 Dec 2026: ONE GUI scale for every resolution (owner's PC = reference) + AUTO TRAIN above the stamina card (ui-polish, v3536)
- **Decision:** Kit.ScaleFor is the one rule every Kit.Root screen, window (Kit.Modal), FitPopup and the leaderboard use. PC-size screens (short side 700+) draw at the owner's PC look: 600 kit units on the short side, 1067 across (2560x1440 = 2.4, 1080p = 1.8, 4K = 3.6). Phones (short side under 500, the phone layout) keep the phone pass (390 / 844 units); 500..700 blends the two. The old 2.4 cap is gone. Popups and the leaderboard use a fixed reference (Kit.OldPc1080) instead of "ScaleFor(1920x1080)", so they follow the same rule. AUTO TRAIN now sits right above the bottom-left stamina card at the card's width (a kit Quiet button). The side column reserves room for it. Its right side is left free for the machine rework's phone STOP.
- **Reason:** owner on a laptop: "the resolution is different so the GUI looks different. i told u to make every GUI look same even on different resolutions" + "i think autotrain should be on top of the stamina frame". Cause: the 2.4 cap. The owner's 2560x1440 PC was capped (HUD = 79% of the width), while a 1080p laptop drew at 2.275 (100% of the width), so everything looked about a quarter bigger there.
- **Where:** ReplicatedStorage.Shared.UI.Kit (ScaleFor, PcShort/PcWide/PhoneShort/BlendTo, OldPc1080, PopupRef), LeaderboardClient (REF), MachineHud (placePanel: AUTO TRAIN above the card, SetReserve). Backups: ServerStorage.OneScale_Before10Dec.
- **Checked:** compile check (loadstring) on all 3. ScaleFor table: 844x390 1.00 (as before), 667x375 0.80, 1280x720 1.20, 1920x1080 1.80, 2560x1440 2.40, 3840x2160 3.60; every 16:9 PC = 1067 units across. No Play test (owner rule).
- **Not covered:** Roblox's own top bar (and TopbarPlus pills) stay Roblox's fixed size; our tile row only fits its height. Older screens with their own raw-px UIScales outside Kit.Root were not all audited one by one. The Studio window (1354x801) now draws the HUD at 1.27 (was 1.60), i.e. as on the owner's full-screen PC.
- **Don't:** clamp the scale at a max again (it brings back the laptop-vs-PC difference); base a size on ScaleFor(1920x1080).

## 10 Dec 2026: slower muscle look, proportions kept at every spurt (north-star, v3535)
- **Decision:** a player's DRAWN look follows the whole journey: x = stages done (GS1..6, then 6 + alters) + this stage's EXP / goal. F(x) runs 0 / GS1 10% / GS5 20% / GS6 25% / A5 40% / A10 60% / A15 80% / A20 90% / A25 100%; past a goal, F x LookG (monster as before); Alter 25+ done = today's look exactly. Widths are proportions: girth/height R(x) = 1 + (R_top - 1) F(x), width = s x R / M(g) (M = stage mesh girth from Config.BodyStages) + today's monster widening. At Alter 25 the widths are today's exactly.
- **Reason:** owner: "rn people muscles look very jacked quickly" (every stage ended at the full aesthetic look, with a 0.65 floor forever after 6'0"), and "height can make ur muscles look longer = look smaller" (widths 1 + k(s-1), k < 1, made every spurt thinner: shoulders 1.34 -> 1.18 at GS2).
- **Where:** Config.Muscles (LookCurve, CurveShare, StagesDone, CurveX, DrawLooksFromLevels); BodyService.PublishData (Players only) + WidthFactors (girthAt; NPCs with fullLegs keep today's); MuscleClient.myTargets. Stats, posing, arm wrestling and boards untouched. Plan + tables: `GYM ARC/2026-12-10 Slower muscle look.md`.
- **Checked:** all three compile; Muscles numbers in Studio: GS1 goal 0.100, GS6 0.250, A5 0.400, A25 past goal 2.083 = today. Ratio after a spurt = before, width up, on all 31 steps (script). NOT Play-tested (owner rule).
- **Don't:** use DrawLooksFromLevels for stats; re-add a look floor to the drawing (x never goes back, so a spurt can't shrink the body).

## 10 Dec 2026: the top bar stays while seated; POSING SHOW tile removed from the top bar (ui-polish, v3531)
- **Decision:** While seated the whole top bar stays as when walking: EXP/strength pill, music, TOP, XMAS, PASS, DAILY, SETTINGS. Only the coins pill hides (the seated card shows coins). The POSING SHOW ("posing stage") tile is gone from the top bar for good. The stage in the world stays; players join by standing on it (the server enters everyone on the stage when a show starts).
- **Reason:** owner: "when i go on a machine ... my topbar ... disappear. also we should remove posing stage from the topbar".
- **Where:** ReplicatedFirst.GuiGuard (TopTiles out of LIFT_ASIDE), TopBarClient (no level:setEnabled(not seated)), MusicPlayerClient (no seated hide), PosingCompClient (showTile = stand-in, no TopBar.AddPill). Backups: ServerStorage.TopBarSeated_Before10Dec.
- **Checked:** compile check (loadstring) on all 4, console clean. No Play test (owner rule).
- **Lost with the tile:** the far-away tap-to-join teleport and the next-show countdown / "your posing stats" toast. Walking onto the stage still enters you.
- **Don't:** add seated hides to the top bar again (undoes the 9 Dec Mock B/C removal).

## 10 Dec 2026: seated HUD feel: reps pop, low-stamina red pulse + empty shake, plate pick tick + nudge (ui-polish, v3527)
- **Decision:** (1) Each new rep pops "N Reps" (UIScale 1 -> 1.15 -> 1, 0.04 + 0.08 s, ease out). The label is anchored at its right edge, so nothing shifts, and a new rep cancels and restarts the pop (never stacks or drifts). (2) Stamina under 25% (or recovering) tweens the bar fill from cyan to red (#E8463C) and pulses its transparency 0-0.32 at 1 Hz; above 25% it's cyan again. Running out shakes the card once (±3 px, 0.2 s). It fires when the server starts recovering (it refuses a rep under its cost, so the bar can stop just above 0) or on a real 0. Text sizes never change. (3) A plate pick plays the kit's TabTick at 60% volume and nudges the row (UIScale 1 -> 1.06 -> 1 plus a 3 px slide left and back, ~0.1 s, restartable). The row's dark base is now a child ("Base") because the list layout owns the row's own Position; the children slide. Reduced Motion (Theme.ReducedMotion): no pop, pulse, shake or nudge (colours and sound stay). Also: the Remove / Best words use one fixed TextSize (TextScaled drew "Best" smaller).
- **Reason:** owner: "yes yes i want these" (founder's 3 details).
- **Where:** ReplicatedStorage.Shared.UI MachineHud (readout pop, LiftCard FX + Heartbeat pulse), PlateRack (makeRow: Base child, doNudge; change(): TabTick volume 0.6; setLabel). Backups: ServerStorage.HudDetails_Before10Dec.
- **Checked:** Play, fresh temp profile, PC: 20 fast clicks (100 ms) peaked at 1.15 and returned to 1, right edge and centre Y unchanged; low stamina (client-side max 600) = red + pulse 0..0.32; recovering on = shake + red, back to cyan once full; 5 / 10 / 25 / 45 each nudged 1.06 / -3 px and settled at 0 / 1; plate taps never rep; LOAD BEST ("Best") seen live for the first time and works (loads 45 LB, hides, Remove reads "Remove Weight" again). 844x390 layout OK. No console errors. Shots: `Art/UIPolish/pl_bottom_card_10dec/v3_*.jpg`. Not tested: real touch, a real drain to 0 (the command bar can't reach the live stamina; the shake was triggered via StaminaRecovering).
- **Don't:** animate the row's own Position (the list layout overrides it); pop the reps from a left/top anchor (it shifts).

## 10 Dec 2026: seated HUD on phones: whole plate rows, Reps/LB own space, side buttons 2-wide at full size (ui-polish, v3524)
- **Decision:** (1) The plate list never shows a half row. The box holds whole rows only, and the rest scroll. Its bottom pad = the row gap, so the next row starts exactly at the edge. Phone rows go down to 36 px, with 8 px padding and 7 px gaps. On phones the list starts right under Roblox's top bar: 4 rows at 844x390 and 780x360, 5 at 667x375, 5 on PC. (2) "0 Reps / 315 LB" has its own space 12 px under the list, a bit smaller on phones (23 vs 27). (3) While seated, if the side column would have to shrink above the card, it becomes a 2-wide grid (SHOP TRAINERS / ITEMS STATS / MENU) at its normal size. SHOP's DEAL tag sits centred on its tile's top edge there, so it never covers TRAINERS, and the MENU drawer opens beside the grid. (4) The coins on the card are big (TextScaled, 27 high).
- **Reason:** founder on the v3523 sheet: plate rows cut mid-text on phones, the readout on the list's edge, side buttons tiny/overlapping, coins tiny. Also: Studio's TestPhoneSize draws the phone as the TOP part of the window (844x390 = top 625 px of 1354x801; 667x375 = top 761 px). Judge phone shots only inside that frame.
- **Where:** ReplicatedStorage.Shared.UI PlateRack (PL block in place()), MachineHud (readout size by LayoutMode), SideMenu (layout(): 2-wide grid while seated, DealTag, drawer X).
- **Checked:** Play with a full save (all 5 side tiles) at PC, 844x390, 667x375 and 780x360: whole rows only, nothing overlaps, ≥ 8 px gaps. 3 clicks = 3 reps, stamina and coins live, no console errors. Sheet: `Art/UIPolish/pl_bottom_card_10dec/01_phone_fixes_before_after.jpg`. A fresh player still sees only SHOP / STATS / MENU (SideMenu.HideLocked, decided earlier). Real touch not tested.
- **Don't:** bring back the peeking half row; shrink the side tiles below their normal size while a 2-wide grid fits.

## 10 Dec 2026: seated HUD = Power Lifters' bottom-left card + "0 Reps / 85 LB" text + LOAD BEST in the plate list (ui-polish, v3523)
- **Decision:** while seated, ONE dark rounded card bottom-left (`MachineHud` LiftCard 204x104: "Stamina" caption, thick cyan bar with a bolt and "108 / 108" inside, coin + big gold amount + green "+" that opens Shop > Coins). The old weight card (machine name, BOOST, LOAD BEST, TOO HEAVY) and the bottom stamina panel are hidden while seated (`HudBottom.SetBarHidden`), and so is the top-bar coins pill (TopBarClient). Reps and weight are plain big white text bottom-right under the plate list ("0 Reps" over "45 LB", a small red TOO HEAVY beside the LB only when true). LOAD BEST is a green button beside Remove at the top of the plate list (only when a better weight is ready). The Remove text never wraps ("Remove Weight", or "Remove" when it doesn't fit). The side column keeps room above the card (`SideMenu.SetReserve`, scales evenly if short). The PUMP line sits on top of the card.
- **Reason:** owner on the v3514 phone shot ("crowded" bottom-left), then: "do like power lifters bottom left card".
- **Where:** ReplicatedStorage.Shared.UI MachineHud, PlateRack, SideMenu, HudBottom; StarterPlayerScripts.TopBarClient. Backups: ServerStorage.PLCard_Before10Dec.
- **Checked:** Play on PC, 844x390, 667x375 and 780x360: column, card and list never touch; a click reps (readout counts), coins update live, "+" opens the Coins tab without a rep, no console errors. Sheet: `Art/UIPolish/pl_bottom_card_10dec/00_before_after_vs_PL.jpg`. Real touch taps not tested (Studio sends mouse clicks). LOAD BEST in the list not seen live (a fresh player has no better weight).
- **Don't:** bring back the machine name, BOOST line or LOAD BEST on the card; don't show coins twice while seated.

## 10 Dec 2026: plate list like Power Lifters + NO REP BUTTON (tap anywhere) (ui-polish, v3514)
- **Decision:** (1) The seated right side = a short plain red "Remove Weight" button, a 10 px gap, then ONE dark container (#141414 at 85%, 10 px corners, thin dark edge, 3 px grey scrollbar, 11 px padding, 9 px row gaps). Rows: flat plate colours (5 LB #D9D9D9 with dark text, 10 #1FA34A, 25 #E8C51A, 45 #1E6FD9, dark plates #3A3A3A), 6 px corners, a faint top-to-bottom shade (top +8%, bottom -10%) and a darker 2 px bottom edge, no gloss or shine band, no plate art; the weight centred in upright Montserrat ExtraBold white with a thin dark stroke, "x2" small at the right edge. Locked = #262626 + small gold lock + muted gold "100 LB / 5.29K EXP". Selected = white 2 px outline + three faint white rings (soft glow), NOT Theme.SetGlow (its 4 px half-clear stroke read as a thick grey double frame). Rows ~20% taller (53 PC, never under 40 real px on phones); Remove Weight text ~80% of the row text (two lines on a narrow phone). (2) The REP button is gone (hidden, kept as the unseen anchor for placing): a click / tap on open screen is a rep; HUD taps are processed and never rep; touch reps on release only when under 0.25 s and 12 px (drags turn the camera, a held finger never repeats); a full PUMP bar makes the next tap PUMPED; "TAP TO PUMP!" / "PUMPED x2 · Ns" + the thin gold bar sit right above the bottom-left box and the box glows. Space no longer pumps (Space = leave). The POWER RING is off (it closed onto REP). Tutorial / hints say "Tap anywhere to lift!"; the tutorial tap hand taps the lifter. On phones the list's bottom-right is REP's old spot = right above Roblox's jump button.
- **Reason:** owner via founder: Power Lifters' list "look good while being clean"; ours "compact and ugly ... gets mixed up with the plates and remove button ... colors arent good"; "i dont think we need rep button ... u dont need to directly press the rep button". Founder checked the before/after crops and asked for the 4 tweaks (no grey ring, subtle shade + bottom edge, bigger Remove text, x2 off-centre fix).
- **Where:** ReplicatedStorage.Shared.UI.PlateRack (PL table, build, makeRow, place), UI.MachineHud (REP hidden, pump line on the box), StarterPlayerScripts.MachineClient (tap input, PowerRing not bound, Space off the pump), TutorialTapsClient, Config.Onboarding. Backups: ServerStorage.NoRep_Before10Dec. Shots: `GYM ARC/Art/UIPolish/pl_plate_list_10dec/`.
- **Checked:** Play PC: 8 tutorial reps by clicking floor; a plate click changes weight, 0 reps; full bar + one click = PUMPED x2 7s; PC / 844 / 667 layouts; no console errors. NOT checked: real touch taps / drags (Studio sends mouse clicks in phone emulation).
- **Don't:** bring back a REP button or a code-drawn glossy plate pill; use Theme.SetGlow on these rows; let Space pump; put the plate list over the jump button.

## 10 Dec 2026: RECORD LIFT removed; on-machine HUD like Power Lifters: box bottom-left, no STOP, side buttons on (ui-polish, v3511)
- **Decision:** (1) RECORD LIFT (MAX OUT) is gone with the LIFT-OFF event it ran: MaxOutService no longer starts (Main), MaxOutClient + MaxOutWorldClient are disabled, no "+% RECORD LIFT" on the TITAN boost text or the alter card. Saved maxOut records stay (LiftRanks still counts them). Christmas Pass quests keep their ids: LiftOff1 = "Win 2 arm wrestles", LiftOffTop3 = "Do 1,000 reps". The NEW PR banner and the Powerlifting Gym records are separate and stay. (2) Seated HUD: weight card + stamina bar = one box BOTTOM-LEFT (card on top), under the side buttons; when the side column leaves no room (phones), right beside it, bottom on the screen edge. STOP is gone: jump (Space / the touch jump button) or walking (joystick / WASD held 0.2 s, not in the first 0.8 s) leaves; the joystick and the jump button stay on while seated (JumpButtonClient disabled, JoystickClient keeps controls on); REP sits just above a shown jump button. Side buttons stay while seated (SideMenu.folded = window only; lifting still counts as busy for pop-ups). Tutorial "Tap STOP, then ..." lines now say "Jump to leave, then ...", no STOP arrow. Right side = plate list (+ REMOVE) + REP only; on PC the list runs from under the top bar down to REP. On phones the card lets touches through (Interactable off) so it never catches the joystick.
- **Reason:** owner live v3506: "we should remove record lift feature"; owner HUD list via the founder: card + stamina bottom-left like Power Lifters' stamina/cash box, remove STOP (jump / walk away like Power Lifters), keep the side buttons while seated.
- **Where:** ServerScriptService.Main; StarterPlayerScripts: MaxOutClient, MaxOutWorldClient (disabled), JumpButtonClient (disabled), JoystickClient, MachineClient (walk-away leave), TutorialClient, ProgressClient, OfferClient untouched; ReplicatedStorage.Shared: UI.MachineHud (placePanel box, measure REP above jump, STOP hidden, PanelHidden left), UI.PlateRack (PC listTop), UI.SideMenu, Config.Onboarding, Config.XmasPass, Config.Boosts. Backups: ServerStorage.RecordLift_Before10Dec, ServerStorage.HudLeft_Before10Dec. Shots: `GYM ARC/Art/UIPolish/hud_left_10dec/` (00_hud_left_sheet.jpg).
- **Checked:** Play, FreshPlayer, Flat Bench: PC 1354x801 box under MENU, 20 px off the bottom; 844x390 + 667x375 box beside the side buttons, bottom on the edge, clear of the lifter's body; W held leaves, Space leaves; no RECORD LIFT button, no console errors. Not checked on a real phone: the jump button + joystick showing while seated (Studio's TestPhoneSize draws no touch controls).
- **Don't:** bring back STOP or hide the joystick / jump button on machines (overrules the 4 Dec + 6 Dec owner rules in JumpButtonClient / JoystickClient); re-enable MaxOutService without the owner; on a phone, put the box over the lifter (it goes beside the side column instead).

## 10 Dec 2026: plate-row look: 3 mocks for the owner (ui-polish, not built)
- **Decision:** none yet: owner picks from `GYM ARC/Art/UIPolish/plate_rows_mocks_10dec/00_plate_rows_options_sheet.jpg` (1 plate discs, 2 dark glass rows with a thin plate-colour edge, 3 Power Lifters flat rows), all upright text at today's size, REMOVE as a quiet glass button.
- **Reason:** owner live v3506: "the plate buttons are so ugly".
- **Where:** mocks were drawn client-side in Play (nothing saved); the builder is in the session scratchpad.
- **Don't:** build one before the owner picks.

## 9 Dec 2026: MOCK C phone pass: slim plate list, one top card while lifting, HUD off on every stand-up (ui-polish, v3506)
- **Decision:** on phones the plate list is 88 real px wide (was REP-wide slabs); the plate art is smaller (74% of the row) and sits on a dark inset disc on every row (PC too); a phone row's "x2" sits under the plate's corner so the weight keeps its size. While lifting, only rewards / answers to your own tap / lock reasons / the tutorial's own toasts show; plain news (an NPC arriving, "X is in the gym") waits in line until you get off. No toast while the hint band shows (unless it answers your tap). MachineClient turns its HUD off whenever something turns it on while you are not on a machine.
- **Reason:** founder on the v3505 sheet: phone rows covered the bar's right sleeve and the lifter's arm (limit 96 px at 844, 90 at 667); plate art faint on its own colour; 844 showed the REP hint + "BRODY PUMPKINS IS IN THE GYM" at once. The chooser oddity: the tutorial's "What will you train next?" pick hides every gui and on close turns back on every one that was showing, the seated HUD too, after the set had already stood you up.
- **Where:** ReplicatedStorage.Shared.UI.PlateRack (makeRow Disc, place: phone rowW + row inner sizes), Notify (run loop gate), StarterPlayerScripts.MachineClient (gui Enabled guard). Shots: `GYM ARC/Art/UIPolish/mock_c_build_9dec/phone_pass/` (00_before_after_phone_pass.jpg).
- **Checked:** Play, FreshPlayer, NO forced tutorial: real first bench set (8 REP taps) > chooser > timed out: HUD off, pills + side menu back. 844: list 88 px, right sleeve visible. 667: rows 88 x 38.4 px, 24 px under the last row. Server-fired LegendArrived while seated: no toast; after STOP it showed.
- **Don't:** widen the phone list back to REP's width; let a plain toast in while seated; enable MachineHud from outside MachineClient without `current`. Off a machine the toast still stacks under the next-step line (pre-existing design, not changed).

## 9 Dec 2026: On-machine HUD = MOCK C, one right column + slim plate list (ui-polish, v3505)
- **Decision:** while lifting, ONE right column: weight card ("12 REPS · 565 LB" + the GROWTH/BOOST line, no goal line, no muscle tag) > stamina bar (always on while seated, docked in the column: `HudBottom.Dock`) > REP at the bottom right. Plates = one slim list of kit rows (Theme.Button "Gem" in the plate's colour, plate art left, weight big, "x2" only at 2+, the outer plate lit gold outline + glow, REMOVE on top, locked rows dim with "100 LB / 5.29K EXP"); PC: in the column between stamina and REP; phone: just inside REP's column, bottoms lined up. Rows shrink so every owned plate shows (never under 38 real px). PUMP card gone: a thin gold bar on REP + "TAP REP TO PUMP!" / "PUMPED x2 · Ns" line above it, REP glows, a REP tap pumps. Hidden while seated: 2X EXP slab, locked AUTO REP offer, every GoTo button, the EXP + music pills, your trainer (Coach Lou). TAP STOP arrow only in the core tutorial. Toast lane + hint band slide left so they end before the column.
- **Reason:** owner chose MOCK C ("powerlifter gui is clean", "we should remove some too", "move the plate menu to right side like the other games"); founder's 2 fixes: REP far bottom-right under the thumb on phones with the list inside it, >= 12 px under the last row on 667x375.
- **Where:** ReplicatedStorage.Shared.UI: MachineHud, PlateRack, HudBottom, Notify; StarterPlayerScripts: MachineClient (REP pumps, hint text), TutorialClient, GuideClient, TopBarClient, MusicPlayerClient, TrainerCameraFade (seated = HideOwn path). Backups: ServerStorage.MockC_Before9Dec. Shots: `GYM ARC/Art/UIPolish/mock_c_build_9dec/` (00_before_after_sheet.jpg).
- **Checked:** Play, FreshPlayer, Flat Bench at PC 1354x801, 844x390, 667x375 (TestPhoneSize): 667 rows 38.4 px, 24 px under the last row, 19 px under REP; plate tap lights the outer plate + x2; REPS count; PUMP ready badge + REP glow (meter forced by server attribute); STOP brings the pills back. Not seen live: PUMPED countdown text, a late save with 8+ plates (scroll), the floating +EXP numbers (ExpPops already shows one number per rep; unchanged).
- **Don't:** bring back the bottom plate strip or the PUMP card; let the list scroll owned plates away (HintCard scrolls only when the row is out of view); clamp row height under 38 real px. (Overrules the v3383 "don't make the plates a tall column": the owner chose the column.)

## 9 Dec 2026: North Star display body gets the players' widths (north-star, v3495)
- **Decision:** the North Star stand's fixed showcase body (`Gym.NorthStarStand.Mannequin`, also cloned by the shop preview) now goes through `BodyShape.ApplyWidths` like every player, with BodyService.WidthFactors' own formula on its own build (s 1.5, p 1.000, m 0.905): shoulders 1.516, hips 1.528, arms 1.432, legs 1.356, depth 1.428 (attribute `WidthFactors`), + FrameWidth/WaistWidth. Joints solved in Edit; feet unchanged.
- **Reason:** owner, preview: "the guy here dont have correct width". The body had the proportions and x1.1 but never the widths: torso 2.20 wide = 1.67x head (a live player: 2.42x), so the chest was narrow and the arms sat outside the delts.
- **Where:** Edit data only (no script change). Vault: `GYM ARC/Art/NorthStar/display_width_9dec/` (plan, before/after front + 3/4, preview after).
- **Checked:** Play: torso part 3.33 = 2.53x head; the arms hang from the shoulders on the stand and in the shop preview; gauntlets follow.
- **Don't:** re-place or re-scale the Mannequin by hand; if its build changes, recompute the factors with the WidthFactors formula. Visible delt span (tee + monster arm meshes) is wider than 2.5x head and the visible waist is ~66% of the shoulders: the same as a player at this tier.

## 9 Dec 2026: Winter Yard readable at night (step 0) (v3433)
- **Decision:** inside the Winter Yard at night only, a soft screen lift (new LocalScript `StarterPlayerScripts.YardNightClient`: its own ColorCorrection "YardNight", Brightness 0.07 / Contrast 0.06 / Saturation 0.08 / tint #F4F1FF, scaled by DayNight.NightAmount and fading in over the last 12 studs of the yard box). Plus warm real light: the 6 yard lamps 0.8/14 -> 1.6/24, a warm NightFill PointLight (#FFDCA8, 1.3, range 30) in LiftRig.SignBoard, and 19 StringGlow PointLights (#FFC680, 0.7, range 12) on the fence's neon bulbs (every 4th section). The yard box is attributes YardBoxCFrame/YardBoxSize on Gym.StarterGym.Xmas.Yard. No owner piece moved.
- **Reason:** owner MASTER list step 0: "Night in the Winter Yard very dark on screen" (live shot gym_games_play_2026-12-09/gym_arc/ga_gift_timer_frames.jpg).
- **Where:** Gym.StarterGym.Xmas.Yard (lights, attributes), StarterPlayerScripts.YardNightClient.
- **Checked:** Play at TestClock 0. At Studio's max quality the yard did NOT look dark; at QualityLevel 4 (phones / auto graphics) it matched the live shot. Before|after at low quality on PC and on iPhone 14: GYM ARC/Art/WinterLegend/yard_night/. Grade on in the yard at midnight (0.07), off outside the yard, off at noon in the yard; no console errors.
- **Don't:** judge night lighting at Studio's default max quality: drop `settings().Rendering.QualityLevel` to Level04 in Play for the player's view, then put it back (Level21). Never raise global exposure/bloom for this (whites glow).

## 2026-12-10 Plate requirement = the top bar's total EXP; prices x1.5 a tier; PLATE SHOP card only when both are met (plates-vip, v3543)
**Decision:**
- Buying plate k needs the coins + `Muscles.ShownTotalExp` (the top bar's number) >= `PlateTiers.TotalGate[k]`: 140K, 210K, 860K, 2M, 3.2M, 4.1M, 5.2M, 6.4M (top-bar units).
- Prices: free, 100K, 150K, 225K, 340K, 510K, 760K, 1.14M (were x2 a tier, up to 6.4M).
- Using: an owned tier's 13 steps open as the total climbs from its gate to the next (`PlateTiers.StepNeedExp`), OR the old main-muscle level rule, OR a step lifted once. Nobody loses a step.
- The top-right PLATE SHOP card / GO TO PLATE SHOP shows only when both the coins and the EXP for the next plate are met.
**Reason:** owner: "make the plate requirements the strength exp and not just mid chest, and i also think the plate requimrent for exp is too low since the coin requimrent is so high"; owner: the PLATE SHOP card only when both are met. The sim (Calc/plate_gate_total_exp.py) sets each gate at 0.85 x the top-bar EXP of a normal free player when the new coin price arrives. EXP comes 3-24% before the coins (was 0-2,000+ min before).
**Where:**
- `Config.PlateTiers`: prices, TotalGate, TotalOf, BuyNeedExp, StepNeedExp, Access, CanBuy (an owned tier always passes).
- `Config.Machines`: `plates` may be `PlateTiers.Access(data)` = { owned, total }; MaxStep's total rule.
- Callers that now pass Access: MachineService, Gains, MaxOut, MachineClient (inline, it's at the 200-local limit), PlateRack, ProgressClient, MachineSignsClient, PlateForgeUI.
- Shop texts: PumpShopClient, PlayerData, PlateForgeUI.
- NextGoalClient: the card.
**Checked:** compile check (loadstring) on every script that reads PlateTiers or Machines: 0 errors. No Play test (owner rule, 10 Dec).
**Don't:** gate plates on one muscle again. Don't re-check a tier the player owns. Players who already paid aren't refunded.

## 2026-12-09 Lift HUD v3: STOP top-left, plates in one bottom strip, offers bottom-left (ui-polish, v3383)
**Decision:** while lifting, STOP (Kit "Quiet" button, still says STOP) + EXERCISE sit top-left under the top bar; Space / ButtonB also leave (same Leave remote, jump sunk only while seated). REP / PUMP / weight card / RECORD LIFT stay bottom-right at today's sizes, 16 px from the edges. The plate rack is ONE strip on REP's bottom line: REMOVE at its left end, 62-unit plate chips, sideways scroll (a cut chip at the end + the gold scrollbar say there's more), a small pop on tap, the kit x-count tag, the locked "need" tag shrinks to the chip. AUTO REP + the 2X EXP slab sit bottom-left (they're part of the machine HUD, so only while seated: never on the thumbstick). The low-stamina bar rises above the strip; the tutorial's GO button clears it (CoachDialog.BottomClear); the camera nudge is 12% (the strip isn't a wall).
**Reason:** owner rejected v3365 ("this is so bad. we should put stop button at left side and check other game designs"). The study of 6 top gym games (`Research/2026-12-09 On-machine HUD study (right column).md` + gym-games-study's real-play sheet) showed: nobody puts stop next to the tap spot, plates are one strip (bottom row or edge column), no tall panel mid-view, the centre ~40% stays clear. Founder approved the v3 mock + option 1b (no loud red stop, Space to leave).
**Where:** ReplicatedStorage.Shared.UI.MachineHud (measure edge, placePanel places STOP/EXERCISE/AUTO/boost), PlateRack (strip build + place + HintCard on X), HudBottom (raise), CoachDialog.BottomClear, StarterPlayerScripts.LiftFramingClient (Space/ButtonB leave, MAX_SHARE 0.12), Kit size() (TextStroke nil-check x2: flat slabs drop it, so size() used to stop and the 2X EXP slab was mis-laid).
**Checked:** Play, FreshPlayer: bench, squat rack, leg press, dumbbell curl, treadmill on PC 1354x801; bench at 844x390 + 667x375 (phone layout); fresh save and a late save (8 tiers = 12 plates, strip scrolled to 240 LB); Space leaves cleanly and jumps again after; no overlaps (script check), console clean. Shots: `Art/UIPolish/machine_column_9dec/built_v3/`.
**Note:** Kit "Quiet" is the game's blue secondary button (no dark variant exists; unknown names fall back to blue).
**Don't:** put STOP next to REP again; make the plates a tall column; put new pieces in the bottom strip's band or the top-left STOP spot without moving them; add a set-summary popup on leaving (founder: no, stacked popups).

## 2026-12-09 Held dumbbells never skin-coloured; EXP follows the weight on the bar (plates-vip, v3367)
**Decision 1:** a held dumbbell's heads are always polished black steel (Metal + GA_Chrome). A plate-tier weight shows its tier only on a wider coloured ring (0.07) and the number's ink, never on the whole head.
**Reason:** owner: "dumbbells randomly become brown when i train alot". Cause (checked in Edit): MachineService `dumbbellModel` painted both heads in the plate tier's colour. Bronze (101-113 lb) is tan, so on a tan arm it read as skin; it showed up once growth unlocked the forged steps. The skin/tint code (MuscleRig skinPass, LimbStages tint) never touches held items.
**Decision 2:** a rep at the real weight just under your max step pays the max step's EXP x weight / max weight (make-the-plates' c304aac4 proposal).
**Reason:** after real-weights-only (v3359) the plate phase paid 13% less on average (up to 36%).
**Where:** `ServerScriptService.Server.MachineService` dumbbellModel; `Config.Machines` new `MaxStep` (UsableTier = RealTier(MaxStep)); `Config.Gains.PerRep` (stepGains). The client previews call the same PerRep.
**Checked:** in Play: held 100 lb and 110 lb (Bronze), three tier-ups (muscle 20M / 80M / 300M), reps, then a respawn: heads 24242a Metal every time, ring bronze. EXP share over all 113 machines: all steps 0.889 to 0.984, plate steps 0.867 to 0.981. DB curl max 103 lifting 100 went from 0.862 to 0.971. Worst: KegToss@23 0.652, which is its real weight share. No errors in the log.
**Don't:** paint a whole held dumbbell head in a tier colour again. Don't pay a light load picked on purpose the max step's EXP (only the snap gap gets the share).

## 2026-12-09 — Weights are real weights only: no 101 / 102 / 103 lb steps (v3359)
- **Decision:** One rule decides a real weight: `Machines.IsReal` / `Machines.RealTier` (Config.Machines). Bars and sleds = bar + plate pairs ((weight − bar) a multiple of 10). Dumbbells, stacks, belt plates and strongman = multiples of 5. Treadmill = all speeds. `UsableTier`, `OverTier` and `LiftTier` return only real steps. The server's `selectTier` rejects non-real steps. A client SelectTier on a bar is ignored: plates (Loadout) set a bar's weight, snapped to a real step. Old saves with an odd pick or record snap down on enter. Client: - / + do nothing on bars; elsewhere they jump between real weights. The viewed weight and the goal line ("Train X to lift N") are always real. PlateRack `snap` / `StepOf` are real too.
- **Reason:** Owner (9 Dec): "the old system of the weight is still there, i can still go to 101,102,103,104 lbs. i told u to remove it completely". The plate-tier steps (+1.25%: 101, 102 ... / bars 459, 463 ...) were pickable with - / + and SelectTier.
- **Where:** ReplicatedStorage.Shared.Config.Machines, ServerScriptService.Server.MachineService (selectTier, SelectTier action, Loadout, enter), ReplicatedStorage.Shared.UI.PlateRack, StarterPlayerScripts.MachineClient (stepTier, select, refreshTier). Map of all 15 paths: `2026-12-09 Weight = plates only.md`.
- **Checked:** Play (phone HUD layout). Dumbbell curl: + goes 100 → 105 → 110; firing SelectTier for 101-104 is rejected (stays 105), 100 is accepted. Flat bench / squat / leg press: - / + hidden; SelectTier for 317-321 / 459-471 and MaxWeight stay at the plate load (315 / 455 / 455); LOAD BEST 315, goal 325. Pull-up bar: SelectTier for +101-104 rejected, goal "lift 105". Shots: `Screenshots/2026-12-09 weight plates only/`.
- **Don't:** add a weight step that isn't IsReal to any picker, goal or toast. The plate-tier steps stay only as EXP steps (their EXP numbers belong to gym-arc-make-the-plates). Between two real weights you lift the lower one, so gains are a little lower in that gap.

## 2026-12-09 Christmas Pass capstones show the item, not a stat icon
- **Decision:** Frost Grip (free lvl 40) and Christmas Crown (premium lvl 40) each get their own item icon: a frosted gym glove gripping a dumbbell (ice blue) and a gold crown with a fur band, holly and ornament tips (warm gold). Before, they showed a bicep and a trophy.
- **Reason:** owner, 9 Dec: the bicep and trophy are generic stat icons and don't show the item. A named reward should show its item.
- **Where:** `XmasPassClient` rewardArt (GRIP_IMAGE 81239316871661, CROWN_IMAGE 102485338284122). Art in `Art/PassCapIcons` (Gemini, styled on the coins, DNA and shakes art, same fade cut). Uploaded from the alt. Saved v3347, not published.
- **Checked:** both load in Play at the 844x390 phone size (`Screenshots/2026-12-09 christmas pass/after_capstone_icons_phone_844x390.jpg`). Every other pass reward already uses its own item or product art.
- **Don't:** use Icon3D stat icons for a named reward. Don't make the crown a plain gold crown (it would read as the VIP crown).

## 9 Dec 2026: Pass polish (no label plates, tight track) + top tiles step aside by rank into MENU (v3338, payer-conversion slot 14)
- **Decision:**
  - **Pass reward tiles:**
    - Kit.RewardTile's white "Pill" plate is destroyed in the Pass (it was code-drawn and always showed, empty or not).
    - The count or name is plain white text with a dark outline over the tile bottom (TextScaled, max 20; names wrap over two lines, max 14).
    - Tiles are 84 px (were 62) and columns 92 px.
    - FREE sits at the top of the track and PREMIUM just above the scroll bar, with the spine centred between them, so there is no empty band.
  - **Top tiles:**
    - Tiles step aside by rank (PILLS `aside`): TOP 1, XMAS 2, SHOW 3, PASS 4. DAILY and SETTINGS never step aside.
    - TOP, XMAS and PASS get a copy in the MENU drawer (`More<id>`, SideMenu.Add, the same tap, the same dot), shown only while the top tile is aside.
    - makeRoom re-hides a stepped-aside tile if its own script shows it again. XmasPassClient's 1 s loop was undoing the step-aside.
- **Reason:** founder slots 12b and 14 (Owner eye: white tabs are banned label plates, the gap under FREE, "Gingerbre..."; PASS must keep its slot on small phones).
- **Where:**
  - StarterPlayerScripts.XmasPassClient, ReplicatedStorage.Shared.UI.TopBar.
  - Patches: `Monetization/patches/xpass/XmasPassClient.lua` (apply files rebuilt), `2026-12-09 topbar tiles into menu.lua`.
- **Checked:**
  - Play PC and TestPhoneSize 844x390 shots, with "Gingerbread" whole.
  - Tile row squeezed to the right edge of an 844 and a 667 screen against the real left pills (music pill hidden at 667, as a phone does). At 844: TOP and XMAS aside, both in MENU, and the MENU TOP opens the Leaderboard. At 667: PASS, DAILY and SETTINGS are clear of the EXP pill.
  - PASS visible in 0/60 samples while aside (no flicker).
  - Shots: `Screenshots/2026-12-09 christmas pass/` (before_* / after_*).
- **Not checked:**
  - Real 1920x1080 or ultrawide: the Studio viewport is 1354 wide. Wider screens only add room, so nothing steps aside there (same as the 1354 shot).
  - Studio's device emulator was not used.
  - The XMAS window is gated during a fresh player's tutorial, so XMAS from MENU wasn't opened; TOP was.
- **Don't:**
  - Bring back the RewardTile plate in the Pass.
  - Hide PASS before TOP or XMAS.
  - Set a top tile's Visible without checking `SteppedAside`.

## 9 Dec 2026: pass quests tested for real; GO TRAIN under windows; top tiles step aside on phone (v3333, payer-conversion slot 12)
- **Decision:**
  - **Quest rollover test:** Studio-only hooks in XmasPassService (`TestXPassQuest` puts a quest in a slot, `TestXPassEvent` fires the real GameEvents / AdventService.AddCanes inside the game). Every quest kind (reps, group reps, 2 groups, canes, arm wrestle, posing, LIFT-OFF, LIFT-OFF top 3) finished, paid once and was replaced. The daily x2 (present + 150 reps) paid +50 once; reps after that paid nothing.
  - **GO TRAIN:** on a machine its gui is DisplayOrder 30 (over the machine HUD). It now drops to 5 while `Kit.ModalOpen()` (checked every frame), so it sits under every window (ProgressClient).
  - **Top tiles:** TopBar makeRoom let only 2 tiles step aside; with PASS the row is 5-6 tiles, so on a 667 px phone TOP/PASS drew under the EXP pill. Now any tile left of DAILY may step aside, leftmost first. Tile LayoutOrder = order x10 (PASS's 1.5 was cut to 1 and tied with XMAS).
- **Reason:** founder slot 12; clean-vibey's a06 phone shot (`Screenshots/2026-12-09 clean and vibey/s11_BUG_tiles_under_exp_phone.jpg`).
- **Where:** Server.XmasPassService (hooks), StarterPlayerScripts.ProgressClient, ReplicatedStorage.Shared.UI.TopBar. Patches: `Monetization/patches/2026-12-09 gotrain under windows.lua`, `2026-12-09 topbar tiles step aside.lua`, `xpass/` (apply file rebuilt with the hooks).
- **Checked:** Play: quest log above (end 195.5 points, all correct). GO TRAIN under the Pass and Quests windows while on a machine (shots). Store and Trainers are Kit.Modals too, so the same check covers them (the menu bar slides off-screen on a machine, so they couldn't be clicked there). Row squeezed next to the left pills: TOP and XMAS stepped aside, PASS/DAILY/SETTINGS clear. Shots in `Screenshots/2026-12-09 christmas pass/`.
- **Don't:** don't raise GO TRAIN over windows again; don't cap the stepped-aside tiles at a number (the row grows with events); the "module copy" seen from MCP is the tool's own VM, not a live bug: test with workspace attributes, not by firing modules from MCP.

## 9 Dec 2026: CHRISTMAS PASS, 40 levels from playing, Premium 399 with the Holiday Pass folded in (v3326, payer-conversion)
- **Decision:** The owner said "Yes, build it". This is a season pass for the Christmas event (Config/XmasPass, Server.XmasPassService, StarterPlayerScripts.XmasPassClient).
  - **Levels and points:** 40 levels, cost 33 +3.3 per level (3,734 points in all). Points come only from play: 4 rolling quests from our own systems (reps, muscle groups, candy canes, arm wrestling, LIFT-OFF, posing), one free SWAP every 10 min, a daily x2 challenge (open today's present + 150 reps = 50 points), and 1 point per 10 canes earned (not canes from the pass, purchases or refunds).
  - **Rows:** the free row is worth having on its own: coins, supplements, canes, DNA, Shakes, the Gingerbread skin at 20, and FROST GRIP (+10% EXP forever) at 40. The premium row has more of each plus the Santa Hat, Frost Scarf and Candy Cane Aura, and the CHRISTMAS CROWN (+20% EXP forever) at 40.
  - **Robux:** Premium 399, and Holiday Pass owners have it automatically. Skips: +1 level 49, +5 levels 199. No titles, no crates, no paid swaps.
  - **Dates and entry:** it ends with the event (Advent.EndsAt); levels you reached stay claimable after. The only entry is the green PASS tile on the top bar (dot when something is ready). It never opens by itself.
- **Reason:** It's the Winter Arc pattern adapted to our game, as the owner approved. The pace comes from `Calc/revenue/xpass_pace_sim.py`: a daily ~20 min player finishes on about day 22 of 28 for free.
- **Where:**
  - Config/XmasPass;
  - XmasPassService;
  - XmasPassClient;
  - Main (OPTIONAL_SERVICES);
  - Config/Monetization: XPass_Premium / XPass_Skip1 / XPass_Skip5, with id nil, so their buttons stay hidden until the ids are filled in;
  - MonetizationService (`product.xpass` -> Grant);
  - AdventService: fires "Canes" and "AdventOpened" (not for restored days), and exports PayReward;
  - MaxOutService: fires "LiftOffPlaced" with the place;
  - TopBar PILLS XPass.
  - Patch and one-shot installer: `Monetization/patches/xpass/` (`make_apply.py` builds `apply_xpass.lua`, which checks every anchor and compiles before it writes).
- **Checked (Play, TestExisting temp data):**
  - real reps: daily reps counted, canes moved both cane quests (+0.5 points per 5 canes), and a "30 reps on BACK" quest ignored chest reps;
  - SWAP replaced a quest and started the 10:00 timer;
  - TestReceipt key=XPass_Skip1 / Skip5 took the player to levels 2 and 7 (248 points = the exact level-7 total);
  - CLAIM ALL on the free row paid exactly (+1,500 coins, +35 canes, Shake x2, Gains, Stamina) and its canes gave no points;
  - the Pass_HolidayPass attribute gave PREMIUM ON with the locks gone, and the premium row paid exactly;
  - at level 40 both rows claimed, all 4 shop items unlocked, and XPassCap = +30%;
  - PC and phone 844x390 shots look clean.
  - **Not checked:** quest completion and rollover. The code is written (it pays and rolls the slot); real canes come slowly, and a server-context GameEvents.Fire goes to a separate module copy. No side-by-side with the Store either, because a new test player can't open it; it uses the same Kit.Modal.
- **Don't:**
  - Don't sell points or swaps.
  - Don't add random rewards.
  - Don't fix a slow pace by selling skips: lower `XmasPass.Cost`.
  - The modal height includes its header (body = H - 60). The track scroll waits for the open tween.

## 9 Dec 2026: LIFT BOOST, 2X EXP 15 MIN for 15 R$ on the lift panel (v3312, payer-conversion)
- **Decision:** A gold kit slab "2X EXP 15 MIN (R$15)" sits between AUTO REP and PUMP while lifting (MachineHud `LiftBoost`, logic in MachineClient). Dev product `LiftBoost2x` id 3741764895 starts the existing Whey Isolate boost (+100% EXP, 15 min). A second buy adds 15 min, capped at 60 (Boosts.Max). While it runs, the slab shows the time left ("2X EXP 27:08"); at the cap it shows only the time, with no price, and a tap does nothing. It is hidden in the tutorial and in a new player's first 3 min (`Monetization.LiftBoost.hideFirstSeconds`). It's only this button: never a popup or card.
- **Reason:** The owner, via the founder, asked for a "cheap boost on the lift panel" (Winter Arc sells MEGA PUMP 9 R$ on its plate panel). The price comes from `Calc/revenue/lift_boost_sim.py`: 15 lands near 25's Robux and takes less from the 25 R$ Gains Supplement, while 9 converts only slightly better.
- **Where:** Config/Monetization (product + `Monetization.LiftBoost`), UI/MachineHud (slab, `BoostHeight` 34, its room in pumpTop), MachineClient (show rules, text, tap). Patch: `Monetization/patches/2026-12-09 lift boost.lua`.
- **Checked:** Play (TestExisting = temp data):
  - hidden at 27 s and while lifting in the first 3 min, then shown;
  - TestReceipt id 3741764895: Item_WheyIsolate = +15:00, a second buy = +30:00 (exactly +900 s), 4 buys = 57 min with the price gone;
  - the boosts row counts down with the slab;
  - PC and phone 844x390 shots: clear gaps above and below.
  - The real Roblox purchase dialog was not opened, but receipts go through the real processReceipt.
- **Don't:** Don't put the slab in the first minutes or the tutorial. Don't add a popup for it. MachineClient has no top-level `Monetization` local, so the block requires its own copy (the first apply crashed with "index nil with 'LiftBoost'").

## 9 Dec 2026: Boss challenge card v3: lit live bust, YOU vs HIM, red kit button + X (v3307)
- **Decision:** The call-out card that opens when a boss comes to you (StoryClient `StoryChallenge`) is rebuilt as a rival card.
  - **Portrait:** the boss's own body, live in a ViewportFrame. Warm key light from the upper left, cool fill, a cool rim from a flat white silhouette copy just behind it (tinted #8FE6FF), and a warm SoftGlow behind his head. A 3/4 hero angle that sways slowly. He sits in the kit "well" and leans out of the card's top. Framing is based on the head size, so giant bosses still read as a bust.
  - **Text:** "CHAPTER n · TITLE" in plain text, then the name big, then his line in gold. Benny's line is "Big now? Prove it!"; other bosses use their prematch line.
  - **Power row:** YOU vs HIM numbers. The server's own Card reply is fetched quietly (`quietCardFor`), so they match his StoryCard. You show green when ahead.
  - **Buttons:** ONE red `Kit.Button` "ARM WRESTLE", 166 wide, with our drawn arm-wrestle art (`UI.BoostIcons.arm_wrestle`). The kit's red `Kit.CloseButton` says no: he walks back, no match, and his table card still opens later.
  - **Taps and gamepad:** any tap outside the X still means yes, as before. Gamepad: B means no.
  - **Studio test hook:** `Workspace.TestCallout = <boss id>`.
- **Reason:** Owner, 9 Dec: "this look ugly btw". The old card had a flat unlit default-avatar tile in a plain square, a code-drawn CHALLENGE pill over it, a stretched gold slab with an emoji-like biceps, and a big empty dark area.
- **Where:** StarterPlayerScripts.StoryClient: the call-out block (setBust, setChallenger, setChallengePowers), the bennyComesToYou wait loop, the Card reply branch, and the TestCallout hook. Shots are in `Research/challenge_card_v3_2026-12-09/` (old_vs_new.jpg, new_benny_pc/phone, new_coral_pc).
- **Checked:** Play with a fresh profile.
  - Benny on PC and on phone (844x390): numbers 60 vs 18.
  - Coral: 60 vs 37, her own body and chapter.
  - The X closes the card with no match and the camera comes back.
  - ARM WRESTLE starts the match.
- **Don't:** Never go back to the drawn flat tile or a code-drawn tag on this card. Never use an emoji or a biceps icon on the main action. Never let the button stretch to the card's edge.

## 8 Dec 2026: Arm-wrestle camera stays close, above the floor and inside the room for every opponent; GO TO waits for the floor (v3281)
- **Decision:** The story arm-wrestle cameras (Benny's walk-up, the call-out shot, the match camera) aim at the opponent's upper chest. Each one casts a ray from the target to the camera and stops 1.2 studs in front of any wall or floor it hits. It never goes below the table top or below the floor (+1.5). Boss height is capped at 4 to 14 studs. NPC accessory handles with no weld are welded to the head when the boss spawns. Normal tables (SocialClient) cap the zoom at 22 instead of 40. `GuidePath.Teleport` (every GO TO, boss and TRAIN teleports) anchors the body and calls `RequestStreamAroundAsync`. It waits up to 4 s for a floor under the player before letting go.
- **Reason:** Owner: the camera pointed at the ground at "ARM WRESTLE BENNY". It flew outside the building in the Benny and Coral matches, and went underground at BEAT CORAL with the Beach Gym not loaded. Root cause: Benny's MessyHair was not welded and fell, so `GetExtentsSize` read 134 studs. Every camera was sized from that number.
- **Where:** StoryClient (bennyComesToYou, startMatch `inside()` + floor clamp, shot() `above()`, spawnBully accessory weld), SocialClient (zoom cap 22), ReplicatedStorage.Shared.UI.GuidePath (Teleport stream wait). Shots are in `Research/armwrestle_camera_2026-12-08/`.
- **Checked:** Fresh profile in Play, real flow (GO TO, then the card, then the ARM WRESTLE button). Furthest the camera got from the table, and lowest it got above the table top:
  - Benny: 18.6 studs, 4.3 above.
  - Coral: 19.7 studs, 2.3 above. The Beach Gym was loaded after GO TO from the Starter Gym, and the body did not fall.
  - Dante: 17.4 studs, 4.2 above, phone UI.
  - Hank and the bosses after him use the same startMatch code and the height cap. They were not played.
  - Normal tables and player vs player: zoom capped at 22 by code, not measured (player vs player needs two players).
- **Don't:** Never size a camera from `GetExtentsSize` without a clamp. Never move a story camera without the wall/floor ray. Never teleport without waiting for the floor to stream in.
- **Follow-ups (not fixed):** A free trainer roll can open during a story match: its card is hidden, but `Lighting.RollBlur` blurs the whole match. Coral's card says "His strength".

## 8 Dec 2026: North Star aura + gauntlets are EXCLUSIVE, and owned limiteds show in ITEMS (v3232)
- Owner: "make NORTH STAR aura EXCLUSIVE and also NORTH STAR GAUNTLETS to EXCLUSIVE and also i cant see them in items."
- New rarity **Exclusive** (Theme.RarityColor, peppermint red #FF4A5C), ranked above Mythic (Theme.RarityRank). Only for numbered limiteds: Config/Limiteds `rarity`, Config/Auras NorthStar rarity + short.
- Store: the badge, hero tag, feature-card tag and status word read EXCLUSIVE (the art pieces are unchanged; the old stand board reads EXCLUSIVE AURA). "Only a set number" lines still say LIMITED, because that is how scarce it is, not its rarity.
- ITEMS > GEAR now starts with the limiteds you own (GearPanel limitedCard: icon, name, EXCLUSIVE #copy, perk). The aura card has EQUIP / TAKE OFF. The gauntlets card has a SHOW toggle (settings.show<key>; PlayerData accepts it for each `gear` limited; CosmeticService rebuilds the body). Icons: aura 89193051116794, gauntlets 107958933394412.
- Studio-only test hook ServerStorage.LimitedTest (grant / clear). It refuses real saves and never spends Robux.

## 8 Dec 2026: Season titles only inside their own window; Snow Plow tied to the Christmas event (v3193)
- **Decision:** a season title and its Roblox badge are only earnable inside that season's window (`Config.Seasons.TitleOpen`). Pumpkin Spice = 15 Oct - 2 Nov, Beach Ready = 15 Jun - 31 Aug, Snow Plow = the Christmas event's window (`Config.Advent.Active`: 5 Dec 15:00 UTC - 7 Jan). Reps count for every open season (`SeasonService.OnRep`), not only the decor season; the join backfill (`TitleService.badgesOf`) skips a season badge outside its window. Badges already given are kept.
- **Reason:** owner, 8 Dec: "and also snow plow badge too. and rn people still getting the pumpkin spice badge". The Halloween badge was made 4 Nov (after Halloween) and the join backfill handed it to every October lifter who came back, so it was still being awarded in December. The Snow Plow badge already exists and is enabled (3688527356350291); nothing was created.
- **Where:** ReplicatedStorage.Shared.Config.Seasons, Config.Titles (season check), ServerScriptService.Server.TitleService (badgesOf), Server.SeasonService (OnRep). Winter decor + coin bonus still start 10 Dec (unchanged).
- **Checked:** Play: real date -> only Winter open; Titles.Check with 250 reps each: Halloween false, Winter true, Summer false; TestSeasonDate 10-20 -> Halloween true, 07-01 -> Summer true. Live path: 199 reps no Snow Plow, rep 200 grants it; backfill for a save owning Pumpkin Spice skips its badge in December.
- **Don't:** never give a season badge retroactively or out of window. Studio test players can be the owner's REAL save (`PlayerData.IsPersistent` = true for rongstrix): never write test data into it (the test here had to be reverted from the DataStore copy).

## 8 Dec 2026: Christmas Climb kit art pass + 4 placeholder-sweep rows (v3143)
- **Decision:** STEP tags = Kit.SlantTag (BlueHalf / GoldHalf on the top step). Selected card = 2 px outline + HeroSoftGlow 9-slice (81131895241307, +100 px, SliceScale 0.9) in the step colour, pulsing 0.15-0.45 over 1.4 s (still with Reduced Motion). Altitude nodes = each step's prize picture at 32 px, grey (#A9B6C6, 0.35) until reached. Page backing = Theme.Panel hud_box; prize pedestal = a SoftGlow light pool. Sweep: Saturday ironPanel = Theme.Panel hud_box / hud_box_gold; mini calendar page = flat kit tile + red kit bar; gift dot = Icon3D gift (24 px); calendar hint = Icon3D drawn icon (22 px). Card names: a fixed size stepped down to fit (cap 24 screen px), not TextScaled.
- **Reason:** owner: coded STEP pills are "the placeholder look", outline-only selection "looks bad, use glow with outline", ring nodes "very placeholder". TextScaled went stale after a resize (one name shrank to 15 px).
- **Where:** StarterPlayerScripts.AdventClient (Climb section, ironPanel, miniPage, Saturday strip, calendar tiles). Patch: GYM ARC/Art/WinterLegend/climb_redesign/kit_patch2.lua (+ the tweaks in Play).
- **Checked:** Play at 1920 (hd_1080) and iPhone 14, live resize between them, Saturday + Calendar tabs. No HUD tiles under the window. Shots: climb_redesign/kit_1920.jpg, kit_844.jpg, kit_844_cardtops_x3.jpg, kit_saturday.jpg, kit_calendar.jpg.
- **Don't:** use UIShadow on these cards (it tints the see-through card face), or put back Kit.GiftArt12.icon on the gift dot (pale line glyph). GYM ARC/Art/UIKit/... glow at 78 px / 0.7 hides behind the card.

## 8 Dec 2026: Christmas CLIMB tab rebuilt (owner: "this look awful") (v3140)
- **Decision:** the Climb tab is three EQUAL cards (Rewards card build), each with a STEP ribbon (Kit.RarityTag), the prize big on a lit stage with a snow mound, name, perk, bar and button. Card states: NEXT goal = ice frame glow + gold price; affordable = green BUY; later = light dim + dark Flat button with a lock; owned = WEAR / EQUIP. Chevrons sit between the cards, and ONE altitude track has nodes under the card centres (the fill is piecewise, so node n lights at step n's canes). The page gets a solid frosty backing. Kit.HudAside now hides each HUD part outright after it fades.
- **Reason:** the owner's shot showed a staircase of three heights with a dead top-left, floating prizes, three same-yellow buttons, a see-through body, and the hotbar showing under the window. The target was a ChatGPT paintover of that shot (`Art/WinterLegend/climb_redesign/climb_paintover_target_v1.png`).
- **Where:** AdventClient (the Climb section) and Kit.HudAside. Patch + notes + shots are in `Art/WinterLegend/climb_redesign/`.
- **Checked:** audit at 9 sizes (844x390 to 1920x1080, plus 640x480 and 1376x1032), switching devices with the window open: nothing under a button, nothing outside the panel, perk + bar shown on every size. Shots at 1920 and 844, plus Store vs Climb at 844 (`climb_vs_store_844.jpg`).
- **Don't:** go back to stepped card heights or one button colour for every state. Don't rely on Theme.FadeWindow alone to hide a HUD part (strokes stay).

## 8 Dec 2026: Christmas window holds at every screen size (v3115)
- **Decision:** every card in the CHRISTMAS window (Rewards/Winter Shop, Climb, Saturday, Present, Calendar) and the HOW? card uses reserved rows placed from the card's BOTTOM (button, then the description or bar, then boost, then name); the picture fills what is left. Text uses TextScaled + UITextSizeConstraint. Frames re-lay out on every AbsoluteSize change; a row with no room hides (lowest value first). The CANDY CANES pill's UIPadding moved from the pill to its row, so Kit.Badge's gloss spans the whole pill (one shape).
- **Reason:** owner: "everything always change when my resolution change". The rows were fixed pixel Y offsets from the top while the buttons are anchored to the bottom, so a shorter card slid the Santa Hat description under WEARING and the bars under 200/750. The padding pushed the pill's gloss in 15 px from each end, so it read as two shapes.
- **Where:** AdventClient + WinterLiftsClient (helpers localHeight / onResize / fitText at the top). Patch: `Art/WinterLegend/fit_patch.lua`. Shots: `Art/WinterLegend/fit_shots/`.
- **Checked:** Play audit (text overflow, text/bar under a button, outside the panel, padded badge) at 844x390, 800x360, 667x375, 640x480, 1024x768, 1366x768, 1440x900, 1920x1080 and 1376x1032, switching device with the window open (a live resize). No overlaps. The only flags are TextFits false-positives under UIScale < 1, which the screenshots show fit. The test found two bugs, now fixed: the FitRuler inside the HOW? list layout stacked as a row, and the odds note was cut on phones (now 2 lines, and the first sentence only on the smallest).
- **Don't:** place a card row by a pixel Y from the top when a button is anchored to the bottom. Don't put a UIPadding on a Kit.Badge frame (pad the content inside). Don't parent a measuring ruler into a frame that has a UIListLayout/UIGridLayout.

## Glossary: the game's official words (read before writing ANY player-facing text)
- **SKIN / SKINS**: a body look you buy or earn (Gingerbread, Frost Titan, Rose Gold, Olympian...). Inventory > Looks > Skins. Never "alter skin".
- **ALTER**: a body alter stage (Alter 1, 2, 3...), the level after 6'0". Not a look you buy.
- **TOTAL / RANK**: best squat + bench + deadlift; ranks TINY ... GYM GOD.
- **MAX OUT / LIFT-OFF**: the record attempt / the 10-minute server contest.

## 7 Dec 2026: trainer aura "leak" checked: none; build hardened (v3101)
- **Decision:** TrainerAura.Build cleans up after a failed build (destroys what it made, returns nil). TrainerFollowClient retries a missing aura every 5 s (not every frame) and keeps an aura on until AURA_RANGE + 6 studs.
- **Reason:** founder relayed "AeonCoach aura keeps adding effects and never removes them". Measured: model counts stay flat (gym idle, teleports in/out of range, re-equips, menu camera path); the earlier "no removes" came from a counter. The hardening closes the two ways it COULD leak or churn.
- **Where:** ReplicatedStorage.Shared.VFX.TrainerAura (Build wrapper), StarterPlayerScripts.TrainerFollowClient (auraOn + auraRetry). Numbers: [[2026-12-07 Overlapping systems audit]].
- **Checked:** Play, Atlas + Blaze/Atlas-coach: descendants flat over 2 min; menu aura comes and goes back to 329; 0 game errors; saved v3101, not published.
- **Don't:** count leaks with DescendantRemoving filters alone: sample the model's descendant count over time. Don't build effects in a loop without a cleanup-on-failure path.

## 7 Dec 2026: overlap audit, old systems removed for lag
- **Decision:** (1) MachineSignsClient keeps its drawing when the same machine + same lock state is shown again (no rebuild). (2) Removed dead overlap code: old head tags (TitleTag, AlterBadge, LiftRank tag), Progress Mirror server/client wiring (kept only `IntroPotential`), old boost-timer chips + items-added popup (BoostsClient), trainer portrait chips (TrainerFollowClient), OwnTagClient TitleTag hide, "ProgressMirror" in UIBus covers. (3) Deleted 41 old ServerStorage backups dated up to 5 Dec (11,038 objects) and Config.GeneticsX/__BT/StageMeshBackup, Workspace.TrianglePluginDebris/TerrainGraph.
- **Reason:** owner: overlapping old/new systems lag the game, remove old ones completely. The sign rebuilt the body icon ~30x/s (~1,600 objects/s): avg frame 31.5 -> 23.2 ms, p95 56.7 -> 40.5 ms.
- **Where:** StarterPlayerScripts MachineSignsClient, OverheadTitleClient, LiftRankClient, OwnTagClient, BoostsClient, TrainerFollowClient; Server MirrorService; Shared.UI UIBus, TitanPreview; ServerStorage. Full list: [[2026-12-07 Overlapping systems audit]].
- **Checked:** Play: join, gym, Leg Press reps, Store, street, 0 game errors; 715 scripts compile; saved v3056, not published. Phone size not checked (MCP can't fake touch).
- **Don't:** keep backups of whole systems in ServerStorage longer than a few days (delete after the change is approved). Don't build a UI piece and hide it under a newer one: remove the old one. A hidden sign/billboard must not let go of its target each frame.

## 2026-12-09 — No award pills over heads; idle bars on Best (v3277)
- **Decision:** Removed the LIFT-OFF CHAMP pill (MaxOutWorldClient `updateCrown` + the server's `LiftOffCrown` attribute) and the TITAN pill (`TitanMode.Tag` now returns nil and clears old ones). Kept: NameTag, Nameplate (name), RankTag "OLYMPIAN · TOP n" (the one title line, plain outlined text), TopRankCrown (3D), RivalTag on NPCs, MaxOutPop (short LIFTED!/FAILED! pop, goes with the RECORD LIFT removal later). OverheadTitleClient restacks only the tags that exist, so no gaps. Idle barbells draw their plates with `PlateLook.Best` (PlateClient), not `Split`.
- **Reason:** Owner (9 Dec): "remove things like LIFT OFF CHAMP"; the title line + name is enough. Idle bars must show the same plate maths as the live card.
- **Where:** ServerScriptService.Server.MaxOutService, StarterPlayerScripts.MaxOutWorldClient, ReplicatedStorage.Shared.VFX.TitanMode, StarterPlayerScripts.PlateClient.
- **Checked:** Live (tutorial-done profile, phone HUD): LOAD BEST squat 455 / deadlift 455 / row 315 / OHP 315, all plate-made, goal = next plate total. Forced 565 on OHP through the server Loadout: "Too heavy! Max 405 LB, take plates off". LIFT-OFF win sent with LiftOffCrown set: head shows only name + ROOKIE title. LIFT-OFF prizes code unchanged. Shots: `Screenshots/2026-12-09 barbells live/`. Only one player in solo Play, so the heads shot shows one player beside an NPC.
- **Don't:** bring back any pill/plate over heads for awards; use a toast or the podium card.

## 2026-12-08 — Barbell weights = plates only (v3265)
- **Decision:** on barbells every number is a load your own plates make. `PlateLook.Best(bar, cap, owned)` (biggest owned plate first, both sides equal, sleeve fit) is the one rule: LOAD BEST loads it for your working max (PlateRack.ApplyBest), the zone MAX, the TOO HEAVY "Max N" and the goal line ("Train CHEST to lift <next load plates make> LB") use it, the NEW WEIGHT popup only fires when your plates make a heavier load. The server's Loadout handler drops unowned forged plates and sets the lifting step to the heaviest step <= the plates' total (the old 116-step ladder only picks gains under the hood).
- **Reason:** owner on live: LOAD BEST gave 337 with no plates; "Train CHEST to lift 341 lb" — old continuous ladder mixed with the plate system.
- **Where:** Shared.PlateLook (Best, TotalOf), Shared.UI.PlateRack (fromWeight, ApplyBest, BestTotal/BestStep/StepOf, MAX), MachineClient (bars.rack/bars.plateWeight in `bars`: the script is at Luau's 200-local limit), MachineService Loadout.
- **Checked:** fresh player 45 LB, goal 65; bronze player max 341 -> LOAD BEST 335 (100+45/side), goal 345; REMOVE x3 -> 245 then LOAD BEST -> back; 12,654 logic checks (all barbell machines x plate tiers x steps: plate-made, fits, <= max); 0 errors. Not live-tested on squat/deadlift (fresh Studio profile was in its tutorial) and TOO HEAVY text not forced live.
- **Don't:** show `tiers[i].weight` for a barbell anywhere; add top-level locals to MachineClient (200 limit).

## 2026-12-08 — Empty barbell keeps its sleeves (v3262)
- **Decision:** sleeves, collars and end caps are part of the bar: PlateClient draws them on every barbell even with no plates (`wanted()` keeps an empty list for plateKind "Bar"; far LOD = plain `FarSleeve`; no clamp on an empty bar).
- **Reason:** owner on live v3244: an empty bar had no sleeve ends; they only appeared after one plate.
- **Where:** StarterPlayerScripts.PlateClient (wanted + build). MachineClient still carries the whole Plates folder in reps.
- **Checked:** empty / 1 plate / 12 plates / back to empty live on VIP FlatBench; empty Golden Era Deadlift rests on its blocks; all 76 barbells in range keep sleeves when empty; 0 warnings. Shots: `Screenshots/2026-12-08 empty bar sleeves/`.
- **Don't:** go back to `if #list == 0 then return nil end` for bars.

## 2026-12-08 PLATES tab cards: one weight label (the title), no pill; requirement rows get drawn icons (v3141)
- **Decision:** the plate cards and the big preview draw the plate without the "45 LB" pill (`PlateArt.Draw(..., { number = false })`); card plates 42 -> 48 px. The plate rack keeps its pill (its only weight label), but the pill lost its hand-rolled UIStroke (Kit.Badge is the frame; it was a double outline). REQUIREMENTS rows: the font "✓" / "•" glyphs became drawn kit icons (green check when met, grey lock when not).
- **Reason:** owner on the card: "i dont think we need 2 labels, also the bottom 45lb label looks placeholder"; placeholder sweep rows plates-vip 1 + 3.
- **Where:** `ReplicatedStorage.Shared.UI.PlateArt` (Draw opts), `StarterPlayerScripts.PlateForgeUI` (drawPlate, row holder, reqIcons). Patch: `Art/PlateShopFix/patch_cards_pill_ticks.lua`.
- **Checked:** Play at 844x390 touch and 1920x1080: cards balance (title, bigger plate, OWNED/NEXT/LOCKED row unchanged), lock icons on unmet, green checks on an owned tier; 0 errors. ![[Screenshots/2026-12-08 plate cards no pill/844_before_left_after_right.jpg]] ![[Screenshots/2026-12-08 plate cards no pill/1920_before_left_after_right.jpg]]
- **Not done:** sweep row 2 (PlateForgeClient NEXT pill): that rack lives in `Town.GemMineGym.PlateForge`, removed 6 Dec (ServerStorage.Removed_6Dec), so it never renders; left as dead code.
- **Don't:** put the weight on a plate picture when the card already names it.

## 2026-12-08 LIVE BUG "he can't buy plates": plates are buyable by everyone at Coach Dex, and every refusal says why (v3138)
- **Decision:** `PumpShopService.buy` for Plates follows the 5 Dec rule (EXP + coins from minute one at Coach Dex's desk). The old Gem Mine gate (Alter 15 / Hall of Fame) and the shop-open gate are gone for plates; the desk check accepts Coach Dex or the Forge counter. Every refusal that used to `return` in silence now sends "Failed" with a reason ("Walk up to Coach Dex's desk to buy plates.", "Your save is still loading...", "Finish Coach Dex's lesson first...", growth-spurt tabs, "Walk up to the shop counter"). `Notify`: inside an open window, a toast that answers the player's own tap is no longer held by the window's "moment" (since 5 Dec `MomentOn` counted any open window, so "Can't buy that" / "Not enough coins" waited until the shop was closed).
- **Reason:** a player on Discord: "there is a bug with the plates and he cant buy plates" (owner relayed). Reproduced in Studio: with the Gem Mine locked (every live player under Alter 15) a BUY tap got no reply at all; away from the desk, also no reply; and the reason toast could never show over the open shop. The UI never had the Gem Mine rule, so a green BUY did nothing.
- **Where:** `ServerScriptService.Server.PumpShopService` (`buy`, new `fail`), `ReplicatedStorage.Shared.UI.Notify` (run lane, `answer`). Patch: `Art/PlateShopFix/patch_buy_reasons.lua`.
- **Checked (Play, 844x390 touch, Gem Mine locked):** plates 0 -> Bronze bought; mid-game (362M EXP) -> Silver bought at the desk (funnel step 3 fired); same tap in the VIP gym -> red toast "Walk up to Coach Dex's desk to buy plates." over the window; GO TO PLATE SHOP from the Gem Mine gym lands at Dex with the shop open; next plate shows "NEED 337M MORE EXP". 0 errors. Test account restored (3 plates, 62,946 coins). v3132 BAR FULL only limits loading a bar, never buying. ![[Screenshots/2026-12-08 cant buy plates fix/2-phone-vip-gym-reason-toast-walk-to-dex.jpg]] ![[Screenshots/2026-12-08 cant buy plates fix/3-phone-midgame-silver-bought-gem-locked.jpg]]
- **Don't:** add a silent `return` to any buy path a real tap can reach; always `fail(player, reason)`. Don't gate plates on the Gem Mine again. Live check after publish: PlateShop funnel step 2 (Buy tapped) -> step 3 (Plate bought) should stop dropping.

## 2026-12-08 BAR FULL: a sleeve holds only what really fits, plates are never squeezed (v3132)
Owner: "i could keep adding plates and when its near the end, the distance between plates keep decreasing and i added like 20 plates".
- **Cause:**
  - PlateClient scaled every plate thinner once a side had more than 8 (`PlateLook.SplitMax`).
  - The rack's BAR IS FULL check used a different sum: a single 1.55 room, a 0.01 gap and no hub room, and only with 2+ plates.
  - LOAD BEST filled up to 24 plates a side.
  - The server took any list.
- **Decision:** ONE rule in `Shared/PlateLook`, used by all of them:
  - `SideRoom` = sleeve 1.81 from SleeveStart+0.09, minus PlateStart 0.2, minus the spring collar 0.12 = 1.58.
  - `Lay` / `SideLength` / `Fits` / `FitList` lay the plates exactly as the bar draws them: true thickness, the showing face's hub room, `PlateTiers.Gap` between.
  - Max per side: 7×45, 10×25, 11×10, 13×5, 7× forged 100-120, 6× forged 140-240.
- **Where each part applies the rule:**
  - **PlateRack:** a plate that doesn't fit is refused with "BAR FULL" (zone line + kit toast "Tap REMOVE to take a plate off"), and its card is greyed. LOAD BEST (fromWeight) stops at full.
  - **PlateClient:** no scale. It lays the plates with `PlateLook.Lay`, adds a dark spring collar ("Clamp") right after the last plate, and draws only `FitList` for old or other players' lists.
  - **MachineService "Loadout":** keeps the first plates that fit and drops the rest. Bought plates stay owned; only what's on the bar is limited.
- **Checked:**
  - Every machine: all 33 plate bars across Gym, ProGym, Powerlifting and Gem.
  - The stock "idle" split only overflows on the top tiers of PL*/Gem* bars, and that is now trimmed by FitList.
  - A maxed player still reaches every top tier: 6×240 a side = 2925 lb against the 1943 lb top tier.
  - Play:
    - Deadlift: 16 taps of 5 lb gave 13, the card greyed, the gaps all 0.025, and the collar right after the last plate.
    - Squat rack: 10 taps of 45 gave 7 and the BAR FULL toast.
    - Remote spam of 20×45: the server kept 7.
    - Output: 0 errors.
- **Don't:** never scale a plate to fit again, and never count plates with a second formula. Use PlateLook.Fits.
- Screenshots: `GYM ARC/Screenshots/2026-12-08 bar full plate cap/`.

## 2026-12-07 lift-fx: DUMBBELL BLACK PARTS ARE GLOSSY BLACK STEEL (owner, saved v3035)
- **Decision:** every dumbbell's black heads are Metal + MaterialVariant GA_Chrome, colour #24242A, Reflectance 0. That covers 285 rack heads in every gym rack (Starter, Pro, Powerlifting, Beach, Gem Mine, Golden Era, VIP/Members spots, the Genetics room rack) and the yard's IceDumbbell iron. The held dumbbells' plain (untiered) heads also change (MachineService dumbbellModel). Tier-coloured heads, chrome handles, gold rings, plates and rack frames are unchanged. Each changed part keeps its old look in the attribute `PreGloss`.
- **Reason:** the owner first asked for "the black part of dumbbells should be matte", then said "nvm make them reflective": polished black steel with a crisp highlight.
- **Checked:** A/B in Play under the Starter gym lights, then held (Bicep Curl) before/after. Shots are in `Art/Dumbbells/play/`.
- **Don't:** use plain Reflectance on black parts (it reflects the blue sky indoors), and don't use GymArc_GlossPaint or GA_Lacquer (they read flat or brown in Play).

## 2026-12-07 SATURDAY tab rebuilt as ONE lit showcase (owner: "this doesnt look good at all") (v2989)
Owner, on the v2983 page (square photo pasted on an iron card, a blue locked button, a lone calendar page floating in an empty right half).
- **Decision:** one iron panel across the whole page.
  - LEFT: the aura itself, the v6 cut-out (`Config.Auras` Icon), big in its own light (colour wash, slow rays, glow); no square photo frame.
  - RIGHT: name, one readable line, EPIC + perk chips, the canes bar (cane on its end); then ONE countdown as three flip tiles (DAYS / HOURS / MINS) under a gold padlock "OPENS IN"; on opening day the tiles become the kit buy button in the same spot.
  - Bottom right: "EVERY SATURDAY" strip of small tear-off pages (12 DEC lit gold = this drop; 19, 26 DEC and 2 JAN with a green mystery-gift dot).
  - Badge says only SATURDAY DROP (adds the date once open). The old floating calendar and the green NEXT DROP badge are gone.
- **Reason:** sales screens need the product as the hero, lit in its theme, one clear state; a locked state must look designed; no dead half-page.
- **Where:** `AdventClient` SATURDAY section (backup `ServerStorage.AdventClient_BeforeSatRedesign7Dec`).
- **Checked:** Play at 844x390 and 1920x1080 (Screenshots/2026-12-07 christmas-pills/saturday_v3_*.jpg); 0 errors. Saved v2989, not published.
- **Don't:** paste a square card picture onto a panel; put a blue CTA-looking button on a locked item; leave half a page empty.

## 2026-12-07 SATURDAY tab, founder review round 2: v6 pictures, a locked countdown button, one date, perk chip (v2983)
Founder, on saturday_after_844: old Candy Cane portrait (flat peppermint discs), "OPENS SAT 12 DEC" was a plain dark slab, the date showed three times, the hotbar showed through the window, the perk was small grey text.
- **Decision:**
  - Candy Cane card = the v6 card (v2981); the Climb's Blizzard Aura = the transparent v6 icon cut (a square card looked wrong next to the scarf and crown cutouts). No other aura picture in the Christmas window (Rewards / Calendar use kit icons);
  - before a drop opens, the button is the kit's chunky Quiet button with a gold padlock and the one live countdown, "OPENS IN 4D 15H" (the kit's locked look, like MachineHud's Auto train + lock). The red badge only says SATURDAY DROP; the calendar page holds the date; the green FIRST DROP IN badge hides until the first drop is open (then it counts to the next one);
  - under the name: the description as one readable line (Title 15, light), then EPIC + the perk as a Kit.Tag chip ("+5% EXP"). Built from `item.line` split on " · ".
- **HUD behind the window:** HudAside already hides the hotbar, BOOSTS and NEXT GOAL when the Christmas window is open (checked: hidden in both new shots). The old shot was taken mid-fade.
- **Checked:** Play at 844x390 and 1920x1080 (Screenshots/2026-12-07 christmas-pills/saturday_fix2_*.jpg, climb_blizzard_v6_1080.jpg). 0 script errors. Saved v2983, not published.
- **Don't:** use the "Disabled" / "Flat" style for a locked buy button (it draws a flat slab); a padlock icon inside a Kit.Button needs a ZIndex above the button face.

## 2026-12-07 Aura v6: stray streaks removed, Store icons + cards re-rendered in the v6 look (v2981)
Founder review of v6: thin grey/white vertical streaks above and beside the shoulders (Candy Cane, Blizzard, Inferno 3/4).
- **Decision:**
  - the wisp layer (L3) used each set's wisp art (candy stripes, ice streaks), which rose above the head as long lines. It is now a soft mote haze in the aura's main colour;
  - the dark layer also uses the mote;
  - the spark layer is now a 4-point twinkle (new `ArtIds.AuraV6.twinkle`, made by `Art/AuraV6/make_aura_v6_tex.py`) that pops (size 0 -> 0.42 -> 0), spins and lives 0.35-0.6 s, so sparks read as sparks, not lines;
  - all 25 Store aura icons and the 8 big Store/Advent cards re-rendered from live v6 frames (`Art/AuraPortraits/aura_icon_rig_v6.lua` + `compose_v6.py`, ids in `icon_ids_v6.json` / `card_ids_v6.json`), wired into `Config.Auras.Portraits`, `StoreClient` AURA_CARD and `Config.Advent` day 12.
- **Reason:** the founder flagged the streaks as untextured particle lines; the old icons showed the pre-v6 auras.
- **Where:** `ReplicatedStorage.Shared.VFX.AuraVFX` (spark / wisp / dark layers, Images()), `Config.ArtIds`, `Config.Auras`, `StoreClient`, `Config.Advent`.
- **Checked:** Play renders of Candy Cane, Blizzard and Inferno front / back / 3/4 show no streaks; Store AURAS tab in Play shows the new cards (Screenshots/2026-12-07 aura-v6). Saved v2981, not published.
- **Don't:**
  - use a set's stripe / streak art on a rising emitter; tall stretched textures read as beams;
  - put a Decal id into Portraits / cards: resolve it to the image id first (`GetObjects(decal)[1].Texture`).

## 2026-12-07 TOO HEAVY moves onto the weight card; the lift is no longer whited out (v2940)
Owner (deadlift screenshots): "why the notification in the middle of screen and also why is this place so bright".
- **TOO HEAVY:**
  - No top-centre toast any more.
  - While the loaded weight is over what you may try (Machines.TooHeavy), the weight card's goal line reads **"Too heavy! Max 591 LB, take plates off"** in red, one number = OverTier, the heaviest you may try.
  - A REP tap blinks that line 3x, right above REP. The 3D "TOO HEAVY!" word, the shake, the grunt and the OfferClient moment stay.
  - It says "Too heavy!" itself because on phone the red TOO HEAVY tag row is hidden (LOAD BEST takes it).
  - MachineClient refreshTier + FEEL.TooHeavyShake.
- **"So bright": the cause.** At the deadlift the hired trainers stand at the bar, and each one carries a near-white light:
  - TrainerAura "atlas": a PointLight of brightness 1.6 at range 14.
  - A stage StageLight: 1.4 at range 9.
  - Plus the 9-brightness pendant right over the bar, and the per-rep gold PumpGlow with a solid outline.
  - Together they washed the lifter and the platform white/gold.
- **The fix:**
  - TrainerAura lights: x0.35 brightness, range at most 8.
  - StageLight: 0.5 at range 7.
  - PumpGlow fill 0.94 / 0.86 / 0.8 (was 0.88 / 0.72 / 0.56), outline 0.6 / 0.35 (was 0.25 / 0).
  - BodyPump flash 0.8 (was 0.55).
  - The pendant over the deadlift: brightness 5 (was 9).
  - A subtle gold pump accent stays.
- The marble-white skin of the Aeon trainer is his design; untouched.
- **Panels:** measured every HUD panel and button at 1354x801, 1280x720, 1920x1080, 1024x768, 1366x600, 960x540, 896x414 and 844x390 (TestPhoneSize). All inside the screen; only plate cards scrolled inside the list go past the edge. The owner's cut-off was not reproduced in Studio. If it shows again, the owner's real window size is needed.
- Screenshots: `GYM ARC/Screenshots/2026-12-07 too heavy card + lift glow/`.

## 2026-12-07 Overhead rank line is 2x bigger (v2936)
- **Owner:** "u should make the rank label 2x bigger".
- **Decision:** the rank wordmark row on every overhead name tag is 2x tall (0.38 -> 0.76 studs). The "ALTER n · [CREW]" text keeps its old size, and the name line ("Rong ★2") is unchanged.
- **Where:** `StarterPlayerScripts.NameplateClient` `build()`/`refresh()`. The BillboardGui grows from 6 x 1.05 to 9 x 1.42 studs (x0.8 for your own tag). Its centre is lifted so the bottom edge stays where it was, and the name sits above with no overlap. The rest-text box width is now chars x 0.45 / 23.7, so the line stays centred. The rank stroke goes from 1.5 to 2.5. MaxDistance stays 80.
- **Checked in Play (PC 1354x801):**
  - Close up, GOLIATH is 49 px tall vs 24 px for the rest text, centred under the name, no clipping.
  - At 30 studs the tag is 134x21 px. It shrinks with distance (sized in studs, not pixels), so it never turns huge in busy spots, and it still hides past 80 studs.
  - Phone, by measurement, at the normal camera on a 414-px-tall screen: rank about 14 px tall (was about 7), whole tag about 171 px wide.
- **Not checked:** a real phone screenshot (the device bar needs desktop control, and that request timed out); many players' tags side by side (single-player test).
- **Don't:** make the tag size in pixels (it would stay big when far away and clutter crowds), or grow the ALTER/crew text with it.
- **Before/after:** shared notes `rank-tag-before.jpg`, `rank-tag-after-near.jpg`.

## 2026-12-06 Boosts are their own group, apart from the item bar (v2848)
- **Owner (screenshot):** "it looks like both of them mixes up like the toolbar and the boosts". The ACTIVE BOOSTS row (6:57, PLUS, PASS, x4.0, BOOST) sat on the item bar's line with the same square tiles, so it read as one bar.
- **Study (from memory of the games, not replayed today):** Bee Swarm shows buffs as a separate strip of small square icons with stack numbers and a timer sweep, at the top-left, far from the hotbar. Pet Sim 99 keeps active boosts as small icons with timers under them, grouped away from the hotbar. TDS has no boost row; its unit hotbar stands alone. The pattern: boosts are a visually different group (own place, smaller, timer on/under each icon), never one more slot in the hotbar.
- **Decision:** the boost tiles sit in a sunken tray (`Theme` "well", 7 px corners) with a small gold BOOSTS tab. Each timer / PASS / PLUS / x2.5 / BOOST word is on a dark pill on the tile's bottom edge (the item bar's counts stay bare), and a pill is never wider than its tile (long words shrink a size). When all tiles fit on one line left of the item bar, the tray stays there with a 22-unit gap (69 px on a 1354 px PC), its bottom level with the item bar. When they'd wrap (phones, 5+ boosts on PC), the whole tray goes on ONE line above the item bar, left-aligned with slot 1, and above the STAMINA bar where they'd cross. Tiles keep the 4 Dec size (smaller than item slots) and small corners. `BoostRowHeight` counts the tray, the tab and the above-bar lift, so MachineHud / PlateRack stack above it.
- **Where:** `StarterPlayerScripts.ActiveBoostsClient` (tray/tab after `row`, `onPill`, `layoutFor` replacing `measurePerRow`, the tray size + height in `step`).
- **Checked:** Play on PC (1354x801) with 4 boosts (beside the bar, bottoms 726 = 726) and with 5 (above the bar). Play on iPhone 14 (749x388 after insets): one line above the bar, clear of the stamina bar when it shows. `hud_overlap_audit.lua` on both: nothing new from ActiveBoosts (only the older MenuBar / DEAL items); every boost label fits. 0 script errors. Screenshots: boost-tray-pc-4/5.jpg and boost-tray-phone.jpg in the founder's side-session notes folder.
- **Not checked:** a live lift with the real stamina fade (I forced the bar visible to test), 9+ boosts, tablets.
- **Don't:** use AutomaticSize on HUD text you need `TextFits` for (Roblox reports false on every auto-sized label), or let a kit piece auto-size a pill (its Depth/Border frames make it too wide).

## 2026-12-06 Trainers spread out, one label per stage, 30% fade; held items face the camera and glow; free show camera; Knight walk (v2837)
- **Decision 1 (trainer spots, owner: "there is so many trainers in one place"):** at a machine every trainer avoids EVERY other trainer's spot there, kept apart by his half-width + theirs + 0.6 (it was only the last lower slot, 2.5 studs). A third ring (7.5+ studs) and 16 points per ring. The follow row behind is at least 2 half-widths + 0.6 for big trainers. `TrainerFollowClient` machineSpot / targetOf.
- **Decision 2 (one label, owner screenshot: "BEAST-MODE" stacked 3 times):** one StageTag per stage: only the lowest slot of each stage shows his. `TrainerFollowClient` Heartbeat (`tagOwner`).
- **Decision 3 (fade, owner: "dont make the trainers completely disappear when its blocking camera, show like 30% with highlight"):** a blocking trainer stays 30% visible (LocalTransparencyModifier 0.7) with a thin gold outline Highlight "BlockOutline" (#FFD75A, fill off, outline 0.25, Occluded). Stepped in and out over 0.1 s, with 1.5 studs more (near box) and 0.6 studs more (line test) needed to come back (no flicker). `TrainerCameraFade`.
- **Decision 4 (held items, owner: "not glowing and facing the wrong way"):** measured in Play: yaw 0 puts the label toward the player's back (the usual camera), and + turns it out to his right. HELD_YAW was -65 (-75 on Beast), which put the label INTO his chest. It is now +40: the label faces the behind-and-right camera. Glow: Liquid* parts are Neon, Glass is at least 78% see-through, every light is 2x as bright and reaches 1.4x as far, and an item with no light gets a soft "HeldGlow" PointLight in its own colour (`ItemService` heldGlow).
- **Decision 5 (posing show + runway camera, owner: "make it so that they can move their camera around and dont lock it in one place"):** the normal Custom camera round an invisible focus part (PosingCamFocus on the stage / RunwayCamFocus following the walker). It starts on the old shot (CFrame forced for 0.3 s, min zoom held at the shot distance until 0.8 s), then the player can drag and zoom. The zoom limits are restored afterwards. `PosingCompClient` stageCamera, `RunwayClient` setLocked.
- **Decision 6 (walk / run, owner: "they walk like a female"):** Walk 657552124 / Run 657564596 (Roblox Knight pack) for trainers (`Shared/AnimIds`) and the 44 world-NPC Animate walk/run values. Measured: Bold rolls the hips 15 deg with the arms swinging in; Knight has 0 hip roll, arms 15-18 deg out, feet 0.5-1.0 studs apart and 1.65x the stride. Trainer paces are 11 / 14 (were 7 / 9) so the feet don't slide. Idle stays Bold. Coach custom walk 10921269718 untouched.
- **Checked:** Play v2837 at the deadlift with 4 trainers: 5.4-16 studs apart, one BEAST-MODE label (3 Beast trainers); the trainer in front of the camera was 30% visible with the gold outline. All 16 held items equipped: upright, label to the camera (back 0.73-0.84 / right 0.54-0.68), all lit; screenshots of Beast, Shake, MonsterMix, Creatine, TitanSerum. Trainers run with Knight run and walk with Knight walk; NPCs' Animate walk = Knight. 0 game errors. All 6 scripts compile.
- **Not checked:** the posing show and runway camera in a live show (patched and compiled only); the gait judged by eye up close; the phone emulator (tests ran at the PC viewport).
- **Don't:** set HELD_YAW negative again (that turns the label into the body); fully hide a blocking trainer; give trainers one shared spot or one tag each; go back to Bold walk/run for NPCs or trainers.

## 2026-12-04 Every trainer has a body type
- **Decision:** trainers keep their overall size (`look.muscle`) but each gets a body type that scales muscle groups differently: Arms, Chest, Back, Legs, Shoulders, Classic, Lean (Cardio Coach). `look.build` picks one; otherwise they take turns down `Trainers.List`.
- **Reason:** owner: "the muscles between trainers should differ".
- **Where:** `Config/Trainers` (`Builds`, `BuildOf`), `BodyService.EncodeShapedShare`, `TrainerService` (MuscleG on the template).
- **Checked:** Play, 4 Dec: the templates' MuscleG strings differ per trainer (e.g. Rookie arms 1.3x, Pump legs 1.8x).
- **Don't:** give two trainers next to each other in the list the same build by hand without a reason.

## 2026-12-04 Ranks, rarities and evolution stages each have their own drawn wordmark
- **Decision:** the 10 lift ranks (TINY ... GYM GOD), 8 rarities and 5 stages are pictures, each lettered in its own style (stone for TINY, metal plates for JUGGERNAUT, a bent bar for BAR BENDER, wings and halo for GYM GOD). `Shared/UI/Wordmark.Apply(label, kind, name)` lays the picture over the text label; a name without art keeps the text.
- **Reason:** owner: "the player rank font and trainer rarity + evo font ... like the other gym game where each rank has a different font".
- **Where:** art `Art/Wordmarks_4dec/`; `Shared/UI/Wordmark` (ids in `Wordmark.Art`).
- **Don't:** go back to one font for every rank.

## 2026-12-04 It's "SKIN", never "alter skin"
- **Decision:** every word a player reads says SKIN / SKINS (the coin-spending line, the profile's SKINS row, the Pump Shop tint line, the skin-bought toast). Internal ids (AlterSkin, Alter_<id>) stay.
- **Reason:** decided 4 Nov (SKINS tab: Looks > ALTERS / SKINS / TITLES; skins = the Robux and earned variants), [[Progress/2026-11-04 GYM ARC Top 3 rewards, chat tags, Olympian, Skins tab]]; leftovers found 4 Dec. Owner: "why is there still alter skin? its suppose to be SKIN not alter skin" / "did u forget when we changed alter skin to skins? like a month ago".
- **Don't:** write "alter skin" in any new text.

## 2026-12-04 (final+) Side-menu tiles are the same glass card
- **Decision:** SHOP / TRAINERS / ITEMS / STATS / MENU, the drawer tiles and TOP / DAILY / SETTINGS (all `SideMenu.makeTile`) use the `hud_box` glass card, no colour tint; the icon carries the colour; an open tile still lights its outline in its own colour.
- **Reason:** owner: "the side buttons look like an another game and not gym arc because the difference in ui".
- **Don't:** tint HUD tiles in their own colours (overrides the 13 Oct "keep the coloured tiles" note).

## 2026-12-04 (final) The HUD keeps the ORIGINAL glass card (owner picked it from a screenshot)
- **Decision:** `hud_box` and the top bar are back to the 30 Nov glass exactly (PANEL_SHEEN, HudCard alpha, 1.5 px outline, hairline, the glass rim overlay; top bar 48% see-through with the glass overlay and a faint 1.2 px white edge). The item bar and the boost row use that same piece (boost row smaller, level with the item bar, 7 px corners, labels on the tiles). Icons v3. The entries below about solid plates and white glass were tried tonight and REVERTED.
- **Reason:** owner, after the solid, no-rim and white versions: "i meant this one" (his screenshot of this exact state).
- **Lesson:** when the owner says "the old one", find the exact screenshot / state he means before changing anything.

## 2026-12-04 (last) White glass on every HUD card
- **Decision:** `hud_box` (NEXT GOAL, right column, item bar, boost row) and the top-bar pills are WHITE glass: white fading to pastel blue #BFD9F5, ~55% see-through, a white edge (25% see-through), no painted overlay. Every text inside a hud_box card gets a thin dark ink outline automatically (Theme.SetPiece, "Ink" UIStroke), so light labels stay readable.
- **Reason:** owner: "isnt white better for glass" -> "yes like the old one, the one that wasnt black". (Claude's view, told to the owner: dark reads better over snow / bright floors; the owner chose white.)
- **Checked:** Play, 4 Dec, one screenshot of the whole HUD.
- **Don't:** restyle one HUD piece on its own; change `hud_box` + the top bar together.

## 2026-12-04 (late night) Back to the glass, without the painted rim; icons v3 (lit like TDS)
- **Decision:** HUD cards (`hud_box`) and the top bar are the old see-through glass again (PANEL_SHEEN / pill sheen, ~48% see-through on the top bar), but with NO painted glass overlay (corner glints, shine wedge) and no inner light rim: only a faint plain white edge (UIStroke, 80% see-through). No lips. The solid Gemini plate (entry below) was tried for one round and dropped. Icons v3: blocky Roblox objects lit like TDS (top-left key, shadow side, rim, contact shadows), ids in `Art/HudIcons/drawn/boost_4dec/README.md`.
- **Reason:** owner: "ngl i like the old one more, the glass effects corners & edges just look ai".
- **Don't:** the painted glass overlay (`Theme.Overlays.glass`) on HUD cards / pills.

## 2026-12-04 (night) HUD cards and top bar: solid dark plates, no glass (Gemini's recipe)
- **Decision:** the shared `hud_box` piece (NEXT GOAL, right column, item bar, boost row) is a near-solid dark plate: gradient #323B4E -> #232936 -> #171B24, 8% see-through, 2.5 px #0A0C10 outline, 10 px corners, no white rim / shine / gold line. Item and boost tiles get a dark lip 3 px under them (gold #8A5A00 under the held item). The top-bar pills: the same fill (#2C3445 -> #1E2430 -> #141821, 6%), 2.5 px dark outline, no glass overlay, round ends kept (owner's Roblox-capsule call beats Gemini's 12 px).
- **Reason:** owner: "the glass looking effect makes it look ai generated. ask gemini..."; Gemini: the white rim + shine is the classic AI tell, see-through fills muddy the numbers, no lip = floating. Full answer: `Art/UIKit/glass_review_4dec/README.md`.
- **Where:** `Theme.Surfaces.hud_box`, `TopBar.Style`, `HotbarClient` (Lip), `ActiveBoostsClient` (asCard + Lip).
- **Checked:** Play, 4 Dec, one screenshot with all of them; 0 errors.
- **Don't:** bring back the glass rim overlay or a see-through HUD card.

## 2026-12-04 (night) Boost row: smaller than the item bar, level with it
- **Decision:** boost tiles are ~85% of an item bar slot (ActiveBoostsClient SIZE 0.66: 52 vs 62 px on the test screen), 7 px corners, icons at 78% of the tile; the timer / x2.5 / BOOST word sits on the tile's bottom edge like the item bar's "x17", so both rows' bottoms are on the same line.
- **Reason:** owner: "the corner is too round", "the icons dont fit", "they are not leveled the same", "the itembar frames are suppose to be bigger than boost's".
- **Checked:** Play, 4 Dec: both bottoms at y 726.
- **Don't:** put labels under the boost tiles again (it lifts the row off the item bar's line).

## 2026-12-04 (night) Drawer rows stay put; the item bar wears the side-menu tile look
- **Decision:** the MENU drawer's rows (INVITE, ROLL READY, CODES, FREE, PLUS, ADMIN) never take turns; each shows in its own row with the plain kit button (no SetChrome ring). The item bar's slots AND the boost row tiles use the HUD's own card piece, the same one as the NEXT GOAL card (`Theme.SetPiece(..., "hud_box")`: dark see-through glass, the glass rim); the held slot's border turns gold. Tried and dropped the same night: per-item colours, black-blue, white-pastel blue (owner, beside NEXT GOAL: "u think these look same?").
- **Reason:** owner: "the invite button sometimes turns into another one, like admin"; "sticks out of the frame"; "this itembar can be revamped into the new look", then "all of them can be same color like black ... or black-blue ... something that matches the game and the audience".
- **Where:** `SideMenu.AddFooter` (rotate = false), FriendClient / CodesClient / LikeRewardClient / PlusClient / AdminPanelClient, `HotbarClient` (face build + held edge).
- **Don't:** rotate menu rows; call SetChrome on a drawer row; let a row's AutomaticSize grow it (SideMenu.AddFooter sets None: every row is the drawer's width, content centred).

## 2026-12-04 (night) Icons: Roblox-game look with real lighting (TDS)
- **Decision:** HUD icons are blocky Roblox-style objects lit like in-game models (top-left key light, shadow side, rim light, contact shadows, thin dark outline), judged beside TDS's menu icons. v3 in progress.
- **Reason:** owner: v2 "too realistic and not like a roblox game's"; "tds icons ... not like an imagined icon in 3d with no lighting".
- **Don't:** evenly-lit clay renders; realistic materials (skin, metal).

## 2026-12-04 (later) One nameplate over the head, no titles
- **Decision:** one plate: the name (its colour) + gold ★ for Hall of Fame stars; under it, small: lift rank (its colour) · ALTER n · [CREW]. Titles and the PEAK height line are no longer shown overhead.
- **Reason:** owner: "remove titles because theres too much on ur head ... make another concept for overhead texts" (5 stacked tags).
- **Where:** `StarterPlayerScripts.NameplateClient` (keeps the old NameTag / TitleTag / CrewTag / LiftRankTag / AlterBadge switched off).
- **Don't:** add another overhead tag: add a word to line 2 instead.

## 2026-12-04 (later) Top-bar pills match Roblox's menu pill; the PLAY glow is subtle
- **Decision:** top-bar pills have fully round ends (TopBar IconCorners UDim(1,0)), like Roblox's own menu pill next to them. The PLAY glow is a deep red at 58-72% transparency, 28 px.
- **Reason:** owner: "they should have same corners with the roblox menu ones"; "this glows too much now or its the color of the glow".
- **Don't:** square the top-bar pills again; push the glow brighter than this.

## 2026-12-04 Hero buttons glow with a blurred image
- **Decision:** PLAY (and every red hero button) has one soft red glow image round it, breathing slowly. No ring strokes.
- **Reason:** owner: "glow is better than just a transparent outline", then "what i meant is the glow in roblox ui's" after stacked strokes.
- **Where:** `Theme` hero layers, `HeroSoftGlow` (asset 81131895241307, 9-slice 72/184, SliceScale 0.7, FitExtra 78); art `Art/UIKit/glow_4dec/`.
- **Checked:** loading screen screenshot, 4 Dec.
- **Don't:** draw glows with UIStroke.

## 2026-12-04 Pills and chips are 10 px plates
- **Decision:** `Theme.Surfaces.pill / chip` use 10 px corners and the panel sheen. (The top bar went back to round, see above.)
- **Reason:** owner: round "bubbly" pills look AI-made; the weight panel's squarer card doesn't.
- **Don't:** go back to corner 999 full pills.

## 2026-12-04 Icons match SHOP and TRAINERS (clay 3D)
- **Decision:** new and redrawn HUD icons use the soft matte 3D clay style of the SHOP bag and TRAINERS whistle.
- **Reason:** owner: ITEMS / STATS / MENU (flat vector + thick ink line) "look ai generated"; the boost row's icons "dont match with each other".
- **Don't:** use the 3 Dec `set_3dec` style as a reference.

## 2026-12-04 A failed MAX OUT throws you off the rack
- **Decision:** a fail takes you off the rack and you fall over backwards; everyone near sees "FAILED! <lift> · <lb>" over your head (a lift shows "NEW RECORD!" / "LIFTED!"). The LIFT-OFF winner wears a "LIFT-OFF CHAMP" pill.
- **Reason:** make the game clippable (Tizzy's hit grew on one funny readable moment YouTubers record for free).
- **Where:** `MaxOutService` (MaxOutResult attribute "result|weight|lift|record|clock", LeavePlayer on fail), `MaxOutWorldClient`.
- **Checked:** Play test 4 Dec: 9,000 lb fail, thrown off, lying on the floor, pop over the head.
- **Don't:** remove the fall to "save time" between attempts: the fall IS the clip.

## 2026-12-04 Controllers are first-class
- **Decision:** windows put the controller cursor on their first button and close with B; PUMP is Y / L2; MAX OUT opens with D-pad up; the first-time machine hint names the controller buttons.
- **Reason:** Tizzy: 30% of a hit game's players were on console, and fixing console onboarding raised D1. GYM ARC had no pump button on a controller at all.
- **Where:** `Kit.Modal` (Kit.UsingGamepad), `MachineClient` (MachinePump), `MaxOutClient` (MaxOutOpen).
- **Don't:** add an action with only a click / tap / keyboard key.

## 2026-12-04 FPS pass 3: only waste, same look
- **Decision:** removed per-frame work nobody sees: the gym cat animates only on screen (ShakeClient), the FROST TITAN statue turns with BulkMoveTo on its 18 anchored pieces (MegaLiftClient), CoachDialog.BottomClear caches the stamina group, TalentClient works out the bar's phone spot only when the bar can show, TourClient searches the Quests screen only while open, PlateClient skips machines past FAR.
- **Reason:** owner: "optimize... not degrading quality". 86% phone / tablet, P10 44 FPS.
- **Where:** those scripts (comments "4 Dec, fps pass 3"); backups in `ServerStorage.PerfPass_Before4Dec`; [[Progress/2026-12-04 GYM ARC - Optimization pass (same look)]].
- **Checked:** profiler before / after (ShakeClient 4.8 -> 0.8 ms/s, BottomClear 1.3 -> 0.06, statue 11.6 -> 9.4), 4 same-camera screenshots identical, no console errors.
- **Don't:** throttle visible animation, add MaxDistance that pops text, or turn CanQuery off on walls (the camera would clip through) to "save FPS".

## 2026-12-04 (night) The POWER RING: a skill moment on every set's last rep
- **Decision:** a ring closes on REP on the 10th rep of each set: PERFECT x3, GOOD x1.5, a miss costs nothing; out of stamina = SECOND WIND rings (up to 3, +35% / +20% stamina each). Mind-Muscle's timing shows as a soft ring too (one timing language on REP); CRITICAL = the kit's gold button "CRITICAL x3".
- **Reason:** owner: "the reps get repetitive and thats the reason i dont play my own game of boredom". Reps were mashing + a random crit + a 10 s dead wait.
- **Where:** `Shared/UI/PowerRing`, `Server/PowerRingService`, `Config/Gains.PowerRing`, small calls in MachineClient / MachineService; [[2026-12-04 GYM ARC - Reps less repetitive (POWER RING)]].
- **Checked:** server EXP x3.0 / x1.5 on rep 10, SECOND WIND 3.2 s instead of ~9 s (taps faked with a Studio hook; real taps not tested).
- **Real-tap test (4 Dec, later):** real mouse clicks on REP: PERFECT (tap at 1.10 s), GOOD x3 (1.22-1.26 s) and early/late MISSes all reached the server as claimed; SECOND WIND showed 3 rings and sent 3 results. Found: a masher's first tap after Grace ends every ring as a silent MISS (all 3 SECOND WIND rings gone in ~2 s). Fix: a tapped miss shows grey "EARLY" / "LATE"; after a SECOND WIND miss the next ring waits +0.6 s (`Gains.PowerRing.WindMissPause`). Backup `ServerStorage.PowerRing_Before4DecEarly`. On PC, Space gets you off the machine (by design), so PC players click.
- **Don't:** punish a miss, or show the ring during Auto Rep / the tutorial.

## 2026-12-04 (night) No hard cap: plate rack + zones; better gym = more gains
- **Decision:** load up to 130% of your max with a Gym League-style plate rack (− count + cards, LOAD BEST, CLEAR; forged tiers stay locked until forged). GREEN normal; ORANGE (≤115%) reps x1.15 slower, x1.05 EXP; RED (≤130%) x1.3 slower, x1.15 EXP, 1 in 3 fails at 30%. Gyms: Pro x1.25, Powerlifting x1.5, Golden Era x2, Gem Mine x2.5.
- **Reason:** owner (other games): plates you add like in real life, no limit, the better gym the more gains; "after 45 you buy plates" = our Plate Forge.
- **Where:** `Config/Machines` (OverTier, Zone, GymGains), `Config/Gains.Zones`, `Shared/UI/PlateRack`, MachineService, MaxOutClient; Config/GoldenEra / GemMine .Gains.
- **Checked:** the server refuses >130% and unowned plate tiers; rack and MAX OUT clear of PUMP / top icons at 844x390 and 667x375. The x1.25 / x1.7 bonus measured +34% / +51% EXP a second, so cut to x1.05 / x1.15 (not re-measured).
- **Don't:** let records, lift ranks or MAX OUT count over-max weights; sell plates for Robux in the rack.

## 2026-12-04 (night) Sounds are levelled by measurement
- **Decision:** every SFX's volume set from its file's measured loudness to one level per kind (big moments -18 dB, lifting feedback -22, per-rep -27/-30, UI -28; the music is about -23). 9 near-silent clips swapped.
- **Reason:** owner: "some sfx are like too quiet and i cant hear". Set done, rep tick, level up, title unlocked were effectively silent.
- **Where:** `Config/Sounds`; [[Sounds/2026-12-04 SFX loudness pass]].
- **Don't:** pick a volume by guess: measure the file first (the method is in the note).

## 2026-12-04 (night) Chrome bars, no jump button on machines, one outline on NEXT
- **Decision:** bars, sleeves, collars, handles, horns, guide rods = `GymArc_Chrome` (baked reflection bands, works on low graphics; painted parts stay matte). On touch, Roblox's jump button is hidden while on a machine (STOP leaves) and always comes back. The NEXT card's alter art fills to its one outline.
- **Reason:** owner: metal "look plastic", "metal reflection makes the game look premium"; "remove their roblox jumpbutton ... make sure ... appearing again"; "the purple double outlines dont match".
- **Where:** MaterialService.GymArc_Chrome (parts carry PreChromeColor), `JumpButtonClient`, `ProgressClient`.
- **Don't:** use Reflectance or client-made MaterialVariants (they didn't render); upload textures under the group, not your own account.

## 2026-12-05 One weight picker (the plate rack), plates v6, trainer feeding removed
- **Decision:** machines with plates pick weight only with the plate rack: the card's - / + are gone, PLATES sits in +'s spot, a tap on the weight opens the rack, LOAD BEST stays. Plates v6: the smooth plate mesh for every plate, 2.4x thicker, max 8 a side, real bumper colours, chrome hub on the outer plate, detail within 32 studs. Trainer snacks / FEED removed; owned snacks are refunded in coins once at join (150 / 500 / 1500).
- **Reason:** owner: "both plate rack and weight + and - ... decide which one", "our plate rn look very ugly", "remove trainer feeding system". Rival study 4 Dec: 3 of 5 load plates, nobody has both; Power Lifters' few thick real bumpers are the look to beat. Ours were 13 thin 12-sided discs a side.
- **Where:** `Shared/UI/PlateRack` (Bind / Refresh), `Shared/UI/MachineHud` (PLATES position, pulse), `Shared/PlateLook` (v6 branch, Thick, V6Color / V6Shine, chrome hub), `PlateClient` (compress to 8, NEAR 32), `TrainerService` (refund), TrainersPanel / TrainerClient / Style (feeding gone). Backups: `ServerStorage.PickerPlates_Before5Dec`, `ServerStorage.TrainerFeed_Before4Dec`. [[Research/Gym games study 2026-12-04 (weights + plates)/00 Gym games study - weights + plates]]
- **Checked:** Play on PC + phone layout: card with PLATES, rack opens / closes, plates smooth and thick on the deadlift, 0 errors.
- **Then (5 Dec, owner: "yes, do it now"):** the bar shows exactly the rack's plates: one split `PlateLook.Split` (45/25/10/5, black 100s only to keep a side at 8 or fewer, forged steps = 100s in the tier's metal) used by `PlateClient` and `PlateRack` (cards 100/45/25/10/5 + next tier locked; counts always follow the bar). Checked in Play: 483 = BRONZE 100 x2 + 10 + 5 on both; a real tap to 275 = 45 x2 + 25 on both.
- **Not done:** Refund not tested with a real save that has snacks. FPS of v6 plates on a phone not measured.
- **Don't:** bring back thin plates or a second picker.

## 2026-12-05 Forged plates are named by weight (100 LB ... 200 LB), not Bronze ... Diamond
- **Decision:** PlateTiers names = the plate's weight: 100 / 120 / 140 / 160 / 180 / 200 LB (`plate` field = that weight; ids, colours, prices unchanged). A forged step's bar loads those plates; the free big plate is a teal 75 LB.
- **Reason:** owner: "make it weight based names and not like silver bronze or anything. play untitled gym game" (its shop: 50kg, 100kg, 250kg, 500kg, 1t, 1.5t). The weights are the largest that still put at least one forged plate on every bar at every forged step (the lightest side per tier: 136 / 157 / 170 / 183 / 196 / 210 lb).
- **Where:** `Config/PlateTiers` (names + plate), `Shared/PlateLook` (Split), `Shared/UI/PlateRack` (cards), `Config/UI`, `Config/LiveEvents`, Workspace Forge rack tags + numbers. Backup `ServerStorage.PickerPlates_Before5Dec.PlateTiers`.
- **Checked:** Play: rack "100 LB x2 + 10 + 5" = the bar; next locked "140 LB"; 0 errors.
- **Don't:** name plates after metals or gems again; two different plates with the same weight name.

## 2026-12-05 PLATE SHOP at Coach Dex (like Untitled Gym Game): buy plates with EXP + coins from minute one
- **Decision:** Coach Dex's front desk (beside the spawn) is the PLATE SHOP (prompt on F; Dex's Talk stays on E). Buying a plate needs total EXP (`PlateTiers.NeedExp`) + coins, checked on the server. The Forge window became the PLATE SHOP: a grid of plates named by weight, locked ones as dark silhouettes, REQUIREMENTS with ticks, one BUY. "Plate Forge" texts in the HUD / goals / rack now say Plate Shop.
- **Reason:** owner: "the plate system in untitled gym game and the looks too and how u have to buy plates using cash & strength requirement" + "coach dex is a good plate shop guy?". Played UGG ~16 min: its weights shop is at the spawn, plates named by weight, "Requirements! Strength + $", silhouettes for plates you don't have.
- **Where:** `Config/PlateTiers.NeedExp`, `PlayerData.BuyPlateTier`, `PumpShopService` (ShopTitle / ShopKey prompt, GoForge -> Dex), `PlateForgeUI` (window), `Workspace.Gym.StarterGym.Props.FrontDesk` (Counter tag, DeskSign face fixed), texts in MachineClient / NextGoalClient / PlateRack / Config.UI / Config.PumpShop. Backups `ServerStorage.PickerPlates_Before5Dec`. [[Research/Untitled Gym Game play 2026-12-04/00 Untitled Gym Game - plate system, looks, buying (played)]]
- **Checked:** Play: window on PC + phone size, requirement ticks, BUY reason, 0 errors; desk sign reads PLATE SHOP.
- **Not done:** grip-plate shapes per band, more / free early plates, the rack as plate pictures; pressing the F prompt by hand (the test tool's keys don't reach Roblox's prompt UI).

## 2026-12-05 Grip plates, plate pictures in the rack, 100 LB free
- **Decision:** forged plates (100-200 LB) are tri-grip plates (CSG union `GymAssets.PlateGrip`); free plates stay round bumpers. One UI plate drawing `Shared/UI/PlateArt` for the shop + rack. The rack's cards are plate pictures (tap = add a pair, "x2" badge), buttons LOAD BEST + REMOVE (outer plate off). 100 LB costs 0 coins (EXP only).
- **Reason:** owner: "Yes, build them" (grip-plate looks, early free plates, the rack as plate pictures with remove-last, from the Untitled Gym Game study).
- **Where:** `Shared/PlateLook`, `PlateClient` (Grip pool), `Shared/UI/PlateArt` (new), `Shared/UI/PlateRack`, `PlateForgeUI`, `Config/PlateTiers` (Bronze price 0). Backups `ServerStorage.PickerPlates_Before5Dec` (PlateRack_v7 ...).
- **Checked:** Play: bar shows grip 100s, rack taps / REMOVE exact, shop grip art + FREE, PC + phone, 0 errors.
- **Not done:** more plate steps (needs the weight ladders rebuilt; after launch).

## 2026-12-05 Plates: one tap, steel, weight numbers in a ChatGPT font; forearms smaller; calmer trainers; leaderboard heads + scroll
- **Decision:** the plate rack opens by itself on plate machines and stays open while lifting; plates sorted light -> heavy; plates are painted steel (Metal + 0.2 reflectance, not the chrome variant); every plate shows its weight on its band in the new ChatGPT plate font (`Shared/UI/PlateFont`, also the rack + total); forearm look max 2 -> 1.5; trainer cards calm (dark face, edge colour, small stage word, no pips / effects); leaderboard wall: head pictures + 25-row scroll.
- **Reason:** owner's 8 notes of 5 Dec (see [[Art/PlateFont_5dec/README]]).
- **Where:** PlateRack, MachineClient (no fold on lift), PlateLook (steel, Rim number), PlateClient, PlateNumbersClient, PlateTiers.DigitIds, PlateFont (new), Config/Muscles, TrainerTile, WorldBoardsClient (+ board SurfaceGuis Active). Backups `ServerStorage.PickerPlates_Before5Dec`.
- **Checked:** Play PC + phone, 0 errors; leaderboard filled with test rows (TestLeaderboards, cleared after).
- **Not checked:** scrolling the wall boards by hand with a mouse / finger; the '8' glyph was still in moderation review.

## 2026-12-05 The plate rack is a slim bar on top of the stamina bar; competition-plate look
- **Decision:** no boxed rack window. The plates sit in one bar (the stamina bar's own panel style, same width) right above the stamina bar: a red minus (take the last plate off) + the plate pictures (tap = add a pair, "x2" badge). The weight card, MAX OUT and the talent bar stay as before. Plate pictures look like competition bumper plates: solid colour, a big chrome hub, the weight on both sides of the hub (plate font); the 3D outer plate's chrome hub is bigger (0.3 x diameter).
- **Reason:** owner: "the ui rn look bad ... it dont look like any other game and that menu is just taking up space", then "looks messy now" (a frameless row floated over the scene), then sent references of competition / calibrated plates.
- **Where:** `Shared/UI/PlateRack` (build / place / cards), `Shared/UI/PlateArt`, `Shared/PlateLook` (hub). Backup `ServerStorage.PickerPlates_Before5Dec.PlateRack_v8`.
- **Lesson:** a new HUD piece must reuse an existing HUD piece's frame and line up with it (here: the stamina bar); a frameless row over the 3D scene reads as messy.

## 2026-12-05 (later) Plates on the left side; free AUTO TRAIN off; heavy plates shine; back bigger, chest smaller
- **Decision:** the plate rack is a fixed column on the LEFT edge (between the NEXT card and STOP; never moves), bigger plates (56 px), the red minus at the bottom. The free 3-min AUTO TRAIN trial is off (`AUTO_TRIAL_FROM_SPURT = math.huge`). Plate pictures say "10 LB" under the hub (one label). In 3D the outer plate shows "100LB" under the hub (plate font L/B glyphs). Forged plates (100-200 LB) = Metal + 0.35-0.55 reflectance, deeper colours, glint sparkles on the outer plate (PlateLook.Fx, bronze/silver added). Body: chest look max 1.52 -> 1.1-1.15, lats 1.32 -> 1.9, rhomboids 1.7 -> 2.3, lower back 1.65 -> 2.0, rear delts 1.45 -> 1.6.
- **Reason:** owner: "the plate menu moves around ... it has to be in the side ... like gym star and gym league", "remove the free auto train", "plate text not in correct positioning ... say 10LBS", "the expensive and heavy weights should be shiny ... OMG THIS PRO GUY", "back muscles look flat and the chest ... sticks out like a woman's chest".
- **Not checked:** phone size of the left column; how the body change looks on a mid-level (non-monster) player.

## 2026-12-05 (night) Free plate loading; AUTO REP button always shows; phone layout fixed
- **Decision:** the plate rack loads plates freely, like Untitled Gym Game. Every plate you own is always in the column (5, 10, 25, 45, then 100 / 120 ... you bought, then the next one locked). A tap adds a pair. REMOVE takes off the LAST plate you put on. The bar shows exactly those plates (`Loadout` / `LoadoutTier` / `LoadoutTotal` attributes set locally on the machine; PlateClient draws them). The card shows the real total (e.g. 45+45+10 a side = 245). The gains use the weight step at or below it. Re-split only when the weight changes another way (LOAD BEST, joining). Over your max = refused. The locked AUTO REP (PASS) button now shows from the start (it was hidden until Growth Spurt 3; still hidden in the tutorial). On a phone the rack runs from under the NEXT card to the boost row, STOP / EXERCISE move right of it (`hud.leftInset`), and TALENT goes above PUMP when the weight card sits beside REP.
- **Reason:** owner: "where is the auto train button that shows that it exists to show people that the gamepass exists?" and "they can just freely put on plates and rn, when i decrease from 3 45 lbs to 2, it become 1 120 lb and 1 45 lb" (the rack used to re-split the weight into the canonical plates on every refresh).
- **Where:** `Shared/UI/PlateRack` (platesFor, publish, fromWeight, change, REMOVE, place), `PlateClient.wanted`, `MachineClient.refreshTier`, `Shared/UI/MachineHud` (setAuto, apply), `TalentClient.update`. Backups `ServerStorage.PickerPlates_Before5Dec.*_v9`.
- **Checked (Play, Flat Bench):** 3x45 -> REMOVE -> 2x45 on rack and bar; +10 +25 -> 45 45 25 10; REMOVE -> the 25 comes off; 100 over the max refused; card 245 = plates; phone 844x390 and PC: no overlaps, 0 errors. ![[Research/Untitled Gym Game play 2026-12-04/31_free_rack_remove_2x45.jpg]] ![[Research/Untitled Gym Game play 2026-12-04/32_free_rack_245_real_total.jpg]] ![[Research/Untitled Gym Game play 2026-12-04/33_free_rack_phone.jpg]]
- **Don't:** re-split a hand-loaded bar on refresh. Other players see the server's weight step (the canonical plates), not your exact loadout.

## 2026-12-05 (night, later) The plate rack is a bigger 2-column grid
- **Decision:** the rack shows 2 plates a row (UIGridLayout, `COLS = 2`), and it scales to fill the space from under the NEXT card down to just above STOP (PC) or the boost row (phone), up to 1.4x. On PC a plate is now about 80 px (was about 55). The locked plate shows its weight once (the extra label under the padlock is hidden).
- **Reason:** owner: "the plate rack is small". One column of 8 plates can't be big without running into STOP.
- **Checked:** PC and phone 844x390 in Play, no overlaps; tap +10, then REMOVE, gives back 2x45; 0 errors. ![[Research/Untitled Gym Game play 2026-12-04/34_rack_2col_big_pc.jpg]] ![[Research/Untitled Gym Game play 2026-12-04/35_rack_2col_big_phone.jpg]]
- **Where:** `Shared/UI/PlateRack` (COLS, PANEL_W, place). Backup `PickerPlates_Before5Dec.PlateRack_v10`.

## 2026-12-05 (night, later) Phone: the weight card stays on the right edge, REP in the jump button's spot
- **Decision:** on a touch screen REP's bottom lines up with the (hidden) jump button's bottom (fallback `MachineHud.TouchRepBottom = 24`), instead of sitting 12 px above it (`TouchLift` 150 before the controls are known). The weight card, AUTO REP and MAX OUT then fit in the right column above PUMP / REP and never go beside them in the middle. TALENT goes back left of PUMP.
- **Reason:** owner (phone screenshot): "the 2nd pic things are taking up the middle of the screen, ruining player experience". The jump button has been hidden on machines since 4 Dec (JumpButtonClient), so its spot was free.
- **Checked:** Play at phone size 844x390: no overlaps, the middle is clear; 0 errors. Not checked on a real phone (Studio has no touch controls, so the fallback spot was used). ![[Research/Untitled Gym Game play 2026-12-04/36_phone_card_on_right_edge.jpg]]
- **Where:** `Shared/UI/MachineHud` measure(). Backup `PickerPlates_Before5Dec.MachineHud_v10`.
- **Don't:** put HUD cards beside the REP column on a phone; free vertical room first (the hidden jump button's spot).

## 2026-12-05 (night, last) Plate font, no bar overlap, locked plate = message, REMOVE word, kit badge, tutorial arrows into MENU, plate trees rebuilt
- **Decision:**
  - Plate numbers (rack pictures and the 3D plates) use the game's display font (Montserrat Heavy Italic, the BAR BENDER tag font) with a dark outline, "45 LB".
  - On the bar, each plate is spaced by its widest part (the hub and number face of the outer plate), so a 45 that shows past a 25 no longer cuts into it.
  - Tapping a locked plate plays the "denied" sound and shows a toast ("140 LB PLATE · Buy it at the PLATE SHOP (Coach Dex's desk)"), with no teleport.
  - The minus button is a kit red button that says REMOVE.
  - The "x1" count is a kit tag (`Kit.Tag`).
  - Tips that point at a menu tile (GENETICS, INVENTORY) take the tile out of the MENU drawer and point the gold arrow at it.
  - All 13 plate trees are rebuilt with the new plates from their pegs: 11 plates each (3x45, 2x35, 2x25, 2x10, 2x5 where they fit), heaviest at the bottom, nothing overlapping.
- **Reason:** owner: "where is the barbender font? ... looks ai sloppy", "its overlapping", "dont teleport to the plate shop when u click on that locked plate", "the remove plate button is just a - ... a kid knows what it does", "the plate tree is using the old plates", "this type of style looks placeholdery" (x1), "the tutorial tells u to click genetics but u dont know where it is ... genetics button is now in the MENU".
- **Where:** `Shared/UI/PlateRack`, `Shared/UI/PlateArt`, `PlateNumbersClient`, `PlateClient.build`, `ChapterTipsClient.pointAt`, workspace PlateTree / machine-peg PlateNN models. Backups `ServerStorage.PickerPlates_Before5Dec.*_v10/_v11`, `ServerStorage.OldPlates_Before5Dec` (incomplete: one copy per path).
- **Checked (Play, Flat Bench):** 45 + 25 a side, no cut-in; the locked 140 toast shows and you stay on the bench; phone 844x390 rack + REMOVE with no overlaps; 380 static plates with 0 overlaps. The "Error" sound didn't exist, so it now uses "Denied". ![[Research/Untitled Gym Game play 2026-12-04/37_plate_trees_new_plates.jpg]] ![[Research/Untitled Gym Game play 2026-12-04/38_bar_45_25_no_overlap_rack.jpg]] ![[Research/Untitled Gym Game play 2026-12-04/39_locked_plate_toast.jpg]] ![[Research/Untitled Gym Game play 2026-12-04/40_phone_rack_remove.jpg]]
- **Not checked:** the GENETICS/INVENTORY arrow in a real new-player run (the code compiles).
- **Don't:** teleport a player for tapping a locked item; leave a tutorial step pointing at a tile that's hidden in a drawer.

## 2026-12-05 (night, last+1) The tutorial uses the plate rack too
- **Decision:** the tutorial's Flat Bench shows PLATES (the rack) instead of - / +. The rack does NOT open by itself during the tutorial (PLATES or a tap on the weight opens it); after the tutorial it auto-opens as before.
- **Reason:** owner, on the tutorial's Flat Bench screenshot: "where the new system at?". The tutorial was the only plate machine still on - / +, so every new player learned the old system first.
- **Where:** `ReplicatedStorage.Shared.UI.PlateRack` (canRack, Open, auto-open).
- **Checked:** Play as FreshPlayer: card shows the PLATES button, the rack opens with 5/10/25/45 and the locked 100 LB.
- **Don't:** bring - / + back on plate machines in any mode.

## 2026-12-05 (night, last+2) Top-player playtest: one thing on screen at a time, windows fixed, stale wall retired
- **Decision:**
  - An open Kit window is a moment (`UIBus.MomentOn`), and so is Dex talking in a tour. During a moment these hide or wait: the starter card (it also waits for any top card), the off-screen goal arrow and SKATE. Automatic popups wait for the moment to end.
  - The window shade fades on all four sides (a CanvasGroup).
  - The loading-screen window prewarm restores scales with `< 0.05`, not `== 0.01`, and runs one pass at a time. Every window resets a shrunk root when it opens.
  - The "Strongest lifters" muscle wall over Dex's desk is retired to `ServerStorage.Retired`, and its 6 store writes per player are gone.
  - The weight card says "WEIGHT 2/12", not "Tier".
  - No LIFT-OFF card or calls in the tutorial or Chapter 1.
- **Reason:** owner: "test ... to a maxed out top 5 leaderboard player", "even the smallest details". These were seen in Play:
  - the starter card next to the Christmas window and the Runway invite;
  - three cards at once;
  - Dex's box over the Agency window;
  - a hard dark box behind every window;
  - a blurred screen with an invisible window;
  - the wall's #1 showing "0 exp" (its spurts*10000 + level score broke when groups moved to EXP), half hidden behind the COACH DEX sign.
- **Where:** `Shared/UI/UIBus` (MomentOn), `Shared/UI/Kit` (vignette, PrewarmAll/PrewarmPass, modal.open), `Shared/UI/GuidePath`, `SkateClient`, `StarterPackClient`, `ServerScriptService.Server.ShowOffService`, `MachineClient` (tier tag), `MaxOutClient`.
- **Checked:** Play as a top test player (201M EXP, alter 15, ★12): soft shade, SKATE hidden behind windows, popups wait for Dex's tour line, no shrunk windows after the loading screen, 0 errors. Note: [[Playtests/2026-12-05 GYM ARC - Fresh player to top-5 playtest]].
- **Don't:**
  - compare a Roblox float property (UIScale, Transparency) with `==` to a decimal;
  - let a guide's Dex box hide inside windows (guides talk inside windows on purpose);
  - put a leaderboard behind a sign.

## 2026-12-05 (night, last+3) Top-player pass 2: Star Track reachable, moments cover every full screen, arm wrestling framed
- **Decision:**
  - STAR TRACK gets a kit button in the HALL OF FAME choice window (top-left). Its old only button was on the old Hall screen, which now opens only when you enter.
  - A player who can ENTER the Hall gets their Hall card at TAP TO GROW priority (100), above the 24 h launch countdown card (90).
  - `UIBus.MomentGuis` adds AlterReady, HallCeremony, IntroCutscene, StoryScene and ArmWrestle. The news windows, the Agency card and Dex's "come back tomorrow" line also ask `UIBus.MomentOn()`.
  - Dex's line waits 2 s after any window change; a window opening over it hides it and it plays later. Story captions hide while a window is open.
  - One-time news windows keep a 2-minute gap (`UIBus.NewsGap`).
  - **Kit text-fit fallback:** the size cap is multiplied by the label's UIScales (it counted screen px), and a still-shrunk window is measured later.
  - Star Track stars are a ★ glyph in the tier colour (the gold star picture tinted cyan came out green). One wording: "Keep 1 Legacy card".
  - The TITAN offer card clears the height bar and re-places itself while showing; it waits for moments and top cards.
  - Arm wrestling, while seated: the camera keeps back by body size and your own name tag hides. A time result says who was ahead ("Big Lou was ahead at the end. Tap fast to push!"); the opponent lines are 13 px light text.
  - Hall window 376 tall (KEEPS line was on the edge); KEEP GOING at 100% says "Alter 16 is ready".
  - Also: the hotbar hides on the runway (and for spectators rating), judges' name tags no longer overlap, the old posing stage's emote prompt is gone.
- **Reason:** owner: "u are basically replacing me": everything testable gets tested and fixed, not listed. All seen in Play as a top player (5B EXP, alter 15, ★12, phone 844x390).
- **Where:** `Shared/UI/UIBus`, `Shared/UI/Kit` (fallback fit), `HallChoiceClient`, `ProgressClient` (card priority), `StarTrackClient`, `Config/HallOfFame` (TrackLegacy), `StoryClient` (caption), `TourClient` (promise line), `AgencyClient`, `OfferClient`, `RunwayClient`, `SocialClient` (arm wrestling), `HotbarClient`, `NpcService`, `TownService`.
- **Checked:** each fix re-run in Play; 40 s seated at a table with nothing else opening; a tapped win vs Tess (+100); Star Track tile names full size; 0 script errors. Screenshots: [[Playtests/2026-12-05 GYM ARC - Fresh player to top-5 playtest]].
- **Don't:**
  - give a screen its only entrance on another screen that can become unreachable;
  - let a countdown card outrank a card the player must act on;
  - tint a coloured picture to make another colour (tint a white/neutral shape);
  - cap TextScaled text in screen px without the UIScale.

## 2026-12-05 (founder shift 1) Mid-game playtest at phone size: ghost trainer, top-of-screen pile-ups, recovery hint, TRAIN, Dex's line
- **Decision:**
  - your own trainer near the camera is hidden fully (FADED 0.9 -> 1);
  - the NEW PERSONAL RECORD banner holds the top of the screen while it shows (toasts wait) and skips itself when another top card (THE RUNWAY) holds it;
  - THE RUNWAY invite sits top-middle (x 0.5 +24), not at x 160;
  - toasts while training move +24 (was -120);
  - the recovery tip is a kit pill right above the stamina bar: "NEXT: TRAIN BACK, LEGS";
  - machine prompts say TRAIN (was OCCUPY; arm tables keep OCCUPY);
  - Coach Dex's come-back line: "Nice! Tomorrow a free roll + 3,000 coins wait for you. Keep lifting!" (was "Great work! Come back tomorrow...").
- **Reason:** founder playtest as a Growth Spurt 2 player at 844x390:
  - a 10%-visible yellow trainer blob in front of the camera at spawn looked like a glitch;
  - NEW WEIGHT UNLOCKED landed on the record banner and the GROWTH SPURT card;
  - the runway invite covered the GROWTH SPURT card and the plate rack;
  - the recovery hint was loose white text across the lifter's body (read as debug text);
  - "OCCUPY" is a hard word for a 9-year-old;
  - "Come back tomorrow" 3 minutes into a session is a quit cue (17% claim the promise on the live build).
- **Where:**
  - `TrainerCameraFade` FADED;
  - `MachineClient.showPersonalRecord`;
  - `RunwayClient` card;
  - `Shared.UI.Notify.TrainingShift`;
  - `Shared.UI.HudBottom` tipPill;
  - `MachineSignsClient` actionLabel, `MachineService` ActionText, `Config.Onboarding` "tap TRAIN";
  - `TourClient` promise line.
- **Checked:** Play at 844x390, each screen re-shot after the fix: no ghost, toast in the free gap, invite in the middle, pill above the bar. 0 script errors.
- **Don't:** put a top-of-screen card or banner up without `UIBus.TopClaim` / `TopBusy`. In Studio tests with TestPhoneSize, click by instance path (coordinate clicks miss left-side buttons).

## 2026-12-05 (founder shift 1, part 2) After-GROW pile-ups, GROW camera headroom, roll over READY TO GROW, loose plate under the whiteboard
- **Decision:**
  - your own name tag is hidden while any moment is up (`OwnTagClient`);
  - Dex's guide box (`Guide.Root.CoachDialog`) counts as a moment in `UIBus.MomentOn`, so the DAY 1 CLAIM card waits for it;
  - SKIP drops just below any Dex box (Guide / Tutorial / Tour) it would overlap (`Shared.UI.SkipPill`);
  - the GROW shot frames the body from 1.15x its height (was 0.85; push-in from 1.45, was 1.1);
  - READY TO GROW steps aside (its Root hides) while a roll, a window or another moment gui is up, and comes back after (`ProgressClient`);
  - loose-plate spot (-11, -24) moved to (-11, -26.5) (`Config.Economy.Rerack.Spots`).
- **Reason:** founder playtest, Growth Spurt 2 -> 3 at 844x390:
  - your own name tag sat over the GROW window; the DAY 1 card drew over "CREWS are open!"; SKIP covered Dex's +25;
  - the GROW shot cut the head at the top edge;
  - the join trainer roll opened on top of READY TO GROW: two cards at once, and the GROW tap hit the roll;
  - a loose plate lay 0.1 stud inside the whiteboard's foot.
- **Checked:** Play at 844x390: roll card alone, READY TO GROW back after CLOSE, the GROW shot shows the full body with antlers and the height line below, SKIP under Dex's box. 0 script errors. Saved v2510.
- **Left as is (checked):** "an NPC inside the whiteboard" was Ricky Reps standing 7 studs behind it (lines up from one camera angle only, no overlap). Benny's tag over the HUD at spawn is a world NPC behind the HUD, not an overlap of two UI pieces.
- **Don't:** frame a body shot with less than ~1.1x its height of camera distance at FOV 70 (phone top bar eats the rest).

## 2026-12-05 (founder shift 2) Growth Spurt 3 join: goal hidden by the launch countdown, blank art on a cold first roll
- **Decision:**
  - the launch countdown card's priority is 5 until its last hour (90 in the last hour and the warm-up, 130 at the gather moment); it was 90 all day;
  - phones preload the 9 Starter agency trainer portraits at join (they skipped all portraits since the 16 Nov lag pass);
  - the loading-screen preload also loads the UI icon sets (`Config.UI` Icons, IconArt, Icon3D, BoostIcons, MenuIcons).
- **Reason:** founder playtest as a Growth Spurt 3 player at 844x390, 7 h before launch:
  - the right column showed only "CHRISTMAS · Opens in 7:00:12"; the player's goal "GROWTH SPURT 4 · Do 50 back reps" was hidden (countdown 90 > next goal 60 > Growth Spurt 10). For 24 h before every live event, every mid-game player would lose their goal: that is the GS2 -> GS3 wall (59.5% stop);
  - the first roll after a cold start showed an empty portrait and a blank red dot for the stamina icon for ~1-2 s.
- **Where:** `LiveEventClient` (CardPriority), `TrainerClient` (portrait preload), `Shared.Preload` (list).
- **Checked:** Play at 844x390: the right column shows the NEXT BOSS / goal card with the countdown waiting; the roll card's portrait and both stat icons are there on the first frame; THE RUNWAY invite's NOT NOW closes it. 0 script errors. Saved v2514.
- **Left as is:** right after Benny's join scene you stand beside him (his body behind the left buttons): it is the scene's end, real players see it once (Studio test saves replay it every join).
- **Don't:** give a countdown or "coming soon" card a priority above the player's own goal unless the event is about to start.

## 2026-12-05 (founder shift 3) Launch gate + Growth Spurt 3 run: 13 fixes, the owner's real save restored
- **Decision:**
  - intro: Benny over-the-shoulder shot; `PendantCameraFade` (a lamp near the camera fades, radius 3.5);
  - story captions only count small top-row pieces in the top 35% when they look for room;
  - REP: a queued tap whose rep state was dropped starts on its own 0.4 s after the rep (`MachineClient` Heartbeat): 10 taps gave 7 reps and the set froze at 7/8;
  - Benny's challenge: anything between the camera and him fades while it shows; the shot aims at his chest (0.8x height down), the match camera at 0.45x;
  - non-Benny arm-wrestling: other people's overhead tags within 7 studs hide while seated; the camera drops by 0.4x body height (`SocialClient`);
  - new `LiftViewClear`: machine parts between the camera and your head / root fade to 0.75 (the pull-up and leg-press views were blocked);
  - rank-up card hides the task card while it shows (`LiftRankClient`);
  - the 10 lift-rank emblems uploaded and wired (`Config.LiftRanks`); RANKS window and leaderboard rows show them;
  - PLATE SHOP preview counts like the header: "PLATE 4 OF 7" (the free plate is plate 1), not "PLATE 3 OF 6";
  - GO TO a machine: if you landed seated on ANOTHER machine, you're taken off it and put on the one you picked (`GoToService`). GO on the Members Gym Flat Bench sat you on the Incline next to it;
  - the trainer roll cutscene fades anything between the camera and the trainer (never floors / mats) (`Shared.VFX.RollCinematic`): a join roll's first shot was a third black (a pillar at the lens);
  - a body standing on a client-only story table steps down beside it (`StoryClient`): after Benny's challenge you landed ON his table (the server can't see that table when it picks the spot);
  - `TestExisting` alone is now temporary data (`PlayerData`).
- **Reason:** launch-gate play-through (fresh player to the Beach) and a Growth Spurt 3 run at 844x390.
- **The real save:** I set `TestExisting` without `FreshPlayer`, which loads the owner's REAL save (rongstrix) and saves it. Admin test commands (alter 0, Growth Spurts 3, EXP 60K, best 60K, coins, plates) were written into it at 08:59 UTC. Restored from the DataStore's 4 Dec 20:15 UTC version (213,551 coins, Growth Spurts 6, Alter 3, every muscle as it was); checked after a stop. The first restore was overwritten by the session's exit save (a save with no lock is not refused): restore only while NO session holds that save (run Play as FreshPlayer, then write).
- **Where:** `MachineClient`, `StoryClient`, `SocialClient`, `LiftViewClear` (new), `LiftRankClient`, `Config.LiftRanks`, `PlateForgeUI`, `GoToService`, `Shared.VFX.RollCinematic`, `PlayerData`, `IntroCutscene`, `PendantCameraFade`.
- **Checked:** Play at 844x390: 10 taps = 10 reps; Benny challenge and match framing; RANKS via TOP shows all emblems; "PLATE 4 OF 7"; GO Flat Bench seats you on the Flat Bench; the roll's hero shot clear and 0 world parts left faded after it; beside Benny's table after his scene; GS3 player (FreshPlayer + TestExisting + TestSpurts 3 + TestMuscleShare 0.3) 32% -> 65% in ~2.5 min on one bench with the slow auto pace. 0 script errors, analytics events firing. Test attributes cleared. Saved v2527 (not published).
- **Left as is:** LIFT-OFF's card leads the right column for ~105 s of every 10 min (45 s warning + the 60 s round): it is about to start, so it may. Benny's world name tag beside the coin pill (a world NPC behind the HUD, as before).
- **Don't:** set `TestExisting`, `TestSpurts` or any Test* attribute without `FreshPlayer` (now guarded for TestExisting), and never run admin commands on a Studio session that loaded a real save.

## 2026-12-05 (founder shift 4) Lift views on machines, "X FULL · TRAIN Y", your trainer beside you in the lift camera
- **Decision:**
  - `LiftViewClear` rewritten: it works in any camera while you are on a machine (the lift cameras are Scriptable; it used to run only in the Custom camera). Your own machine's parts are box-tested against the lens-to-head and lens-to-root lines (bar plates too: they are CanQuery off, so rays miss them); an NPC body between the lens and you fades whole (never a player). Fade 0.75, restored when clear.
  - The goal strip says "LEGS FULL · TRAIN CHEST" (gold) when the machine you are on can't fill the spurt any more.
  - `TrainerFollowClient.machineSpot`: your OWN trainer's spot on a machine is scored by the lift camera (beside you on screen best, a little further from the lens fine, between the lens and you never). Other players' trainers keep "behind the lifter".
- **Reason:** GS4 -> GS5 run at 844x390: once legs were full the bar sat at 33% with no hint why; on the deadlift Coach Lou stood straight behind the lifter in the lift camera, his body over yours; on the leg press the plates hid the head.
- **Where:** `StarterPlayerScripts.LiftViewClear`, `ProgressClient` (strip), `TrainerFollowClient`.
- **Checked:** Play (FreshPlayer + TestExisting + TestSpurts 4 + TestMuscleShare 0.2): the strip read "CHEST FULL · TRAIN BACK" and its list sent you to the Deadlift; on the Deadlift the trainer cheers from the side ("Great set!"), not over the lifter; on the Flat Bench a lens-to-head check finds nothing in the way. 0 script errors. Test attributes cleared. Saved v2531 (not published).
- **Don't:** judge a lift view from a camera read through execute_luau: the tool switches the camera type and back, so the view it reports is not the player's. Screenshot first, then measure.

## 2026-12-05 (founder shift 5, part 1) Arm wrestling, GROW pile-up, view clearing in the normal camera, boss tags, a storefront sign
- **Decision:**
  - The arm-wrestling table's prompt says WRESTLE (it said TRAIN).
  - Dex's "tomorrow a free roll" line steps aside (and plays later) if a moment screen opens under it (it opened the same second as the opponent picker).
  - The runway's countdown pill hides during an arm-wrestling match (two clocks, "0:06" beside "0:07").
  - Your own trainer, seated at an arm-wrestling table, picks his spot like on a machine (beside you on screen); a spot nearer the lens than you is never picked (he stood big beside the lens).
  - Machine signs hide during any moment outside the tutorial (after GROW the DEADLIFT sign's diamond sat on your body under Dex's box).
  - `LiftViewClear` in the normal camera: machines near the lens-to-you line are checked too (bars and plates are CanQuery off), by five lines (head, neck, chest, both shoulders) and by screen space (a part wholly nearer the lens whose screen box covers a real share of yours). After GROW you stood behind a squat rack's bar and plates; they now fade.
  - Boss name tags 3.3 studs over the head (4.6 put Benny's tag on the EXP pill at spawn).
  - The Members Gym's "MEMBERS ENTRANCE" sign text fits between its gems (the menu showed "EMBERS ENTRANC").
- **Reason:** GS2 -> GS3 run and an arm-wrestling match against Rocco, at 844x390 (TestPhoneSize must be a Vector2; `true` silently gives the PC layout).
- **Where:** `MachineSignsClient`, `TourClient`, `PosingCompClient`, `TrainerFollowClient`, `LiftViewClear`, `GymGoerService` (bossNameTag), `Town.MembersGym...EntranceSign` label 0.72 wide.
- **Checked:** Play, FreshPlayer + TestExisting + TestSpurts 1 (+ 4 for the table): WRESTLE shown; picker with no Dex line; Rocco framed, match readable; trainer beside you at the table; GS2 50% -> READY TO GROW in ~90 s; after GROW no machine sign, the rack's plate and post see-through; Benny's tag clear of the HUD; entrance sign reads in full. 0 script errors. Saved v2539 (not published).
- **Not re-seen:** the runway pill during a match (needs the show countdown and a match at once).

## 2026-12-05 (founder shift 5, part 2) The next playtime gift is a tile in the boost row
- **Decision:** the countdown to the next playtime gift is a tile in the bottom-left boost row (`ActiveBoostsClient`, key `PlaytimeGift`): the gift art, the time left in gold ("1:43"), hover / tap = "NEXT PLAYTIME GIFT", a gold pill with what it is ("+200 COINS", "FREE TRAINER ROLL", "PROTEIN SHAKE") and "In 1:06 · Gift 1/15 · keep playing". Same sums as `PlaytimeClient` (today's saved seconds + time since the last sync). Gone once today's 15 gifts are claimed, and during the genetics screen.
- **Reason:** the old countdown chip lived in HudBottom's Boosts row, which has been hidden since prompt 47 (22 Oct). So the whole 2-60 min gift ladder (built for 30-minute sessions) had no visible timer for 6 weeks; players only learned of the next gift from the toast after a gift. A goal you can see ticking keeps a kid playing; one you can't see doesn't.
- **Where:** `StarterPlayerScripts.ActiveBoostsClient` (a source before MaxBoost). `PlaytimeClient`'s chip stays (invisible, harmless).
- **Checked:** Play at 844x390 (FreshPlayer + TestExisting): tile between x2.1 and BOOST, same card style, no overlap; hover card reads in full; at 0:00 the server paid +200 coins and the tile moved on to gift 2/15 ("1:41"). 0 script errors. Saved v2541 (not published).
- **Don't:** put a player-facing timer into `RightColumn.Chip` / `HudBottom.Chip`: that row is hidden. Use the boost row.

## 2026-12-05 (founder shift 5, part 3) Error report items before launch
- **Decision:**
  - **DataStore queue (1,069 warnings a day):** the sorted-store read budget is 5 + 2 per player a minute, and most live servers have 1-2 players (~7-9 reads a minute). The game asked for ~9: LeaderboardService reads 8 boards every 90 s, and ShowOffService read 7 muscle-wall stores every 2 min for a wall that was retired on 5 Dec. Now: ShowOffService skips groups with no wall rows; every LeaderboardService board read / write first checks the budget (waits up to 6 s, else skips: a write retries next round, a read keeps the last list).
  - **Missing Config keys (798 a day):** all 20 `LiveConfig.Defaults` keys exist in Creator Hub now (checked in a Studio server). Nothing to change; re-check the Error report after the publish.
  - "No ShakeMachine" warning removed (no machine on purpose). "Missing PosePrompt" no longer fires in this build. The PosingCompService "player is not a valid member of Player" line was already fixed on 4 Dec (line 424).
  - 15 SurfaceGuis with no draw distance (Christmas yard arch, signposts, banners, Titan sign, cane shop, Hall agency sign): 250 for landmarks, 120 for small signs.
  - Checked, left: CourtClient's two loops exit at once without a match (cheap); the analytics OFFERS list has every offer name in the code.
- **Where:** `ShowOffService.refreshBoard`, `LeaderboardService` (`budgetFor`), `StaminaService`, Workspace SurfaceGuis (attribute Why).
- **Checked:** Play: LeaderboardData publishes all 8 boards (100 rows each, real data), sorted budget 24 left, 0 script errors. Saved (not published).
- **Same shift, from the live Error report (last 1 day, V2376, read 5 Dec ~10:30 UTC; 2,916 errors + warnings, no config-key warnings any more):**
  - "Stroke is not a valid member of Frame Glow" (38): `Theme`'s button pulse only tweens a ring that has its Stroke; `setGlow` adds Stroke / Corner to a "Glow" frame made without them.
  - "Image is not a valid member of Frame ...AlterReady...Panel.Overlay" (33): `Theme.Overlay` mistook the AlterReady panel's own FRAME named "Overlay" for its painted layer. New `Theme.PaintLayer` only counts an ImageLabel; the glass rim and button gloss use it too.
  - Infinite yield (228): the two names are `ReplicatedStorage:WaitForChild("AdClickoutEvent")` (Roblox's own ad script) and `WaitForChild("Shared")` (a slow first load on weak phones). Not bugs; left.
  - Still in the report, to check after publish (new version): IntroBarbell (146, fixed 4 Dec), PosingCompService (65, fixed 4 Dec), discarded remote (21), asset fetch failures (network).
  - **Checked:** Play: roll card buttons glossy, ROLL AGAIN glow pulses, 0 script errors. Saved v2543.

## 2026-12-05 (founder shift 5, part 4) PLAY WITH FRIENDS card (co-play)
- **Decision:** once a session, ~7 min in, after the tutorial, with no friend in the server and nothing big on screen (moments, windows): one tappable reward card in the top lane, "PLAY WITH FRIENDS · Each friend here = +25% EXP. Tap to invite" (tap = Roblox's invite with the invite launch data). Logged as offer `InviteCard` (Offer_Shown / Offer_Tapped).
- **Reason:** Home ranking counts days played with friends (live co-play 0.03 days). The only INVITE button is inside the MENU drawer (two taps deep), so new players never saw that friends give +25% each. The HUD already has its 5 permanent buttons, so a one-time card, not a new button. It is not the auto-opening invite screen the owner removed on 1 Nov: the player chooses.
- **Where:** `StarterPlayerScripts.FriendClient` (Studio test: workspace `TestInviteCard` = 20 s), `Analytics` OFFERS `InviteCard`.
- **Checked:** Play at 844x390: it waited behind the join roll card and Dex's line, queued behind the chapter card, then showed in the kit toast style; "Offer_Shown_InviteCard" logged. 0 script errors. Saved v2544.
- **Don't:** make it repeat in a session or open the invite screen by itself.

## 2026-12-05 (founder shift 5, part 5) The Christmas launch played end to end (TestLaunchIn = 60 s)
- **Decision:**
  - **Cutscene lens:** `LaunchCinematic` hides (this device only, LocalTransparencyModifier) small things 4-28 studs in front of every scripted shot's lens: the biggest model under 25 studs that holds the part (a whole street lamp, not only its bow), put back after. A Yard street lamp cut through the "CHRISTMAS STRONGMAN" title; now 2 lamps and 1 pine hide, the rest still frame the shot. Works for every launch cutscene.
  - **Join hold vs. a window:** `GuiGuard` holds the HUD during the join and then turned every screen back on. A window opened during the join (the Christmas news) asked the boost row, top pills, cards and GO TRAIN to step aside, but a "false" on an already-held screen fires nothing, so they all came back over the window's shade. Now when the join ends with a window open, the HUD waits for that window to close (max 60 s), then eases in.
  - **Launch toasts:** after the cutscene, 8 quiet seconds (`UIBus.LaunchQuietUntil`, read by `StoryClient.screenFree`): Benny's challenge scene started 1.7 s after the cutscene and the toasts waited 40 s behind it and Dex. The title toast now waits for "CHRISTMAS IS HERE" (it came first: it only waited for a cutscene that hadn't started yet). The generic "NEW TITLE" toast skips launch reward titles (it showed the same title twice).
  - LaunchInfo lines 14 -> 16 px (big empty gap on a phone).
- **Reason:** the launch was never run end to end with the join queue (free roll, Benny, Dex) at phone size; each of these showed only that way.
- **Where:** `Shared.VFX.LaunchCinematic` (`run.lens`), `ReplicatedFirst.GuiGuard` (`windowFirst`), `LiveEventClient` (`openedAt`, LaunchReward wait), `StoryClient`, `TitlesClient`.
- **Checked:** 5 Studio launch runs at 844x390: the window alone on screen; title clear of lamps (held frame at 1.6 s); camera back; toasts in order "CHRISTMAS IS HERE" (4.3 s) -> "LAUNCH DAY 2 TITLE!" (7.7 s); XMAS button, cane pill, Launch Day tile, coins x2.6. 0 script errors. `TestLaunchIn` cleared. Saved v2549.
- **Known, left:** a launch that fires during Benny's scene + Dex's line waits up to 60 s, then falls back to the NEW window with WATCH (by design, 29 Nov). The cutscene stays 3 s (owner cut it from 10 s on 27 Nov).
- **Don't:** turn a held HUD screen on without asking whether a window is open.

## 2026-12-05 (founder shift 5, part 6) Christmas build PUBLISHED early (v2553, 11:33 UTC); game page dressed for Christmas
- **Decision:**
  - **Publish before 15:00, not at 15:00.** The Live Update Events system is built for an early publish: a server that starts before `LaunchUtc_Christmas` (15:00 UTC) shows the countdown, the gather window and the live cutscene; a server started after 15:00 only gets the NEW popup. The 4 Dec plan said "publish at 15:00", which would have skipped the countdown and the cutscene for everyone. Published v2553 at ~11:33 UTC; restarted the outdated servers (2 servers, 6 players). The launch itself fires by itself at 15:00 UTC.
  - **After-launch NEW popup** (players who join after 15:00): title "NEW: CHRISTMAS" (was cut off), window 228 -> 184 tall, its GO TO says "Go to the Winter Yard" and lands you in front of the Landmark Tree (new GoTo target `Yard`; config `newGoTo` / `newGoToText`). The normal countdown window keeps "Go to the gym".
  - Studio test: `TestLaunchIn` may be negative (= launched N s before this server started) to test the after-launch popup.
  - **Game page:** name "[🎄] GYM ARC"; description line 1 "🎄 CHRISTMAS! Lift to grow from tiny to a 7-foot giant! Lift the Mega Gift with everyone in the Winter Yard."; 2 Christmas thumbnails uploaded first in the list (1000 LB, 7 FT; ChatGPT from the live winners); Christmas icon live.
- **Reason:** launch day is the biggest traffic day of the update; the page and the game must say Christmas from the first minute.
- **Where:** `LiveEventClient` (`shownGoTo`, `newGoTo`), `Shared.GoTo` (`Yard`), `Config.LiveEvents`, `LiveEventService` (negative test), Creator Hub (publish.roblox.com icon + thumbnail upload: the page's own upload button never sent the files).
- **Checked:** Studio after-launch run (TestLaunchIn -60 + TestLaunchPopup) at 844x390: title fits, GO TO lands facing the tree; fresh player intro -> squat rack, 0 errors. develop API shows the new name/description; media API shows both thumbnails approved; the icon thumbnail is the Christmas one.
- **Watch:** Error report "new since v2553" after 15:00; thumbnail CTR old vs Christmas over the weekend (old winners: 2.02% / 2.13% qualified play-through).
- **Don't:** schedule a Live Update Event publish AT its launch time; publish hours before.

## 2026-12-05 (founder shift 6) 30-minute session run (bot), 3 fixes, saved v2559 (not published)
- **The run:** Studio, FreshPlayer + TestExisting (tutorial skipped), a no-click bot: auto reps only (no taps), every few seconds it picks the furthest-behind group (the GO TRAIN rule) and GoTo's its machine; I tapped GROW / rolls / Benny like a kid. 22 minutes logged (it is the AFK lower bound: a tapping kid is faster).
  - Growth Spurts at 3.5, ~10 (tapped at 14.7), 18.4, ready again ~20.5 min. Benny's challenge at ~10 min (won, +900). Titles every minute or two in the first 5 min; lift rank-ups at 2.8 / 17 / 18.3; Ember aura 17.9; 2x EXP trial 18.4; free rolls at 10 / 20 (5 rolls back to back: Lou, Duke Ironside LEGENDARY, Nia, Rex...).
  - Coins: 1,000 -> 10,132 by minute 22 with nothing pulling them (Coach Dex's gear opens at 14.8).
- **Decision:**
  - The 30-minute playtime gift is now a free trainer roll (+ its 1,050 coins): one roll every 10 minutes (10/20/30/40). 1,050 coins at minute 30 was ~8% of what the player holds.
  - Benny's walk-up stops 7 studs from you (`Story.ApproachStop` 4.5 -> 7): the giant stopped 2.6 studs away, in your face and between you and the camera.
  - Machine card name: ends where the group tag starts and steps its size 14 -> 9 to fit one line ("OVERHEAD PRE" was cut by SHOULDERS). `Shared.UI.MachineHud` (TextService measure).
- **Checked:** Benny min distance 8.5 (was 2.6); "OVERHEAD PRESS" whole at 10 px next to SHOULDERS; 0 script errors. Test attributes cleared. Saved v2559.
- **Watch:** once in the long bot session the READY TO GROW card stopped taking clicks (no input reached the button; LATER too). A clean session works on and off a machine. Most likely my bot hid a modal mid-open (SpurtNeeds Group.Visible = false); if players report "can't grow", look here first.
- **Not done:** minutes 22-30 (run stopped for the GROW check); coins with nothing to buy is the next payoff question (Dex's gear / plates: are they shown when coins pile up?).
- **Don't:** hide or poke a game window from a test script (it can break the window stack for the rest of the session).

## 2026-12-05 (founder shift 6, part 2) GO TO a boss landed behind him; name tags stacked; coin sinks checked
- **Found (GS3 run at 844x390, FreshPlayer + TestExisting + TestSpurts 3):**
  - GO TO BENNY put you 6 studs behind Benny's back. `Shared.GoTo` looked for his table in `workspace.StoryTables`, which no longer exists (templates are in `ReplicatedStorage.StoryTables`, each client places a copy in `workspace.MyStoryTables`), so EVERY boss (all 9) fell back to "6 studs -Z" (behind or beside him).
  - Even fixed, every boss faces his table, so the old rule "away from his table" was still behind him.
  - From behind, the follow camera put Benny right behind your head: your "Rong / TINY" plate sat on his "Benny" tag (garbled).
  - Coins piling up in the bot run: NOT a game hole. They're pointed at 4 ways (ROLL READY chip at >=150, "You can afford: X!" every 5 min, Dex's gear tour, NEXT GOAL plate tier); the bot just never taps menus.
- **Decision:**
  - A boss's GO TO spot = across his table from him (where you sit to wrestle), 2 studs to the side; table found in ReplicatedStorage. All 9 spots checked clear of collisions. (`Shared.GoTo` Point "Bully:")
  - The GO TO landing camera sits over your right shoulder (2.5 studs), not straight behind your head. (`Shared.UI.GuidePath` Teleport)
  - Your own nameplate hides on YOUR screen while another name tag (NPC or player) overlaps it on screen, and comes back after. (`OwnTagClient`)
- **Checked:** GO TO BENNY lands at (2, -26) facing him over the table, only "Benny" readable, the Arm Wrestle card opens; own plate back after walking away; 0 errors. Saved v2564 (not published).
- **Not checked by eye:** the other 8 bosses' landing views (positions only, by collision box).
- **Don't:** trust "in front of an NPC" from its table or spot: read its HumanoidRootPart LookVector.

## 2026-12-05 (founder shift 6, part 3) GS3 -> GS5 at phone size: DEAL tag peeking, ghost plates, GROW shot cropping hats
- **Found:**
  - On a machine the left menu slides off-screen, but the SHOP's DEAL tag hangs past the tile's edge and stayed in view as a red "L" behind the GROWTH SPURT strip.
  - On one flat bench a rack plate in the camera line was faded to 75% (LiftViewClear FADE): a big see-through red disc in the corner of the lift shot.
  - The GROW shot framed head-top to feet, so antlers / tall hats were cut off at the top of the screen.
- **Decision:**
  - DEAL tag: hidden while its tile is off-screen (checked every second + on the tile's position change). `StarterPackClient`.
  - LiftViewClear: a plate (part or parent named *Plate*) in the way is hidden whole (1); machine frames keep 0.75. A missing plate reads as nothing, a half-seen one as a glitch.
  - GROW shot frames the worn accessories too, at most 1.5 heads above the head. `Shared.VFX.GrowthFX` (frameH; the ring and shell still use the body).
- **Checked:** no red L on the bench; plates on the Starter flat bench are under "Plate10" / "Plates" (match); GS4 -> GS5 GROW shot shows the antlers whole; GS4 and GS5 funnels fire; 0 errors. Test attributes cleared. Saved v2567 (not published).
- **Not checked:** the ghost-plate bench itself (couldn't land on the same one again).

## 2026-12-05 (founder shift 6, part 4) After beating Benny the tug bar stayed up and the HUD never came back
- **Found:** beating Benny (first win) from the new GO TO spot: the YOU / BENNY tug bar (SocialClient's `ArmWrestle` screen) stayed on screen for good, the right column and goal card never came back. The screen closes only on the server's "idle" state or 4 s after a "result"; the defeat removes his table first, so neither came. `ArmWrestle` is in `UIBus.MomentGuis`, so `MomentOn()` stayed true and the HUD stayed hidden. It's a race: the first run the same day closed normally. Likely LIVE in v2553 (the tutorial's Beat Benny uses the same flow).
- Also: your own "Rong / TINY" plate showed through the glass BENNY DEFEATED card.
- **Decision:**
  - StoryClient's result (and its error path) closes the `ArmWrestle` screen itself after `endMatch()`.
  - OwnTagClient also hides your plate while `ResultCard`, `StoryCard` or `StoryChallenge` is up (not added to MomentGuis: other systems gate on that list).
- **Checked:** win -> bar gone, HUD back, Benny marked beaten, cliffhanger played (story.seen Benny:cliff); 0 errors. Saved v2570 (not published).
- **To ship:** in the after-launch hotfix publish (with v2559-v2570), after a fresh-player tutorial check that the Beat Benny step ends cleanly.

## 2026-12-05 (founder shift 6, part 5) Fresh tutorial check before the hotfix: own tag, lens plates, a giant ROOKIE
- **Found (fresh player, 844x390, Touch, through Beat Benny to the Beach):**
  - Benny's challenge card ("Big now? Prove it!"): your own "Rong / ROOKIE" plate showed. OwnTagClient only acted when its want flipped; after GROW another script switched the plate back on while want was already true, so it never hid again.
  - The same shot: the Flat Bench's plates filled the bottom-right quarter from 3.4 studs. The shot's clear-the-view raycast can't see plates (CanQuery off), and their "45 LB" numbers are SurfaceGuis in `PlayerGui.PlateNumbers` adorned to the plate's NumberFace.
  - Arriving at the Beach after the win: a giant orange "ROOKIE" wordmark over your head, covering you in the push-up shot. OverheadTitleClient's `applyOwn` (machine Exit / menu closed) switched the retired `LiftRankTag` / `TitleTag` / `AlterBadge` back on; NameplateClient (one plate since 4 Dec) turned it off again only later.
- **Decision:**
  - OwnTagClient: while want is true and the plate is on, hide it again (not only on a flip).
  - OverheadTitleClient `applyOwn`: the retired tags are always set off; only `RankTag` keeps the old rule.
  - StoryClient challenge shot: small Gym parts (under 12 studs) within ~4.5 studs in front of the lens fade for this shot only, with their own SurfaceGuis and any PlayerGui SurfaceGui adorned to them; all put back after.
- **Checked:** 3 more fresh runs: challenge shot clean (no own tag, no plate, no floating numbers); the win closes the tug bar and the HUD comes back; the Beach arrival and push-ups have no ROOKIE; console 0 errors (client + server); FreshPlayer "temporary data" line seen. Test attributes cleared. Saved v2575 (not published).
- **Don't:** turn a retired head tag back on from any script: NameplateClient draws the one plate.

## 2026-12-05 (founder shift 6, part 6) After GROW every machine opened on a locked weight
- **Found (fresh run, Beach Gym right after Benny):** the Crunch Bench and the Squat Rack opened on "95 LB · Needs Quads 0 / 6.47K EXP" with LOAD BEST, weight 2/12. A Growth Spurt resets the muscles but not each machine's picked weight (`machines[id].selected`), so the pick sat above the working max. The server lifted the working max anyway (`Machines.LiftTier`), so the card showed a weight you weren't lifting, with a lock line. This happens to every player on every machine they used before each spurt. Likely LIVE.
- **Decision:** `MachineService` enter: if the saved pick is above what `Machines.LiftTier` will really lift, the pick is set to that (overBase cleared). A real over-max pick (overBase still valid) is kept, because LiftTier keeps it.
- **Checked:** the same fresh run: Crunch Bench opens on BW / NEXT 5 LB, Squat Rack on 45 LB / NEXT 95 LB, Barbell Row on 45 LB, no "Needs" line; reps and the auto weight-up work; 0 errors. Saved v2578 (not published).
- **Looked at, left:** the trainer stands 6 studs in front of you on the Barbell Row (reads as behind you from the lift camera, no overlap); sail-shade poles 16+ studs away cross the row shot (scenery).

## 2026-12-05 (founder shift 6, part 7) A returning player at Benny's table was told to go train chest
- **Found (realistic save: FreshPlayer + TestExisting + TestSpurts 1 + TestMuscleShare 0.3, phone):** you join at Benny's table, Benny is challengeable (StoryPrompt on), the chapter card says "Beat Benny ... to open the Beach Gym", but the only button is "GO TRAIN CHEST". The NEXT GOAL chip says "GO TO BENNY", but on phones it is in the folded right column, so nobody sees it.
- **Decision:** `ProgressClient` GO TRAIN pill: while you're off a machine and a gym your spurts already reached still has its boss standing (same rule as the spurt card: `Machines.GymUnlock` + `Story.GatePassed`), it says "GO BEAT <BOSS>" and teleports to `Bully:<id>` (GoTo across his table). On a machine it still says what to train.
- **Checked:** join -> "GO BEAT BENNY"; the tap lands across Benny's table, prompt up, pill steps aside 12 s; 0 errors. Not checked: Coral / later bosses (same code path).
- **Looked at, left:** your own trainer 7.02 studs (box gap) from the camera right after a teleport looks big for a moment (fade starts at 7; raising it would hide him in the normal camera).
- **Save:** Studio's save hit "Internal server error" twice at 14:03 UTC (Roblox side); edits are live in the Team Create session, saved on the next retry.

## 2026-12-05 (founder shift 6, part 8) Error report "new since v2553" read at 14:30 UTC
- **Found:** 2 new items since v2553 went live (11:33 UTC), both client warnings, 1 each: "Script has run for over 15 s and may timeout". Stacks: `Shared.UI.Kit` 1596 `marked` <- 1617 `enforce` <- 1679 (the font/size safety net), and `Shared.UI.Theme` 1053 (`Overlay` fit). Total errors+warnings on the place, last day: 3,535 (old known ones; "new since" is the check).
- **Decision:** no change. Both functions are short with no loops (a parent walk, a size calc). A 15 s "run" there means the device paused the client mid-call (app sent to background / phone locked). Not a hang we can fix.
- **Checked:** source read in Studio. **Next read:** after the 15:00 launch and the hotfix (the cutscene and gather window are new code paths).

## 2026-12-05 (founder shift 6, part 9) Owner's live notes, 14:25-14:45 UTC
- **Fixed and tested in Studio (window 2be2b406):** the boost row wraps upward before the hotbar (7 boosts + BOOST ran under hotbar slots 1-2 at 1920 px; tested with 9 boosts and 9 hotbar slots, no overlap; cap 8 -> 12); the overhead rank is the RANKS window's drawn wordmark (GOLIATH checked over the head); the leaderboard comes back when RANKS or PROFILE closes and a tapped row shows a PROFILE button (both checked); the MENU drawer has no full-screen shield (it ate clicks and camera drags and closed the drawer).
- **Not lost (14:47 UTC):** the reopened Studio (85eafaa7) has every edit: Team Create kept them; the older window d430cfa7 was only stale. Before that: that Studio window closed at ~14:36 UTC before Team Create kept those edits (the older window d430cfa7 doesn't have them), and reopening the place fails: "Unable to Connect to Server" RCC-277, then "Unable to verify collaboration eligibility ... error code -1" (the PC runs a VPN; roblox.com answers in 2-4 s). The 4 patches are saved as one script: `Patches/2026-12-05 owner live notes (boost wrap, rank wordmark, board, menu).lua`. Run it in the next connected Studio, then re-check.
- **Open from the same notes:** the machine weight card (moves / resizes; "MAX OUT" unclear: it is the record-attempt minigame; the weight label and "NEXT: 393" are the old tier ladder); plates not glossy enough; rework every old animation (not the trainer ones); "auto train without the pass" (the free trial is already off in v2553: find what the owner saw).
- **Hotfix publish:** from 85eafaa7 after 15:00 UTC.
- **Lesson:** after a Studio reconnect, check the edits in the NEWEST window; an old window that lost Team Create shows stale sources.

## 2026-12-05 (founder shift 6, part 10) No free automatic reps on lifts
- **Decision:** on lifting machines a rep happens only on a tap, or with AUTO REP (the pass). The "slow automatic pace" in `MachineClient` (Heartbeat: a rep every 0.8 s after the last one) now returns on every machine except the treadmill.
- **Reason:** owner, 5 Dec: "why is there still a auto train without auto train gamepass ? it should be removed". Everyone got automatic reps after the tutorial, so AUTO REP sold almost nothing new (the free 3-minute trial was already off since v2553).
- **Checked:** Studio, an existing test player on the Flat Bench: 6 s idle = 0 EXP; one REP tap = 8.4K EXP. Before the fix the same join reached 26.9K EXP in 7 s with no taps.
- **Watch:** first-session reps / playtime (kids now tap every rep) and the "Tired of tapping?" AUTO REP offer rate after the hotfix.

## 2026-12-05 (founder shift 6, part 11) Hotfix publish waits for the 3 parallel sessions' checkpoint
- **Decision:** the v2586 hotfix is NOT published at 15:00 sharp. It goes out once the 3 parallel sessions (weight card, plate gloss, old animations; started by the owner from proposal cards at ~14:48 UTC) reach a checkpoint, with their tested work included or held back.
- **Reason:** all sessions edit the same Team Create place and a Studio publish ships whatever is in it. One of them was already in a Play test at 14:50, so a 15:00 publish could ship half-done edits to players. The launch only needed v2553 live at 15:00, which it is.
- **Playbook:** with parallel sessions on one place, publish only after every session reports a checkpoint (or explicitly holds), and fingerprint the scripts before the publish.

## 2026-12-05 (founder shift 6, part 12) Machine weight card: fixed size, one weight, one goal, RECORD LIFT
- **Decision:** the weight card has 5 fixed rows and one size (184x106): name + group, the big weight, ONE goal line ("Train CHEST to lift 65 LB", gold "Get GOLD PLATES at Coach Dex" when plates are missing, "TOP WEIGHT!"), its bar, and the zone word (GOOD WEIGHT / HEAVY) with LOAD BEST beside it only when you're off your best. Text shrinks inside its box. MAX OUT is now **RECORD LIFT** with "YOUR BEST: 65 LB" under it, always right above the card; the card stack keeps its room.
- **Reason:** owner, 5 Dec: "the plate menu keeps moving and changing in sizes ... i dont understand max out and the weight in the weight label and NEXT: 393 which is like the old system ... how is a kid gonna understand". Rows came and went (needs line, EXP line, BEST row), and MAX OUT jumped beside the card on short screens. "MAX 45" in the zone line read like MAX OUT.
- **Where:** `Shared/UI/MachineHud` (PanelSize, fixed fitNow, goal/zone labels TextScaled, ladder off, placePanel RecordRoom + under the drawer tab), `MachineClient.refreshTier` (goal line), `MaxOutClient` (RECORD LIFT button, modal title). Backups `ServerStorage.WeightCard_Before5Dec`.
- **Checked:** 844x390, fresh save, Flat Bench: card + RECORD LIFT right, one position/size all visit. Full test steps (heavier/lighter, dumbbells, treadmill, PC) in [[Progress/2026-12-05 Worker log]], waiting for the main session's batch Play pass.
- **Don't:** add a row that shows only sometimes, or move RECORD LIFT beside the card. A new line on the card replaces one of the 5.
- **Follow-up (batch test):** the machine prompts still said "next 135 lb at Mid Chest 65,294 exp" (the same old ladder). Now just "Flat Bench · CHEST" (cardio: the name), ActionText "Train". `MachineClient.promptText`.

## 2026-12-05 (founder shift 6, worker) Old animations reworked (not the trainer ones)
- **Decision:** every old animation reworked, ranked by how often a player sees it ([[2026-12-05 Old animations rework plan]]):
  1. **Lift reps (all ~45 machines), one place in `MachineClient`:** a new rep curve (slow controlled half with a pause at the stretch, explosive drive; a sticking-point grind in ORANGE / RED or low stamina; curls etc. drive first), a head layer (chin tuck down, push back up, nod at lockout), breathing between reps, a slow 9+14 Hz tremble instead of the 45 Hz buzz.
  2. **Walk / idle / run:** Roblox's free **Bold** pack (first Superhero, see the fix below) via ONE module `Shared.AnimIds` (gym-goers, court, story NPCs, intro, runway; default-avatar players through `AnimSwapService`; own packs kept).
  3. Emotes (high five with wind-up and slap, full-body victory wave), spotter hype (blended moves, body on the beat), arm wrestling (lean / head follow the score, loser slump), bodybuilding poses (pose hit + flex pulse).
- **Reason:** owner, 5 Dec: "all the old animations (not like the trainer animations cuz theyre new) should be reworked completely". The old lifts all shared one flat ease and a frozen head; the walk / idle was Roblox's stock 2017 set.
- **Where:** MachineClient, EmoteClient, SpotClient, ArmWrestleClient, PoseController, GymGoerService, CourtService, StoryClient, RunwayClient, IntroCutscene, NEW Shared.AnimIds, NEW AnimSwapService. Backups: `ServerStorage.AnimRework_Before5Dec`.
- **Why not `generate_animation` for lifts:** lifts are IK on each machine's bar (the bar rides in the hands); an asset clip can't follow it, and a generated clip needs an asset upload to play live. Catalog packs load in any game, no Robux.
- **Checked:** every script compiles; the pack ids load (AnimationClipProvider, 5 Dec). NOT yet seen in Play (batch-test rule): test steps in [[2026-12-05 Worker log]].
- **Don't:** touch `TrainerFollowClient` (new trainer animations); put animation ids anywhere but `Shared.AnimIds`.
- **Fix after the batch test (same day):** the Superhero run moves the head ~38° (clip data) and read as a bowed head while running; walk / idle / run / fall are Roblox's **Bold** pack now (run head -6..0°), jump / climb Superhero. AnimSwapService swaps only when walk AND run are both stock (an avatar with its own walk got a mixed set). **Rule:** before picking an animation pack, measure the Head pose range in each clip (AnimationClipProvider); more than ~20° on a run / walk reads as a bowed head on a phone.
- **Left as is (newer or rare):** Coach Dex lean (14 Oct, already breathes / looks / nods), BossIdle (29 Nov), court moves (prompt 71 rework), skate, forge hammer.

## 2026-12-05 Glossy bumper plates (owner: "plates arent glossy enough")
- **Decision:** normal plates (5-75 LB) drop the `GymArc_GlossPaint` variant: SmoothPlastic + Reflectance 0.25 (`PlateLook.GlossReflect`), with the colour deepened (HSV s x1.12, v x0.86, `PlateLook.GlossDeepen`) so the reflection doesn't wash it pastel. The plate pictures in the rack window get a white sheen on the top half and a rim glint. Forged plates keep GlossPaint and their shine.
- **Reason:** a MaterialVariant ignores Part.Reflectance. The variant's 0.055 roughness had nothing bright to reflect in the dark gym, so the plates read flat. Tested: 60% metal goes dark, 35% shows no change, and the plate mesh has no UVs (no painted highlight possible). Reflectance gives sheen bands on rims and faces.
- **Where:** `Shared/PlateLook` (Specs gloss flag, Apply deepen), `Shared/UI/PlateArt` (Gloss, Spec), 377 static plate meshes in Workspace (rollback steps in [[2026-12-05 Worker log]]).
- **Checked:** Edit screenshots (rack trees, bench storage pegs, rack pictures); parts 27,289 before and after, no new textures. NOT seen in Play yet (batch test).
- **Don't:** put the variant back on normal plates, or raise reflectance much past 0.3 (pastel / pink wash, as with bronze earlier). Watch the orange 35 LB (slightly salmon).

### 5 Dec, founder shift 6 part 12: material rule for the whole game (owner) + batch test 1
- **Decision:** owner rule for every surface: anything metal or reflective (machine frames, bars, handles, chrome, rails, racks, mirrors, trophies) is GLOSSY; smooth painted / plastic / rubber parts are MATTE; brick, concrete, wood, tile get a SHARP texture, never blurry. Owner: "glossy makes the game feel more premium".
- **Where:** a MaterialService set (polished steel, chrome, matte paint, brick) applied by one classifier script with a rollback table; the plates worker builds it in Edit ([[2026-12-05 Worker log]]).
- **Batch test 1:** weight card PASS; animations: head bowed while running (sent back); prompt text still old system (sent back); plates OK; own name tag showed in the lift view (debug in re-test).
- **Don't:** touch car models (never optimize cars), add lights, or use 2048 maps (phone memory).

## 2026-12-05 Material pass: metal glossy, smooth matte (owner: "glossy makes the game feel more premium")
- **Decision:** every static Metal part becomes SmoothPlastic + Reflectance by brightness (dark 0.05 / mid 0.15 / bright 0.3), keeping its colour; metal-named smooth parts the same; stray shine on pads / plastic goes to 0. Done by `ServerStorage.Tools.MaterialPass` (dry run, apply, Rollback via MP_* attributes). 6,552 parts.
- **Reason:** a metal MaterialVariant changes nothing on near-black frames (a metal reflects in its own colour); a clear-coat reflection on SmoothPlastic reads glossy. Built-in Brick / Concrete / Wood are already crisp (no stretched textures exist), so no new maps.
- **Where:** Workspace (static parts only), `ServerStorage.Tools.MaterialPass`. Skips listed in [[2026-12-05 Worker log]].
- **Checked:** Edit screenshots before and after; parts 27,289 unchanged; no new variants or textures. NOT seen in Play yet (batch test).
- **Don't:** raise dark metal past ~0.07 (washes blue-grey, navy outdoors); give metal a MaterialVariant expecting gloss; run it on floors (SkateClient metal sounds) or plates.

### 5 Dec, founder shift 6 part 13: re-test passed, v2595 published
- **Decision:** published v2595 (~15:52 UTC) after the re-test: prompts "Flat Bench · CHEST", own tag hidden on the bench, run head up (Bold pack), bricks crisp at close range, plates and bar metal glossy, 0 game errors, every script compiles, test switches cleared.
- **Reason:** owner approved the publish; batch rule met (every worker reported a checkpoint, one Play pass + one re-test).
- **Fix found in the re-test:** OwnTagClient turned your own plate back on when a moment (Dex's box) ended, even on a machine; it now respects onMachine / MenuOpen.
- **Not done:** no server restart (servers update as they cycle; ~11 CCU). Not seen: Hall of Fame wording and SPRINT on PC (this save can't reach them).
- **Small leftover:** the zone banner ("DUMBBELLS") sits over the E TRAIN prompt at the dumbbell rack.

### 5 Dec, founder shift 6 part 14: Beach -> Coral run, v2598 published (~16:16 UTC)
- **Found (phone size, test save GS4, Benny beaten by the test hook):** 1 minute in, the TITAN "Busy gym" card, the STARTER PACK card and the LIFT-OFF card were all up together; the LIFT-OFF text still said "MAX OUT" (renamed RECORD LIFT); the right card said "Your first roll costs nothing" right after a roll card had shown.
- **Decision:** (1) OfferClient's offer cards wait while the STARTER PACK card is up and never show in a session's first 3 minutes; the STARTER PACK card waits while an offer card is up. (2) The record-lift mechanic says RECORD LIFT everywhere players read it (LIFT-OFF texts, TITAN text, Boosts, AlterPopup, PlateRack); the HEAVY DAY talent keeps "MAX OUT" (a different mechanic). (3) The agency card says "A free roll is waiting" (true whether or not a roll card was seen).
- **Checked in Play:** LIFT-OFF says RECORD LIFT; no stacked offers in the first minute; Coral needs Growth Spurt 3 and the goal card's order (free roll, then Beach, then NEXT BOSS Coral) is right; the MEGA GIFT LIFT / LIFT-OFF take the lane only while they run.
- **Not a bug:** Dex's "Tomorrow a free roll ..." line: once per player, ~1 min after GS2 on day 1 (test saves start past GS2, so it shows early there).
- **Error report v2595:** 0 new so far (Roblox reports analytics delays).

### 5 Dec, founder shift 6 part 15: the Coral trainer lesson made clean, v2606 published (~16:48 UTC)
- **Found (phone size, Coral beaten by the test hook):** GO TO opened the Agency as an empty blur (the window root stayed hidden); Dex's lesson box sat on CORAL DEFEATED, on the join roll reveal, beside THE RUNWAY invite, and over the Agency's title and X; "ROLL ONE TRAINER!" sat on the X3/AUTO buttons, "CLOSE" on the coin pill, "EQUIP YOUR BEST" on the TOTAL line; after the intro cutscene the camera stayed zoomed (FOV 38); tapping MY TRAINERS before rolling left the lesson with nothing to point at.
- **Decision:**
  - TrainerClient `open()`: no reveal running = the window root shows (self-heal).
  - ResultCard (win / DEFEATED card) is a moment (UIBus.MomentGuis); the Coral lesson's box is a moment too (UIBus.MomentOn), so top cards (runway invite) wait.
  - The lesson waits, hidden, while a result card, story scene or any other moment is up; inside the Agency window it never shows the box (the spotlight word says it); after the roll it points straight at MY TRAINERS ("See your team"), then BEST EQUIP with no word; MY TRAINERS before a roll points at the X (back to the desk).
  - Spotlight: a left-side button outside the side menu gets the arrow ABOVE it (not to its right over the next buttons) when there's room.
  - IntroCutscene: a captured start FOV under 60 (another shot's zoom) restores to 70.
- **Checked in Play:** the full lesson (Coral beaten -> Dex line alone -> GO TO -> Agency with ROLL spotlight -> roll -> MY TRAINERS -> BEST EQUIP -> finished), FOV back to 70, 0 errors, every script compiles, test switches cleared.
- **Test-only, not fixed:** with the test hook beating Coral during the join roll, CORAL DEFEATED opens over the roll reveal (can't happen in real play: bosses are beaten in fights).
- **Don't:** use UIBus.MomentOn inside the lesson itself (its own box counts; use its otherMoment()).
- **After v2606, GS5 -> GS6 check (no code change):** at Growth Spurt 6 (6'0") the screen is clean (Dex's "Tomorrow a free roll" line, then one MEGA GIFT LIFT card). The height bar at the bottom is a peek only by design (3 Dec). The GROW moment for GS6 itself was NOT played: the test save at 97% muscles gets the spurt granted on join ("lower early goals, 5 Nov"); to play it, use TestMuscleShare ~0.6 and train every group one level. Leftover note: no TRAINERS E prompt showed while standing at the desk during the Coral lesson (GO TO opens it fine).

### 5 Dec, founder shift 6 part 16: the GS6 GROW moment played, published ~17:08 UTC (version not read)
- **Found (phone size, test save at GS5, muscles pushed to ready after join):** GROW at Growth Spurt 6 worked (camera, Dex, height), but the result card never said what the last spurt unlocks (Body Alters + the Universe Championship), so the biggest spurt felt like any other; the right column (tasks, LIFT-OFF) stayed up beside the result card, READY TO GROW and the alter card.
- **Decision:** (1) GrowthFX: after the height result, a spurt that unlocks something shows a second line "NEW: <GrowthSpurts.UnlockText>" (GS6 = "NEW: BODY ALTERS · UNIVERSE CHAMPIONSHIP") with a small pop, then the normal end. (2) UIBus.CoverGuis adds ResultCard, GrowReady and AlterReady, so the right column hides while they are up.
- **Checked:** every script compiles (0 errors), test switches cleared, published from the File menu.
- **Not a bug:** an unanswered PLAY tap right after load (the button isn't there yet); the 0 EXP pill after a grow (muscles start fresh); Share can pass 100% (overflow by design).
- **Still open:** no TRAINERS E prompt at the desk during the Coral lesson (GO TO works).

### 5 Dec, founder shift 6 part 17: the Trainer Agency desk prompt, v2613 published (~17:15 UTC)
- **Found:** standing at the Trainer Agency desk (where GO TO puts you), the E prompt was the Deadlift's "Train", not "Roll trainers". Only one E prompt shows at a time; the Deadlift beside the desk reached 10 studs and its platform centre is 7.1 studs from the desk's standing spot. A map-wide check found no other prompt that reaches a desk's standing spot.
- **Decision:** MachineService reads a `PromptDistance` attribute on a machine model (default 10); the starter-gym Deadlift (the one at z -19.9; there are TWO models named Deadlift) has 6.5.
- **Checked in Play:** at the desk spot the prompt says "Roll trainers"; the Deadlift still shows "Train" from its front, back and left (the right side shows the NPC Brody's "Talk", which is nearer). 0 compile errors; test switches cleared.
- **Don't:** find machines by name with `Machines.Deadlift` (two share the name); move the Deadlift or the desk without re-running the prompt check.
- **Version note:** the ~17:08 publish (part 16) was logged as "v2607" by guess; the real number wasn't read. This one was read from the output log (v2613).

### 5 Dec, founder shift 6 part 18: offer logging + minutes 25-30, v2616 published (~17:25 UTC)
- **Error report since v2606:** 0 new errors (Roblox still notes analytics delays).
- **Found (offer logging check):** every offer card fires Offer_Shown / Offer_Tapped, but the server only logs names on its OFFERS list, and "StaminaOut" (the "Out of stamina!" card, probably the most-seen offer) was missing, so it logged nothing. Every other id the clients send is on the list.
- **Found (minutes 25-30, phone size, test save GS3):** the 25-min creatine and the 30-min free roll both pay and pop up ("PLAYTIME GIFT 9/15 · Free trainer roll. Next: +1150 coins in 5 min"). But the free roll left no mark on TRAINERS: only the rotating ROLL READY footer row and MENU's general "!".
- **Decision:** (1) Analytics OFFERS += StaminaOut. (2) SideMenu.SetDotFrom(id, source, on): a tile's "!" with several owners; TRAINERS shows "!" while a free roll waits (RollChipClient, source "freeRoll") or the Hall of Fame Agency is new (AgencyClient, source "hof"). Coins alone don't light it (it would never go off). (3) Studio test switch `TestPlaytimeMinutes` (PlaytimeService, Studio only, used once): jumps today's play time, earlier gifts count as paid.
- **Checked in Play:** "!" on with 2 free rolls, still on at 1, off at 0, back on after the 30-min gift; it's the kit badge (same as ITEMS / MENU). 0 compile errors; test switches cleared.
- **Not a bug (test save):** DAY 1 CLAIM card + the first-item "Tap INVENTORY" tip at the same time as GO TO BENNY (fresh test data; a real minute-25 player has had both long before).

### 5 Dec, founder shift 6 part 19: the live MEGA GIFT LIFT error, v2617 published (~17:30 UTC)
- **Found (Error report, last day, all versions):** the top error since the 15:00 UTC launch, 1,676 times on clients (v2553): "Pad is not a valid member of Model Workspace.Gym.StarterGym.Xmas.Yard.LiftRig". With streaming, a phone has the LiftRig model before its parts; MegaLiftClient read `rig.Pad` / `rig.Present` straight away (onPad runs all the time), so for those players the MEGA GIFT LIFT pad check broke.
- **Decision:** MegaLiftClient gets the pad's spot from `padPos()`: the Pad part when it's there, else the rig's saved `PadPosition` attribute (set on LiftRig: -14, 0.3, -172), else the rig's pivot; the present burst checks `rig:FindFirstChild("Present")`.
- **Checked in Play (streaming on):** with Pad and Present taken out on the client, 0 errors in 5 s; 0 compile errors; test switches cleared.
- **Not fixed (old, small):** "Stroke is not a valid member of Frame Glow" (29) and "Image is not a valid member of AlterReady ... Overlay" (27), both first seen v2376; the IntroBarbell parent warning (117) was fixed 4 Dec. The infinite-yield WaitForChild warning (319, since v557) has no script name in the report row; open the row's stack next time.
- **Don't:** index a streamed model's parts with `.Name` on the client; use FindFirstChild and a saved position.

### 6 Dec, owner direction: the Christmas update is a limited grind
- **Owner (6 Dec, verbatim intent):** "christmas update should be grindy with many interesting and cool looking things that soon will become limited after the season and next year some of it will become onsale for robux and most wont come back".
- **Decision:** the Christmas season gets MANY cool-looking earnable items (cosmetics, auras, plates, titles, trainer skins...) bought with the season currency (candy canes) through a long grind; every item is tagged LIMITED with the season end date shown; after the season they can't be earned. Next year a few come back for Robux only; most never return (say so on the item: "Never coming back" / "Limited 2026").
- **Where:** founder queue, top polish item after the machine HUD close-up pass. Read the current Christmas systems first (XMAS window, Advent, candy canes, MEGA GIFT LIFT, Winter Yard) and extend them, don't build a second shop.
- **Don't:** sell this year's limited items for Robux this season (owner: earnable now, Robux only next year).

### 6 Dec, owner: the like ratio is a goal of the ad burst
- **Owner:** "one of the reason why i am doing the 200 usd in ads is also to bring back the like ratio up to 90%+ because rn its 68% and its pretty bad."
- **Decision:** like ratio joins the ad gate's numbers (now 68%, target 90%+). Ads only help it if new players have a great first 10 minutes, so the polish pass comes first. Check the like prompt (LikeReward) fires after a high moment (first GROW, first boss win), never on a frustrating one, and read the ratio daily from the game page after the ads start.

### 6 Dec, owner: one plate shop, plates and bars rebuilt from real ones
- **Owner:** "remove plate forge and just have the plate shop for increasing weights"; "all the plates look the same, in UTG the plates have size differences ... our plate have round edges and looks more like a car replacement rim"; "by shiny i meant like reflective & glossy and looks premium"; "same with the bar too"; "brand as our game name. GYM-ARC"; "ALWAYS STUDY ABOUT IT BEFORE DOING IT".
- **Decision:**
  - The Plate Forge goes; the PLATE SHOP (Coach Dex's desk) is the one place to buy plates.
  - Plates follow real ones (study: [[Research/2026-12-06 Real plates and barbells study]]): flat faces, square edges with a small chamfer, a thin steel hub ring, the weight printed left and right of the hub, "GYM-ARC" printed top and bottom. Lighter plates are smaller (iron-plate sizes), so plates look different by weight.
  - Shine = real PBR gloss (SurfaceAppearance roughness/metalness), never the Reflectance property (it shows as a black-white-black gradient).
  - The bar gets real parts: a satin-steel shaft with knurling, a collar ring, bright sleeves, end caps.
- **Don't:** build any look before studying the real object and the best Roblox game that has it.

### 6 Dec, founder polish: v2627 published (plates, bars, machine HUD, one plate shop)
- **Shipped:** real plates (flat, square edge, sized by weight, GYM-ARC print + weight left/right of the hub), PBR gloss via MaterialVariants (GA_Lacquer / GA_ForgedMetal / GA_Chrome / GA_Knurl, Reflectance 0, Lighting.EnvironmentSpecularScale 1), bar with chrome sleeve, collar, end cap and knurled shaft; Plate Forge removed (model in ServerStorage.Removed_6Dec, texts point to the PLATE SHOP); plate pictures in rack + shop are renders of the real plate (PlateArt.Images); drawn glyphs (x, lock, check, plus, minus) replace thin line icons in every kit close button.
- **Machine HUD:** STOP = red kit button with the drawn X; locked AUTO REP = "Auto Rep" with a gold drawn lock (no "(PASS)"); GROWTH SPURT strip bar 6 px -> 13 px (the 2 px fill read as an empty black bar), a started spurt always shows a stub.
- **Offer cards:** the "Go TITAN" card shows the owner's Titan Serum art, not the 48 px Titan cut-out (owner: "blob"). The big cut-out stays on the shop's TITAN card.
- **Plate shop:** locked plates = grey silhouette (74,79,94; was near-black and vanished on the dark tile); the big plate's weight pill is hidden (it said "100 LB" twice).
- **Checked in Play (phone 844x390, touch):** rack, lock tile, STOP, AUTO REP, strip, plates on the bar, plate shop; 0 script errors, 0 compile errors; test switches cleared.
- **Not checked:** the joystick coming back after STOP (Studio makes no TouchGui; check on a real phone). The bumper print decal was still processing on Roblox at publish.
- **Owner to-do:** approve the MCP upload folder `GYM ARC/Art/Plates/mesh` so the UV'd plate meshes (GymArcPlate.fbx, GymArcPlateGrip.fbx) can replace the decal print with a SurfaceAppearance.

### 6 Dec, v2630: the real plate meshes (owner approved the mesh upload folder)
- **Decision:** every plate is the UV'd mesh from `Art/Plates/plate_mesh.py` (bumper: GymArcPlate, asset 77948201973707, mesh 71901059823342; forged: GymArcPlateGrip, asset 119540898324405, mesh 101454043756974), now `ReplicatedStorage.GymAssets.PlateMesh` / `PlateGrip` (attribute HasInsert). The outer plate's print is a SurfaceAppearance from `GymAssets.PlatePrints` (bumper/grip; colour map AlphaMode Overlay so the part colour shows, + roughness and metalness maps from `Art/Plates/tex`). No hub cylinder on these meshes (the insert is modelled). The 475 static plates in Workspace were swapped too; old meshes in `ServerStorage.Removed_6Dec`. The NextGoal PLATE SHOP card shows the next plate's picture (PlateArt.Images) instead of the coin.
- **Reason:** owner, 6 Dec: plates must look like real flat plates with size differences and our brand; the decal print couldn't follow the recessed face, the UV'd mesh can.
- **Where:** PlateLook (Specs: hub skipped when HasInsert; Apply: SurfaceAppearance print), NextGoalClient (goal.image).
- **Checked:** Studio Edit close-ups (plate tree, floating test plates), phone-size Play (deadlift bar, PLATE SHOP card), console clean, compile 0 bad.
- **Don't:** put back the Decal print or the Hub cylinder on HasInsert meshes; don't upload plate files from anywhere but the approved `Art/Plates/mesh` folder.


## 2026-12-05 (scheduled founder shift, 22:10 UTC) NPC tags cut off by the screen edge hide
- **Decision:** an NPC's "NameTag" that the screen edge cuts off (within 30 studs of the camera) hides on your screen until it fits again (`OwnTagClient`, 0.25 s loop). It hides by MaxDistance (0.01, the real value kept in the tag's `EdgeMax` attribute), never by Enabled.
- **Reason:** at the spawn Benny stands right beside you: his big world-size "Benny" tag showed as "enny" cut off at the top-left, on top of the SHOP / TRAINERS column. A cut word reads as a glitch to a kid.
- **Where:** `StarterPlayerScripts.OwnTagClient` (end of the script). Place v2632 (saved, not published).
- **Checked:** Play at 844x390, fresh save + 4 spurts: spawn view clean (no tag on the column); walked back so Benny fits: tag back (MaxDistance 40, EdgeMax cleared); 0 errors. Also checked the owner's PC-screenshot list: SPRINT touch-only, Hall card wording, every boost tile labelled.
- **Don't:** hide NPC tags with Enabled from this script: StoryClient / MenuClient / HallOfFameClient save and restore Enabled and would be fought. MobilePerfClient may rewrite MaxDistance while hidden: the loop keeps that new value.

## 2026-12-05 (scheduled founder shift, 22:40 UTC) GS5 -> GS6 run: GO TO AGENCY opens it, clipboard sheet, Benny shot, dupe pill
- **Decision:**
  1. NEXT GOAL's GO TO AGENCY now opens the Agency on arrival (presses the desk's TrainerPrompt like the Coral lesson's GO does). Before: you were teleported to the desk and the same card stayed, waiting for a prompt a kid may not see.
  2. Dex's window-tour box: when the pointed button is low and there is room under it with nothing tappable below, the box sits just under the button (TourClient). On a phone (no room) it stays at the top as before.
  3. Trainer clipboards carry a printed WORKOUT sheet (red title bar, 5 ruled rows, 3 ticked) instead of a blank glowing white card; paper colour #ECE7DC (TrainerService `extras`, "clipboard").
  4. Benny's "You? Beat ME?" shot fades other NPCs near the lens (whole body + tags), same as the gym parts (StoryClient).
  5. The dupe pill reads "2/3 TO EVOLVE: IRON-BORN" / "READY TO EVOLVE: IRON-BORN" (was "X2 · 2/3 TO IRON-BORN").
- **Reason:** played GS5 -> GS6 at 844x390 by the game's own hints (fresh save, TestSpurts 5, Benny beaten by TestStoryBeat). Each was a stall or a glitch a 10-year-old would see.
- **Where:** `StarterPlayerScripts.NextGoalClient`, `TourClient`, `StoryClient`, `TrainerClient`; `ServerScriptService.Server.TrainerService`. Place v2637 (saved, not published).
- **Checked:** GO TO AGENCY -> Agency + tour opened; clipboard close-up reads WORKOUT / BENCH 5x5 ... (screenshot); Benny shot clear; 0 errors. The tour box placement under a button was NOT seen triggering (phone has no room; PC check open).
- **Don't:** trust Studio screenshots for room under phone windows: with TestPhoneSize the GUI root is 625 px tall inside an 801 px capture; the strip below is not on the phone.

### 5 Dec (scheduled founder shift, 22:50 UTC) Feedback dashboard read (like ratio)
- **Data (Creator Hub > Feedback, 28 days to 4 Dec):** 142 votes, 62.7% up. Downvotes cluster 8-12 Nov (old builds: ~36 of ~53 downs); 13 Nov - 4 Dec is about 70% up on ~60 votes. Only 1 written comment: downvote, iOS phone, 12 Nov: "You always give me tutorials".
- **Checked in Studio:** Roblox has no in-game rate/like prompt API (ExperienceService / SocialService have none); only the favourite prompt exists (LikeRewardClient, MENU row). So the like ratio moves only through a better first 10 minutes.
- **Decision:** treat "too many tutorials" as the one real complaint: count Dex lines / window tours in the first 10 minutes in the next first-session pass and cut repeats (every window tour once, SKIP visible).
- **Don't:** reward likes (can't be checked; rewarding is against Roblox's rules); read the ratio over periods with <30 votes as signal.

### 5 Dec (scheduled founder shift, 23:00 UTC) Window tours cut to the must-know step
- **Decision:** Dex's window tours keep only what a kid can't find alone: Agency = ROLL; My Trainers = pick a trainer + EQUIP; Inventory = one line ("Boosts you get land here. Tap one to use it."); Crew = make/join; Quests = one line on the bonus ("New quests every day. Do all 3 for this bonus."); Muscles = the grow bar. 19 tap-to-continue steps -> 8 (Gear tour and Emotes unchanged).
- **Reason:** the only written player comment (downvote, 12 Nov) is "You always give me tutorials"; owner rule simple beats complex. It also removes the AUTO step whose arrow sat on the MYTHIC GUARANTEED bar.
- **Where:** `ReplicatedStorage.Shared.Config.Guides` (Guides.Tours). Place v2640 (saved, not published).
- **Checked:** Play at 844x390: Inventory tour = 1 step, ended on the tap, SKIP gone; Agency tour starts on ROLL (earlier run). 0 errors.
- **Don't:** add tour steps for buttons that say what they do (AUTO, MY TRAINERS, tabs). A new window gets at most 2 steps.

### 5 Dec (scheduled founder shift, 23:20 UTC) Tutorial funnel read + the Crunch Bench camera fixed
- **Data (Creator Hub > Funnels > Onboarding, last 7 days, 4,129 new players, data to 6 Dec 02:30):** 56.2% reach the first Growth Spurt. Leaks: 8.5% never reach the bench, 8.2% during the 8 bench reps, **14.1% during step 09** (with the default auto-picks LEGS then ABS this is the Crunch Bench leg), 0.6% on the next leg, 15.6% between 11 and 12 (a logging artifact: since 4 Dec both fire at the same moment, checked in Studio's log; the 7-day window mixes builds).
- **Found in a fresh-player run at 844x390:** on the tutorial's Crunch Bench the camera sat behind the Pro Gym glass wall (a window bar filling the left third, the player tiny through 72% glass). Cause: `frameCamera` aims at "the open side of the room" = the middle of all machines within 60 studs, which included 18 Pro Gym + 4 Town machines behind the wall; it also tested a 9-stud line while the camera really stands ~13 away. On the Pull-Up Bar a Christmas bauble (CanQuery off) filled the top-left quarter.
- **Decision:** (1) `frameCamera` counts only machines in the same building (top-level Workspace folder) and tests the line at the real camera distance. (2) LiftViewClear hides small decor (any "Xmas" / "Decor" folder part under 10 studs) within ~6 studs in front of the lens while you're on a machine; folders found once (48 ms) + DescendantAdded, parts re-listed every 20 s.
- **Where:** `StarterPlayerScripts.MachineClient` (frameCamera), `StarterPlayerScripts.LiftViewClear`. Place v2643 (saved, not published).
- **Checked:** fresh tutorial played twice: Crunch Bench view now from inside the gym, player clear; Pull-Up Bar without the bauble; GS1 last 19% = 10 reps (~15 s); 0 errors.
- **Next:** after the next publish, re-read step 09's churn (target: like the other legs, under 5%).
- **Don't:** average machines across buildings for a camera direction; trust a ray against decor (CanQuery off).

### 5 Dec (scheduled founder shift, 23:45 UTC) Arm-wrestle tags, story shot clear view, v2650
- **Decision:** (1) during an arm-wrestling match every NPC name tag hides on your screen (OwnTagClient, same MaxDistance hide as the cut-off tags): a bystander's "Chad Gainsworth" ran into the match's BENNY header. (2) The story `shot` (bully call-outs, cliffhangers) fades, for that shot only, any part between the camera and the speaker's head / chest / feet and small parts within 5 studs in front of the lens (never a floor below a low camera): Coral's "See you, rookie" shot had fence rails across his legs and palm leaves hanging into the frame. (3) Both story fades skip parts another system already hid and restore only parts still at 1 (a re-test found the trainer left invisible: Lessons 5 Dec).
- **Where:** `StarterPlayerScripts.OwnTagClient`, `StarterPlayerScripts.StoryClient`. Place v2650 (saved, not published).
- **Checked:** match screen on -> Coral's tag hidden, off -> back (40); fresh flow to the Beach twice: 0 errors client + server, trainer visible after the shots. NOT seen: Coral's shot itself after the change (it plays during the Beach teleport; the test macro missed it twice).

### 6 Dec (scheduled founder shift, 00:25 UTC) GS6 GROW -> body alter played at 844x390, v2658
- **Played:** FreshPlayer + TestExisting + TestSpurts 5 + TestMuscleShare 0.8 (then 1.02 live, then 2.5 live): join, READY TO GROW, GS6 GROW (5'8" -> 6'0"), BODY ALTER READY "PUMPED", the alter shot, CHOOSE A CARD, back in the gym ("ALTER 1" under the name). 0 errors client + server.
- **Decision 1 (NPCs at the lens):** NpcLookClient also measures from the edge of a close NPC's whole body box (not only its middle line), hides the NPC whole when that edge is within 1.5 studs of the camera (a 90% body still showed its big muscle meshes as a green ghost), and rewrites a faded NPC 4 times a second.
  - **Reason:** at the spawn a big NPC's arm sat 2 studs from the lens and filled the bottom-left corner while its middle was 4.4 studs away, so it stayed solid; and once faded, another script (NPC culling showing it, new muscle pieces) set it solid again, and the old "write only on a change" never fixed it.
  - Also: the NPCs folder is picked up whenever it arrives (was a 30 s WaitForChild that gave up for the session on a slow join).
- **Decision 2 (legend visit spot):** Config.Legends.Visit.Spot (-9, -17) -> (-8, -44), Facing (1,0,0) -> (0.5, 0, 0.866) (toward the spawn, 60 deg).
  - **Reason:** the old spot was BEHIND the spawn (0, -26, facing -Z), right beside the join camera: during every visit a giant legend filled the left third of a new player's first view and his name sat on the SHOP button. The new spot is 12 studs past the 12x12 spawn pad's front edge, off the main aisle, 15 studs from any prompt / machine, free floor (box + CanQuery-off decor checked), ~26 studs from the join camera: seen whole, facing you.
- **Decision 3 (READY TO GROW card):** Piece "card" (the kit's darker card surface) instead of the 80% see-through "panel" glass.
  - **Reason:** "panel" is meant for windows with a dark shade behind them; this popup has none, so the gym showed straight through and "Growth Spurt 6: grow to 6'0"" sat on the red Christmas sign.
- **Decision 4 (alter question vs other moments):** (a) AlterPopup's ScreenGui may only be turned on by Show (a scene that hides every screen and turns them back on re-enabled it inside its 0.2 s close, like GROW's card on 3 Dec), and the close also finishes when the popup is no longer open. (b) RunCards (CHOOSE A CARD) is a moment (UIBus.MomentGuis). (c) the alter question steps aside like the GROW card: closed while another moment is up, asked again (refresh, 2 s) once it's over.
  - **Reason:** after the alter, CHOOSE A CARD opened and BODY ALTER READY "PUMPED" stood on top of it, with its dim gone (two things at once, the stale question over the pick).
- **Where:** `StarterPlayerScripts.NpcLookClient`, `ReplicatedStorage.Shared.Config.Legends`, `StarterPlayerScripts.ProgressClient` (readyCard Piece, step-aside loop, refresh guard), `ReplicatedStorage.Shared.UI.AlterPopup` (Enabled guard, Hide), `ReplicatedStorage.Shared.UI.UIBus` (MomentGuis). Place v2658 (saved, not published).
- **Checked:** Tank held at the lens: whole body LTM 1, clean screenshot; legend Ricky Reps / Brody Pumpkins seen at the new spot from the join view; READY card readable; GROW -> ALTER -> card pick with nothing on top, 0 errors. RunCards is Enabled = false outside a pick (so MomentOn isn't stuck on).
- **Not a bug (test-save artefacts):** "NEW GYM OPEN: PRO GYM" on the right column (fresh test data never trained there); "Nice! Tom" was the typewriter mid-word; a test save that already meets the goal is granted the spurt at load (the trainer's +12% progress boost counts).
- **Don't:** place an NPC spot without checking where the join camera sits (the spawn pad is 12x12, the camera ~10-12 studs behind the player); fade an NPC by its middle only; write a client fade only on change when other scripts also write LocalTransparencyModifier.

### 6 Dec (scheduled founder shift, 00:45 UTC) GS2 -> Benny -> GS3 at the Beach -> Coral played at 844x390, v2663
- **Played:** FreshPlayer + TestExisting + TestSpurts 2 + TestMuscleShare 0.6; TestStoryBeat = Benny (VICTORY), TestMuscleShare 1.02 live -> READY TO GROW -> GS3 GROW -> Coral's call-out shot -> Dex's CREW guide -> GO BEAT CORAL -> Coral's card -> match won (+1,450 coins) -> Dex's Agency line. 0 game errors client + server.
- **Coral's "Nobody gets in without beating me" shot: seen, clean** (Coral whole, no fence rails / palm leaves in front; the v2650 story-shot clear view works). Queue item closed.
- **Decision 1 (GO BEAT <BOSS> at the boss):** the GO TRAIN button doesn't show "GO BEAT BENNY" while you stand within 14 studs of that boss; his Arm Wrestle prompt is the action there. Reason: you spawn at Benny's table (it is at the 12x12 spawn pad's edge), and the big gold button sat under you next to him with the right column's GO TO BENNY too (the queue's "GO BEAT BENNY reappearing at his table" item). Checked: 10.4 studs = hidden, 21 studs = shown.
- **Decision 2 (GO button vs a running guide):** GO TRAIN / GO BEAT also waits while UIBus.GuideRunning or DexTalking (it only checked for Dex's box). Reason: after GS3, Dex's CREW arrow step (box tapped away, arrow + SKIP still up) had GO BEAT CORAL beside it. Checked: the arrow step stands alone; after SKIP the button comes.
- **Decision 3 (NPC tags vs centre cards):** NPC name tags hide on your screen (the same MaxDistance hide as the arm-wrestling match) while GROW / alter / story result / challenge cards or a window are up. Reason: a legend's "Big Beefington" showed through the READY TO GROW title. Checked: Coach Dex + Lance Lats tags at MaxDistance 0.01 with READY up, back after.
- **Decision 4 (boss challenge card):** StoryCard on the kit's darker "card" surface (was "panel" glass: your own shirt showed behind "Win to open the Pro Gym and 1,450 coins"), and StoryCard is a moment and a cover screen (UIBus.MomentGuis + CoverGuis): the right column's FREE TRAINER card no longer sits beside it. The card's ARM WRESTLE button doesn't check moments, so the match still starts (checked).
- **Decision 5 (trainer's printed sheet):** TrainerCameraFade turns the trainer's SurfaceGuis (the clipboard's WORKOUT sheet) off while he's faded or hidden, back on after (like his aura Highlight). Reason: SurfaceGuis ignore LocalTransparencyModifier; with the coach hidden near the camera, his sheet lay alone on the sand / gym floor. Checked: 6.3 studs from the camera = head LTM 1 + sheet off; 37 studs = LTM 0 + sheet on.
- **Where:** `StarterPlayerScripts.ProgressClient` (updateTrainButton, otherGuideUp), `StarterPlayerScripts.OwnTagClient`, `StarterPlayerScripts.StoryClient` (card Piece), `ReplicatedStorage.Shared.UI.UIBus` (MomentGuis, CoverGuis), `StarterPlayerScripts.TrainerCameraFade`. Place v2663 (saved, not published); every touched script compiles; test switches cleared.
- **Seen, not changed:** after GO TO CORAL you stand between the camera and Coral (he's mostly hidden until the card); palm fronds hang into the top-left at Coral's table (CanQuery-off decor; LiftViewClear only clears decor on machines). Both to the queue.
- **Test-save artefacts (not bugs):** FREE TRAINER card while rolls = 0 on test data; TestStoryBeat skips the Beach teleport.
- **Don't:** show a "go to X" button while the player is already at X; give a centre card the see-through "panel" glass without a shade.

### 6 Dec (scheduled founder shift, 00:54 UTC) GO TO turns the view; gate re-run, v2665
- **Decision:** after a GO TO teleport the camera is turned ~22 deg (the target on the right of the frame) instead of being given a 2.5-stud shoulder offset.
- **Reason:** at Coral's table Coral stood straight behind your head. The Roblox camera (Custom) keeps only the DIRECTION it's given and re-places itself straight behind you, so the old position offset was lost (the camera ended 0.2 studs off-line; angle you-to-Coral 15.7 deg).
- **Where:** `ReplicatedStorage.Shared.UI.GuidePath` (Teleport). Place v2665 (saved, not published).
- **Checked:** GO TO BENNY from across the gym: Benny and his tag show to the right of you. **Gate (fresh player, TestTutorialStep 15 + 1 spurt) at 844x390:** Benny's card (new darker surface, now a moment) -> ARM WRESTLE -> match won -> Coral's "See you, rookie" shot clean -> Beach push-ups step running; 0 errors client + server; test switches cleared; all touched scripts compile.
- **Don't:** set a shoulder offset by camera position in the Custom camera: turn the direction.

### 6 Dec (scheduled founder shift 2, 02:00 UTC) Coral -> Pro Gym played at 844x390 on a GS3 test save, v2671
- **Played:** FreshPlayer + TestExisting + TestSpurts 3 + TestMuscleShare 0.5, phone size + Touch. Join roll -> Benny (TestStoryBeat) -> BENNY DEFEATED -> FREE TRAINER card -> Agency tour + roll -> NEXT BOSS Beat Coral -> GO TO CORAL -> card -> match won -> CORAL DEFEATED -> Dante's shadow shot -> Coral's trainer lesson (Agency, MY TRAINERS, BEST EQUIP). Re-played after the fixes. 0 game errors client + server.
- **Decision 1 (story lines under reveal screens):** StoryCaption hides while the trainer roll, Growth Spurt, GROW / alter question, card pick or Hall ceremony is up (it only hid for Kit windows). Reason: Dex's "Ignore him, kid. Train with me..." line showed behind the join roll's COACH LOU card. Not the arm-wrestling match: lines move under its top row there.
- **Decision 2 (NPC tags in cutscenes):** NPC name tags also hide on your screen while the camera is scripted (story shots, cutscenes) and under the roll / Growth Spurt / card pick / story scene. Reason: a legend's "Big Beefington" tag stood in Benny's "You? Beat ME?" story shot.
- **Decision 3 (centre cards are solid):** the boss challenge card, the DEFEATED / result card and READY TO GROW use the kit "card" surface at 4% see-through (the surface is 30%). Reason: with no shade behind them, your own antlers and Coral's body showed through "Win to open the Pro Gym", and a legend's blue body through BENNY DEFEATED. Kit windows keep their look (they have the shade + blur).
- **Decision 4 (NEXT BOSS card at the boss):** within 14 studs of the boss the card's button says ARM WRESTLE and opens his challenge card (same remote as his prompt). Reason: standing at Coral's table the card still said GO TO CORAL (the GO button had this fix, the right column card didn't).
- **Decision 5 (view after a boss match):** when the match ends the camera turns to behind you, looking past you (12 studs back, 4.5 up). Reason: after beating Coral the Custom camera came back low and side-on, 7 studs off, with your own arm filling the bottom of the screen and a palm trunk across the middle. Checked: angle to your facing 0 deg, pitch -21, clean view of you and the beach.
- **Decision 6 (MY TRAINERS hero):** the trainer's picture starts under the "BASE · LV 1 · EQUIPPED" line (was 6 px over it: the cap sat on the text). Checked at 844x390.
- **Decision 7 (spawn pad):** the invisible SpawnLocation is 8x12 at x 6 (was 12x12 at x 0). Reason: it covered Benny's table and his standing spot (x -6.9): a player spawned 1.5 studs from Benny, the two bodies inside each other. Checked: spawned at x 8.1, join view clean, Benny beside the table. Nothing scripts the pad's position (grep).
- **Where:** `StarterPlayerScripts.StoryClient` (caption covers, StoryCard panel, match-end camera), `StarterPlayerScripts.OwnTagClient`, `StarterPlayerScripts.NextGoalClient`, `StarterPlayerScripts.ProgressClient` (readyCard), `ReplicatedStorage.Shared.UI.ResultCard`, `ReplicatedStorage.Shared.UI.TrainersPanel`, `Workspace.SpawnLocation`. Place v2671 (saved, not published); all touched scripts compile; test switches cleared.
- **Not bugs (by design / test save):** Dante's cliffhanger shot is dark on purpose (the next boss "in shadow"); FREE TRAINER card first (test data has 0 Agency rolls); SQUAT LIFT-OFF and MEGA GIFT LIFT take the right column for their minute (countdown priority).
- **Seen, not changed (queue):** the tour's green arrow over the TRAINERS title ("TR▼INERS") in the MY TRAINERS tour; Benny's body half behind the SHOP / TRAINERS column in the join view.
- **Don't:** let a spawn pad cover an NPC's spot or a table; leave a centre card see-through over the 3D world; show "GO TO X" while the player stands at X (check every place that says it: the GO button AND the right column card).

### 6 Dec (scheduled founder shift 2, 02:25 UTC) Coral lesson -> Pro Gym -> MEGA GIFT LIFT, v2676
- **Played:** same GS3 test save at 844x390: Benny + Coral beaten -> Coral's trainer lesson (Agency, roll, MY TRAINERS, BEST EQUIP) -> NEW GYM OPEN: PRO GYM -> GO THERE (seats you on the Pro Flat Bench); MEGA GIFT LIFT with FastEvents -> GO TO LIFT -> LIFT!. 0 game errors.
- **Decision 1 (lift view fades whole):** LiftViewClear hides a machine part in the way fully (FADE 0.75 -> 1), like plates (5 Dec) and trainers (TrainerCameraFade). Reason: on the Pro Flat Bench the 75%-faded upright sat over your hands as a pale ghost box. Checked: starter Flat Bench, 0 machine parts half-faded anywhere; the Pro bench itself couldn't be re-seated on that save (locked gym), the change is one constant.
- **Decision 2 (MEGA GIFT LIFT spot):** GO TO LIFT puts you in front of the rig, toward its sign, between the two GiantCanes (9.5-11.5 studs out, up to 3.5 to each side). Reason: the spot was "pad + world +Z", but the rig is turned ~31 deg, so you landed against the right cane, your trainer inside it, the camera behind both canes. Checked: 15 sample spots in Edit touch no visible part; in Play you stand facing the present between the canes.
- **Decision 3 (view after GO TO LIFT):** once the server has moved you, the camera turns to behind you facing the present (12 back, 5 up). Reason: the camera kept its old direction: the present sat cut off at the screen's left edge.
- **Decision 4 (own plate at the lift):** your "Rong / TINY" plate hides on your screen while the LIFT! panel is up (it sat on the LIFT bar's timer).
- **Decision 5 (top lane at the lift):** the LIFT THE GIANT PRESENT bar claims the top lane (priority 3) while you lift: the DAY 1 CLAIM card no longer sits on it (it comes back after).
- **Where:** `StarterPlayerScripts.LiftViewClear`, `ServerScriptService.Server.MegaLiftService` (onGo), `StarterPlayerScripts.NextGoalClient` (lift GO), `StarterPlayerScripts.OwnTagClient`, `StarterPlayerScripts.MegaLiftClient`. Place v2676 (saved, not published); all touched scripts compile; test switches cleared (incl. FastEvents).
- **Test artefacts (not bugs):** the Studio MCP tool puts the camera type back after an execute_luau call that ran while a script changed it: a run left the camera Scriptable, which froze Coral's lesson ("another moment is up"); LIFT-OFF / MEGA GIFT LIFT appear often in tests because every Play is a new server (first one after 150 s; live every 10 min).
- **Seen, not changed:** Dex's "Nice! Tomorrow a free roll + 3,000 coins" line comes right after big moments (Benny's win, the end of Coral's lesson) just before the next goal card shows; the first tap on the right column's GO right after closing the roll card sometimes did nothing in tests (nothing on top of the button when checked; not reproduced).
- **Don't:** place players around a turned model with world axes (use the model's own front); fade anything to half in a camera view.

### 6 Dec (scheduled founder shift 2, 02:45 UTC) Spotlight arrow never on a word, v2678
- **Decision:** the tour / guide spotlight's arrow, when it would sit above its target, first checks whether it would cover a word on the same screen; if so it goes under the target, pointing up (checked twice a second per target, not every frame).
- **Reason:** in the MY TRAINERS tour the arrow above the first trainer tile sat on the window's TRAINERS title ("TR▼INERS").
- **Where:** `ReplicatedStorage.Shared.UI.Spotlight` (wordUnder, layout). Place v2678 (saved, not published).
- **Checked:** MY TRAINERS tour at 844x390: arrow under COACH LOU's tile pointing up, title clean. First try failed: `FindFirstAncestorOfClass("LayerCollector")` returns nil (exact class names only); `FindFirstAncestorWhichIsA` is the right call.
- **Don't:** use FindFirstAncestorOfClass with an abstract class (LayerCollector, GuiObject, BasePart).

### 6 Dec (scheduled founder shift 2, 02:50 UTC) Dex's come-back line waits for a calm screen, v2679
- **Decision:** Dex's "Nice! Tomorrow a free roll + X coins wait for you. Keep lifting!" shows only after 12 s of calm (no story / card / window / Dex box / guide, not training), not on the first calm second.
- **Reason:** it landed right after Benny's win and right after Coral's lesson, where the next goal card (PRO GYM, the next boss) was about to show.
- **Where:** `StarterPlayerScripts.TourClient` (PROMISE_CALM, calmSince). Place v2679 (saved, not published).
- **Checked:** Benny's win on the test save: 5 s and 19 s after CONTINUE no Dex line; the goal card showed; the Runway invite then took the top and the line kept waiting (not lost). 0 errors.
- **Don't:** make it longer than ~15 s: it is the come-back reason (D1) and must still reach kids who hop between machines.

## 2026-12-06 (worker: exercise animations + Blender lift VFX) Owner correction: "animations" = the exercise, not the avatar
- **Decision 1 (players keep their own avatar animations):** `ServerScriptService.AnimSwapService` is removed (disabled, kept in `ServerStorage.AnimRework_Before5Dec` as `AnimSwapService_RemovedOwner6Dec`). Players keep their OWN idle / walk / run / jump. `Shared.AnimIds` stays only for NPCs, gym-goers and cutscenes.
  - Reason: owner, 6 Dec: "i didnt mean like standing idle / jumping / walking / running animation that overrides the player's avatar animations." I had misread "all the old animations" (Lessons, 6 Dec).
- **Decision 2 (exercise animations per machine family, `ReplicatedStorage.Shared.LiftMotion`):** the ~45 lifts are grouped Press / Squat / Hinge / Pull / Curl (all contract poses) / Core / None (treadmill, yard events, muscle-up keep their own motion). Each family has:
  - **Setup** when someone gets on: bench = grip, unrack, settle; squat = brace, walk-out dip; deadlift = bend, grip, pull the slack, stand; pull-up = reach, settle; curls = shake out. 0.8-1.6 s; a tap starts the first rep at once.
  - **Idle on the machine:** a breath (depth + chest) and a quick double grip re-set every 4-5.5 s.
  - **Rep:** controlled down, explosive up, a strain hold near the top (18% of the drive, 32% on a grind) with a slow heave, then the lockout; curls / raises squeeze at the top first.
  - **CRITICAL rep:** coils 20% longer (chest drops), drives 30% faster, holds 0.42 s just under lockout shaking, head back, chest up, then pops. The timing is decided when the rep starts (the server's BIG roll for the next rep).
  - Where: `MachineClient` startRep (Timing + family), repDepth (Setup / Depth), the Stepped loop (setup on sit-down, Idle, VFX triggers), animate (strain shake, family head + chest on Waist/Neck). Backup: `ServerStorage.AnimRework_Before6Dec.MachineClient`.
- **Decision 3 (lift VFX modelled AND animated in Blender, `Shared.VFX.LiftFX`):** vault `Art/VFX/lift_vfx.py` builds 9 low-tri meshes (shock ring, ground crack, 3 shards, 2 aura flame shells, speed lines, sweat drop; 2,208 tris total) and keyframes each piece's scale + alpha; the curves are sampled to `LiftFX.Curves` and played in game. Meshes: Open Cloud Model 88403009026307 (group) -> `ReplicatedStorage.GymAssets.LiftVFX` (loaded fine in Play).
  - CRITICAL lockout: white + gold ring (ForceField), lava crack on the floor under the feet (the platform counts as floor), 5 debris shards (yours only), a 0.3 s camera kick (off with Reduced Motion).
  - Drive of a CRITICAL: gold ForceField aura (2 shells, counter-spinning) + speed lines. Drive of a heavy / grind rep: a faint cool aura.
  - Heavy / low-stamina lockout (you): 2 sweat drops flicked off (60%). Set done: a steam exhale (the DrinkFX toon puff flipbook).
  - Reason: owner: "put some vfx by modelling the vfx in blender with vfx animation". Gym games we studied show crits as a coloured number only.
- **Checked (Play, temporary data):** deadlift setup (bend + grip + stand), reps, CRITICAL reps via the Studio switch `workspace TestCritical`; every LiftFX piece spawned and cleaned up; screenshots of the aura + speed lines + ring and the crack + shards; 0 script errors. Every family's setup / idle / rep / crit curve sampled every 5 ms in Edit: no jumps. Place v2685 then v2690 saved (not published).
- **Not checked:** bench / squat / pull-up / curl setups by eye in Play (Play was needed by another session; their curves passed the jump check); other players' CRITICALs only show the ring + crack if the server's big flag reaches them (it doesn't today: their reps start from the Reps attribute, so others see normal reps); a real phone.
- **Don't:** override the players' own movement animations again; make the VFX pure saturated gold Neon (it read as a flat yellow blob: use white-gold + ForceField); place mesh VFX by their bottom (the MeshPart pivot is the mesh centre: lift by half the height).
- **Decision 3b (VFX v2 built from a design sheet, roblox-3d-model-from-sheet skill):** v1 skipped the skill's sheet step. v2 follows it: a Gemini exploded-view design sheet (`Art/VFX/sheet/liftvfx_sheet_gemini.jpg`) and a numeric build spec (`sheet/build_spec.json`, sizes, colours, timing), then `lift_vfx.py` v2 builds to it. Changes: a rounded crest ring; a 3-layer crack (dark scorched groove #3A1614 + hot core #FF6A1A + a dented crater, same 7 main + 9 branch lines); bevelled slab shards #676B72; flame-bulb auras (gold #F6C453 on a CRITICAL); 12-blade speed lines; a flattened sweat drop #8AD2F5. 2,968 tris. Open Cloud Model 105420957548395 -> `GymAssets.LiftVFX` (v1 kept in `ServerStorage.AnimRework_Before6Dec.LiftVFX_v1` + `LiftFX_v1`). Timing from the sheet: impact at t=0, ring gone by 0.4 s, crack by 0.73 s.
- **Decision 4 (owner, bench: "why is the bench idle doing mini reps and also the legs are on the bench. i think it should be on the ground like irl"):**
  - Idle no longer moves the bar: depth 0.01 (a breath in the chest), and the grip re-set is a head glance, not a bar dip. Hands move 0.08 studs over 4 s (checked in Play).
  - On BenchPress / InclinePress the feet go on the floor every frame: leg IK to the floor under the hips (raycast once per bench), knees turned out 0.38 rad about the body's long axis (`bars.legIK` new `spread` arg), so the feet land outside the pad (±1.05 studs from the centre, pad half-width 0.75). A short lifter on a tall bench goes up on the toes (ankle up to -1.15 rad, scaled by how far the hips are above leg length), like short people irl; a grown lifter plants flat.
  - Reason: idle dips of the bar read as reps; on a real bench the feet are planted on the floor, wide.
- **Don't:** move the bar in an idle loop; leave the legs on the pad for any lying lift.

### 6 Dec (owner session) Plates: square edges, weight print, weight bands, 220/240 tiers, sharp prints
- **Decision:** plates are flat with a square 90° edge (no lip or chamfer). Each weight has its own print: GYM-ARC round the top and bottom, the weight stacked left and right of the hole (bumpers), or "<lb> LB" under the hole (grip plates). The pattern goes by the owner's weight bands: 5-45 solid Torque colours; 55-100 Rogue black fleck (65/100 black with coloured specks); 120-160 Fringe swirl; 180-220 black FITNESS speckle with coloured ink; 240 woodland camo. New tiers: Onyx 220 LB and Titan 240 LB (appended to PlateTiers, so saves and existing machine steps are unchanged). The prints are drawn at 4096 px and shrunk to 1024 (Roblox's max size).
- **Reason:** owner: "where is the weight label? ... they dont need rounded edges", the 6 "tuff" reference plates, the band list, and "these look blurry. it has to look like a 4k quality texture".
- **Where:** vault `Art/Plates/plate_mesh.py`, `plate_tex.py`; Studio `GymAssets.PlatePrints`, `Shared.PlateLook`, `Config.PlateTiers`.
- **Don't:** go back to 512 px for maps with text, or split the band pattern by tier instead of by weight.

### 6 Dec (owner session) Plate rack: free loading, stable placement; spurt card dark
- **Decision:** the plates you put on stay exactly as you loaded them (kept per machine). REMOVE takes off only the last plate. The rack never rebuilds the plates from the total while its own weight change is on the way to the server, and reopening the rack keeps your plates. The rack is placed only from things that don't move (the UIScale chain, the root, the buttons' set Position/Size, the spurt card's resting bottom), and only re-placed when those change. The GROWTH SPURT strip on a machine is dark glass (deep navy face, dark edge, alter art under a strong shade) instead of the bright blue button face.
- **Reason:** owner: "remove my 180 lb plate and it becomes multiple 45 lbs ... IT IS SUPPOSED TO BE FREELY CUSTOMIZEABLE WEIGHTS"; "when i move my camera around, the plate menu keep moving / resizing"; the rack ran under the spurt card; "this super bright frame look bad and hard to read".
- **Where:** `Shared.UI.PlateRack` (saved, pending, pendingFor, unitsOf, place), `StarterPlayerScripts.ProgressClient` (setStripArt + the strip's edge).
- **Checked:** Play at 1354x801 on a test save, FlatBench. 45+25 +10 +10 stays `s:45,s:25,s:10,s:10` (the old code made 45+45). REMOVE gives `s:45,s:25,s:10`. A lift then reopen keeps it. The rack sat at y=120 under the strip (bottom 101) in 8 samples, unchanged while hovering REP and dragging the camera. 0 new errors. Not checked yet: phone size.
- **Don't:** lay out HUD pieces from AbsoluteSize/AbsolutePosition of an animated button or a sliding group.

### 6 Dec (owner session) Camera fade on plates: 30%
- **Decision:** a plate in front of the camera fades to 30% see-through (70% still there). Other machine parts keep the full fade.
- **Reason:** owner: "make the plate transparent by only 30% ... rn it goes completely invisible".
- **Where:** `StarterPlayerScripts.LiftViewClear` (PLATE_FADE).

### 6 Dec (funnels fork) Analytics funnels: overlaps removed, Store / PlateShop / Advent + chapter 1 added
- **Decision:** FirstMinutes removed: every step it had was already logged by the onboarding funnel or FirstGrowthSpurt. GrowthSpurt2-6 (5 funnels) merged into one repeatable NextGrowthSpurt funnel, with a session per spurt. New repeatable funnels:
  - Store: opened > item tapped > buy tapped > bought;
  - PlateShop: opened > buy tapped > bought;
  - Advent, one session a day: calendar > claim > rewards tab > bought.

  Onboarding gets steps 16-29 for tutorial chapter 1, appended at the end. That makes 8 funnels plus onboarding.
- **Reason:** owner: "setup funnels if needed. u can remove overlapping funnels". Roblox counts only 10 funnels and drops the rest; we were at 10. Nothing measured the store, the plate shop, the Advent calendar or chapter 1.
- **Where:** `Server.Analytics` (FUNNEL 16-29, fmStep off, nextSpurtStep, SessionStep / SESSION_EVENTS). The hooks are in StoreClient, PlateForgeUI, AdventClient, PumpShopService and AdventService. Map: `Research/2026-12-06 Analytics funnels map.md`.
- **Don't:** add a funnel without checking the count (max 10), or renumber onboarding steps: only append.

### 6 Dec (worker: leaderboards) World leaderboards scroll; nothing in front of them
- **Decision 1 (scroll):** `StarterPlayerScripts.WorldBoardsClient` moves every board's SurfaceGui (tag `LeaderboardPanel`, child `Board`) into `PlayerGui.WorldBoards` with `Adornee` = its panel (same look, same spot), and sets the panel's `CanQuery` = true (also set on the 32 tagged parts in the place). The 25-row list keeps its gold scroll bar (now inset, elastic). A panel that streams out or is destroyed (the intro set) takes its gui with it.
- **Reason:** owner: "the leaderboards are still not scrollable". A SurfaceGui under a world part draws but gets no input. Even from PlayerGui the board got no wheel until CanQuery was on: the input ray went through the panel (CanQuery off) and hit the Backing behind it.
- **Decision 2 (town stand):** `Workspace.Town.Feature_Leaderboards.LeaderboardStand` moved 6.2 studs forward (+X, the way it faces): pivot (-30.2, 3.91, 71) -> (-24, 3.91, 71). The plaza RoundTrees at z 54.5 / 87.5 now stand behind it, and its posts are out of the long `Plaza.Planter` they were sunk into. The intro cutscene's copy (`ReplicatedStorage.IntroSet`, 21 stand parts) moved the same way.
- **Decision 3 (Starter Gym wall):** the 7 Christmas garland pieces that crossed the board's LEADERBOARDS header went to `ServerStorage.Removed_6Dec_LBGarland`. The wall tops out at y 16 and the board at 15.4, so there's no room above; the garland now stops at both sides of the board.
- **Reason:** owner: "a tree is blocking some parts of leaderboard". The town's right-hand RoundTree covered the ALTERS board, and the garland covered the Starter Gym header.
- **Checked (Play, PC 1354x801):** the wheel over ARM WRESTLING scrolled it to ranks 13-25 (CanvasPosition 0 -> 211). Screenshots in `Screenshots/2026-12-06-leaderboards/` (town before/after, oblique, top-down; Starter Gym before/after; Pro Gym already clear). 0 game errors. MapAudit on the stand: only OVERLAP with two merged plaza-cart meshes whose bounding boxes are 27 studs wide; the top-down shot shows the cart far from the stand (false positive).
- **Not checked:** touch-drag scrolling on a real phone (it can't be simulated here; SurfaceGuis in PlayerGui with an Adornee take touch scrolling in Roblox). The place is not saved (the main session saves).
- **Don't:** put a leaderboard SurfaceGui back under the part, or set the panel's CanQuery off; hang decor across a board's header.

### 6 Dec (owner session) Santa hat rebuilt from a design sheet; it sits on the head
- **Decision:** the Christmas Santa hat is a new low-poly Blender model made with roblox-3d-model-from-sheet (Gemini sheet, build spec, scripted build, IoU gates: side 0.871, front 0.885, top 0.938; 544 tris). It is an Accessory: Handle = the fur band, the other parts joined with `Weld` (not WeldConstraint), and the HatAttachment turned so the droop and pom fall to the side.
- **Reason:** owner: "rework the christmas santa hat with /roblox-3d-model-from-sheet ... and make it fit to the players head too. rn its like kinda floating".
- **Where:** `ReplicatedStorage.XmasItems.SantaHat` (AdventService `dressHat` clones it). Holly's hat at the Cane Shop was swapped too. The old hat is in `ServerStorage.Removed_6Dec.SantaHat_partsOld`. Build files: `Art/SantaHat/` (script, sheets, spec, gate renders). Model asset 120079309178421.
- **Checked (Play):** on a player with big hair and antlers, the fur band sits on the forehead with the face clear, and every part follows the head. Edit front view: droop and pom to the side.
- **Don't:** use WeldConstraint inside an Accessory template (its parts stayed behind at the old spot), or turn the HatAttachment back to 0 (the imported glb is mirrored: the low back then covers the eyes).

### 6 Dec (owner session) Plate rack on phone stops above the boost row
- **Decision:** on phone, the rack's bottom is the real top of the PASS / x2.5 / BOOST row (`ActiveBoosts.Root.Row`) minus 10. Its minimum height is 1.5 plates (was 2); the column scrolls.
- **Reason:** at 844x390, the 2-plate minimum pushed REMOVE onto the boost row.
- **Where:** `Shared.UI.PlateRack` place().
- **Checked (Play, phone layout):** rack bottom 471 vs row top 498, the 120 LB plate shown with the locked 140 peeking. 0 errors. Published as v2693.

### 6 Dec (worker: exercise animations) Trainer animations reworked, built to a reference study
- **Decision:** every trainer motion comes from one new module, `ReplicatedStorage.Shared.TrainerMotion`, used in the world (`TrainerFollowClient`) and on the Trainers screen (`TrainerPortrait` live mode, the big `TrainerTile`s).
  - **Idle:** layered like a real person standing:
    - a breath at each trainer's own rate (3.2-4.2 s; the head floats a beat after the chest);
    - a 6-8 s weight shift through the hips, knees and a counter-tilt of the chest;
    - his own stance (crossed, hips, clipboard, guard);
    - his own fidget every 5-9 s: look around, shoulder roll, re-fold, page flip, nod, neck stretch.
  - **Spotting your lift (new):** on a machine every trainer turns into a real spotter: palms up, elbows ~90°, knees soft, leaning in. He **sinks with your rep depth** (`Shared.LiftMotion.Live`, written by MachineClient each frame), and his eyes follow you.
  - **Gestures** (anticipation, fast action, overshoot, settle) replace the 2017 stock emotes and the old sine-wave clap / pump:
    - Clap: hands thrown wide, then a slap and a bounce, twice;
    - Pump: the fist pulls down, then punches past the top, twice;
    - Cheer: crouch, then a V with a hop;
    - Point: pull back, then thrust and two taps;
    - Wave: the elbow lags the shoulder.
  - **Walk / run / base idle:** the Bold pack (the NPC set in `Shared.AnimIds`) instead of Roblox's 2017 stock clips.
  - **Trainers screen:** the big trainer is live (his idle and a gesture every 6-10 s) instead of a still picture.
  - Kept: Duke's chalk clap (now the new Clap, the puff on the slap), Volta's jabs, the flexers' pose (now blended over the idle with a 6% squeeze when it lands).
- **Reason:** owner, 6 Dec: "trainers animations still suck so rework all trainers animation" and "taking references from other game animations and real life animations would be alot good".
- **Study:** `Research/2026-12-06 Trainer animation study/`. Frames from Gym League gameplay (its trainer barely moves) and a real powerlifting hype session: spotters sink with the lifter, 1.5 s down and 1.5 s up, palms up. Plus idle-animation craft notes.
- **Where:** `Shared.TrainerMotion`, `TrainerFollowClient` (ANIM, emote, jabs, flexPose, the Stepped loop; clap / pump calls), `Shared.LiftMotion.Live`, `MachineClient` (1 line), `UI.TrainerPortrait` (opts.live), `UI.TrainerTile` (big tiles live). Backups: `ServerStorage.AnimRework_Before6Dec`.
- **Don't:** go back to Roblox's stock emotes for trainers; move a gesture without anticipation and settle; let a trainer stand still while his player lifts.


### 6 Dec (worker: exercise animations) Trainer rework: Play-test fixes + lift VFX key-pose sheet
- **Decision:** a trainer spots (sinks with your rep) only on press, squat and hinge lifts. On curls, rows, crunches and other core lifts he watches and nods. While he spots, a clap or pump moves only his arms and chest. The lift-effects shock ring is now 7.6 studs (core 5.4) and the crack 8, down from 15 / 10.
- **Reason:** in Play, the crunch bench (it rests at full depth) held him in his deepest crouch, and a clap during a spot made his legs flicker. The key-pose sheet check (Gemini sheet vs Blender keyframes at game sizes) showed the 15-stud ring reading as a white disc, while the build spec says 7.2 wide.
- **Where:** MachineClient (`animate`: LiftMotion.Live), Shared.TrainerMotion (gesture dip), TrainerFollowClient (require moved to the top), Shared.VFX.LiftFX (ring and crack sizes). Sheet: `Art/VFX/sheet/liftvfx_keypose_sheet_gemini.jpg`. Compare: `Art/VFX/keycheck/compare_sheet_vs_blender_fixed.png`.
- **Checked:** Play: overhead-press spot sinks 0.77 studs per rep, no console errors. Edit: hip change at most 0.75° per frame. Blender keys match the sheet's timing at all 8 frame times.
- **Don't:** feed the spot a contract pose's depth (1 = relaxed at rest). Don't let a gesture write the legs while the trainer is spotting.

### 6 Dec (owner session) Santa hat v3: smooth plush, and the droop wiggles
- **Decision:** the Santa hat is no longer low-poly. It is a smooth plush hat built from a new Gemini sheet + build spec (roblox-3d-model-from-sheet): a puffy fur cuff (12 lobes), a velvet crown with soft folds, and a fluffy pom. It is ONE skinned mesh (6,368 tris) with a baked colour map + normal map (SurfaceAppearance). It has 4 bones (Root > Bend > Tip > Pom); `StarterPlayerScripts.HatWiggleClient` swings the droop like a damped pendulum from the hat's own acceleration (walk steps, turns, jumps, landings) plus a small walk sway. Hats over 60 studs away rest.
- **Reason:** owner: "dont make santa hat lowpoly", then "the part where it droops down can move like when u walk it also wiggles and when u jump it wiggles too".
- **Where:** `ReplicatedStorage.XmasItems.SantaHat` (Handle tagged `WiggleHat`; HatAttachment 0.15 higher than v2 so the cuff clears the eyes), Holly's hat at the Cane Shop. The v2 low-poly hats are in `ServerStorage.Removed_6Dec`. Build: `Art/SantaHat/build_santahat_smooth.py`, `iou_gate_smooth.py`, `HatWiggleClient.lua`. Model 121678792551263; color 123025531111723, normal 101910437356118.
- **Checked:** silhouette IoU vs the sheet: front 0.851, top 0.903. Play: it sits on the head with the eyes clear and the pom outside the cuff, and a video shows the droop swinging on each hop and settling. Published as v2698 (with the animation worker's trainer spotting fixes).
- **Don't:** read Bone.Transform in Heartbeat to judge the wiggle (the Animator clears it every frame; the script sets it in RenderStepped). Don't push the droop back against the crown (it self-intersects and bakes dark marks).

### 6 Dec (worker: leaderboards) Drag to scroll the world boards (phone)
- **Decision:** `WorldBoardsClient` scrolls a board when a finger (or a held left mouse button) drags on it. The finger's ray meets the board's plane, and the distance it moved there in studs × the board's PixelsPerStud becomes the list's CanvasPosition. It's set absolutely, so Roblox's own scrolling can't double it, and the rows follow the finger exactly. A drag only grabs a board when nothing stands between the eye and the board (the player's own character doesn't count), so drags elsewhere still turn the camera.
- **Reason:** owner: "make the leaderboards scroll on phone too". The mouse wheel worked but phones have no wheel, and Roblox's touch scrolling on world SurfaceGuis isn't reliable.
- **Checked (Play, PC 1354x801):** a left-drag 90 px up on ARM WRESTLING went to the bottom (0 -> 211); a 30 px drag down -> 122 (= 30 / 26.8 screen px per stud × 79.5 px per stud). The camera didn't turn. 0 errors.
- **Not checked:** a real touch. VirtualInputManager is blocked for scripts, so touches can't be simulated; touch uses the same code path with UserInputType.Touch. Also whether the camera turns at the same time on a real phone. Check it on the next phone test: if the camera turns while dragging a board, sink the touch while `drag` is set.
- **Published:** v2699 (6 Dec ~11:01 local), reviewed by the main session (compiles, no test attributes left).

### 6 Dec (worker: exercise animations) Trainer walk paces re-tuned for the Bold clips
- **Decision:** TrainerFollowClient WALK_PACE 7, RUN_PACE 9, RUN_FROM 14 (were 14 / 16 / 19).
- **Reason:** the Bold walk and run cover about half the ground of Roblox's stock clips per cycle (stride 1.6 vs 3.3 studs, both cycles 0.65 s). With the old paces the trainer's planted foot slid 10-14 studs/s.
- **Where:** StarterPlayerScripts.TrainerFollowClient, top constants.
- **Checked:** Edit gait simulation, then Play: slide on the slowest quarter of frames 9.6 -> 4.3 studs/s, about the player's own level.
- **Don't:** swap an animation pack without re-measuring its stride and re-tuning the pace constants.

### 6 Dec (owner session) Benny walks round his table, never onto it
- **Decision:** when Benny walks to you (his first words) and back, `StoryClient.walkTo` goes through `aroundTable` points: if the straight line crosses his table's box (plus 1.5 studs), he walks along its nearer long side and rounds a corner only when that end is past the table. A target inside the box moves out to that side. His Jumping and Climbing states are off while he walks.
- **Reason:** owner: "benny keeps getting on top of the arm wresting table". The spawn (6, -26) is on the far side of his table from his spot (-6.9, -28), so a straight MoveTo stepped him onto the stool and then the table top.
- **Where:** `StarterPlayerScripts.StoryClient` (aroundTable, walkTo).
- **Checked (Play):** a stand-in humanoid walking from his spot toward the spawn: the old straight walk ended ON the table (root Y 6.4); the new route stays on the floor there and back (max root Y 3.8). Published as v2700, with the trainer walk paces below.
- **Don't:** send any NPC on a straight MoveTo across furniture; route round it.

### 6 Dec (worker: animations) Trainer walk paces match the Bold clips
- **Decision:** TrainerFollowClient WALK_PACE 7, RUN_PACE 9, RUN_FROM 14. The Bold walk/run clips cover about half the ground of the stock ones, so the trainer's feet slid.
- **Checked (Play):** planted-foot slide p25 9.6 -> 4.3 studs/s, about the player's own. Published in v2700.

### 6 Dec (worker: plates) Moulded bumper plates: real lip, step, boss, groove and raised letters
- **Decision:** the bumper plates (5, 10, 25, 35, 45, 55, 65, 75, 100 LB) are one moulded mesh per weight (`GymAssets.PlateMeshes.bumper_N`). Each has a raised rim lip (r 0.445-0.5), a deep lettering band (0.59 T) and a raised centre boss (0.87 T) stepping up at r 0.245. That step is the ring we used to paint. There is also a V groove round the hub and a proud steel insert with a bevel and a steel bore, flush with the lip.
  - "GYM-ARC" and the weight are real raised letters on the outer (+X) face, 0.10 T proud, traced from the print's own ink, so the print's ink sits on them. The back face keeps the flat print.
  - Each plate is 2.7k-3.0k triangles. The edge stays square with a 0.006 D chamfer (owner earlier: "they dont need rounded edges").
  - PlateLook gives bumpers the shape "Mesh:bumper_N", so PlateClient pools per weight. The 380 static machine plates got the same mesh (ApplyMesh, attribute `MouldedV2`).
  - New print maps drop the painted ring. The plate shop and rack icons (PlateArt lb5-lb100) were re-rendered from the new meshes.
- **Reason:** owner: "im pretty sure that 5-45 lb plate is not just a flat plate and it have some designs and details in the model". Study: `Research/2026-12-06 Real plates and barbells study`, section "Moulded detail".
- **Where:**
  - Vault: `Art/Plates/plate_mesh_v2.py`, `trace_ink.py`, `plate_gates_v2.py`, `iou_v2.py`, `sheet/plate_moulded_sheet.png`, `sheet/build_spec.json`.
  - Studio: `Shared.PlateLook` (BumperMesh, Specs, Apply), `GymAssets.PlateMeshes`, `GymAssets.PlatePrints`, and `Shared.UI.PlateArt.Images`.
  - Mesh assets (group): 5 90990172616148, 10 99866936082518, 25 89734245444980, 35 132320251718002, 45 78958369101559, 55 100518001822322, 65 97982921885194, 75 113844358932423, 100 116478170471350.
- **Checked:**
  - Section IoU against the sheet is 0.907 and front IoU 0.979. The sheet's rings are step 0.244 and lip 0.444, and ours are 0.245 and 0.445.
  - 0 backface pixels in 6 views × 9 plates, 0 coplanar clashes, 0 non-manifold edges. The only open edges are the letter bases, sunk into the band.
  - Old vs new renders are in `Art/Plates/check/`, and Studio Edit shows the bench plates.
- **Rollback:**
  - Delete `GymAssets.PlateMeshes`. PlateLook then falls back to `"Mesh"` = the old PlateMesh.
  - On parts with `MouldedV2`, run `ApplyMesh(GymAssets.PlateMesh)` and keep their Size.
  - Set each PlatePrints SA's ColorMap back to its `ColorMapV4` attribute.
  - Old icon ids are in the PlateArt comment.
- **Published:** v2703 (6 Dec ~11:45 local), reviewed by the main session (old/new renders, icons, Play bench + rack shots).
- **Don't:** go back to painted rings and flat lettering on a moulded object. Don't build the letters from a font by hand: trace them from the print, or the ink won't sit on them. Gemini's written spec called the centre "recessed"; its own section shows a raised boss, and the sheet wins.

### 6 Dec 06:00 UTC (scheduled founder shift) GS3 save -> Benny + Coral beaten -> Coral's lesson -> Agency roll -> GS4 GROW -> Pro Flat Bench, 4 fixes (v2706 saved)
- **Played:** FreshPlayer + TestExisting + TestSpurts 3 + TestMuscleShare 0.95, phone 844x390 + Touch; TestStoryBeat Benny, then Coral. Join roll, BENNY / CORAL DEFEATED cards, Dex's Agency line, Agency tour (roll -> CLOSE -> MY TRAINERS -> BEST EQUIP), READY TO GROW -> GS4 GROW shot, GO THERE -> Pro Flat Bench, reps to 135 LB.
- **Decision 1 (Agency quick-sell bin):** the bin on each Agency tile is 12% of the tile (was 15%) and sits 4 px from the bottom (was 6), so it stays in the % row.
  - **Reason:** its top covered the first letter of the rarity word ("OMMON", "EGENDARY") on every tile.
  - **Where:** StarterPlayerScripts.TrainerClient buildSlots (binSize, bin Position). Tapping the whole tile still toggles quick sell, so the small bin isn't the only tap target.
- **Decision 2 (Spotlight word):** Spotlight.Point leaves the gold word out when it only repeats the target's own label.
  - **Reason:** the roll tour read "CLOSE ▶ CLOSE".
  - **Where:** ReplicatedStorage.Shared.UI.Spotlight, Point().
- **Decision 3 (trainer bubble):** your trainer's speech bubble hides with him. TrainerCameraFade sets the bubble box's Visible (not Enabled: TrainerFollowClient turns Enabled on and off per line), and TrainerFollowClient.bubble() starts it hidden when his head is hidden.
  - **Reason:** at the GS4 GROW shot the coach stood between the camera and you (hidden), but his "YOU GREW!" bubble hung alone near the ceiling.
  - **Where:** StarterPlayerScripts.TrainerCameraFade setFade, StarterPlayerScripts.TrainerFollowClient bubble().
- **Decision 4 (stamina max):** PlayerData.RefreshMaxStamina clamps the current stamina when the max drops.
  - **Reason:** BEST EQUIP swapped Coach Lou (+8% max stamina) for Duke, and the bar read "108 / 100" on the Pro bench.
  - **Where:** ServerScriptService.Server.PlayerData RefreshMaxStamina.
- **Checked (re-play, same save):** Agency tiles show COMMON / LEGENDARY in full beside the bin; the roll tour's CLOSE step shows the arrow only; UNEQUIP Coach Lou: 108/108 -> 100/100; a bubble made while the coach was hidden stayed hidden, then showed once he was in view. 0 game errors client + server. Test attributes cleared. Saved v2706 (not published).
- **Don't:** put a corner button over a tile's words; measure its box against the word boxes at phone size. A world-attached label (bubble, tag) must hide with its owner's body.

### 6 Dec 06:15 UTC (scheduled founder shift) Agency window can't stay hidden under its blur (v2709 saved)
- **Decision:** TrainerClient runs a check 4 times a second. If the Agency modal is open, no roll reveal is on screen and its Root has been hidden for 0.75 s, the Root shows again.
- **Reason:** in a GS4 -> GS5 run, a ROLL tapped while the Agency was still opening (then CLOSE / MY TRAINERS) left the window open but its Root hidden: only the blur and the lesson's GO TO TRAINER AGENCY button, with no X. Only the reveal hides the Root (playOne), and open() won't show it while a reveal is busy, so one bad order kept it hidden.
- **Where:** StarterPlayerScripts.TrainerClient, just above `modal.prewarm`.
- **Checked (Play, phone):** Root forced hidden with the Agency open: hidden at 0.3 s, shown at 1.5 s. With the window closed the check does nothing.
- **Also found:** the queue's "first tap on GO after the roll card sometimes did nothing" (6 Dec 02:30) is a test-timing effect. A tap that lands while the reveal is still playing is the reveal's skip / tap-to-continue. After a real CLOSE, TRAINERS opened on the first tap (re-checked twice). Dante's GS5 call-out shot ("Want the Powerlifting Gym? Go through me.") seen clean.
- **Don't:** leave a window's only way back (its X) inside a part another system can hide without a time limit.

### 6 Dec 06:25 UTC (scheduled founder shift) Spawn turned 15° left: Benny in view at join, not under the HUD column (v2710 saved)
- **Decision:** Workspace.SpawnLocation (6, 0, -26) now faces 15° left of -Z (LookVector -0.26, 0, -0.97). Its position and size are unchanged. Attribute `RotWas` records the old facing.
- **Reason:** Benny's spot (-6.9, -28) is almost straight left of the spawn, so the join camera put him ~43° left, half behind the SHOP / TRAINERS / ITEMS column (queue item from 6 Dec 02:15). He is a returning player's first goal ("Beat Benny").
- **Where:** Workspace.SpawnLocation only. The tutorial places a new player at its own start, so new players are not affected.
- **Checked (Play, 844x390):** GS2 save: after his meet scene Benny stands left of centre, clear of the column, with his table in view; the Christmas Strongman sign is still ahead. Fresh player: the intro and "GO TO FLAT BENCH" are unchanged. The rotated 8x12 pad's box touches no part (GetPartBoundsInBox).
- **Rollback:** set SpawnLocation.CFrame = CFrame.new(6, 0, -26).
- **Don't:** place a returning player's first goal at 40°+ from the join view on a phone; the left column covers ~12% of the width.

### 6 Dec 06:35 UTC (scheduled founder shift) Error report after v2703: one new error, fixed (v2711 saved)
- **Read:** Creator Hub > Error report, "new since V2703", last 1 day. There was 1 new error (count 1, client): `ReplicatedStorage.Shared.UI.UIBus:88: attempt to index boolean with 'IsA'`. Total errors and warnings over the day: 5,016. The page shows a Roblox "analytics reporting delays" banner, so counts may lag.
- **Decision:** UIBus.TutorialBoxUp checks `typeof(box) == "Instance"` (was `box ~= nil`).
- **Reason:** with the Tutorial ScreenGui present but disabled, the `and` chain gives `false`, not nil, and `false:IsA` errors. MomentOn's other boxes already test truthiness.
- **Where:** ReplicatedStorage.Shared.UI.UIBus, TutorialBoxUp.
- **Checked (Play, client):** a stand-in Tutorial gui disabled -> false, no error; enabled -> true. Fresh-player join: 0 game errors (only TopbarPlus's getProductInfo HTTP 429).
- **Don't:** compare an `a and b and c` lookup result with `~= nil`; it can be `false`.

### 6 Dec 06:45 UTC (scheduled founder shift) Your trainer no longer floats over the Pull-Up Bar (v2713 saved)
- **Decision:** TrainerFollowClient.floorAt tries a second, longer ray (40 studs straight down from the point) when the short one (from 4 above, 14 down) finds nothing.
- **Reason:** in the fresh tutorial's Pull-Up step, Coach Lou hung in the air ~9 studs over the floor beside the bar. Your hanging hips put his spot 15+ studs up, the short ray never reached the floor, and the fallback (your root - 3) set his feet at hang height.
- **Where:** StarterPlayerScripts.TrainerFollowClient floorAt.
- **Checked (Play, 844x390):** GS2 save on the Pull-Up Bar with Lou: his feet stayed at y 0.23-0.24 (the platform) through 3 reps, standing beside the bar with his clipboard. 0 game errors.
- **Also seen in this tutorial run:** the squat and pull-up setups and reps (from the 6 Dec animation worker's "not yet seen" list) look right at phone size.
- **Don't:** use a short floor ray for a spot that follows a body part that can be high up (hang, jump); fall back to a long ray, never to the player's height.

### 6 Dec 06:40 UTC (scheduled founder shift) The coach never stands on a machine's frame; Benny's challenge card solid; launch gate PASSED on v2718
- **Decision 1:** TrainerFollowClient.machineSpot rejects a spot whose floor is more than 1.5 studs above the floor under the lifter. A fallback floor is no longer cached: the ray runs again next step.
  - **Reason:** the v2713 long-ray fix didn't cover the tutorial path. On the tutorial's Pull-Up Bar, Coach Lou still stood 9.4 studs up. His ring spot fell on the frame's Post (top y 9.60): the floor ray hit the post top, clearAt found room above it, and he stood on the post. (The long ray from v2713 stays; it is still right for high spots.)
  - **Where:** StarterPlayerScripts.TrainerFollowClient: machineSpot `ok()` (baseFloor) and step() (`state.lastFloor = found`).
  - **Checked (Play, fresh tutorial, 844x390):** at the Pull-Up Bar his feet sit at 0.23 (floor) beside the bar, clipboard in hand, through the set.
- **Decision 2:** Benny's tutorial challenge card ("Big now? Prove it!" + ARM WRESTLE) uses the kit's "card" surface at 4% see-through (was the "hud_box" glass at 42%).
  - **Reason:** your own body showed through it. His StoryCard and READY TO GROW were already solid (6 Dec 02:00).
  - **Where:** StarterPlayerScripts.StoryClient, challengePanel.
  - **Checked:** after the GS1 GROW the card is dark and solid, the same look as READY TO GROW.
- **Launch gate (v2718):** a fresh player (FreshPlayer, phone 844x390, Touch) went intro -> Flat Bench 8 -> pick (BACK tapped) -> Pull-Up -> Crunch -> Deadlift -> READY TO GROW -> GS1 -> Benny's card -> match won -> Agency / trainers -> Beach -> Coral met -> Beach push-ups. Funnel steps 01-20 all fired. **0 script errors** (client + server). Test attributes cleared. **PASSED.**
- **Also found, not bugs:** picker taps that "did nothing" were my own timing (the second pick only waits 5 s; the first tap landed before the picker showed). On the tutorial pick, a tap at 11 s left picked BACK at once.
- **Don't:** take a floor from a ray that may hit equipment; check it against the lifter's own floor.

### 6 Dec 08:10 UTC (scheduled founder shift) Bench lift view from the feet end; plate rack opens without a sliver (v2722 saved)
- **Played:** FreshPlayer + TestExisting + TestSpurts 4 + TestMuscleShare 0.5, phone 844x390 + Touch, TestStoryBeat Benny + Coral; Pro Flat Bench, then the Starter Gym Flat Bench; then a fresh player's tutorial Flat Bench.
- **Decision 1 (bench camera):** on a lying lift (bench, incline, lying; not the crunch) the lift camera faces you from the FEET end, turned 30° toward the open room (then -30, 0, 50, -50 if the line is blocked), at a steeper ~56° look (out 6, up 9). If your zoom is under 10.5, it is pushed out to 11 once (CameraMinZoomDistance 11 for 0.6 s, then back), so you can still zoom in.
  - **Reason:** the old view only turned toward the middle of the room. On the Pro Flat Bench that side was past your head: the view looked down over your hair and antlers, your chest was hidden, the bar ran across your face. With a short walking zoom (6.5 studs) the first fix put your raised knees at the lens.
  - **Where:** StarterPlayerScripts.MachineClient frameCamera (body axis = LowerTorso - Head, read 0.15 s after you sit).
  - **Never** from the side: that looks down the bar and the near plate fills the view (29 Oct).
- **Decision 2 (plate rack scroll):** when the rack window shows under 2.1 cards (phones), it opens with your heaviest owned plate at the very top and the next locked plate under it.
  - **Reason:** the old "locked one peeks 0.4" rule left a thin strip of the plate above at the top of the panel (queue 6 Dec 06:00).
  - **Where:** ReplicatedStorage.Shared.UI.PlateRack (CanvasPosition after the cards are built).
- **Checked (Play, 844x390):** Pro Flat Bench: whole body, bar, both hands and the plates in view; 45 LB at the top of the rack with the locked 100 LB under it. Starter Flat Bench: whole body + Coach Lou spotting at your head. Fresh tutorial: seated on the Flat Bench, "Tap REP to lift!", reps count 2/8, 0 errors.
- **Also checked (queue 6 Dec 06:00):** your trainer at the top-left of the Pro bench view is hidden whole by the lens fade now (every part LocalTransparencyModifier 1). The "glassy" near sleeve is an opaque Metal part (Transparency 0), the same as all 18 bar sleeves; it mirrors the bright floor. Left as is (owner-approved PBR bars, v2627).
- **Don't:** frame a lying lift from the room side alone; check where the head is. A Custom camera keeps the player's own zoom: measure it with camera.Focus BEFORE you turn the view.

### 6 Dec 08:20 UTC (scheduled founder shift) View turns behind you after a GROW; roll icons preload for real; Agency tour arrow clear of the panel (v2726 saved)
- **Played:** FreshPlayer + TestExisting + TestSpurts 3 + TestMuscleShare 0.9, phone 844x390 + Touch, TestStoryBeat Benny + Coral; Dex's line -> GO TO TRAINER AGENCY -> Agency tour (ROLL, CLOSE, MY TRAINERS, BEST EQUIP) -> TestMuscleShare 1.02 -> READY TO GROW at the desk -> GS4 GROW. 0 game errors (one Roblox CDN "HTTP 502" on an image, not ours).
- **Decision 1 (after a GROW):** when the GROW shot ends, the normal camera is turned to look from behind you (direction only; it keeps its zoom).
  - **Reason:** the shot looks at your face, and the Custom camera kept that side. After a GROW at the Agency desk you looked back over the desk edge, with the Deadlift's plates at the lens and its DEADLIFT sign by the left HUD column (queue 6 Dec 06:00).
  - **Where:** ReplicatedStorage.Shared.VFX.GrowthFX, step 5 "back".
- **Decision 2 (roll card pictures):** TrainerClient's join preload now loads ImageLabels (not bare id strings), and loads the roll card's boost icons (zap, coin, arrow-big-up, heart-pulse; Icon3D + Icons + IconArt) before the portraits.
  - **Reason:** a bare id string makes PreloadAsync fail at once without fetching (found 29 Nov in LoadingScreen), so this preload never did anything. On a fast first roll the MAX STAMINA icon showed as a plain pink dot (queue 6 Dec 06:00).
  - **Where:** StarterPlayerScripts.TrainerClient, the "(prompt 47)" preload at the top.
  - The card's empty first second is the reveal itself (a blue glow, then the trainer); not changed.
- **Decision 3 (Spotlight placement):** the arrow and word above a target now also count solid pieces of the same screen that only partly overlap their boxes (a panel edge, a pill). If blocked, they go under the target (when there's room for arrow + word). A window background that holds the whole box doesn't count.
  - **Reason:** the Agency tour's "ROLL ONE TRAINER!" sat on the panel's bottom border and the arrow on the MYTHIC GUARANTEED pill's end; only words were checked.
  - **Where:** ReplicatedStorage.Shared.UI.Spotlight (boxBlocked, used in layout's above/below check).
- **Checked (Play, 844x390):** after the GROW the view is behind you facing the desk, no desk edge or plates at the lens, no sign under the HUD. Roll card: EXP and MAX STAMINA icons drawn. Tour: "ROLL ONE TRAINER!" and "SEE YOUR TEAM" under their buttons with nothing crossing them; CLOSE and BEST EQUIP keep their side arrows.
- **Don't:** pass id strings to PreloadAsync (grep for it: other scripts may do the same). After any scripted shot that faces the player, turn the view back behind them.

### 6 Dec 08:27 UTC (scheduled founder shift) Six more preloads load for real; bench view straight from the feet first (v2728 saved)
- **Decision 1 (preloads):** GeneticsClient (lock icons), RunCardsClient (card faces), PlateNumbersClient (plate digits), LiftRankClient (rank emblems), Shared.UI.SideMenu (HUD tiles) and Shared.UI.CoachDialog (Dex's portrait) now pass ImageLabels to ContentProvider:PreloadAsync.
  - **Reason:** all six passed bare id strings, which PreloadAsync fails at once without fetching (LoadingScreen note, 29 Nov). So these "load at the start" fixes (e.g. "HUD tiles were blank for the first seconds", 30 Nov) never loaded anything. Found by grepping every caller after the TrainerClient fix.
  - **Where:** each file's PreloadAsync line (an inline wrapper; comment "6 Dec founder shift").
- **Decision 2 (bench camera order):** the feet-end view tries straight from the feet first, then 25° and 50° to each side (was 30° first).
  - **Reason:** on the fresh tutorial's Flat Bench the 30° turn put the next bench in the row at the lens corner. Benches stand side by side in rows, so the straight line is the clear one.
  - **Where:** StarterPlayerScripts.MachineClient frameCamera (angles).
- **Checked (Play, 844x390):** fresh tutorial join to the Flat Bench, 0 errors. Tutorial bench straight-on: body, bar and the row of benches symmetric, nothing at the lens. Pro Flat Bench straight-on: bar, both plates, arms, Coach Lou spotting at your head.
- **Don't:** trust a "preload" without checking it passes instances.

### 6 Dec 08:33 UTC (scheduled founder shift) The Coral lesson's GO button waits while you lift (v2731 saved)
- **Decision:** CoralTrainersClient hides its GO TO TRAINER AGENCY button while you're on a machine (MachineHud enabled); it shows again when you stand up.
- **Reason:** on the Pro Flat Bench the big gold button sat mid-screen right over your lifting body.
- **Where:** StarterPlayerScripts.CoralTrainersClient step(), phase "desk".
- **Checked (Play, 844x390, GS4 save, Benny + Coral beaten):** standing after Dex's line: button shown; on the Pro Flat Bench: hidden, body and bar clear; 0 game errors.
- **Tried and reverted:** a LoadingScreen change that kept a PLAY tap made before its handler connects. In Studio the handler connects at once (0.000 s gap measured), so the change couldn't be proven; the "lost" PLAY taps were the test tool (its first click after a Play start only focuses Studio). Source back to the old lines.

### 6 Dec ~08:45 UTC (main session) Bar jacks stand inside the plates, never in them
- **Decision:** every deadlift / row bar's jack stands (BarJack, BarJackSaddle, BarJackFoot) moved from 3.4 to 2.6 studs out from the bar's centre, under the shaft just inside the collar (collar 2.97-3.09, plates from 3.2). 132 parts on 22 machines (Gym, Pro, Powerlifting, Members, VIP, Gem Mine, Golden Era, Beach). Marked with the attribute MovedInward6Dec.
- **Reason:** owner screenshot "these are overlapping": the jacks stood at 3.1-3.7, exactly where PlateClient loads the plates (sleeveStart 3.0 + 0.2 outward), so the 45 / 25 / 10 plates cut through the jack's post and saddle.
- **Where:** Workspace machines with BarJack* parts. StrongmanYard StoneRow (no plates) left at 3.4.
- **Checked (Play):** Gym Deadlift (45, 45, 25) and Gym BarbellRow (45, 10) from a low side camera: jacks under the shaft, plates clear; GetPartsInPart on every plate part touches nothing outside the bar. The jack feet still rest on the platform.
- **Not checked:** bench storage horns (x 1.9-3.3, 3.7 below the bar) and the Remodel squat racks' long bar (y -1.1) at the bottom of a rep.
- **Don't:** put any machine part between 3.0 and 5.0 studs out along a loaded bar; plates live there.

### 6 Dec ~09:30 UTC (main session) Storage plates restacked: none inside a post, the floor or each other (v2735 published)
- **Decision:** the static storage plates (plates hung beside benches, racks, presses and plate trees; GymAssets PlateMeshes bodies) were restacked by script. Each moved stack now sits outside the frame against the post's outer face, biggest plate innermost, 0.02 apart, on a peg through every hub: the machine's own Horn (re-sized, its HornCollar at the tip) or a new black `StoragePeg`. A stack that sat in the floor was raised so its biggest plate clears the floor by 0.03. Stacks on the same post line were merged into one stack on one peg. Both VIP plate trees were laid out by hand (45s on the low +x peg, 25/10 on the top +x peg past the crystal, 35s low -x, 5s top -x; middle pegs empty, because neighbouring pegs are only 1.2-1.3 apart). The first VIP tree also moved +3 X out of the Leg Press it stood inside.
- **Reason:** owner screenshot "these are overlapping": the starter Flat Bench's 45/25/10 sat inside its upright, under the spotter step and 0.6 studs into the floor. A scan found 241 of 380 static plates clashing (posts 182, floor/base ~280 hits, spotter steps 24); the squat racks' plates had no peg at all.
- **Where:** Workspace, every machine / PlateTree with plate models (attribute `Restacked6Dec` on moved plates and pegs). Tool: `GYM ARC/Tools/restack_storage_plates.lua`.
- **Checked:** full-map check by hand-made math (the plates are CanQuery off, so spatial queries can't see them): 380 plates, 0 hits with world parts, 0 plate-on-plate, 0 plate-on-peg, every moved plate on a peg or the floor; moved pegs clash with nothing. Looked at the starter Flat Bench (the owner's camera), Gym Squat Rack, VIP plate tree in Edit.
- **Same publish:** the bar-jack fix (entry above) and the shift's v2722-v2731.
- **Not checked:** the Creator Hub error report after this publish; Play at phone size for these props (no scripts touch them).
- **Don't:** test plates with GetPartBoundsInBox alone (CanQuery off = invisible); group pegs by horizontal distance only (a plate tree's pegs stack vertically); move a horn's collars by "on the same line" (a bench has two horns on one line).

### 6 Dec ~10:30 UTC (worker: realistic exercise animations) Barbell lifts solved from the bar path; trainer pictures never 3D (v2741 saved, not published)
- **Decision 1 (owner: "make the exercise animations look realistic cuz rn it dont look realistic"):** squat, deadlift, barbell row, overhead press, bench and incline are now solved from where the BAR must be, like a real lifter. New `bars.stance` in MachineClient: the hips go where the lift needs them, the trunk leans by the angle that balances the bar, the feet stay planted flat (leg IK to the standing ankle point + an ankle that keeps the foot level, and the hips never ask the legs to reach further than they can). The hands follow the bar (arm IK).
  - Squat: hips and knees break together, thighs just under parallel (92°), shins 32°, trunk leans to keep the back bar over the mid-foot (upright at the top, 34° at the bottom).
  - Deadlift: the bar goes straight up over the mid-foot touching the shins; back ~58° at the floor, held while the knees straighten, then the hips drive through.
  - Row: bent 42-48°, soft knees; bar from over the mid-foot to the lower ribs.
  - OHP: 7° lean back at the bottom so the bar clears the chin, then locks out over the head.
  - Bench / incline: J-curve from over the shoulders to the lower chest, elbows tucked ~45-50°, forearms near vertical.
  - Reason: measured before (Edit): squat shins 62° with the hips over the heels and the feet sinking 0.4 studs; deadlift and row bars 1.2-1.65 studs in front of the feet; real lifts keep the bar over the mid-foot (study: `Research/2026-12-06 Realistic exercise form study.md`).
- **Decision 2 (rep tempo, `Shared.LiftMotion.Depth`):** each rep starts with a brace (14% of the lowering: breath in, chest up), then the controlled descent; the drive is explosive out of the bottom to 36% of the way up, then slows through the **sticking point** (strain shake, head back; longer on a grind), then speeds up to the lockout. Was: the strain sat right under the lockout, where real lifts are fastest. Biggest change per 5 ms: 0.042 depth (no pops). Curls, contract lifts, CRITICAL timing unchanged.
- **Decision 3 (owner: "some trainers pictures are not rendered"):** trainer pictures are never a 3D ViewportFrame rig again. `TrainerTile.placeArt` big tiles show his portrait picture kept alive with `TrainerPortrait.Breathe` (2.5% breath scale, small bob and 1.2° tilt, own phase per trainer). `TrainerPortrait.Icon` with no picture uses the silhouette picture; `TrainerPortrait.Art` with no full-body art (15 trainers: SolarCoach, PL*, GE*, HF*) uses his icon picture. Reason: my 6 Dec live 3D tile (WorldModel rig) left tiles blank, and the owner's rule is no ViewportFrames (laggy, no good lighting).
- **Where:** `StarterPlayerScripts.MachineClient` (bars.restFrames / legRest / stance / shoulderMid / handsOnBar / midFoot, new POSE_ANIMS Squat / Deadlift / BarbellRow / OverheadPress / BenchPress / InclinePress, just above poseFor), `Shared.LiftMotion` (Depth: brace + sticking point), `Shared.UI.TrainerPortrait`, `Shared.UI.TrainerTile`. Backups: `ServerStorage.RealForm_Before6Dec` (MachineClient, LiftMotion), `ServerStorage.PortraitFix_Before6Dec` (TrainerPortrait, TrainerTile).
- **Checked:**
  - Edit test rig (joint math without Play): all five lifts at depth 0 / 0.25 / 0.5 / 0.75 / 1, feet move 0.00, plus side screenshots.
  - Play (temporary data, RecordingMode, phone 705x338): Pro Flat Bench reps, bar 2.23 -> 1.08 with the J (0.9 studs toward the feet at the touch), elbows 43° at the bottom, feet on the floor and moved 0.000. Gym Squat Rack reps: thighs 88°, trunk 36°, back bar 0.05 from the mid-foot at the bottom, feet moved 0.001.
  - Trainer pictures in Play: all 23 grid tiles, all 23 reveal pictures (8 art + 15 icon fallback) and 4 big tiles (PLGus, GEApollo, HFTitan, SolarCoach) showed pictures; 0 ViewportFrames; the big tiles breathe.
  - 0 game script errors. Test attributes cleared, Studio in Edit.
- **Not checked:** deadlift / row / OHP in Play (I couldn't get onto the deadlift before the 5-minute limit; their Edit numbers are clean); the real Trainers / Agency screens opened by tapping (the tap didn't open them in the Play test; the components were built directly instead); a real phone.
- **Don't:** animate a lift by blending joint angles from top to bottom (the bar drifts, the feet slide); put the slow part of a rep at the top; show any trainer through a ViewportFrame.

## 6 Dec ~16:25 UTC Top bar and HALL OF FAME strip (owner screenshots; v2743 published)
- **Decision:** (1) The CANDY CANES counter is off the top bar (AdventClient: a stub; canes that fly up go to the XMAS tile). (2) TopBar.makeRoom: while a left TopbarPlus pill (e.g. the POSING SHOW timer) would reach the tile row, the leftmost tiles (TOP, then XMAS ...) step aside (attribute SteppedAside) and come back when there is room. (3) ProgressClient: the HALL OF FAME strip gets a dark graphite face (CanvasGroup HallFace + a faint gold wash) under its gold edge, like the NEXT card.
- **Reason:** owner: "what is this??" (a candy cane + "0" pill covering the TOP tile) and "the hall of fame ready button dont match at all with the other one in the bottom". The strip and the NEXT card are the same blue Quiet plate; the NEXT card only reads dark because its alter art + a black shade cover it.
- **Where:** StarterPlayerScripts.AdventClient, Shared.UI.TopBar, StarterPlayerScripts.ProgressClient.
- **Checked:** Play in Studio (705 px wide): with the posing timer on, TOP/XMAS/DAILY stepped aside, no overlap; the strip on a test copy beside the NEXT card: dark card, gold edge.
- **Not checked:** a real phone; the strip in a real Alter 15+ save.
- **Don't:** add any new TopbarPlus left pill without checking it against the tile row; give a HUD card the plain Quiet plate and expect it to look dark.
## 6 Dec ~23:30 UTC (7 Dec 00:00) Plates vs rack horns at the bottom of a squat (founder shift; in Edit, not saved yet)
- **Decision:** (1) `Shared.Config.Poses` Squat stance moved forward: position z 0.4 -> 0.75 (the bar's bottom spot moves 0.35 away from the back posts). (2) VIP Gym SquatRack2 and Gem Mine Squat2: the storage peg + its plates moved back onto the post (peg centre at x 2.736 like every other rack; Gem Squat2 also up to y 1.76 like Squat1). (3) Members Gym SquatRack moved +0.6 z (its loaded sleeve went 0.35 into the Starter Gym's brick front wall); Members Gym FlatBench moved +0.45 x (its loaded sleeve end touched the window glass).
- **Reason:** queue item "plates through bench horns / squat racks' long low bar". Measured in Play (TestExisting 4'0" kid, TestPoseDepth 1, max tier 116 plates = one 3.06-stud plate at 3.20-3.38 + small ones, sleeve to 4.96): the squat bar bottoms at y 2.62, 1.07 back toward the back posts; every rack mesh (21 racks: Gym, Members, VIP, Beach, Gem, Golden Era, Pro, PL, monoliths) has a grey storage horn on the back post at ~y 2.2 that cut into the outer plate's lower edge (screenshot from the bar end). The Gym rack's stored plates also touched it. VIP rack 2's peg floated 0.6 off its post; Gem Squat2's 0.9.
- **Where:** Shared.Config.Poses (Squat line), Workspace.Town.VipGym.Machines.SquatRack2, Workspace.Town.GemMineGym.Machines.Squat2, Workspace.Town.MembersGym.Machines.SquatRack / FlatBench.
- **Checked:** geometry scan (ray scan against every rack's parts and meshes, 17 steps from rack to bottom, plate rim at r 1.55): 21 racks hit before, 0 after with the new stance (one Gem storage plate hit at the very bottom, fixed by the restack). Benches / inclines: only the two Members walls/glass (fixed by the moves).
- **Saved:** v2748 (7 Dec ~00:10 UTC). **Not checked yet:** the new stance in Play (a big avatar near the front J-hooks), because another session started a FreshPlayer Play in the same Studio at ~23:50 UTC; deadlift / row / OHP not scanned (they start on the floor or a high rack).
- **Don't:** check plate clearance only at rest: test the bottom of the rep with the SMALLEST avatar (lowest bar) and the BIGGEST tier; meshes are CanQuery off, so a scan has to turn CanQuery on (and back) to see them.

## 6 Dec ~16:55 UTC Phone-mode HUD pass (v2751 published)
- **Decision:** after the owner's phone showed every top tile gone, the HUD was played on iPhone 7, Galaxy A06 and iPhone 13. Fixes: no "<" tab on the right column; the machine panel's AUTO button gets room in "beside" mode; the stamina bar moves left and narrows so it never sits under the machine card; top tiles squeeze (min 68%) before the leftmost ones (max 2) step aside, and only real visible pills count; the posing timer + JOIN are one SHOW tile (medal, countdown) in the tile row; the candy cane count shows on the XMAS tile ("XMAS" at 0); RECORD LIFT's sub line picks a text size that fits.
- **Reason:** owner: "test everything with phone mode, u see how that bug showed when it was on mobile device"; "the buttons are just gone now"; "the xmas buttons and stuff and candycanes disappeared".
- **Where:** Shared.UI.TopBar (makeRoom, PILLS.Show), Shared.UI.RightColumn, Shared.UI.MachineHud (placePanel), Shared.UI.HudBottom (avoidMachineCard), AdventClient, PosingCompClient, MaxOutClient. Tool: `GYM ARC/Tools/hud_overlap_audit.lua`.
- **Checked:** Play on all three sizes; iPhone 7 during the show countdown: XMAS 10, SHOW, DAILY, SETTINGS all visible, no overlap; audit left only false positives (thumbstick zone, stroked labels). Also carries the founder shift's v2748 squat stance.
- **Don't:** hide seasonal tiles for room; use TopbarPlus pills for new top-right items (they collide with the tile row on small phones).

## 7 Dec Bench legs with a real bend (owner: "their leg look too twisted like a 90 degree angle"; v2755 saved, not published)
- **Decision:** on BenchPress / InclinePress the feet are solved from the real hip height (`bars.benchFoot` in MachineClient). The knee aims for 75° (90 − 15) with the feet a little behind the knees and the thighs sloping down; on a low bench the feet walk forward (knee opens to ~100°); when the floor is out of reach the legs hang at 90% reach with a soft bend, on the toes. The ankle undoes the shin lean and the knee spread (the new ankle roll in `bars.legIK`, bench only), so the soles stay flat on the floor. Leg drive: the knees push out 0.07 rad more under strain.
- **Reason:** the fixed foot spot gave a right-angle box. A real bench setup has feet planted and slightly back, thighs sloping, a natural knee bend.
- **Checked in Play:**
  - Pro Flat Bench, 7'0" lifter (scale 1.4): knee 123°, thigh 45° down, shin 27° back, foot 0.15 behind the knee, soles flat (tilt 0.00) on the floor, feet 3.15 apart (hips 1.76), slide 0.000. The Pro bench is tall for Roblox legs, so 75° can't be reached there.
  - Starter Flat Bench, 4'0" lifter (scale 0.8): the floor is out of reach (hips 2.2 up, leg 1.5). The legs hang at knee 128° (was 156-167°, dead straight), on the toes, still.
- **Not checked:** the incline in Play. In two runs E didn't seat the test player on the Gym or Pro incline. It runs the same code, and the solve uses world vertical, so the incline tilt doesn't change it.
- **Where:** MachineClient `bars.benchFoot`, `bars.legDrive`, `bars.legIK` (ankle roll). Backup: ServerStorage.BenchLegs_Before6Dec.
- **Don't:** go back to a fixed foot spot, or set the ankle to 0 while the shin leans.

## 6 Dec ~17:15 UTC Phone lighting grade (v2756 published, with v2755 bench legs)
- **Decision:** on phones (MobilePerfClient's low-end path) a second ColorCorrectionEffect "PhoneGrade" (contrast +0.11, saturation +0.18, tint #FFFAF4) is added and Lighting attribute PhoneGrade = true makes GymMoodClient darken the indoor fill (x0.72/0.70/0.66) with exposure -0.15, and DayNightClient darken the day outdoor fill (x0.80/0.78/0.74).
- **Reason:** owner: "why is lighting so bad on phones". Cause: every phone is low end from the start, so we turn off world shadows, bloom, sun rays and far lights; Roblox also drops phones to a low graphics level. The PC grade with a bright blue-grey fill then looked grey and flat. A colour correction and a darker fill cost no frame rate.
- **Where:** StarterPlayerScripts.MobilePerfClient, GymMoodClient, DayNightClient.
- **Checked:** Studio Play, iPhone 7, Play quality 1 + TestMobile: starter gym and plaza before / after next to the PC look (Q12): bricks warm again, machines and walls have shape, sky not washed. PC unchanged (no PhoneGrade). Not checked: Gem Mine and night on a phone.
- **Don't:** turn shadows back on for phones (frame rate); set Lighting.Ambient directly (GymMood tweens it): go through the PhoneGrade attribute.

## 6 Dec ~17:55 UTC Incline toes, phone tiles size, plate menu from the top (v2758 published)
- **Decision:** (1) Incline / bench: when the legs can't reach the floor (bars.benchFoot's 0.9-reach clamp), the toes point down until the toe tip touches the floor (bars.benchHang, max 65°) instead of a flat foot floating. (2) Top tiles never squeeze under 85% (was 68%); on screens under 760 px wide the level pill drops the word EXP ("1B · 6'2.4\"") to make room. (3) The plate menu always opens scrolled to the top (lightest plate).
- **Reason:** owner: "check the incline bench legs too"; incline Play check: a 7'0" lifter's flat feet floated 0.30 studs over the floor (seat too high for Roblox legs; hip 2.6 over the floor vs leg reach 2.1). Owner on the phone tiles: "i feel like these dont look good on phone but they look good on pc" (68% = 32 px tiles). Plate menu: "the default scroll for me is at 45 lb when it suppose to start ... from the top" (this replaces the 6 Dec 08:20 "best plate at the top" choice).
- **Where:** StarterPlayerScripts.MachineClient (benchFoot + bench leg block), TopBarClient (refresh), Shared.UI.TopBar (makeRoom), Shared.UI.PlateRack (open scroll).
- **Checked:** Play, iPhone 7: incline knee 122°, toes 42° down, toe gap -0.03; tiles 40 px with XMAS, SHOW, DAILY, SETTINGS all visible (TOP steps aside during the countdown); plate grid CanvasPosition 0 (5 LB, 10 LB on top). Not checked: a 4'0" lifter on the incline; other incline benches (same code).
- **Don't:** squeeze tiles under 85% to fit; jump the plate list to the heaviest plate.

## 6 Dec ~18:05 UTC Every incline's legs + the machine card on phones (v2761 published)
- **Decision:** (1) Bench / incline legs on a tall seat: the toes cover what they can at ~45°; past that the knee opens (leg reach up to 0.98) so the toe tip still lands. (2) On a phone the machine card's last row holds one thing: a full-width LOAD BEST (text 16) while a heavier weight is ready, otherwise the zone word ("GOOD WEIGHT ...") on the whole line. PC unchanged (word left, LOAD BEST right).
- **Reason:** owner: "check the other incline benches too" and, on the card, "these look messy on phone" ("GOOD..." squeezed to 9 px beside a tiny LOAD BEST that sat on the goal bar and poked out of the card; the card is ~65% size on a phone).
- **Where:** StarterPlayerScripts.MachineClient (bars.benchFoot), Shared.UI.MachineHud (fitNow).
- **Checked (Play, 7'0" lifter):** Starter + Pro incline (seat 1.95): knee 122°, toes 42°, touching. Beach (2.12): knee 140°, toes 47°, touching. Powerlifting Heavy Incline (2.42): knee 145°, toes ~65°, toe tip 0.14 over the floor (Roblox legs are too short for that seat; the closest they get). Members / VIP inclines not enterable on the test save: same seat height as Beach (2.10), so same result; Gem Mine + Golden Era = PL height (2.42). Card on iPhone 7: LOAD BEST 527-634 x 171-183 inside the card (ends 184), no overlap with the bar.
- **Don't:** squeeze two things into the card's last row on a phone. Not done: a foot plate on the three 2.42 inclines would close the last 0.14 (a model change).

## 6 Dec ~18:20 UTC Foot plates on the three tall inclines (v2764 published)
- **Decision:** a low-poly diamond-plate foot rest (Blender mesh, `Art/FootPlate/`, asset 123255820965877, 464 tris) across each 2.42-seat incline under the lifter's feet: Powerlifting Heavy Incline, Golden Era Incline, Gem Mine Incline. Model `InclineFootRest` inside each bench; its tread rests on the bench's centre rail (top 0.62 over the floor) and the seat post goes through the tread's middle on purpose. The bench model's attribute `FootTopY` (world Y of the tread top) is the floor the leg code aims the feet at (MachineClient bench leg block).
- **Reason:** owner "Yes, add foot plates": Roblox legs are too short for a 2.42 seat (toe tip 0.14 over the floor even with the knee open). Real commercial Olympic incline benches have a foot plate for this (study: `Research/2026-12-06 Incline bench foot plate study`).
- **Checked (Play, 7'0" lifter, PL incline):** feet land on the tread (lowest foot corner 0.04 into the tread top = sole contact), no float. Plates CanCollide/CanQuery off, no clash except the seat post (intended) and the rail it rests on.
- **Don't:** name new parts `FootPlate` inside a bench: the benches already have small `FootPlate` pads under their legs (my first placement script deleted one per bench by name; restored as mirror copies before saving).

## 6 Dec ~18:30 UTC Every incline checked seated (v2766 published)
- **Decision:** the Powerlifting gym has TWO PLInclines (x -133 and x -143); v2764 only plated the first. The second now has the same `InclineFootRest` + `FootTopY`.
- **Reason:** owner: "check the members and vip inclines too & all the inclines".
- **Checked (Play, 7'0" lifter; members-only benches opened by replacing MembersService.Allowed on the test server only, never saved):**
  | Incline | Seat top | Knee | Toes | Feet |
  |---|---|---|---|---|
  | Starter x2, Pro | 1.95 | 122 | 42 | on the floor |
  | Beach | 2.12 | 140 | 46 | on the floor |
  | Members, VIP | 2.10 | 137 | 46 | on the floor |
  | PL x2, Gem Mine, Golden Era | 2.42 | 122 | 26 | on the foot plate |
  ("on" = lowest foot corner 0.03-0.04 into the surface.)
- **Don't:** find benches by path alone (`Machines.PLIncline` returns only the first of two); loop over children by name.

## 6 Dec ~12:05 UTC Floor bars sit as high as their biggest plate (founder shift; went live in the main session's v2769)
- **Decision:** a bar that rests on the floor (deadlift, row, block pull: rest under 1.6 studs over the surface under its plates) is raised so its biggest plate stands on that surface (+0.02). PlateClient works out the lift (a ray down at each plate spot, anchored parts only, cached per machine) and sets a local attribute `PlateLift`; MachineClient raises the bar's rest (barRest = the original rest + PlateLift) and puts the idle bar there, so the bar, the plates and the bottom of the pull move together. Racks and benches never get a lift (their bars rest 2.2+ studs up).
- **Reason:** queue item "scan deadlift / row / OHP paths". Measured in Play (7'0" Hall of Fame save): plate sizes run to 3.06 studs (forged plates; plain 75s 2.42), but every floor bar's rest was set for a 2.3 plate: with the 3.06 plate the Gym deadlift's plates sank 0.27 studs into the platform at rest and at the bottom of every rep; on the Powerlifting platforms (rest 1.05 over the wood) even the plain 45s sank 0.10.
- **Where:** StarterPlayerScripts.PlateClient (wanted(): barFloor cache + lift), StarterPlayerScripts.MachineClient (trySetup: plateLift()).
- **Checked (Play):** PL deadlifts x3 + block pull + PL row idle: plates 0.02 over the platform (were 0.10 into it), lift 0.05-0.18. Gym deadlift with a forged 3.06 plate loaded: lift 0.37, bar 1.40 -> 1.77, plate centre = bar centre, plate bottom 0.24 over the 0.22 platform. **Rep checked after v2769 (~12:20 UTC, 7'0" lifter on the Gym deadlift, forged 3.06 plate):** lift 0.37; bar = plate centre = hands at every depth; plate bottom 1.64 / 0.99 / 0.30 at depth 0 / 0.5 / 1 against the 0.22 platform (was -0.05 at the bottom before). Plain plates unchanged (0.33 at the bottom). 0 script errors.
- **Also checked (no change needed):** the new squat stance (Poses.Squat z 0.75) with a 7'0" lifter: the real bar + plates on the Gym rack never touch the rack at any depth; the same path with 3.06 plates as a ghost on all 21 squat stations (Gym x3, Members, VIP x2, Beach x2, Pro x3, Gem x2 + monolift, Golden Era x2 + monolift, PL x3 + monolift), walls included: clear. In use the bar sits at the walk-out spot (0.1-0.7 behind the hooks), so the 0.04 bar/post touch at the racked spot never shows while lifting.
- **Don't:** set a floor bar's rest by hand per machine: the lift follows the plates. Never move barRest without moving the plates' tracking with it (plates are tracked against barRest when they're added).

## 6 Dec ~18:45 UTC No PLATES button: the plate rack is always open (v2769 published)
- **Decision:** (1) The weight card's PLATES button (and the tap-the-weight toggle) is gone; on every plate machine the rack opens by itself and stays open, the tutorial included (it was closed there until tapped). (2) The rack re-fits when the UI scale / screen size changes (`Kit.OnScale` in `PlateRack.Bind`).
- **Reason:** owner (phone screenshot): "remove this plate button and just have this as default. also why is there a gap at the bottom?"
- **The gap:** workspace attribute `TestPhoneSize = 844x390` had been left saved in the place by a test. In Studio it squeezes every Kit.Root into an 844x390 box, so on a 16:9 screen the HUD stopped ~66 px above the bottom. Live servers ignore it (IsStudio only). Cleared (and TestHallOfFame); founder shift told.
- **Where:** `ReplicatedStorage.Shared.UI.PlateRack` (Refresh: rackOpen / weightTap hidden, auto-open every visit; Bind: OnScale re-fit).
- **Checked (Play, iPhone 7 666x374, phone layout):** no PLATES button, rack open on sit-down, bottom 10 px above the boost row showing 5 + 10 LB; HUD reaches the screen bottom; TestPhoneSize on/off re-fits the rack (157 <-> 204 px); 0 errors.
- **Don't:** save the place with any `Test*` workspace attribute set.


### 6 Dec (worker: leaderboards + icons) Leaderboards always fill; HUD icons load first (saved v2776, not published)
- **Decision 1 (server, `LeaderboardService`):** a board whose read fails (DataStore error or empty read budget) is retried after 8, 16, 32, 64 s (only the failed boards), not 90 s later. The last good boards are cached in a normal DataStore (`LeaderboardCacheV1`, key `boards`, saved at most every 5 min, only when every board read fine, never in Studio) and published the moment a new server starts (today's reps dropped if the cache is from another day).
  - **Reason:** owner: "the leaderboards sometime dont load". A new server had no older list, so one failed read left that board EMPTY until the next refresh 90 s later. Small servers have a tiny sorted-read budget (5 + 2 per player a minute), so this happened often.
- **Decision 2 (client, `WorldBoardsClient`):** a board that streams out gives its SurfaceGui back to its panel (it used to be destroyed, so a panel streamed back in had no board); a panel that streams in waits up to 10 s for its Board gui; a 3 s safety loop fills any board in the world that has no filled gui; before data arrives row 1 and the You line say "Loading..." (not blank).
  - **Reason:** same owner line. The place streams out by `LowMemory` (phones), which is when boards vanished for good.
- **Decision 3 (`ReplicatedFirst.LoadingScreen`):** the HUD's own pictures are preloaded first, the moment Config/UI replicates (0.2 s after join, no wait for game.Loaded), as ImageLabels: request 1 = Logo3D, skate button, the left menu tiles + MENU (`Config.HudIcons`), MenuIcons, Icon3D (top-bar tiles, coin), BoostIcons + `Config.Boosts.Art` (boost bar); request 2 right behind = Logo, glows, ShopIcons, DealBackgrounds, IconArt, Icons, Glyphs; plus Theme.Overlays (kit glass / gloss). The UI step waits up to 3 s more for request 1. Player attributes `HudIconsStart` / `HudIconsLoaded` (seconds since join) show the timing.
  - **Reason:** owner: "the icons and logos take a while to load". `Shared.Preload` queued the UI icon sets LAST, behind every world mesh, sound and alter texture, so they waited in the queue.
- **Checked (Play, 5 joins):** before: boost bar icons arrived 9.6-11.2 s after join, top-bar / menu tiles still blank when the HUD showed. After: icon preload starts 0.2 s after join, all HUD icons in at 6.0 s; 0 of 132 visible HUD images missing 2 s after the loading screen. Leaderboards: all 21 world boards filled with real rows on every join; a panel taken out of the world and put back kept its board and refilled. 0 errors.
- **Not checked:** a cold join on a slow phone (Studio caches images), a real low-memory stream-out, and a live server with a failed first read (the retry path is code-read only).
- **Also:** cleared a saved `TestSkipMenu` workspace attribute (it skipped the menu in every Studio Play).
- **Don't:** queue UI icons behind world assets; destroy a moved board gui when its panel streams out.

## 6 Dec ~19:30 UTC Plates: only your own plates, load freely, TOO HEAVY, effort stamina, record lift capped at +25% (v2780 published, with the workers' leaderboards / icon preload and smaller Santa hat)
Owner: "the record lift is too op", "when i try to put plates quickly or remove them, for a milisecond it become like multiple 45s and 10s and 25s and 35s and 5s like the old system. we need to completply remove that old system since also it lags the game", "rn i cant add plates", "if they try to lift a weight that they cant, make it so that there is like a shaking animation and it says like too heavy", "more effort = more stamina used", "in pr, they can only do 25% more than their current liftable recommended weight as the max and also more effort = more stamina used in that system too".
- **Decision 1 (flicker + lag, `PlateClient`, `PlateRack`, `MachineService`):** the bar draws only the lifter's own plates: your `Loadout` (local) or the lifter's `PlateLoad` (new MachineAction "Loadout": the server copies the rack's plate list onto the machine so every player sees the real plates; cleared on leave). The old split (`PlateLook.Split`) is now only the look of an idle machine nobody loaded. The redraw key is the plate list only (not the weight step), and a change pokes PlateClient to redraw on the next frame (player attribute `PlateRackLoad`). `PlateRack.fromWeight` (LOAD BEST / server weight change) fills with your own rack plates, biggest first, no Split.
  - **Reason:** the flash was PlateClient falling back to the auto split for the moment between your tap (Loadout, new weight) and the server's Tier arriving (LoadoutTier ~= Tier), then rebuilding again: 3 rebuilds a tap.
- **Decision 2 (can't add plates):** the rack loads freely up to the heaviest weight made of plates you own (`Machines.LoadTier`); the server's SelectTier accepts it. A plate you don't own / the bar's top says so in a kit toast (was a hidden text line + a Denied sound).
- **Decision 3 (TOO HEAVY):** lifting more than `Machines.OverTier` (130% of your max) = no rep, no stamina: the bar shakes hard in your hands (0.9 s), the screen trembles, a grunt, "TOO HEAVY!" by the lifter and a kit toast "You can lift up to X lb here: take plates off (your max Y)". Client checks first (beginRep), the server checks too (`lift` -> RepResult `tooHeavy`). Sitting on a machine whose saved pick is now too heavy starts you at your max. The card's zone line says "TOO HEAVY · MAX X" in red.
- **Decision 4 (effort stamina):** a rep over your working max costs (weight / max)^3 x the stamina (`Machines.Effort`, `EffortPower = 3`): 115% = 1.5x, 130% = 2.2x. Client `canAffordRep` mirrors it.
- **Decision 5 (record lift, `Config/MaxOut`, `MaxOutService`, `MaxOutClient`):** done on the rack you're on: recommended = that machine's working max; the most you can pick = +25% (`CapShare`, `MaxOut.Limit`); your muscles lift the recommended weight x MAX OUT POWER (x TITAN), perfect timing adds up to 25% (`TimingBonus` 0.15 -> 0.25), never past the cap. Each try costs 5 reps of stamina x (weight / recommended)^3 (`MaxOut.StaminaCost`), paid at Start. The window opens on your max, shows "Record · Max X lb · Uses N stamina", quick buttons are MAX +5% / +10% / +25%.
  - **Reason:** before, Capacity walked the ladder past its top x alters x stars, +15% timing +10% Titan, and the weight picker allowed any weight: records far above anything you could train.
- **Checked (Play, phone size):** 7 fast taps (100 ms apart) = 7 redraws, each the exact plate list, never a mixed split; redraw 1 frame after the tap (was up to 0.25 s). With TestWorkCap 3 (max 95, over 115): loading 2x45 went to 295 lb; the rep was refused (server RepResult tooHeavy, no stamina used), bar + camera shake, toast read right. Record lift: asked 99,999 lb -> clamped to 115 (= 95 x 1.25), cost 45 stamina at 121% (25 at the max), perfect taps lifted it. 0 errors.
- **Not checked:** another player's view of PlateLoad (one-player test); real tap input into the world (Studio's virtual clicks don't reach UserInputService; the same code path ran from the server answer).
- **Don't:** draw a bar from the weight step while the lifter has a loadout; cap LOADING (cap LIFTING); let MAX OUT capacity walk past the machine's own max.

### 6 Dec (worker: Santa hat size) Santa hat made smaller: lower crown, shorter droop
- **Decision:** the v3 plush Santa hat is scaled 0.87 wide/deep and 0.66 tall (Handle 2.32×1.92×1.86 → 2.02×1.26×1.62). The bone chain (Root > Bend > Tip > Pom) and the HatAttachment are moved by the same factors in handle space (rotations kept), so the skinned mesh, the droop and the cuff stay in step and the cuff still sits on the head. Handle attribute `Shrunk6Dec` marks it. No remodel, no script change.
- **Reason:** owner: "the christmas hat is too tall and long".
- **Where:** `ReplicatedStorage.XmasItems.SantaHat` and Holly's hat at the Cane Shop (re-seated with AddAccessory). Saved as place v2777 (not published by the worker).
- **Checked (Play):** normal avatar, and a 7' one (BodyHeightScale 1.40, HeadScale 1.15): front, side and 3/4 shots show a low beanie-style hat, with the cuff on the head/hair and the face clear. The accessory scales evenly with HeadScale. HatWiggleClient still swings the droop (the tip bone turns when the head moves). 0 game errors.
- **Don't:** resize only the MeshPart's Size on this hat. Bones and the HatAttachment don't follow a Size change, so the cuff ends up in the wrong place. Scale the bone positions and the attachment with it.

## 6 Dec ~13:00-15:30 UTC (worker: studio-queue) Plates for others, kid/7'0" bar paths, reveal framing, first-10-min prompts, GS4 -> Dante, SNOWDAY code (saved v2790, not published)
- **Decision 1 (plates others see, `PlateClient` step):** when someone sits on a bar, the bar keeps the plates it already showed until their own plates arrive (Loadout or the server's PlateLoad, max 1.5 s).
  - **Reason:** MachineService enter() sets Tier from LiftTier, so other screens drew that tier's old split for ~0.25 s before PlateLoad came.
  - **Checked:** server sets UserId + Tier, then PlateLoad 0.3 s later. Before: 2 redraws (split flash). After: 1 redraw straight to the real plates. PlateLoad draws with no local Loadout.
- **Decision 2 (deadlift bar path, `MachineClient` POSE_ANIMS.Deadlift + new `bars.legPush`):**
  - While the bar is above the knees, the shoulders sit behind it, so it hangs in front of the thighs.
  - The bar is pushed forward out of any leg/pelvis part it would cut (read from the body as last drawn; only the hands follow).
  - **Reason:** a 4'0" kid with the biggest plates (Diamond 2.9 studs) never gets the bar below the knee, and the bar sat inside the thighs/pelvis. A 7'0" lifter's bar cut LowerTorso at the top and the shins at the bottom.
  - **Checked:** kid (Gym deadlift, f6 x2 + s): 0 body hits at any depth, plates >= 0.03 above the floor. 7'0": 0 hits at every depth, hand gap <= 0.03, plates >= 0.11 up. OHP (Members) passes the head (min 0.85 to the centre, needs 0.71); only big hair/antlers touch. Row (Members) clean.
- **Decision 3 (roll hero shot, `Shared.VFX.RollCinematic`):**
  - Aim at head - U*0.55k, from a little further back and less low: at(-1.3,-1.4,7.6) -> at(-0.8,-1.3,7.2), was (-1.7, 7.0) / 0.8k.
  - Your own character fades whole when any of its parts is at the lens.
  - **Reason:** The Bull's horns and head were cut off the top. Your own red antlers were at the lens in Gino's shot.
  - **Checked (video):** PLBull (tallest, 6.3) shows the whole head and horns. Gino and Goliath show full heads, and no antlers at the lens.
- **Decision 4 (playtime gifts, `PlaytimeClient`):** gifts held during the tutorial or a moment are shown as ONE toast, 9 s after it ends ("PLAYTIME GIFTS 1-3/15").
  - **Reason:** a fresh run got 3 gift toasts 5 s apart right after the first GROW, on top of "Tap GENETICS" and "New item!" (6 toasts in 19 s).
- **Decision 5 (tutorial band, `TutorialClient`):** on a reps step, while you're on its machine, the band toast doesn't say the line. The rep card already says it.
  - **Reason:** the band showed "Train your CHEST: do 10 reps!" ~0.3 s before the rep card showed the same line.
  - **Not re-played after the fix:** a fresh save run.
- **Decision 6 (machine sign name, `MachineSignsClient`):** no sign while its name would sit in the top HUD band (top 16%) or under a side column (left/right 20%).
  - **Reason:** right after GROW at the Pro Flat Bench the name read "PRO FL[4,346]BENCH" behind the coins pill. At Dante a "DEADLIFT" name sat behind TRAINERS/ITEMS.
  - **Not re-played after the fix:** the scene itself (compiles, 0 errors in Play).
- **Decision 7 (weekly content):**
  - New title "Snowed In" (Rare, Social). Only the code grants it (`Config/Titles` SnowedIn, launchEvent id CodeSnowDay).
  - New code **SNOWDAY** = Snowed In title + 25 Candy Canes + 1 Protein Shake, ends 18 Dec 23:59:59 UTC (`Config/Codes`).
  - **Checked (Play):** " snowday " redeemed (title + canes + shake), the second try says "Already used." 0 errors client + server.
- **Checked clean:**
  - GS4 -> GS5 at 844x390 (FreshPlayer + TestExisting + TestSpurts 4 + TestMuscleShare 0.95, TestStoryBeat Benny + Coral). Dante's shadow shot, Dex's Agency line, Agency tour (ROLL -> MY TRAINERS -> BEST EQUIP; arrows on the right buttons at phone size), GO THERE -> Pro Flat Bench.
  - 10 reps -> READY TO GROW -> GROW 5'4" -> 5'8" with antlers whole. NEXT BOSS Beat Dante -> GO TO -> ARM WRESTLE card (60 vs 55) -> match.
- **Open (not fixed):**
  - (a) After the first Dante match, the StoryCard buttons (ARM WRESTLE / LATER) took no emulated taps: InputBegan processed=true, button events never fired, nothing found on top. SHOP still worked. It could be the Studio touch emulator; check on a real phone.
  - (b) Both Dante matches were lost: my taps began during the countdown at ~5/s, so this is a test effect, not balance.
  - (c) GO TO DANTE lands with Dante half behind your head.
  - (d) The tour arrow on BEST EQUIP covers "(MAX +800%)".
  - (e) PC 1920x1080 tour placement not seen (same code path, more room).
  - (f) Fresh save ~6.5 min: TAP GENETICS spotlight + FREE TRAINER card + GO TRAIN CHEST pill on screen together (gift toast fixed only).
  - (g) First GO THERE tap swallowed when Dex's "Tomorrow a free roll" box popped at the same moment.
- **Lessons (testing):**
  - The biggest plate is 2.9 (Diamond, PlateTiers tier 6): read PlateTiers live, not old notes (3.06).
  - Duplicate rolls skip the cinematic: test reveals with trainer ids the save doesn't own.
  - Never measure a cutscene from execute_luau: the MCP resets the camera after any call that changed it. Use video_capture.
  - TestStoryBeat = boss id beats him on the server (StoryService:427). Use it to reach the Pro Gym fast.
  - StoryService accepts Wrestle only within 120 s of the card. An open card older than that does nothing (a possible cause of (a) on long waits).
- **Where:** see each decision. Place v2790 (saved, not published). Every touched script compiles. Test attributes cleared.
- **Don't:** draw another lifter's bar from the weight step before their PlateLoad; aim the hero shot at the chest of a tall trainer.

## 6 Dec ~13:57-14:12 UTC (scheduled founder shift) TOO HEAVY / RECORD LIFT live findings re-tested (saved v2794, not published)
- **Decision 1 (no change to loading or the record cap):** the live findings (rack capped near 115-129%, record window above +25%, no stamina) do not happen on the current build (v2790). Kept the 19:30 design.
  - **Reason:** played at 844x390: FreshPlayer + TestExisting (deadlift max 95) and TestHallOfFame + TestHallLevel 30 (max 185 / 255). 45 pairs load to 185 on 95 and 435 on 255; the card says TOO HEAVY; a REP tap = "TOO HEAVY! You can lift up to 315 lb here: take plates off (your max 255)", stamina stays 108. A locked plate tap = "100 LB PLATE · Buy it at the PLATE SHOP"; past 455 = "NEEDS 100 LB PLATES". RECORD LIFT opens on 185, "Max 230 lb · Uses 30 stamina"; +100 twice clamps to 230 (58 stamina), stamina 108 -> 50 at the start. The live test was 19:33-19:49 Myanmar time = 13:03-13:19 UTC, the minutes v2780 went live: old v2769 servers.
- **Decision 2 (goal line when overloaded, `MachineClient` refreshTier):** on a plate-rack machine (Bar / Stack, not dumbbells) the goal line is always the next step from your max ("Train BACK to lift 225" on a 185 max), never the overloaded weight.
  - **Reason:** loaded to 435 on a 255 max it said "Train BACK to lift 405" (the snapped step), which reads like a wrong number next to a 435 card; the red TOO HEAVY tag already says the load is too much.
  - **Checked (Play):** 275 on a 185 max: "Train BACK to lift 225 LB", TOO HEAVY toast on REP. Dumbbells / treadmill keep the old rule (their - / + looks at a weight).
- **Decision 3 (fail flash words, `MaxOutClient` attempt):** the 0.65 s fail flash shows a red "FAILED!" and an empty ring centre.
  - **Reason:** it showed the last ring with "TAP AS THE RING HITS!" and "5" after the lift had already failed.
  - **Checked (Play):** fresh save, 55 lb on a 45 max with no taps: red FAILED! over the ring, ring off 0.65 s later (logged every 0.5 s), FAILED toast. 0 errors.
- **Where:** StarterPlayerScripts.MachineClient (target line), StarterPlayerScripts.MaxOutClient (fail branch). Place v2794 (saved). Test attributes cleared.
- **Not checked:** the live game after the next publish (queue item); a real phone.
- **Don't:** "fix" a live finding before reproducing it on the current build; cap loading again (cap LIFTING).

## 6 Dec ~14:18 UTC (scheduled founder shift) GO TRAIN pill no longer shows under a FAILED record lift (saved v2795)
- **Decision:** the record-lift rings (`MaxOutRings`) are a cover screen (`UIBus.CoverGuis`), and they stay up from the last ring until the server answers (`MaxOutClient` runRings no longer turns them off; attempt does: at once on a lift, 0.65 s later on a fail).
- **Reason:** a fail throws you off the rack (MaxOutService LeavePlayer), so GO TRAIN (polled every 0.5 s) came back under the red FAILED ring; the rings were also off for one round trip before the fail flash.
- **Where:** ReplicatedStorage.Shared.UI.UIBus (CoverGuis), StarterPlayerScripts.MaxOutClient (runRings end, attempt after Finish).
- **Checked (Play, 844x390, fresh save, 55 lb on 45 max):** rings on 7.7-13.5 s with no gap, red FAILED! over the ring, GO TRAIN back 0.3 s after the ring went off. Stats labels / MUSCLES step aside during the rings (cover screen rule). 0 errors.
- **Don't:** turn the rings off before the server's Finish answer.

## 6 Dec ~14:27 UTC (scheduled founder shift) No prompts during a roll reveal; Christmas lights leave the lens in the normal camera (saved v2798)
- **Decision 1 (`TrainerClient`):** world ProximityPrompts are off while the roll overlay (`TrainerRoll`) is on or its world cinematic plays (overlay attribute `Cinematic`, set around RollCinematic.Play), saved and restored like TankTopClient.
  - **Reason:** live screenshot: the Agency's "E Roll trainers" prompt sat under "COACH NIA" in the reveal (the cinematic hides the overlay, so it needs its own flag).
  - **Checked (Play, 844x390, level-30 save):** prompts off for the whole roll card (logged every 0.05 s), back on after CLOSE. The cinematic shot did not play in the re-test run (code path only).
- **Decision 2 (`LiftViewClear`):** the decor lens rule (small Xmas / Decor parts within ~6 studs in front of the camera go fully away) now runs in the normal camera too, not only on a machine.
  - **Reason:** live: zoomed out in the Starter Gym the camera rose into the CeilingLights strings (Neon, CanQuery off, so the camera passes through) and bulbs filled the view.
  - **Checked (Play):** walking under the strings at zoom 26: 66 normal-camera ticks, 0 decor parts visible within 4 studs of the lens, up to 4 faded. 3,579 decor parts checked every 0.1 s (distance only). 0 errors.
- **Where:** StarterPlayerScripts.TrainerClient (after the overlay is made + around RollCinematic.Play), StarterPlayerScripts.LiftViewClear (decor block). Place v2798.
- **Don't:** add another ProximityPromptService writer without save / restore; fade decor by raycast (it is CanQuery off).


## 6 Dec ~14:35 UTC v2800 published: SNOWDAY code, TOO HEAVY load room, group announcement
- **Decision:** Published v2800. It includes:
  - the Studio worker's v2790: plates others see, kid deadlift path, trainer hero shot, quieter tutorial toasts, signs under the HUD, and code SNOWDAY (title "Snowed In" + 25 Candy Canes + 1 Protein Shake, until 18 Dec);
  - the founder shift's v2794-v2798: goal line, FAILED ring, roll prompt hidden, string lights fade;
  - `Gains.Zones.LoadMax = 1.6`: the rack loads up to 1.6x the working max with your own plates;
  - PlateRack shows "LOCKED ..." / "BAR IS FULL" on the rack itself.

  Posted the Group announcement "SNOW DAY UPDATE + NEW CODE!" in Myanmar Builders Club.
- **Reason:** the owner said "do them all".
  - The live tap test "failed" TOO HEAVY and the record lift cap, but it ran on an old v2779 server: it saw "RECORD +25%" buttons, while v2780 says "MAX +25%". The current code was re-tested by the founder shift and the main session, and it works. At level 1 a bench already loads 315 lb on a 45 lb max.
  - LoadMax only matters at high levels.
- **Where:** `Config.Gains`, `Config.Machines.LoadTier`, `UI.PlateRack`; Group 33151111 announcements.
- **Checked:** LoadTier table in Play (levels 1/10/30, plates 0-2); compiles; 0 errors.
- **Don't:** trust a live test without checking the server version (the buttons' wording, or the version in Settings). Old servers keep old code until they empty.

## 6 Dec ~16:00-17:45 UTC (worker: studio-queue, follow-up) Dante card, one prompt at a time, Dex box vs taps, Dante view, tour arrows, row aura (saved v2806, not published)
- **1. Dead ARM WRESTLE / LATER after a Dante loss: not reproduced.**
  - Tried 3 ways at 844x390 Touch: the card before any match, after a loss with no taps, and after a loss with 8 taps on TAP. LATER and ARM WRESTLE took the tap each time (Activated fired).
  - Last time's dead card was the Studio touch emulator. That session also had my own server teleports in the middle of story shots.
  - **Real dead path fixed (`StoryService` wrestle):** the server ignored Wrestle when the card had been open more than 120 s, so ARM WRESTLE did nothing at all. Now an old card still counts while you stand at the boss. The range check is unchanged, and with no card ever shown it is still refused.
- **2. Three prompts at ~6.5 min (`ChapterTipsClient`):** while the TAP GENETICS (or INVENTORY) tip's arrow points, the tip sets `UIBus.DexTalking`. NextGoalClient (FREE TRAINER card) and ProgressClient (GO TRAIN pill) already step aside for that, and come back when the arrow ends (opened, window, machine, or 15 s).
  - **Checked:** code path only (both readers confirmed in source). The spurt-2 tip wasn't re-played.
- **3. GO THERE tap lost under Dex's box (`TourClient`):**
  - Dex's "Tomorrow a free roll" line now also waits for 4 s with no tap or click (TAP_CALM), so it can't pop up on a finger that is already moving.
  - The exact layer that ate the tap wasn't found.
- **4. GO TO DANTE view (`Shared.UI.GuidePath` Teleport):** the landing turn now grows 22 -> 50 deg until the target is >= 32 deg clear of your head (was a fixed 22 deg; Dante sat 12-13 deg from your head).
  - **NOT verified:** in this Studio session the Custom camera ignored every direct camera.CFrame write, even far from Dante and from a real tap (asked 40 deg, kept the old yaw the next frame). Earlier test steps may have left it in that state. A body-turn attempt was removed again because it couldn't be checked.
  - Check on a real phone / a fresh Studio: GO TO DANTE should show him clearly right of you.
- **5. Tour arrow (`Shared.UI.Spotlight`):**
  - A right-side button whose side arrow would cover a word gets its arrow above or under instead.
  - When above is blocked too, with no room under, it goes on the button's right if that spot has no word and the screen has room. The ROLL / X3 case stays above.
  - **Checked:** phone 844x390: BEST EQUIP's arrow sits under the button, clear of "(MAX +800%)" and IRON-BORN. PC 1920x1080: no room under or right, so it sits above and covers part of "IRON-BORN" during that one tour step (was over "(MAX +800%)").
- **6. HEAVY aura (`Shared.VFX.LiftFX`):** AURA_HEAVY 150/215/255 -> 70/140/255 (deeper blue), alpha 0.55 -> 0.3. CRIT unchanged.
  - **Checked:** screenshot on the Barbell Row mid-rep (aura fired in a loop). Now a thin blue shell; skin, shirt and bar colors readable, no white wash.
- **7. Tours at PC 1920x1080 (TestPhoneSize 1920x1080):** Agency tour ROLL -> CLOSE -> MY TRAINERS: the arrows point at the right buttons, the words are readable, and the boxes are clear of the targets.
  - MY TRAINERS tour: the tile, EQUIP and the Dex box at the top.
  - Seen, not changed: the EQUIP step's word sits on the trainer picture's feet; the SKIP pill touches the Dex box's corner.
- **Checked:** every touched script compiles. Test attributes cleared. Place v2806 saved, not published.
- **Lessons (testing):**
  - The Studio touch emulator can leave a session where taps on one ScreenGui's buttons, or direct camera CFrame writes, stop working. Before calling it a game bug, reproduce it in a fresh Play with the same steps.
  - Never PivotTo the player from the server during a story shot: the shot's camera / blur state is left behind.
  - Studio's Spotlight arrow is 46 px. A bottom-right button on a PC-size layout has no room under or to its right.
- **Don't:** let a server "card shown" timer silently drop a button press. Refuse it with a message, or accept it while the player is in range.

## 6 Dec ~14:58 UTC v2806 published (Studio worker follow-ups)
- **Decision:** Published v2806. It contains:
  - the Dante card's ARM WRESTLE now works after it has been open more than 2 minutes;
  - the TAP GENETICS / INVENTORY arrow counts as Dex talking, so the FREE TRAINER card and GO TRAIN pill wait;
  - Dex's free-roll box waits for 4 s with no tap;
  - the GO TO DANTE camera turns up to 50°;
  - tour arrows never cover words;
  - the Barbell Row HEAVY aura is deeper blue at 0.3.
- **Reason:** owner "do them all"; worker items after v2800.
- **Checked:** worker Play tests at phone and PC size. The GO TO DANTE camera is NOT verified (Studio camera ignored turns). The 6.5 min prompt pile-up was checked in code only.
- **Don't:** treat the GO TO DANTE fix as proven until a real-phone check.

## 6 Dec ~16:10 UTC Record lift has a real animation: grind, FAILED crash, LIFTED lockout (v2808)
- **Decision:** while the rings run, the lifter lowers the bar and grinds it up to a sticking point, at about 45% of the way, with a wobble and a shake.
  - **FAILED:** one last push, then the bar sinks with gravity and crashes onto the floor, rack or chest. That gives a bar shake, a grunt, and the plate drop + crowd "ooh" timed to the crash. Then you are thrown off and fall over.
  - **LIFTED:** the bar drives up and locks out.
- **Reason:** owner, 6 Dec: "failed should have animation". Before, the bar never moved during a record lift; a fail just pulled you off the rack.
- **Where:**
  - `MachineClient`: `FEEL.MaxOutDepth` / `MaxOutGrind`, `repDepth` → `state.maxOut`, and the player attribute `MaxOutPhase` "lift|t" / "ok|t" / "fail|t".
  - `MaxOutClient` sets that attribute.
  - `MaxOutService` waits 1.4 s before `LeavePlayer` on a fail.
  - `MaxOutWorldClient`: the fall waits up to 2.6 s; the plate drop is at 0.75 s and the "ooh" at 1.0 s.
- **Checked:** Play on the Pro Deadlift (high-level test save) with a real Start/Finish fail at 715 lb:
  - bar Y 2.09 → floor 1.43 by about 1.3 s;
  - off the rack at about 1.4 s, then the fall;
  - simulated LIFTED: 1.95 → lockout 2.63 in 0.4 s;
  - 0 game errors.
- **Don't:** others don't see the grind and crash yet (only your own client animates it); they see the FAILED pop and the fall. Not checked on bench or squat poses (same depth curve: 1 = bar low).

## 7 Dec ~05:40-06:35 UTC Kid floor-bar paths: row stops at the floor, Gem Mine crystals moved (founder shift; v2813 saved, not published)
- **Decision 1 (`MachineClient` POSE_ANIMS.BarbellRow):** the row bar never goes below its floor rest (`barRest`, which includes PlateLift, so the biggest plate stands on the platform). When the lifter's whole row path sits that low (ribs under rest + 0.4: a 4'0" lifter with big plates), the pull runs from the floor rest up to at least rest + 0.4, and the bar moves forward with the leaning chest (tan of the lean) so it never cuts into it. The hands follow the bar.
  - **Reason:** queue item "OHP, row and deadlift paths with a 4'0" kid, plates at the biggest size (3.06)". Scan in Play (4'0" via the Settings height 48 on a Hall of Fame test save, forged 3.06 plate loaded, TestPoseDepth 0 / 0.5 / 1, every non-Beach deadlift / row / block pull / OHP, CanQuery turned on for the scan): the row plates sank up to 0.39 studs into the platform and floor on every gym (Gym x2, PL, Pro, Gem, Golden Era, Members). Deadlifts, block pull and OHPs were clear.
- **Decision 2 (map):** Gem Mine Gym: two `CrystalsInside.Crystal` models moved back from the deadlift (1.35 and 0.60 studs, away from the bar) so the 3.06 plates no longer pass through them at any bar height (ghost-plate sweep 0.4-2.8 over the rest: 0 hits). Screenshot: the crystals still frame the platform.
- **Seen, not changed:** PL deadlift / comp platform and Golden Era mats sit 0.01-0.03 above the surface PlateLift's ray sees (CanQuery off): too small to see.
- **Checked (Play):** after the fix, 4'0" with 3.06 plates on all 7 rows + Gem deadlift: plates 0.02-0.08 above the platform at every depth, no scenery hits; Gym row: bar 1.84 -> 2.18 over the rep, no bar/body hits; 45s 1.43 -> 1.79. 7'0" row unchanged (2.14 -> 2.88). Screenshots at both ends. 0 game errors. VIP Gym machines not entered (VIP pass; same code path).
- **Don't:** test lifts on a save whose height changed while seated (the body rebuild breaks the pose: bar read 3.5 studs up). Change the height first, then enter the machine.

## 6 Dec ~16:20-17:00 UTC (worker plates-vip) VIP / Members gyms on the current plates, club boost from your best gym, load past your max + TOO HEAVY struggle, no plate on the treadmill (saved v2817, NOT published)
Owner: "in the vip gym and member gym ... still using the old increase weight system and not plate system ... the plates in there are still using the old plates ... in vip its gonna be 20% more than their best gym boost and in members gym its 10% more"; "let them add more plates if its too heavy, just say TOO HEAVY when they try to lift and then have the struggling animation"; "in treadmill, there is a plate ... it should just increase speed".
- **Decision 1 (old club plates removed):** the Members gym's ruby plates and the VIP gym's diamond plates are gone from the code. `PlateClient` lost `clubOf`; `PlateLook` lost `CLUB_FACE` and the `club` argument of `LookKey` / `Specs` / `Build`. Every gym's bar now shows the same current bumper plates. The static storage plates in both gyms were already the current UV'd meshes: same MeshIds and the same print as the Starter Gym. No change needed.
- **Decision 2 (plate system there):** the club machines already open the plate rack; on a fresh save the Members bench had no − / +. The old system the owner saw there was the club plate look, now removed. Not checked on a high save: the Members machine becomes its Pro / Powerlifting copy (`BestVersion`), and those copies are also `plateKind = "Bar"`.
- **Decision 3 (club boost):** `Config/Members.BestGymGains(data, player)` = the best boost among the gyms the player has open: Starter / Beach x1, Pro x1.25, Powerlifting x1.5, Golden Era x2, Gem Mine x2.5. `Members.ClubGains` = that x `Members.Gains` (1.1) or x `VipGains` (1.2, was a flat 1.25). `MachineService` lift uses it for Members / VIP machines, in place of the copied machine's own gym bonus. Golden Era / Gem Mine are unchanged. Texts: VIP sign "+20% GAINS", MembersClient toasts, Monetization VIP perk lines.
- **Decision 4 (load past what you can lift):** `Gains.Zones.LoadMax` is removed. `Machines.LoadTier` now goes up to a full sleeve: bar + 2 x `Machines.MaxPlatesPerSide` (8) x your heaviest owned plate (a single stack: 1 x). Standard 45s can now pass the forged-plate steps. Those steps are always over `OverTier`, so lifting them is TOO HEAVY. `MachineService.selectTier` dropped its "plate tier not owned" refusal: LoadTier covers it, and the lift check still refuses the rep. `PlateRack` says "BAR IS FULL · No room for more plates on this bar" only at that sleeve cap.
- **Decision 5 (TOO HEAVY struggle):** `FEEL.TooHeavyShake` now also starts the record lift's fail grind on your machine: a repState with `maxOut + tooHeavy`, and `result = "fail"` after 1.3 s. `FEEL.MaxOutDepth` (fail branch): when `tooHeavy`, the bar goes back up to the rack 1.25-1.85 s after the fail starts, then "done". It is `lockedOut`, so there is no rep and no EXP; stamina stays. Taps during the struggle are ignored. The toast, red "TOO HEAVY!" popup, grunt, bar shake and screen tremble are kept.
- **Decision 6 (machines without plates):** `PlateClient.wanted` skips `trains = "Stamina"`: the treadmill used to draw a resting "plate" sized from its mph number. Models with a real pin stack (attribute `Stack`) get no plate cards: `PlateRack` `state().per = nil`, so − / + moves the pin.

| Machine type | Plates? | Load control |
|---|---|---|
| Barbell lifts (bench, incline, squat, deadlift, OHP, row, monolift, block pull; Pro / PL / Gem / club copies) | plates on both sleeves | plate rack (up to 8 a side) |
| Leg press, hack squat | plates on the sled's sleeves | plate rack |
| Cable / pulley machines with a pin stack (lateral raise, reverse fly, leg curl, bicep curl, tricep pushdown, woodchop, shrugs, calf raise; Strongman stone stacks) | none: the pin stack shows the number | − / + moves the pin (new 6 Dec) |
| Bodyweight + added weight (pull-up, dips, crunch, hanging leg raise, push-ups, planche, muscle-up; Pro hip thrust) | one resting plate = the added weight (belt / vest / chest plate) | plate rack (one stack) |
| Treadmill (Starter + Pro) | none (fixed 6 Dec: it drew a plate) | − / + = speed in MPH; distance = mph x MetersPerMph |
| Dumbbell spots | none (dumbbells in the hands) | − / + dumbbell weight |
| Strongman stations (atlas stone, keg, log, yoke, farmers, tyre, truck, sandbag) | none (own implements) | − / + |

- **Checked (Play, phone layout 666x374, Pass_VIP + TestGroupGift):** Members Gym flat bench, fresh save: plate rack opens, no − / +, blue 45s, no ruby. Loaded 515: card "TOO HEAVY", REP = toast "TOO HEAVY! You can lift up to 185 lb...", stamina 108/108, bar dips, grinds up, gives way and returns in ~2.5 s. Took plates off: normal reps, EXP up, stamina used. VIP squat rack: 585 (6 a side drawn), same struggle. VIP deadlift: 8 x 45 a side = 765, the 9th tap = BAR IS FULL toast; REP = TOO HEAVY + struggle. Treadmill: 0 plates, MPH − / +, no rack. Every machine type's Plates folder was counted (table above). Boost math with mock saves: starter 1.10 / 1.20; Pro 1.375 / 1.50; PL 1.65 / 1.80; Golden Era open VIP 2.40; Gem Mine 2.75 / 3.00. 0 errors in Output (last Play).
- **Not checked:** the pin-stack − / + in Play (every test save was story-locked out of the Pro / Beach cable machines; the change is one line in `PlateRack.state`). Members / VIP on a high save (Pro / PL copies). The real EXP number per rep in the clubs (only the formula was checked). Output from the earlier Plays (it resets each Play; only the last one was read).
- **Don't:** bring back the club plate looks; cap LOADING at x the max (cap LIFTING with OverTier); draw a plate on a cardio machine; give a pin-stack machine plate cards.

## 6 Dec ~16:40-17:05 UTC Come-back present you can SEE + x2 EXP + opens live at the reset (main session; in Studio, not published yet)
- **Decision:** the day-1 "come back tomorrow" gift becomes a visible present: a dimmed gift tile in the boost row (`ActiveBoostsClient` source `ComeBackPresent`) with the time to the UTC reset under it ("7h", "42m"); tap = "3 FREE ROLLS · 3,000 COINS · 2x EXP", "Opens in h:mm:ss · any day this week". Shown once Coach Dex promised it or after Growth Spurt 1 (never in the tutorial). The gift now also gives **x2 EXP for 20 min** (`Economy.ComeBack.ExpBoost = 2, BoostMinutes = 20`; BoostService source "ComeBack", saved as `onboarding.comebackBoostUntil` so a rejoin keeps what's left; own timed tile "ComeBackBoost"). Still playing at the UTC reset = it opens right then (15 s check in `RetentionService.ComeBack`). Dex's line, the come-back card and the open toast name all three parts (Dex said "a free roll", the gift is 3).
- **Reason:** audit top fix + Retention deep plan #1-2: the gift was only words in a card; D1 ~7%. A visible locked present with a countdown is the cheapest pull back to day 2. Kid-safe: no guilt words, window 7 days ("any day this week").
- **Where:** `Config.Economy.ComeBack`, `RetentionService` (comeBackBoost, ComeBack), `ActiveBoostsClient`, `BoostsClient`, `TourClient`, `ComeBackClient`; Studio hook `TestFirstJoinDaysAgo` (PlayerData, temp data only).
- **Checked (Play, iPhone 7 emulation):** day 1 (TestExisting + TestSpurts 2): dim "7h" present tile in the row next to the playtime gift. Day 2 (TestFirstJoinDaysAgo 1): +3,000 coins (TimedReward:ComeBack), `ComeBackBoostEnds` 20 min, GainsBoost +1.0, x2 tile with timer, present tile gone. 0 errors.
- **Not checked:** the open toast on screen (a blurred modal was up in the test; the toast waits for a free screen), the tap card text on a real phone (hover does nothing in emulation), the live open at the reset.
- **Don't:** show the present in the tutorial; use FOMO words ("last chance", "you'll lose it").

### 6 Dec ~16:40-17:15 UTC (worker: quests / sell look / leaderboard) Quest icons from the clay set, new sell pick, bigger TOP LIFTERS (saved v2821, not published)
- **Decision 1 (quest icons, owner: "quests still use the old icons"):** `DailyClient.questIcon` uses the clay 3D set the HUD uses, never the run-card emblems (`RunCards.Art.Types`, the muscle in a dark glowing square). REPS = IconArt dumbbell; TRAIN N GROUPS = the HUD MUSCLES tile arm (`HudIcons.Tiles.Muscles`); DO 40 CORE / BACK... = IconArt biceps-flexed on a tile in that group's HUD colour (`HudIcons.MuscleGroups[group].accent`, darkened gradient + accent border); arm wrestle / spot / cardio / posing keep their BoostIcons (already clay; the medal was fine).
- **Decision 2 (sell pick, owner: the pink-red wash + big white X "still looks outdated"):** one kit piece `TrainerTile:SetSellMark(on)`: the card stays readable under a 55% dim, a crisp red border round the card (outside it, like the picked card's yellow one) and a red badge with a white bin ON the top-right corner (the EQUIPPED badge's shape and place, drawn over it). Used by the Agency's QUICK SELL (`TrainerClient` markSold) and MY TRAINERS' SELL picks (`TrainersPanel`). The red veil + Icons.Close X are gone.
- **Decision 3 (TOP LIFTERS, owner: "make the leaderstats menu bigger"):** `LeaderboardClient`: rows 40 -> 50 px, panel 304 -> 372 px, title 21, names 18, rank / LB total 19, rank word / count / RANKS / PROFILE 15 (every word >= 15 px on a phone); a PC screen grows it with its height (`scaleNow` = viewport height / 720, 1 to 1.3, on the panel's UIScale, the open pop scales from it); rows shown = what fits between the top bar and 90 px above the bottom (hotbar / jump), the rest scroll.
- **Checked (Play, Studio phone emulation 666x374, smaller than 844x390):** Quests: CORE yellow / BACK blue tiles with the clay arm, medal kept, close-up checked. MY TRAINERS sell: 2 picks show dim + red border + bin badge, CONFIRM line "Sell 2 trainers for +2,870 coins", CANCEL clears both (nothing sold). Agency-style (rarity) tile drawn with the mark next to an unmarked one: readable. TOP LIFTERS: min text 15 px, 3 rows fit above the hotbar; HUD overlap audit: nothing new (only Title vs Count / RANKS inside the board's own header, text apart; MenuBar Stats/Inventory and Trainers/Store were there before). 0 script errors.
- **Not checked:** the PC look of the board (the Studio window stays in phone emulation; scale logic only); the real Agency grid with QUICK SELL on (the grid builds only at the Agency desk; the same TrainerTile piece was drawn instead); a board with 2+ players. A join/leave toast can sit over the board's title for a few seconds (was so before at 304 px too).
- **Don't:** use `RunCards.Art.Types` for HUD / quest icons (it's card art); wash a whole card in a colour or draw a big X over a trainer to mark it.

## 6 Dec ~16:50-17:40 UTC (worker: winter-lifts) WINTER LIFTS: Christmas music in every area + winter decor in the Pro and Powerlifting gyms (saved v2824, not published)
- **Decision 1 (music, owner: "rn its winter lifts so we should make all the gym have christmas music"):** new `Config.Sounds.XmasAreaMusic`: every music area (Starter, Pro, Powerlifting, Strongman, Court, Beach, GoldenEra, GemMine, Vip, Members, Town, PumpShop = Town, WinterYard, Default) gets its own 3-track upbeat Christmas list (rock / EDM / pop; heavy rock in Powerlifting + Strongman, funk-boogie in Golden Era, EDM in VIP / Gem Mine). `Shared.Audio.tracksFor` uses it while `Gym.StarterGym.Xmas` is in the Workspace (= AdventService's switch: `Advent.Active` = event dates + the `Xmas_Enabled` kill switch; StarterGym is a Persistent model, so every client sees it wherever it stands). When the folder leaves or comes back mid-session the list where you stand swaps at once (StarterGym ChildAdded/Removed). After the event the old AreaMusic lists come back by themselves. Volume setting / mute untouched (Music SoundGroup).
- **Tracks:** all Roblox licensed APM (creator APMOfficial, `isFree` in the Creator Store), checked to load, measured (PlaybackLoudness at 15/35/55/75%) and levelled in `MusicGain`. Dropped: 1837321800 (does not load), 1838114089 and 9039775761 (too quiet even at gain 2). WinterYard's sleepy "Winter Holidays" / "Christmas Tree" replaced by Rocking Christmas + Holiday Bliss (Jingle Bells jazz kept).
- **Decision 2 (decor):** the Starter Gym and the 5 town gyms already had the Phase 3 winter look; the **Pro Gym and Powerlifting Gym had none**. Built with `_Builders.XmasGymDecor` (same tree / garland / wreath / LightSpan kit, warm bulbs), each in a `Xmas` folder with `XmasDecor` (AdventService parks it in ServerStorage when the event is off; LiftViewClear already fades any `Xmas` folder at the lens).

| Gym | Object | Where | Why |
|---|---|---|---|
| Pro | tree 12 studs, faces west | (147.5, -11), floor 0.17 | end of the entrance hall: seen straight from the Starter door; 0 prompts within 14 |
| Pro | garland | entrance glass wall header x 45.1, z -84..-63.5 and -40.5..-20.5, y 14 | skips the neon sign (z -62..-42) |
| Pro | swag + wreath | over the Starter->Pro door (x 45.1, z -12.6, y 9.4 / 13.4) | marks the entrance |
| Pro | garland | front wall x 97..148.5, z -4.2, y 15 | over the lockers / street glass; clear of TVs and speaker |
| Pro | string lights x2 | y 16.2, z -16 and -46, x 47..151 | between the ceiling light bars |
| Powerlifting | tree 14 studs | (-71, -22) front-right corner | open floor, no prompts, clear of the east wall |
| Powerlifting | garland | back wall y 15.6 in 2 runs (skips the PR Bell x -97..-89); front wall each side of the loading door | under the boards, never over signage |
| Powerlifting | warm bulb strings x3 | under the beams at z -24 / -56 / -88, y 27 | warehouse beams |
| Powerlifting | wreaths x2 | side walls z -48, y 11 | between columns, above the bar holders |
| Powerlifting | snow | 16 sill pieces on the street windows (outer lip, split at the muntin), parapet tops | street-visible winter touch |

- **Checked:** overlap check by geometry (world AABB of every decor part vs every visible part; the first check, GetPartsInPart, missed CanQuery-off parts) = CLEAN in both gyms; MapAudit CLEAN; trees rest on the floor (0.02 gap); wreaths 0.23 off the wall. Play: teleported through all 13 music areas, each played a track from its Christmas list; event off (folder removed client-side) -> normal Powerlifting list, back on -> Christmas list; Music setting 0 -> group volume 0, restored. FPS in Powerlifting with / without the decor: 58 / 54 (noise, no cost); no new lights or particles beyond the 2 tree glints per tree. 0 game errors in Output.
- **Not checked:** a real 844x390 phone (Studio viewport 666x374); in-Play screenshots (the MCP camera fights a Scriptable camera; Edit player-eye shots used); hearing the tracks (picked by album / genre and measured, not listened to).
- **Not done on purpose:** roof snow on the Starter / Pro roofs (AC units and fans sit on them: snow would cut through them, or they'd float when the event ends); the old roof snow idea in Powerlifting was dropped for the same reason (AC units). Hall of Fame and Strongman Yard left as they were (not gyms; the yard has the Christmas Strongman look).
- **Don't:** put garland on the Pro back wall (it already has the Christmas window + mural + neon sign); trust GetPartsInPart for decor overlap checks (CanQuery-off parts are invisible to it).

## 2026-12-06 ~17:05-17:50 UTC (worker): one kit prompt at Coach Dex, PLATE SHOP = his first tab; old spotting removed (saved v2826, NOT published)
- **Decision 1 (one prompt, our style):** Coach Dex has ONE prompt: his TalkPrompt, now Style = Custom + attribute `KitPrompt`, ActionText "Shop". It is drawn by a NEW reusable kit piece, `ReplicatedStorage.Shared.UI.WorldPrompt` (started by `StarterPlayerScripts.KitPromptClient`): the machine-sign prompt look (dark-glass key with white edge: "E" on PC, the gamepad button, a tap dot on phones; action word under it) with the arm-wrestle label's gold-on-dark name pill above. Pixel-sized, AlwaysOnTop (a big player's own body hid it from the follow camera), offset (0, -0.6, 1.5) so Dex's face and the COACH DEX wall sign stay clear, hidden under any Kit window and in cutscenes. The desk's separate F "PLATE SHOP" prompt is no longer made (PumpShopService skips a PlateForgeCounter with ShopTitle).
  - **Reuse:** any new prompt: `prompt.Style = Custom` + `prompt:SetAttribute("KitPrompt", true)` (attribute `KitPromptOffset` to move it).
- **Decision 2 (PLATES first tab):** Config.PumpShop: Plates is the first section; Coach tabs = Plates, Supplements, Gear, Skins. Talking to Dex (QuestService.talk) opens Coach / Plates; GO TO plate shop (goForge) and any "Forge" open land on Coach / Plates. The PLATES tab shows PlateForgeUI's content (it no longer has its own window: `UIBus.PlateShopPanel.show/hide`); Coach Dex's window is 340 tall (other shops 290). The PLATES tab opens for everyone (OpenFor lets Coach/Plates through before the shop unlock); the other tabs then say "OPENS SOON. KEEP TRAINING!".
- **Decision 3 (old spotting gone):** moved to `ServerStorage.Removed_6Dec_Spotting` (disabled): SpotService, SpotClient, Config.Spotting (the "Spot" remote was runtime-made, now never made). Removed: SocialService hooks, MachineService's IsSpotting check (2 lines), ProfileClient SPOT button, Settings "Spot Requests" row, daily quest SpotTwice (+ its hint and GameEvents "Spot" listener), sounds SpotPush / SpotCombo / SpotAssist.
  - **SPOTTER'S CALL kept, no prompt:** its F "Spot" prompt (TalentClient, the one in the owner's screenshot "F · Lunges · LEGS · Spot") is gone. TalentService now spots by itself every 2 s: a holder within 12 studs of a player lifting spots them (same spot(): +10% EXP 30 s for the lifter, SpottedUntil / ActiveBoosts pill unchanged, coins + holder bonus, once per lifter per 30 s). Card text: "Lifters near you get +10% EXP 30 s, you get coins". A spot counts +1 spotReps (Spotter title, now "Spot 10 lifters with SPOTTER'S CALL.").
- **Reason:** owner 6 Dec: "coach dex and plate shop rn are 2 different proximity prompts ... i want it to be our own prompt system ... make the plateshop first tab of coach dex shop"; spotting must be completely removed.
- **Checked (Play):** phone (iPhone emulator 666x374): walk to Dex -> one prompt COACH DEX / tap dot / SHOP; tap -> Coach Dex window on PLATES (160 LB NEXT picked), SUPPLEMENTS / GEAR / PLATES tabs switch fine; E also opens it. PC (current device): prompt shows "E"; E -> PLATES; SKINS tab fine. No spot prompt, no Spot remote, no SpotClient, no Spotting gui. PlateShop funnel step 1 fires. 0 game errors (only Roblox CoreGui lines). Every edited script compiles.
- **Not checked:** two real players (Studio has one): SPOTTER'S CALL auto-spot with a second lifter; a gamepad; a real phone tap. Players holding today's SpotTwice daily quest lose that one card (and today's all-done bonus) for one day.
- **Don't:** add a Roblox-default prompt at Coach Dex's desk again; put plates back in a window of their own.
- **Leftovers (harmless, other workers' files):** MachineClient / MachineService still skip prompts named "SpotPrompt" (none exist); Analytics name map lists SpotService; machine `spotType` data and SpotPoints folders stay (TrainerFollowClient uses SpotPoints).

### 6 Dec (worker winter-inventory) Winter items are real inventory items: Santa hat card in GEAR with WEAR / TAKE OFF / SHOW (v2831 saved, not published)
- **Decision:** every LIMITED event wearable is a row in a new config, `ReplicatedStorage.Shared.Config.Seasonal` (id, model, picture, name, season, effect text or nil = looks only). The inventory's GEAR tab shows a card for each one you own, right after the belt and wraps: picture, name, LIMITED 2026, LOOKS ONLY (or its boost in gold), WEAR when off; TAKE OFF + a SHOW toggle when on (Show off = not drawn on you, a boost would still count). Saved per player in `data.xmas.off[id]` / `data.xmas.hide[id]`. Earning an item puts it on once; after that the player decides. Wearing no longer needs the event to be on (kept forever). Owning one opens the GEAR tab. Skins (Gingerbread, Frost Titan) stay in LOOKS > SKINS and titles (Christmas Spirit, Snowed In) in LOOKS > TITLES: they already had cards with equip.
- **Reason:** owner: "make the winter items be available in inventory too. like rn the santa hat is not in the inventory and u cant see stats or unequip and equip ... and not something that u cant unequip or equip or hide". The hat was auto-worn and only the Cane Shop stall could take it off; it also vanished when the event ended.
- **Migration:** old saves' `xmas.hatOff = true` become `off.SantaHat = true` on the next dress (AdventService, every 3 s + on spawn); until then `Seasonal.Worn` reads hatOff too. Nobody loses the hat or gets it forced back on.
- **New event rewards:** add a row to `Config.Seasonal.Items` + the Accessory under `ReplicatedStorage.XmasItems`; ownership = `data.xmas.unlocks[id] = true` (Advent `unlock`, Cane Shop, codes). Nothing else to wire.
- **Where:** `Config.Seasonal` (new), `AdventService` (dressHat = all seasonal wearables, no event gate; wear / showItem; remote actions Wear / TakeOff / ShowItem / HideItem; Studio-only test hook `ServerStorage.SeasonalTest`: grant / oldsave / rejoin / state, refuses real saves), `UI.GearPanel` (seasonalCard, Count, refresh on xmas), `Config.Guides` (GEAR tab opens for a seasonal owner), `AdventClient` (Cane Shop's worn check uses Seasonal.Worn).
- **Checked (Play, FreshPlayer + TestExisting, 1354x801 PC):** grant = hat on; card shows; TAKE OFF -> off + WEAR; WEAR -> on; SHOW off -> hat gone, card keeps TAKE OFF + OFF; rejoin (data.xmas through JSON + new character) keeps hidden, SHOW on -> back, rejoin keeps worn; old save with hatOff -> stays off after the grant. 0 new errors.
- **Not checked:** the 844x390 phone emulator (desktop control not approved this run; the card is the gear card's size and the window scales as one piece); a real DataStore rejoin (Studio test data never saves; the round trip was JSON); the Cane Shop REWARDS card after a take-off (code path unchanged except the worn check).
- **Don't:** force-wear a seasonal item again, or gate wearing on Advent.Active; add a winter wearable outside Config.Seasonal.

### 6 Dec ~17:40-17:50 UTC (worker great-christmas-event) WINTER LIFTS phase 1: the Christmas event lives on lifting (v2835 saved, NOT published)
- **Decision:** the Christmas event is now ONE event, WINTER LIFTS, layered on lifting:
  - every rep fills a cane bar on the XMAS tile (player attribute `CaneRing`); 1 Candy Cane per **15 reps** (was 60); the first rep of a session pops **+5**; a **golden cane** (1/25, 1/8 in a Blizzard) = 10 canes with a gold burst;
  - a **BLIZZARD** every 10 min in every gym (`BlizzardService`, halfway between two Mega Gift Lifts): 60 s, reps count 3x toward canes, +50% EXP for everyone (BoostService global "Blizzard"), soft snow around the camera, a top chip "BLIZZARD SOON 0:15" then "BLIZZARD! 0:45";
  - one explainer card **WINTER LIFTS** (Kit.Modal), shown once after the tutorial after 10 calm seconds, again from **HOW?** in the CHRISTMAS window's tab row;
  - progress bars on the Rewards cards (canes / price).
- **Reason:** owner 6 Dec: the event "feels like a SIDE-SIDE quest... WE NEED THE GREAT EVENT". Study ([[2026-12-06 GYM ARC - Great Christmas event study]]): every great event is a winter layer ON the core loop; ours was all side trips. Kid sims picked RepsPerCane 15 + a bar that moves on every rep (impatient sim: 75% still feel the event at 10 min vs 0% live). Design: [[2026-12-06 GYM ARC - WINTER LIFTS great event design]].
- **Where:** `Config.Advent` (RepsPerCane, FirstLiftCanes, Golden, Blizzard), `AdventService.OnRep` + remote action SeenWinterLifts (`data.xmas.wlSeen`), `BlizzardService` (new, Main OPTIONAL_SERVICES), `BlizzardClient` (new), `WinterLiftsClient` (new), `AdventClient` (cane bar, HOW?, card bars, golden pop), `ActiveBoostsClient` (Blizzard pill). Studio: workspace `FastEvents` = Blizzard first after 20 s, every 90 s, 30 s long.
- **Checked (Play, FreshPlayer, phone 844x390):** first rep +5 canes; 15 reps (5 Blizzard reps) = +1 cane; CaneRing moves per rep; Blizzard chip SOON + ON on a machine and walking, holds the top lane; +50% EXP pill; explainer fits (fixed: the picture overlapped the name and the end date fell outside: hero now scales, the date sits gold under the rows); HOW? opens it over the CHRISTMAS window (fixed: at the bottom it covered the first cane pack); snow visible as soft flakes (fixed: sparkles from 22 studs up hid behind the gym roofs). 0 new errors (only an old MegaLiftClient StarterGym infinite-yield warning).
- **Not checked:** a golden cane on screen (1/25 roll, code path only); the Mega Gift + Blizzard real timing over 20 min (FastEvents only); a real phone's frame rate with snow; the explainer's first-time timing after a real tutorial (forced open for the check).
- **Don't:** make event progress need a trip away from the machines; flash the screen when a Blizzard starts (gust + bells only); put the Blizzard on a fixed clock (it follows the Mega Gift); show the Blizzard chip in the right column (it folds away on machines).
- **Stand-in:** the Blizzard icon is the candy cane picture (no snowflake icon in the kit yet) - draw one with the art pipeline.

### 6 Dec ~18:00-18:20 UTC (worker: winter-lifts) "the lighting so bright now, everything white is glowing": checked, no lighting value changed; nothing changed in Studio
- **Checked (Studio Edit + Play, saved v2824):** Lighting saved values = the documented 30 Nov base: ExposureCompensation -0.25, Brightness 2, EnvironmentDiffuseScale 0.65, EnvironmentSpecularScale 1 (since v2627, 6 Dec plates), Bloom 0.14 / size 18 / threshold 1.8, SunRays 0.03, GymGrade CC (contrast 0.05, saturation 0.1, warm tint), Atmosphere 0.37 / haze 1.4. Runtime (GymMoodClient) = base + mood: Starter +0.55 (= 0.30), Pro +0.65, Powerlifting +0.1, town -0.25. Phones: bloom / sun rays off (MobilePerfClient) + PhoneGrade -0.15 exposure. The Winter Lifts work (music, Pro / Powerlifting decor) changed no lighting property and added no lights beyond the kit tree's own (same as every other gym tree); the snow is SmoothPlastic 238/243/250 like the other gyms' snow.
- A/B in Play: EnvironmentSpecularScale 1 vs 0.7 in the Starter Gym looked the same. The brightest whites on screen were the long-standing Neon pieces (street SignBulbs, lamp glows, light bars) and the players' auras. The Starter Gym ceiling (dark concrete 0.16 grey) renders light beige: that is its +0.55 mood exposure (owner 13-29 Nov), not new.
- **Not done:** no value changed, because nothing regressed in Studio and the owner has asked for both brighter (13 Nov "dark = sleepy") and darker (29 Nov) gyms. Needs the owner's screen (which gym, phone or PC, live or Studio) before tuning.
- **Rule (Lessons):** never raise bloom or exposure for an event; give an event its mood with colour (a ColorCorrection tint), not brightness. White surfaces must stay under the bloom threshold (1.8).

### 6 Dec ~18:51-19:10 UTC (worker plates-vip) "remove plates becoming transparent, i think the plates should always show": plates never fade (saved v2849, NOT published)
- **Cause:** the only code that made a plate see-through was `LiftViewClear` (the camera clear-view fade): a plate between the camera and your lifter went to 30% see-through (`PLATE_FADE = 0.3`, owner 6 Dec afternoon). Swept every other fade: `WorldLodClient` never touches machines, `MegaLiftClient` already keeps plates, `TrainerCameraFade` / `NpcLookClient` only fade people, `StoryClient` only hides parts during story shots, `PlateClient` / `PlateLook` never set transparency, and the plate rack's locked plate is the real plate dimmed (ImageColor3) under a lock icon, never see-through.
- **Change:** `LiftViewClear` has `isPlate(part)`: any part named *Plate* or with a *Plate* parent within 3 levels up (bar plates, the `Plates` folder incl. the sleeve, storage-peg plates, loose plates). It is skipped before the fade, so it is never faded in either camera, the lift camera or the free camera, on your machine or another one. `PLATE_FADE` is removed. Other machine parts (uprights, frames) still fade when they block you, and trainers keep the owner's 30% + outline rule.
- **Tested (Play, PC viewport 1354x801, not phone size):** Starter Gym flat bench, squat rack and deadlift. On each machine the camera orbited the lifter: 4 heights x 24 angles x 3 distances = 288 positions. Plate parts with any fade = 0 on all three (15 / 21 / 8 plate parts), and 12 squat-rack frame parts still faded when in the way. Screenshots with the camera right behind a plate show solid plates (bench yellow 25s, squat bar + storage plates, deadlift 45). Output: 0 errors.
- **Not checked:** phone-size viewport; Pro / Powerlifting / club machines (same script and same name rule, so expected the same). A plate right at the lens now covers that part of the shot instead of fading (the owner's call).
- **Don't:** never add plates back into any camera fade; if a plate blocks the shot, move the camera, not the plate.

## 6 Dec ~19:45-20:30 UTC (worker: winter-lifts) brick overlap report, not reproduced yet
- **Report:** owner screenshot `Art/Ground/refs/2026-12-07 owner bug - brick wall overlap.webp` ("bricks here are overlapping").
- **Found:** built-in Brick is mapped in WORLD space. Tested in Studio: two parts with different sizes, centres, and 0/90/180 rotations line up brick for brick, and one part up close shows no seams. So separate brick parts can't show offset courses unless two faces overlap. No brick Texture, Decal, Union, MeshPart or brick MaterialVariant exists in the place (checked all of Workspace + MaterialService). All Brick parts in one group share one colour.
- **Audit (coplanar check, every Brick part, 117):** the only big overlaps are StarterGym.Xmas.Opening pieces vs Shell.BackWall. They are Edit-only: BackWall is XmasHide and AdventService moves it to ServerStorage at server start. The rest are 1-stud corner columns, where two walls both fill the corner (Starter, GoldenEra, PumpShop, Powerlifting facade). Those only show on the outside, with the same texture and colour, so they're invisible. Nothing changed.
- **Checked in Play (phone UI, Q21):** Starter back wall inside + yard side, west wall (mirrors + clerestory windows), front wall + door, Starter side of the Pro glass wall, entrance vestibule, Powerlifting facade, Pro walls (all concrete). Clean every time.
- **Open:** the owner's spot (bulbs on black cords, NO garland, dark ceiling, black frame with glass below, "Back" button = on a machine) wasn't found. Need which gym / machine / way they faced.
- **Don't:** "fix" seams by adding Textures with offsets on plain Brick parts. Brick already lines up in world space, and a Texture on top of the material would itself make two patterns.

### 6-7 Dec (worker starter-gym-ground) Starter gym ground: our own textures, floor matched to the owner's reference (saved v2853, NOT published)
- **Decision:** the starter gym's ground uses our own maps (City Legends method: Python, procedural, seeded, 1024 px colour + normal + roughness, MaterialVariants that keep part colours, `OldVariant` / `OldColor` / `GroundSet` attributes for undo). 7 variants:
  | Surface | Variant (base) | Studs a tile | Images (colour / normal / roughness) |
  |---|---|---|---|
  | Gym floor + entrance floor | GA_GymFloorTile (Rubber), Part colour 100,100,106 | 32 (8x8 tiles of 4 studs) | 77820734606075 / 121875528142703 / 130113418703945 (spares 76429575457319 / 104630182473204 / 97682801759752) |
  | Green stretching mat | GA_StretchTurf (Rubber), colour 54,104,50 | 4 | 126302275428323 / 122650167295784 / 82520676802552 |
  | Lifting platform sides, pull-up platform, floor mat, yoga mats, mat edge | GA_RubberCrumb (Rubber) | 8 | 134487799296172 / 91219846118848 / 126271438667576 |
  | Lifting platform centres (6) | GA_PlatformOak (WoodPlanks) | 6 | 110178140972726 / 84542457258142 / 130371557750969 |
  | Town.GymFront paving (3) | GA_FrontPavers (Pavement) | 16 | 121113139780626 / 111387587553438 / 103701516261753 |
  | Sidewalks (19), kerbs (13), entry pad | GA_Sidewalk (Concrete) | 12 | 93360123082440 / 117295419483118 / 92172382608921 |
  | Street asphalt (6) | GA_StreetAsphalt (Asphalt) | 16 | 93295916275172 / 132732410929109 / 132617090416020 |
- **Reason:** owner 6 Dec: "for starter gym's ground, we should make our own texture like how we did for city legend's roads". Floor history: v1 grey/white fleck ("looks more like white dust scattered across the floor and the grass blends in"), v3b dark fleck ("the white dust should be darker"), then the owner's picture "this floor would be nice for starter gym" (`Art/Ground/refs/2026-12-07 owner floor reference.webp`): big charcoal tiles, per-tile mottled tone, thin crisp seams, NO fleck, satin. GA_GymFloorTile matches it; GA_GymRubberTile (fleck) stays in MaterialService unused. The green mat was the "grass": it now has its own turf variant and colour.
- **Where:** MaterialService GA_*; parts listed in `Art/Ground/GroundApply.luau` (apply + undo). Maps: `Art/Ground/ground_textures.py` (`python ground_textures.py maps [set ...]`), ids `Art/Ground/ids.json`. Study: [[2026-12-06 GYM ARC - Starter gym ground study]]. Base materials unchanged (footsteps, physics).
- **Checked (Edit, phone framing 844x390 = FOV 70 crop):** `Art/Ground/shots/`: trio_reference_before_after, before/after gym_normal, floor_close, platform_close, front street / street close, pavers, rejected_v1_white_dust. Texture seams fall on the shell's old 8-stud Seam strips (every second line), so no doubled lines. No geometry moved, so no new z-fighting.
- **Not checked:** Play (GymMoodClient Starter +0.55 exposure, phones' PhoneGrade -0.15) and a real phone; the after_gym_normal shot has the mat at its earlier brighter green (now 54,104,50, seen only close-up). Pre-existing, not touched: `Town.GymFront.Band` strips sit 0.01 over the pavers (possible far flicker).
- **Trap:** fresh images 502'd in Studio about half the time (even 15 min after upload, even when Approved at once), and Studio keeps that failure for the id all session; a missing colour map shows the raw part colour (floor turned flat beige). Upload two copies, wait ~5 min, assign, check the log for `HTTP 502`, switch to the spare. Never hold the Studio lock while waiting.
- **Don't:** put fleck back on the starter floor; give the floor's look to mats; raise the floor colour without the map loaded.

### 7 Dec (worker great-christmas-event) WINTER LIFTS teaches itself to a brand-new player: CANDY CANES! card, goal on the XMAS tile, Blizzard words (v2856 saved, NOT published)
- **Decision:**
  - no canes before the tutorial is done (AdventService.OnRep checks `data.onboarding.tutorialStep`);
  - the first cane after it opens ONE card, **CANDY CANES!** (kit gold panel, tap to continue): the cane, **+5 FIRST LIFT BONUS**, "LIFT = CANDY CANES: every lift fills the bar, full bar = 1 cane", "TRADE THEM FOR REWARDS: tap the XMAS button at the top", the cheapest reward you don't own + FROST TITAN SKIN with bars (5 / 40, 5 / 750); the canes fly to the XMAS tile after the tap. It replaces the WINTER LIFTS card popping by itself (that card is now only the HOW? card);
  - the XMAS tile shows the **goal**: its picture becomes the next reward (Santa hat), the label "5/40", gold + red dot when you can trade; the cane bar hangs just under the tile;
  - later sessions' +5 says "+5 FIRST LIFT BONUS"; golden says "GOLDEN CANE! +10 CANDY CANES";
  - Blizzard chip: "BLIZZARD SOON / Get on a machine: 3x canes!", "BLIZZARD! / LIFT NOW! 3x CANES · +50% EXP", then 5 s "BLIZZARD OVER / Next Blizzard in 9:00";
  - HOW? card: golden odds (1 in 25, 1 in 8 in a Blizzard), "FROST TITAN SKIN".
- **Bug fixed:** a brand-new player (no `data.xmas` yet) lost the first-lift +5 at once: OnRep read its xmas table before the bonus and then wrote that older copy back. Now it reads after.
- **Reason:** owner 7 Dec: "they already know what canes are and an average new noob player wouldnt even know what canes are". Blind kid test (nothing explained): v2835 = 0/5 knew why canes matter, 0/5 the +5, 1/5 the bar; with these fixes 4/5 then 5/5 keep playing ([[2026-12-06 GYM ARC - WINTER LIFTS great event design]] "Blind kid check"). Sims version J: impatient 97% at 10 min, overstim 0 s overload.
- **Where:** `AdventService` (Onboarding gate, read order), `AdventClient` (caneIntro, paintTop goal, FirstLift / golden words, CaneRing under the tile), `WinterLiftsClient` (no auto-open, odds, SKIN), `BlizzardClient` (texts, OVER state, chip 330 wide).
- **Checked (Play, phone layout 844x390):** FreshPlayer new save: intro -> tutorial reps give no canes, no bar, no Blizzard words; FreshPlayer + TestExisting (tutorial done): first rep -> CANDY CANES! card (+5, 5/40 Santa Hat, 5/750 Frost Titan Skin), tap -> canes fly, tile = Santa hat + "5/40" + bar under; Blizzard LIFT NOW / OVER + next time on screen. 0 errors.
- **Not checked:** the full 28-step tutorial into the card (the tutorial can't be skipped; the done-tutorial save stood in); the gold "can trade" tile at 40 canes (code only); a real phone.
- **Don't:** give event currency during the tutorial; show a new currency without its word, its use and its goal on screen; put a second picture on a top tile (it covered the number).
- **Left:** Noah's "3 minutes before Christmas" = the tutorial is 28 steps long (a tutorial task, not this event).

## 6 Dec ~20:08-20:45 UTC (worker: winter-lifts) trainers glow white on low graphics: lights scaled down only on low graphics (saved v2857, NOT published)
- **Decision:** new client script `StarterPlayer.StarterPlayerScripts.LowGraphicsLights`. Only on low graphics (in-game 1-6, render level 13 and below), every PointLight is ×0.15, SpotLight/SurfaceLight ×0.4, and the trainers' own body lights (inside `LocalTrainers`) are off. On high graphics nothing changes, and switching back restores every original value. Lights added later (streaming, trainers) and brightness set by other scripts are tracked too. Graphics is read from `UserGameSettings.SavedQualityLevel`, falling back to `Rendering.QualityLevel`; re-checked every 2 s and on change.
- **Reason:** the owner's screenshots (graphics 6 vs max) showed the white/gold trainers as blown-out glowing blobs on 6 and normal on max. Measured in Studio Play (Starter Gym): low graphics drops the per-pixel light falloff, so the gym's PointLights hit much harder at a distance. One fill light at 0.1 = fine; at its real 0.91 = blown out. Q15+ = fine. Owner: many kids play on graphics 1, so 1 was tested too.
- **Where:** `LowGraphicsLights` (LocalScript). No light values in the place were changed.
- **Checked (same camera, owner's angle, Starter Gym):**
  - Before at graphics 6 (render Q12): `Art/Ground/refs/2026-12-07 glow fix - before graphics 6.jpg`. Trainers are white blobs.
  - Before at graphics 1: `... - before graphics 1.jpg`.
  - After at graphics 6: `... - after graphics 6.jpg`. White/gold trainers are shaded with muscle detail; no halo.
  - After at graphics 1: `... - after graphics 1.jpg`. Same; a tan trainer up close is bright but not blown.
  - After at max: `... - after max.jpg`. Same as before the fix: fill light back to 0.912, spots at 9.
- **Don't:**
  - Don't raise light brightness for an event or a mood without checking graphics 1, 6 and max. Every light change gets those three screenshots.
  - Don't put bright PointLights inside or on character models.
  - Don't remove this script to "fix" dim lighting on low graphics. Lower graphics is meant to look flatter, not blown out.

## 7 Dec: floor double lines, darker tiles, Growth Spurt strip glass, stamina areas removed (saved v2858)
- **Decision:**
  - Deleted the 20 `Seam` strip parts in `StarterGym.Shell`; the GA_GymFloorTile texture draws its own seams.
  - Gym + entrance floor colour 100,100,106 → 40,40,43.
  - The on-machine Growth Spurt strip (`ProgressClient` setStripArt, no-alter branch) is now the same see-through dark glass as the NEXT GOAL card: strip face 0.45, art layer (16,18,24) at 0.35, shade 1→0.85. The alter-art branch puts the face back to 0.
  - `Config/Stamina.Recovery = {}`: no faster-stamina areas anywhere. The old values are in a comment, and the areas stay as decor.
- **Reason:** owner 7 Dec:
  - "some floor have 2 lines. one is a part, so remove the part and also make the tiles darker";
  - "why is that thing fully dark" (the strip had become a solid navy slab after the 6 Dec readability fix);
  - "remove the system where u regain stamina faster in a certain area".
- **Checked (Play, PC frame):** single seams, charcoal tiles under the warm spotlights; the strip forced on and compared next to NEXT GOAL; no player-facing text mentions the stations any more; no errors in the console.
- **Not checked:** the strip on a real machine at phone size; floor under PhoneGrade on a real phone. The `Recovery` attributes on the decor models are left in place (unused).
- **Don't:** put seam strips back on top of a textured floor (doubled lines); make the strip an opaque slab.

## 6 Dec ~20:25-20:50 UTC (worker: winter-lifts) Starter Gym brick overlap fixed (saved v2859, NOT published)
- **What the owner saw:** `Art/Ground/refs/2026-12-07 owner bug - brick wall overlap.webp` is the Starter Gym back wall in **Edit view** (Studio). In Edit, the old closed back wall (`Shell.BackWall`, tagged XmasHide, so it leaves in Play while the event is on) sat on exactly the same planes as the Christmas wall pieces (`Xmas.Opening.*`). It was also turned 180°, so its world-mapped brick pattern ran differently: two brick patterns fought on one wall, and the old wall filled the door and windows ("brick inside a frame"). The Pro Gym's old back wall had the same problem with `Xmas.Windows`.
- **Decision:**
  1. `StarterGym.Shell.BackWall`: 1.0 → 0.9 thick (faces 0.05 inside the Xmas wall faces), rotation 180° → 0°, x −45.45..44.5. `ProGym.Shell.BackWall`: 0.9 thick, x 44.5..114.
  2. **Play-visible fix:** `Xmas.Opening.StarterWinRWallB` (brick) and `Xmas.Windows.ProWinWallA` (black concrete) overlapped 1.5 studs at x 44..45.5 with the same front and back faces. Split at x = 44.5, the brick/concrete pier line: brick 21..44.5, concrete 44.5..52.2.
  3. `Xmas.Opening.StarterWinLWallA` trimmed to start at x −44. It shared its outside face with `WestWall`'s end and stuck 0.5 out past the building.
  4. `Xmas.Windows.ProWinWallB` trimmed to end at x 113. It shared both faces with `ProGym.ShellEast.BackWall`.
- **Checked:**
  - A coplanar-face audit along the whole back wall line (x −60..160) is clean. What's left is end faces meeting back to back at x = 44.5, which can't fight.
  - Play screenshots, Pro corner from the Winter Yard at graphics 6 and inside the Starter Gym at max: one clean pattern, clean brick/concrete seam.
  - Screenshots: `Art/Ground/refs/2026-12-07 brick fix - before/after edit view.jpg`, `... before pro corner play.jpg`, `... after pro corner graphics 6.jpg`, `... after inside max.jpg`.
  - In Edit the closed back wall still shows through the door and windows. That's by design: it's the "event off" wall and is gone in Play.
- **Don't:**
  - Don't put a wall that swaps in or out (XmasHide / event walls) on the same planes as its replacement. Keep it at least 0.05 inside.
  - Don't turn world-mapped Brick walls 180°. Their pattern then won't match their neighbours.
  - Two wall pieces that meet end-to-end split at one x. They never overlap.

## 7 Dec: PUBLISHED v2859 (main founder session)
- **Decision:** published all saved worker builds together as v2859 (Output: "Place published ... Published new changes in GYM ARC").
- **Reason:** owner: "publish when all the things that workers did are done and tested". Every worker was done (the brick overlap fixed in v2859); the material pass hadn't started, so it isn't included.
- **Checked:** Play: spawn HUD, ghosted trainers, deadlift HUD (Growth Spurt strip under the top bar, plate panel, STOP, boosts, REP), 0 errors in the console; Test attributes cleared.
- **Not checked:** a real phone, 2-player servers, live TOO HEAVY re-check.

## 7 Dec (worker great-christmas-event) WINTER LIFTS phase 2: Blizzard Climb + Star Present + Blizzard Crown (saved v2866, NOT published)
**Decision:**
- Kept the old prices (40 / 200 / 750).
- Added THE BLIZZARD CLIMB above them, in its own Climb tab:
  - Step 1: Blizzard Boss title, 400;
  - Step 2: Blizzard Aura (frost, Legendary, +8% EXP), 1,500;
  - Step 3: BLIZZARD CROWN hat, 3,000 (Blender, from the Gemini sheets).
  - The full ladder is now 5,890 canes.
- Added a repeatable sink, STAR PRESENT (100 canes):
  - it shows its odds: 40% 3,000 coins, 25% 2x Pre-Workout, 18% Beast Formula, 10% +1 DNA, 5% Titan Serum, 2% Elite Pre-Workout + 10,000 coins;
  - "Same chances for everyone".
- Tabs are now Rewards / Climb / Present / Calendar.
- The cane counter and days-left label moved into the title bar.

**Reason:** owner: "someone just bought so many christmas currency for 400 robux only so we need to add more to the game or make the current stuffs more expensive". The 399 R$ pack (1,600 canes) used to finish the whole 990 ladder.

**Sim** (`Calc/winter_lifts_economy.py`). Median day from 7 Dec on which each step is owned (cumulative); the event ends 7 Jan.

| case | Frost Titan | Boss | Aura | Crown |
|---|---|---|---|---|
| free casual (20 min, 4 d/wk) | 9 | 13 | 28 | never |
| free regular (45 min, 6 d/wk) | 4 | 5 | 10 | **20** |
| free grinder | 2 | 2 | 4 | 8 |
| Holiday Pass regular | 2 | 3 | 6 | 12 |
| 399 pack + regular | 1 | 1 | 5 | 15 |

- A free regular finishes the main chase by about 27 Dec.
- The 399 pack no longer finishes the ladder.
- A pack only speeds the free path up by a few days. It never skips it.

**Packs:** every pack must stay below 5,890. A bigger pack needs a Creator Hub product (the owner's call).

**Where:**
- Config.Advent: Climb + Present.
- Config.Titles: BlizzardBoss.
- Config.Auras: BlizzardAura (unlock type "xmas").
- Config.Seasonal: BlizzardCrown row.
- AuraService: earnedNow "xmas" + Equip.
- AdventService: buy kinds title / aura / hat, headOnly, openPresent.
- AdventClient: Climb and Present pages.
- ReplicatedStorage.XmasItems.BlizzardCrown.
- Art: `Art/BlizzardCrown/` (sheets, build_spec.json, build script, gates, ingame/).

**Checked** (Play, phone 844x390, FreshPlayer + TestExisting + TestCanes):
- Title: buy + equip.
- Aura: buy, LEGENDARY showcase, aura on.
- Present: −100 each, prizes paid, odds shown.
- Crown: buy, worn on the forehead facing front, own hats hidden.

**Don't:**
- Don't use WeldConstraints in Accessory templates outside workspace. They don't hold when cloned; use Weld with C0.
- Don't use an Open Cloud decal id as an image. LoadAsset the decal to get the Texture id.
- The glb front is the handle's local +Z, so the HatAttachment is rotated 180° about Y.
- Never raise the old three prices.
- **Open:** the first-open climb images load late; add them to the LoadingScreen preload.

## 7 Dec (worker great-christmas-event) phase 2 rest: Climb picture preload, WINTER GOAL card, snowflake icon, Saturday waves plan (saved v2870, NOT published)
**Decision:**
- **Preload.** AdventClient fetches every picture the CHRISTMAS window shows at join: shop and climb items, presents, Star Present prize icons, the snowflake.
  - Downloading alone wasn't enough. The first open of the Climb tab still showed empty steps for a moment, though `IsLoaded` was true.
  - So each picture is also kept drawn at 1 px with ImageTransparency 0.98 (ScreenGui `XmasArtWarm`, DisplayOrder -10).
  - Now the pictures are there 0.15 s after the first open.
- **WINTER GOAL card** (the HUD goal chip): the kit's right-column tracker card.
  - It shows the next reward's name, a gold bar and "n / price Candy Canes".
  - Its own touch: the reward's picture breaks out of the card's top-right corner.
  - When a trade is possible it says "READY! Tap to trade" in gold.
  - Tapping it opens the window on that reward's tab (Rewards or Climb).
  - It shows only after the tutorial and once the player has canes.
  - Priority: 85 when READY (above Daily 50 and NextGoal 60), 45 otherwise. Below NextGoal it rarely shows, because the XMAS tile already shows n/price on every rep; the card's job is the "you can trade now" moment.
  - Added `XmasGoal` to `RightColumn.Allowed`, the owner's allow-list for that column.
- **Snowflake icon.** Built from `Art/HudIcons/hud_icons.py` `snowflake()`: the kit's own HUD icon rig and the post.py navy outline, the same style as gift and coin.
  - Image rbxassetid://74745709929233 (uploaded as decal 138503063411540).
  - It replaced the candy-cane stand-in in BlizzardClient (top chip), WinterLiftsClient (explainer) and ActiveBoostsClient (Blizzard boost pill).
- **Saturday waves: planned, not built.** It isn't quick: it needs a home in the window, card art for each item, and a date gate. Plan below.

**Saturday waves plan:**

| Sat | Item | Price | Built from |
|---|---|---|---|
| 12 Dec | Candy Cane Aura (red/white, Epic, +5% EXP) | 800 | Config.Auras variant (unlock "xmas") + card render |
| 19 Dec | Elf Trainer skin (owner's limited grind list) | 900 | trainer skin |
| 26 Dec | Frost Giant title for beating the Christmas Day arm-wrestle NPC | free | phase 3 Christmas Day |
| 2 Jan | "Class of 2027" title | 300 | Config.Titles |

- Total with the ladder: 7,890.
- **Sim** (`Calc/winter_lifts_economy.py`, canes earned by 7 Jan, median / slow 25%):

  | Player | Median | Slow 25% |
  |---|---|---|
  | Free casual | 3,111 | 2,567 |
  | Free regular | 8,890 | 7,203 |
  | Free grinder | 25,190 | 20,089 |
  | Holiday Pass regular | 15,187 | 12,389 |

  A median free regular can own everything; a slow one is about 700 short. The Star Present takes the surplus.
- **Home:** one "SATURDAY" tab with this week's drop as a single big showcase, plus the next Saturday's date as a plain date. No FOMO words.

**Where:**
- AdventClient: preload + warm, goal card (paintGoal), tap.
- RightColumn.Allowed.
- BlizzardClient, WinterLiftsClient, ActiveBoostsClient: SNOW_ICON.
- Art/HudIcons: hud_icons.py snowflake(), out_snow/.

**Checked** (Play, FreshPlayer + TestExisting, phone 844x390, TestCanes 1200, FastEvents):
- The card shows READY (Santa Hat) under the top tiles.
- Tapping it opens the Rewards tab.
- The Climb tab has its pictures 0.15 s after the first open.
- The snowflake shows on the BLIZZARD chip and the boost pill.
- Parse-checked all 5 edited scripts.

**Mistake:** one Play (~21:33 UTC) started before FreshPlayer was set. It was stopped within seconds with no actions taken. Rule kept: set the Test* attributes BEFORE start_stop_play, in the same step.

**Don't:**
- Don't trust `IsLoaded` for "shows at once". A picture on a never-drawn page still blinks; keep it drawn somewhere.
- Don't add a right-column card without adding it to `RightColumn.Allowed`: it is silently dropped.

## 7 Dec (UTC 6 Dec ~20:00-21:45) (worker: real-materials) Every gym surface on its real material (saved v2871, NOT published)
- **Owner:** "we can put our custom textures on things like these rn that isnt suppose to be metal. for metal, it should be reflective, glossy ... study about them in real life and try to match the materials in game exactly" (example: the Starter front door frame reading as a flat black slab).
- **Study:** [[2026-12-07 GYM ARC - Real materials study (every gym)]] (inventory of 11 gyms, real material per group, target per variant).
- **Decision:** 6,836 parts in the gyms (Starter, Entrance, Machines, Pro, Powerlifting + Strongman yard, Court, Beach, GoldenEra, GemMine, VIP, Members, PumpShop, gym front, roofs) get a MaterialVariant by rule (`ServerStorage.Tools.MaterialsApply7Dec`, vault `Art/Materials/MaterialsApply.luau`):
  - **GA_PaintedSteel** (Metal, 3,878 parts: door/window frames, jambs, machine and rack frames, cornice, stack blocks, cart): enamel = metalness 0 + GA_Lacquer's flat gloss roughness, no normal, no colour map (part colour kept).
  - **GA_BrushedMetal** (Metal, 2,288: bright metal: silver/gold inlays, sills, posts, rails, caps, solar frames): metalness 1, streaky roughness along the grain, 1 stud a tile, no normal.
  - **GA_CastConcrete** (Concrete, 199: ceilings, walls, slabs, sills, coping, pilasters; paving/walks/court excluded): pour blotches + sharp bug holes, matte, 16 studs.
  - **GA_Vinyl** (Leather, 265: every pad, roller, piping): fine pebbled grain, satin (roughness ~0.4), 2 studs.
  - **GA_EggshellPlaster** (Plaster, 6: GoldenEra walls): faint roller stipple, eggshell. **GA_Canvas** (Fabric, 81: sails, canvas, awnings, banners, canopy): plain weave + creases.
  - Reused: **GA_RubberCrumb** for 81 mats outside the Starter gym, incl. the Powerlifting indoor floor and the Beach workout ground (Asphalt -> Rubber: real gyms and outdoor gyms lay rubber); **GA_PlatformOak** for 38 GoldenEra floor boards / treads / landing.
  - The 5 Dec MaterialPass parts (Metal turned SmoothPlastic + Reflectance, attribute MP_Mat = "Metal") go back to Metal with the PBR variants and Reflectance 0: Reflectance showed black-white-black stripes (owner 6 Dec rule: PBR gloss, never Reflectance). Floors (Floor/Deck/Platform/Ground/Tread/Walk names) stay as they were (SkateClient sounds).
- **Reason:** owner rule "glossy makes the game feel more premium" for metal, and our own maps (skill roblox-custom-textures) for non-metal; colours kept (old colour / map mean), so each gym keeps its look.
- **Where:** MaterialService (6 new GA_ variants), parts carry MP7_OldMaterial / MP7_OldColor / MP7_OldVariant / MP7_OldRefl / MP7_Set. Undo: `require(ServerStorage.Tools.MaterialsApply7Dec:Clone()).undo()`. Maps + ids: `GYM ARC/Art/Materials/` (material_textures.py, ids.json).
- **Checked (Edit, phone crop 844x390):** `Art/Materials/shots/before_after_sheet.jpg` + single shots: door frame (sky sheen on the jamb edge at the owner's angle; face-on it still reads near-black, as real gloss black does), bench pad, VIP posts, Powerlifting floor, Beach ground, Pro free weights, GoldenEra stairs, Members brass post. Console: no errors from these variants after the fixes.
- **Fixed on the way:** 5 maps went HTTP 502 in Studio (same-file re-upload returns the same id; changed a pixel for new ids); my own painted-steel normal read as hammered metal with white scuff ticks (dropped); vinyl v1 grain read as tar paper (v2 finer); brushed-metal normal read hairy on the wide brass posts (dropped, 1 stud a tile).
- **Not checked:** Play mode on a real phone, low graphics levels; every gym from every angle (spot shots only). Untouched on purpose: brick, Starter floor/mats/front paving (ground worker), plates, bars, GymArc_Chrome / GA_* equipment chrome, Xmas decor, cars, neon, glass, GemMine crystal variants.
- **Follow-up seen:** the two VIP door pull handles (`Town.VipGym.Handle`, GymArc_Chrome on big blocks) show the baked chrome bands as loud black-white stripes; brass (Members gold) reads a bit saturated mustard face-on.
- **Don't:** put Reflectance back on these parts, add a normal map to painted metal, or run the apply on floors or plates.

## 7 Dec: PUBLISHED v2871 (WINTER LIFTS phase 2)
- **Decision:** published phase 2 (v2866 + v2870) right away, without waiting for the Saturday waves.
- **Reason:** live players hold canes with nothing left to buy; the owner saw one buy 1,600 canes for 399 R$, which used to finish the whole 990 shop.
- **Checked:** quick Play: spawn, town and starter gym look normal (with the real-materials pass's vinyl / plaster applied so far), 0 errors. The worker tested the Climb / Present / Crown at phone size.
- **Not checked:** the real-materials pass in every gym (applied to 6,836 parts, undo `ServerStorage.Tools.MaterialsApply7Dec`), a real phone, 2 players.

## 7 Dec: live checks on v2871 (Roblox Player, owner's alt "rong", 4-player server)
- **TOO HEAVY works live:** Barbell Row loaded to 275 lb (max 155), a real tap on REP shows the "TOO HEAVY!" toast plus the floating word; the bar stays down and no stamina is used (100/100). This closes the old-server doubt.
  - Problem: the toast says "You can lift up to 155 lb here: take plates off (your max 135)". Two different maxes in one line confuse kids.
  - No struggle motion was visible in stills (would need a video).
- **Bug: camera goes through the ceiling** when you zoom fully out in the starter gym: the sky shows, with the inside of a diamond-plate roof beam.
- **Coach Dex's portrait** was a plain blue square for ~20 s on the first join, then loaded. Same as the roll-card art: preload it.
- **Growth Spurt strip on a machine:** at the top under the top bar, glass, readable, covers nothing.
- **Not done:**
  - Other players' plates: the 3 other players were in other areas.
  - Real phone: a PC window keeps the "pc" HUD layout (PreferredInput), so resizing the window does not test the phone layout. Studio's device emulator (which the workers used) is the closest; a real phone needs the owner.
  - RECORD LIFT live (no button on that machine for this account at the time).

## 7 Dec ~11:30 UTC (scheduled founder shift): Error report after v2871, no Studio
- **Decision:** no hotfix. Studio was left to the studio-queue session.
- **Reason:**
  - The Error report (Creator Hub, last 1 day, place 80031260599632) shows only 1 issue new since v2808: a client warning "Script has run for over 15.032 seconds and may timeout", seen once (7 Dec 2:02 AM dashboard time, first seen on V2808). One hit, no script name: nothing to fix yet.
  - v2859 / v2871 are not in the version lists yet. Roblox shows a banner: "We're experiencing analytics reporting delays." So the v2871 errors can't be read yet.
  - Top rows are the usual ones (asset fetch fails, PBR load fails, WaitForChild warnings, animation loads). UIBus:86/88 still show 5-6 hits from old servers (fixed in v2718).
  - Studio: the "GYM ARC Studio queue" session was in Play and still adding messages at 11:35 UTC. Its lock was 13 h old and its `lastActivityAt` looked stale, but its transcript grew while I watched. So I did not touch Studio.
- **Where:** Creator Hub > GYM ARC > Error report (filter New errors since V2808).
- **Checked:** read the table with New errors since = V2808 (1 row).
- **Don't:** judge another session as dead from `lastActivityAt` or the lock age alone. Read its transcript twice, a minute apart. Never stop its Play.

## 7 Dec (worker: studio-queue): the 3 live fixes from v2871 (saved v2872, not published)
- **TOO HEAVY toast: one number.**
  - **Decision:** the toast now says "Take plates off: max 155 lb". The number is the heaviest weight you may try on that machine (`Machines.OverTier`).
  - **Reason:** the old line, "You can lift up to 155 lb here: take plates off (your max 135)", showed two maxes. 135 is your working max (`UsableTier`). 155 is the most you may try (over-max margin). Only 155 tells the kid what to do.
  - **Where:** `StarterPlayerScripts.MachineClient` (TOO HEAVY block, ~line 3500). Only the words changed; the logic is the same.
  - **Checked:** compiles; the toast wasn't triggered in Play.
  - **Don't:** put two different maxes in one line again.
- **Camera through the ceiling: new `StarterPlayerScripts.RoofCameraClient`.**
  - **Decision:**
    - It runs each frame right after the camera moves, in the normal (Custom) camera only.
    - If the line from the focus to the camera crosses the underside of an opaque roof (normal pointing down, at least 8x8 studs), the camera slides back along that line until it is 2.6 studs under the roof.
    - Zoom is untouched. Scripted cameras (machines, cutscenes, posing, runway) are left alone.
  - **Reason:**
    - Roblox's camera (Popper) treats a thin part it can see the far side of as a SOFT limit, which it lets the camera pass at some angles.
    - The Starter Gym ceiling is 1 stud thick (y 16-17). The diamond-plate ducts and vents under it are CanCollide off.
  - **Checked (Play):**
    - At spawn, looking steeply down, the camera without the fix sat at y 16.07, inside the ceiling slab. With the fix it sat at y 13.4, under the ducts, with a clean view.
    - A ray test caught the Starter Gym ceiling and the entrance ceiling. The Pro Gym (1-stud ceiling) and the Powerlifting Gym (0.2 ceiling + 1 roof) have solid opaque ceilings that the script covers.
  - **Don't:**
    - Fix this by capping max zoom: it costs the wide view in big rooms.
    - Make the ducts collide: that changes physics.
- **Dex portrait and roll-card art preload.**
  - **Decision:** the loading screen's FIRST image request (the HUD icons, `ReplicatedFirst.LoadingScreen`) now also carries:
    - the Coach Dex photo (rbxassetid://132759597126957);
    - every Starter agency trainer picture (`Trainers.Portraits[id].icon` and `.art`).
  - **Reason:** CoachDialog and TrainerClient already preloaded these with ImageLabels, but in their own requests that queue behind the world's meshes. That queue is why the portrait was blue for ~20 s on a first join.
  - **Checked:** compiles. In Play, both report Success at 1.9 s. Studio caches images, though, so a real cold first join still needs a live check.
  - **Don't:** add big image sets to this first request. It must stay small so the HUD icons stay fast.

## 7 Dec: PUBLISHED v2872 (3 live fixes from the v2871 live check)
- TOO HEAVY toast shows one max; RoofCameraClient keeps the camera under gym ceilings; Dex portrait + roll-card art preloaded. Still to check live: the new toast on a real overload and Dex on a cold first join.

## 7 Dec: Benchmarks: payer conversion + playtime pushes
- **Decision:** two study-first workers: payer-conversion (0.24% → toward 1.71%) and playtime (9 min → 20+). They coordinate through this note; the founder publishes.
- **Reason:** owner numbers from Creator Hub ([[2026-12-07 GYM ARC - Benchmarks vs top games (owner numbers)]]).

### 7 Dec ~22:07-22:40 UTC (worker plates-vip) "i think the plate menu can be extended and stop button can be moved to the side" (owner drawing): taller plate column, STOP beside it (saved v2874, NOT published)
- **Before:** on PC the plate column (`Shared/UI/PlateRack` `place()`) ended 12 px above STOP, and STOP sat under it, above BOOSTS. On phone the column already ran down to the BOOSTS row, with STOP beside it (`hud.leftInset`).
- **Change (PlateRack only):** PC uses the phone rule. The column runs from under the GROWTH SPURT strip to 10 px above the BOOSTS row (the row's resting top / `BoostRowHeight`), and `leftInset` = column width + 8 on PC too. MachineHud then puts STOP (same kit red `Kit.Button("Red","Stop")`, same size) right of the column, bottom on the boost reserve, i.e. beside REMOVE / the column's lower part. PC column: 221 → 310 units tall (354 → 497 px at 1354x801), about one more plate in view.
- **Fix found while testing:** the first open after joining kept the short column until the next refresh, because the boost row and spurt strip settle a moment later. While open, the column now re-checks its spot every 0.25 s (one loop, `PlateRack._fitLoop`). It reads only still things and changes nothing unless a number changed (`lastKey`).
- **Phone (844x390, `TestPhoneSize` + `TestInput` Touch):** unchanged. It already had the tall column, with STOP to its side. STOP stays above the touch thumbstick's top (MachineHud `placed.stopBottom`), so it sits beside the column's upper-middle rather than its bottom: a thumb on the stick never hits STOP, and STOP is still one easy tap.
- **Checked (Play, Starter Gym squat rack):** PC before/after + phone before/after screenshots (`GYM ARC/Screenshots/2026-12-07 plate menu taller/`). Camera orbited 72 positions (PC) and 24 (phone): column + STOP positions identical every sample (they never move with the camera). Nothing overlaps STOP on PC (scan of every visible GUI): column ends above the BOOSTS row, STOP is left of the stamina bar, the GROWTH SPURT strip is above the column. Tutorial points at STOP by name (`hud:FindFirstChild("Exit", true)`), so its arrow follows. TOO HEAVY / invite toasts are top-centre cards, away from both. Output: no new errors (one old MegaLiftClient streaming wait).
- **Not checked:** a real phone with the real thumbstick; dumbbell stations (no plate rack, so STOP / EXERCISE stay in the old spot); the tutorial arrow drawn on STOP's new spot (only its lookup was read).

## 7 Dec: Thumbnails remade (owner: "i think our thumbnail rn is bad")
- **Decision:** 3 new thumbnails, ONE template (same Santa-hat hero, our real Christmas brick gym / Winter Yard, our blue-yellow plates), each with one emotion and one text: **T1 "7'0"" giant overhead press**, **T2 "1000 LB" deadlift strain**, **T3 GYM ARC logo + giant lifting the Mega Gift in the snowy square (WINTER LIFTS)**. Uploaded first in the list (live order: T3, T2, T1, then the old ones). Christmas 7'0" (xmas A, asset 118423225635809) kept as the control.
- **Reason (study: [[2026-12-07 GYM ARC - Thumbnail study]]):** at phone size our old set was 4 art styles / 3 avatars / 2 logos, faces tiny (giant head ~6% of the width), static poses, the 1000 LB one split into three equal parts, dark busy night gyms. The hits (Gym Monster, Gym Star, Power Lifters) = one big straining face, one number, a bright real gym, 2-3 shapes.
- **Where:** `GYM ARC/Art/Thumbnails/2026-12-07 Remake/` (`T1_giant_7ft_v2.png`, `T2_1000lb_v1.png`, `T3_winter_gift_v2.png`, raws, `compose.py`, `before_after_phone.png`, `new_vs_genre_phone.png`). Art: Gemini (chat "Roblox Gym Thumbnail") with our in-game screenshots as the world reference; T3 reframed by ChatGPT (Gemini kept returning the same image). Number stickers + logo added in code (`compose.py`, Arial Black, white / navy / yellow). Uploaded with `publish.roblox.com/v1/games/10769199336/thumbnail/image` from a create.roblox.com tab; all approved (T2 still rendering at upload time).
- **Checked:** phone-size sheet (170 px) next to Gym Monster / Gym Star / Power Lifters / front page: faces, numbers and the gift read; no text in the bottom 15%.
- **NOT done (blocked):** deleting the 4 weak old ones (xmas 1000 LB 135458142104455, old 1000 LB 108853802633417, red/blue elements 79512810458984, 1,735 LB 86661585174982) was refused by the session's permission check. They stay active until someone removes them in Creator Hub > Thumbnails. Side effect: Roblox keeps max 10 media; after the upload the Beach Gym and Skate Park screenshots are no longer in the list.
- **Icon:** checked, kept (owner-approved after many rounds; an icon can't be A/B tested). Note: its hero (black hair + goggles) differs from the thumbnails' brown-hair hero.
- **Watch:** qPTR per thumbnail after 7 days (old set 2.0-2.1%). Keep anything ≥ the control.
- **Don't:** go back to dark multi-colour night scenes or two-character layouts; keep one template.

## 7 Dec (later): Thumbnails redone as variants of the 7'0" winner; T1/T2/T3 pulled (owner correction)
- **Decision:** the in-game-scene T1/T2/T3 are out. Two new thumbnails made in the bright 7'0" template (blue sky, clouds, tiny shocked kid vs giant, one big number): **V1 "1000 LB" deadlift** and **V2 "7'0"" giant + gift**. The 4 weak old ones were deleted (owner: "Yes, remove them").
  - **Experience Detail Page now:** V2, V1, xmas 7'0", Pro Gym and Starter Gym screenshots.
  - **Home page (the one that drives clicks) test started:** Active = V2 (98598572000531), xmas 7'0" (127105545445133), V1 (96695396504231), old 7'0" control (105681526851719). Old 1000 LB logo (87123392642913) turned off.
- **Reason:** owner: "i think this is the best looking thumbnail rn and it looks similar to other popular games too. these new 2 thumbnails look like no one would click on it." Data agrees: Nov 29-Dec 6 Home, old 7'0" 2.71% qPTR (wins 18+ and <18) vs old 1000 LB 2.11%.
- **Discovery:** Home page and Experience Detail Page are SEPARATE sets. My first upload only changed the detail page; the Home test was never touched. Home upload: `POST apis.roblox.com/thumbnail-personalization-api/v1/universe/{id}/thumbnails/uploads` (field "files"), then GET `.../uploads/status?operationIds=...` (the poll is what adds them to the pool), then tick Active + Save Changes + Start.
- **Where:** `Art/Thumbnails/2026-12-07 Remake/v2_winner_template/` (raws, V1/V2 png+jpg, phone_check.png).
- **Watch:** Home qPTR per thumbnail after 7 days. Keep anything ≥ 2.71%.
- **Don't:** use our own map/gym as a thumbnail background; make new thumbnails as variants of the current winner.

## 7 Dec: Icon remade in the bright-sky ad style (owner: "they look actually so great. and also for icon?")
- **Decision:** new live icon `Art/Icon_2026-12-07_sky/GYMARC_icon_FINAL_A_xmas_red.png` (asset 576297718420202, moderation passed and live the same minute). It shows ONE hero, waist-up: the same brown-hair, Santa-hat, white-tank giant as the ads and thumbnails, curling a big candy-cane dumbbell in the foreground, on a bright blue sky with light rays and snow. The logo is the red Christmas version (v17) at 55% of the width, top-left.
- **Reason:** the owner loved the 10 ad creatives. Now the icon, the thumbnails and the ads show the same hero (the old icon's black-hair goggles hero didn't match). The icon rules still apply (one hero, about 80% of the frame, mid-action, big foreground prop, big logo).
- **Checked:** at 200 / 90 / 50 px next to the old icon. The blue v10 logo disappeared into the blue sky (the 27 Nov lesson again), so I tried red v17, gold v11 and snow v16: red reads best and matches the candy cane. Sheets: `icon_size_check.png`, `icon_logo_colour_check.png`. Options B (overhead press) and C (+ tiny kid) are kept in the folder.
- **Rollback:** `Art/Icon_2026-12-07_sky/previous_live_icon_2026-12-07.png` (the navy goggles icon).
- **After Christmas:** the same art with the blue logo needs a darker sky behind the logo, or use the gold v11 logo.
- **Face fix (owner: "face looks weird"), same day:** the mouth stretched across the whole lower face, off-centre, with tiny far-apart eyes. ChatGPT edit "keep EVERYTHING, change ONLY the face" (like the ad giants: symmetric, bigger glossy eyes, grin about 1/3 of the face width). Live: `GYMARC_icon_FINAL_A2_face_fix.png`. **Lesson:** zoom into the face at 100% before uploading any character art; a weird face hides at thumbnail size but the owner sees it at once.
- **Kid sim, A vs C vs 4 rival gym icons (owner asked):** 4 blind shuffled runs, 160 simulated kids. GYM ARC won every run: 31% of first clicks, Gym Star 26%, Power Lifters 17%, Gym League 17%, Silver's Gym 9%. A and C scored the same (25/80 each), so **A stays**. The gap the kids named: no progression number (Gym Star's green "+500"). Next test: A + a green "+500" and a ~15% smaller logo. Note: [[2026-12-07 Icon kid sim - GYM ARC vs 4 gym games]].
- **Kid sim round 2 (owner: "no bias or kid keeping memory"):** 24 separate no-memory agents, one kid each, own shuffled row, never told which game is ours. GYM ARC 14/24 first picks (58%), Gym Star 4, Power Lifters 3, Gym League 3, Silver's Gym 0. Same order as round 1. **Method rule:** run kid sims as one independent agent per kid (never one model writing every kid, never a chat with account memory).
- **Kid sim round 3, all audiences (owner: "we need all type of audience like real gym kids too") -> icon V3 LIVE:** 3 variants that keep the bright look but add real-lifting credibility (V1 real barbell + 500 LB plate, V2 A2 + green "+500", V3 real barbell + "+500"), each shown to the same 20 personas (4 each: young/casual, sim grinders, real-gym lifters, anime/dark, girls/social). 80 separate no-memory agents; nobody saw more than one variant. First picks of 20: A2 11, V1 11, V2 14, **V3 15** (top-2 17). Real-gym kids picked us 1/4 on A2 and 3/4 on V3; young and girls stayed 4/4; grinders went from 2/4 to 4/4. Anime/dark stays our weak spot (0-1/4, they want Gym League's dark anime art). Live: `Art/Icon_2026-12-07_sky/GYMARC_icon_V3_reallift_plus500.png`; rollback = `GYMARC_icon_FINAL_A2_face_fix.png`. **Don't:** go back to candy-cane dumbbells; a real loaded barbell + a number reads as both "fun" and "legit".

## 7 Dec: Arm wrestling: Benny's call-out card redesigned, stool prompts gone, no prompts during a match (worker armwrestle-ui, saved v2878)
- **Decision:**
  1. **Benny's challenge card is now THE CALL-OUT** (owner: "this ui look outdated"). His lit portrait tile (`Config/UI.BossPortraits`, the objective card's art) stands proud of the plate's top edge with a red CHALLENGE tag across its foot; the plate is the kit's `panel` glass (rim, hex, 0.2 see-through); BENNY small in red, "Big now? Prove it!" big, ONE glossy gold `Kit.Button` ARM WRESTLE (was `Theme.SetChrome`, which flattened it). Name / portrait / line set per boss (`setChallenger`, `bully.challengeLine` optional). Only `bennyComesToYou` uses this card; no shared builder to upgrade.
  2. **The boss tables' stool prompts are destroyed** on the client copy (they had been turned into extra "Benny / Arm Wrestle" prompts in Nov). His one `StoryPrompt` is the only way in; it is already off during a match.
  3. **No world prompts while the ArmWrestle screen is on** (picker, match, result): `ProximityPromptService.Enabled` saved and restored on the screen's `Enabled`, the same pattern as TrainerClient / TankTopClient.
- **Reason:** owner screenshots: the grey slab + chrome button looked like an old placeholder; two stool prompts at the table; "Benny / E / Arm Wrestle" next to TAP! (that was a stool prompt: the StoryPrompt was already off).
- **Where:** `StarterPlayerScripts.StoryClient` (card block after `GuidePathMod`, `setChallenger(bully)` before `challengeGui.Enabled = true`, the table loop in `spawnBully`); `StarterPlayerScripts.SocialClient` (after the ArmWrestle ScreenGui).
- **Checked (Play, FreshPlayer + TestExisting + TestSpurts 1):** all 9 `MyStoryTables` copies have 0 prompts (seats still disabled); Benny match: prompt service off, nothing beside TAP!, back on 1 s after the match; won -> Coral scene clean. Card at PC and at TestPhoneSize 844x390 next to the Trainers screen + Coach Dex box (same glass family). A red glow ring round the portrait read as a hard box: removed. 0 new script errors. Test attributes cleared. Saved v2878 (not published).
  ![[Research/armwrestle_callout_2026-12-07/0_before_owner_prompt_in_match.png]] ![[Research/armwrestle_callout_2026-12-07/1_after_match_no_prompts.jpg]] ![[Research/armwrestle_callout_2026-12-07/3_after_callout_pc.jpg]] ![[Research/armwrestle_callout_2026-12-07/4_after_callout_phone_844x390.jpg]] ![[Research/armwrestle_callout_2026-12-07/5_ref_trainers_coachdex_phone.jpg]]
- **Not checked:** the card inside the real GROW -> "Benny comes to you" shot (shown by hand over the gym; the real shot hides the HUD around it); a real touch tap on the new button (any tap still counts); the shared starter `ArmWrestleTable`'s two "Occupy" stool prompts are left ON on purpose (they are how a player sits there; they hide once seated).
- **Don't:** give the portrait another frame or ring (the art has its own); put `Theme.SetChrome` back on this button; turn the stool prompts back into story prompts.

### 7 Dec ~22:36-22:55 UTC (worker plates-vip) "rn, u can only see the next 1 locked plate, make it so that u can see next 5 locked plates" (saved v2879, NOT published)
- **Change (`Shared/UI/PlateRack` only):** on a bar machine the plate column lists the plates you own, then the next **5** forged plates you don't own (`LOCKED_SHOWN = 5`, capped at the last tier; still only once the Gem update is launched, as before). Each locked card keeps the real plate dimmed, the lock glyph and the plate's own weight pill (PlateArt's, untouched: the progress-bars worker owns that pill's look). It gets a **kit `Kit.Tag`** at its top saying what it needs, with the PLATE SHOP's own rule: `PlateTiers.NeedExp(k)` as "1.9B EXP" (orange) until your total EXP reaches it, then the price as "400K COINS" (gold), or "FREE". Tapping a locked plate toasts "Needs 1.9B EXP · buy it at the PLATE SHOP (Coach Dex's desk)". Locked cards never load: `fromWeight` / LOAD BEST skip tiers above what you own, as before.
- **Tested (Play, squat rack, save with 3 plate tiers owned):** column = 5, 10, 25, 45, 100, 120, 140 + LOCKED 160 (1.9B EXP), 180 (5.3B), 200 (14.5B), 220 (40B), 240 (110B). Tags 88-99 px wide on the 104 px card. PC 1354x801, plus phone `TestPhoneSize` 896x414 and 844x390 (`TestInput` Touch): the column's v2874 height and scroll work, and it scrolls to the last plate. REMOVE ends above BOOSTS, STOP beside it, no overlaps. Locked-tap toast checked on PC. Output: no errors. Screenshots: `GYM ARC/Screenshots/2026-12-07 next 5 locked plates/`.
- **Not checked:** the "COINS" state (needs a save whose EXP is past the next gate) and the "FREE" state (Bronze is never locked on a launched save with 0 tiers?); a real phone.

## 7 Dec: Payer conversion (worker payer-conversion, saved v2883, NOT published)
Owner data 7 Dec: payer conversion 0.24% vs top-10% 1.71%. Study: [[2026-12-07 GYM ARC - Payer conversion study]].
- **Decision:** (1) Starter Pack (29 R$) on sale until bought: no 30-min window (`WindowHours = 1e6`), "One time only", its side card from Growth Spurt 2 + 8 min played (`CardFromSpurt = 2, CardFromMinutes = 8`), once a session, still behind the calm gates. (2) First-purchase bonus: the first Robux buy of anything gives +2 free trainer rolls (paid-random restricted players: +2 GAINS boosts) + SUPPORTER title (`Config.Monetization.FirstBuyBonus`, `data.firstBuy`; old payers marked on join, no bonus). Shown on a gold FIRST BUY BONUS seal on the Store hero card and on the Starter card. (3) Logging: `FirstPurchase` event (product, Robux, spurt, minutes), `Offer_Shown/Tapped_CoinShort`, `Offer_Shown/Tapped_FirstBuySeal`.
- **Reason:** the only cheap first buy was practically invisible (30-min window ended before most kids reached GS3); every price a kid saw was 249-299; nothing made the first buy special; we could not see what converts. Sim (calibrated to 4 Dec sales): payer conversion 0.30-0.39% from mechanics alone, 0.44-0.48% if it converts more kids as Roblox's starter-pack guidance suggests. Kid-safe: nothing in the tutorial, no timer words, free path unchanged, rolls bonus is free (odds already shown in the roll screen).
- **Where:** Config.Monetization, Config.Titles, Server.Analytics (OFFERS + FirstPurchase), Server.MonetizationService (firstPurchase, markOldPayer), Shared.UI.CoinOffer, Shared.UI.Notify (Reward seconds arg), StarterPackClient, OfferClient (bonus toast after the thank-you, waits for moments), StoreClient (seal).
- **Checked:** Play at phone 844x390: Starter card at GS2 on a calm screen; test receipt -> FirstPurchase logged, firstBuy saved, SUPPORTER granted, bonus toast shown 5.5 s after the thank-you; seal hides after the first buy. Not checked in Play: the seal/CoinShort Offer_ logs after the OFFERS fix (code-checked), a second buy (no repeat bonus by code), the restricted-player and pass-purchase paths.
- **Don't:** add a countdown or "last chance" words to the Starter Pack; show it before GS2; give the bonus twice. Revert switch if 5-min stay or D1 drops: `CardFromSpurt = 3`.
- **For the playtime worker:** the Starter card now can come at GS2 + 8 min; the 10-min playtime gift may land near it (calm gates queue them, but check). Pre-existing: the friend-join "X IS LIFTING" card can overlay the open Store.
- **For the founder:** Creator Hub > Monetization: switch on the Roblox Shop button / Roblox-funded first-purchase discounts if the account has them (a setting, not code). Read after 3 days: payer conversion (target 0.27-0.35%+), FirstPurchase rows (which product, which spurt), StarterSticky and FirstBuySeal tap rate (>=3% good, <1% move it), CoinShort tap (<1% remove), guard rails 5-min stay 39%, D1 7.1%, session 7.4 min.

## 2026-12-06 ~22:55 UTC (worker dex-words): Dex / tip / toast words = the real button labels (saved v2884, NOT published)
- **Why:** owner (7 Dec, live): Dex said "Wear it in Inventory > Auras." but the HUD button says ITEMS. (Owner then saw the ITEMS spotlight already plays after Dex's box is tapped, so no new spotlight steps: words only.)
- **Changed:** Config.Guides: Auras "Your first AURA! Tap ITEMS to wear it."; Inventory "ITEMS is open: your boosts and gear."; the old "Tip: tap SPOT..." guide retired (the SPOT prompt was removed 6 Dec). Toasts/cards: TitlesClient new aura "Tap ITEMS > AURAS to wear it."; RetentionClient "ITEMS > LOOKS > SKINS"; LiveEventClient "ITEMS > LOOKS > TITLES"; PumpShopClient "go to ITEMS" / "ITEMS > LOOKS"; HallOfFameClient "ITEMS > GEAR"; DailyClient + BoostsClient (x3) "Added to ITEMS"; StaminaService "It's in ITEMS."; Monetization (2 product lines) "into ITEMS."; ChapterTipsClient item tip "New item! Tap ITEMS to see it." (arrow word "Tap ITEMS").
- **Checked (Play):** Guides lines read back in the client; the HUD tile MainHud.Root.MenuBar.Inventory label = "Items"; 0 errors. Grepped every quoted string for Inventory / "X > Y" / Tap CAPS: the rest (Quests > Goals, RANKS, TRAINERS, GENETICS, TAP TO GROW...) match real labels.
- **Left:** the Inventory window's own title still says "Inventory" (not a direction; change if wanted).


## 7 Dec ~23:00-23:40 UTC (worker great-christmas-event): titles out, 4 inventory tabs, Christmas window phone fixes, gift tiers, OPEN ALL (saved v2890, NOT published)
Owner: "i thought we already removed titles?"; "GEAR should be inside ITEMS and the main tabs are gonna be ITEMS, AURAS, ALTERS, SKINS"; "all the logos look same ... the OPEN! frame looks placeholder"; "put a OPEN ALL button"; Christmas window too tall on a real phone, "40/40" next to the price confusing.
- **Titles removed (data kept):** no TITLES tab, no title tags, no NEW TITLE toast, no title text in offers/store/HoF/rival/live events/quests (ThreeTitles quest = "Do 120 reps"). Titles with a Roblox badge (Hall of Famer, Legend, seasons) are still recorded silently so the badges keep awarding. Code title rewards pay `Codes.TitleCoins` = 1,800 coins instead; SNOWDAY = 25 canes + 1 shake + 1,800 coins (tested: redeems once, "Already used" after).
- **Climb step 1 = FROST SCARF (400 canes, Epic, Neck item, Blender via the model-from-sheet skill, 8k tris)** in place of the Blizzard Boss title. Ladder total unchanged (4,900). Worn with any head item (neck items are exempt from the one-head-item rule).
- **Blizzard Boss buyers: the scarf free, once** (`xmas.migr.bossScarf`, toast "FROST SCARF!"), not a refund. **Reason:** they paid for step 1 and step 1 is now the scarf: they keep their climb position and get a visible item; a refund would make them buy the same step again. The old unlock stays in the data.
- **Day 7 calendar** = 100 canes + 2,000 coins (was the CHRISTMAS SPIRIT title), so the free calendar doesn't undercut the scarf.
- **AccessoryService** strips every Back/Front/Neck accessory (muscles rule, 8 Oct). Our own event wearables are exempt now (name `Xmas<id>` or attribute `GameItem`). Without this the scarf was destroyed the moment it was put on.
- **Inventory:** one row ITEMS / AURAS (lock Inventory/Auras) / ALTERS (lock `Inventory/Alters`, was `Looks/Alters`) / SKINS. GEAR is a section under the ITEMS tiles in one scroller (`GearPanel.Build(parent, {embed=true})`; belt/wraps tiles only once `Inventory/Gear` is open; seasonal WEAR / TAKE OFF / SHOW work there). Old tab names map (Gear/Titles/Boosts -> Items, Looks -> Alters); the server keeps a saved `Skins` tab.
- **Christmas window:** a `PhoneFit` UIScale on the panel = room under the top bar (16 px margin) / window height, 0.6-1 (0.76 at 844x390 and 896x414; 1 on PC). Affordable cards: green "BUY 40" + bar "READY!"; owned: WEAR / WEARING. Climb title code removed.
- **Calendar:** gifts build up: red paper 1-6, frosted ice 8-13, candy stripes 15-20, faceted crystal + gold ribbon 21-23 (the owner's favourite finish), purple day 7, gold day 14, the stack day 24; size grows per tier. A small "what's inside" badge (cane / coin / drink / trophy), hidden under OPEN!. OPEN! = the kit's green button (not tappable itself). Footer joins its parts with one dot, stops 12 px before INVITE, shrinks to fit (max 16).
- **OPEN ALL:** shows at 2+ ready, left of the "N READY!" pill (in place of DAYS LEFT). One `ClaimAll` request; the server marks every ready day, saves once (rolls back if the save fails), pays each, sends `ClaimedAll`; the client pops each tile 0.15 s apart, then one summary toast. Double tap: the button hides on the first tap + a client flag + the server's 0.4 s debounce; tested: 9 days claimed once, one "Day claimed" funnel step.
- **Checked (Play, TestExisting + FreshPlayer, TestPhoneSize 844x390 and 896x414, day 9, TestBlizzardBoss):** 4 tabs; GEAR inside ITEMS with the Frost Scarf card; Climb step 1 WEARING after the migration; XmasFrostScarf on the avatar; OPEN ALL; BUY states; SNOWDAY; 0 errors. Screenshots: `GYM ARC/Screenshots/2026-12-07 great-christmas-event/`.
- **Not checked:** a real phone; the BossScarf toast on screen (fires 8 s after join); the Kit "Green" button style draws gold in this kit (USE in ITEMS too), so BUY is told apart by its word and the READY! bar, not colour.
- **Word fix (v2903):** the toasts I had changed to "INVENTORY > ..." say "ITEMS > AURAS / ALTERS / SKINS" and "ITEMS (the GEAR row)" again: the HUD button is labelled ITEMS (dex-words, same day).
- **Don't:** bring titles back as rewards; make Saturday waves titles (26 Dec and 2 Jan waves need new items); put Neck/Back items on players without the `Xmas`/`GameItem` exemption; add a second tab row to the Inventory.

## 2026-12-07 Runway: camera on the player during the 30 s wait (v2892)
- **Decision:** after YES, while you stand on your runway spot waiting for the show (the up-to-30 s cooldown), the normal player camera stays on you. The show camera (6 Dec Decision 5: Custom camera round RunwayCamFocus) only starts at "RunwayStart". Controls stay locked as before. Nothing else changed (show, pacing, shots, rewards).
- **Reason:** owner, 7 Dec: "make it so that the camera is at the player when it hasnt start (while its in the 30 seconds cooldown)"; before, the show camera took over the moment you said YES. Owner also said "the one rn is good": the bigger rework in `2026-12-07 GYM ARC - Posing runway study.md` was NOT built.
- **Where:** `RunwayClient` setLocked (returns early with the camera on your Humanoid while `inShow` is false) and the "RunwayStart" message (calls setLocked(true) for locked models).
- **Checked:** Play (PC viewport 1354x801), 3 shows: in the cooldown the camera was Custom on me, ~16 studs away, no focus part (screenshot); at THE SHOW BEGINS the show camera took over; after each show Custom on me; reset in the cooldown -> normal camera on the new body. 0 errors. Test* attributes cleared. Saved v2892, not published.
- **Not checked:** phone emulator sizes (camera code doesn't depend on the viewport); leaving the game mid-cooldown (no camera to restore for someone who left).
- **Known, not changed:** a reset in the cooldown keeps you locked (no walking) at the spawn until the show starts and pulls you back (older behaviour).
- **Don't:** start the show camera on YES again.

## 2026-12-07 phone-pass: owner's phone bugs (HUD, mirror, Blizzard, jump sound, PLAY centre) + the root cause (saved v2897, NOT published)
- **Decision:**
  - **Root cause.** UI is never sized in pixels from `Camera.ViewportSize`. On a cutout phone that is the safe area, while a `ScreenInsets.None` gui covers the whole display. The loading screen now sizes from `gui.AbsoluteSize`, with the notch padding measured per side.
  - **Progress mirror.** Rebuilt as a `Kit.Modal`, a "glow-up":
    - DAY ONE is a faded, smaller photo card a step lower; NOW is the big card with a gold rim and a spotlight;
    - between them: YOU GREW +height, the 3D arrow, the EXP pill, the spurt tag and a kit CLOSE.
    - The kit dim covers the whole screen, the HUD and BOOSTS step aside, and prompts hide.
  - **Prompts under windows.** `Kit` setBlur turns `ProximityPromptService.Enabled` off while any kit window is open and restores it when the last one closes. This covers every Kit.Modal, the Christmas window included.
  - **Blizzard chip.**
    - On short screens it is a one-line strip sized to its words (BLIZZARD SOON · Lift: 3x canes! · 0:14).
    - A kit red X folds it into a small snowflake + clock chip for that blizzard; tapping that chip opens it again; the next blizzard shows full again.
    - Only the X and the small chip take taps.
    - A spoken story line now outranks it (StoryLine priority 4).
  - **XMAS tile.** It shows the cane + your count only, or TRADE! when you can trade (the WINTER GOAL card keeps count / price). The CaneRing bar shows for 2.5 s after a rep and never empty.
  - **Hall of Fame card.** Text shortened ("Tap to enter: +N cards", "Tap: enter now or go for more ★") and the label shrinks to fit.
  - **BOOSTS tray.**
    - It never leaves its bottom-left corner: one line on short screens, two on PC, the rest in "+N".
    - The tab spans the tray, and the tray is at least 72 wide.
    - Pass tiles say EXP / COIN / VIP instead of PASS.
  - **Hotbar.** On a phone it slides left and then shrinks (never under 34 px a slot) to stay left of the jump and SKATE buttons.
  - **SPRINT bar.** On a phone it sits ABOVE jump/SKATE.
  - **GO TRAIN.** It clears the measured hotbar top (CoachDialog.BottomClear).
  - **Jump sound.** Roblox's TouchGui (the jump button, the thumbstick) gets no click and no press tween.
- **Reason:** owner's phone test (2000x920): "glad i tested on phone ... theres lots of bugs"; "i cant close the blizzard soon pop up"; "remove jumping button sfx"; "BOOSTS frame look weird when i only have 2 boosts"; "the play button on loading screen is not in the middle"; "try to look for the reason why those buttons are not middle".
- **Where:**
  - StarterPlayerScripts: MirrorClient (rewritten), BlizzardClient (rewritten), ActiveBoostsClient, AdventClient (top tile), ProgressClient (HoF label), HotbarClient, TalentClient (phoneSpot), ButtonFeedbackClient, StoryClient;
  - Shared.UI: Kit (setBlur), CoachDialog (BottomClear);
  - ReplicatedFirst.LoadingScreen (rescale).
- **Checked:**
  - Play with TestPhoneSize 896x414 and 844x390, TestInput Touch, then at PC (1354x801):
    - loading PLAY centred (677 of 1354);
    - mirror: full dim, HUD/BOOSTS hidden, prompts off, CLOSE restores them;
    - Blizzard strip + fold to the mini chip;
    - XMAS = TRADE! fits;
    - tray on one line with +2/+3, the tab spanning it;
    - 9-slot hotbar.
  - 0 errors. Test attributes cleared. Saved v2897, not published.
- **Not checked:**
  - a real phone: Studio can't reproduce the camera vs gui size mismatch, so the root-cause fix is checked in code only;
  - the hotbar / SPRINT vs real touch buttons (Studio has no TouchGui);
  - the fold carrying from warning to storm (the server loop overwrote the test times);
  - 1 / 2 / 9 boost trays one by one (2-7 seen; the tray width is max(tiles, 72) by construction);
  - tablet, ultrawide and 1366x768 screenshots.
- **Don't:**
  - size or place UI in px from `Camera.ViewportSize`;
  - give a full-screen window its own see-through ScreenGui (use Kit.Modal);
  - let the boost tray climb above the hotbar into the middle of the screen;
  - put a click sound on Roblox's own touch controls.
- **Still to do (~25 ViewportSize spots):** HallOfFameClient 208, TrainerClient 501, GlassClient 61, AdventClient 1251/1305, LeaderboardClient 31/164, MegaLiftClient 225, BossIdleClient 97, StatsLabelsClient 323/603, TopBarClient 64, PumpShopClient 557. Most are 3D or thresholds.

## 7 Dec: Payer conversion round 2: tempting passes, AUTO REP button, glass Starter card, weak items cut (worker payer-conversion, saved v2900, NOT published)
Owner data: payers spend ~500-600 R$ each but only 0.24% pay, so the work is turning first-time non-payers into payers. Study: [[2026-12-07 GYM ARC - Monetization study (how to fix the catalogue)]] (+ §5b / §9 of [[2026-12-07 GYM ARC - Payer conversion study]]).
- **Decision:**
  1. Locked AUTO REP button on the machine panel: a blue kit button with a spinning repeat icon + lock, "AUTO REP", "Reps for you, hands-free", and a green R$ price tag (live price) with a shine every 5 s. It is 40 px tall while locked (`MachineHud.AutoHeightLocked`).
  2. Store PASSES:
     - the white corner notch is removed;
     - each pass has its own new art (8 icons from the art worker, crops removed);
     - a benefit line under each name, plus hook + 3 benefit lines in the detail panel (`PASS_SELL`);
     - a gold MOST BOUGHT tag (top-right) on the real best seller only;
     - a shine sweep on hover/pick and a slow idle bob.
  3. Starter Pack card rebuilt in the NEXT BOSS glass style (hud_box), with its own layout:
     - a grey label and a big "N FREE trainer rolls" headline;
     - 3 chips showing what's inside (coins / soda x3 / 2x 30m);
     - the art breaking out of the top-right corner;
     - a full-width GREEN R$ button. All Starter buy buttons are green ("Go"); red is not for buying.
  4. Shake Bundle and Endless Stamina are cut from the Store grid (`STORE_CUT`); they still exist and are still owned. HolidayPass, 4th Trainer and the 3 cane packs have their own art keys.
- **Reason:**
  - The owner said the AUTO REP button and the passes "doesnt look tempting" / "look really basic".
  - Top games sell passes with their own art, a benefit you can read, and one honest label.
  - The weak SKUs split attention (catalogue sim: cutting them +9%, tempting passes +16%, all fixes together +30%, payer conversion 0.25 → 0.28%; high-ARPPU calibration: +10% now, +26 to +42% if 15-35% more kids make a first buy).
  - Kid-safe: no timers, no fake scarcity; "hands-free" instead of "AFK" (it's true); MOST BOUGHT only on the real best seller.
- **Where:**
  - ReplicatedStorage.Shared.UI.MachineHud (dressLocked, autoHeight);
  - StarterPackClient (glassFill, Kit.Card hud_box);
  - StoreClient (PASS_SELL, MostBought, Benefit, Shine, bob, STORE_CUT);
  - Config.UI (new pass / cane art ids);
  - Config.Monetization (art keys).
- **Checked:** Play at phone sizes 896x414 and 844x390:
  - the glass Starter card next to NEXT BOSS;
  - the locked AUTO REP on Flat Bench;
  - the Store PASSES tab.
  Fixed during the test: the AUTO REP card line was cut ("Hands-free reps" now), and MOST BOUGHT covered the art (moved top-right like the slot badges). Console clean. Screens in `GYM ARC/Monetization/screens/`.
  Not checked in Play: the detail panel of every pass; owned / trial states; the restricted-player path.
- **Don't:**
  - put MOST BOUGHT / BEST VALUE on a pass that isn't the real best seller;
  - turn the Starter or pass buy buttons red;
  - rewrite the StoreClient Badge block (the progress-bars worker owns it: Kit.Tag swap).
  - Shake Bundle / Endless Stamina stay out of the grid unless the data says otherwise.
- **For the founder (Creator Hub settings, not code):**
  - turn on free pass trials (AUTO REP, 2x EXP, VIP);
  - turn on the Roblox Shop button and Roblox-funded discounts.
  Next catalogue fixes:
  - Extra Trainer at the slots-full moment;
  - 2x Coins as CoinShort's second option;
  - the bundle ladder in the Store BOOSTS tab (needs art);
  - Aura Pack TRY ON.
  **ASK OWNER:** alter skins back in the Store? (SKINS tab removed 27 Oct.)

## 7 Dec: Playtime push: ROLL NOW card at spurt steps, come-back card to 30 min, guides spaced, Session analytics (worker playtime, saved v2902, NOT published)
Study: [[2026-12-07 GYM ARC - Playtime study]] (average visit 9 min, top 10% 30).
- **Decision:** new `StarterPlayerScripts.RollNowClient`: the MiniOffer kit card "FREE ROLL!" / "ROLL A TRAINER!" with a wobbling trainer tile and one ROLL NOW button (= `UIBus.OpenRoll`, the Agency roll on the spot). Shows when a free roll arrives (50% step, gifts) and at 25/75/90% steps if coins >= RollCost (at most every 150 s).
  **Reason:** steps paid coins a kid no longer feels; the free roll sat in menus. A roll is the game's best "new thing". Sim: 9.1 → 12.7 min.
  **Where:** RollNowClient; `Analytics.OFFERS.RollNow`.
  **Checked:** Play test: waits for the Agency window to close, then shows; tap opens the roll; Offer_Shown/Tapped_RollNow log.
  **Don't:** show it in the tutorial/chapter, over a window, a Dex line or another small card (its calm() gate). Don't make it a paid offer.
- **Decision:** ComeBackClient's "COME BACK TOMORROW" card waits 30 min (was 10).
  **Reason:** at minute 9-10 it read as "you're done" right when kids are deciding to stay.
  **Don't:** move it back under 30 without the Session funnel saying so.
- **Decision:** Config.Guides Gap 120 (was 45), BigGap 150 (was 60).
  **Reason:** minute 5-6 after GS2: Inventory tour, Genetics, Dex line, arrows, SKIP and the friend card all at once.
- **Decision:** new `ServerScriptService.SessionAnalytics`: funnel **Session** (Joined, 3, 5, 10, 15, 20, 30, 45, 60 min; one funnel session per visit) and custom event **Session_End** (value minutes; fields: bucket, stage "GS3 50-75" / "tutorial:<id>" / "Alter n", "machine"/"free"). MachineService sets player attribute `OnMachine` while seated (for that field).
  **Reason:** the dashboard showed only averages; we need where visits end.
  **Don't:** add funnels without counting: Roblox shows at most 10 and this is about the 10th (Onboarding, FirstGrowthSpurt, NextGrowthSpurt, Progression, Intro, Store, PlateShop, Advent, Loading, Session). Payer-conversion: check before adding one.
- **Studio gotcha:** Analytics was open in a script editor tab, so setting `.Source` did NOT reach Play. Fixed with `ScriptEditorService:UpdateSourceAsync`. Use it for scripts that may be open.

## 7 Dec 2026: Store PASSES + Starter Pack card visual rebuild (store-design worker)
- **Decision:** Store cards are "Premium Iron Arcade": one dark steel body for every card (#222832 -> #101217), the pass colour only as a soft light behind the icon and a dimmed rim (picked card: full rim, brighter light, soft rays). Icon ~57% of the card, poking 8 px out of the top; name and benefit UNDER the art; price = the kit's green `Kit.Button("Go")` with the Robux icon (tap picks the card, the hero's button buys).
  **Reason:** owner: "it still dont look tempting ... u need to study about those details". Study of 22 top-game offer screens: product biggest, art breaks the frame, light behind it, one hero, badges on the frame edge. Target: `Research/offer_design_2026-12-07/targets/store_target_chatgpt.png` (ChatGPT; Gemini at its limit).
  **Where:** StoreClient (`LIGHT`, `RIM`, `ribbon`, `ironCard`, `ironLayout`, `ironState`, setFoot wrapper, hero stage + perks). Art ids: `Art/StarterOffer/ids.md`.
  **Don't:** go back to full-colour card fills, text over art, tilted stickers, or a raw "R$ N" price. Offer logic (when, prices, logging, first-buy bonus) stays the payer-conversion worker's.
- **Decision:** Store hero = a showroom stage: gold rays turning slowly + gold backlight + steel pedestal with a gold rim; the art bigger (46% of the panel height, up to 160); flat ribbons in the top corners (BEST SELLER dark gold, 1ST BUY +2 ROLLS red, never rotated); a pass shows its gold hook + three green-check rows.
  **Reason:** the old hero was a small icon and a plain text list with no sense of value.
- **Decision:** Starter Pack HUD card is a steel OFFER card, 176 x 132: product cluster art (roll token + coins + shakes) on a gold backlight breaking the top edge, STARTER / PACK title (PACK gold), a flat ONE-TIME ribbon (true: once only; no timer), four content tiles (picture + big number + word: 4 ROLLS, 60K COINS, 3 SHAKES, 30 MIN 2X EXP), the kit's green buy button with the Robux icon.
  **Reason:** owner: "starter pack is even worse now". The calm glass style suits INFO cards (NEXT BOSS), not sales; an offer needs a product hero and visible value.
  **Where:** StarterPackClient (block before `local pulse`, `glassFill` wrapped). Premium Pack uses the same card with its own picture and violet light.
  **Don't:** put the calm glass info style on a sales card again; no codes like "x3" / "2x 30m" without a noun.

- **Checked (v2910):** Play at the PC viewport 1354x801: Store PASSES fits (bottom row clipped by a scroll-frame padding, fixed by offsetting row 1 by 9 px), the Starter card shows with real numbers and the price 27. Compare sheets in Research/offer_design_2026-12-07/. Not checked: phone emulator sizes, Premium mode, never-paid 1ST BUY ribbon.

## 7 Dec 2026: Progress bars + kit chips (progress-bars worker, saved v2908, NOT published)
Study: [[2026-12-07 GYM ARC - Progress bar study]] (images in `Research/progress_bars_2026-12-07/`).
- **Decision:** every progress bar is `Kit.Bar`: near-black inset track (gradient "Shade" #040405 -> #22222A), a two-tone fill in its own colour (`Kit.Metal`: lighter top 40%, body, darker bottom lip 14%), pill ends with the fill never thinner than it is tall, 2 px near-black outline, white count with a thick dark stroke, 0.3 s Quad Out fill tween and one shine sweep on a gain (none under reduced motion), attribute `Full`. Hand-built bars use `Kit.PaintFill` / `Kit.PaintTrack`.
  **Reason:** owner on the SANTA HAT 40/40 bar: "the progress bar have like an another bar that is transparent white on top". Cause: a white 60%-transparent Highlight frame + a 55%-white gradient in the old Kit.Bar.
  **Where:** Kit (Kit.Bar, Kit.Metal, Kit.TrackSequence, PaintFill, PaintTrack) = all 33 Kit.Bar calls in 22 scripts; plus TrainersPanel ExpBar, GrowthBarClient, TopBarClient, SocialClient tug bar, TutorialClient pick bar, TrainerClient pity bar, ProgressClient hall bar. Old Kit in `ServerStorage.Kit_BeforeBars7Dec`.
  **Checked:** Play at 896x414 (Christmas REWARDS cards, specimen board of bars at 5-100%), beside a Brawl Stars bar; 0 errors.
  **Don't:** put a white/see-through slab over a fill; don't hand-build a bar with its own gradient; LoadingScreen's cream in-hue gauge was approved and stays.
- **Decision:** small chips/counts/pills are finished with `Kit.Badge(frame, color?, opts)` (grey multiply "BadgeShade": lit top, short darker lip; near-black "Edge" stroke ~0.1 x height; `Theme.Overlay` gloss rim). `Kit.Tag` uses it (x7 plate count + 17 other tags); `Kit.RarityTag(text, color, props, opts)` = rarity tags (white stroked word, optional star, LEGENDARY shine sweep every ~3 s).
  **Reason:** owner: the "5 LB" pill frame, the "x7" badge, RARE/EPIC/LEGENDARY tags and the Store +1 SLOT / 4TH SLOT badges "look placeholder".
  **Where:** Kit; PlateArt weight pill; AdventClient shop chip + reveal pill; StoreClient trainer badges (now Kit.Tag) and BEST SELLER (Kit.Badge).
  **Checked:** Play at 896x414; zoomed before/after sheet; text and fonts unchanged.
  **Don't:** make a chip from BackgroundTransparency + UICorner only; put UIPadding on the badge frame itself (it insets the painted rim: pad the word); tint the edge in the chip's own dark shade at <=18 px (muddy).
  **Leftovers done (v2973, 7 Dec):** the Ranks window's SQUAT/BENCH/DEADLIFT value strips (where "NOT LIFTED YET" shows) are now `Kit.Badge(row, #1B1F28)` strips in LiftRankClient, not flat 55% black rects. A plain-chip scan with the Ranks window and a live machine open finds 0 left. The plate pill (5 LB + x1) checked inside a live Squat Rack. Bar motion checked frame by frame: a 0.3 s ease plus one 0.5 s shine sweep on gains, nothing on top at rest. **Don't** read "no motion" as a bug on the Studio test account: its save has Settings > Reduce Motion On, so Kit.Bar snaps on purpose. Shots: `Research/progress_bars_2026-12-07/04-08`.

## 7 Dec: LIMITED items with a real global stock (worker payer-conversion, saved v2912, NOT published)
Owner input: Gym League's stocked limiteds ("1932/2000") made them spend 4k R$. Founder line: real global scarcity only. Study: [[2026-12-07 GYM ARC - Limited items (study, design, sim)]].

- **Decision.** The first limited is **North Star**:
  - a Christmas aura, look only (no perk);
  - **25 numbered copies at 799 R$**, one per player;
  - on sale until 7 Jan 2027 00:00 UTC (Advent.EndsAt) or sell-out, then never again.

  **Rules for every limited (in `Config.Limiteds`):**
  1. one true global stock (DataStore record via UpdateAsync + MemoryStore live copy);
  2. the stock is fixed the first time it goes on sale and is never raised; no restock, no rerun under any name;
  3. cosmetic or prestige only, never power;
  4. a real end date;
  5. no pushy words;
  6. a unit is reserved before the prompt opens, so it can't be sold twice;
  7. exploit or second-copy receipts get fallback items, never a copy over the stock.
- **Reason.**
  - Gym League sells power limiteds; we don't.
  - Roblox rules ban fake scarcity and timers that restart.
  - Sim at 1,469 DAU: ~7-19 copies sell in 30 days, so a 2,000 stock would sit at "1,987/2,000" (true but not scarce). 25 runs down visibly and can sell out.
  - Revenue +40% p50 in the sim; realistically +10-25% while on sale (the sim doesn't take budget away from other purchases).
- **Where:**
  - `ReplicatedStorage.Shared.Config.Limiteds` (new);
  - `ServerScriptService.Server.LimitedService` (new);
  - `Main` (OPTIONAL_SERVICES);
  - `Config.Monetization` (limited products, store = false);
  - `MonetizationService` (`grantProduct(..., purchaseId)`, product.limited branch);
  - `Config.Auras` (NorthStar, tier 4, unlock type "limited");
  - `Calc/revenue/limited_sim.py` / `.txt`.
- **Checked:** Studio Play, Studio-only store:
  - reserve → receipt → serial #1, aura worn, 24 left;
  - the same receipt 3x = one copy;
  - an owner's second purchase → fallback;
  - sold out → reserve refused + receipt → fallback;
  - a raised Config stock ignored with a warning.

  Not checked: a real purchase prompt (no product id yet), two servers at once (UpdateAsync is the guarantee), the card (not built yet).
- **Don't:**
  - raise a stock after launch;
  - reuse a limited's key or name;
  - give a limited a perk;
  - show a counter that isn't the server's attribute;
  - write "only X left, hurry" or a countdown that restarts;
  - turn on managed pricing for a limited product.
- **For the founder:** create the "North Star (Limited)" developer product (799 R$, managed pricing OFF) and paste its id into `Config.Limiteds` (`id = 0` keeps it hidden). Set it not-for-sale after the event.
  - offer-design builds the card ("12 / 25 left", "#7 of 25", Ends 7 Jan, SOLD OUT / ENDED); the API is in the study note §5.
  - The North Star needs its own VFX look and orb (placeholders: the royal preset and icon).

## 7 Dec 2026, store-design: aura icons = real aura portraits (v2916)
- **Decision:** each aura's icon is a render of its real in-game effect on our buff avatar (black tank top/shorts, clothed), cut out with a black/white difference matte, cropped head-to-knee, with a soft round glow in the aura's own colour behind and a round fade (no square edges). Ids in `Config.Auras.Portraits`; old orb in `OrbIcon`.
- **Reason:** owner, 7 Dec: "all auras looking like this isnt tempting" (24 identical glass orbs). Gym League's tiles (our #1 reference) sell the look on a body with strong colour light on a dark field.
- **Where:** `ReplicatedStorage.Shared.Config.Auras` (Portraits block at the end), StoreClient tile layout (aura tiles' art top 4 instead of -8), TitlesClient aura tile orb 58 -> 70. Source: vault `GYM ARC/Art/AuraPortraits` (raw captures, `compose.py`, `icon_ids.json`).
- **Checked:** Store AURAS + ITEMS > AURAS in Play (PC viewport); 120 px contact sheet on dark and light. Before/after: `Research/offer_design_2026-12-07/compare_auras_v2916.jpg`.
- **Don't:** use ViewportFrames for these (owner: laggy); use shirtless or realistic body art (account warning); re-render a new aura without the same camera/lights (`_G.AuraRender` method in compose.py header + this note). A new aura needs its own portrait, not the orb.

## 7 Dec: North Star stock 500 (owner) + PUMPED entry pass + AUTO + 2X EXP bundle (worker payer-conversion, saved v2918, NOT published)
- **Decision:**
  1. North Star stock 25 -> **500** (owner: "not below 500"). Card text: "At most 500 will ever exist", because only what sells will exist.
  2. **PUMPED** pass, 39 R$: +15% EXP forever, no title, allowed for every player.
  3. **AUTO + 2X EXP** bundle pass, 349 R$: grants both. Shown as "Separately 498" (the real sum, `Monetization.Separately`). Offered only when the player owns neither part (`Monetization.BundleOpen`).
- **Reason:**
  - Gym League is our #1 reference: a permanent 30 R$ entry pass, and A + B bundles about 30% under the real sum.
  - Sim (`Calc/revenue/bundle_sim.txt`): PUMPED is the biggest lever on first-time payers (conversion 0.25 -> 0.30-0.37%); the bundle adds +6..+19%.
  - Ads (`ads_sim.txt`): the owner's old peak (150 USD of ads, 5k+ R$ a day, died in 3 weeks without updates) is ~100K R$ in 30 days in the sim; North Star sells ~40-57 of 500 there.
- **Where:**
  - `Config.Monetization`: Pumped and AutoGainsPack passes (`id = nil`), `Effects.PumpedGains`, `BundleParts` / `Separately` / `BundleOpen`;
  - `MonetizationService`: Pumped boost, a list of `grants`, Studio `TestGrantPass`;
  - `Config.Limiteds` (stock 500, text);
  - `Config.Auras` (the "how" text).
- **Checked:** Studio Play:
  - granting the bundle -> AUTO REP + 2X EXP + bundle owned; taking it back removes all three;
  - PUMPED owned;
  - Separately = 498;
  - BundleOpen false with no id, true with an id when the player owns none, false when they own AUTO REP;
  - PUMPED allowed for restricted players;
  - the Studio limited record reset to 500 left; the live store has no record yet (the stock locks at the first real sale).
- **Don't:**
  - show the bundle to an owner of either part;
  - show a crossed-out price;
  - give PUMPED a title or tag (titles were removed);
  - raise North Star after its first sale.
- **For the founder (Creator Hub, before the ads):**
  - game passes "Pumped" (39) and "Auto + 2X EXP" (349);
  - the dev product "North Star (Limited)" (799, managed pricing OFF);
  - put the ids in `Config.Monetization` / `Config.Limiteds`.

  Store cards are store-design's (briefed). "pass_pumped" art is still needed.
- **Guard rail (owner):** the old peak was a cash-grab and lost like ratio. Watch the like ratio and D1 during the ad push; pull back offer pressure before prices.

## 7 Dec: PUMPED, AUTO + 2X EXP and North Star created on the Creator Hub, ids wired (creator-hub-ids worker, saved v2923, NOT published)
- **Decision:**
  - game pass **Pumped** = `2111505516`, 39 R$, "+15% EXP forever.", managed pricing ON;
  - game pass **Auto + 2X EXP** = `2107959690`, 349 R$, "Auto Rep and 2x EXP together. Separately 498.", managed pricing ON;
  - dev product **North Star (Limited)** = `3740940585`, 799 R$, managed pricing **OFF**, description = `Config.Limiteds` text.
  - Bundle icon on Roblox = a SQUARE diagonal version of the store-design art (`Art/StorePasses/bundle_square.py`), because the 768x512 side-by-side art shrank to a thin strip in the square/circle icon.
- **Reason:** the owner (7 Dec): "we gotta do them, i dont wanna do manually"; "the logos of the gamepasses and products gotta be great too". Passes match every existing pass (managed pricing ON); a numbered limited must keep one fixed price (Limiteds rule).
- **Where:** `Config.Monetization` Passes `Pumped` / `AutoGainsPack` ids; `Config.Limiteds` `NorthStar` id. Ids table: [[2026-12-07 GYM ARC - Catalogue and weak items]].
- **Checked:** Open Cloud read of both passes (on sale, 39 / 349, RegionalPricing); Creator Hub list shows North Star 799 Disabled. Studio Play (v2923): both configs pass loadstring; Store PASSES shows PUMPED and AUTO + 2X EXP for a player owning neither (regional test prices 36 / 315, "Separately 450" = the live 225 + 225); TestGrantPass AutoLift -> BundleOpen false and the bundle card hidden; grant/revoke Pumped works; North Star state "on", 500 left; 0 errors. Not checked: a real purchase prompt (never pressed).
- **Don't:** turn on managed pricing for North Star; change the bundle price without changing `Monetization.Separately`; reuse these ids for anything else.
- **Icons:** PUMPED = store-design's trophy bicep; bundle = square diagonal AUTO + 2X; North Star = store-pass-hero's gold-core ice star with a red bow (`out/north_star.png`, in-game rbxassetid://86847383026581), uploaded to the product the same day.

## 7 Dec 2026, store-design: PUMPED, bundle and LIMITED cards in the Store (v2921)
- **Decision:** PUMPED is pinned first in PASSES (LayoutOrder -1), with new art `pass_pumped` (gold flexed-bicep trophy, the pass-icon style). The bundle uses `pass_bundle_auto_2x` (the two approved icons joined by a gold "+"); its card line and 3rd hero row = "Separately " + the REAL sum of the parts at live Roblox prices (`Monetization.Separately`), and the card is hidden unless `BundleOpen` (owns neither part). The North Star LIMITED card is pinned first in AURAS: LIMITED tag; the line "<left> / <stock> left" read only from the ReplicatedStorage attributes; hero "At most 500 will ever exist", "On sale until 7 Jan" (from `endsAt`); BUY fires `LimitedBuy` (the server reserves and prompts); SOLD OUT / ENDED show a disabled button; an owner sees "#n OF 500" and VIEW AURAS; state "off" hides it.
- **Reason:** payer-conversion's decisions (sim: PUMPED is the biggest first-payer lever; bundle; owner: stock 500) need cards before the ads. Gym League's A + B bundle cards and copies-left counter, kid-safe (no countdown, no crossed-out price, no "hurry").
- **Where:** StoreClient (PASS_SELL Pumped / AutoGainsPack, ITEM_COLOR, the block "LIMITED items" before makeTile's ironCard wrapper, the block "the bundle card and LIMITED cards" before openAura, buy.Activated), Config.UI (2 art keys), Config.Monetization (bundle art key). Art: vault `Art/StorePasses` (ids.md, bundle_art.py, sheet 6).
- **Checked:** Play (PC viewport) with TestStoreAll: PUMPED first, bundle card + hero ("Separately 450" = live 225 + 225), North Star on / soldout / owned / off driven by client-set attributes. Shots: `Research/offer_design_2026-12-07/ours/*_v2921.jpg`.
- **Don't:** prompt the limited product from the client; show a made-up "was" price; add a countdown; show the bundle to an owner of either part. Studio TestStoreAll shows the bundle before it has an id (still only to non-owners).

## 7 Dec: Honest psychology tricks, logic layer (worker payer-conversion, saved v2929, NOT published)
**Decision:** The founder relayed the owner's "use the best psychological tricks and marketing". We use every lever on the Gym League study's USE / USE CAREFULLY lists, built for real, and nothing from the NEVER list.

What v2929 adds:
- **Need moments** (OfferClient):
  - TOO HEAVY → PUMPED, else AUTO+2X EXP (with the real "Separately" sum), else 2X EXP.
  - A NEW GYM opens → the next ladder pass.
  - One card at a time, once a session each, 8 min apart.
  - Never in the tutorial / calm period, never in the first 2 hours after the first join.
- **Keep it?** A GAINS / STAMINA / TITAN boost really ends in under 1 min and none is left in ITEMS → one quiet "Keep it" (opens its shop), once a session.
- **Pass ladder + collection data:** `Monetization.Ladder / NextStep / Collection`.
- **Bundle 2:** VIP + 2X COINS 329. The real sum is 448.
- **Huge coins 699** as the anchor. BEST VALUE is now set by code on the pack with the most coins per Robux (the Large text no longer claims it).
- **Daily deal:** 4 deals as products (229 / 349 / 99 / 99), one per UTC day. The countdown to 00:00 UTC is real, and "Separately" uses the real part products. Shown only when every part is on sale.
- **Gifting** (PassSocialService): you pick a player in the server, then buy the Gift_<pass> product; they get the pass for good. If they left, the buyer keeps a gift credit. Notes go to the buyer, the receiver and the server.
- **Real owner counts** (PassSocialService): each user is counted once per pass in DataStore "PassOwners_v1". It is shown only from 100.

**Reason:** `Calc/revenue/tricks_sim.py`, 30 days on the high-ARPPU calibration with PUMPED, bundle 1 and North Star built:
- All levers: +21..+31% today, +19..+54% at an ad peak.
- Clear leaders: need moments (+1..+23%), bundle 2 (+8..+12%), daily deal at the peak (+5%), keep-it (+1..+7%), gifting.
- Ladder, shelf, decoy and world stand fall within the ±10% noise (cheap, mostly visual).
- The effect sizes are guesses from the study, not measured. The real check is Offer_Shown / Offer_Tapped / Gift_* / Product_Bought.

**Where:**
- Config.Monetization (passes, Products, functions before PopularPasses, BEST VALUE block after ProductByKey).
- ServerScriptService.Server.PassSocialService (new; started from Main OPTIONAL_SERVICES).
- MonetizationService.grantProduct (`product.gift`).
- UIBus.TooHeavy; MachineClient FEEL.TooHeavyShake fires it.
- OfferClient (the need block before "the Starter Pack bought").
- Studio hook: Workspace TestNeed = "TooHeavy" / "NewGym".
- Re-apply patches: `GYM ARC/Monetization/patches/2026-12-07 honest tricks/`.

**Checked (Studio Play):**
- The owner counts went up once per owned pass.
- A Gift_Pumped test receipt became a credit.
- GiftPass to yourself was refused ("self"), and to a missing player ("gone").
- NextStep = Pumped; the shelf showed VIP lit.
- Owners() was nil under 100.
- TOO HEAVY waited behind the TITAN card, then showed "Too heavy? Get strong faster" with the live price R$ 36.
- NEW GYM showed the next ladder pass.

**Don't:**
- Put a fake number in Owners, or a countdown that isn't the deal's real end.
- Use a "was" price.
- Show need cards in the first visit or tutorial.
- Stack two cards.
- Count a user twice (data.ownerCounted).

**Needs the founder (Creator Hub, managed pricing OFF for deals):**
- pass "VIP + 2X Coins" 329;
- product "Huge Coins" 699;
- products Gym Rat Day 229, Titan Day 349, Power Day 99, Stamina Day 99;
- gift products Gift: Pumped 39 / 2x Coins 149 / 2x EXP 249 / Auto Rep 249 / VIP 299.

Paste the ids into Config.Monetization. Visuals go to offer-design (shared note payer-conversion-tricks-api-for-offer-design.md).

**7 Dec addendum (payer-conversion, asked by store-design):**
- **Decision:** the PASSES hero stays AUTO REP; PUMPED stays out of PopularPasses.
- **Reason:** PUMPED is already the first grid card (the entry). The hero goes to the best seller (AUTO REP, 57 sales at 249).
- **Bundle line:** "Separately" uses live Roblox prices (450 today), which is correct.

## 7 Dec store-design: Store v3 (owner feedback), saved v2931
- **Decision:** the Store sells only Robux items. The AURAS tab shows only the Aura Pack's 5, VIP's Royal and the LIMITED North Star. Coin and earned auras live in ITEMS > AURAS (bought and equipped there; that already worked).
  **Reason:** owner: "in store, put only robux paid ones and coin ones will be just in inventory".
  **Where:** StoreClient, the aura `items` loop.
  **Don't:** add coin items back to the Store.
- **Decision:** planned passes with no id (IRON LUNGS, FAST RECOVERY, SHAKE FRIDGE, GENE LOCK) are never shown, not even in a Studio preview.
  **Reason:** owner screenshot showed four empty "..." cards.
  **Where:** `consider()`.
- **Decision:** hero perks bug fixed: a product (Starter Pack, Server Boost) showed AUTO REP's perk rows. For a non-pass item `sell` was `false`, and `false ~= nil` is true.
  **Where:** paintHeroFor.
  **Checked:** BOOSTS hero shows SERVER BOOST's own text.
- **Decision:** a finished OWNED state.
  - On the card: a green ribbon with a check on the top edge, the card lit with a green edge, no button; the name and line drop into the button's place.
  - In the hero: a big green "YOURS FOREVER" ribbon instead of the grey "Owned" bar.
  - Owned cards sort last.
  **Reason:** owner: the OWNED bar looked "basic and plain and placeholdery".
  **Don't:** bring back a grey dead button.
- **Decision:** one FEATURE card per tab, 2x2, top-left, with rays, full rim and a bigger name and button: the bundle, else VIP / North Star / Starter or Premium Pack / the biggest coin pack, and only if not owned.
  **Reason:** owner: the special one "take over the most".
  **Study:** `Research/offer_design_2026-12-07/store_hierarchy.md`.
  **Where:** `layoutCards()`, which replaces the UIGridLayout.
- **Decision:** aura cards are full-bleed pictures: the figure fills ~88% of the height, the glow reaches the edges, and the name sits on a dark fade. Made by `Art/AuraPortraits/card.py`, ids in `card_ids.json`. The hero shows the same picture.
  **Reason:** owner: "the icons look pretty small compared to the frame".
  **Measured:** Gym League's art fills ~90% of its hexes.
- **Decision:** a Robux aura's buy button opens its pass (Aura Pack / VIP) right in the Store.
- **Checked:** "312 / 500 left" was my own test value from 7 Dec, set on the client in Studio. The live number is LimitedService's stock minus real sales, and it reads 500 / 500 now.
- **Checked:** PC and phone-size (scale 0.62, height 342) screenshots in `Research/offer_design_2026-12-07/ours/v3_*.jpg`.
  - On phone the small aura cards are short (they show head and shoulders) and the pass icons are small. Possible next step: a 3-column grid on phone.

## 7 Dec: loading-screen pass (worker loading-screen, saved v2935 + paintover pass v2938, NOT published)
Study: [[2026-12-07 GYM ARC - Loading screen study]]. Pictures: `Research/loading_study_2026-12-07/` (grid_after_v2935, before_after_v2935, target_paintover). Kid sims: `Calc/loading_kidsim.py` (+ _results.txt).
- **Decision:** the safe-inset probe gui carries `GuardSkip` and is kept Enabled.
  **Reason:** ROOT CAUSE of the off-centre PLAY and the squeezed phone layout: GuiGuard disabled the probe, so its size stayed at a stale 800x600, and the pads came out ~75 units per side.
  **Where:** LoadingScreen `safeProbe`.
  **Don't:** let any guard or hide-all loop touch a gui used for measuring.
- **Decision:** the notch pad is per side (PaddingLeft / PaddingRight apart), clamped 0-80 px, divided by the UI scale.
- **Decision:** PLAY sits on its own unpadded `center` layer, so it's centred on every device whatever the pads are.
  **Checked:** centred on phone 2.17:1, 896x414, 844x390, tablet, PC 1080p / 1366 / small / ultrawide.
- **Decision:** the bar is the Kit.Bar look: near-black inset track, gold fill in its own hue (Kit.Metal recipe), 2 px outline, one sweep per new foot.
  **Reason:** owner: "another bar that is transparent white on top".
  **Don't:** bring back the cream highlight, bronze lip or looping sheen.
- **Decision:** the logo is preloaded alone first. A GYM/ARC text wordmark shows until the image is in.
  **Reason:** the logo used to wait behind the two big art tiles: no logo for most of the load.
- **Decision:** hard and heavy, not bubbly.
  - The logo slams in (1.3 → 1) with a metal clank, and the breathing is gone.
  - Each new foot clanks a little higher.
  - PLAY lands (1.45 → 1) with a deep thud.
  - The sparkle ding is gone.
  - The height plate has 7 px corners (it was a pill).
  - SKIP is the kit Quiet button.
  - Every word has a solid dark outline (it was 0.55 see-through).
- **Decision (paintover pass):** the tagline and the tip use the heavy italic display font. The tip is centred under the bar. The gold is richer (#E3A72F through the same Kit.Metal recipe).
  **Reason:** Gemini paintover target (`target_paintover.jpg`). The quality-nerd sim's top tells were the thin regular tagline/tip next to heavy words, and the pale flat gold: tells per load 17.6 → 3.3.
- **Decision:** the tip hides when PLAY shows.
- **Checked:**
  - Studio Play, cached: PLAY at 11.0 s (was 13.2). The floor is MenuReady (server save data) at ~11.7 s.
  - The loading screen is gone 0.6 s after PLAY is pressed, and the HUD eases in. No flash.
  - 0 errors.
  - Impatient-kid sim: 82% → 92% wait for PLAY.
- **Not checked:**
  - A real phone cold join (Studio is cached).
  - A real notch (Studio can't emulate one).
- **Left:** the key art often arrives late in Studio, and a dark gradient shows until then. That is the top tell left. Next: a tiny low-res art stand-in in the first preload.
- **Don't:** drop the preloads, AutoPlay or SKIP.

## 7 Dec store-design: Store v4 (the looks for payer-conversion's tricks + the v2 card art), saved v2942, NOT published
- **Decision:** the v2929 tricks get their cards: bundle 2 VIP + 2X COINS (own art: the v2 VIP + 2X COINS art joined by the gold "+", rbxassetid://97086429228029, "Separately <live sum>", second in the PASSES feature list, only for a player who owns neither part); a DAILY DEAL card in BOOSTS (only today's deal, blue "DAILY DEAL · 21h 24m" ribbon with the REAL time to 00:00 UTC, its real items' icons with counts, "Separately <real sum>"); "N lifters own this" in the detail panel (real count, never under 100); a gold "NEXT: <PASS>" chip on owned pass cards (Monetization.NextStep); a gold GIFT button + player picker (kit sheet, headshots, Gift / Has it, gift-icon empty state); BEST VALUE on the coin pack with the real best rate; a COLLECTION shelf on top of PASSES ("1 / 6", owned lit with a check, missing dimmed, tap = pick).
- **Decision:** the v2 Gym League-style art (pass-art worker, ids.md "v2 REDO", art column) is wired into Config.UI for 20 keys + a new `product_dna_token_x3` (DnaTokenPack). The STARTER / PREMIUM top-crops are gone (the v2 art shows its own wordmark). North Star keeps its full-bleed aura card (matches the other aura cards).
- **Reason:** payer-conversion's ranked list (v2929) + the owner's "icons look small in the frame".
- **Where:** StoreClient (v4 block before openAura, shelf block, ART_CROP), Config/Monetization (VipCoinsPack art, DnaTokenPack art), Config/UI. Patch: `Art/StorePasses/patch_store_v4.lua` (+ its tail note of the in-place tweaks).
- **Checked:** Play, PC and phone (UIScale 0.62, height 342), with temporary ids for VipCoinsPack / CoinsHuge / Deal_* / Gift_VIP / Gift_AutoLift, all set back to nil before the save. Screenshots `Research/offer_design_2026-12-07/ours/v4_*.jpg`. Small cards got taller (rows /2.1) and ribboned cards keep their art size.
- **Don't:** show the shelf on a phone (the grid is too short: only when the grid is >= 330 px); size deal icons by height (they spill past the card); use pure black for missing shelf icons (the v2 glow turns into a black square). All bundle 2 / deal / gift / Huge cards stay hidden until the founder pastes their Creator Hub ids.

## 7 Dec ~17:30-18:15 UTC (scheduled founder shift): launch gate on v2942 + trainer ghost in story shots (saved v2945, NOT published)
- **Launch gate on the current build (v2942 + this fix), FreshPlayer, Studio PC viewport:** intro -> Flat Bench 8 -> pick -> Squat 5 -> Pull-Up 5 -> GS1 GROW -> Benny's call-out -> match won -> Beach (Coral's line, push-ups). Onboarding funnel 01-13 all fired, **0 errors client + server** (twice). Gate PASSED for a publish of v2945.
- **Decision:** in a story shot (StoryClient holds `UIBus.StoryBusy` AND the camera is Scriptable) your own trainer hides whole when he blocks the camera -> you line. In the normal camera the 30% + gold outline look stays.
  **Reason:** in Benny's GS1 call-out ("Big now? Prove it!") Coach Lou stood exactly on the camera -> you line: a see-through gold-outlined ghost covered your whole body in the first boss shot.
  **Where:** StarterPlayerScripts.TrainerCameraFade (`shot` flag, state "shot", hysteresis for it too).
  **Checked:** fresh run again: the call-out shot shows you and Benny clean, the trainer out of it; 0 errors.
  **Don't:** hide him whole in the normal camera (owner, 6 Dec: "show like 30% with highlight"). Don't call execute_luau during a Scriptable shot when testing: the MCP resets the camera to Custom.
- **Seen, not a bug:** the coloured plates beside the Starter squat bar are the rack's storage peg (x 1.1 studs off the bar line, no overlap). The "ROOKIE" word over the push-up view was the one-time LiftRankUp moment.
- **Seen, open (queue):** on arrival at the Beach after the Benny win (Coral's "Beat Benny? Cute."), the trainer stands behind you on the camera line for a few seconds: a big 30% gold ghost fills the bottom-middle of the screen. He walks out of the way after.
- **Decision (v2947):** when you stand still, your own trainer's rest spot moves beside you (a step past you, 2.6 + his half width + 0.5 studs to the side) if it sits on the camera -> you line, or (camera 10+ studs back) within 8 studs of the lens. The side spot must be free: floor + no wall (clearAt), no other body (NPC / player / trainer) within his width, and outside every machine's box (plates and sleeves have CanQuery off, so clearAt can't see them). Else the other side; else the old spot (and the 30% + outline fade as before). Normal camera only; cached so the checks run only when you, the camera or the spot move.
  **Reason:** the Beach-arrival ghost (queue item 7 Dec 18:05) and most "big gold ghost at the bottom of the screen" moments come from him resting behind you, where the camera is.
  **Where:** StarterPlayerScripts.TrainerFollowClient: `insideMachine`, `offCameraLine`, used in `targetOf` (rest spot and still spot, local player only).
  **Checked (Play, TestExisting save):** stopping on open floor after walking W / A / D: he stands beside you, fully visible (lateral 4.8, LTM 0). First version put him inside Benny and then with a Hack Squat sleeve through his chest; both fixed (body check, machine boxes). In a narrow aisle between racks both sides are blocked and he keeps the old spot (faded). 0 errors.
  **Don't:** let him pick a side spot without the machine-box test (CanQuery-off plates). Don't use it while walking (he trails behind on purpose) or in machine / arm-wrestle spots (machineSpot has its own view check).
- **Error report, live V2872 (read 7 Dec ~18:55 UTC, last 1 day):** "New errors since V2872" = 416 rows, ALL `[NotifyService] send 400 FAILED_PRECONDITION "User N is not opted in"`: one row per player the daily reminder tried. No new script errors. Top rows for V2872 overall are old engine / asset ones (WaitForChild infinite yield 75, PBR texture load 24, mesh fetch 15, sound load 10+10). The "Script has run for over 15 seconds" warning: 0 rows.
- **Decision (v2948):** NotifyService skips a 400 FAILED_PRECONDITION answer silently (a player who never turned notifications on); any other failed status warns once per status per server.
  **Reason:** the 416 rows buried real errors in the "new since" list. **Where:** ServerScriptService.Server.NotifyService `send`. **Checked:** compiles, Play 0 errors (the service is off in Studio, so the live path is unproven until publish). **Don't:** warn per player again.
- **Decision (v2949):** ComeBackClient's NOTIFY ME re-checks `CanPromptOptInAsync` at the tap before `PromptOptIn`.
  **Reason:** Error report "The player cannot be prompted. Please check CanPromptOptIn first" (2/day): the check ran when the card was made. **Where:** ComeBackClient card button. **Checked:** compiles, Play 0 errors.

## 2026-12-07 viewport-root-cause: UI no longer sized from the camera (saved v2951, NOT published)
- **Decision:** one helper, `Layout.Screen()` (Shared.UI.Layout), gives the REAL screen size. It reads a hidden full-screen gui, `TopbarScreenProbe` (IgnoreGuiInset, ScreenInsets None). Its "Topbar" name keeps the menu's hide-every-screen loop off it. While a cutscene hides it, it falls back to the camera.
  - **Moved to it** (UI sizes, places and screen-size thresholds):
    - Kit scale (refreshScale), plus `Layout.OnViewport(refreshScale)`;
    - Theme.IsCompact and OnCompactChanged, MachineHud.LayoutMode, TopBar left-row end, TitanMode banner fit;
    - GlassClient, TrainerClient (window units), PumpShopClient (fly start/goal), HallOfFameClient (fit);
    - TourClient (low / centre), AdventClient (4: reveal scale, intro, bursts, cane fly), GrowthBarClient (GO button test);
    - LeaderboardClient (scale + rows), MenuClient (short phone), StatsLabelsClient (2 thresholds), BodyMapClient, PosingCompClient, TopBarClient (EXP word).
  - **Kept on the camera on purpose** (3D maths paired with WorldToViewportPoint):
    - MachineClient (on-screen test, rep popup spot), GeneticsClient FOV, ShakeClient, MachineSignsClient;
    - StatsLabelsClient world labels, NpcCullingClient, OwnTagClient, MegaLiftClient, BossIdleClient;
    - GuidePath edge arrow, TopBarClient coin fly start;
    - SkateClient (only a re-measure key).
- **Reason:** root cause of the owner's phone bugs (PLAY off-centre, the mirror's dim missing a strip). On a cutout phone the camera ViewportSize is the safe area, while full-screen guis cover the whole display. Asked by the founder before the ad push.
- **Checked:**
  - Play at TestPhoneSize 909x418 (2000x920 Android 20:9), 896x414, 844x390, 1024x768 tablet, 1920x1080, 1366x768, 800x500 small window, 2560x1080 ultrawide: HUD laid out, nothing overlapping. The STORE kit window at 844x390 and 896x414: full dim, art loads. Loading PLAY centred.
  - After PLAY the probe reads 1354x801 (the Studio game view). 0 errors. Test attributes cleared. Saved v2951, not published.
- **Not checked:** a real cutout phone (Studio's emulator never splits camera and screen sizes, so the fix is checked in code); the Studio emulator only lays Kit roots into the test rectangle, so non-kit guis stay at the window size in the screenshots.
- **Found, not fixed (another owner):** the "2 FREE ROLLS! / ROLL NOW" offer card is drawn over the open trainer-roll reveal bar (screenshot grid_android20x9).
- **Don't:**
  - force the probe back on when something disables it (it ping-ponged every frame with MenuClient's hider);
  - read `Camera.ViewportSize` for UI again: use `Layout.Screen()` or the gui's own AbsoluteSize.

- 2026-12-07 boosts-pc: owner PC shot (live build) showed BOOSTS mid-screen over the character with tiles "PASS PASS PASS". The saved build already keeps the tray in the bottom-left corner (since v2897); verified at 1920x1080, 1366x768 and 844x390 with the item bar on. Pass tiles now say EXP / COIN (with a gold 2X corner tag) / VIP; "2X EXP" as one word was 65 px on a 50 px tile. Saved v2953, not published; the live game only gets it on publish.
- 2026-12-07 leaderboard-70: owner "make leaderstats smaller by 30%". The TOP LIFTERS panel (LeaderboardClient) scales to 70% through its one UIScale on PC (1920x1080: 0.91, 1366x768: 0.75). On phones/touch it stops at 0.933 so its smallest 15 px words stay at 14 px (70% would be 10.5 px). Saved v2955, not published.

## 7 Dec north-star: the North Star limited gets real power + its own Blender VFX (saved v2959, NOT published)
- **Decision (owner, via founder: "boosts are gonna be crazy too"):** while North Star is worn:
  - **+100% EXP.** Aura perk `exp = 1.0`. It ADDS, like every boost.
  - **2X COINS.** BoostService source `NorthStarCoins`, in MULTIPLIED, like the 2x Coins pass.
  - **STARLIGHT.** +10% EXP for the wearer and every player within 30 studs of any wearer.
    - One `Starlight` source: it never stacks, however many wearers are near.
    - Checked every 2 s. Player attribute `Starlight` = the nearest wearer's name.
  - **Card words:** "+100% EXP · 2X Coins · Starlight".
  - This **overrides** the old Limiteds rule "cosmetic / prestige only". Config/Limiteds' header now says why.
  - Still kept: one true stock, real end date, no pushy words, never blocks free progress.
- **Reason:** huge early, fair late, so the competitive boards stay sane:
  - EXP multiplier vs free: x2.10 at GS0, x1.53 at GS3, x1.26 at 6'0".
  - With every pass: x1.88 at GS0 and x1.24 at 6'0".
  - Coins: x2 alone; VIP + 2x Coins + North Star = x5.
  - Free players gain too, near owners (+10%), which turns the limited into a social draw instead of a wall.
- **Sim:** `Calc/revenue/northstar_boost_sim.py/.txt`, creator R$ over 30 days:

  | Case | Look only | With boosts | Net after cannibalising the 2x Coins pass |
  |---|---|---|---|
  | No ads | 29.7k | 31.5k | +6% |
  | 10k ad plays | 38.6k | 40.4k | +5% |
  | Peak | 109k | 116k | +6% |

  Copies sold go from 13 to 16, and 46 to 57.
- **VFX:** sheet → Blender → Roblox, vault `GYM ARC/Art/NorthStar/` (README):
  - ice + gold star crown over the head (or over the tallest hat), spinning;
  - gold halo ring with 8 stars;
  - constellation beam behind the back;
  - hand star trails and rising stardust;
  - a 16-frame STARBURST on a record / the pump at 100%;
  - the `north_star` AuraVFX preset (frost wisps, `noFlare`).
  - Budget: 672 tris, 1 beam, 2 trails, 2-3 emitters; LOD 0/1/2; others and phones x0.5; Reduced Motion = still crown.
- **Where:**
  - Config.Auras: NorthStar `vfx = "north_star"`, Perks.NorthStar, `Auras.NorthStar`.
  - Config.Limiteds: header + text.
  - BoostService MULTIPLIED.
  - AuraService: `replicateWorn` NorthStarCoins + `AuraService.Starlight` loop.
  - AuraVFX: preset + `noFlare`.
  - AuraClient: NorthStarFX in the prestige slot.
  - StoreClient: limited card text, both states.
  - New: `Shared.VFX.NorthStarFX` and `GymAssets.NorthStarVFX` (model 134895307953648).
- **Checked in Studio Play (v2959), simulated grant by a temporary server Script, removed after; no purchase:**
  - GainsBoost 7.90 → 9.00 (+1.00 aura + 0.10 Starlight). CoinsBoost 2.55 → 5.10 (x2). `Starlight` attribute set.
  - Revoke restores 7.90 / 2.55 and the old aura.
  - Meshes load in Play. Crown, halo, constellation and burst seen on screenshots plus `check/northstar_burst_v2959.mp4`.
  - 0 script errors. All 7 patched scripts pass loadstring.
  - **Not checked:**
    - phone-size screenshots;
    - the Store card in the UI (the text is checked in source);
    - the aura icon re-render (still the old portrait 74191006849501).
- **Don't:**
  - Don't make the EXP perk multiply: adding is what keeps late-game boards fair.
  - Don't let Starlight stack from several wearers.
  - Don't show fake scarcity.
  - Don't weld the crown.
  - Don't bring back the generic flare on this preset.
- **Follow-up, 7 Dec.** Owner correction via the founder: "NOO, players wont buy if its look only. in the description of north star, it says look only".
  - In game (v2959): no North Star text says "look only" anymore. Both card states lead with "+100% EXP · 2X Coins" and Starlight, then "At most 500 will ever exist". Checked with a full source scan.
  - The Creator Hub description (product 3740940585) still said "Look only: no stat boost". My Open Cloud PATCH was refused because the `developer-product:write` scope isn't granted, so I sent the exact new text to the create-products session to change it.
  - **Don't:** never describe a paid limited as "look only" again. Lead every card and description with the boost numbers.

## 7 Dec: WINTER LIFTS Saturday wave 1, the Candy Cane Aura + a SATURDAY tab (christmas-saturday, v2963, NOT published)
- **Decision:**
  - Saturday drops live in `Config.Advent.Saturday` (`day` = December day). Wave 1 is the Candy Cane Aura: Epic, +5% EXP, 800 Candy Canes, `day = 12`. `SaturdayDates = {12, 19, 26, 33}` (33 = Sat 2 Jan).
  - `Advent.DropOpen(item)` unlocks by the REAL date: `Advent.Now() >= DayOne + (day-1)*86400`, so 00:00 UTC on Sat 12 Dec. In Studio only, `AdventTestDay >= day`.
  - AdventService `buy()` refuses a Saturday item before its date. A drop stays buyable to the end of the event once open.
  - Aura: `Config.Auras` CandyCaneAura (unlock "xmas", tier 3, look `candy_cane`, perk +5% EXP, portrait 74627259644762).
  - The look has its OWN art set, `ArtIds.Auras.candycane`: peppermint swirls, a striped ring, a candy ribbon. It's made in Python: `Art/AuraCandyCane/make_candy_tex.py`, ids in `ids.json`.
  - Tab: SATURDAY, between PRESENT and CALENDAR. This week's drop sits in one lit showcase in the Store's dark steel (iron card, red light + slow rays, the aura card art, name, EPIC tag, perk line, canes bar, button). Beside it, the next Saturday is a tear-off calendar page ("NEXT DROP", a plain date). Before the first drop it shows "OPENS SAT 12 DEC" and "FIRST DROP".
- **Reason:**
  - Founder brief and the 6 Dec event design note (Saturday waves: a weekly reason to come back).
  - No FOMO words: the date is plain, and nothing says "last chance" or shows a timer.
  - Recolouring an existing set doesn't work: the aura textures have their colours baked in. Frost stayed blue snowflakes, gold stayed gold stars, and bloodmoon's crescents looked exactly like the Blood Moon card. So the aura needed its own textures.
- **Where:**
  - Studio: `Config.Advent`, `Config.Auras`, `Config.ArtIds`, `VFX.AuraPrestige`, `Server.AdventService`, `StarterPlayerScripts.AdventClient` (`paintSaturday`).
  - Vault: art in `Art/AuraCandyCane`, `Art/AuraPortraits` (raw `CandyCaneAura_b/_w`, `plate_candy_*`, card + portrait). `compose.py` takes `PLATE=candy` to use plates taken with that render.
- **Checked (Play, phone sim 844x390 + 896x414):**
  - Day 11: the tab shows the locked "OPENS SAT 12 DEC" state.
  - Day 12 with 900 canes: READY! and BUY 800. Buying: canes 900 → 100, the EPIC UNLOCKED showcase plays, `auras.equipped = CandyCaneAura`, the unlock is saved, and the candy emitter runs in the world.
  - With 300 canes: 300/800 and the gold price.
  - The 5 tabs + HOW? fit at both sizes. 0 script errors.
  - Shots: `Screenshots/2026-12-07 saturday-wave-1/`.
- **Icon:** the real aura rendered on our buff lifter with the `_G.AuraRender` rig (from the 96a07cc2 transcript), then `card.py` (red tier light). Changes for this render:
  - Body: `TestSpurts 10` + `TestMuscleShare 1`.
  - Top: the white top is the `MuscleMeshes.UpperTorso*Stage` meshes; recoloured to the shorts' black for the approved look.
  - Camera: +z is the BACK, so the camera stays at -z.
  - A popup BlurEffect can switch on mid-render, so post effects are killed every frame.
  - Particles get `ZOffset -2.5`, portrait only, so the face stays clear.
- **Don't:**
  - Don't use "last chance" words. (Countdown: the owner asked for one on 7 Dec, so the SATURDAY DROP badge counts down to the next drop; see 7 Dec Christmas pills.)
  - Don't recolour an existing art set for a new aura (its colours are baked). Make the aura its own set.
  - Don't unlock a drop by anything except the real date (or AdventTestDay in Studio).

## 7 Dec store-design: Store redesign to the paintover, skin perks UI, North Star world stand (saved v2969, NOT published)
- **Decision:** the Store gets:
  - a themed frame and STORE plaque, with tab icons and a red LIMITED dot on Auras;
  - per-card rarity colour, a rarity tag and a perk pill;
  - the North Star feature card as the showpiece: real stock bar "N / 500 LEFT", "ON SALE UNTIL 7 JAN", perk pills, a pulse and a shine;
  - an AURA INFO left panel (what an aura is, YOU OWN n/7, a rarity key);
  - 2 full rows (5 columns); a smaller footer.

  Patches: `Art/StorePasses/patch_store_v5/v6/v6b/v7_skins.lua`. v7 adds a SKINS tab that turns on only when `Alters.SkinPerks` exists, plus skin perk pills with "WHILE WORN" in the Store and the Inventory.
- **Decision:** the North Star world stand is at plinth (5,-53) and sign (10,-59), next to the spawn.
  - A client copy of the player's own avatar wears the North Star (AuraVFX + NorthStarFX).
  - The sign shows the live stock.
  - The prompt opens the Store on North Star (tested).
  - Layout table: `Art/NorthStarStand/README.md`.
- **Reason:** the owner said "our shop look too basic" compared with other games. A limited sells better when you see it worn in the world.
- **Where:** StarterPlayerScripts.StoreClient, SkinsPanel, StarterPlayerScripts.AuraStandClient, workspace.Gym.NorthStarStand, ServerStorage.Tools.BoardPlacer.
- **Checked:**
  - phone (UIScale 0.62) and PC (0.9) shots: `Research/offer_design_2026-12-07/ours/compare_auras_before_after_*.jpg` and v6_*.jpg;
  - stand shots: stand_*.jpg;
  - MapAudit clean apart from the old Xmas.FreeGift line.
- **Don't:**
  - no fake stock or timers;
  - the stand must stay clear of the Legend NPC visit spot (-8,-44);
  - perk pills use fitTag (whole words, smaller), never "...".

## 7 Dec worker plates: forged 100-240 plates in the 5-45 moulded style + BAR IS FULL only when the sleeve is full (saved v2970, NOT published)
- **Decision:** the 8 forged plates (100-240 LB) are moulded meshes like the 5-45 bumpers, thicker and wider by weight, reflective metal, each with its band pattern (100 fleck, 120-160 swirl, 180-220 speckle, 240 camo), crisp 4K textures and 2x supersampled icons. BAR IS FULL now comes from the physical sleeve (sum of plate thickness vs Machines.SleeveRoom), never the weight ladder; the toast says "No room on the sleeve: tap REMOVE, then load heavier plates".
- **Reason:** owner: 100+ plates looked ugly and "sometimes i cant add more than 1 plate" / "BAR IS FULL when it only has 2 or 1 plate". Cause: PlateRack capped the total at Machines.LoadTier (last ladder step under bar + 2x8x heaviest plate); light machines' ladders end near 1.8x their top weight, so 2x100 (Flat Bench) or 1x240 (Squat, Deadlift) ran off it, 28 cases on 33 bar machines. MachineClient also clamped the view to the base ladder, so plates bounced back after 3 s.
- **Where:** Machines.LoadTier, PlateRack (change, snap), MachineClient maxView, PlateLook/PlateTiers/PlateArt, GymAssets.PlateMeshes/PlatePrints forged_<lb>. Art: `Art/Plates/` (plate_mesh_v2.py, plate_tex.py, plate_icons_v2.py, plate_lineup.py, forged_ids.json, patch_forged_plates.lua, patch_bar_full.lua).
- **Checked (Play, Studio):** Flat Bench: 5+140 then 6x100 loaded (8 per side, 1535 LB) before BAR IS FULL with the sleeve visibly full; REMOVE frees one slot and a 120 goes on; leave + re-enter, mixed 100/120/140 load fine; TOO HEAVY still shows on the card. Squat Rack: 5x140 loaded on top of the old plates before full (was full at 1x240). Lineup render: `Art/Plates/check/lineup_all_plates.png`.
- **Don't:** cap loading by the weight ladder again; lifting too much is TOO HEAVY, loading is only limited by the sleeve.

### 7 Dec ~07:20 UTC (worker: real-materials) VIP door pulls + the last old chrome / Reflectance in the gyms (saved v2971, NOT published)
- **Owner:** "the vip gym door handle is using the old shiny texture that i disagreed".
- **Decision:** the two VIP door handles (big blocks with GymArc_Chrome's baked bands) are now a real back-to-back ladder pull per side of the door join (`Town.VipGym.DoorPull` x2: a 3-stud round bar 0.14 thick on two 0.3-stud standoffs, both faces of the glass), GA_Chrome. Standoffs end on the glass faces and bars sit on the standoffs (nothing inside the glass, no flicker). Old blocks kept in `ServerStorage.Removed_7Dec`. Every other GymArc_Chrome part in Workspace (371: machine handles, horns, guide rods, sleeves, caps, runway bar) is now GA_Chrome (attribute OldChromeVariant). 223 leftover Reflectance metal parts in the gyms (foot plates, horns, hooks, caps, bolts, cables, stack blocks, mullions) moved to Metal + GA_Chrome / GA_BrushedMetal / GA_PaintedSteel (MP7_* undo attributes).
- **Reason:** the baked chrome bands and Part.Reflectance both show black-white stripes on blocks; the owner rejected that look. GA_Chrome is the PBR chrome already used on the bars.
- **Checked:** Edit, phone crops `Art/Materials/shots/vip_door_before.jpg`, `vip_door_after.jpg`, `vip_pull_close.jpg`, `starter_chrome_after.jpg`; console clean of new errors.
- **Not touched:** glass, Christmas decor (icicles, baubles), Street / Town props outside the gyms (cars live there), weight plates. GymArc_Chrome itself still exists in MaterialService (only the 2 removed blocks and an old ServerStorage script copy use it).
- **Don't:** put GymArc_Chrome or Reflectance back on any visible part.

### 7 Dec ~07:50 UTC (christmas-saturday) AuraVFX v6: every aura is real energy, not sticker discs (saved v2977, NOT published)
- **Owner:** "this looks so bad" (Candy Cane), "same with the snowflakes one too", "blood moon too, and every thing that look like those".
- **Decision:** `Shared.VFX.AuraVFX` was rewritten as v6, one shared builder for every aura, with richness levels.
  - **L1** (free Common / Uncommon / Rare):
    - body-glow PointLight;
    - rising spark streaks;
    - soft dots;
    - a small energy shell;
    - the theme icon only as tiny motes, mostly behind the body.
  - **L2** (free Epic / Legendary): L1 plus the full flame-loop shell behind the silhouette, and a dark smoke shell for Blood Moon, Void and Shadow.
  - **L3** (pass, limited, xmas, Mythic): L2 plus wisps and 2-3 **spiral ribbon Trails** orbiting from the knees to the shoulders. Paid now always looks richer than free.
  - **Event charms:** small low-poly 3D charms orbiting at different heights and tilts. They are cloned from the game's own Blender meshes (Giant Cane, peppermint, ice crystals), kept in `Shared.VFX.AuraCharms`.
    - Candy Cane: 2 canes and a peppermint, red / white **striped** ribbons, mint / white sparks.
    - Blizzard: 3 ice crystals and icy ribbons.
  - **Blizzard has its own look, "blizzard"** (`Config.Auras` LOOKS). It used to wear "frost", so the Uncommon Frost got Blizzard's tier.
  - The new textures are white and tinted in game: `ArtIds.AuraV6` (ribbon / spark / mote). Their source is in `Art/AuraV6/`.
  - North Star keeps its own NorthStarFX layers (`noRibbons`, `noFlare`).
- **Reason:** v5's main layer was the set's icon billboarded on a box surface, which reads as a band of stickers. The paid Aura Pack auras (Epic) got only that layer, while free Legendaries got flames. Study: [[2026-12-07 GYM ARC - Aura look study (v6, real energy not stickers)]].
- **Checked:** in Play, moving, with power 1 and particles live.
  - Every aura front and back, before | after: `Screenshots/2026-12-07 aura-v6/aura_v6_contact_sheet.jpg`.
  - Inferno | Candy Cane | Blizzard front / back / 3/4 at the player camera (FOV 70) on a gym-grey background: `inferno_candy_blizzard_*.jpg`.
  - 0 console errors.
- **Tuning lessons from the loop:**
  - Ribbons with 1.25 turns and 0.28*s width made a flat sash across the chest. Now 0.9 turns, 0.13*s width, starting above the knees.
  - Long sparks read as white scratches. Now Squash -1.2, Brightness 1.3.
  - A theme mote on the chest read as a sticker again, so motes get a ZOffset that keeps them behind the body.
  - Body glow at 4 washed the skin. Now 2.6 / 2 / 1.6.
- **Not done yet:** Store aura icons / portraits still show the v5 look (re-render with card.py / compose.py once the founder OKs v6). Phone-size Play check of v6.
- **Don't:**
  - Bring back billboarded theme icons as the main layer.
  - Let a paid aura get fewer layers than a free one.
  - Judge an aura from a still portrait.

## 7 Dec ~07:54 UTC (christmas-saturday) Christmas pills rebuilt as kit badges (v2978)
- **Decision:** AdventClient: the SATURDAY DROP flat Kit.Tag is now a red Christmas badge (Kit.RarityTag: lit top, lip, near-black edge, white stroked word, shine sweep) with a white gift icon; before the drop opens it reads a live countdown "NEW AURA IN 4d 16h", after it opens "SATURDAY DROP · SAT 12 DEC". The plain gold "NEXT DROP" words under the calendar page are a green badge "NEXT/FIRST DROP IN 4d 16h". The see-through canes pill with a thin gold ring is a green Kit.Badge. Helper `xmasBadge(text, color, icon, props, top)` + `satLeft(day)` in AdventClient.
- **Reason:** owner: "these look very bad" (flat pills); asked for kit look, Christmas colour, icon, countdown, shine.
- **Where:** StarterPlayerScripts.AdventClient (havePill, xmasBadge/satLeft after ironPanel, dateTag, slipBadge, paintSaturday). Screenshots `GYM ARC/Screenshots/2026-12-07 christmas-pills/`.
- **Checked:** Play, phone layout 844x390: badges sit next to the EPIC kit tag and read as the same family. Shine is off under Reduced Motion (test account has it on). Countdown refreshes every 30 s while the tab is open.
- **Don't:** go back to Kit.Tag tints for event pills; Kit.Tag itself is flat-pills' job.

## 7 Dec: loading-screen SKIP + height tag (owner: "skip button in loading screen looks placeholder"), saved v2979, NOT published
- **Decision:** SKIP is a real kit button: `Theme.Button("Quiet")`. It's built by the same builder as the Store's COACH DEX / PUMP SHOP buttons:
  - blue jelly face with the painted gloss and shade art;
  - dark outline;
  - chunky white word with a stroke;
  - hover 1.04 / press 0.96 and the kit click (BindPress).
  - Size 112x44 layout units: a thumb target.
  - It sits in the top-right column inside the safe padding.
  **Reason:** the old one was a coded TextButton restyled by `SetChrome`. The chrome Quiet path is a flat gradient with no gloss art, no press feedback and no sound.
  **Where:** LoadingScreen, the `task.delay(TIMING.Skip ...)` block plus `onSkip()`. SKIP waits up to 4 s for Theme to replicate. Only if Theme never comes does it show the old stand-in (with a warn).
  **Don't:** give SKIP the CTA shine streak or a gold/red style: it must stay secondary to the red PLAY.
- **Decision:** the height tag (7'0") is part of the gauge:
  - the same gold metal face as the fill;
  - the kit's 2 px near-black outline, 6 px corners, dark words;
  - the pointer is an outlined gold square drawn BEHIND the face as a sibling (with Sibling z-order a child always draws over its parent);
  - the pointer is clamped 18 px in from the plate's ends.
  **Reason:** the navy chip with a thin gold ring and a solid diamond poking out of its corner read as a placeholder.
- **Checked:** the rest of the loading-screen controls:
  - The status line, %, ruler marks, tagline and tip are words with solid outlines (heavy italic since v2938), so no plate is needed.
  - The bar is already the Kit.Bar look (v2935).
  - The HALL OF FAME badge is a flat gold pill, but it is off (Config switch). If it comes back, use Kit.Tag (flat-pills worker).
- **Checked:**
  - Play at 844x390, 896x414 and 1920x1080 (emulated), and the PC viewport.
  - SKIP has `Press` bound. 0 errors.
  - Sheet: `Research/loading_study_2026-12-07/skip_compare_v2979.jpg` (before / after / Store buttons). Screenshots: `skip_v2979_*.jpg`.

## 7 Dec ~08:40 UTC (payer-conversion) Robux skins get PERKS while worn + SKINS tab in the Store (saved v2985, NOT published)
- **Decision:** each Robux alter skin gives one real perk, only while it is the worn skin (one skin at a time):

  | Skin | Price (config / live) | Perk |
  |---|---|---|
  | Inferno | 149 / 135 | +10% EXP |
  | Frostbite | 149 / 135 | +10% Coins |
  | Patina | 199 / 180 | +15% Coins |
  | Zombie (Halloween only) | 199 | +15% EXP |
  | Black Marble | 249 / 225 | +15% EXP, +10% Auto Rep |
  | Rose Gold | 299 | +12% EXP, Coins, Auto Rep |

  Earned skins (Olympian, Gingerbread, Frost Titan) get no perk. Auras unchanged (Aura Pack auras + VIP Royal already have perks; North Star = north-star worker).
- **Reason:** owner: "for the skins too, we should make some have PERKS" / "players wont buy if its look only". Rose Gold sold 8 in 7 days from a hidden tab, so the skins sell already; a perk gives the buy a reason and the Store tab makes them visible. Bigger price/rarity = bigger perk; different stats so a 2nd skin has a reason. Small next to the passes (2X EXP +100%, PUMPED +15% always on, North Star): a skin never beats a pass. Sim (`Calc/revenue/skin_perks_sim.*`): every case within noise (today +0..-10%, peak +0..+1.5%); the sim can't see a perk's appeal, so this rests on the owner's direction + real sales.
- **Stacking:** only the worn skin counts (BoostService source "Skin", replaced on every swap). Skin + aura + lift-FX set are different slots and add up (boosts are additive). There is NO gains cap (Gains.Cap() = math.huge since 29 Oct), so the limit is the design itself: top skin perk +15%.
- **Where:** Config/Alters `SkinPerks`, `VariantPerk(id, key)` (sets `variant.perk`, `variant.bonus` = text); BodyService.PublishData sets player attribute "SkinPerk" + BoostService "Skin" {gains, coins, repSpeed}. Store SKINS tab (store-design v2969) turns on because SkinPerks exists and reads `SkinPerks[id].text`. Patch: `Monetization/patches/2026-12-07 skin perks.lua`.
- **Checked (Play):** Rose Gold bought (TestReceipt) → Alter_RoseGold, SkinPerk=RoseGold; swap to Inferno → GainsBoost -0.02, CoinsBoost -0.12; unwear → SkinPerk nil, GainsBoost -0.10; re-wear works. Store SKINS tab shows 5 skins with "WHILE WORN" + perk pills, the detail panel "+10% EXP while you wear it." The 2 test skins written to the owner's real save (Studio Play saves to GymArcDataStoreV1!) were removed again from the DataStore.
- **Don't:** don't give earned/event skins a perk (they're the free chase); don't make a skin perk bigger than PUMPED's always-on +15%; don't let two skins count at once. Test skin buys in Studio with `FreshPlayer` on, or they land in the real save.

## 7 Dec store-design v8: real stock bar, live countdown, short chips (saved v2990, NOT published)
- **Decision:** the North Star stock line is the kit's Kit.Bar, filled by the live count. "ON SALE UNTIL 7 JAN" is now a live countdown to the real endsAt ("ENDS IN 30D 14H"; under a day it reads h:mm:ss). Perk chips stay Kit.Tag, with number + one word (+10% SPURT, +20% PRIZES, +10% ALL STATS). The tab row shrinks to end before the coin counter now that SKINS is on (5 tabs). The world stand plays a NorthStarFX Burst every 6 s.
- **Reason:** the owner said the chips and the strip "look placeholder". Kit.Tag is kept so the flat-pills rebuild lands on these chips too. With SKINS on, COINS was hidden under the coin counter.
- **Where:** StoreClient (patch_store_v8.lua, v8b), AuraStandClient.
- **Checked:** PC and phone shots: Research/offer_design_2026-12-07/ours/v8_*.jpg. Console clean.
- **Don't:** never a fake timer. The countdown reads Config.Limiteds endsAt only.

## 7 Dec flat-pills: Kit.Tag is a colour plate with a stat icon (saved v2992, NOT published)
- **Decision:** `Kit.Tag` (every chip/tag that uses it) is now a full-colour plate: lit top, inner rim, dark lip, a stat icon picked by keyword (EXP biceps, COINS coin, SPURT arrow, PRIZES trophy, ALL STATS sparkles), the number big and the word small. Reward chips are yellow with dark ink. A caller with little room sets `tag:SetAttribute("MaxWidth", px)`; the tag shrinks 2 steps, then drops the icon, then shrinks more. North Star perks go two per row when three would be under 76 px each. Stock bar text 12 -> 15. Trainer expand image falls back to the icon when `art` is "".
- **Reason:** owner: the flat dark pills "look very bad" and "look placeholder"; on a phone the North Star chips fell to 9 px.
- **Where:** `Shared.UI.Kit` (Kit.Tag, Kit.SetTagColor), `StoreClient` (fitTag, showpiece), `PlateRack` (need tag), `TrainersPanel` (heroArt).
- **Checked:** Play at phone 844x390 and 874x402 and at 1920x1080: chips on one line, no overlap, North Star numbers ~14 px on phone; Viktor Steel expand shows a picture.
- **Don't:** never set a Kit.Tag's colour by painting its fill or word; use `Kit.SetTagColor`. Don't force a fixed width + TextScaled on a tag; set MaxWidth.

## 7 Dec lift-fx: LIFT FX sets (exclusive Blender lifting VFX with a real perk) — DESIGN, NOT ON SALE
- **SUPERSEDED 7 Dec (owner correction, see "LIFT EFFECT KITS" below): never sold as passes; the sets became lift-effect kits of LIMITED auras.**
- **Decision:** 5 permanent passes that replace the lift effects while EQUIPPED (one at a time): FROST SHATTER 149, INFERNO STOMP 299, THUNDER SLAM 449, GALAXY RIFT 699, GOLD TITAN 999. Each = heavy/CRITICAL drive aura + CRITICAL ring, floor mark, erupting spikes (Thunder: bolts), debris + a set-done emblem over the head + a small rep pop (yours only). Perk = CRITICAL chance 11.25 / 13.6 / 15.9 / 17.7 / 20% (base 8.3%; crit = x3 EXP), set from the average EXP gain the card shows: +5 / +9 / +13 / +16 / +20% (founder 7 Dec: the 149 floor at +3% was too small; say the boost in plain words, big number). Bursts: spikes knee-to-waist high, gone by ~0.4 s, crit aura shells at alpha 0.55 so the lifter stays readable (founder: never hide the face longer than a flash).
- **Reason:** owner idea 7 Dec ("exclusive vfx change these lifting vfx ... more 3d modeled vfx in blender"). Study: the "I hit hard" effect is what sells (Blade Ball explosions, RIVALS finishers), gym-genre cosmetics sell with a training bonus, look-only does not (owner rule). Crit chance is a separate axis from the EXP% items (PUMPED, 2x EXP, auras, North Star) so it can't stack into silly numbers, and it shows the bought effect more often. Sim (liftfx_sim.py): ladder 149-999 = +21% today / +7% at the ad peak (wide ranges); buried in the Store = no gain at the peak, so reach (Store tab + preview + others seeing it) matters.
- **Where:** vault `Art/LiftFX/` (build_liftfx_sets.py, render_moments.py, sheet/, gate/, LiftFX_v3.luau, Config_LiftFX.luau, LiftFXService.server.luau, ids.json), study `Research/2026-12-07 Lift FX sets study and design.md`, sim `Calc/revenue/liftfx_sim.py`.
- **Don't:** put spikes between the camera and the lifter; let others' set effects stack (cap 4, 70 studs); sell it look-only; equip two sets.
- **Meshes v4 (owner correction 7 Dec: "did u even use the roblox-3d-model-from-sheet skill"):** v1-v3 were procedural from ONE overview sheet. v4 follows the skill strictly: one ChatGPT exploded sheet per set (`sheet/<set>_exploded.png`, a TOP + SIDE panel per piece), `sheet/build_spec.json` from its info boxes, `trace_sheets.py` silhouettes (+ the hero crest per crown, columns read off gridded crops), `build_liftfx_v4.py`, gates `gate/v4/` (SHEET|RENDER IoU, `GATE.md`) and the 3/4 look grid `gate/v4/look_all.png`. Floor/Spike/Bit/Emblem IoU 0.94-0.999; Ring/Aura = faceted 16-side band + traced crest blades, judged by the look check (the sheet's cheated perspective caps their ortho IoU at ~0.7; hull, radial and tiara builds were tried and rejected). 30 pieces, 15.8k tris. Open Cloud Model 98001459720976 (group). Not yet in the place (Studio lock queue).

## 7 Dec lift-fx: LIFT EFFECT KITS for LIMITED auras (owner correction)
- **Decision:** no separately sold LIFT FX sets (no 5 passes, no LIFT FX Store tab, no CRITICAL-chance ladder). Every LIMITED-stock aura comes with its own custom Blender lift effects (rep pop, heavy-lift aura, CRITICAL ground shockwave + spikes + debris, set-done burst) that play while that aura is worn. The perk stays on the aura itself. Kit chosen from the worn aura (player attribute `Aura`) -> `Config.Auras.ById[id].liftfx`, fallback `Config.LiftFX.ByAura`. North Star first: kit "NorthStar", Christmas colours (owner 7 Dec; red D7263D, evergreen 0B5A2B, snow F4FBFF, gold FFC94D, same as the aura): 4-star-crest ring in red with a flat gold core, green floor glow, red spikes, gold star sparks, red shell + green inner shell, gold star burst. Ready kits for the next limiteds: Frost, Inferno, Thunder, Galaxy, Gold (themes in `Config.LiftFX.Sets`, meshes in `GymAssets.LiftFXSets`; wire one with `liftfx = "<kit>"` on the aura).
- **Reason:** owner 7 Dec: "wait no u got the wrong idea. i meant like for limited stock auras, there will be custom vfx effects". Custom lift effects are what make a limited worth buying; a separate crit product would split the offer and stack perks.
- **Where:** vault `Art/LiftFX/` (Config_LiftFX.luau, LiftFX_v3.luau = `Shared.VFX.LiftFX` with `Piece`/`Tint` kit lookup, make_install.py -> install.luau, swap_v4.luau); meshes Model 98001459720976. Install = Config.LiftFX + LiftFX module + MachineClient rep-pop hook + v4 mesh swap. No MachineService crit change, no passes, no LiftFXService.
- **Don't:** sell lift effects on their own; let a kit change EXP, coins or crit; give a NON-limited aura a kit.


## 7 Dec north-star v3: North Star = one whole Blender-MESH aura + its lift kit (saved v2996, NOT published)
- **Decision:** North Star is ONE aura built only from low-poly Blender meshes (NorthStarFX v3: ice star + gold sun circling each other on a tilted, drawn path round the head, comet tails, 2 crystal flame shells, ground sigil, a collide burst every 9 s). AuraClient and the North Star stand build NorthStarFX INSTEAD of AuraVFX (AuraVFX only if the mesh set is missing). The lift-fx kit is installed (Config.LiftFX, LiftFX v3, 30 v4 meshes, rep pop in MachineClient) and wired with `liftfx = "NorthStar"`. Store: perk text gets "Lift FX" (4th chip, dumbbell icon in Kit TAG_ICONS) and the detail line "Custom lifting effects only on North Star".
- **Reason:** owner: "the vfx sucks. we gotta make all vfx in blender", "it look just like a part floating", and rated the Blender lift VFX meshes "the best one in game". Play check: head-sized stars read as fists on big avatars, so head pieces now also scale with body height (k = max(head/1.2, height/5 x 0.85)), stars x1.7, path ring 3x thicker.
- **Where:** ReplicatedStorage.Shared.VFX.NorthStarFX (vault Art/NorthStar/NorthStarFX.luau), GymAssets.NorthStarVFX (model 130638755999935), AuraClient refresh(), AuraStandClient add(), Config.Auras (liftfx + Perks text), StoreClient limited lines, UI.Kit TAG_ICONS; MachineClient (236 K chars: edited via ScriptEditorService, `.Source =` refuses over 200 K).
- **Checked (Play, simulated grant = attributes only, no purchase):** orbit + pair + path + tails + shells + sigil + burst (video play/ns_v3_idle_burst_small.mp4), Reduced Motion on: stars still move, no burst in 12 s; lift kit: Rep / crit Drive / Critical / Steam all spawn the NorthStar pieces (play/ns_v3_liftkit_crit*); stand mannequin wears the mesh aura; Store card 4 chips 2x2 + real 500/500. NOT checked: a phone-size screen (no device emulator over MCP); phones use the same reduced path as others' auras (31 pieces, verified on the stand).
- **Don't:** layer AuraVFX particles back under North Star; set long scripts with `.Source =` (use ScriptEditorService:UpdateSourceAsync).

## 7 Dec - store-design v9: aura cards = anime art, painted rarity frames, words under the art (saved v2998)
- **Decision:** Store AURAS cards show a ChatGPT anime illustration per aura (Art/AuraAnime) clipped to the card; painted 9-slice rarity frames + slanted badges (Art/RarityFrames: Epic violet, Legendary gold, Limited Christmas red/evergreen/gold); names in Montserrat Heavy Italic with a white-to-rarity gradient, ink outline and a depth copy. Name + price sit on their own dark plate UNDER the art; grid cards drop the perk chip (it shows on the hero panel when tapped); on phone the North Star feature card folds its 4 perk chips the same way (stock bar + countdown stay).
- **Reason:** owner: "THE LIMITED, the rarities frames and all the fonts look so basic. and the pictures dont look good ... anime artist-made pictures"; "i dont like how 50% of the aura icon is covered by texts". With chip + name + price the 89x142 grid card kept only ~45% for art; now ~60-65%.
- **Where:** StoreClient do-block before openAura (wraps ironLayout/ironState); patches Art/StorePasses/patch_store_v9_cards.lua, v9b, v9c. Asset ids in Art/AuraAnime/ids.json (group 33151111).
- **Checked:** Play PC 1920 + phone emulation (Group UIScale 0.62, 760x342): Screenshots/store_v9_2026-12-07 (before/after). PASSES and SKINS: no words over art.
- **Don't:** put the perk chip or name back over the art; re-enable card.border on aura cards (the v6 Heartbeat pulses it; v9 disables it).

## 7 Dec - store-design v9d-f: boosts back on every aura card, AURA BOOSTS panel (saved v2999)
- **Decision:** every aura card shows its boost chip between name and price (phone cards: art + boost + price, the name shows on tap); OWNED sits inside the frame's top-right like LIMITED, rarity badge under it; the left panel with nothing tapped is "AURA BOOSTS": every aura on screen with its boost at 14 px (owned = green), YOU OWN counts the cards shown.
- **Reason:** founder review: "every paid aura must show its boost (that's what sells)", AURA INFO was dead space with 11 px text, OWNED sat over the frame.
- **Where:** StoreClient v9 dress() + a refresh wrapper before openAura; Art/StorePasses/patch_store_v9d.lua, patch_store_v9ef.lua.
- **Checked:** Play PC 1920 + phone emulation, Screenshots/store_v9_2026-12-07/after_v9d_*.jpg. LIFT FX chip is real: Config.Auras.NorthStar.liftfx = NorthStar, Config.LiftFX.Sets.NorthStar exists (borrowed Galaxy/Frost meshes), MachineClient plays it.
- **Don't:** use UITextSizeConstraint for a minimum text size (it counts screen px, not UIScale'd px).

## 7 Dec north-star: North Star in CHRISTMAS colours (saved v3000, NOT published)
- **Decision:** the North Star is the gold tree-top star with a red gem. The second star is a red sun with a snow-white core. Path ring and sigil are evergreen; shells are red (outer) and green (inner); tails are red and green; the burst has gold + red shards and snow-white blades; hand trails go snow to red to green. The lift kit uses the same palette (c1 F4FBFF, c2 D7263D, c3 0B5A2B; gold core/bits/emblem, green floor and inner shell; lift-fx 64711756, applied as its diffs in this hold, plus the flat ring core). Meshes unchanged.
- **Reason:** owner: "the north star aura rn dont have christmas theme colors"; it is the Christmas limited (until 7 Jan).
- **Where:** NorthStarFX (vault Art/NorthStar/xmas_recolour.py -> NorthStarFX.luau + patch_xmas.lua), Config.LiftFX, Shared.VFX.LiftFX.
- **Checked (Play, attributes-only grant):** front/back/3-4 before vs after: Art/NorthStar/play/ns_xmas_before_after.jpg; lift kit crit in red + green: play/ns_xmas_kit_crit.jpg.
- **Don't:** bring back ice-blue on North Star. The Store card art/icon is with store-design (v9 card art pass).

## 7 Dec flat-pills round 2: trainer renders, B pills, EXP icon, 14 px perk chips (saved v3004)
- **Decision:** the 15 trainers without art (Solar, 5 PL, 5 GE, 4 HF) get full-body renders made in-game: FrontDoubleBiceps pose, MuscleRig dress, a camera with FOV 20, black and white backdrops, then a difference matte. The 12 hand-built pills are Kit.Tag / Kit.Badge plates. The EXP pill has the biceps icon. Store perk chips are 17/16 px with one short word and an icon per word; on narrow cards the word drops and the icon + number stay.
- **Reason:** founder: the expand view must match the Starter ones, not an icon; the B pills still looked placeholder; chips must be at least 14 px on a phone ("drop the icon, use one short word, or full card width"). The longest chip (+10% STAMINA, 109 units) can't fit a phone card (85 units), so it keeps icon + number.
- **Where:** Config.Trainers Portraits `art` (PNGs in Art/TrainerRenders/). Kit.Tag has `minWord`, `dropWord` and `icons` options. StoreClient has the PERK_ICONS and SHORT words. TitlesClient, AltersPanel, TrainerClient, StarterPackClient, HallChoiceClient, TrainersPanel, TrainerTile, TopBarClient.
- **Checked:** Play: all 15 art ids load (GetAssetFetchStatus Success); TrainerPortrait.Art shows them beside ShadeCoach (Starter). Chips tested at phone scale with card widths 97 and 130 (Screenshots/2026-12-07 flat-pills/round2-*).
- **Don't:** re-render with a black capture before the textures load (PreloadAsync + wait, or capture white first); use `minNumber` alone for 14 px (the word stayed 11).


## 7 Dec creator-hub-ids: 11 new Creator Hub ids wired + CREATE CREW = 99 Robux (saved v3007, NOT published)
- **Decision:** the 11 ids are in `Config.Monetization`: VIP + 2X Coins pass 2109704809; Huge Coins 3741030429; daily deals Gym Rat Day 3741030522, Titan Day 3741030546, Power Day 3741030630, Stamina Day 3741030667; gifts Pumped 3741030752, 2x Coins 3741030779, 2x EXP 3741030851, Auto Rep 3741030873, VIP 3741030897. All have the v2 icons. Owner: "lets make create crew cost 99 robux": new dev product **Create Crew 3741042787** (99, managed pricing OFF, own v2 icon). CREATE in the Crew window is the green Store-style buy button "CREATE [robux] 99"; JOIN stays free and existing crews stay. The name and tag are checked, filtered and claimed BEFORE the prompt; the crew is made in ProcessReceipt (`CrewService.GrantCreate`). With no pending create, or if the write fails, the player keeps a create credit (`data.crewCredits`; the button says "CREATE · FREE"). Coach Dex's Crew tour now points at TOP CREWS: "Join a crew for free in TOP CREWS."; the Crew tile tease says "Join a crew".
- **Reason:** the owner's price decision; a paid create must never fail on a bad name or lose Robux; new players are pointed at the free way in.
- **Where:** `Config.Monetization` (ids + `CreateCrew` with `crewCreate = true`), `Server.CrewService` (finishCreate, pending, GrantCreate, prompt-closed and leave cleanup, `info.createCredit`), `Server.MonetizationService.grantProduct` (1 line), `CrewClient` (price button + "Joining a crew is free" line), `Config.Guides` (Crew tour + tease). Plan: `Monetization/patches/2026-12-07 create crew 99/README.md`.
- **Checked (Studio Play, v3007):** all 11 ids + CreateCrew load; Store shows VIP + 2X COINS 297 "Separately 405", HUGE COINS 630, the 4 deal cards (today Power Day 90, "DAILY DEAL" ribbon); TestGrantPass VIP hides the VIP + 2X Coins card (VIP shows OWNED); GIFT opens the gift picker; a test receipt for Create Crew with nothing pending gives the credit ("Your crew create is saved: your next CREATE is free.", button "CREATE · FREE"); Dex tour shows the new line on TOP CREWS; 0 errors. Studio prices are regional (99 shows as 90). NOT checked in Studio: the pending -> crew made path (Studio players are a test session, crews can't be made there by design). Check it once live with a real 99 buy.
- **Don't:** create the crew before the receipt; prompt before the name is validated; let a failed create keep the Robux without a credit; push the paid CREATE in the tutorial.

## 7 Dec lift-fx: FROST TITAN skin gets its own 3D VFX (owner: "frost titan needs 3d vfx")
- **Decision:** the Frost Titan skin wears always-on Blender-mesh VFX: 6 orbiting ice shards (hip to chest, never the face; 3 on others/phones), a frost crust ring that spreads when you stand still and pulls back when you walk, 3 crystal clusters, 4 rising flakes, a breath puff forward-and-down from the mouth and off the shoulders, a cyan rim (Highlight on you + the statue, PointLight on others). Lift effects: Config.LiftFX kit FrostTitan (Frost Shatter in the skin colours) chosen by the worn SKIN (BySkin, ForPlayer: aura kit first, else skin kit). The Winter Yard statue shows the same FX.
- **Reason:** owner ask; the skin is the Christmas grind showpiece (750 canes / Advent day 24) and needs a look worth grinding for, in the owner's favourite style (low-poly mesh VFX, like North Star).
- **Where:** vault Art/FrostTitanVFX (sheet, build_spec, trace_ft, build_ft_vfx, gates, install_ft.luau, play/ screenshots); mesh model 135789803341988 -> ReplicatedStorage.GymAssets.FrostTitanVFX; Shared.VFX.FrostTitanFX; StarterPlayerScripts.FrostTitanClient; Shared.Config.LiftFX + VFX.LiftFX setFor. Saved v3011 (not published).
- **Checked:** Play 7 Dec on a player + the statue (side/back) + a CRITICAL (kit = FrostTitan). Glass pieces read as flat white blobs in Play -> flat SmoothPlastic ice blues; ForceField mist read as a dark smoke ball -> white SmoothPlastic. Reduced Motion (half speed, no breath) and the LOD cap (others: full for the nearest 1 phone / 3 PC within 45 studs, ring+3 shards to 90, none beyond; off with Others' Auras Off / Low Graphics / quality <= 3) are code-checked, not filmed.
- **Don't:** use Glass or ForceField for these small toon pieces; put anything at face height; let the statue client wait less than its streamed root part (it streams in after the model). The skin art (Rewards card / day 24) is unchanged: the body look did not change.

## 7 Dec north-star stand v2: moved to the entrance hall, Blender stand, full board, outdoor snow (saved v3014, NOT published)
- **Decision:** `Gym.NorthStarStand` moved from the main floor (5, -53) to the entrance hall at (-8.5, -7.2), facing -Z (into the hall, toward the spawn). That is the owner's spot where the Progress Mirror was: right of the gym door, between the door plant and the lockers, back to the front wall.
- **Stand mesh:** the plinth and sign are one Blender low-poly mesh, asset 129915076834337. 22 MeshParts, 2,112 tris.
  - Built strictly per roblox-3d-model-from-sheet: sheet (ChatGPT; Gemini failed twice), exploded parts, `build_stand_mesh.py`, front IoU 0.856 in the sheet pose.
  - Parts: navy base with a gold band, evergreen drum with red diagonal panels and gold corner posts, snow top disc, Neon light ring, modelled NORTH STAR + LIMITED letters on a plaque, gold star emblem with a red gem, sign with gold frame, posts, crossbar, star crest and pine/berry corners.
- **Sign above the head:** the sign is scaled 1.25 and raised so its bottom is at 11.2 studs. The tallest test avatar with antlers reaches 10.6, the ceiling is 16 and the crest top is 14.9.
- **Board:** the gold mesh frame is the only frame (Frame image hidden, `HasOwnFrame`). It shows LIMITED AURA, NORTH STAR, 4 perk chips via `Kit.Tag` (+100% EXP, 2X COINS, STARLIGHT, LIFT FX; gold/gold/evergreen/red), the live stock bar, "ENDS IN 30D 12H" (server time, ticks every 30 s; "ALL N CLAIMED" when sold out, "NO LONGER FOR SALE" after the end) and STORE > AURAS.
- **Reason:** the owner's words: "should go to there", "why is the podium so ugly. u should model it /roblox-3d-model-from-sheet", and the board was empty. The empty board and bacon mannequin were the **Edit view**: AuraStandClient only fills the board and swaps in your avatar in Play (checked: in Play it worked before the change too). Edit now shows the static words.
- **Where:**
  - `StarterPlayerScripts.AuraStandClient` v2 (chips, countdown, no double Destroy of the NorthStarFX handle);
  - `workspace.Gym.NorthStarStand` (Plinth = mesh + PromptAnchor with SeePrompt; NorthStarSign = mesh + transparent Panel with SignGui);
  - vault `Art/NorthStarStand/` (sheet, build script, glb, gate, install_v2.luau, play/ shots).
- **Gotcha:** the glb imported with an 8.4 deg yaw. The flat screen was skewed against the mesh board, which hid the left half of the text. Fixed by measuring the yaw (TopDisc -> Lettering) and rotating back. Do this check after every glb import.
- **Checked:**
  - Play: board readable, your avatar + North Star FX on the disc;
  - door path clear (x -5..5);
  - top-down: no overlap with the plant or lockers;
  - real-geometry overlap clean;
  - MapAudit: only 2 garland lines, which are part-box vs part-box (`AuditNote` on the stand).
- **Outdoor snow (founder, owner: "there should be snow outside snowing"):** BlizzardClient's own camera emitter now also runs between blizzards. Soft round flakes in two sizes (size envelope), slow fall with a little wind, a 60x60 box above and ahead of the camera.
  - It is off when a ray up from the camera hits a roof (glass and invisible parts don't count), with a 1 s fade.
  - Only while `Advent.Active`.
  - Rate: 85 normal, 40 low graphics (quality 1-3), 30 Reduced Motion.
  - The blizzard storm look is unchanged (and still shows indoors, by design).
  - Checked: street shot = flakes, gym interior = emitter off.
- **Don't:**
  - put the board back at 6-8 studs (the avatar covers it);
  - add a second snow system (extend BlizzardClient);
  - judge the stand in Edit (the client fills it).

## 7 Dec lift-fx: Frost Titan review round 2 + WINTER YARD TREE 3D VFX (saved v3016, NOT published)
- **Decision (Frost):** founder review fixes. Crust = small pale-cyan see-through patch (T 0.4, 0.5 x body height) ringed by 6 small raised crystals, flush; it stays where you stood and fades over 3 s. Shards 1.3x with a faint cyan Neon shell. Breath = pale white-cyan Neon puffs, smaller (0.07 x H), T 0.78+, and ONLY when the camera is beside or behind the face (dot > 0.45 = in front: no puff), because from the front any puff read as a grey disc on the dark shirt.
- **Decision (tree):** the Winter Yard tree gets low-poly Blender VFX (asset 137361489261199, 6 meshes, 1,156 tris): star halo + rays turning opposite ways with a pulse and a PointLight, Neon glow shells on the star, 85 glowing bulbs on the real light spots with a warm-white/red/gold chase (3 PointLights on the trunk, 1 on low-end), bauble sheen + sparkle pops, sparkles and flakes spiralling up to the star, a soft gold ground ring, all brighter at night (DayNight.NightAmount). Halo/rays are softer by day (they washed the star out).
- **Reduce Motion bug (both):** the game's setting key is `reduceMotion` and every script reads it via `Theme.ReducedMotion()`; my first version checked `settings.reducedMotion` and never turned on. Both now call Theme.ReducedMotion (also honours Roblox's own setting).
- **Reason:** founder review + owner ask "the tree should have 3d vfx and glow too".
- **Where:** vault Art/FrostTitanVFX, Art/TreeVFX (sheet, spec, trace, build, gates, install_tx.luau, play/ before/after); Shared.VFX.FrostTitanFX; StarterPlayerScripts.TreeFXClient; Shared.Config.TreePoints; ReplicatedStorage.GymAssets.TreeVFX.
- **Checked (Play 7 Dec):** Frost front indoor/outdoor, crust walk-off fade (gone by ~2.3 s), no puff from the front, 6 fake wearers (TestFrostWearers) render, low-end (TestLowEnd: 3 shards, 1 tree light), Reduce Motion via the real SetSettings remote (tree halo 20 -> 10 deg/s, bulbs stop chasing, no breath). Tree day spawn/close, night spawn. Phone viewport not filmed (Studio window stays PC size); phone = the low-end tier.
- **Don't:** read settings directly for Reduce Motion (use Theme.ReducedMotion); put breath puffs in the front view; make the star halo opaque by day.

## 7 Dec north-star stand v3: founder's 4 fixes (saved v3018, NOT published)
- **Decision:** (1) sign posts/frame remodelled in the same Blender piece: navy octagon columns with gold collars and a stepped gold foot, pine sprigs + berries on the post tops, a pine garland swag under the board, an evergreen trim ring inside the gold frame (`Art/NorthStarStand/build_stand_mesh.py -- signonly`, asset 87192597629074). (2) board re-laid to fill it: LIMITED AURA and STORE > AURAS share the top line, big NORTH STAR, the 4 chips in a 2x2 grid (39 px tall, was 29 and overflowing at one row), the stock bar, a big gold Heavy ENDS IN countdown. `AuraStandClient` reads a `Rows` attribute on the Chips frame. (3) star B is a true 3D faceted mesh sun (white icosphere core + 12 long and 20 short red spikes, `Art/NorthStar/build_sun3d.py`, asset 136929387453277, in `GymAssets.NorthStarVFX` as NS_Sun3DCore/NS_Sun3DRays) that tumbles; the red glow sprite behind it is gone. (4) calm snow uses a crisp flake image (`Art/Snow/snowflake_crisp.png`, image 95220237316304), Size 0.25 +/- 0.1, slight transparency 0.15-0.2, rate 85 (40 low graphics, 30 Reduced Motion); the spawn box turns with the view and starts ~4 studs ahead, so no flake crosses the lens as a giant blob.
- **Reason:** founder review of v2: plain block posts, tiny board text, a flat sun "sprite" disc, blurry snow blobs.
- **Where:** workspace.Gym.NorthStarStand.NorthStarSign; ReplicatedStorage.Shared.VFX.NorthStarFX (vault copy matches); StarterPlayerScripts.AuraStandClient + BlizzardClient.
- **Checked:** Play: board close + from the door (countdown reads), 3D sun close, street snow at 85 with Reduced Motion off, snow off in the hall; MapAudit only the old garland box-only lines (GetPartsInPart clean, AuditNote). Shots in `Art/NorthStarStand/play/` (v3_*, ba_*).
- **Don't:** use a Decal id as a particle Texture (it fails to load: upload as assetType Image). Don't make star B face the camera again.

## 7 Dec - store-design v9g: tapped aura shows anime art, SKINS cards fill with their texture (saved v3020)
- **Decision:** (1) the Store's left panel, when an aura is tapped, shows the aura's anime card art (rounded, rarity-coloured edge) instead of the old render; the stage under it hides and its 12 px go to the description, so the words read at about 14 px. (2) every SKINS card is now the skin's own texture across the whole card (darkened to 60%), a dark fade at the bottom, and the skin's round badge (VariantBadge: texture + emblem + ring) big at the top, about 56 px on phone (was about 14). On phone the name and WHILE WORN fold like the aura cards (the tapped panel says them). A perk chip longer than the card shrinks to fit it.
- **Reason:** founder pre-publish fixes: the tapped panel still showed the old portrait; the skin icons were tiny and long chips ran off the card.
- **Where:** StarterPlayerScripts.StoreClient, do-block "7 Dec v9g" (wraps paintHeroFor and ironLayout); patch `Art/StorePasses/patch_store_v9g.lua` (re-runnable).
- **Checked:** Play at phone size: SKINS tab and Auras > Inferno tapped. Shots in `Screenshots/store_fixes_2026-12-07/` (before_* / after_*).
- **Fix (v3023, founder):** the perk chip covered about a third of the phone badge; the badge is now sized to the room above the chip (no +10) and centred in it, so it is fully visible. Shot: after2_skins_phone_badge_clear.jpg.
- **Don't:** use a radial "glow" Frame with a UIGradient inside a card (UIGradient is linear: it draws a hard disc). Don't put the drawn emblem alone on the texture (it disappears); use the whole badge.

## 7 Dec north-star stand v4: moved to the owner's spot LEFT of the street doorway (saved v3021, NOT published)
- **Decision:** the stand (with all the v3 fixes) moves from x -8.5 (right of the doorway, by the lockers) to x 10.6, z -7.2: the bare brick between the doorway (frame edge x ~5.7) and the Muscle of the Day board (x 16.0), beside the REST IS PART OF THE PLAN poster, back to the wall, facing -Z into the hall. Same rotation, floor y 0.15.
- **Reason:** owner: "also its on the wrong side" (their first screenshot showed this stretch).
- **Checked:** doorway clear (stand x 7.1-13.8, door x -5.2..5.2); sign edge 13.8 vs poster 14.25, so the poster stays uncovered; centre 8.1 from the Muscle board, 14 from the Coach Dex booth; no overlaps (GetPartsInPart); MapAudit: only the hall garland box-only lines (AuditNote) + FreeGift UNREACHABLE at z -139 (not this change). Shots: play/v4_from_spawn, v4_front, v4_from_door, v4_topdown, ba_spot.
- **Don't:** go back to the lockers side.

## 7 Dec North Star stock 100 / ends Sat 19 Dec (OWNER's call; saved v3021)
- **Decision:** Config/Limiteds NorthStar stock 500 -> **100**, endsAt Advent.EndsAt (7 Jan) -> **1797638400 = Sat 19 Dec 00:00 UTC** (the drop-2 start). The founder proposed 25; the owner overruled: "WAIT WHAT 25 IS TOO LITTLE atleast 100". Text: "At most 100 will ever exist, and it is never sold again after 19 Dec"; Auras how = "LIMITED: max 100, until 19 Dec only".
- **Reason:** offer-design's Blade Ball study (Research/2026-12-07 Blade Ball limited stock study.md): at today's traffic the sim sells ~13 in 30 days, so "487/500 LEFT" would kill the FOMO. At 100, the ads must carry the sell-down.
- **Real stock:** LimitedService's record (DataStore, UpdateAsync) still wins and is never raised; NEW: a LOWER Config stock does apply to an existing record (`if item.stock < rec.stock then rec.stock = max(item.stock, rec.sold)`), so a record written at 500 drops to 100, never below what was sold. No restock; sold out shows SOLD OUT and stays; after 19 Dec it shows NO LONGER FOR SALE.
- **Checked (Play):** ReplicatedStorage Limited_NorthStar_Left 100 / Stock 100 / State on; stand board "100 / 100 LEFT" + "ENDS IN 11D 11H"; Store card "100 / 100 left".

## 7 Dec lift-fx: SKINS NEVER CARRY LIFT VFX, owner rule (saved v3022, NOT published)
- **Decision:** owner: "skins shouldnt have lifting vfx, auras can have lifting vfx". `Config.LiftFX.BySkin` is gone and `LiftFX.ForPlayer` returns ONLY the worn aura's kit (Config.Auras liftfx / ByAura). The Frost Titan skin keeps its body FX (shards, crust, breath, rim glow, statue: Shared.VFX.FrostTitanFX); that is the skin's look, not a lift effect. The `FrostTitan` kit stays in Config.LiftFX.Sets, unused, for a future frost AURA (drop 2, Frost King).
- **Also:** tree star rays 30% shorter/thinner (longest side 14 -> 10) and more see-through by day (founder: they read as a flat yellow burst bigger than the star).
- **Where:** Shared.Config.LiftFX, Shared.VFX.LiftFX (comment), Shared.VFX.FrostTitanFX (comment), StarterPlayerScripts.TreeFXClient; vault Art/LiftFX/Config_LiftFX.luau, LiftFX_v3.luau, Art/TreeVFX, Art/FrostTitanVFX.
- **Checked (Play):** Frost Titan skin with no aura / a normal aura (Royal): ForPlayer = nil, so the CRITICAL plays the default lift FX; with North Star: "NorthStar". Studio grep: no other skin -> liftfx link (BySkin was the only one). Shots: TreeVFX/play/after_close_v3_smaller_rays.jpg, FrostTitanVFX/play/review3_crit_skin_no_kit.jpg.
- **Don't:** give any skin (Alter) a lift kit; lift VFX belong to auras only.

## 7 Dec: limited drop 2 renamed Frost King -> ABSOLUTE ZERO
- **Decision:** the planned drop 2 limited aura (Sat 19 Dec -> Sat 2 Jan: ice aura + frost-crystal mantle + the ready Frost lift kit) is called **ABSOLUTE ZERO**, not Frost King (Glacier was tried first; owner: "it gotta sound tuff like north star").
- **Reason:** the owner mixed it up with the Frost Titan skin (750 candy canes, already in the game); the names were too close. "Blizzard" was avoided because of the Christmas Day blizzard event.
- **Where:** Research/2026-12-07 Blade Ball limited stock study.md (plan table). Nothing is built yet.
- **Don't:** give limiteds names that start like an existing item (Frost..., North...).

## 7 Dec: drop names MIDAS and WHITEOUT
- **Decision:** drop 3 (Sat 2 Jan, chrome plate wings + Gold lift kit) = **MIDAS** (was Gold Rush 2027). Drop 2's 299 mini (white/silver) = **WHITEOUT** (was Snow Angel).
- **Reason:** owner: limited names must "sound tuff like north star"; the owner OK'd both.
- **Where:** Research/2026-12-07 Blade Ball limited stock study.md. Nothing is built yet.

## 7 Dec: lesson, never pattern-scan every script's Source in one execute_luau
- **What happened:** at ~12:43 UTC the founder ran an execute_luau that ran `gmatch` with a `[^\n]*...[^\n]*` pattern over the Source of every ModuleScript in ReplicatedStorage, with no yields. Studio's main thread hung (all MCP calls time out, UI dead), which blocked every worker.
- **Don't:** run unbounded string scans over all sources in one call. Use the `script_grep` / `script_search` MCP tools, or yield (`task.wait()`) every ~50 scripts and use plain `find(..., true)`.
- **Recovery:** only the owner may end the hung Studio and reopen the place (rule: never open our own Studio). v3024 was saved before the hang.

## 7 Dec - store-design v10: Blade Ball buttons/labels build (saved v3030)
- **Decision:** Kit.Tag draws an outlined label (word in its colour + thick #101019 stroke, icon, no plate/edge/gloss) everywhere; opt back in with attribute Plate=true. New kit pieces Kit.Slab (15 deg striped slab: Gold/Green/Red/Navy/Grey) and Kit.SlantTag (LIMITED / NEW!). Store aura cards: art fills the card, thin rarity edge + soft glow (Theme glow image 81131895241307), name + ONE gold boost line, kit Go price bar with stripes, OWNED = dim art + green word. North Star feature card: red LIMITED tag, live timer box, NORTH STAR, CUSTOM LIFT VFX, +100% EXP · 2X COINS, real 100 / 100 LEFT + thin bar, gold "Buy R$ 799" slab (fires LimitedBuy directly) + green TRY; shine sweep + art breathing every 3.2 s, off with Reduced Motion. AURA BOOSTS row: LIFT VFX + 100% EXP. Board face (AuraStandClient face10): LIMITED AURA red tag, NORTH STAR, CUSTOM LIFT VFX, perks line, count, thin bar, ENDS IN gold; chips gone.
- **Reason:** owner rejected the chip plates and shop buttons ("learn from blade ball"); founder: the lift VFX is why people buy North Star.
- **Where:** Kit (v10 label / v10 slab blocks), StoreClient "do -- (7 Dec v10", AuraStandClient "(v10 face)". Vault: Art/StorePasses/patch_kit_v10.lua, patch_store_v10.lua; shots Screenshots/store_v10_2026-12-07 (before_target_after.jpg, after_board.jpg, try_northstar_liftvfx.mp4, try_frames.jpg).
- **Checked:** Play PC + phone emulation (Group UIScale 0.62, 760x342): every card word whole, phone boost/count 14+ px; TRY plays NorthStar kit (Galaxy_Ring/Floor/Bit/Emblem, Frost_Spike/Aura spawn) with the north_star aura try-on and returns to the Store on North Star. Compile 0 fails.
- **Not done / Don't:** no Gift tile on the North Star card: limited items have no gift product or server gift path (adding one is server work, not a fake button). The tapped hero panel's buy button is still the kit green button. During TRY a few HUD bits (top bar, hotbar) stay visible. Don't make a raw TextLabel in the Store: use Kit.Text + Kit.Fit or the text pass re-fonts/wraps it. Don't put overlays straight into a Kit button (its UIListLayout moves them): use a Folder.

## 7 Dec christmas-saturday: Blizzard Crown 3,000 -> 5,000 Candy Canes (founder OK, saved v3031, NOT published)
- **Decision:** the Blizzard Climb's top step, the Blizzard Crown, costs 5,000 canes (was 3,000). Nothing else changes: shop 40 / 200 / 750, Frost Scarf 400, Blizzard Aura 1,500, Candy Cane Aura 800, packs and the earn rate stay. Players who already bought the Crown keep it (the unlock is saved; nothing is taken back).
- **Reason:** the cane economy check ([[2026-12-07 Candy cane economy check]]) showed a grinder (2 h a day) owned every item by 14 Dec, with 3+ weeks of the event left and ~19,000 spare canes. At 5,000 a grinder finishes ~17-20 Dec, and a regular (40 min a day) gets it in the last days (~3 Jan) as a real stretch. One number, because the live shop prices are what kids are already saving toward.
- **Where:** `Config.Advent.Climb` BlizzardCrown price (+ a comment); `Config.Seasonal` Crown "how" line ("The Blizzard Climb: 5,000 Candy Canes"). Scan of every client/shared/server script for 3000 / 3,000 / 3k next to crown / cane / climb / xmas: no other hard-coded price (the UI reads `item.price`).
- **Checked:** `require(Config.Advent).ShopById.BlizzardCrown.price` = 5000 in Edit. Not tested in Play.
- **Don't:** lower it back to make it "reachable for everyone": it's the grind-only top; the regular's showpiece is the Blizzard Aura (18-20 Dec).


## 7 Dec 2026: skin product icons (5 alter skins)
- **Decision:** Inferno, Frostbite, Black Marble, Patina and Rose Gold dev product icons are now the skin's own texture as a square 512 background + a big round badge (texture disc, ring in the skin's colour) with the old emblem inside. No text. Zombie is off-sale, so it was left alone.
- **Reason:** the old icons were a flat emblem on black, and they didn't show what the skin looks like. The founder asked for "skin texture + big round badge".
- **Where:** `Art/ProductIcons/skins_7dec/` (make_skin_icons.py, the PNGs, before_after.jpg). New icon asset ids: Inferno 105401523851745, Frostbite 116542438978990, Black Marble 88439692078304, Patina 112508812769815, Rose Gold 82474967052116. Uploaded with a PATCH on the dev products through Creator Hub. Prices are unchanged (149/149/249/199/299).
- **Checked:** every PATCH returned 204, and the product GET shows the new icon ids.
- **Don't:** put words on product icons (Roblox already shows the name).

## 7 Dec 2026: honest value labels on the cane packs (Christmas window, Rewards tab)
- **Decision:** the Robux cane packs show "+10% BONUS" (500 for R$149) and "+30% BEST VALUE" (1,600 for R$399) as outlined Kit.Tag labels above the buttons. The code works the percent out from the config (canes per Robux compared with the 150 pack, rounded to 5%), so it can't lie if the prices change. The card row is 16 px shorter to make room.
- **Reason:** the founder asked and the owner OK'd it. It's true: 3.06 / 3.36 / 4.01 canes per Robux.
- **Where:** `StarterPlayer.StarterPlayerScripts.AdventClient`, in the pack loop (Folder "Value10" > ValueTag) and cardRow `1,-44`. Saved v3033. Screenshot: `Screenshots/store_v10_2026-12-07/cane_packs_value_labels.jpg`.
- **Checked:** in Play on PC; the labels don't overlap the cards. The window scales evenly on phone. Prices are unchanged.
- **Don't:** type the percent in by hand, or show "best value" on a pack that isn't.

## 7 Dec 2026 (v11): lime green buttons, the READY pill, pack tags moved onto the packs, TRY removed
- **Decision:**
  - (1) Every GREEN badge, pill and rarity tag (Kit.Badge, Kit.RarityTag), the green slab and the Go button are bright lime: #8CFF3A at the top to #3FCF1A, a short darker lip, edge #0E3A07, and 6 px corners instead of a full pill. The lever is `Kit.IsLime` / `Kit.Lime`; Theme.Gradients.Go is the same lime.
  - (2) The Christmas "1 READY!" / "CANDY CANES" pill: its right end follows the red X's real left edge, at least 10 px apart. The gift/cane sits at least 6 px in (padding 15/16).
  - (3) The cane pack value labels are now slanted kit tags (Kit.SlantTag: lime BONUS, gold BEST VALUE) sitting ON the 500 and 1,600 pack buttons' top edges. The plate fits the words. The two pack buttons are 126 wide.
  - (4) The North Star feature card has no TRY slab.
- **Reason:**
  - Owner on the pill: "should be more bright lime green and less rounded corners" and "see this one is something wrong with it".
  - The founder saw the +10%/+30% labels read as belonging to the Gingerbread/Frost Titan cards.
  - Owner: "we should remove TRY".
- **Where:** Kit, Theme, AdventClient, StoreClient (saved v3037). Patch: `Art/StorePasses/patch_lime_v11.lua`, plus two follow-ups in AdventClient (tag fit, pill padding). Before/after: `Screenshots/lime_v11_2026-12-07/`.
- **Checked in Play (PC):** Christmas Calendar (READY pill, OPEN! chip), Rewards (packs), Store Passes (lime buy bars, OWNED chips), Store Auras (no TRY), Quests Daily/Streak (no green, unchanged).
- **Phone:** the pill's gap and icon inset were measured at a shrunk UIScale only (10 px gap, 7 px inset). There's no true phone emulation for this window.
- **Don't:** go back to full-pill green, or put value labels in the gap between the shop cards and the packs.

## 7 Dec christmas-saturday: every cane item gives a boost while worn (owner: "i think these should have boosts"; founder OK; saved v3039, NOT published)
- **Decision:** each Candy Cane item gives a real boost, only while worn/equipped, kept after the event.

  | Item | Slot | Boost |
  |---|---|---|
  | Santa Hat | head | +3% EXP |
  | Frost Scarf | neck | +4% EXP |
  | Gingerbread | skin | +5% EXP |
  | Frost Titan | skin | +8% EXP · +8% Coins |
  | Candy Cane Aura | aura | +5% EXP (already live) |
  | Blizzard Aura | aura | +10% EXP (was +8%) |
  | Blizzard Crown | head | +12% EXP |

  Planned: the Frost Mantle (a back-slot ITEM, 10k, +15% EXP) and the Winter Legend track (+3%).
- **Reason:** the owner wants rewards worth chasing. Every boost ADDS (only the 2x passes and the North Star's coins multiply), and there is no EXP cap. In the skin and aura slots each cane item stays at or under the Robux item's main stat:
  - Inferno skin: +10% EXP for 149 R$.
  - Rose Gold skin: +12% EXP, coins and Auto Rep.
  - Void aura: +10% to everything.

  The founder asked for Frost Titan +10/+10 and Blizzard Aura +12%. Both were trimmed, because they would beat paid items, and Frost Titan is free for everyone on calendar day 24.
- **Max stack:**
  - All cane items worn today: +34% EXP / +8% coins (Frost Titan 8 + Blizzard Aura 10 + Crown 12 + Scarf 4).
  - With the planned Mantle and Legend track: +52%.
  - A regular by Christmas: ~+25%. A casual: ~+11%.
  - For scale: Pumped +15%, VIP +10%, trainers +35% to +250%.
  - Canes come per rep, not per EXP, so the cane economy is unchanged.
- **Where:**
  - `Config.Alters.SkinPerks`: Gingerbread and FrostTitan rows. BodyService "Skin" applies them; the SKINS tab shows them in gold.
  - `Config.Auras.Perks`: Blizzard 0.10.
  - `Config.Advent`: the Blizzard line text.
  - `Config.Seasonal`:
    - `boost` + `effect` on each wearable;
    - `Seasonal.Boost(data)`: the best HEAD item counts, plus every neck/back item, and only while worn (a hidden item still counts).
  - `AdventService.seasonalBoost`: BoostService source "Seasonal" plus the player attribute `SeasonalBoost`. It refreshes on every dressHat (join, wear, take off, earn).
  - `AdventClient.boostText(item)`: one gold Kit.Tag label (the new outlined label style, auto stat icon).
    - Shop cards: under the name. The name moves up onto the picture's foot, so the canes bar and button keep their place.
    - Climb steps: in place of the grey line.
    - Saturday: the perk chip.
- **Checked (Play, 1920x1080 + 844x390, 0 errors):**
  - Boost logic: Seasonal.Boost unit cases are hat 0.03, hat+scarf 0.07, both head items on (old save) 0.16 (best head only), scarf off 0.
  - The live save wearing the Santa Hat had SeasonalBoost = 0.03 on the server.
  - VariantPerk: FrostTitan 0.08/0.08, Gingerbread 0.05. Auras.Perk Blizzard 0.10.
  - The first layout hid the canes bar under the buy button (screenshot kept); fixed.
  - Shots: `Screenshots/2026-12-07 cane-boosts/`.
- **Not checked:** a real skin or aura worn in Play with its boost (it's the existing SkinPerks / Aura perk path).
- **Don't:** raise a skin or aura cane item above the Robux item in the same slot. Don't let two head items both count.

## 7 Dec 2026 lift-fx: FROST TITAN body FX is HIGH-DETAIL ice, not low-poly (owner: "for skins we shouldnt do low poly"; founder GO; saved v3042, NOT published)
- **Decision:** the Frost Titan shards (single + twin) and crystal clusters get HD meshes (bevelled shell + dim inner core + crack slabs, 3 MeshParts each, asset 112560832872234), swapped in by distance. Low-poly stays for world props and as the far LOD.
- **Reason:** skins are rare (few wearers per server), so detail costs little and sells the skin.
- **Where:** `Art/FrostTitanVFX/hd/` (Gemini sheet + build_spec_hd.json, build_ft_hd.py, gates, install_hd.luau); `FrostTitanFX.luau` (HD_LOOK, hdGroup, SetDetail); `FrostTitanClient.client.luau` (HD within 60 studs, own player + statue + others; MID 150).
- **Look:** Shell #6FD3F7 SmoothPlastic 0.58 see-through, Core #2FB8F5 Neon 0.42 (dim, not a tube light), Cracks #E8F8FF Neon 0.62.
- **Checked (Play):** gates shard side IoU 0.894, cluster top 0.828 / side 0.604; tris shard 432, twin 524, cluster 2628. Front, statue, crowd of 6 (FPS 6 wearers ~41 vs none ~47.6; HD vs low-poly on the 6 within noise), low-end: own player keeps HD, other wearers stay low-poly. Shots: `Art/FrostTitanVFX/play/hd_*.jpg` (before/after self + statue at the old angles, crowd6, lowend, rejected milky + Glass).
- **Don't:** use Glass or a pale #A5F3FC shell (milky/grey in Play). Don't give other wearers HD on low-end devices.



## 7 Dec 2026 north-star v5: Gym League-style limited stand (founder set-2 spec; saved v3046, NOT published)
- **Decision:** the stand gets a dais with 3 floating boards (aura card / CUSTOM LIFT VFX still / boost board), spinning star swirls, bolts, sparks, shards, a feet ring, a tilted BUY 799 pad (E prompt = LimitedBuy, the same product as the Store) and a floating header (icons, name, live stock, price). The mannequin flexes with the lift kit every 4 s.
- **Reason:** the owner's bar is Gym League's limited stand (research `GYM ARC/Research/gymleague_limited_stand_2026-12-07/`).
- **Where:** `workspace.Gym.NorthStarStandV5` + `StarterPlayerScripts.StandV5Client`, vault `GYM ARC/Art/NorthStarStand/v5/`. Shots and clip are in `play/v5/`.
- **Checked:** MapAudit is clean for the stand (FeetRing AuditNote). The BUY prompt shows on a normal walk-up. Play clip: the boards follow the camera, and the flex and kit play. Gemini measured the readability.
- **Don't:**
  - Don't drive the avatar copy with Motor6D: it uses AnimationConstraint (flex = shoulder Z ±50°, elbow Z ±95°).
  - Don't `ScaleTo` the sign without re-centring it: its pivot is far off at (29,_,-59).
  - Don't raise the sign: its top must stay under the wall garland (y 13.23).
  - Don't test prompts with an anchored or teleported character: no prompt shows then.

## 7 Dec 2026 — Store v12b: North Star card to the owner target, ChatGPT buy art in the kit, cane pack row (v3050)
- **Decision:** Kit.Slab / Kit.SlantTag draw ChatGPT 9-slice pieces (Art/StorePasses/buy_v12: gold / lime / grey buy, red LIMITED, navy timer, half-slant blue + gold); Kit.GiftTile + Kit.SetSlabStyle new. North Star card: bigger title (min(W*0.16, H*0.12)), peppermint + rotating rainbow ring, conveyor CUSTOM LIFT VFX, LIMITED/timer art tags (real end time), big gold Buy, gold-to-orange frame + inner rim + UIShadow glow that breathes, re-graded art 108171720782839. Aura cards: lime Buy slab, gift tile top-right. Cane packs: ~20% taller half-slant blue/yellow slabs; +10% BONUS / +30% BEST VALUE with no plate, rainbow conveyor + lime/gold glow, pinned top-right (anchor 0.75, 0.65).
- **Reason:** owner: "the buy has some sort of gradient so i think we need to get the button from chatgpt", "LIMITED ... and the time ... exactly the same", "NORTH STAR text should be bigger", cane row feedback (taller, less slanted, no frame, glow + conveyor, top-right corner).
- **Where:** Kit (SLAB_ART12, GiftTile, FancyTitle fit/squeeze12, ConveyorText Ink12), StoreClient dress10, AdventClient packs, AuraStandClient boardLine. Patch: Art/StorePasses/patch_v12b.lua.
- **Checked:** Play, PC + 844x390 phone-size crops, clip (Screenshots/store_v12_2026-12-07), no errors.
- **Don't:** rotate a UIGradient on a wide label by the on-screen angle (Roblox rotates in the 0-1 square: use atan(tan(a)*h/w)); put UIShadow Text mode on outlined text (it draws nothing; use a plain copy under it); let a label gradient tint its outline (give the UIStroke its own white UIGradient). Gift tiles stay hidden until Monetization.Giftable + Shared.UI.GiftPicker exist (creator-hub-ids). TRY, 500/500 and 30d from the target were NOT copied.

## 7 Dec 2026 creator-hub-ids: GIFT for every pass and product (owner; saved v3059, NOT published)
- **Decision:** every pass and product can be gifted to a player in the server. Passes: a gift twin dev product `Gift_<pass>` (6 new: 3741175863 Aura Pack 199, 3741176287 Holiday Pass 399, 3741176505 Extra Trainer 99, 3741176711 4th Trainer 149, 3741177032 Auto+2X EXP 349, 3741177258 VIP+2X Coins 329). Products: the same product, with a server-kept gift pick; ProcessReceipt grants to the recipient (`PassSocialService.ProductGift`). One window `Shared.UI.GiftPicker` (Kit.Modal, headshot rows, OWNED/LOADING/CAN'T, pack chips); entry `GiftPicker.OpenItem(itemKey)` / `CanItem` (itemKey = pass/product key, Limiteds key, or "Aura_<id>"). Recipient left = DataStore inbox GiftInbox_v1, granted on next join (popup 14 s after join, after the intro). Idempotent by PurchaseId (buyer receipts + recipient giftsIn). North Star gift reserves the unit under the recipient (`LimitedService.Buy(buyer, key, forPlayer)`).
- **Reason:** owner: "GIFT option for every gamepass and product ingame so that people can gift each other".
- **Where:** Config.Monetization (Gift_* + NoGift + Giftable), PassSocialService (rewritten), MonetizationService (ProductGift first in processReceipt, GrantProduct export), LimitedService, GiftPicker (new), StoreClient, PumpShopClient (addGift), AdventClient, OfferClient (popups). Copies: Monetization/patches/2026-12-07 gift everything/.
- **Checked:** Play: Giftable table, picker opens from Store (empty state shot), inbox drain grants once (CoinsLarge +25,000, AuraPack), gift popup, test receipt to an absent player lands in the inbox once (repeat receipt no duplicate), buyer gets nothing. NOT checked: a real 2-client purchase, rows with real players, Pump Shop / Christmas Gift buttons by click.
- **Don't:** gift NoGift items (personal/server-wide); let the client send a recipient to LimitedBuy (only the server's gift pick); send the join popup before the intro ends; drop an inbox entry before the save succeeds.

## 7 Dec 2026 lift-fx: FROST TITAN feet = soft frost patch + heel/toe crystals; shards slimmer, no crack slabs (owner "the bottom look a bit ugly" + founder review; saved v3061, NOT published)
- **Decision:**
  - The spiky FT_FrostRing star and the floating cluster ring are gone. In their place: a soft see-through frost patch (decal 79965927356277 on an invisible flat part ~0.07 over the floor, ice-crust cells, edges fade to nothing, decal 0.15 see-through) and 3 HD ice shards per boot (2 on others / phones) at the heel, toe and side, leaning out, sunk 30% into the floor.
  - Faint slow foot mist: one ParticleEmitter (texture 132632934446301), lod 0, yours + statue only; Reduced Motion halves rate and speed.
  - Floating shards: 60% size (shardLen 0.19), 0.75 width, orbit 0.5 x body height, NO Crack meshes (they read as flat white paper squares); the dim Neon core carries the ice.
  - Hand-off: ReplicatedStorage attribute FrostFXBodyGlow = false turns off the rim Highlight + cool light. The body look itself belongs to the skin-textures worker; this module never touches body parts.
- **Reason:** the star read as an opaque paper cutout; the clusters floated; the shards near the camera read as huge boxy blocks.
- **Where:** `Art/FrostTitanVFX/FrostTitanFX.luau` (SPEC patch*/crystal*/footCrystals/shard*), `feet/make_frost_patch.py` (textures).
- **Checked (Play, v3061):** feet before/after same angle + phone crop `play/feet_before_after_phone.png`; self same angle `play/self_before_after_phone.png`. First try had crystals 0.075 x H inside the big muscle boots (`play/feet_after_close_v1_small_crystals.jpg`): now 0.12 x H, 1.5-2x the foot part's half width out.
- **Don't:** bring back a hard-edged opaque ground mesh; put foot crystals at foot-part size (the muscle boots are ~1.6x the foot part); judge a skin from a frame where the HUD icons are still blank (textures not loaded).

- **7 Dec founder review (v3063):** the gift picker is in `UIBus.CoverGuis` (the Stats labels, right column, boosts, GO TRAIN step aside, as for the Store), closes the side panels on open (`UIBus.CloseAllPanels`) and uses a darker scrim (backdrop 0.25). Pump Shop Gift returns to the Pump Shop on close (`back`). Checked: picker over a clean dimmed scene; Pump Shop GIFT opens it with x1/x3 chips. NOT checked: 2-player local server (needs desktop control of Studio's Test tab, not granted), Christmas shop Gift by click (its top tile is hidden for the fresh test player).

## 2026-12-07: Store / cane row v12c (store-design, v3064)
- **Decision:** NORTH STAR title stripes slide like a conveyor (a pair every 3.5 s), no rainbow ring; the Buy slab gets a thin rainbow outline running as a conveyor (Kit.RainbowEdge, mask of the art's own outline). Cane packs: blue / purple / hot pink by size, cane icon left of the amount, 6 px gaps, widths 110/114/124 + Holiday 163 + GIFT 74 so the row fits the 612 px panel. Store card art = product icon 137712089409151. Gift tiles use GiftPicker.CanItem / OpenItem(entry.item.key).
- **Reason:** owner via founder (conveyor, rainbow on BUY and thinner, more canes = superior colour, cane icon, small gaps); north-star asked one art everywhere; creator-hub-ids' agreed gift API.
- **Where:** Shared.UI.Kit (stripesAt12, RainbowEdge, PurpleHalf/PinkHalf), StoreClient (dress10, giftLive12/giftTile12), AuraStandClient, AdventClient (pack row + preload). Patch: Art/StorePasses/patch_v12c.lua.
- **Checked:** Play, PC shots + clip in Screenshots/store_v12_2026-12-07/v12c_*; the row fits inside the panel.
- **Don't:** add a fifth button to the pack row without shrinking the others (it overflowed with GIFT); new slab art must be preloaded (the pink slab came up blank on first fetch).
- **7 Dec gift tests without 2 clients (v3066):** new Studio-only switch `TestGiftFakeRows` (GiftPicker: a giftable "Roblox" row + an OWNED "Builderman" row). North Star gift (Studio store, `TestLimitedOn`): buyer receipt to an absent recipient -> inbox, stock unchanged (100), buyer gets nothing; recipient drain -> stock 99, serial #1, owner set; the same purchase id again -> still 99, no fallback; `TestLimitedReset` put it back to 100. Note: a gift to someone who left takes its unit only when they join (sold out by then = the fallback items). Christmas shop Gift (Rewards tab) opens the picker with +150 / +500 / +1,600 / Holiday Pass chips. Shots: Screenshots/gift_2026-12-07 (PC + 844x390). Still NOT checked: a real 2-client purchase.
- **7 Dec founder: a limited gift takes its unit at PURCHASE (v3068).** Decision: when the recipient has left, ProcessReceipt claims the unit + serial for them at once (`LimitedService.Claim(userId, key, purchaseId)`, their reservation honoured) and the inbox entry carries `serial`; their join grant finds the same PurchaseId as "again" and gives exactly that serial. A recipient in the server gets it at the receipt as before. Reason: someone who paid 799 must never see the recipient get fallback items because it sold out in between. Sold out: `GiftPicker.Resolve/CanItem` say no unless the limited's State is "on", and the server's reserve still refuses a sold-out one before any prompt. Picker rows: giftable first, then checking, then OWNED / can't; A-Z inside. Checked (Studio stock, `TestGiftPick ...:away` = new Studio flag): 100 -> 99 at purchase, inbox entry serial 1, repeat receipt still 99 + one entry, join gives serial #1 with stock 99, reset to 100; CanItem false for NorthStar / Limited_NorthStar / Aura_NorthStar when sold out, OpenItem refuses; sorted rows shot (Screenshots/gift_2026-12-07/picker_sorted_phone_844x390.png). Don't: write a limited gift to the inbox without claiming its unit first.
- **7 Dec north-star v6 (saved v3074):** Decision: rebuild the North Star stand in the Gym League look (dark glass + one red neon, thin neon tube frames, full-bleed product art, glass header), delete the back sign and the whole plinth, one shared bob for all floating pieces.
  - **Reason:** owner: v5 floated out of sync, too low-poly, "old-roblox style and not modern"; the sign and plaque repeated the header name; GL's board art = its product icon.
  - **Where:** workspace.Gym.NorthStarStandV6, NorthStarStand (Mannequin + StandZone only), StarterPlayerScripts.StandV6Client; vault Art/NorthStarStand/v6.
  - **Checked:** Play shots before/after + side-by-side with GL, 5 s bob clip, MapAudit clean, console clean (no infinite yield).
  - **Don't:** give floating pieces their own bob clocks; put a second frame (BuyNeonBase) round the BUY screen; use Roblox Glass for dark surfaces; set Beam.TextureOffset (doesn't exist).

## 2026-12-07: cane row v12d (store-design, v3076)
- **Decision:** cane icon 1.45x the text size (Kit.Slab opts.iconScale); value labels TextSize 13 at AnchorPoint (0.75, 0.65), Position (1, 0) so they read as top-right corner tags; the blue GIFT pill replaced by Kit.GiftTile 31x31 (same tile as the Store cards); cane widths 120/124/134.
- **Reason:** founder review: the cane was a thin line, the labels looked centred, the GIFT pill didn't match the gift tiles.
- **Where:** Shared.UI.Kit (Slab fit, iconScale), AdventClient pack row. Patch: Art/StorePasses/patch_v12d.lua.
- **Checked:** Play, Screenshots/store_v12_2026-12-07/v12d_*.
- **Don't:** size a Kit.Slab icon by hand after creating it (fit() resets it); pass iconScale.

## 2026-12-07: cane value labels v12e (store-design, v3078)
- **Decision:** +10% BONUS / +30% BEST VALUE back to v12c size +1 (TextSize 18, box 20 high), glow + rainbow conveyor kept, AnchorPoint (0.75, 0.65) at (1, 0), ZIndex 20. Measured in Play: 25% of the label's width past the right edge, 65% of its height above the top.
- **Reason:** founder: v12d's 13 pt labels were too small and read as inside the button.
- **Don't:** shrink them again to fake a "corner" look; the label is wider than the button, so the exact overhang reads as sitting over its right half.

## 2026-12-07: muscle skins = re-UV the body meshes (skin-textures, plan B; founder GO with conditions)
- **Decision:** the rich skin look (veins as normal relief, crease-to-peak gradient, wet/frost material) needs real UVs. Re-UV every MuscleRig body mesh into one atlas (each region its own island; left/right mirrored share an island; 1024 map), the same UVs carried to every growth stage by vertex index, then per-region bakes (AO + curvature + tapered veins along the muscle) and the looks rebuilt on them. Frost Titan first; its contrast must at least match OLD.
- **Reason:** owner: OLD painted skins ugly; flat "smooth" worse; rich v2-v4 read as blotches. Measured (EditableMesh, 7 Dec): today every limb uses only ~9% of the map (~330 x 70 px) and all limbs share it, so veins blur and no crease bake is possible.
- **Where:** ~90 meshes (62 BodyStages, 28+ LimbStages) + 7 live regions (ReplicatedStorage.MuscleData). Hands/feet/head are Roblox bundle meshes: stay plain tint. Work files: Art/SkinTextures/reuv/.
- **Conditions (founder):** (1) NOT in the pre-ad-test publish; offline work now (one export hold, Blender atlas, bakes), Studio swap holds only after the founder says the publish is out. (2) Upload meshes with Studio's 3D Importer in the already-open Studio, creator = group (Open Cloud FBX "Model" uploads showed as boxes in Play); check every swapped mesh in PLAY. (3) Region by region: prove the forearm (all stages, other players, statue, mirror) end to end first. (4) Keep old meshes + MuscleData in ServerStorage until the owner approves OLD | new (one-step switch back). (5) The MuscleRig preload fix (v3077) ships with the publish on its own.
- **Live meanwhile:** OLD looks stay. v4 rich Frost Titan rejected (blotchy, weaker than OLD); Preview_FT* SAs in SkinStages are review-only.
- **Don't:** ship skin detail on the shared tiled UVs again; upload body meshes via the Open Cloud Model API.

## 2026-12-07: gifting, real 2-player test (creator-hub-ids, v3081)
- **Decision:** gifting passed a real local-server test (Server & Clients, 2 players) and the picker's real-player crash is fixed.
- **Checked:** Player1 gifted Player2 Pumped (pass), CoinsLarge (product) and North Star (limited) through Studio test purchases. Player2 got each one: Pass_Pumped = true, coins 200 -> 36,200, Limited_NorthStar = 1 with the aura showing, and the "PLAYER1 GIFTED YOU!" North Star banner. Player1 got nothing. North Star stock went 100 -> 99, exactly 1. The picker shows the real "Player2 @Player2" row with GIFT, and OWNED after the pass gift. Test headshots are blank (test users).
- **Bug found + fixed:** the picker read `p.fake` on real Player objects ("fake is not a valid member of Player"), so with a real 2nd player it errored. It now goes through `fakeOf(p)`, which only reads tables. The fake-row hook alone could not catch this.
- **Open:** the gift popup for Pumped/CoinsLarge wasn't seen in the window (timing, 14 s delay). One CoinsLarge test purchase completed without a deliberate Buy click; it was a Studio test purchase (no charge) and went to the right player, but the cause is unexplained.
- **Reset:** Studio North Star stock back to 100, GiftInbox_v1_Studio keys -1/-2 removed, Test* cleared.
- **Where:** ReplicatedStorage.Shared.UI.GiftPicker; vault copy Monetization/patches/2026-12-07 gift everything/GiftPicker.lua. Shots: Screenshots/gift_2026-12-07/real2p_*.png.
- **Don't:** index fields on mixed Player/table lists without a typeof guard.

## 2026-12-07: gift prompts, one per explicit tap + popup within ~1 s (creator-hub-ids, v3087)
- **Decision:** a gift purchase prompt opens only from a direct GIFT press, one per tap, one at a time. The "X GIFTED YOU!" card shows about 1 s after the grant.
- **The unexplained CoinsLarge purchase (v3081 test):** not reproducible. In a fresh 2-player run, with nothing clicked for 40-45 s, it never completed: one gift send; two sends while the dialog was open (one dialog); after a cancelled DNA prompt; with Player1's window in the background. One Buy click = exactly one grant (one `IAP:CoinsLarge` line), to Player2. A cancelled gift pick did NOT capture a later self-purchase (Player1 bought for themselves: 200 -> 36,200 on Player1). In the old run, three GiftSends went out within 5 s (17:15:56-17:16:01). The only screenshots came before the dialog rendered and after the purchase, and the test's virtual-click tool had already opened a stray DNA Token prompt in that run. A tooling click is the likely cause, but it isn't proven. The Pumped "missed" Buy was real: its receipt came late, and the resend got "owned", so no prompt.
- **Guards added anyway:**
  - Server (PassSocialService): no new gift prompt while one opened under 30 s ago is unanswered ("One gift at a time").
  - Server: PromptProductPurchaseFinished clears the open state on buy and drops the pick on cancel.
  - Server: a gift pick lives 120 s (was 15 min), so an old pick can't take a later normal buy of the same product.
  - Client (GiftPicker): GIFT acts only on a real InputObject, once per picker (`sent`), with a 2 s lock across all GIFT buttons.
  - Tested: three sends at 0 / 0.3 / 2.5 s -> one dialog, the 2nd and 3rd refused "slow". After a cancel, a new send opens a prompt.
- **Popup:** the live gift card was already immediate (`announce`). The 14 s delay was only on the join-inbox path: now 1 s (+4 s per extra gift), and the client waits for a free moment (MomentOn / GeneticsUp / StoryBusy) for at most 2 s. Measured: grant -> client event 1.05 s, and the banner is on screen (Screenshots/gift_2026-12-07/gift_popup_1s_after_grant.jpg).
- **Where:** PassSocialService, Shared/UI/GiftPicker, OfferClient. Vault: Monetization/patches/2026-12-07 gift everything/.
- **Don't:** open a purchase prompt from a timer, retry or remote echo. Don't use Studio's virtual instance clicks near purchase dialogs (they hit whatever is under them).

## 2026-12-08: North Star Gauntlets + Pack dev products (creator-hub-ids, owner approved)
- **Decision:** two Creator Hub developer products for the North Star 2-item pack (owner decision 8 Dec), managed pricing OFF like Limited_NorthStar 3740940585: **North Star Gauntlets = 3741250128 (799 R$)** and **North Star Pack = 3741251473 (1,299 R$)**.
- **Reason:** a price must not change under a numbered limited. The owner approved creating the Pack in chat.
- **Where:** Creator Hub > GYM ARC > Developer products. Wiring (Config/Limiteds, LimitedService pack logic) is the ns-gauntlets worker's job.
- **Icons (set 8 Dec):** product icons uploaded on Creator Hub. Group images: Gauntlets Decal 139250695130984 / Image **107814008314385**, Pack Decal 94172924910158 / Image **86403344265046** (Store card + stand boards use the Image ids). Source: Art/NorthStarGauntlets/icons/.
- **Open:** No gift twins: products gift through their own prompt. A Pack gift must be blocked if the recipient owns either item (canReceiveProduct checks only one `limited` key today).


## 2026-12-08: North Star aura final perks + burst v4 + stand v6b (worker north-star, saved v3089)
- **Decision (perks, owner's GL-style pack split):** the North Star AURA (799) gives Muscle EXP +100%, Coins x2, Offline Coins +100%, Show Prizes +50%, Spurt Progress +15%, Starlight (+10% EXP to players within 30 studs) and Custom Lift VFX. Max Stamina +50%, Auto Rep +35% and Boost Duration +50% go on the NORTH STAR GAUNTLETS (799) in their own perk source, never on the aura. Pack 1,299. Stand STATS board shows all 7 aura lines, one per row, value on the right (GL style).
- **Reason:** owner: "our stats rn is just 3 and people wont buy it". Fair check (`Calc/revenue/northstar_boost_sim.py` section 3): aura alone = 2.42x progress early, falling to 1.44x at 6'0"; aura + gauntlets = up to 3.62x early, 2.17x late. Gym League's pack is x4.5 on one stat, so ours stays under it, and every line is a real, checked effect. EXP shows "+100%" (it adds to other boosts); coins show "x2.00" (they multiply).
- **Checked:** server in Play, aura off -> on: gains 7.93 -> 9.03, coins 2.55 -> 5.1, progress 1.325 -> 1.475, offline 1 h 393 -> 786, show prize 1,000 -> 1,500, Starlight 1.1 on a nearby player. Rep and stamina unchanged on purpose (gauntlets).
- **Burst v4 (founder: for EVERYONE):** the collide burst + crit are soft glow layers on one camera-facing BillboardGui: white-hot core, red + gold halo with gradient transparency, 10 thin tapered rays, sparks. Same timing and colours. It meets 1.75 studs above the head and 0.55 behind it, so it never sits on the face in the idle stand pose. Textures `Art/NorthStar/textures/ns4_*` (make_burst_v4.py).
- **Stand v6b:** deck "court" lines removed (dark SmoothPlastic); stats board bigger (7 rows) and moved to (C.X-3.7, C.Z-3.5) so it doesn't block the avatar from the 3/4 view; E prompt opens `LS.Open("NorthStar")` (store-design's LimitedShop window), raw LimitedBuy as fallback. BUY screen keeps its green frame (owner's own spec). MapAudit clean.
- **Don't:** recolour the aura or stand (red/white/green stays; never a stand-only recolour); add stamina/autoRep/boostTime to Auras.Perks.NorthStar.

## 2026-12-08: Ad timing for the Christmas window (founder + owner)
- **Decision:** ads run in two steps. **Sat 12 - Sun 13 Dec: a real but medium push** (not just a test), because some schools start winter break on Sat 12. **Sat 19 Dec - Sun 4 Jan: the full push** (the rest of the schools break, ABSOLUTE ZERO drops on the 19th, the grinder plan is live, new Saturday items on the 26th and the 2nd). Around 5 Jan the event loses its pull, so ads get less back.
- **Gates before any ad money:** the publish is live with 0 game errors; 1-2 days of live checks (errors, new-player retention, purchases going through); the new thumbnails swapped in. So the publish has to be out by about Wed 9 / Thu 10 Dec.
- **Not required before ads:** the North Star Gauntlets and pack, the skin re-UV, other polish. They ship during the ad run as things for returning players.
- **Reason:** owner: "some school its gonna be their winter break on sat 12, some sat 19". Revenue has spiked on past ad weekends; Christmas is a fixed window, so waiting for "everything polished" loses the best weeks.

## 8 Dec 2026, store-design: v12f + v12g + v12h (saved v3094)
- **Decision (v12f):** the Store's North Star detail lists the 7 real aura perks (Auras.Perks.NorthStar.lines, fallback copy); the card says "+100% EXP · x2 COINS" and "+5 MORE PERKS" (counted, never typed).
- **Decision (v12g):** new `Shared.UI.LimitedShop` (vault `Art/LimitedShop/LimitedShop.luau`): the NORTH STAR LIMITED screen (Blade Ball style). Opens from the stand's E prompt and from tapping the Store's North Star card. Header + GONE IN, Buy slab with rainbow edge + item pic, Gift tile, the stat list, tiles with real stock/timer (packs: SAVE / COMPLETE THE SET), a live preview in a hidden booth (avatar copy flexing with the real FX). Kit.TakeScreen/FreeScreen = the one-window slot without blur.
- **Reason:** owner 8 Dec "do it like blade ball"; owner: no ViewportFrames (laggy, bad light), no TRY.
- **Where:** LimitedShop module; Kit (TakeScreen/FreeScreen, screenHolds in setBlur); StoreClient feature card tile.Activated.
- **Checked:** Play: stand E and Store card both open it; camera holds the booth (BindToRenderStep after the camera step: game camera scripts reset CameraType); avatar turned to face camera; close restores camera + HUD; console clean. Shots `Screenshots/store_v12_2026-12-07/v12g_*`, clip `v12g_limited_clip.mp4`.
- **Don't:** set the camera once and trust it; parent the preview to the real character.
- **Decision (v12h):** the Christmas cane row rebuilt to the owner's ChatGPT mock: ChatGPT art (asset table `Art/CaneRow/`) for glossy slabs (Kit SLAB_ART12 BlueCane/PurpleCane/PinkCane/GoldCane/BlueSquare), snow caps (+150 TL, +1,600 TL, Holiday TR), dark value plate; heavy italic words with a thick stroke, tinted Robux hex, blue GIFT slab with the red gift box. Each slab sizes to its own words; the row scales down as one (UIScale Fit12) to fit the window.
- **Reason:** founder/owner: "chatgpt said this look better". Value labels stay on their real packs (+10% on +500, +30% on +1,600); the mock had them one button off.
- **Checked:** side-by-side `v12h_mock_vs_ours_phone.png`.
- **Don't:** put the plate inside the AutomaticSize label box (it grows forever); key purple/pink art with the global magenta pass (it eats them).

## 2026-12-08: North Star + Gauntlets + Pack end together, end of Sat 26 Dec US (founder pick, owner asked 2 vs 3 weeks)
- **Decision:** North Star aura, North Star Gauntlets and the North Star Pack all end at **Sun 27 Dec 08:00 UTC = 1798358400** (the end of Saturday 26 Dec in US Pacific time). One end date for all three. Stock caps unchanged (aura max 100). Replaces the old end of Sat 19 Dec 00:00 UTC (1797638400), which was never published, so no player has seen it.
- **Reason:** owner asked whether to run North Star 3 weeks and the gauntlets 2, or both 2. With a publish around 9-10 Dec this is about 2.5 weeks. (1) Christmas Day and Boxing Day are when kids get Robux gift cards, so ending on the 19th or the 24th misses the biggest spending days. (2) Different end dates for the aura and the gauntlets confuse kids and break the pack (half of it would vanish). (3) It overlaps ABSOLUTE ZERO (from 19 Dec) for one week: "last chance" on one stand next to "new drop" on the other, during the full ad push. (4) Ending the night of Sat 26 US time also covers the 26 Dec Saturday item weekend.
- **Where:** Config/Limiteds endsAt for NorthStar, Gauntlets and Pack; card/Auras text "until 19 Dec" becomes "until 26 Dec". Set by the founder in the final pre-publish pass.
- **Don't:** extend it again after the publish (players will have seen the date), restock, or give the three items different end dates.

## 2026-12-08: North Star pack stock + "complete the set" price (founder, owner asked how stock works)
- **How stock works (gauntlets worker's design, confirmed):** the aura has its own 100 and the Gauntlets their own 100. The Pack has NO stock of its own: each pack sale takes one unit from each item's real stock (both reserved or neither). The pack shows the smaller "left" of the two. The pack switches off the moment either item sells out or the end date passes; the other item stays on sale alone until it sells out too. No item is ever restocked.
- **New (after the publish, with the gauntlets install):** a player who already owns ONE piece can't buy the pack (it would double-sell), so they get a **"Complete the set" price of 500 R$** for the missing piece (1,299 pack - 799 piece = the same total as the pack). It takes a unit from that item's stock like any sale. Needs one new dev product at 500 (Creator Hub) and LimitedService to pick the right product by what the player owns.
- **Reason:** owner: "is the pack 100 stocks or the individual stocks too, what if the individual stocks or the packs run out first". Players who buy the aura before the pack exists (this week) would otherwise pay 1,598 for both against 1,299 for newcomers. Unfair, and it would kill the second sale.
- **Don't:** give the pack a separate stock (it would let more than 100 auras exist), or sell the pack to someone who owns a piece.

## 2026-12-08: ABSOLUTE ZERO lift kit = its own HD frost kit (worker lift-fx, for the drop session)
- **Decision:** the ABSOLUTE ZERO aura's lift kit is set key **AbsoluteZero** in Config.LiftFX with `custom = "AbsoluteZero"`. LiftFX hands Rep + CRITICAL to the module Shared.VFX.LiftKits.AbsoluteZero, which has its own HD meshes (model 75395849328358) and EEVEE glows. Drive and set-done reuse the Frost pieces in the kit's colours (#6FD3F7 ice, #F4FCFF white-hot, #0B1E3F navy).
  - **Rep:** a thin frost ring + a glint star at the bar + a tink sound (sound for you only).
  - **CRITICAL (~1.3 s):** a white-hot flash, a ring shock + ring glow, 6 spikes knee-to-waist high in the far 240°, and shards that rise, hang ~0.4 s, then shatter into chips (+ a sound). A soft frost patch fades by 1.4 s.
- **Reason:** the drop session needs the kit as the drop's selling point, at the North Star bar. The HD shell+core look is the approved Frost Titan one (v3042). A custom module keeps the shared LiftFX small: if the module is missing, the normal Frost pieces play instead.
- **Where:** vault Art/LiftFX/absolutezero (PLAN.md lists the State and ids). Install = insert_asset + install_az.luau. It patches the live LiftFX/Config sources and doesn't overwrite them.
- **Checked:** mesh IoU gates, tris (spike 944, ring 2592, shard 328, chips 770). The Play check is still to do: Studio install waits for the founder's "publish is out" (not over the RC). Due 15 Dec.
- **Don't:** put spikes on the camera side; make the frost patch a hard-edged slab; use Glass for the ice (it reads grey) or bright Neon tubes.

## 2026-12-08: Gauntlets + Pack ship in THIS publish; "complete the set" dropped (owner: "no one own yet btw")
- **Decision:** the North Star Gauntlets (799, stock 100) and the NORTH STAR PACK (1,299) go out in the same publish as the aura, not after it. All three end at 1798358400. The 500 R$ "complete the set" product from the entry above is **dropped**: since nobody owns North Star yet, every buyer sees the aura, the Gauntlets and the pack together from day one and picks knowingly (normal bundle pricing, like Gym League). The stock rules above still hold.
- **Reason:** the owner pointed out that no one owns it yet, so the unfair case (an early aura buyer paying 1,598 against 1,299) only exists if the pack comes later. Shipping together also puts the 1,299 pack on sale for the 12-13 Dec ad weekend, the only ad weekend with North Star.
- **Cost:** one more Studio hold before the publish (ns-gauntlets: import, wear, pack logic, tests), and north-star flips the stand header to pack mode. The publish target stays Wed 9 / Thu 10 Dec.

## 2026-12-08: North Star stand v6c, wider + GL header (worker north-star, saved v3097)
- **Decision:** widen the stand along the wall only (owner: "not bigger, i meant wider"): dais 10.8 -> 14.2 studs, everything else the same size. Add a dark backing panel (#12151E, thin red neon edge). Move the Muscle of the Day board + chalk tray to the front wall left of the doorway (x -8.5), the REST poster to the back wall (x 29, scaled 0.85, faces the spawn view) and the trash can to x 35. Header in Gym League style: no dark plate, one big framed aura tile with its name, then NORTH STAR, live stock, price.
- **Reason:** red on red brick melted together; the poster/chalkboard peeked out round the header; the 2 small icons on a plate looked worse than GL's. The free wall run is 14.4 studs (doorway frame x 5.4 to the Coach Dex desk x 20.25), so 1.31x is the cap without moving the desk.
- **Where:** workspace.Gym.NorthStarStandV6 (+ BackPanel), StarterGym.WallDecor, Props.TrashCan, StarterPlayerScripts.AuraStandClient (full-bright aura, LOD 105 studs, restPose for the avatar copy). Vault: Art/NorthStarStand/README v6c, v6/patch_v6c_header.luau.
- **Checked:** Play shots (spawn eye, 3/4 from Coach Dex, doorway, top-down, close, side by side with GL astral_stand_b), MapAudit V6 clean, console clean, no overlap with the garland/skirting/desk.
- **Don't:** put the art boards in front of the mannequin (they hide it from the side); copy the player's avatar without resetting its pose.

## 2026-12-08: ABSOLUTE ZERO drop contents + VFX (worker absolute-zero, offline; installs after the publish is out)
- **Decision:** the drop is 4 products: **ABSOLUTE ZERO** aura 799 (stock 100), **ABSOLUTE ZERO HALO** 799 (stock 100, a jagged ice ring behind the head, worn whenever owned, perks always on like the Gauntlets), **ABSOLUTE ZERO PACK** 1,299 (aura + halo, save 299), **WHITEOUT** mini aura 299 (stock 100). Window 19 Dec 00:00 UTC (1797638400) -> 2 Jan (1798848000). Perks are the progress + stamina drop (NS is the EXP + coins drop): aura exp .8, progress .3, maxStamina .6, autoRep .25, boostTime .4; halo coins .6, offline 1.0, showPrize .6, progress .1; Whiteout exp .25, maxStamina .2. Boost sim: aura 2.64x new player / 1.74x at 6'0", pack 2.84x / 1.87x, collector stack max 4.78x.
- **Reason:** the 2nd item can't be Frost Mantle (free grinder item) and can't use head-top/back slots the free items own or the hands NS Gauntlets own; a halo is seen face-on by the camera and reads at phone size. Different perks from NS so owning both stacks instead of duplicating.
- **Where:** Research/2026-12-08 ABSOLUTE ZERO drop plan.md; Calc/revenue/az_boost_sim.py; Art/AbsoluteZero/ (config_entries.lua, icons/, halo/ mesh + ZeroHaloFX + ZeroHaloClient, aura/ mesh + AbsoluteZeroFX, install_az.luau). Lift kit = lift-fx's AbsoluteZero set (entry above); the aura reuses its flash + glint images.
- **Checked:** halo mesh vs ChatGPT turnaround IoU front .900 / side .881 / top .876 (4,990 tris); aura shell front .888 / side .841, sigil .685 (sheet top view is in perspective), 9,768 tris. Not yet in Studio (Studio busy + RC not to be saved over).
- **Don't:** give the halo lift VFX (only auras carry lift VFX); add a "Frost Glow on reps" perk line (not a real perk); save the install over the release candidate.

## 2026-12-08: cane row v2 + taller, NORTH STAR title/tile/shoulders, end date from config (worker store-design, saved v3100)
- **Decision:** (1) Cane row to the owner's v2 target, bottom row: no snow; +10% BONUS = gold words on a green slanted plate, +30% BEST VALUE = Kit.ConveyorText rainbow on a purple plate, plates sit just above +500 / +1,600; a tinted neon line under each slab; the row on a navy panel with a glowing blue edge. (2) Taller: each slab takes the mock's own height/width (measured: 150 0.306, 500 0.301, 1600 0.276, Holiday 0.225, Gift 0.44), the words shrink to fit (Content UIScale Shrink12), the row fills the panel (row UIScale up to 1.8); the reward cards shrink as one (UIScale Room12) to make room. The founder's note said "snow caps / 65%-up labels" but predates the v2 target; the v2 target wins. (3) One shared NORTH STAR title: Shared/UI/NorthStarTitle + NorthStarTitleClient put the peppermint on every "NORTH STAR" label (PlayerGui and world GUIs); stripes now ~30 deg on every label. (4) Limited tile art = its own 1024x452 crop (no CanvasGroup). (5) Booth avatar copy keeps the real MuscleRig sizes. (6) "19 Dec" is never typed: Limiteds.EndDay(item) builds it from endsAt ({ends} in Limiteds text, Auras.how calls it).
- **Reason:** (2) the owner: "our one needs to be taller". (3) Roblox fits a turned UIGradient to the box's 0-1 square, so on a wide label a 30 deg turn covers only a narrow middle strip; the old code flattened the angle (~10 deg on screen, the owner's complaint). The stripes now sit on an outline-free copy of the words sized to the words and tall enough for the turn (Kit Stripes12). (4) a CanvasGroup renders into a lower-res texture (the blur), and the tile used the 512 product icon. (5) a cloned Humanoid re-scales every body part to its scale values once parented (AutomaticScalingEnabled), which shrank torso + arms and left the delt meshes floating out wide. (Store card art: present on first open from a fresh join at v3100; the v12f blank was image load time.)
- **Where:** Kit (CaneArt12 v2 ids, squeeze12 lo/hi, FancyTitle Stripes12 overlay, default rotation -30), AdventClient pack row (caneDress glow, plates, fitRow ratios), Shared/UI/NorthStarTitle, StarterPlayerScripts/NorthStarTitleClient, Shared/UI/LimitedShop (TILE_ART, avatarCopy, Clip Frame; vault copy Art/LimitedShop/LimitedShop.luau), Config/Limiteds (EndDay), Config/Auras (NorthStar how). Patches: Art/StorePasses/patch_v12i..l.lua. Shots: Screenshots/store_v12_2026-12-07/v12i_*, v12j_*.
- **Checked:** Play PC + phone-size (390 h): row vs target side by side, conveyor clip, the window avatar next to the real player, title + tile before/after, Store card art from a fresh join; console clean.
- **Don't:** put a UIGradient straight on a wide title and turn it (use Kit.FancyTitle / NorthStarTitle); put tile art in a CanvasGroup; clone the character for a preview without AutomaticScalingEnabled = false; type an end date into any text (use {ends} / Limiteds.EndDay).

## 2026-12-08: North Star aura v5 LIGHT + stand v6d (pack layout, darker neon, per-drop)
- **Decision:** NorthStarFX v5 renders every layer as light; the owner's design (binary stars on a tilted path round the head, burst where they meet) stays. Stars = sprite stacks (halo + 8-point flare `ns5_flare` + white core) with light trails; path = 16 Beams with a scrolling stardust ribbon, brightest behind the pair; body = 2 spiral light ribbons + twinkle glints + rising sparks; ground = glow ring + faint sigil (SurfaceGui). The Blender star stays only as a faint ForceField shape. Stand v6d: Single/Pack frames in header + STATS (PackMode=false until ns-gauntlets says the keys are live), neon at 26% value, BUY glow #0F6A30, a per-drop takeover from a Limiteds `stand` field (ABSOLUTE ZERO uses it on 19 Dec).
- **Reason:** owner: "in bladeball ... crazy vfx ... in our gym arc, it just look like parts and not vfx"; "the neon material is so bright and in gym league its not that bright". Blade Ball frames: additive gradient ribbons, bokeh/glints, hot cores, embers, ground rings, motion.
- **Where:** `Shared/VFX/NorthStarFX` (vault Art/NorthStar/NorthStarFX.luau, textures make_v5_textures.py, ids.json), `StandV6Client`, `AuraStandClient` (EquippedAura watcher), stand patch Art/NorthStarStand/v6/patch_v6d_pack.luau. Study: Research/2026-12-08 Blade Ball aura VFX layers (North Star v5).md. Saved v3104.
- **Checked:** Play: own aura front + 10 s orbit clip (Art/NorthStar/play/v5), stand single + pack preview, lifting; side-by-sides with GL a/b and Blade Ball; MapAudit clean on V6. Dim washed-out first pass fixed (trail/beam Brightness 2.2-2.6, no dark colour stops).
- **Don't:** use dark colour stops in additive trails/beams (they read as dull smudges); put the peppermint on stats labels (NoFancy); preview the aura with others=true in the booth (store-design asked to pass others=false).

## 2026-12-08: resolution-proof cane row + NORTH STAR window, stripe count, booth lighting (worker store-design, saved v3109)
- **Decision:** (1) Kit.Slab keeps its Content centred (AnchorPoint 0.5 + Position (0.5, dx, 0.5, dy)) so a UIScale on it shrinks in place; AdventClient keeps h*0.46 of air before the slanted ends. (2) Kit.TakeScreen counts the new screen before closing the old window. (3) NORTH STAR stats: rows wrap and grow, the list is cut only at a row edge, a soft fade marks more rows below. (4) Booth: shadow-casting room, matte podium/floor, dark studio ambient (#2A2C36) only while the screen is open. (5) Title stripes: 7-9 bands by word length (9 = Roblox's max).
- **Reason:** (1) at 844x390 every slab's words sat half a slab up-left over the plates: Kit's size() rewrote the v12m anchor's Position to (0,0) on every resize. (2) Store -> tile closed the Store first, the HUD fade-in won and the right column showed over the header. (3) the owner saw cut values; at phone height the list cut a row in half. (4) a black shirt read grey: world Ambient 0.53/0.58/0.68 + daytime sun through a non-shadowing ceiling + reflective podium mirroring the sky. (5) a ColorSequence holds 20 keypoints; 15 bands threw every frame and froze the slide.
- **Where:** Kit (Slab size, TakeScreen, FancyTitle fit), AdventClient fitRow, NorthStarTitle, LimitedShop (vault copy Art/LimitedShop/LimitedShop.luau = Studio). Record: Art/StorePasses/patch_v12n.lua. Shots: Screenshots/store_v12_2026-12-07/v12n_*.
- **Checked:** TestPhoneSize matrix 844x390, 1334x750, 1024x768, 1366x768, 1600x900, 1920x1080, 2560x1440 (+700x320, 1100x500), changed live with the windows open: cane row prices inside their slabs (worst +0.5 px against an 18% slant inset), NORTH STAR window every label TextFits, nothing outside the screen, 0 half rows; Store Auras and gift picker at 844x390; stripes frame-stepped (v12n_stripes_framestep_9bands.jpg); console clean.
- **Don't:** set Content's Position/AnchorPoint from outside Kit.Slab; close the old window before taking the screen; give a sliding stripe gradient more than 9 bands; leave a preview booth in world lighting.

## 2026-12-08: NORTH STAR GAUNTLETS + NORTH STAR PACK live in Studio (worker north-star-pack, saved v3112)
- **Decision:** Gauntlets = LIMITED 799 R$, stock 100, id 3741250128, perks Max Stamina +50%, Auto Rep +35%, Boost Duration +50% (always on while owned, BoostService source "LimitedGear"). Pack = 1,299 R$, id 3741251473, `includes = { NorthStar, NorthStarGauntlets }`, no own stock: shows the lower Left of the two and the worst State; a pack buy takes 1 of each, all or nothing. All three end 1798358400 (27 Dec 08:00 UTC). Owners of either piece can't buy the pack. No "complete the set" product. Meshes came in through Open Cloud (POST /assets/v1/assets, group 33151111) + insert_asset, then rebuilt as ReplicatedStorage.GearMeshes.NSGauntletR/L (27 parts, colours set by code, `keep` = no recolour). Gear kinds use fit "gauntlet" + `turn = 180 deg about Y`.
- **Reason:** owner 8 Dec: gauntlet like Gym League, 799 alone, both together cheaper. Generic `gear`/`includes`/`Perks` fields so drop 2 only adds config rows. Desktop control was not available (owner away), so the upload went through Open Cloud.
- **Where:** Config/Limiteds (entries + PartsOf/OwnsAny/Perks/Perk), LimitedService (showPack, reserveOne, pack buy, Claim/Grant, ApplyPerks), PassSocialService (OwnsAny), Gear (kinds, fitGauntlet, keep), CosmeticService (wornGear from Limiteds.gear), Shared.VFX.GauntletFX (rep pulse, LOD 60 studs), MachineClient, GearClient (LimitedShop preview "Gauntlets"). Vault: Art/NorthStarGauntlets/studio/.
- **Checked (Studio Play, test receipts, no Robux):** gauntlets buy (serial 1, MaxStamina 250 -> 375, RepSpeed 1.35, stock 99); pack buy (aura #1 + gauntlets #1, both 99, pack shows 99); aura buy granted; owner of one piece -> LimitedBuyFailed "owned"; gauntlets record sold out -> pack State soldout, Left 0; fit on 0.7 / 1.0 / 1.6 bodies + the real muscled player; rep flash fires. Studio stock records reset afterwards.
- **Don't:** remove the `turn` on the NSGauntlet kinds (without it the star faces the thigh); test LimitedService from a command `require` with Start() (a second copy runs its own reset/poll and wipes records); give the pack its own stock or player attribute.

## 2026-12-08: North Star stand PACK mode ON (v6e)
- **Decision:** V6 PackMode=true now the pack keys are live (NorthStarPack 1,299, NorthStarGauntlets 799). Pad: buyer BUY 1,299; owner of one item COMPLETE / SET 799; owner of both OWNED. Pad text shortened from 'COMPLETE THE SET 799' (spilled past the pad).
- **Reason:** founder plan: switch on once ns-gauntlets says keys are live.
- **Where:** Workspace.Gym.NorthStarStandV6 attribute PackMode; StarterPlayerScripts.StandV6Client (= vault `Art/NorthStarStand/v6/StandV6Client.lua`). Shots `Art/NorthStarStand/play/v6e/`.
- **Checked:** Play, simulated ownership attrs (no purchase), saved v3117.
- **Don't:** open issue: from the normal approach camera the ceiling string lights (Xmas decor) cross the header tiles and title; from a low camera the wall garland shows between title letters. Not moved (Christmas decor owner's call).

## 2026-12-08: NORTH STAR window pack tile (worker store-design, saved v3118)
- **Decision:** the drop window shows 3 tiles (aura, gauntlets, pack); the preview camera frames the body into the screen's free area (right of the left column, between the header and the tiles) and re-aims on every resize; tile names stay 21 px and shrink only when too wide; SAVE sits on the PACK line. Owners of one piece see the pack as COMPLETE THE SET (Buy = the missing piece), owners of both see OWNED.
- **Reason:** at 844x390 the 3-tile row covered the body's legs, "NORTH STAR GAUNTLETS" ran off its tile, and SAVE 299 covered "NORTH STAR PACK". A TextScaled name broke the striped title copy, so the fix is a measured shrink plus a Kit fix for TextScaled labels.
- **Where:** Shared/UI/LimitedShop (frameCamera + reframe, tileFor fitName, Save position; vault copy = Studio), Kit FancyTitle fit. Record: Art/StorePasses/patch_v12n.lua (v12o section). Shots: Screenshots/store_v12_2026-12-07/v12o_*.
- **Checked:** Play with the ownership attributes cleared on the client only (no data changed): 9-size matrix live (844x390 ... 2560x1440, 700x320, 1100x500): 3 tiles inside the window, body between header and tiles at every size, every name fits; owner state; cane row at 844x390 after christmas-saturday's v3115 patch (intact, fitRow v12n kept).
- **Don't:** use TextScaled on a FancyTitle label without the Kit fit; give the preview a fixed camera shot.

## 2026-12-08: North Star stand v6f header + aura v5c
- **Decision:** header is a flat 13.2x4.3 wall header (no FaceCam) with top at y 11.2 under the ceiling-light span; title across, two 3.0-stud tiles centred on the mannequin, stock/price/save/ends column over the stats board. Garland segments behind the panel removed (ServerStorage.NS_v6f_RemovedGarland). NorthStarFX star halos shrunk to tight cores (0.42/0.4 of the card), PointLight 5k range 0.6.
- **Reason:** founder: no string light may hide the header; tiles read as stamps; aura looked like one glowing orb.
- **Where:** Workspace.Gym.NorthStarStandV6.Header; `Art/NorthStarStand/v6/patch_v6f_header.luau`; `Art/NorthStar/NorthStarFX.luau`. Shots `Art/NorthStarStand/play/v6f/`.
- **Checked:** Play: approach, low, front cameras; MapAudit clean; saved v3120.
- **Don't:** make tiles taller than 3.0 or raise the header: the light wire band starts ~y 11.8 from the approach camera and board tops are 7.0. Widening is blocked by the doorway (x 5.4) and the Coach Dex desk (x 20.3).

## 2026-12-08: NORTH STAR preview: real skin tone + aura in frame (worker store-design, saved v3121)
- **Decision:** the preview booth's key light is Brightness 3 (rim 4, red rim 2.5, fill 0.5), and while the window is open LimitedShop holds Ambient/OutdoorAmbient #2A2C36, exposure 0 and env diffuse 0.2 every frame (all restored on close). The camera frames the body plus the aura above the head (1.3 x body height).
- **Reason:** founder: the skin and gauntlets read almost white, and no aura was visible. Key 9 blew the skin out. GymMoodClient and DayNightClient re-wrote the world lighting seconds after the booth's one-time set, so the booth got daylight again. The North Star pair orbits above the head, behind the header in the old framing.
- **Where:** Shared/UI/LimitedShop (buildBooth lights, frameCamera hold + framing, saveCamera/restoreCamera). Record: Art/StorePasses/patch_v12n.lua (v12p). Shots: Screenshots/store_v12_2026-12-07/v12p_* (844x390, 1366x768, 1920x1080, each next to the in-world avatar + stand; before/after 844).
- **Checked:** Play: Ambient 2a2c36 / exposure 0 held while open; after close the world is back (#8794AE, the zone's exposure, camera Custom). The "empty bottom third" was Studio's viewport below the 844x390 test rect; the window's Root fills the phone rect.
- **Don't:** set studio lighting only once when a screen opens (the mood/day-night scripts overwrite it); judge phone shots outside the TestPhoneSize rect.

## 2026-12-08: Saturday waves 3-4 are items, not titles; live data read (scheduled founder shift, no Studio)
- **Decision:**
  - 26 Dec wave = the Frost Giant SKIN (free, +5% EXP while worn).
  - 2 Jan wave = Sparkler Dumbbells GEAR (300 canes).
  - Both titles are dropped.
  - The 300 USD of ads should wait for the new build's D1.
- **Reason:**
  - Titles are no longer rewards (owner, 7 Dec).
  - Each Saturday should be a new KIND of item (aura, trainer, skin, gear).
  - Live D1 is 5-8% against the 10% ads gate.
- **Where:** [[2026-12-08 GYM ARC - Live data read + Saturday waves 3-4]], the event design table, [[Founder queue]].
- **Checked:**
  - Creator Hub retention and Error report: no new script errors on live.
  - The 7 Dec spike = the NotifyService flood, already fixed in v2949.
  - Studio was hung all shift (Not Responding), so nothing was built.
- **Don't:**
  - Give the sparkler gear body / lift FX (that is North Star's exclusive).
  - Restart or open Studio yourself.

## 2026-12-08 ~02:10 UTC: Saturday wave 3 is the AURORA skin, not "Frost Giant" (scheduled founder shift, Studio still hung)
- **Decision:** the free 26 Dec Saturday skin is **Aurora** (northern-lights teal + soft violet, glossy), +5% EXP while worn. Maps are made; the Config work waits for Studio.
- **Reason:** three ice-blue skins exist already (FrostSkin, Frostbite, FrostTitan); a fourth would read as a copy in the SKINS tab. Owner rule: each Saturday is a new kind of item that feels new. Clean-skin recipe kept (no drawn veins).
- **Where:** `Art/SkinTextures/make_skin_maps.py` (Aurora line), `maps/skin_aurora_*.png`, compare `aurora_vs_frost_skins.png`; plan [[2026-12-08 GYM ARC - Live data read + Saturday waves 3-4]].
- **Checked:** side-by-side sheet vs the 3 frost skins, Gingerbread, Sapphire, Jade, Toxic: distinct hue. Not yet in game (Studio hung).
- **Don't:** add another ice-blue skin; draw frost veins or lines on skin maps.

## 2026-12-08: North Star stand v6g: AURA + GAUNTLETS header, soft gold lift rays (worker north-star, saved v3125)
- **Decision:** the pack header drops its two small tiles; one big red kit "+" (~1.2 studs) sits between the two boards above the mannequin's head, so the stand reads AURA + GAUNTLETS = NORTH STAR PACK. The NorthStar lift kit's crit speed lines are now soft: 3.4 studs tall (was 6), ForceField (fades at the ends), #FFB347 warm gold, 60% strength (`softLines` flag in Config/LiftFX, only on NorthStar).
- **Reason:** founder v6g review: the small tiles repeated the boards; the white Neon speed lines read as solid icicle spikes. The "dark" earlier shots were the menu camera effects left on, not the game lighting (Lighting untouched).
- **Where:** Studio `NorthStarStandV6.Header...Pack.Plus` (UIScale 2.6), `ReplicatedStorage.Shared.Config.LiftFX` + `Shared.VFX.LiftFX`; vault `Art/NorthStarStand/v6/patch_v6g_plus.luau`, `Art/LiftFX/Config_LiftFX.luau`, `Art/LiftFX/LiftFX_v3.luau`; shots `Art/NorthStarStand/play/v6g/`.
- **Checked:** Play at TestClock 12 with menu effects off (then cleared): approach, low, front + a crit frame (SpeedLines spawned #FFB347 ForceField 3.24 tall). MapAudit clean on V6. Not published.
- **Don't:** set TextSize above 100 for big world text (Roblox caps it at 100): size it with a UIScale. Don't shoot with the Menu* Lighting effects on. In tests, the stand's YouMannequin copies your character at join: if it was taken before the avatar loaded, re-toggle the stand's EquippedAura.

## 2026-12-08: stand YouMannequin stands upright at join + title margin (worker north-star, saved v3127)
- **Decision:** AuraStandClient waits for the avatar (HasAppearanceLoaded, max 8 s) before copying it; a copy with under 10 parts is thrown away (plain Mannequin shows) and retried (2 s x5, then every 10 s, max 30). StandV6Client zeroes every joint Transform when it takes the rig for the flex. Pack title TextSize 84 -> 72, centred on the "+" (canvas 485).
- **Reason:** founder: at join the stand showed a bare 5-part body. Testing found a second bug: the copy stood bent over (torso 28 deg, head 44 deg) because the cloned Motor6Ds kept the avatar's animation frame and replayed it once StandV6Client unanchored the limbs. Title: the header floats 4.5 studs in front of the board, so from the front its "N" met the board edge.
- **Where:** Studio StarterPlayerScripts AuraStandClient (youCopy, add) + StandV6Client (jointsOf); vault Art/NorthStarStand/AuraStandClient.lua, 6/StandV6Client.lua, 6/patch_v6g_plus.luau; shot play/v6g/front_title_margin_upright.jpg.
- **Checked:** two fresh Play joins with no manual help: the copy had 73 parts from the first sample, head/torso up 1.00 for 15 s; front shot title inside the board. Not published.
- **Don't:** clone a character for display without resetting Motor6D.Transform if anything unanchors it later.

## 2026-12-08 v12q/v12r: snow off under the NORTH STAR window, gift title fits, peppermint 30 deg right, card art self-heal (store-design, saved v3130)
- **Decision:** (1) LimitedShop sets player attribute HideWorldSnow while its window is open; BlizzardClient clears + stops its camera snow while it is set. (2) Kit.Modal titles without tabs shrink (min 16) to fit left of the coins pill / X and grow back to 30. (3) Kit.FancyTitle puts the stripes on a SQUARE box so rotation 30 = a true 30 deg lean to the right everywhere NORTH STAR shows. (4) StoreClient preloads the 7 aura card pictures on every device and retries a card picture that hasn't loaded with a fresh `&r=` id.
- **Reason:** founder + owner: snow drifted over the product shot; "GIFT NORTH STAR (LIMITED)" ran under the X; "the north star peppermint animation needs 30 degrees tilt to the right side" (a wide box only gave ~23 deg); the owner's LIMITED card had an empty black middle (art not loaded; phones skipped the Store preload).
- **Where:** Shared/UI/Kit (Modal fitTitle, FancyTitle fit), Shared/UI/LimitedShop (saveCamera / restoreCamera), StarterPlayerScripts/BlizzardClient, StarterPlayerScripts/StoreClient (aura-card block). Patch notes: Art/StorePasses/patch_v12q_snow_title.lua.
- **Checked:** Play at 844x390, 1334x750, 1024x768, 1366x768, 1600x900, 1920x1080, 2560x1440 + live resize: gift title 28 px with a 26-28 px gap to the X; stripes box square and centred; card art loaded. Forced storm: snow off while the window is open, back on close. Shots: Screenshots/store_v12_2026-12-07/v12r_*.
- **Don't:** put the stripes back on a wide box (the angle flattens and the ends go solid); key the Store picture preload on device type again.

## 8 Dec 2026: ABSOLUTE ZERO / WHITEOUT dev products created (creator-hub-ids)
- **Decision:** created 4 dev products, managed pricing OFF, icons from `GYM ARC/Art/AbsoluteZero/icons/`. Limited_AbsoluteZero = 3741461967 (ABSOLUTE ZERO Aura 799), Limited_AbsoluteZeroHalo = 3741462219 (Halo 799), Limited_AbsoluteZeroPack = 3741462388 (Pack 1,299), Limited_Whiteout = 3741462512 (WHITEOUT Aura 299). No Gift_ twins.
- **Reason:** owner chose "4, gifting built in". Products, limiteds included, are gifted through their own prompt (PassSocialService GiftSend -> LimitedService.Buy for the recipient); Gift_ twins exist only for passes.
- **Where:** Creator Hub, universe 10769199336.
- **Don't:** upload the icon before typing the name on the create page; Creator Hub prepends the filename to the name (happened on Halo, renamed).

## 2026-12-08: plate-buy live bug ships with the full update (owner)
- **Decision:** no early hotfix publish. The plate-buy fix (BUY at Coach Dex in every gym, every silent refusal gets a reason) ships with the full update (~9-10 Dec), together with North Star, the v7 stand, the Store fixes and the Christmas REWARDS redesign.
- **Reason:** a publish ships everything in Studio; an early one would launch the North Star limited (real stock and end date, can't relaunch) unfinished before the 12-13 Dec ad push. Owner chose "Wait for full update".
- **Where:** plates-vip worker (PumpShopService.buy place check, PlateForgeUI, PlayerData.BuyPlateTier).
- **Checked:** cause found by code read (server checks PlateForgeCounter, only the starter FrontDesk has one).
- **Don't:** publish partial work to rush one fix when the Studio holds an unfinished limited.

## 2026-12-08 v12s: PASSES cards in the aura-card style, honest live prices, default pick, peppermint shared clock (store-design, saved v3136)
- **Decision:** PASSES cards wear their pass colour, a short perk + icon, the live Roblox price slab, Gift, OWNED; the store chrome is kept. Rows never half-cut (whole rows + scroll cue). Default pick = first unowned featured pass. Peppermint and other FancyTitle animations run on one os.clock() clock.
- **Reason:** owner: "this page also needs fixing, its outdated" (cards and prices) and "smooth for 2 seconds and then it jerks". The jerk was the Store rebuilding the AURA BOOSTS rows, which reset each label's own timer.
- **Prices:** every live pass price is 10% under Config (249->225, 149->135, 299->270, 199->180, 249->225, 39->36, 349->315, 399->360, 99->90, 149->135). The Store shows the live price (honest). Bundle 315 vs separately 450 (225+225, live) is true. VipCoinsPack hidden for VIP owners by design. MOST BOUGHT on AUTO REP is backed by sales (top pass by 30-day revenue). 1/6 SET is the real owned count.
- **Where:** `Art/StorePasses/patch_v12s_passes_cards.md`; StoreClient `dressPass12`, `PERK12`, layoutCards passes12, MoreCue12; Kit FancyTitle loop.
- **Checked:** 7 sizes as a live resize, cue end/top, gift round trip, 12.7 s video with no jumps.
- **Don't:** give a label its own animation timer that a rebuild can reset; add a second name over pass art that bakes its name; anchor the scroll cue to the grid's parent (Body is taller and holds the footer).

## 2026-12-08: Plate FORGE MOMENT v2 = an EEVEE flipbook in a kit card (worker lift-fx, owner "the plate forging animation is so bad")
- **Decision:** the plate buy moment (PlateForgeUI.playMoment) is now an EEVEE flipbook in a kit card, about 2.55 s (48 frames at 32 fps, 256 px, 3 sheets of 4x4, preloaded at join and on every PLATES tab open, plus an extra flash sprite on each strike):
  - The strikes are a flipbook rendered in Blender from gated meshes: an anvil, a hammer, spark streaks and ember chips (from a Gemini sheet + spec; IoU anvil 0.92-0.97, hammer 0.81, spark 0.92). Bloom and a flash light give real glow. It is 27 frames at 22 fps, in 3 sheets of 3x3.
  - The 3 hammer strikes are visible, each with a clank and a 3 px shake.
  - Then three stills of the same shot: a hot plate fades off a white plate tinted to the tier colour (it cools), with a hiss and steam.
  - A ring in the tier colour, then a reveal card with the plate name and "+N heavier weights on every machine". No extra toast.
- **Reason:**
  - The old moment was blocks in a ViewportFrame: no hammer seen, UI-dot sparks, no glow, a plain stamp and a full-screen button that ate repeat BUY taps.
  - The founder banned ViewportFrames (owner: laggy, no good lighting).
  - The in-world option failed the gym check: there's only one Coach Dex counter, the shop opens from anywhere, and the shop window covers the middle of the phone screen.
- **Where:** vault `Art/PlateForge`:
  - scripts: build_forge.py, render_flip.py, pack_flip.py, ForgeMoment.luau;
  - ids.json; install_forge.luau swaps the PlateForgeUI moment section by text.
  - Study: Research/forge_moment_study_2026-12-08.
- **Don't:** use a ViewportFrame or a full-screen input catcher (repeat buys must go through); repeat the reveal in a toast.
- **Play fixes (v3160):** card 270→210 px at (0.5, 0.47) and banner at the card bottom (at 844 the old card ran under the top bar). While a flipbook sheet hasn't loaded (ContentProvider:GetAssetFetchStatus), the anvil stills show instead of a blank cell; in Studio the first buy right after join is still blank for about 0.8 s. Checked: Play 844 fast repeat buys + first buy on phone then PC (`Art/PlateForge/play/`).

## 8 Dec: North Star aura, light only, no green (owner: "why my aura look so bad")
- **Decision:** the North Star lift kit is `lightOnly` (no ForceField aura shells, no speed-lines mesh while lifting). No green anywhere on North Star: ice #A8E6FF where green was, ground ring red, lift floor glow red, crack deep red. Beams max 60% opacity, Brightness 1.4, narrower (pathW 0.42). Trails Brightness 1.4, start ≥30% see-through. Body spiral 2 and path warm gold (pale white/ice at low alpha read as grey paper). Hand trails use the soft ribbon texture, gold→red, MinLength 0.3 (no still slabs).
- **Reason:** the owner's shot showed a solid teal belt (inner ForceField shell, AuraInner green), a pink swoosh (outer shell) and pale strips (SpeedLines mesh + hard-edged trailA hand trails), plus a green ring. Blade Ball's look is soft gradient-alpha light, never a flat fill.
- **Where:** `ReplicatedStorage.Shared.Config.LiftFX` (NorthStar), `Shared.VFX.LiftFX` setDrive, `Shared.VFX.NorthStarFX`; vault `Art/LiftFX/`, `Art/NorthStar/NorthStarFX.luau`. Saved v3145.
- **Checked:** Play, same 3/4 back angle as the owner's shot: `Art/NorthStar/play/fix_8dec/aura_before_after.jpg`, `aura_vs_bladeball.jpg`. Console clean.
- **Don't:** bring back mesh shells or white/ice low-alpha ribbons on this aura; no green on North Star.

## 8 Dec: North Star stand v7 moved to the starter hall centre at Gym League proportions
- **Decision:** the stand moved off the wall slot (x 5.6..20, z -4) to the open floor in the middle of the starter hall: platform centre (-6, -50), yaw 195 (front turned 15 deg toward the spawn), KITROT identity. GL layout 1:1: 20x16 red-neon lower tier + 12x8 gold-neon upper tier, A-frame behind the body, swirls x1.6 either side of the head, corner boards x1.4 on posts aimed at the approach (NS_StandApproach) by BoardPlacer, front step (BUY on the slope, NORTH STAR PACK on its face, E prompt), stats front-right (yaw -15), one floating BillboardGui header stack (icons + "+", name, stock, price). Stand aura at 1.4x (AuraScale; NorthStarFX `scale` option, players stay 1x).
- **Reason:** owner: "whys our one not same as gym league", "gym league pack area is wide and our one almost has no space". Candidates A hall centre / B street plaza / C Winter Yard (`Art/NorthStarStand/play/v7/spot_*`): A is the first big thing the spawn sees, has 40x34 free floor (8+ studs round the platform), ceiling 16; B is out of sight from the spawn and already has a landmark; C is the event's own yard.
- **Also:** Legend visit spot moved (-8, -44 was on the new platform) to (24, -40), facing the spawn (Config.Legends). Old wall slot: the 4 GarlandMesh pieces went back (wall was bare). The stand copy ("you, wearing it") now re-copies when your look changes after the first copy (the game dresses/sizes the body after the Roblox avatar loads; the first copy was the raw avatar), at most 3 times.
- **Where:** Workspace.Gym.NorthStarStandV6 / NorthStarStand; backups ServerStorage.NS_v6_Snapshot_8Dec, NS_v7_Removed; kit ServerStorage.NorthStarStandV7Kit (asset 96833043441668). Vault `Art/NorthStarStand/v7/` (install_v7.luau, layout_v7.md), AuraStandClient.lua. Saved v3149.
- **Checked:** MapAudit CLEAN (V6 + stand). Play daytime: `play/v7/compare_after_a.jpg`, `compare_after_b.jpg`, `v7_day_spawn.jpg`, `v7_stats_close.jpg`.
- **Don't:** put spawn spots (legends, events, onboarding) inside x -18..6 / z -61..-39; put the stand back on a wall.

## 2026-12-08: North Star "Bigger and flashier" = an add-on (NorthStarBig) on top of north-star's v5 light aura (worker lift-fx)
- **Decision:** a separate module `Shared.VFX.NorthStarBig`, attached by 3 small hooks in NorthStarFX (Attach in Build, LOD in `_apply`, Destroy). Idle: 6 star-blade wings fanned behind the upper back (about 3x body width, swaying on phase-offset keys), a big halo with a turning 8-point flare behind them, and 2 counter-rotating spiral vortexes at the hips. Bursts: `LiftKits.NorthStar` (Config `custom = "NorthStar"`). A rep plays a star flash, a crest shockwave ring and 6 sparks, and the wings flare; it replaces the default pop. A crit plays a giant flash and flare sprite, 2 rings and 16 sparks, and the wings flare wide; it returns false so north-star's star-crest critical still plays under it.
- **Reason:** owner's direct call. Blade Ball limiteds read from across the map because of one huge silhouette (wings/blades) plus motion; ours was clean but small. An add-on keeps the v3145 clean base untouched.
- **Where:**
  - Art/NorthStarBig/:
    - Gemini sheet + build_spec.json;
    - regions.py (2D fit; IoU blade .97, ring .95, vortex .98, flash .91, spark .87);
    - build_nsb.py (Blender);
    - mesh asset 106547922437151;
    - NorthStarBig.luau, NorthStarKit.luau, make_install.py → install_nsb.luau.
- **Checked:** offline gates (gate/compare_front_final.png), then Play v3160: 3/4 back + front + rep/crit bursts (`Art/NorthStarBig/play/aura_bursts_run1.mp4`, sheet_run1.jpg).
- **Play fixes:** scale by character HEIGHT only (`GetExtentsSize().Y/5`; NorthStarFX `_kb` uses width and was 2.6 on muscle arms, so the wings filled the screen); bladeScale 1.0, vortexScale 0.85, transparency gold .7 / white .5 / ice .7 / red .62; own wings fade to 50% when the camera is within 6-18 studs; star flash sits 2 studs toward the camera (it hid in the chest); attach only to characters in workspace (LimitedShop previews get no wings). The imported blade is mirrored on X (tip at +X). Known: the vortex is 504 tris (over the 300 spec); north-star's stand mannequin wears the wings too.
- **Don't:**
  - Don't make the pieces opaque. They are Neon at 0.5-0.7 transparency.
  - Don't resize parts every frame (only when the scale changes). Use one BulkMoveTo per frame.
  - Don't show it on more than 2 other wearers (crowd rule).
  - Phones/others get 4 blades and no vortex blooms. LOD 1+ turns it off.

## 2026-12-08: Store v12t: no fit flash, no flicker, flat Buy/Gift v3, ring Robux (worker store-design)
- Decision: labels stay hidden until first fit; refresh never refits/rebuilds; Buy/Gift = flat slanted kit v3 with the kept gradient + heavy italic font, padded; Robux = hollow hex ring with dark ink; picked card = outline + pulsing tinted glow.
- Reason: owner: text showed unfitted ~300 ms, "2x EXP" flickered, buttons not Blade Ball shape and text didn't fit the frame, Robux icon hard to see.
- Where: Kit (Fit, Slab, SetSlabStyle, SlantTag, GiftTile, RobuxMark, FLAT12), Pieces robux, Config.UI, StoreClient. Saved v3152. Notes: Art/StorePasses/patch_v12t_plan.md, Art/UIKit/flat_8dec/ids.md.
- Checked: Play 844 + 1920, video frame-diff, tab-switch frames.
- Don't: bring back the lip/ring/gloss or the blue shade from the owner sketch (it was only the shape); don't call Kit.Fit on every refresh.

## 8 Dec 2026: North Star stand v7 off the hall centre (spot A), board names, the copy's shoulders (north-star, v3156)
- **Decision 1 (spot):** the stand moved from the hall centre to the east wall, back to the Pro Gym glass, facing the hall (founder picked A of 2 candidates; owner: "bad idea to put it RIGHT in the center of starter gym"). Leg Presses 2 studs west (8-stud lane), Crunch Benches to the back row, 2 Presents + a Bauble + a pendant lamp moved off the stand / header, Stats scaled to 1.0 (it covered the gauntlets name), Legend visit spot back to (-8, -44) (at (24, -40) he blocked the view). Layout table: `Art/NorthStarStand/v7/layout_v7.md`.
- **Decision 2 (labels):** no code-drawn pills on the art boards: the item's name is outlined white text on the art (GL style).
- **Decision 3 (shoulders):** the stand's "you" copy (AuraStandClient youCopy): (a) the cloned Humanoid's AutomaticScalingEnabled is turned OFF before parenting: it rebuilt every part and joint (C0/C1) to default R15 sizes, undoing the game's widths (torso 2.0 vs your 2.96); (b) the cloned live EditableMesh muscles (they draw nothing in a clone) are dropped and the copy gets the stage meshes (MuscleRig static=false, welded, from your MuscleG); (c) it waits for BodyVersion before copying, and the re-copy check compares the torso part's size.
- **Checked:** Play, the copy's UpperTorso size and RightShoulder C0/C1 equal the real player's; front close-up side by side. Only a big avatar tested (the fix copies whatever the real body is).
- **Don't:** use `static = true` for a copy that StandV6Client poses (it unanchors the copy: anchored stages are left behind). Don't put the Legend spot between spawn and the stand.

## 8 Dec 2026: North Star Gauntlets v2 in game (worker north-star-pack, v3166)
- **Decision 1 (import):** the v2 meshes (5,464 tris, 46 pieces, gates outer/front/top IoU 0.903/0.905/0.909) imported with the 3D Importer (group creator), raw: no baked turn, kinds keep `turn = 180 round Y` (star at -X, thumb at +Z in the import). Styled by `Art/NorthStarGauntlets/v2/install_templates.lua`; v1 templates kept in ServerStorage.GearBackup (`*_v1`). The importer kept the glb's own stripe texture on NSG_Cuff.
- **Decision 2 (two bodies):** the FIST is welded to the hand, the CUFF (NSG_Cuff* pieces) to the forearm (Gear.Build). The forearm bends at the wrist; a cuff on the hand had big forearm muscle swinging through it.
- **Decision 3 (fit, Gear fitGauntlet G7):** sizes from what you SEE (MuscleMeshes): fist k = max(1.45 x hand, 0.82 x forearm), cuff c = max(1.3 x forearm, k) centred on the forearm muscle; the cuff's narrow band (0.81 c) must clear a rounded muscle (1.0 and 1.15 let it show). A plain box forearm uses its DIAGONAL (corners poked a slit down the cuff of a default avatar). Wrist ring 0.2 k below a muscle mesh's rounded end (else the muscle shows through the fist's tapered top) or 0.12 k into a plain forearm; cuff neck 0.14 k inside the fist (no open ledge). Measured through the wrist joint's REST offsets (Motor6D C0/C1 or AnimationConstraint attachments), so the idle animation doesn't refit it.
- **Decision 4 (glow):** GauntletFX v2: ruby + 4 emeralds go Neon 0.32 s on each rep; the star's soft glow is a billboard pulled 0.6 star-size toward the camera (centred in the star's plane the fist hid it).
- **Checked:** Play, shipped code, player (362M EXP), a big muscled body (Bruno's look, static clone) and a default R15 avatar; owner angle front 3/4 + star close-up next to the icon: `Art/NorthStarGauntlets/v2/gate/play/`. Rep pulse switches materials (screen capture too slow to catch the 0.32 s peak).
- **Don't:** weld the cuff to the hand again; size a cuff from a box part's width; test fits on a walking NPC (Bruno carries a log: his arm pose changes every frame).

## 2026-12-08: Store v12u: one Buy per window (worker store-design)
- Decision: the detail panel holds the only Buy (v3 slab) + Gift tile; every card, the feature card too, shows only a green price bar. Perk lines that repeat the card art's own words are dropped; art shrinks above the labels on small screens.
- Reason: founder review of v12t: Buy shown twice (panel + feature card), labels on the art's baked words at 844, NORTH STAR stats see-through.
- Where: StoreClient (buy, giftBtn, dressPass12), Kit.SetButton/Slab/GiftTile, LimitedShop stats. Saved v3167.
- Checked: 7 sizes + live resize, shots v12u_*.
- Don't: put a Buy word or second Buy on a card; don't assign StoreClient.Source (over 200k: use multi_edit).

## 2026-12-08: North Star gets a serpent dragon (owner)
- **Decision:** a low-poly North Star serpent dragon coils around the player as the aura centrepiece and replaces the wings. Wings v2 stays as the fallback behind Config.LiftFX northStarCentre.
- **Reason:** owner: "wanna make north star have like a creature, like a north star serpent dragon". A creature is a stronger showpiece than the wings.
- **Where:** ns-gauntlets builds it (model-from-sheet, segmented, <=3k tris, client-only); lift-vfx wires the hook.
- **Checked:** not yet.
- **Don't:** run the dragon and the wings at the same time; let it cover the owner's own face.

## 2026-12-08: North Star wings v2 = star-ray claws (worker lift-fx, founder review of v3160)
- **Decision:** the 6 broad blades became 6 CLAWS: a red spine (#A3162B) bending twice outward into a gold blade tip with a white-hot core. Each stroke = a whole spark-streak diamond (NSB_Spark_gold middle + NSB_Spark_ice ends, cloned together and stretched per axis), 4 diamonds per claw, 48 parts for 6 claws. Fan +-38/70/104 deg, bladeScale 0.6, r0 0.7, sweepBack 0.08. No idle halo (crown flare only on bursts), "ice" = warm white #FFF1C8 everywhere, vortexes half size (0.42) and spin 4.2, bloom fainter. Your own claws: at most 45% from behind (camera look . body look). The stand mannequin keeps the wings.
- **Reason:** founder: v1 read as lime paper leaves with hard white outlines, the grey notch squares looked like missing textures, from behind it was a yellow haze over the body, and the vortexes were big lollipops. Target: Blade Ball claws, with the body clear.
- **Where:** `Shared.VFX.NorthStarBig` (vault `Art/NorthStarBig/NorthStarBig.luau`, update_nsb_v2.luau). Saved v3170.
- **Checked:** Play front, front 3/4, 3/4 back, back, and the stand: `Art/NorthStarBig/play/v2/` (aura_v2_vs_bladeball.jpg, wings_v2_angles.mp4, v2_stand.jpg). Console clean.
- **Don't:** stretch NSB_Spark_ice alone: it is only the two pointed ENDS, and gave floating arrowheads ("confetti", v2_before_fix_confetti.jpg). Don't let the rays sweep toward the camera or reach more than about 6 studs: the play camera ends up inside the fan.

## 8 Dec 2026: North Star stand swirl stars + discs (north-star, v3171)
- **Decision:** the two big swirl stars are bright gold Neon (FFD45A x0.9) with a small warm PointLight (they were dimmed to 0.26 with every Neon part in the v6 build and read as brown cut-outs); the swirl discs are deep Christmas red (C8102E x0.55, T0.35) with a smaller white core (T0.55) and red-to-white particles (were washed-out pink). Their NeonOrig is renamed SwirlOrig so StandV6Client's drop-colour repaint leaves them alone. Patch: `Art/NorthStarStand/v7/patch_v7_swirl.luau`.
- **Checked:** Play, front + star close-up (`play/v7move/swirl_*`). Boards still read in front.

## 2026-12-08: North Star serpent dragon v1 built (worker ns-gauntlets, saved v3173)
- **Decision:** the dragon replaces the wings. Config.LiftFX.northStarCentre = "dragon", so NorthStarBig builds no claws. It is a 14-piece segmented MeshPart dragon (Head, Seg01-12, Tail; 2,878 tris; template ReplicatedStorage.GymAssets.NorthStarDragon). The client module Shared.VFX.DragonAura makes it follow its path around the player.
  - Idle: a 7 s helix coil that dips and tightens on the camera side, so it never covers the owner's face.
  - Rep: a 4x surge.
  - Crit: a rising spiral over the head with a roar light flash.
  - The local player's dragon updates every frame; other players' at 30 Hz. Hidden past 60 studs and on graphics quality below 3.
- **Reason:** the owner said "wanna make north star have like a creature, like a north star serpent dragon".
- **Where:** `Art/NorthStarDragon/` (build_dragon.py, gate_iou.py, DragonAura.luau, sheet/, gate/). In Studio: StarterPlayerScripts.DragonAuraClient.
- **Checked:** Play on the muscled avatar, the stand mannequin and a thin default R15 dummy (gate/play/*.mp4). Silhouette IoU against the sheet: side 0.85 (body 0.90, head 0.75), top 0.74. The sheet's top view doesn't match its side view.
- **Don't:**
  - Don't drop the FLIP: the 3D Importer brings the meshes in facing +Z.
  - Don't call DragonAura from MCP Client execute_luau: it gets a separate require copy. Use the workspace attribute TestDragon instead.
- **Still owed:**
  - IoU 0.90 on the head;
  - a video next to a Blade Ball creature aura;
  - a phone frame-time check (Studio ran at about 47 fps overall).

## 2026-12-08: the gauntlet fist replaces the hand, never adds length (owner, worker ns-gauntlets, saved v3176)
- **Decision:** in Shared.Gear fitGauntlet:
  - The fist's length = the visible hand's length (LEN_K 1.0). It is measured over the template's real knuckle end (fistMin), not ±0.5.
  - The knuckles sit 0.02 below the hand's bottom (TIP_LOW).
  - A big forearm makes the fist wider and deeper (k), never longer.
  - The star and ruby keep a uniform scale.
  - The cuff still overlaps up the forearm.
- **Reason:** the owner said "also the gauntlet makes my arm look so long". The fist hung below the hand, toward the knee: shoulder-to-tip was +27%.
- **Checked:** Play, front view, shoulder to tip along the arm: muscled player +0.7%, default R15 +1.0% (limit ±5%). Image: `Art/NorthStarGauntlets/v2/gate/armlen/before_after.jpg`.
- **Don't:**
  - Don't size the fist's length by k or by the forearm.
  - Don't hang the wrist ring below the forearm muscle (the old WRIST_MUSCLE).

## 8 Dec 2026: North Star bay at the end of the starter hall + matte stand floor (north-star, v3179)
- **Decision:** The North Star stand gets its own bay (option a, founder pick). The back wall opens at x -21..23 into a 44 x 28 room (z -90..-118). The stand sits centred at the end of the aisle, facing spawn. The east side is a 13.8-wide walk to a new yard doorway (x 11..22) marked by the candy-cane EntranceArch at 0.6 scale. The bay copies the hall's own parts (brick, floor tile, concrete ceiling, beams, skirting, cornice, roof seams, parapet, pendants, fills, garland), so it reads as part of the hall. Spot A is filled by moving the cardio group 20 studs back. Stand: matte dark-wood stage with one thin low red trim and a gold inlay ring; the Edit defaults now show the pack (BUY 1,299, gauntlets board, dressed fallback mannequin); header icons are ~1.5x bigger.
- **Reason:** Owner: "the floor of that north star place look weird and also do we need to expand starter gym just so that the north star pack place doesnt look weird". The stand was cramped at the east wall, and the platform read as glossy glass.
- **Where:** Workspace.Gym.StarterGym.NorthBay (new). Shell.BackWall, Skirting and Cornice split; Town.GymFront parapet split; Xmas.Opening window/door pieces parked in ServerStorage.Removed_NorthBay_v7; Yard SnowFloor and SnowFall split around the bay. Scripts and the full layout table: `Art/NorthStarStand/v7/patch_v7_bay1_shell.luau`, `patch_v7_bay2_decor.luau`, `layout_v7.md`.
- **Checked:** In Play, pathfinding from spawn to the bay, through the door and to the yard tree succeeds. MapAudit is clean on the stand, the bay, the garland and the lamps. Shots in `Art/NorthStarStand/play/bay/`.
- **Don't:** Don't put the bay floor back at 0.15: the yard's stone path mesh (top 0.28) runs under it. Don't remove BayYardDoorFill's XmasHide; it closes the door when the event (and the yard) is off. Don't clone `Snow.SnowFall` by FindFirstChild: there are 8 emitters with that name, and the first is a small window one.

## North Star claws v3 = sheet-built Blender mesh claws (8 Dec 2026, worker lift-fx)
- **Decision:** the wings' claws are now one Blender mesh per claw (GymAssets.NorthStarBig.Claw, asset 81583227787066, 6 MeshParts, 434 tris): a matte crimson thorned spine with gold collars, a dark-gold socket and a Neon gold crescent blade with a white cutting line, a dark-gold rim and a needle tip. VFX on the mesh: needle sparks off each tip (5/s yours, 3/s others or phone, plus 1-6 per rep/crit), a 0.16 s Trail on the blade edge, a crackle Beam from the socket to the tip on bursts, and one Highlight outline (Occluded) for the claws model. The v2 star rays stay as the fallback when Claw is missing.
- **Reason:** owner vs Blade Ball: "sharp quality, not blurry ... our one dont even have the sharp tip spike with vfx". Stretched spark diamonds can't make a hooked needle tip; a real mesh can.
- **Where:** Art/NorthStarBig/claws_v3 (study, Gemini sheet, prep/build/render scripts, install_claws.luau, play/claws_v3_vs_bladeball.jpg); Shared.VFX.NorthStarBig (saved v3180).
- **Checked:** in Play (v3180) close-up at the same zoom as Blade Ball: crisp edges, needle tips, sparks and crackle fire. From behind your own claws fade to 45%. Others hide past 60 studs.
- **Gotcha:** the glTF import came in mirrored on X and turned 3 deg on Y. The installer fits the part centres against build_report.json (180 deg Y turn, error 0).
- **Don't:** go over budget again without saying so (434 tris vs the 250 asked: the thorns and collars are what read as detail). Claws only show when Config.LiftFX.northStarCentre = "wings"; on 8 Dec the live value is "dragon".
- **Still behind Blade Ball:** flat yellow blades (no glow gradient), one prong per blade (Blade Ball: layered serrated prongs), plain red rod legs (Blade Ball: dark legs with glowing cracks).


## 2026-12-08: North Star dragon v2 = PEPPERMINT + sharp mesh VFX (owner, worker ns-gauntlets, saved v3182)
- **Decision:**
  - Recoloured and rebuilt as a peppermint candy dragon:
    - white body with bold red helix stripe bands;
    - upright white dorsal spikes with red tips;
    - small mint gems at the joints;
    - a red-and-white swirl disc on the forehead with a small gold star and ruby;
    - white horns with gold tips, red/white striped mane spikes, sharp fangs, whiskers with mint tips;
    - a sharp gold 4-point star on the tail.
  - Gold only on the horn tips and the stars. Mint only as accents. The gold joint rims are gone.
  - 2,572 tris (was 2,878).
  - VFX are small and sharp. Sparks are clones of the dragon's own Blender star mesh, spinning and shrinking: gold/white off the tail, mint off the whisker tips. A thin gold→mint trail comes off the tail. Rep makes a crackle of shards; crit makes a head burst plus one big star flash.
  - Only the local player's dragon gets sparks.
- **Reason:**
  - The owner said "the north star serpent should have the pepermint color (the north star bundle is a peppermint themed christmas color bundle)".
  - The owner also said that, against Blade Ball, "our one dont even have the sharp tip spike with vfx looking nice".
- **Where:**
  - `Art/NorthStarDragon/build_dragon_v2.py` and `run_v2_headless.py` (headless Blender 3.6; the owner's Blender was closed).
  - Sheets: `sheet/turnaround_v2_peppermint.png` and `exploded_v2_peppermint.png` (ChatGPT; Gemini hung on "Creating your image").
  - `DragonAura.luau` (v2).
  - In Studio: GymAssets.NorthStarDragon (Version "v2 peppermint"). v1 is kept in ServerStorage.Backups.NorthStarDragon_v1.
- **Checked:**
  - Silhouette IoU against the v2 sheet: side 0.837 (body 0.913, head 0.686, tail star 0.684), top 0.742. The sheet draws the swirl disc as a full circle in all three views, which no single disc can match.
  - Play: idle, rep and crit; the head and tail close-ups read crisp. Studio ran at 44.9 fps while recording.
  - Image `gate/play/dragon_v2_vs_bladeball.jpg`, video `gate/play/dragon_v2_peppermint.mp4`.
- **Don't:**
  - Don't use blurry sprite VFX here.
  - Don't put gold back on the body rims.
  - Joints: the importer turns pieces 180° about Y. Roblox piece space X = −blender x, Y = blender z, Z = blender y.
- **Still open:** Blade Ball's blades have glowing white-hot edges and ours don't. A Neon edge-line pass on the spikes and horns is the next step.

## 8 Dec 2026: starter hall back wall to z -124, North Star showroom, yard re-lay, live STOCK (north-star, v3187)
- Decision: the whole back wall moved from z -90 to -124 (one roof rectangle at 16); the stand sits dead centre in a walnut-floored showroom with a red carpet, 3 warm stage spots, cane pillars, two decorated trees; big clear windows in the back, west and east walls; the yard side is a shop front with a NORTH STAR sign, garland and peppermint band; Cane Shop at the end of the W spoke; live "STOCK x/y" + drain bar + "x LEFT".
- Reason: owner rejected v3179 (dark corridor, off-centre stand, brick box, path into a wall, shop in the pines, "fog" = my moved mirror) and asked to see the Winter Yard and Strongman yard from the dumbbell rack, plus Gym League's stock count.
- Where: Gym.StarterGym.BackHall (Walls, Windows, Trim, Structure, Showroom, YardFront, pendants), Props/Machines back row, Xmas.Yard, StandV6Client paint(). Layout: Art/NorthStarStand/v7/layout_v7.md "Back hall v8". Shots: Art/NorthStarStand/play/backhall/.
- Checked: MapAudit clean (see layout note), Play pathfinding all Success, stock 87 and 14 shown in Play.
- Don't: put terrain-adjacent floors in without clearing the terrain voxels that straddle the wall (smooth terrain bulged through the 0.32 floor by the west wall). Don't put showroom decor in the yard-door lane. The Strongman yard's plywood hoarding is part of a merged mesh (Look.LightTower Remodel_mtown275): it still screens part of the west view.

### 8 Dec - North Star back hall v8 founder fixes
- **Decision:**
  - parked the StrongmanYard LightTower merged mesh (Remodel_mtown275, it holds the plywood hoarding) into Removed_NorthBay_v7.v8_backhall;
  - moved the CHRISTMAS STRONGMAN banner from z -76 to z -46.
- **Reason:** the plywood blocked the west windows' view of the Strongman yard, and the banner covered the stand header from spawn.
- **Where:** v3188.
- **Checked:** Play shots 1, 2 and 5 re-taken. The "giant white star" in shot 5 was the test avatar's own North Star aura crown flare next to the camera, not anything on the map.
- **Don't:** don't put the hoarding mesh back in front of the hall windows.

### 8 Dec: NORTH STAR window, model is the hero (v12v)
- Decision: the left 38% column holds stats + a 46 px Buy/Gift row + compact tiles; the preview gets the full right side (~2x taller). No item picture inside the Owned slab.
- Reason: owner "in our one, the preview is so small and the buttons are so big" (GL-style limited screens: the model dominates).
- Where: ReplicatedStorage.Shared.UI.LimitedShop (OnTopbar layout, sizeTiles, frameCamera hh 1.14). Vault: Art/LimitedShop/LimitedShop.luau, Art/StorePasses/patch_v12v.lua.
- Checked: 7 sizes + live resize, saved v3190.
- Don't: put the tile row back under the preview (it makes the body height-bound again) or make the Buy slab taller than the Store panel's.

### 8 Dec (worker: hat-size) Santa hat on every NPC during the Christmas event
- **Decision:** one server script, `ServerScriptService.NpcSantaHats`, puts the Santa hat (the same `XmasItems.SantaHat` mesh, reused) on every NPC while `Advent.Active()` is true. That covers the launch, the `Xmas_Enabled` kill switch and `Advent.EndsAt` (7 Jan 2027). It checks once a minute and takes every NPC hat off by itself when the event ends. It hats Workspace NPCs (at start and any spawned later, 1 s after they appear so the spawning service finishes dressing them) and the templates clients clone: `TrainerModels` (watched, because TrainerService rebuilds it after start), `StoryBullies` and `CoachPortrait`. So followers, portraits, the roll cinematic and the intro bullies wear it too. The hat is named `XmasNpcHat`; no lights or particles.
- **Fit:** the hat scales uniformly by head height ÷ 1.2 (mesh, bones and attachment), and is welded at the head's HatAttachment (one is made at the head top if missing). Over big hair it lifts by 0.5 × (how far the hair pokes above the head − 0.15), capped at 0.45 × scale. The lift is baked into the hat's own HatAttachment, so TrainerService's re-weld by attachment keeps it. If a re-dress drops the hat or swaps the hair, it is fitted again.
- **Left out:** players, statues / marble / Hall of Fame / showcase figures, copies of real players (`UserId` attribute), the North Star mannequin, and anyone already wearing a Hat-type accessory (Holly's Santa hat, Viking/Spartan helmets, crowns, laurels, halo, hood: a Santa hat would clip through them).
- **Reason:** owner: "we can put the santa hat on every npc in game for christmas".
- **Checked (Play):** 16 Workspace NPCs hatted, plus 15/23 trainer templates (the 8 others wear headgear), 9/9 bullies and CoachPortrait. Close-ups: Gunnar (giant, hair), Tomas (big hair, max lift), Coach Dex (bald giant), Mo (over his cap band), Judges Harlan + Celeste (bald), Marcus (lift lowered from 0.19 to 0.13 after the shot: it floated over his forehead), Zoe. The spawn-eye shot shows Coach Dex hatted at the Plate Shop desk. 0 script errors. Saved as v3192, not published.
- **Not checked:** a follower trainer in the world (it needs an owned trainer), and the hat in the portrait viewports.
- **Don't:** use AddAccessory for NPC hats (Roblox rescales the accessory non-uniformly by body scales), or hat a template only once at start (TrainerModels is rebuilt after start).

### 8 Dec (worker: hat-size) NPC Santa hats: Mo's cap swapped, part-built headgear skipped
- **Decision:** `NpcSantaHats` now hides a plain part-built cap (parts named `Cap` / `CapPeak`: Mo at the Pump Shop) while the Santa hat is on. Its old transparency is stored in the `XmasHatHid` attribute and put back when the hat comes off (event end / kill switch). An NPC with any other visible non-accessory part poking more than 0.1 above the head top is skipped, so the hat would clip nothing. Parts at least 0.25 big count; parts named hair / ponytail / bun are hair, not headgear. That skips Flint (hard-hat model), MoneyCoach (cap), ShadeCoach (hood) and the Frost Titan.
- **Reason:** founder review of the shots: Mo's hat floated over his yellow/black cap band with a gap. The same check covers other caps and headbands.
- **Checked (Play, v3195):** Mo wears the Santa hat right on his head, with his cap hidden (`play_npc/09_mo_AFTER_cap_swapped.jpg`), and the cap is back in Edit. 16 world NPCs hatted, 13/23 trainer templates (BlazeCoach back after the ponytail rule), 8/9 bullies (Flint skipped). Marcus's lift is 0.13 (was 0.19). 0 script errors.
- **Not checked:** a clean after shot of Marcus. In this Play the game's own client code hid his accessories at his machine (hair too, LocalTransparencyModifier 1), so the hat is hidden along with his hair (`10_marcus_after_hidden_by_game.jpg`).
- **Also:** AeonCoach (a laurel built from parts) gets no hat; the cause wasn't traced, and no hat is the wanted result for headgear anyway.

## 2026-12-08: owner's hand layout is final
- **Decision:** the owner re-laid out the starter hall, showroom and yard by hand in Studio. That layout is the source of truth; the layout tables are re-snapshotted from it.
- **Reason:** owner: "i changed layout of almost everything to the one that i like".
- **Where:** GYM ARC/Art/NorthStarStand/v7/layout_v7.md (owner layout 8 Dec).
- **Checked:** pending: a re-snapshot plus a MapAudit report from north-star.
- **Don't:** re-run placement scripts that move the owner's objects; fix audit lines by moving owner-placed things without asking.

## 2026-12-08: North Star dragon v3 = sleek head, slim body, flies in the air (founder review of v2, worker ns-gauntlets, saved v3200)
- **Decision:**
  - **Head:** a sleek Eastern head rebuilt from the v2 sheet's side view in sheet units:
    - a long-snout skull loft with a carved eye socket, brow ledge and slit pupil, plus a separate lower jaw and 4 fangs;
    - 2 swept antler horns a side with sharp gold tips;
    - a mane of 14 separate sharp red/white blades, a white brow point, and whiskers on the sheet's paths with mint stars;
    - the peppermint disc is now a crest wheel standing on the brow, facing the sides, with the gold star and ruby on both faces.
  - **Body:** 60% of the v2 thickness. Clean diagonal bands (slanted rings, 2 ring segments per band). Small sharp swept spine fins replace the big cones. 2,550 tris.
  - **DragonAura v3:**
    - the size comes from the player's head (the dragon's skull is about 1.35x the player's head height long; in Play the head piece was 1.6 x 2.2 studs next to a 1.25-stud player head);
    - the coil radius is torso radius + 2 studs + the dragon's half-width;
    - heights stay between the hips and just above the head, on a 2-wave curve (S-curves); the camera side dips toward the hips, never below them;
    - crit rears up at least 2 studs above the head;
    - the model is parented to a client-made `workspace.DragonFX` folder, no longer CurrentCamera.
- **Reason:** the founder rejected v2. The head was huge and sat on the player, the slabs looked crude (head IoU 0.69), the body lay on the floor like a fat tube, and the zig-zag stripes were noisy.
- **Where:**
  - Blender build: `Art/NorthStarDragon/build_dragon_v3.py`, `run_v3_headless.py`.
  - Head fit: `fit_head_parts.py`, `head_offsets.json`.
  - Gate: `gate_head.py`.
  - Mesh: `mesh/NorthStarDragon_v3.glb`, Open Cloud asset 132182674783399 (group 33151111).
  - Code: `DragonAura.luau` (v2 kept as `DragonAura_v2.luau.bak`).
  - Studio: GymAssets.NorthStarDragon (Version "v3 peppermint slim", HeadLen 3.51); v2 kept at ServerStorage.Backups.NorthStarDragon_v2.
- **Checked:**
  - Head silhouette IoU 0.917 against the v2 sheet (head piece only, cropped at the neck). The whole side view scores 0.67 because the body is slimmer than the sheet on purpose.
  - Play measurements:
    - the closest piece stays at least 3.2 studs from the torso and 4.1 from the head;
    - pieces fly 3.3 to 6.6 studs above the feet (the player is 6.0 tall);
    - during crit, at least 2.55 studs from the head.
  - Shots: `gate/play/dragon_v3_vs_bladeball.jpg` (Blade Ball, head, tail, owner view from behind, front, crit).
- **Don't:**
  - Don't size the dragon from the torso width: that made the v2 head 2.8 studs tall.
  - Don't put client VFX under CurrentCamera: the menu's PLAY button swaps the camera.
  - Don't call `DragonAura.Init()` from a test console: it starts a second sweep in that context and doubles the dragon.
- **Open:**
  - No glowing edge lines on the blades yet (Blade Ball has them).
  - Phone frame time not measured.
  - The dragon is hidden before the player presses PLAY on the menu (camera far away), as before.

## 2026-12-08: Coach Dex = a big storefront, moved 4 studs toward the door (owner, worker dex-shop, saved v3202)
- **Decision:** The small "PLATE SHOP" desk and booth are replaced by CoachDexShop, an 18-stud low-poly Blender storefront (Model 136804674061778, 24 meshes, 6,120 tris) centred at x 20.5 (it was 24.94). It has:
  - a back unit with a glowing drinks fridge, a colour-blocked supplement tub wall, a plates bay and a dumbbell rack;
  - a 12-stud red/gold counter;
  - a striped awning with warm bulbs and a garland;
  - presents;
  - a sign of outlined words "COACH DEX" / "PLATES · SUPPLEMENTS · GEAR", placed with BoardPlacer.

  Quests.CoachSpot is now (20.5, -7.4), so Dex stands behind the new counter in Play too.
- **Reason:** The owner wants Coach Dex to read as a big shop that sells supplements and gear, not only plates, and moved a little to the right (toward the doorway).
- **Where:** `workspace.Gym.StarterGym.Props.CoachDexShop`, `ReplicatedStorage.Shared.Config.Quests` (CoachSpot). The old desk and booth are in `ServerStorage.RemodelBackup.DexShop_8Dec`. Files are in `Art/CoachDexShop/` (build_dexshop.py, place_dexshop.luau, a build note with the layout table, shots).
- **Checked:**
  - Play: E at the counter opens COACH DEX on PLATES.
  - The FrontDesk.Counter part with the PlateForgeCounter tag is reused as the counter collider, so PLATE SHOP GO TO still works.
  - The doorway is 6.15 studs away and the 4x4 standing spot is free.
  - MapAudit: only box false positives from the per-colour meshes, explained in the build note.
- **Don't:**
  - Don't move CoachSpot without moving the shop.
  - Don't delete the hidden Counter part (GO TO uses it).
  - The pendant lamp that was in front of the sign moved to x 30.5 (founder ask, v3206). Keep lamps out of x 11.5..27.5 at z -9.3, or they cover the sign from the spawn or the front.
  - No 3rd bay: the wall has no room (doorway gap on one side, the owner's plant/bin/cat on the other).
  - The Gemini sheet + silhouette gate are still owed when Chrome is back.

## 2026-12-08: North Star dragon v3b = glowing blade edges + phone budget (founder, worker ns-gauntlets, saved v3205)
- **Decision:**
  - **Edges:** one Neon mesh, `Head_Edge` (colour 255,244,222), made of thin 3-sided strips along the top edge of each mane blade (from 30% of the blade to the tip) and along the horns. It follows the Head piece. Blender `build_dragon_v3.py` EDGES; asset 116794429880071.
  - **LOD (DragonAura):**
    - your own dragon runs every frame with full detail;
    - other players' dragons run at 30 Hz with edges and trail inside 30 studs of the camera, at 12 Hz with edges and trail off out to 60 studs, and are hidden past 60.
  - **CPU fixes:**
    - spark parts are pooled per dragon, not Cloned and Destroyed;
    - placing the pieces walks the path once, not once per piece;
    - path points are at least 0.08 studs apart;
    - the quality setting is read once a second;
    - other players' bodies are measured every 5 s, yours every 2 s.
  - **On-device guard:** `DragonAura.StepMs` is the smoothed CPU cost of the whole step. Over `BUDGET_MS` 1.0 on the device itself, spark emission scales down to as low as 30%.
- **Reason:** the founder asked for glowing blade edges and a phone budget with 6 dragons on screen, plus LOD and a hide past 60 studs.
- **Checked (Studio Play, bench `Art/NorthStarDragon/bench_6dragons.luau`, 6 test rigs at 0/8/14/22/35/50 studs + the game's own):**
  - step CPU for 6 rigs: 0.54 ms before the fixes, 0.38 ms after. Your own dragon alone went 0.33 → 0.23 ms. Each other dragon costs about 0.04 ms near, 0.025 ms far and nearly 0 hidden.
  - Phone estimate (×4) is 1.5 ms. The guard keeps a real slow phone under budget by thinning the sparks.
  - Frame time: 17.5 ms baseline vs 18.5 ms with 7 dragons (Studio PC).
  - Edges are on for the 5 near or own rigs and off for the 35 and 50 stud rigs.
  - Edge close-ups: `Art/NorthStarDragon/gate/play/v3b_edges_close.jpg` and `v3b_edges_side.jpg`.
- **Don't:**
  - don't measure the bench with the menu up (the camera is 70 studs away and every rig is hidden, so it reads a fake 0.03 ms);
  - don't call `DragonAura.Init()` from a test console;
  - don't go back to Clone/Destroy per spark.

## 2026-12-08: Coach Dex sign = a modelled hanging marquee sign, not a SurfaceGui plaque (owner: "this is very placeholder", worker dex-shop, saved v3207)
- **Decision:** The flat dark plaque + SurfaceGui words are replaced by `CoachDexShop.CoachDexSign`, a Blender mesh (Model 129613189871735) with:
  - 3D "COACH DEX" letters (gold face, orange return, dark outline);
  - a shaped steel banner backer with a chamfered edge and bolts;
  - a weight-plate emblem breaking the left edge;
  - Neon marquee bulbs and one soft light;
  - ceiling rods;
  - a separate services plate with raised letters.

  The shop mesh was rebuilt without the plaque (Model 82536792660118).
- **Reason:** A SurfaceGui on a flat plate is a grey-box tell. Real shop signs are channel letters on shaped backers, with marquee bulbs for the old-school gym look (study in Research/2026-12-08 Coach Dex shop study.md).
- **Where:** workspace.Gym.StarterGym.Props.CoachDexShop.CoachDexSign. Files in Art/CoachDexShop (build_dexsign.py, build note, shots). The old pieces are in ServerStorage.RemodelBackup.DexShop_8Dec.
- **Checked:**
  - Grey-box render passes.
  - The spawn line of sight is clear.
  - The rods reach the ceiling.
  - It renders in Play.
  - Close-up, front and spawn shots taken.
- **Don't:**
  - Don't go back to text-on-a-plate for shop signs. Signs are modelled: letters, backer, fixings.
  - Don't hang lamps in x 11.5..27.5 at z -9.3 in front of it.

## 8 Dec - North Star stand stock like Gym League
- **Decision:** the BUY pad shows only BUY + price (no "N LEFT"). The floating header shows the stock as a plain "87/100" (light #E9E9EE, dark outline, ~70% of the price's height) stacked tight between the title and the price; no STOCK word, no bar, no colour change. SOLD OUT / ENDED stay.
- **Reason:** owner, 8 Dec: "u did it wrong, it wasnt here. do it like gym league exactly" (GL astral stand: pack name, 2041/3500, price; pad = BUY + price).
- **Where:** StandV6Client paint(); HeaderGui Single/Pack Count + Price positions; BuyGui.Frame.Left hidden, Big re-centred. Saved v3208.
- **Checked:** Edit close-up next to GL (Art/NorthStarStand/play/gl_stock_8dec/ours_vs_gl_b.jpg). Play not run (owner editing).
- **Don't:** bring back the drain bar, the STOCK word or stock on the pad.

## 2026-12-08: Coach Dex shop stock = the game's own assets, plates = hall branded plates (owner: "items should be from our game assets", "plate dont look like our one", worker dex-shop, saved v3213)
- **Decision:** the shop shell (v4, asset 94243008110947) has no generic stock. `CoachDexShop.Stock` holds clones of game items: Mo's labelled Pump Shop jars (4 shelves x 5), held-item tubs on the top shelf, held-item drinks in the fridge and on the counter, the hall dumbbell rack pieces, 16 plates cloned from `Gym.StarterGym.Props.PlateTree` (pegs 25/10/35/5, a 45 + 25 leaning on the counter, a 10 on the counter), kit price-bar tags with coin + Config.PumpShop prices, a register screen with the menu_shop icon, GYM ARC logo boxes.
- **Reason:** owner wanted the shop to sell what the game actually has, and the plates to show our brand + weight label.
- **Where:** `Art/CoachDexShop/stock_dexshop.luau` (re-runnable), `build_dexshop.py` (STOCK=False), shots in `Art/CoachDexShop/shots/stock_*.jpg`.
- **Checked:** front, spawn, counter and plate close-ups: every plate shows the GYM-ARC ring + its weight facing the hall; jars carry labels; price tags readable. Reused meshes, no per-item lights, CastShadow off.
- **Don't:** use `ReplicatedStorage.GymAssets.Plates` for display: their face decals are Transparency 1 so they show bare. Don't add code-drawn price pills: tags use the kit bar art.

## 8 Dec - North Star stand header: GL details, NORTH STAR AURA, sharp GL-style icons
- **Decision:** header stock "100/100" light grey #D8D8D8 + dark outline; price number WHITE (Heavy, dark outline) with the Robux glyph in the theme colour (#E8283C, RichText; drops use their neon); a feathered black ellipse backing (own image 74433208632690, 40% transparent; the kit HeroSoftGlow read as a faint box) behind stock + price, no edge. The aura is called "North Star Aura" / "NORTH STAR AURA" everywhere on the stand (header tile, single-mode title, hero board, stats group); pack and gauntlets names unchanged. Header icons redone GL-style at 512x512 from our real meshes (Blender, headless): gauntlets = the v2 gauntlet pair (107958933394412), aura = the v3 peppermint dragon coiled round a big gold North Star (82767817976062), dark red nebula + red/gold glow in post (`Art/NorthStarStand/icons_gl/compose_icon.py`). Tiles: thin light edge (#FFE6E6, 1.5), no neon frame, ResampleMode Default, Stretch on a square tile.
- **Reason:** owner, 8 Dec: "the stock counter is a bit gray too ... robux icon color is same as the theme color ... a bit of black frame ... transitions smoothly into transparent behind price tag ... pricetag number is white"; "do North Star Aura not just north star"; "icons are so bad, i want it to redesign like gym league's icon and sharp not blurry".
- **Where:** HeaderGui Single/Pack; StandV6Client applyDrop (rich price, light tile strokes); BoardHero Tag; Stats group label.
- **Checked:** icon files in `Art/NorthStarStand/icons_gl/`. Aura icon has no muscled figure: there's no body mesh in the vault, and the stand mannequin in Studio Play is a copy of the test account's avatar (sweater, not muscled), so the dragon + star carries the aura instead.
- **Don't:** put full card art back in the header tiles, or a thick neon frame on them.

## 2026-12-08: Coach Dex sign letters rebuilt as clean watertight solids, RenderFidelity Precise (owner: letters looked shattered, worker dex-shop, saved v3215)
- **Decision:** the sign mesh is v3 (asset 110251039196407).
  - Letters come from shapely-cleaned glyph polygons (union of the font fill, constrained-Delaunay caps, a true buffer outline), extruded as closed solids.
  - Panels are built explicitly closed.
  - Every sign MeshPart is RenderFidelity Precise.
- **Reason:** three faults together gave the "shattered" look.
  - Automatic LOD decimated the mesh at distance.
  - The font-fill slivers and a self-crossing offset outline left jagged edges.
  - The steel backer's front face was back-facing, so Roblox culled it and brick showed through the letter holes. The cause: the old extrude kept a duplicate face, then normals were re-guessed on open per-colour pieces.
- **Where:** `Art/CoachDexShop/build_dexsign.py`, `Art/CoachDexShop/letters/` (extract_glyphs.py, clean_glyphs.py, glyphs.json, v1 backups), shots `Art/CoachDexShop/shots/sign_v3_*.jpg`.
- **Checked:**
  - Blender: 0 non-manifold edges per glyph solid; the front ray gate (11,895 rays) hit 0 back-facing faces.
  - Play: clean at 5, 15 and 30 studs and from a steep side angle.
- **Don't:**
  - Never run `recalc_face_normals` on an open per-colour piece. Orient each closed primitive first, then split by colour.
  - Never use the Blender curve `offset` for outlines (it self-crosses); use shapely `buffer`.
  - Signs and text meshes are always RenderFidelity Precise.

## 8 Dec ~12:00-12:45 UTC (scheduled founder shift): first 5 minutes, tutorial lift views (saved v3221, NOT published)
- **Played:** fresh player (FreshPlayer, TestPhoneSize 844x390) menu -> PLAY -> Flat Bench 8 -> pick -> Crunch 5 -> pick -> Squat 5 -> Pull-Up 5 -> READY TO GROW, 4 runs. Seated on the bench ~9 s after PLAY with no tap (autoGo works); the whole tutorial to READY TO GROW is ~75 s of play. 0 errors client + server.
- **Found (step 09, the worst tutorial leg, 10.4% lost):** the Crunch Bench view was blocked again: the Hack Squat beside it filled the left third. On the Squat Rack the lens hugged the brick wall with a wreath over the top right. On the last machine (Pull-Up Bar) its yellow "pick me" outline + floor glow stayed round you for the whole lift.
- **Cause 1:** `GuidePath.Teleport` (the tutorial dash) sets a "behind you, facing the target" camera when the server's GoTo answer arrives; the dash had already seated you, so it could overwrite MachineClient's lift framing. **Decision:** that camera is skipped when you're on a machine (`OnMachine` attribute or a SeatPart); the lift framing wins. Other teleports (Benny, Coral, gyms) unchanged.
- **Cause 2:** `frameCamera` tested one ray from you to the lens; the Hack Squat's pads and plates are CanQuery off, so no ray sees them. **Decision:** each candidate angle now scores rays to the centre / left / right / top of the frame (walls) AND the box of every machine within 25 studs projected on screen (nearer than you, over the middle 75% x 85% of the screen costs its covered share). First angle with every line clear and < 2% cover wins, else the best score.
- **Cause 3:** TutorialClient cleared the pick glows only after the last slot's lift (`>`, and `not slotOf` was never true on a lift step). **Decision:** the glows go when the last slot's lift starts.
- **Where:** `StarterPlayerScripts.MachineClient` (BOX_CORNERS, frameCamera: nearBoxes / cover), `ReplicatedStorage.Shared.UI.GuidePath` (Teleport: `seated`), `StarterPlayerScripts.TutorialClient` (pick glow loop).
- **Checked:** Crunch Bench: you centred, side-on, Hack Squat pushed to the right edge behind the HUD cards; Flat Bench view unchanged; Squat Rack: no wall/wreath at the lens (still a wide view from the back side: rack stands on the wall); Pull-Up: no glow round you; GROW plays; 0 errors client + server. Test attributes cleared, debug prints removed (checked), saved v3221.
- **Kept on purpose:** the first pick's 15 s auto-pick (owner's choice, `Onboarding.FirstPickAfter`) and the 8 bench reps (owner, 2 Nov).
- **Funnel note:** step 02 "Genetics kept" fires at join (no genetics screen in the intro now), so the 9% lost at step 03 are players who quit on the loading screen / menu / intro before being seated, not on the walk.
- **Don't:** trust a raycast to find what blocks a lift view (machine pads, plates and signs are CanQuery off): use the model's box. Don't set the camera after a teleport that ended on a machine.


## 8 Dec - North Star Aura icon = Gemini, muscled avatar wearing the dragon
- **Decision:** the stand header's aura tiles (Pack Tile2, Single Tile1) use 89193051116794: Gemini art of our muscled avatar (AuraPortraits render as reference) flexing, the peppermint serpent dragon coiled round him, gold North Star behind, same red nebula as the Blender gauntlets icon. Replaces the dragon-only Blender icon 82767817976062 (used nowhere else).
- **Reason:** founder/owner: Gym League's aura icon shows a muscled figure wearing the aura.
- **Where:** Art/NorthStarStand/icons_gl/aura_gemini_v1.png (1024) + icon_aura_512_v2.png. Gemini refused when the other game's images and name were attached; it worked with only our own refs.
- **Checked:** Edit close-up `Art/NorthStarStand/play/gl_icons_8dec/`. Saved v3223.
- **Don't:** attach the other game's art to Gemini prompts (refusal).

## 2026-12-08 Lighting + sound pass (worker lighting-sound, saved v3226, NOT published)
- **Decision 1 (lighting):** GymMoodClient's Starter Gym box now runs to z -126 (was -89), so the back hall (North Star stand, dumbbell windows, showroom) gets the gym's look. Inside the Starter Gym + back hall: haze thinned (Atmosphere Density 0.2 / Haze 0.6, as in the Pro Gym), contrast +0.06, saturation +0.06, tint #FBFCFF, indoor fill (Ambient) 149,157,179. Exposure unchanged (+0.55 mood). Nothing in the Lighting service changed. Outdoor zones, Pro, Powerlifting, Strongman untouched.
- **Reason:** owner: "fix the game lighting". Measured in Play: the back hall had exposure -0.25 vs +0.30 in the front hall and the town's full haze (density 0.37, haze 1.4), so it read dim/brown and its windows looked foggy (owner shot dumbbell_window_fog). Gym League's stand reads because the room is bright and neutral and the stand's own colour light pops; ours sat in a dim warm room.
- **Where:** StarterPlayerScripts.GymMoodClient (backup ServerStorage.LightingBackups.GymMoodClient_preBackHall_2026-12-08). Shots: `Screenshots/lighting_2026-12-08/` (pair_*.jpg).
- **Checked:** Play: back hall exposure 0.30, density 0.20, haze 0.60; phone grade (PhoneGrade) 0.15; before/after at spawn hall, North Star stand, back hall dumbbells, Coach Dex; 0 script errors.
- **Don't:** build a new room past a mood box without growing the box; raise exposure for this (owner 29 Nov "too bright").
- **Decision 2 (sound levels):** 28 outliers re-levelled in Config.Sounds (10 too loud lowered: Clank, PlateDrop, GeneticsClank, CourtDunk/Shot/Swoosh, HofFirework, HofSoulDive/Wind, StoneThud; 18 too quiet raised: AirHorn, HofFanfare/Cheer/Choir/DrumRoll/Riser, StoryVictory, GeneticsDrumRoll, PlateSlide, CourtBlock/Cheer/Whistle/Ooh, HofSoulBreath/Shimmer, SkateGrind, SpotPayout, MirrorOpen).
- **Reason:** owner: "some things have sfx but too quiet or too loud". Measured in Play one clip at a time (PlaybackLoudness peak x Volume x group), judged against the median of its kind.
- **Where:** ReplicatedStorage.Shared.Config.Sounds (backup ServerStorage.SoundBackups.Sounds_pre8Dec); table `Audio/sound_table_2026-12-08.md`.
- **Decision 3 (one volume system):** Shared.Audio GROUP_VOLUME is the one mix table: Gameplay (SFX) 0.9, UI 0.55, Music 0.22, Ambience 0.75 (new), AlterFX 0.9. The Gem Mine room loops + cart wheels moved to SoundService.Ambience (volume x1.2, same level).
- **Decision 4 (missing SFX):** the treadmill was silent (TreadmillLoop / TreadmillStep empty). Filled with our own synthesised clips (belt whir loop 81851406992524; footfalls 120528244186806, 117988766608861, 84848465976663; group 33151111; `Audio/treadmill_2026-12-08/make_treadmill.py`). Fish Audio not used: the account is Free tier (non-commercial).
- **Checked:** Config.Sounds requires fine in Play, Ambience group live, 0 script errors. Treadmill clips were still in Roblox review at save time (they play once approved).
- **Don't:** re-level a sound by guess; batch-measure clips at once (wrong numbers).

### 2026-12-08 Coach Dex shop detail pass (worker dex-shop, v3228)
- **Decision:** fill the shop with modelled detail (Gemini sheet + Blender pack) and our own assets: mixed shelves + price rails, COLD DRINKS sign, menu board with real Config prices, counter logo/kick plate/case/clutter, gear pegboard, plate pegboard with weight rails, kettlebells. Dex's floating name tag turned off.
- **Reason:** owner on the close-up: "there no details here". The tag overlapped the jars and the COACH DEX sign already names him.
- **Where:** Workspace...CoachDexShop.Stock (Detail, JarWall, PriceTags, CounterTop, Gear, Plates); backup RemodelBackup.DexShop_8Dec; files `Art/CoachDexShop/detail/`.
- **Checked:** Play at the owner's angle, 15 and 30 studs (Santa hat on, no overlap, menu loads); front-ray gate 0 back-facing; silhouette gate.
- **Don't:** place anything at world x>26.5 behind the counter (window opening) or on the counter's left end (owner's SignIn clipboard).

### 2026-12-08 Leaderstats +10%, hotbar max 9 slots (worker ui-polish, v3230)
- **Decision:** (1) the player list (LeaderboardClient) scales everything by 1.1 after the phone floor: phone 0.93 -> 1.03 (382 px wide), PC 1354x801 0.78 -> 0.86. (2) The hotbar (HotbarClient) shows at most 9 slots, keys 1-9. The rule for which 9: the shake first, then the order you equipped them. The item in your hand always shows: when it is past 9 it takes slot 9 while held, and slot 9 goes back after. Extras stay in the Backpack and in Inventory > Boosts (USE / UNEQUIP there), so nothing is lost. The row's width and the keys count only the slots that show.
- **Reason:** owner, 8 Dec: "the leaderstats should be 10% bigger. there should be only 9 items in the toolbar" (the shot showed 11 slots).
- **Where:** LeaderboardClient scaleNow (`return s * 1.1`); HotbarClient MAX_SLOTS / `shown` in render, fitRow, the 1-9 keys.
- **Checked:** Play with 12 boost tools: 9 visible, keys 1-9; holding the 10th shows it in slot 9, and after you put it away slot 9 returns to the 9th item. The panel at 844x390 touch, 1024x768 and PC, plus a live resize: the panel starts under TopBar.Bottom (58) + 6, the right column hides while it is open, nothing collides. Shots in `Art/UIPolish/shots_8dec_hotbar_lb/`. The "before" is the owner's shot `Art/CoachDexShop/shots/sign_v3_play_5studs.jpg`.
- **Don't:** raise MAX_SLOTS or reorder by "last held" (keys would shift under the thumb). If Inventory should refuse a 10th EQUIP instead, do it in BoostsPanel (not done).

### 2026-12-08 North Star dragon v5: thick, limbless, tough (worker north-star; asset 85722314303572, installed, saved v3237, NOT published)
- **Decision:** rebuild the serpent from a new Gemini sheet (`Art/NorthStarDragon/sheet/turnaround_v5.png`).
  - Body: no limbs; lofted from the sheet's measured side and top profiles, 1.8-1.9x v3's thickness at the neck, with a chest keel swell.
  - Back and colour: 12 dark-red blade spikes; red bands darken on their lower half; cream belly plates; a gold flame blade tail.
  - Head: a heavy brow, narrow slanted glowing eyes, an open jaw with fangs, cheek spikes, long swept horns, no whiskers.
  - v4, which had legs, was dropped.
- **Reason:**
  - Owner on v3: "serpent body is too thin and looks like skinny bone ... no shape ... head of an old dragon".
  - Owner on v4: "dont put legs and hands on the dragon. he still dont look cool or tough".
- **Where:** `Art/NorthStarDragon/build_dragon_v5.py`, profile_v5.py, run_v5_headless.py, gate/GATE_v5.md; glb `mesh/NorthStarDragon_v5.glb`.
- **Checked:** IoU vs the sheet: side 0.919 and top 0.902 (v3: 0.69 / 0.55). Renders `gate/v5/r_*.png`; before/after `gate/v5/before_after_side.jpg`. Play shots `gate/v5/play/` (idle, rep, crit). 3,028 tris, 17 parts. v3 backup is ServerStorage.Backups.NorthStarDragon_v3.
- **Don't:**
  - add legs, arms or claws;
  - re-run the v4 legs build;
  - make the crest a ball (it read as a beach ball);
  - trust a Gemini sheet's top view without checking it against its side view first (v4's top-view legs sat in another place than its side view's).

### 2026-12-08 Genetics: HUD steps aside + cell numbers one size (worker ui-polish, v3234)
- **Decision:** (1) The Genetics stage takes the kit's one-window slot (`Kit.TakeScreen` / `Kit.FreeScreen`, like LimitedShop). WindowOpen goes on, so the boost row, hotbar, right column, bottom bar and talent bar step aside (Kit.HudAside) and world prompts hide. All come back on close. (2) The six group cells' words are fixed kit sizes (multiplier 14, group name 12, change 11; the multiplier box is 48x20), with `AllowSmall` on and TextScaled off. They scale only with the screen's UI scale, like the cell.
- **Reason:** owner, 8 Dec: "when i go to genetics, the boosts frame is still on my screen". The stage is see-through (3D), so lower HUD guis showed through, and Genetics was the only full screen that never set WindowOpen. Owner, same day: "the multiplier texts are small on some resolutions in genetics and big on some resolutions". The kit's text fallback (Kit enforce: under MinTextSize or not fitting turns into TextScaled with a UITextSizeConstraint cap measured ONCE, at whatever screen size it first ran) gave a different size per resolution.
- **Where:** GeneticsClient `geneScreen` (before open), TakeScreen after `GeneticsVisible:Fire(true)`, FreeScreen after `:Fire(false)`, the size lock after `LOCK.make(group.id, ...)`.
- **Checked:** Play: Genetics open = WindowOpen true and ActiveBoosts off; KEEP = everything back (boosts, HudBottom, RightColumn roots). Store open = boosts off. Store, Pump Shop / Coach Dex, Trainers, Physique, Items (Inventory) and Christmas are Kit.Modal, and North Star (LimitedShop) is TakeScreen: all on the same lever. Multiplier / name height against the cell at 667x375, 844x390, 1024x768, 1280x720, 1366x768, 1920x1080 and 2560x1440, switched live: 0.24 / 0.21 at every size, never TextScaled. Overall word (Kit.Fit) and DNA token pill unchanged. Test unlock (Guides Genetics need spurts 0) reverted before the save. Shots in `Art/UIPolish/shots_8dec_genetics/`.
- **Don't:** open a full-screen, non-modal screen without Kit.TakeScreen. Never leave small numbers to the kit fallback inside a scaled card: give them a fixed kit size + AllowSmall.

## 2026-12-08 FPS pass 4: Santa hat refit loop, hidden pulses, decor grid, resting hats (worker fps-lag, saved v3236, NOT published)
- **Decision:** (1) `NpcSantaHats.fit` marks the hat it swaps out (`Refitting` attribute) and its ChildRemoved watcher ignores that hat. The swap had re-triggered itself every 0.5 s, so the server rebuilt the 8 StoryBullies template hats forever: 176 new instances a second, 10-15 KB/s to every player. (2) `Theme.Pulse` only tweens while the button's screen really shows (every parent Visible + ScreenGui Enabled). (3) `LiftViewClear` checks lens decor by a 16-stud grid around the camera, not all ~2,400 decor parts 10 times a second. (4) `HatWiggleClient` skips bone writes for a hat at rest (idle sway < 0.6°).
- **Reason:** owner 8 Dec: "players are still lagging in fps". The leak was new with the Christmas hats (v3192). Measured (solo Play): net 9-15 → 0.5-3 KB/s at 8 spots, client heartbeat 2.8 → 2.3 ms, server send 14 → 1.2 kbps, RS re-adds 528/3 s → 0. Table: [[Bugs/GYM ARC - Bug - FPS lag 8 Dec]].
- **Where:** those 4 scripts (comments "8 Dec, fps pass 4"); backups `ServerStorage.PerfPass_Before8Dec`; vault copy `Art/SantaHat/NpcSantaHats.server.lua` updated.
- **Checked:** all 4 compile; Play: 0 hat re-adds in 5 s, every bully keeps 1 hat, 16 workspace NPC hats, no console errors; 8 spots before/after; hiding decor/NPCs/UI/particles/post effects each within ±0.5 ms render CPU (ruled out). North Star dragon: 31 MeshParts, ~3.4k tris, 0.18 ms idle / 0.58 rep / 0.42 crit.
- **Don't:** destroy-and-recreate in a watcher that listens for the same removal without a guard; tween anything every frame without checking the screen shows; scan a whole decor/part list per tick when a grid or distance bucket can do it. Phones already lose world + light shadows (MobilePerfClient / LightShadowsClient): don't spend owner-visible PC shadows for "phone FPS".
- 2026-12-08 prepublish-playthrough (v3241, not published): new + mid player, 844x390 and 1920x1080, live resize. Fixed: RollNowClient hides the FREE ROLL card once the trainer-roll reveal or a window opens (it sat on top of the reveal); Store CollectionChip moved top-left (it covered the 1ST BUY seal). Open for others: Leg Press camera sits inside the machine frame; STATS body labels draw under the 9-slot hotbar on phone.

## 2026-12-08 Stats labels stay above the bottom HUD; Leg Press camera from the side (ui-polish, saved v3244, NOT published)
- **Decision:** StatsLabelsClient place(): the labels' bottom limit is the top of every bottom-half HUD piece that shows (Hotbar slots, HudBottom pieces such as the stamina bar; a CanvasGroup faded past 0.95 counts as hidden), scanned 4x a second (place runs every frame). MachineClient frameCamera: pose "LegPress" (LegPress, GemLegPress, ProLegPress) is framed from the side, 35° behind the seat, on the open-room side, out 8 / up 5; turns of 15/30° go toward the back, never toward the sled posts.
- **Reason:** founder's pre-publish phone playthrough (v3241): the STATS labels drew under the new 9-slot hotbar, and the Leg Press camera sat past the sled looking back through the rails and posts (the machine's own parts are left out of the ray test, so the old pick never saw them).
- **Where:** StarterPlayerScripts.StatsLabelsClient (place, bottomLimit); StarterPlayerScripts.MachineClient (frameCamera, `legPress`).
- **Checked:** labels' lowest bottom vs hotbar top at 667x375, 844x390, 1024x768, 1280x720, 1366x768, 1920x1080, 2560x1440, at zoom 5 and 8, plus a forced low-body camera: all clear (e.g. 844x390: 458 vs 541). Leg Press on phone and PC: you, the sled and the plates show, no frame in front. Shots: `GYM ARC/Art/UIPolish/shots_8dec_statslabels_legpress/`.
- **Don't:** don't add the machine's own parts back to the camera ray test (your own pads always hit); don't put the HUD scan back in every frame. The thin leader lines may still run to a body point behind the hotbar (the labels themselves never do).

## 8 Dec ~14:19 UTC: PUBLISHED v3244 (full Christmas update, main founder session)
- **Decision:** published v3244 after the pre-publish playthrough (new + mid player, phone 844x390 + PC, live resize) and its two follow-up fixes. Contains every save since v3197 (owner layout) through v3244: stand GL header + icons + EXCLUSIVE + Items, dragon v5, Coach Dex shop + sign, lighting/sound, FPS (Santa hat refit loop), leaderstats +10%, hotbar 9, Genetics HUD hide + text size, Leg Press camera.
- **Reason:** owner chose "wait for full update"; ads 12-13 Dec need it live first.
- **Checked:** Studio output "Published ... v3244"; Edit, Test* clear, Xmas switch nil (default).
- **Don't:** use computer-use `open_application "Roblox Studio"` to focus Studio: it launches a SECOND Studio (start page). Click the existing window instead.
- **Not done:** no server restart (servers update as they cycle). Founder shift schedule paused by the owner (usage).

## 2026-12-08 Tutorial teaches the plate system (owner: "does the tutorial teach players how to use plate system?")
- Before: no step taught plates. The server moved the bench up by itself, and a plate tap in the tutorial was silently refused (the deny text sat on a hidden line).
- Now (v3247, one beat, no new step, Onboarding.Steps untouched): on the Flat Bench during FillBar the Spotlight points at the heaviest plate that fits what you can lift (10 LB at first). The rep card line turns gold: "Add a PLATE: heavier = bigger gains!". It ends when they add a plate, or after 6 s it loads the best weight for them (no added waiting).
- MachineService: no auto move-up on the tutorial Flat Bench (steps 1-3) only; elsewhere unchanged. TOO HEAVY never fires in the tutorial (noZones).
- A tutorial plate tap past the max toasts "TOO HEAVY FOR NOW". "Tap +" lines in CoachNotes and Guides now say add a plate.
- A one-time-a-session toast "NEW PLATES: <name> · get them at Coach Dex's PLATE SHOP" fires when the next plate's EXP gate and price are met (NextGoalClient).

## 2026-12-08 Plates: pattern wraps the rim, x1.05 thick, black + one colour, 100+ photo profile (worker plates, saved v3249, NOT published)
- **Decision:** All 17 plate meshes (bumper 5-100, forged 100-240) rebuilt: the rim samples the print's pattern ring (twice around, no stretch). Thickness x1.05 (`PlateLook.Thick` 2.4 -> 2.52). Forged prints = black base + ONE colour (gold ink, white on 140). Forged 100+ use the photo profile measured by Gemini (`Art/Plates/bumper_measure_8dec.md`): flat face, groove at r 0.25, thin lip, small steel hub.
- **Reason:** Owner 8 Dec: real plates have texture on the sides and are thicker; designs are always black + one colour; 100+ models were wrong.
- **Where:** GymAssets.PlateMeshes, PlatePrints forged_*, PlateLook.Thick; 396 workspace props + 16 in DexShop backup swapped by ApplyMesh. Source: `Art/Plates/plate_mesh_v2.py`, `plate_tex.py`, `patch_rim_thick.lua`, ids in `rim_ids.json`.
- **Checked:** Blender gates on all 17; photo side-by-side `check/photo_vs_ours.png`; Play: Flat Bench holds 7 x 100 per side (14), rim pattern visible (`check/play_bar_full_8dec.jpg`, `check/play_rim_close_8dec.jpg`). No paid (Robux) designs: forged plates are bought with EXP.
- **Don't:** use the photo's 0.16 D thickness (it would halve plates per sleeve); don't fold the rim UV through the lip ring (mirrored butterflies).

## 2026-12-08 Forged plates: photo-scale crisp flecks + matte rubber (worker plates, saved v3250, NOT published)
- **Decision:** Every forged print (100-240) is the photo's crumb fleck: chips ~0.025 D, jagged 1-2 px edges, 50/50 black (180-220 62 % black, 240 slightly coarser chips). Rubber is matte: roughness 0.78, metalness 0; letters 0.55 paint; only the steel hub is chrome. `PlateLook.V6Color` saturated: #C2501A #C9D0DA #E8A80F #1F55D6 #C8102E #0FA3E0 #6A2FE0 #5A7A22.
- **Reason:** Founder side-by-side vs the owner's Rogue photo: ours were big blotchy camo shapes and glossy/washed; the photo is small dense chips on matte rubber.
- **Where:** `Art/Plates/plate_tex.py` forged_pattern + shared_maps; PlatePrints forged_* (ids in `rim_ids.json` "v2"); PlateLook.V6Color.
- **Checked:** `check/photo_vs_ours.png` (same angle), Play `check/play_fleck_close_8dec.jpg`, `check/play_fleck_bar_8dec.jpg`.
- **Don't:** go back to metal-flake gloss on forged rubber; don't scale flecks up past ~0.04 D.

## 2026-12-08 Plate icons re-rendered from the new models (worker plates, saved v3252, NOT published)
- **Decision:** All 14 plate pictures (PlateArt.Images: lb5-lb100, tier1-8) re-rendered with plate_icons_v2.py (same camera + lights) from the rim-pattern x1.05 meshes, new fleck prints, matte forged (clearcoat 0), saturated colours. Ids in `Art/Plates/forged_ids.json` "icons" (old kept as "icons_prev_7dec").
- **Reason:** Founder: the rack must show what goes on the bar.
- **Where:** ReplicatedStorage.Shared.UI.PlateArt (used by PlateRack, PlateForgeUI, NextGoalClient); no other ImageLabel used the old ids.
- **Checked:** `check/icons_8dec.png`; phone layout (TestPhoneSize 844x390) `check/phone_rack_8dec.jpg`.

## 2026-12-08 120/140 plates: high-contrast print (worker plates, saved v3253, NOT published)
- **Decision:** forged 120 (white fleck) = black text with a thick white edge; 140 (yellow fleck) = white text with a solid dark edge. Model print + rack icon. Other plates keep gold ink with a dark edge.
- **Reason:** Founder: the yellow GYM-ARC and weight vanished into the 120/140 patterns.
- **Where:** `Art/Plates/plate_tex.py` colour_map (hc branch); PlatePrints forged_120/140; PlateArt tier2/tier3.
- **Checked:** `check/icons_120_140_8dec.png`. At rack-card size (~72 px) the on-plate weight number is too small on every plate; the card's own weight title carries it.

## 2026-12-08 All plate text WHITE; 100+ plates are rubber (worker plates, saved v3257, NOT published)
- **Decision:** Every plate print (bumper 5-100, 100-240) has WHITE GYM-ARC + weight + LB, like the photo; a solid dark edge on the light plates (5, 25, 120, 140), a softer dark edge on the rest. The 100-240 plates are rubber bumpers: Material Rubber, no metal variant, matte print (roughness 0.78, metal 0); only the steel hub is chrome. All 14 rack icons re-rendered. 412 world prop plates (old per-prop print copies) now use the current PlatePrints.
- **Reason:** Owner 8 Dec: "the weight plate texts should be white and not yellow"; "also the 100+ lbs plates are rubber". Replaces the 120/140 black-text note.
- **Where:** `Art/Plates/plate_tex.py` (ink + light_plate edge); PlatePrints bumper_*/forged_*; PlateLook material line; PlateMeshes forged_* templates; PlateArt.Images. Ids: `Art/Plates/forged_ids.json` "icons", "prints_white_8dec".
- **Checked:** `check/icons_white_8dec.png` (full + ~72 px card size), Play `check/play_white_rubber_8dec.jpg`. Player text: no string calls the plates metal; "Plate Forge" name and its hammer/red-hot animation kept (system name).
- **Don't:** go back to gold/yellow plate ink.

### 8 Dec 2026: North Star stand boards levitate + face the camera; mannequin power-up idle (north-star)
- **Decision:** StandV6Client now lists the 3 boards (BoardHero, BoardLift, Stats) BY NAME as float + face-camera pieces. The lift runs 0 to 0.6 studs ABOVE the owner's pivot (1-cos, 4.6 s, one shared phase). The yaw-only turn toward the local camera is smoothed and clamped to ±65° from the owner's facing, and skipped when off-screen. Nothing runs past 120 studs. The mannequin's 5 s double-biceps flex is replaced by a power-up idle (owner refs `Screenshots/owner_2026-12-08/mannequin_pose_ref_a/_b`, pose only): it floats 0.9 ±0.2 studs (3 s), toes down, knees soft; right hand up at the face, left arm low; breathing plus a wrist flex. Every 8-10 s a power beat: both arms down and out, chest out, fists clench, LiftFX.Preview, DragonAura.Rep.
- **Reason:** Owner on v3244: "the 3 boards are not levitating slowly or facing my camera ... client sided" and "the poses of the display character ... bad ... not just a statue". Root cause: the boards had lost their Float/FaceCam attributes in the hand layout, so the client loop had nothing to move. It was never server-side.
- **Where:** StarterPlayerScripts.StandV6Client (addMover/BOARDS, render loop, animBody/POSE_A/POSE_B). Video: `Art/NorthStarStand/v6/boards_anim_8dec/`.
- **Checked:** Play: the client moves the boards and turns them to its camera, and the server's pivots stay unchanged (client only). Owner pivots unchanged in Edit. Side view: floats with toes down. Saved v3258.
- **Don't:** don't move the boards' base pivots (owner layout), don't add a server loop, don't phase-offset the boards (owner 7 Dec: "all of them should float the same"). Not tested with 2 Studio clients (MCP runs a solo Play only); it's per-client by construction.

## 2026-12-08 HUD boosts frame folds to one chip (ui-polish, saved v3260, NOT published)
- **Decision:** Tapping the BOOSTS tab folds the tray. A gold kit chevron sits on the tab (‹ open, › folded). Folded, ONE tile card is left: the longest boost's icon plus the count of running boosts in gold on the timer pill (e.g. "5"). Tapping the chip or the tab opens it again. The tray width slides (0.22 s Quad Out), the tiles or chip pop 0.85→1, a Click sound plays. The choice is saved as `settings.boostsCollapsed` (server whitelist added in PlayerData).
- **Reason:** Owner: "also make it so that u can expand and close the boosts frame". This copies the fold pattern of the Starter Pack and right-column drawers, using only kit pieces (hud_box card, well tray, Pieces chevron); no code-drawn pill.
- **Where:** StarterPlayerScripts.ActiveBoostsClient (foldChevron/foldHit after the BOOSTS tab, makeFoldChip, step() folded branch, setFolded + the saved-setting load; TRAY_MIN 72→86). ServerScriptService.Server.PlayerData SetSettings: `boostsCollapsed`. Shots: `Art/UIPolish/shots_8dec_boostsfold/`.
- **Checked:** Phone 844x390, Touch: fold and open work; the setting saved and came back after a Play restart (loaded folded); opening the Store still hides the frame (WindowOpen). Rect test vs every enabled HUD gui (Hotbar, MainHud, StatsLabels with STATS on, HudBottom, TopTiles, RightColumn) at 844x390, 667x375, 932x430, 1024x768, 1280x800, 1920x1080, 740x360 with live resize, folded and open: no overlap. Tap areas: the whole tab (~300x33 px) and the chip (≥32 px), bottom-left, in thumb reach. No console errors.
- **Don't:** don't add a separate code-drawn toggle button; don't hide the BOOST/+ slot when no boost runs (the chevron is hidden then).

## 2026-12-08 Plate pace: plate gains grow x1.9 a tier, gates x2 a tier (plates-pace worker, NOT published)
- **Decision:** Plate step gains = top weight's gains × `PlateTiers.GainsPerTier` (1.9) ^ ((tier−1) + step/13), so every heavier plate gives clearly more EXP per rep (240 LB = ×162). `gateExp` 250M/700M/1.9B/5.3B/14.5B/40B/110B/300B → 250M/500M/1B/2B/4B/8B/16B/32B (×2 a tier). Prices and Growth Spurts unchanged.
- **Reason:** Owner: "1B to 2B is so hard ... people almost never use the big plates". Plate steps copied the top weight's gains (flat) while gates grew ×2.75, so each tier took ~4.6× the one before (140 LB 56 min, 160 LB 4.4 h, 240 LB ~77 days) and EXP/min fell as you went up. Sim `Calc/plate_pace_sim.py` → now 2.2, 2.4, 3.6, 5.3, 7.9, 11.7, 17.4, 25.8 min a tier (76 min to 240 for a free late player; 256 min for a weak one). Note: `Calc/Plate pace (8 Dec).md`.
- **Where:** ReplicatedStorage.Shared.Config.PlateTiers (GainsPerTier, gateExp, header line), Config.Machines plate step builder (`gains = top.gains * ...`). PlateForgeUI/NeedExp read gateExp, no change needed.
- **Checked:** Play (saved v3275): config loads (gates 250M..32B, FlatBench pre-plate ladder 1.00..8.20 unchanged, so fresh saves are untouched); on the Studio late save (6 spurts, 3 plates owned) Gains.PerRep at each tier's first step: 100 LB 269k EXP/rep -> 240 LB 2.18M (x8.1, same as the sim); plate shop needs 12.4M/250M/500M/1B/2B/4B/8B/16B; no console errors. Not tested: a live rep at a plate gate level (no save that high).
- **Don't:** don't set plate gains flat again; don't go back to ×2.75 gates without GainsPerTier ≥ 2.3 (sim). This replaces the owner's 4 Nov gate list on purpose (owner's own complaint, 8 Dec).

### 8 Dec 2026: North Star body ring = one soft trail; serpent never lies on the floor (north-star)
- **Decision:**
  - **NorthStarFX body:** ONE spiral trail instead of 2. It is thin (half-width 0.11 × height scale, sized by height only), has a warm gold-to-red colour and a tapered width.
  - **New soft texture:** every Trail now uses the new `ns5_ribbon_soft` (rbxassetid://129568927174344), which fades to 0 alpha at all edges. The Wrap path ring keeps the tiling `ns5_ribbon`.
  - **DragonAura v5b:** measure() and place() use an upright frame with a stable yaw (yawOf; a body lying down uses its head direction). A floor ray clamps the head path to floor + 0.5 + the body's thickness, with a height span of at least 2.5 studs. The path is re-rolled whenever the scale changes and is always long enough for the whole body.
- **Reason:**
  - Owner: "this aura that circles around the body ... like a square with background", "multiple trails instead of one trail", plus the shot `Screenshots/owner_2026-12-08/serpent_lying_on_floor.png`.
  - The ribbon is a tiling strip (alpha 255 at both ends), so a Stretch trail drew a hard square head. It was also sized by WIDTH, so muscle bodies got 1.3-stud pale bands, and there were 2 of them.
  - The dragon's path got shorter than its body when the scale grew after Attach (the head loads late), so sample() extrapolated a straight tail. On benches, measure() worked in the tilted root frame.
- **Where:** ReplicatedStorage.Shared.VFX.NorthStarFX (Images.ribbonSoft, spirals), Shared.VFX.DragonAura (yawOf/uprightCF, measure floor, preroll, headTarget clamp). Texture: `Art/NorthStar/textures/ns5_ribbon_soft.png`. Before/after videos: `Art/NorthStar/ring_fix_8dec/`.
- **Checked:**
  - Play, Flat Bench, back view: the pale bands are gone, and the dragon coils above the lying body with its lowest piece 2.8 studs above the bench.
  - Standing at the stand: the lowest piece is 3.8 studs above the floor, with the head at head height.
  - Saved v3266.
- **Don't:** never use the tiling ribbon on a Stretch Trail. Never size body trails by the width scale (kb). Don't remove preroll-on-scale.
- **Not checked:** walking (the test avatar stayed locked to the machine), phone size, and 2 clients.

## 8 Dec ~17:00-17:20 UTC (worker: gym-banner) Gym entry banner: "PRO GYM / x1.25 GAINS" (saved v3267, NOT published)
- **Decision:** a new client script, `StarterPlayerScripts.GymBannerClient`. When you walk into a different gym it shows two lines for ~2 s, upper-middle: the gym name (big, white, Display font, black outline) and "x<mult> GAINS" under it (gold gradient, dark outline). The lines fade and slide in, hold, then fade out. There's nothing behind the text: no plate, pill or ring.
- **Reason:** owner, 8 Dec: "give hints that the gyms has exp mulitpliers like when u enter another area, display for like 2 seconds like STARTER GYM / x1 GAINS and PRO GYM / (MULTIPLIER)x GAINS".
- **Where / how:**
  - **Which gym:** the existing `Lighting` attribute `GymInside`, written by GymLightsClient from the Config/GymLighting Zone boxes. There's no second zone check, and no zone title existed before.
  - **The number comes from config every time**, never a typed copy:
    - Starter / Beach: x1.
    - Pro / Powerlifting: `Machines.GymGains`.
    - Golden Era / Gem Mine: Powerlifting × `GoldenEra.Gains` / `GemMine.Gains` (x2 / x2.5).
    - Members / VIP: `Members.ClubGains` (your best gym × 1.1 / 1.2).
    - If the EXP curve worker changes these, the banner follows. The Hall of Fame has no gains, so no banner.
  - **When it shows:**
    - Never on join (the first gym is only remembered).
    - Never in the tutorial (`UIBus.InTutorial`) or on the menu.
    - Only when the gym really changes: street → same gym shows nothing, and a new gym must hold 0.5 s, so a border can't flicker.
    - It takes the top of the screen with `UIBus.TopClaim("GymBanner", 2, quiet)`, so a moment, an open window or another top card wins. If it can't get the top within 2 s it's dropped.
- **Checked (Play):**
  - Pro → Starter showed "STARTER GYM / x1 GAINS"; Starter → Pro showed "PRO GYM / x1.25 GAINS". Screenshots: `Art/UI/refs/2026-12-08 gym banner - starter pc.jpg`, `... - pro pc.jpg`.
  - It stayed hidden while the menu screen was up.
  - Phone: the banner was drawn inside an 844×390 frame with the longest name ("POWERLIFTING GYM / x1.5 GAINS"): 36 px name, 24 px gains, clear of the top HUD (`... - phone 844x390 sim.jpg`).
  - The gold line's outline was made thicker (3.5, #1A1204) after the first shot was faint over a bright floor.
  - **Not checked:** a real phone or Studio's device emulator; Members / VIP / Golden Era / Gem Mine entries in Play.
- **Don't:**
  - Don't type a multiplier into the banner. Add a gym to `NAMES` and to `gains()` only if it reads a config value.
  - Don't give it a plate or pill.
  - Don't make it show on every zone flicker.

## 2026-12-08 Admin panel rebuilt + updated; side column fixed order (ui-polish, saved v3271, NOT published)
- **Decision (admin panel):** the admin panel (MENU drawer > ADMIN) is rebuilt in the kit: Kit.Modal with area tabs PLAYER / ECONOMY / ITEMS / EVENTS / WORLD / SERVER, a player picker with search and an EVERYONE row on the left, and command tabs, choice chips (live from the server), value boxes and an output well on the right. Dangerous commands (kick, ban, restart, anything on EVERYONE) use a red 1 s HOLD button instead of RUN.
- **New live tools:** plate tiers; North Star limiteds (give / take back the Aura, Gauntlets or Pack, plus a stock view with left / sold / end time); dragon aura on/off; Christmas kill switch plus the cane multiplier; candy canes; advent day; timed boosts (1-60 min, no item used); items and shakes; DNA tokens; free trainer rolls; tutorial reset; LiveConfig flags; live events; a filtered server announcement; restart (saves everyone and moves them to a new server); teleport / bring / go to any gym or zone; kick; ban / unban (owner only); and an action log.
- **Removed:** the dead gem mine commands.
- **Reason:** owner: "also make admin panel better and make it updated".
- **Where:** ServerScriptService.Server.AdminService (TOOL_COMMANDS, panelOptions, logAction to the DataStore "AdminPanel"/"Log"; last 200 entries, live only); ItemService.AdminStart; LimitedService.AdminGive/AdminTake; ShutdownService.AdminRestart; LiveConfig Defaults Xmas_Enabled; RetentionClient AdminAnnounce toast; VFX NorthStarBig/DragonAura read ReplicatedStorage DragonAuraOff; StarterPlayerScripts.AdminPanelClient (width 760, Kit scales it on phone).
- **Bug fixed on the way:** LiveConfig had no Xmas_Enabled default, so the Creator Hub Christmas kill switch never applied. Each server now logs one harmless "Config value not found" line until the key is set in Creator Hub.
- **Safety:** every command is checked on the server (AdminPanel users only; ban/unban and admin add/remove are owner only). Text is filtered by TextService. Each action is logged with who did it.
- **Decision (side column):** the side column is always SHOP, TRAINERS, ITEMS, STATS, MENU, in that order. GENETICS, POSES, MUSCLES and CREW always live in the MENU drawer. Root cause: SideMenu.split() put new (isNew) or guide-pinned tiles first in the column, so GENETICS and POSES pushed SHOP and STATS into the drawer after the tutorial. It now uses the fixed SideMenu.ColumnIds set. SideMenu.Button(id) returns the MENU button for drawer tiles, so guides point at MENU.
- **Checked:** fresh profile, phone 844x390 and PC: during the tutorial (SHOP, STATS, MENU; locked tiles hidden), after the tutorial, after the POSES reveal, and in a second Play session (rejoin). Ran coins, boost, canes, rolls, dna, stock, xmas, dragon, announce, tp, limited give/take, plates, flag, tutorial and log through the remote: all OK. No client errors. Shots are in `Art/UIPolish/shots_8dec_adminpanel/`.
- **Don't:** never let unlock order or "NEW" tiles decide column slots again. Never run admin commands on a Studio session that loaded a real save.

## 2026-12-09 No auto-moves for new players; lock toasts always speak; one popup at a time (funnels-fork, saved v3284, NOT published)
- **Decision:** `Onboarding.AutoMove = false`.
  - The game never moves a player by itself: each step shows a line, the arrow and a gold GO button, and you move only when you tap GO.
  - The PICK card is the only auto-move.
  - A full machine says once which group is next.
  - GoBeach's GO lands at Coral, so her meet scene plays.
- **Lock toasts:** icon "lock" always shows, goes first, and is never held by a moment or the Dex box.
- **Dex:** the come-back promise no longer runs on a minutes timer; it's a gift toast after the Growth Spurt 2 milestone.
- **ROLL NOW:** the coin card shows once a session, and a dismissed card means no more this session.
- **Popup order:** PR → ALTER → CANDY CANES. LIFT-OFF waits for Dex and guides.
- **Text and buttons:** SKIP hides with the guide. The GENETICS tip says "Open MENU" and spotlights MENU. The "Taking you to..." texts now say "Tap GO TO ...".
- **Reason:** the owner's new-account playtest, 8 Dec: random teleports, Coral over Dex, TRAIN LEGS leaving the Beach, a silent Hall of Fame lock, Dex on a timer, ROLL NOW spam. Also plates-vip's and ui-polish's popup-stack shots.
- **Where:** see `Research/2026-12-09 New-player pass - no auto-moves, one popup at a time.md` (16 scripts).
- **Checked:** live on a fresh profile; shots are in `Screenshots/2026-12-09 new-player pass/`. Not checked live: the full-machine hint after 10+ min, the GENETICS tip, ROLL NOW once-a-session, the canes order, LIFT-OFF, SKIP.
- **Don't:**
  - Don't turn AutoMove back on. Don't add a step that teleports without a GO tap (the PICK card is the exception).
  - Don't drop a lock toast in the tutorial: a reject sound alone is a bug.
  - Don't put Dex lines on a clock.

## 2026-12-09 · North Star round 2 (north-star, v3289)
- **Decision:**
  - **Serpent always curved (DragonAura v5c).**
    - The coil is tighter: R = torsoR + 1.6 + 0.6 × scale.
    - It makes 1.6 S-bends per body length.
    - The camera-side dip lowers the wave's centre instead of clamping it (a clamped run is a flat bar).
    - The rear (power beat) rises, holds and settles as ONE helix with extra spin. It used to lerp to a point spinning at 2.2× the angle, which cut a straight chord on the way down.
    - Rise 0.5 s, settle 1.8 s.
  - **Mannequin = fixed build.**
    - The stand attribute `FixedBody` means no viewer copy.
    - The placed Mannequin is the AlterShowcase_00 body × 1.1, with its max-level MuscleG, dressed by MuscleRig on every client.
    - Black tee and black shorts are set in AuraStandClient; tan skin; the hair (Pal Hair) is made black.
    - The old mannequin is kept in `ServerStorage.NSMannequin_Before9Dec`.
  - **Pose v2 (StandV6Client).**
    - It floats 1.9 up; the right knee is pulled high and the toes point down.
    - Ref a: the right fist is up beside the face and the left arm is low and out.
    - The beat (ref b) throws both arms down and wide.
  - **Kit.RainbowEdge** picks its mask from the body's Flat12/FlatBar attributes:
    - one-slant slab 135683637703429;
    - bar 89212954896526;
    - old parallelogram 115966604512097 for non-flat bodies.
  - **LimitedShop header:** "GONE IN ⏱ 18d 13h · 100/100 LEFT".
    - It shows the live stock of the picked item (a pack shows the scarcest of its parts).
    - The picked tile hides its own count.
    - The Store feature card's fallback no longer invents "100 / 100 LEFT" before the live number lands.
- **Reason:**
  - **Founder review of v3266:**
    - frames 5-8 showed the serpent as a straight bar;
    - the mannequin read as a normal standing avatar.
  - **Owner:**
    - "a gauntlet on a 4 foot person looks weird";
    - "the rainbow effect is on the old style with 2 slanted and not the 1 slanted version";
    - "also display the stock too, not just GONE IN {days}".
- **Where:**
  - ReplicatedStorage.Shared.VFX.DragonAura;
  - StarterPlayerScripts.AuraStandClient;
  - StarterPlayerScripts.StandV6Client;
  - workspace.Gym.NorthStarStand.Mannequin;
  - Shared.UI.Kit;
  - Shared.UI.LimitedShop;
  - StoreClient.
  - Shots and sheets: `GYM ARC/Art/NorthStar/ns_round2_9dec/`.
- **Checked:**
  - **Serpent curvature, measured in Play.** Chord ÷ arc over 30 s with two power beats:
    - player dragon 0.43–0.74, never above 0.80;
    - stand dragon: the loop stays ≤ 0.80; the worst is 0.89 for about 0.5 s during each rear, as a helix (it was 0.98).
  - 12-frame front and side sheets.
  - Mannequin front and 3/4 shots next to a player, side by side with the refs.
  - Buy screen on PC:
    - rainbow edge zoom: slanted left, straight right;
    - stock in the header.
  - Phone 844 px: the header row fits.
  - **Not checked:**
    - the full phone layout (the fake resize breaks the shop's own layout);
    - 2 clients (MCP Play is one client; the build no longer depends on the viewer).
- **Don't:**
  - Don't copy the viewer onto a FixedBody stand.
  - Don't lerp the dragon's head between two differently spinning paths: always one angle.
  - Don't put a hand-copied rainbow edge on a flat slab: Kit.RainbowEdge picks the right one.

## 2026-12-09 HUD scales with the screen, one uniform scale per piece (ui-polish, saved v3291, NOT published)
- **Decision:** the leaderboard (TOP LIFTERS) and the gym entry banner now scale with the screen through ONE uniform UIScale. It follows the HUD's own screen scale (Kit.Scale), and the PC look the owner approved (1920x1080) is the reference size. No piece is sized as separate X and Y fractions of the screen.
- **Leaderboard:** it was fixed screen px (about 380 px wide on every device: about 57% of a phone's width, 19% of a PC's). It is now Kit.Scale x (1.0 / Kit.ScaleFor(1920x1080)), with a floor so its smallest word (15) never shows under 10 device px. Result: PC unchanged (372 px); phone 667x375 is 37% of the width, readable. The panel hangs under the top-right tile row (measured from the TOP tile), and it re-lays when the screen changes.
- **Gym banner:** it was UDim2.fromScale(0.8, 0.16), which changed shape with the aspect ratio (against the owner's rule). It is now a fixed 560x44 shape plus a Kit.OnScale UIScale; PC words stay about 58 / 40 px.
- **Reason:** owner: "on phone, the leaderboard is so big ... we should scale ui's depending on the resolution?" and "dont make the mistake of a square button becoming rectangle in some resoloution and rectangle button becoming square in some resolution".
- **Where:** StarterPlayerScripts.LeaderboardClient (scaleNow, anchorNow, Kit.OnScale re-layout); StarterPlayerScripts.GymBannerClient (holder size + UIScale).
- **Checked:** a client probe measured the AbsoluteSize width/height ratio of every visible HUD button, tile, icon and card at phone 667x375, tablet 1024x768, PC 1920x1080 and ultrawide 2560x1080 (Studio TestPhoneSize). Both runs were clean (80 pieces off a machine, 134 on a machine); the only one that changed by more than 2% was MachineHud PlateRackPanel. That is a scrolling list whose height fills the screen (it shows more plates on tall screens), and the plates and buttons inside it keep their shape. Most HUD ScreenGuis already sit under a Kit.Root with a uniform UIScale. TopbarPlus (coins/EXP pills) and the top tiles follow Roblox's fixed topbar, which is the same size on every device by design. StatsLabels switches to its Compact size set on phones and short screens. No console errors. Shots: `Art/UIPolish/shots_9dec_hudscale/`.
- **Not fixed (fixed px, no screen scale; popups, not the always-on HUD):** PoseName (260), RivalCard (380), RivalWin (360), StoryCard (380), Wardrobe (280), GoToEdge arrow (88), TapHint hand (54). They keep their shape but don't follow the screen size.
- **Not reproduced:** the trainer roll's bottom bar sat over the card at ultrawide, but only after the test size was switched in the middle of a reveal (the card layout is measured once, when the reveal starts). A fresh roll at each size still needs checking.
- **Don't:** never size a HUD piece as separate Scale X / Scale Y fractions of the screen; never size an always-on HUD panel in raw screen px. Use offsets under a Kit.Root, or a UIScale from Kit.OnScale. Judge every UI size change at phone, tablet and PC side by side.

## 8 Dec ~19:22 UTC: PUBLISHED v3291
- Decision: published the owner-ask batch v3245-v3291 (plates-only weights, EXP/plate pace, new-player no-auto-move pass, arm-wrestle camera, Store one-tap buy, admin panel, NS round 2, HUD scaling).
- Reason: owner "Yes, publish". Re-test: Play from the menu, console clean (only the old Xmas_Enabled config notice), Test* clear.
- Where: File > Publish in the open GYM ARC Studio (computer-use click, no open_application).
- Checked: Output "Published new changes" / v3291.
- Don't: auto-move new players without a tap; time-driven Coach Dex lines; fixed-pixel HUD sizes or separate X/Y screen fractions (shapes must keep their ratio).

## 2026-12-09 Small cards and big cards never share the screen
- **Decision:** while any MiniOffer card (ROLL NOW, offers) is up, the gold GO/FULL button hides; the first CANDY CANES card waits 1.2 s, then for ALTER/GROW, a PR (2.5 s) and any MiniOffer; CaneIntro counts as a UIBus moment.
- **Reason:** live check: ROLL A TRAINER drew over FULL! NEXT; CANDY CANES opened on the same frame as BODY ALTER READY and on top of the TITAN offer card.
- **Where:** Shared/UI/MiniOffer (AnyShowing), ProgressClient otherGuideUp, AdventClient busyForCanes + caneIntro, UIBus.MomentGuis.
- **Checked:** Studio Play v3296, shots in Screenshots/2026-12-09 new-player pass/live checks.
- **Don't:** add a bottom card or a modal that skips MiniOffer.AnyShowing / UIBus.MomentOn.

## 9 Dec: Christmas Pass approved (owner: "Yes, build it")
- **Decision:** build our own season pass, following the payer-conversion proposal:
  - 40 levels; points only from playing (rolling quests from our systems, a daily x2 challenge, canes);
  - a free row worth having on its own;
  - Premium 399 (Holiday Pass folded in), +1 level 49, +5 levels 199;
  - level-40 capstones: free +10% EXP, premium +20% EXP, forever;
  - it ends 6 Jan with the event.
- **Reason:** Winter Arc's pass is steady, honest season revenue; the sim showed about +30% at 399. Our Christmas event gives it content.
- **Where:** `GYM ARC/Monetization/2026-12-09 Proposal - Store patterns + Christmas Pass (from Winter Arc).md`. Built by payer-conversion.
- **Don't:**
  - sell points or a paid swap;
  - add titles or crates without odds;
  - copy Winter Arc's pass look;
  - let a daily player miss the free row.

## 9 Dec 2026: "2X EXP 15 Min" dev product created (creator-hub-ids)
- **Decision:** dev product "2X EXP 15 Min" = **3741764895**, 15 Robux, managed pricing OFF. Description: "Double training EXP for 15 minutes. Buying again adds 15 more minutes (up to 60)." Config key (added by payer-conversion under the Studio lock): LiftBoost2x.
- **Reason:** owner said "Yes, create it". It's a cheap boost button on the lift panel for payer conversion.
- **Where:** Creator Hub, universe 10769199336. Icon = the in-game Whey Isolate image (rbxassetid://116352481754144, a white tub with a cyan band), saved as `GYM ARC/Assets/item_icons/WheyIsolate_ingame_116352481754144.png`.
- **Don't:** use `Assets/item_icons/WheyIsolate.png` for it; that is an older bottle art that doesn't match the in-game boost row.

## 9 Dec 2026: North Star unverified checks (north-star, v3297, not published)
- **Decision:** (1) 2-player test PASS, no change: the stand boards (BoardLift, BoardHero, Stats) turn to each client's own camera (dot 1.00 on both, different yaws), both clients see the same fixed mannequin (139 parts) with its loop moving, and each client has exactly 2 dragons (1 on the wearer, 1 on the mannequin), so no stacking. (2) Phone 667x375 + 844x390: the compact SAVE badge covered the PACK card name (on PC too). Moved it to the tile's bottom-right (LimitedShop sizeTiles). Now PASS. (3) Dragon coil vs Coach Dex Comp Bench: segments were up to 0.42 studs inside the bar (18/80 frames). DragonAura.measure now finds the machine's top under a lying player (r.clear), and headTarget/rear keep the coil above it. Now PASS: 0/120 frames.
- **Reason:** founder asked to verify these open items before the next publish.
- **Where:** ReplicatedStorage.Shared.VFX.DragonAura (measure r.clear, headTarget lowY, rear upY), ReplicatedStorage.Shared.UI.LimitedShop (sizeTiles save badge). Shots in `GYM ARC/Art/NorthStar/checks_9dec/`.
- **Checked:** Studio Server+Clients test with 2 players (Player1 wearing NorthStar, Player2 watching), TestPhoneSize at both sizes, bench join with a box-distance test over 120 frames.
- **Don't:** use GetPartsInPart for coil-overlap tests (most machine parts have CanQuery off). Leave the Studio test client count at 0 and the mode on "Test" after a multi-client test.

## 9 Dec 2026: popups use one uniform screen scale (Kit.FitPopup) (ui-polish, v3301)
- **Decision:** the 7 fixed-px popups now scale as one piece:
  - `Kit.FitPopup(frame, min=0.75)` adds a "ScreenFit" UIScale = Kit.Scale × (1 / the PC 1920x1080 scale). PC looks exactly as before, it never drops below 0.75, and it is capped at 92% of the screen.
  - Applied to RivalCard, RivalWin, StoryCard (Benny challenge), PoseName and the GuidePath GoToEdge arrow.
  - The tutorial tap hand gets a UIScale = Kit.Scale, so it matches the REP button (43 px on phone, 123 px on PC; it was 54 px everywhere).
  - The pose name stays 8 px above the GO TRAIN goal button while it shows (checked every frame only while posing). It used to cover the button.
  - Wardrobe: N/A (Features.Wardrobe is off).
  - Ultrawide roll: a fresh roll at 2560x1080 is clean (card ends at y 405, bar starts at 434), so no code change. The overlap seen earlier came only from switching TestPhoneSize in the middle of a roll.
- **Reason:** owner: one uniform scale per screen, and shapes must never change. On phone the RivalCard was 90% of the screen height and the StoryCard 81%; on PC the hand was tiny next to REP.
- **Where:** ReplicatedStorage.Shared.UI.Kit (FitPopup, PopupRef), RivalClient, StoryClient, PoseClient (FitPopup + liftOverGoal), GuidePath ensureEdge, TutorialTapsClient (hand UIScale). Shots in `GYM ARC/Art/UIPolish/shots_9dec_popups/` (00_contact_sheet_popups.jpg).
- **Checked:** device px at 667x375, 1024x768, 1920x1080 and 2560x1080. The w/h ratio stays the same within 0.03 at every size. Phone: RivalCard is 43% wide and 68% tall, StoryCard 43% and 61%, nothing clips. No console errors.
- **Don't:** measure non-Kit guis under TestPhoneSize without dividing by blow = min(window/phone). Don't read a ScreenGui's AbsoluteSize while it turns on (it reads 800x600). Don't switch TestPhoneSize during a trainer roll and call the result a layout bug.

## 2026-12-09 After the tutorial: one next step at a time (NextStepClient)
- **Decision:** after the tutorial, one line of plain outlined text, "(press <BUTTON>)", plus a small bobbing arrow at the real button: the gold GO button, or the NEXT BOSS card's button. Everything else (Dex guides, chapter tips, ROLL NOW, hints, top cards) waits while it shows.
- **Reason:** owner, from the Winter Arc study: "after tutorial its just this clean text saying to click lift offs". Our post-tutorial screen showed 3-4 things at once and nothing pointed at the next step.
- **Where:**
  - `StarterPlayerScripts.NextStepClient`;
  - gates in UIBus (TopClaim, TopBusy, GuideUp), GuideClient BUSY_GUIS, ChapterTipsClient, RollNowClient and Notify.Hint.
  - Saved v3304, not published.
- **Checked:** PC + phone 844x390, a tap hides it, the queued toast shows after. Shots in `GYM ARC/Screenshots/2026-12-09 new-player pass/next-step hint/`.
- **Don't:**
  - give it a plate or pill;
  - let it hold the floor longer than SHOW_MAX (15 s), or Dex's guides starve;
  - size it from the camera viewport (use `Kit.Scale()`: TestPhoneSize and the real HUD agree).

## 9 Dec: clean-vibey (lighting moods, LED slots, gold inlays, music pill, JOIN GROUP)
- **Decision:**
  - warmer, less saturated gym moods;
  - one bulb colour;
  - slim LED ceiling slots;
  - matte gold floor inlays round machine zones;
  - a PHONK/AREA music pill in the top bar (PC only);
  - an always-on JOIN GROUP kit slab for non-members.
- **Reason:** the owner wants "clean and vibey" like Winter Arc, but principles only, not a copy ("their style is just clean but has placeholders").
- **Where:**
  - `GymMoodClient` MOODS;
  - `StarterGym.CleanVibey` (CeilingPanels, FloorOutlines);
  - `MusicPlayerClient`, `JoinGroupClient`;
  - `Config.Sounds.Radio`, `Config.UI.Glyphs` music_*;
  - `Shared.Audio` station/Skip.
  - Vault: `GYM ARC/2026-12-09 Clean and vibey pass.md`.
- **Checked:** PC + phone sim shots, MapAudit clean, FPS, member/non-member, toast lane.
- **Don't:**
  - glow the inlays (neon = their look);
  - name a glyph plainly (it overrides icons elsewhere);
  - put the music pill back on phone without a home (it pushes the ADVENT tile out);
  - raise Radio.volume above ~0.25 (phonk masters are 2–3x louder).

## 8-9 Dec 2026: passes given the instant Roblox confirms; VIP deal never shown to VIP owners (saved v3318)
- **Decision:**
  - **Passes:** MonetizationService gives a pass as soon as `PromptGamePassPurchaseFinished` fires with `purchased == true`. It no longer waits for `UserOwnsGamePassAsync`. Joins and rejoins still use `UserOwnsGamePassAsync` (`checkPasses`) as the source of truth.
  - **VIP deal:** StarterPackClient `timeLeft("Vip")` returns false for anyone who owns VIP or VIPDeal, and until `PassesChecked` is true. This covers the deal window, the DEAL tag and the open-after-Starter popup.
- **Reason:**
  - **Purchase check (founder, "no sales since v3291"):** Studio TEST purchases ran OK through the Store card (Auto Rep pass and Starter product) and the deal window (VIP prompt). ProcessReceipt is set once, and every id is live and for sale.
  - **The Auto Rep "delay":** it was Roblox firing the event only when the "Purchase completed" dialog is closed. The grant now lands 0.04 s after that.
  - **Trusting the purchase flag:** the event is server-side, so a client can't fake it.
  - **VIP deal:** it popped up for an account that already owns VIP.
- **Where:** ServerScriptService.Server.MonetizationService (the PromptGamePassPurchaseFinished handler) and StarterPlayerScripts.StarterPackClient (`timeLeft`).
- **Checked:** Studio: Auto Rep test buy gave `Pass_AutoLift` + "Purchased" 0.04 s after the event. A fired StarterPack event with VIP owned gave no VIP window after 10 s, and the Premium card showed.
- **Don't:**
  - Don't go back to asking `UserOwnsGamePassAsync` after a purchase.
  - Studio Play writes the REAL save (`IsPersistent`). For test purchases, set Workspace `TestMuscleExp` (saving off for the session).
  - The 8 Dec Starter test grant on rongstrix was taken back with the owner's OK (`Art/StoreRenders/undo_starter_test_rongstrix.lua`).

## 2026-12-09 First join: "future you" intro before Benny (FutureYouIntro, funnels-fork, saved v3323, NOT published)
- **Decision:** a brand-new save first sees ITS OWN avatar at the max build (North Star mannequin's MuscleG, top height) on the Golden Era Gym floor under spotlights, with 6 town NPCs cheering round it. "THIS IS YOU..." → TAP TO LIFT (auto after 3 s) → bar from the back to lockout, CRITICAL lift VFX, flash, cheer, gold "NEW RECORD!" → "...IN A FEW HOURS" → white snap to black → Benny's intro (its old vision shot left out) → tutorial. PLAY (kit gold button) from second 1 skips this AND Benny's intro.
- **Reason:** owner "Yes, build it": show the kid the payoff in the first 10 s so the skinny start reads as "the start of my arc", not "I am weak".
- **Where:** `ReplicatedStorage.Shared.VFX.FutureYouIntro` (vault copy `Research/2026-12-09 FutureYouIntro (Studio v3323).luau`); `TutorialClient` (Prefetch before the menu, Play when savedStep == 1); `IntroCutscene` (vision wrapped in `if not UIBus.FutureYouShown`); `StoryService` BEATS + `future`; `MirrorService` IntroPotential uses the North Star MuscleG.
- **Rules kept:** once per save (Story key `Benny:future`; a save that saw `Benny:intro` never gets it); body asked for while the menu is up (`Prefetch`), scene dropped if body or gym isn't ready in 2 s; ScreenGui named `IntroCutscene` so GuiGuard/UIBus hold the HUD and every popup; plain outlined text only; Reduced Motion = no shake, soft flash.
- **Checked (Studio, FreshPlayer, 9 Dec):** run 7 watched (ready 0.14 s, crowd 6, head faces camera 0.95), run 8 PLAY at ~2.5 s → `skipped`, Benny skipped, tutorial "GO TO FLAT BENCH" at gt 8.4 s; run 9 phone emulator 844x390 watched; run 10 timing: future-you 2.8→11.5 s (8.7 s), Benny 11.8→24.7 s, tutorial 25.4 s → adds ~9 s before the first rep (limit 20 s). Shots + video: `Screenshots/2026-12-09 new-player pass/future-you intro/`.
- **Don't:**
  - Don't face the body with `-FACE`: measured, the rig's root front IS its face; the cameras sit on +FACE.
  - Don't stand it inside `HallStatues` (the statue code turns it round); it lives in its own `FutureYouSet` folder.
  - Don't fire IntroPotential twice within 30 s (MirrorService rate limit): Play reuses the Prefetch rig.
  - The phone emulator (`TestPhoneSize`) shows TAP TO LIFT over the chest only because `Kit.Root` is a phone-sized box at the top-left while the letterbox bars fill the window; on a real phone the root is the full screen.
  - Risk to watch (impatient kids): ~22 s of cutscene before control if they never press PLAY (8.7 s ours + 12.9 s Benny's). If the onboarding funnel drops at "intro", shorten Benny's intro after a watched future-you first.

## 9 Dec 2026: cut list round 1 (dup-systems, saved v3328, NOT published)
Owner: "remove systems or things if needed". Source: `GYM ARC/2026-12-09 Cut list.md`.
- **#4 BETA badge off.** Decision: `Config.Titles.BETA_BADGE_ENABLED = false`. Reason: the beta is over; the toast was noise on join. Where: Config.Titles. Checked: compiles, no errors. Don't: turn it back on; the badge itself is kept for players who have it.
- **#10 PlateForgeClient deleted.** Reason: its booth (Town.GemMineGym.PlateForge) is gone, the script did nothing. Where: StarterPlayerScripts. Don't: delete PlateForgeUI, it is Coach Dex's PLATES tab (PumpShopClient).
- **#2 one quiet lane for nice-to-know notes.** Decision: new `Notify.Passive(text, key)`: max 1 per 20 s, only if no toast in the last 20 s, none waiting, no `UIBus.NextStepUp`, no story scene; otherwise dropped (not queued). Rerack +coins, rush hour, season on and offline coins now use it. The Pro Gym welcome toast is cut (GymBannerClient names the gym). Growth Spurt 25% / 75% coin-only toasts are cut (the body pulse and the coins stay); the 50% one with the free roll still shows. Where: Shared.UI.Notify, RetentionClient, ProgressClient. Don't: route tutorial, reward, purchase or lock toasts through Passive.
- **#2 kept: CoinsSpent "-341 · Trainer roll" under the coin counter.** Reason: it was the owner's own fix (10 Nov: "coins dropped ... with no message"); it's a small float, not a toast.
- **#11 SKATE waits for Growth Spurt 2; #14 PHOTO too.** Where: SkateClient refresh(), PhotoModeClient heartbeat. Don't: hide SKATE while the player is already skating. Wardrobe was already off (`Features.Wardrobe = false`).
- **#3 hide locked tiles:** already on (`SideMenu.HideLocked = true`). **#13 Seasons kept:** Winter carries the Sled Pull, +25% coins and the Snow Plow badge. **#16 Fame kept:** it is the Hall of Fame record. **#9 court kept:** no analytics event counts court matches, so there's no number to cut on; add one (CourtService) if we want to judge it later. **#1 goal stack:** the right column already shows one card; nothing goal-like outside it showed in the fresh run.
- Checked: fresh-profile Play before and after (intro → tutorial → Flat Bench): 0 toasts, 1 card, no Output errors in both. The tutorial already drops plain toasts, so the cuts show after the tutorial; REP taps can't be sent through MCP, so the after-tutorial minutes weren't played. Phone (TestPhoneSize) and PC shots: layout unchanged. Side note: the GrowthSpurt card blinks on/off 3 times in the first ~10 s (intro → HUD), before and after.

## 9 Dec: North Star serpent rests on the shoulders, moves only when lifting
- **Decision:** DragonAura v6. At rest the serpent drapes over the shoulders like a stole: head on the right shoulder looking forward-out, body behind the neck, tail over the left shoulder hanging down the front. Idle = breathing, head sway + slow look-around, tail flick. A rep (or crit) wakes it into the old coil/surge/rear for 3 s (ACTIVE_HOLD), blend 0.55 s (MIX_TIME), then it settles back.
- **Reason:** owner (screenshot of the NORTH STAR PACK with circles on both shoulders): "only make the serpent dragon move when the player lifts ... the circle is its head and the other one on the other shoulder is its tail ... must have idle animation".
- **Where:** ReplicatedStorage.Shared.VFX.DragonAura (drapePath / sampleDrape / place blend; r.active, r.mix, r.dr from measure()). Rides UpperTorso, so it follows walking and benches. Saved v3342.
- **Checked:** Play front / back / 3-4 shots + video rest -> rep -> rest (Screenshots/2026-12-09 serpent shoulders/). First try had the head over the face (too high, turned in): neck lowered to the shoulder edge, head turned ~25 deg out.
- **Don't:** put the head higher than the player's chin or turned toward the face; don't make it fly around when idle.

## 9 Dec: work from the owner's alt account while the main account's appeal runs
- **Decision:** the owner says the main account was flagged wrongly and appealed. Until it clears, Studio runs on the owner's alt (the owner signs in; group role with edit rights), and uploads are allowed from it too (owner's choice, told the risk: Roblox bans alts used to get around moderation).
- **Where:** all GYM ARC Studio + upload work. Uploads go to the group as creator, as before.
- **Don't:** re-upload the exact images that were refused (Holiday Pass, VIP) without a look at them first; never sign in for the owner.

## 9 Dec: remove talents, keep Run Cards
- **Decision:** the 15 talent cards (Run Cards v2) and everything they add to lifting (TALENT bar, timing ring, hold reps, shards, BOND prompts, screen edges, TALENT POWER) go. Run Cards stay as plain boost cards. Held talents become a Legendary boost card of about the same value (one time, with a toast); old save keys stay readable for revert.
- **Reason:** owner: "ok lets remove the talents" after the cut list review (#12): talents made a second "pick a power" layer and cluttered the lift screen; Run Cards themselves are simple and give each Body Alter its reward moment.
- **Where:** worker dup-systems, after the store art hold. Plan in `2026-12-09 Cut list.md` #12.
- **Don't:** take earned boosts away; remove the Run Card pick itself.

## 9 Dec 2026: talents removed, Run Cards stay (cut list #12, dup-systems, saved v3356, NOT published)
- **Decision:** the 18 Run Card talents are off (owner: "ok lets remove the talents"). Run Cards stay as boost cards. `RunCards.TalentsOn = false`; Rare / Legendary pick slots give the stat cards of that rarity (odds unchanged: checked over 3,000 offers, 65 / 28 / 7%, 0 talents). Rare/Legendary stat cards are no longer labelled CLASSIC (only Epic is).
- **Reason:** the talents doubled the late-game lift HUD (TALENT bar, soft timing ring, hold reps, shards, BOND, screen edges) and its rules; the game should feel clean. Only 1 of 50 sampled live saves held a talent.
- **Where:** TalentService + TalentClient moved (disabled) to `ServerStorage.Removed_9Dec_Talents`; `Main` no longer starts TalentService (MachineService / ActionService calls were already guarded, so reps run as with no talents). `RunCardService.ConvertTalents` (on join, once): each held talent (run, legacy active, legacy stored) becomes a Legendary card per `RunCards.TalentBecomes` (EXP talents -> All, stamina -> Stamina, Spotter's Call / Iron Bond -> Trainers, Lucky Plate / Golden Hour -> Coins); an offer with a talent in it is rolled again; originals kept in `runCards.talentsBefore`, flag `runCards.talentsConverted`. Toast via PlayerEvent "TalentsConverted" (RetentionClient, Notify.Reward). MY BUILD hides the TALENT POWER card. Studio test hook: Workspace `TestTalents` ("run ids|legacy ids", FreshPlayer only).
- **Checked:** fresh save: no change, no errors from this. Test save with 3 talents: converted to Trainers/Coins/Stamina Legendary, offer rolled again, toast shows (kit style), lift screen has no TALENT bar, stamina 108 -> 157 (+45% card works). PC + phone-size shots. The pick screen itself was not opened in Play (the tutorial blocks it); the offers were checked in code.
- **Don't:** delete the talent table in Config.RunCards or `talentsBefore` (old saves, undo). Don't remove the POWER RING: it isn't a talent (owner, 4 Dec).

## 9 Dec 2026: North Star stand price readable + Store preview redone (north-star, v3362, not published)
- **Decision (stand):** the stand mannequin floats 1.2 studs up (was 1.9; StandV6Client FLOAT_UP) and the header plate sits 1 stud higher (HeaderGui.StudsOffset 0,1,0; the owner's HeaderAnchor stays). The mannequin has DragonCeilY = 8.4: DragonAura eases the serpent's head path under that height with a tanh knee (no flat clamped bar), so the surge passes beside him, not over the price. Before: the head top swung 9.44-10.0 over the price text at 9.0-10.0, and the serpent was in front of the stock/price in 32/160 frames. After: head top peaks 9.42 under the price at 9.98+; the serpent is 0.05 stud into the text box's bottom padding in ~3% of frames (glyphs clear).
- **Decision (preview):** LimitedShop's booth body is the stand's showcase mannequin (max build, black top), with the player avatar as fallback. It is aimed by its root part (the mannequin's pivot faces away). The idle is a grounded power stance (breathing, sway, fist clench). Every 5.5 s an eased double-biceps beat (fists beside the head) plays LiftFX.Preview + DragonAura.Rep. The preview body has its own DragonCeilY (head + 1) so the surge stays in shot. Camera: body + float measured before the FX, x1.3 height, width + 3 for the coil. Podium #0A0B0F, reflectance 0.02.
- **Reason:** owner: "his head kind of blocks the price tag. and also in the preview, the character look so bad and animations are so bad too".
- **Where:** StandV6Client (FLOAT_UP), Gym.NorthStarStandV6.Header.HeaderAnchor.HeaderGui (StudsOffset), Gym.NorthStarStand.Mannequin (DragonCeilY), Shared.VFX.DragonAura (measure r.ceil, headTarget soft ceiling), Shared.UI.LimitedShop (showcaseSource, IDLE_A/B, allJoints, idlePose, showOnStage, frameCamera, podium). Shots + side-by-side with Blade Ball: `GYM ARC/Art/NorthStar/preview_fix_9dec/`.
- **Checked:** Play: stand from the approach at 12/20/30 studs, top and bottom of the float, plus a serpent surge. Preview opened through the real stand prompt (a plugin-side require of LimitedShop has no Gauntlets preview hook) on phone 844x390 and PC, idle and beat.
- **Don't:** raise the float or the coil again without re-measuring against the header text. Put a raised fist in front of the preview face. Test the preview by requiring LimitedShop from a plugin/command (it misses the registered previews).

## 2026-12-09 - Lift HUD all on the right (v2 + option A), saved v3365
- **Decision:** On a machine everything sits on the right at today's sizes. From the top: RECORD LIFT, the weight card, AUTO REP, (2X EXP), PUMP, then REP at the right thumb. STOP sits left of REP on its line, and EXERCISE sits above STOP. The plate rack is always open, docked just left of the stack (scale 1 on PC, 0.9 on phone), with REMOVE kept. While lifting, SpurtStrip, GrowthBar, TalentBar/Edges, ActiveBoosts, TopTiles, Leaderboard, JoinGroup, GymBanner and SpurtNeeds step aside (GuiGuard lift hold, keyed on OnMachine). They come back after STOP with whatever their own scripts asked for meanwhile. The stamina bar shows only under 30% and stays until full. A new LiftFramingClient slides the camera focus (CameraOffset) so the lifter sits in the free left area, and the bar's plates stay in view.
- **Reason:** Owner: "on other games, when u go on a machine, the machine UI is all on right side only". Owner rejected v1 ("so many things became compact"), so nothing shrinks. Founder chose A: the owner's 5/6 Dec words say the rack is always open, with no PLATES button.
- **Where:** MachineHud apply (STOP/EXERCISE), PlateRack place (dock), HudBottom (LowShow latch, avoids STOP/rack), ReplicatedFirst.GuiGuard (LIFT_ASIDE/liftHeld), StarterPlayerScripts.LiftFramingClient (new). Also the MachineClient refreshTier goal line (plates-vip): looking past your max, the goal names the weight you're looking at.
- **Checked:** Bench, squat rack, leg press, hack squat, dumbbells (picker + EXERCISE) and treadmill. Sizes: PC 1354x801, 844x390, 667x375, 740x360, 1024x768, 1280x720, 2560x1080, plus a live resize. No overlaps between rack, card, AUTO, boost, PUMP, REP, STOP and EXERCISE at any size. Hidden screens came back after Leave, Leaderboard included. Stamina stays hidden at full while lifting. Fresh-save tutorial: bench, tap hand on REP and rack open all work. The console shows no errors from these scripts. Shots: `Art/UIPolish/machine_column_9dec/built_v3365/`.
- **Not checked live:** the plate-beat HintCard (it only fires after reps raise your cap; I couldn't tap REP in this Studio because synthetic clicks don't register). The DB curl goal line at max 100 (needs a high-level save). The stamina bar actually dropping under 30%.
- **Don't:** Never shrink these pieces to make room. Never bring back a PLATES button or the left-edge rack.
- **Correction (9 Dec, talents removal):** "MachineService calls were already guarded" was WRONG. `pcall(require, script.Parent.TalentService)` at MachineService line 709 threw on every REP once the module was gone (0 EXP). plates-too-heavy patched it in its hold. Every other leftover reference was checked and is safe (list sent to plates-too-heavy). Lesson in Brain/00 BRAIN.md.
- **Re-test (9 Dec, saved v3368):** the MachineService `talents()` lookup was still unpatched at v3367 (every REP errored). It's now `local function talents() return nil end`, and ActionService's two TalentService lines are gone. Checked in Play (FreshPlayer + TestTalents with 3 talents): conversion to Trainers/Coins/Stamina Legendary, second run converts 0 (the toast only fires once), the Run Card pick opens (Studio hook `TestOpenRunCards`) with only boost cards (Common, then Rare +8%/+20% and Legendary +60% after the reroll, no CLASSIC tag), odds panel 65/28/7. Its rule line no longer says "a Legendary only comes once you hold the card it needs". Picking a card works. 4 real reps through MachineAction "Lift" count (3/8, EXP 0 -> 36.7K) with no errors; the lift HUD has no talent pieces. PC + phone-size shots.

## 9 Dec 2026: LEGEND, the Hall of Fame resets nothing (post-hof, saved v3372, NOT published)
**Decision:** entering the Hall of Fame (Alter 15) keeps everything: body, height, muscles, weights, plates, alters, Run Cards. The ceremony, statue, star 1 and title stay; the ARE YOU SURE popup, the Legacy card pick and the "START OVER" text are gone. After star 1, a legend earns +1 star for each plate tier LIFTED (a plate step as a machine's best) and one at Alter 20 and Alter 25. Star 1 = x2 EXP, +10% EXP each star after; +10% coins at star 3, +20% at star 5. Saves that reset before 9 Dec become legends on load: they keep their stars, their old (bigger) EXP/coin bonus stays as a floor (fame.expFloor/coinsFloor), and they get back the higher of now vs peak (fame.peak, alter.best) once, with a "YOUR LEGEND BODY IS BACK" card; a save with no peak data gets Alter 15 + 7'0" + every muscle at the Alter 15 goal (880). Their LVL stays the same (levelBase lowered by what the muscles gained). The Hall's Fastest Run board shows Most stars (new store LB2_HofStars). MAX OUT counts at most 10 stars. A plate step you lifted never locks again after an alter. Legends' HUD strip reads "★N LEGEND · NEXT STAR" and opens the Star Track, whose right side shows the next plate tier or star alter.
**Reason:** owner, 9 Dec: "i get tired of training after i hall of fame". Run 2 started at 5'0" with light weights and plates locked, nothing new, ~4 h replay, TOTAL frozen (vault note [[2026-12-09 After Hall of Fame - why it's tiring and the fix]], Option A, founder approved). Never take away what players earned.
**Where:** Config/HallOfFame (Legend, Perks/PerksV1, ExpOf, CoinsOf, StarSources, TargetStars, NextSources), Config/Gains, Config/Machines.UsableTier, Config/MaxOut, Config/Leaderboards, PlayerData (EnterHallOfFame / V1, MakeLegend, RaiseStars), HallOfFameService (recheck on join + every 5 s, Star / LegendBack cards), ActionService, LeaderboardService, HallOfFameClient, HallChoiceClient, ProgressClient, StarTrackClient. Backup of the old scripts: ServerStorage.Legend_Before9Dec. Switch off: HallOfFame.Legend = false (the reset version is still there as V1). Patch: Patches/2026-12-09 LEGEND - Hall of Fame resets nothing.lua.
**Checked:** Play on temp data: Alter 15 star 0 -> Enter: no popup, ceremony, star 1, nothing reset (7'0", Alter 15, same muscles + LVL); lift a 100 LB plate -> star 2 within 5 s; star 3 card "x2.2 EXP · +10% coins". A star-1 reset save (5'0", Alter 2, muscles 60) -> 7'0", Alter 15, muscles 880, LVL same. A star-12 save with no peak -> floor grant, star 14 (12 + 2 lifted tiers), EXP stays x4.8 (old floor). Pace: Calc/legend_pace_sim.py: the plate phase is ~2.5x faster for a legend (76 -> 30 min in the sim player); tier-to-tier shape unchanged; Creator Hub HallOfFame_EXPScale tunes it.
**Don't:** reset a legend's body for any reason; give stars for coins alone (plates must be LIFTED); remove the floor fields (old saves would lose bonus); make MAX OUT count more than 10 stars without re-checking the ranks.

## 9 Dec 2026: Reps cover the same share of the body at any size (rom-scale, saved v3377, NOT published)
- **Decision:** deadlift and row use a kid-size barbell (plate radius and bar thickness × height/7'0", min 0.55; length kept; full size again on leave). Bench/row bar clearance scales the same way. Row back angle 54-60°. Standing lifts pull the camera in to ~1.75 body heights once.
- **Reason:** owner: "when im 4'0 ... the tiniest range of motion". Measured: 4'0" deadlift 9% of height (7'0": 25%), because the 7'0" plates hold the bar above a kid's hanging hands; the camera kept a 7'0" zoom so a kid filled half the pixels.
- **Where:** MachineClient `bars.kitScale`, `bars.setKit`, `bars.floorGap` (before POSE_ANIMS.Deadlift), Deadlift/BarbellRow/BenchPress poses, trackPlate, the leave reset, the lift camera's end. Backup: ServerStorage.RomScale_Before9Dec.
- **Checked:** Play at 4'0": deadlift 23% (was 9%), row 11%, bench 18%, squat 25%, OHP 29%; 7'0" unchanged except row 14% (was 11%). Kid plates sit on the platform (no clipping), bar below the knee; plates back to full size after leaving. Shots on PC only; the phone view wasn't checked.
- **Don't:** go back to fixed-stud plate sizes or bar clearances for poses; don't let the kit scale the plates' length along the bar (they'd slide off the sleeve).

## 9 Dec 2026: big bodies' shoulders (V-taper) + North Star serpent smoothness (north-star, v3380)
- **Decision 1 (shoulders):** the owner said of the North Star showcase body: "he look like he have narrow clavicles". The fix is in BodyStages, so every big body as others see it gets it: other players, NPCs, the stand mannequin and the Store preview. The UpperTorso stage pieces (front + back) get a FLARE:
  - x1.2 wider, x1.08 taller, x1.04 deeper;
  - raised 5.5% of the torso height;
  - FLARE runs from 0 at g 0.5 up to full at g 2 (the mass monster). At g100 it is 0.33, at g060 0.07.
  
  The collar now slopes up toward the jaw (traps) and the shirt reaches under the delt caps. The waist (LowerTorso) is not touched, so the V-taper gets stronger. The drape serpent re-measures the torso stage and widens with it.
- **Decision 2 (serpent):** owner: "the north star serpent doesnt move smoothly". Fixes in DragonAura:
  - (a) Near rigs (the stand, the preview, players under 30 studs) update EVERY frame while LOAD ≥ 0.8. Before, they updated at 30 Hz, so the serpent moved every other frame.
  - (b) A new path point closer than 0.08 studs used to be DROPPED, so the head moved in 0.08-stud steps. Now the live tip moves.
  - (c) Re-measures (every 2-5 s) ease in at 5/s instead of jumping.
  - (d) The coil path keeps turning (35% speed) while the serpent rests. On the next rep the head used to jump from the stale end of the path.
  - (e) MIX_TIME 0.55 → 0.8, because the settle onto the shoulders stopped hard.
  
  The vault copy `Art/NorthStarDragon/DragonAura.luau` is refreshed. It was pre-v6.
- **Reason:** ratios from Gym League's Diamond body (`Research/gym_games_play_2026-12-09/`):
  - traps rise to the jaw;
  - the delts overhang the arm;
  - shoulders are ~1.7x the waist and ≥3.2 head widths.
  
  Our gmon torso stage was a box with a flat collar at chin height, and the shirt ended inside the delts.
- **Where:**
  - `ReplicatedStorage.Shared.BodyStages`: FLARE, flareSize, offsetOf lift, place;
  - `ReplicatedStorage.Shared.VFX.DragonAura`: SMOOTH_LOAD, MEASURE_EASE, measure/easeMeasure, push, theta, MIX_TIME.
  
  Shots are in `Art/NorthStar/shoulders_9dec/` (shoulders_before_after.jpg front / 3-4 / back + ref, stand_before/after, after_showcase_and_coachdex.jpg).
- **Checked:**
  - Play: showcase torso stage 3.21 → 3.86 wide, front / 3-4 / back before | after. Coach Dex (gmon, outfit) also looks right.
  - The stand: the gauntlets sit unchanged, and the price stays readable with the serpent (video strip).
  - Serpent head speed per frame: rest 0.1-0.4 studs/s, smooth. The surge-in is now a smooth ramp (4→9→13→19→37→31→25 studs/s) and no longer pops from a stale path.
  - No new console errors.
- **Not checked:**
  - Studio here ran at 15 fps, so no real 60 fps clip; it needs a phone / PC play check.
  - The g060/g100 bodies (Luna, Marcus) only get a small flare (+1.4% / +6.6% width). They draw plain past ~80 studs and were not looked at close up.
  - Your OWN body (live EditableMesh muscles, MuscleRig) does NOT get the flare: you see your own shoulders as before.
- **Don't:** widen the arms or move the arm sockets for this; the delt caps already overhang. Don't flare small stages (g<0.5): their torso already fits.

## 2026-12-09 post-hof: LEGEND BAR + legend titles + Star Track title ladder (founder picks, saved v3389, NOT published)
- **Decision 1 (LEGEND BAR, ★1):** a legend's bar (the lifter on the machine has FameStars ≥ 1) has a gold shaft (#E3B341), black steel sleeves (#1E1F24) and gold collars / end caps (PlateClient recolours its own parts + the machine's shaft part, colour kept in PreLegendColor; no new parts). A legend's held dumbbells get a gold handle; heads stay polished black steel (owner 9 Dec). The ceremony card adds "NEW: LEGEND BAR (gold bars + handles)"; Star Track ★1 lists it. Config: HallOfFame.LegendBar / LegendBarStars.
- **Decision 2 (titles):** over the head the ★ is in its tier colour (bronze 1, silver 2-4, gold 5-9, diamond 10+) and from ★5 a word follows: LEGEND (5), ICON (10), IMMORTAL (20), plain outlined rich text in line 1 (HallOfFame.TitleSteps / TitleOf). No plate.
- **Decision 3 (ladder, founder approved):** a strip on top of the Star Track: ★1 HALL OF FAME · ★5 LEGEND · ★10 ICON · ★20 IMMORTAL in tier colours with Kit.Bar under each (reached = full, next = your stars toward it). Window +40 px.
- **Decision 4 (bug fixes found in the test):** (a) ClientData dropped every change that reached the client before its first copy of the save, so an old reset save's restored legend body (and other join changes) never showed on screen (HUD said 6'1.6" / 8.4M while the server had 7'0" / 880). Early changes are now kept and replayed in order on top of the copy. (b) HallOfFameService waits for `DataSent` (set when the client got its copy) before MakeLegend. (c) The "YOUR LEGEND BODY IS BACK" card waited for nothing and fired under the join story scene: it now waits for gameplay + the story scene.
- **Studio test hooks:** `TestResetPeak` (with TestHallOfFame + TestStars: a save that reset before LEGEND), `TestQuiet` (guides seen).
- **Checked (Play):** ★5 save: tag "★5 LEGEND" gold; Flat Bench: gold shaft / black sleeves / gold caps; Bicep Curl: handle #E3B341, heads #24242A; Star Track ladder PC + TestPhoneSize 844x390 (fits, bars right); ceremony card text seen live. ★1 reset save: server + client 7'0" / Alter 15 / 880, bronze "★1", LegendBack card after the trainer roll. 0 script errors. Shots: `Screenshots/2026-12-09 LEGEND bar titles ladder/`.
- **Spawn pedestal:** HELD (Starter Gym = owner hand layout). Mock placed at (-13, -34) only for shots, then removed; not in the place. Finding: it is NOT in the spawn's default view (spawn faces -Z, it sits ~60° left), and Benny stands in the sight line.
- **Don't:** put a code-drawn plate behind the title words; paint dumbbell heads gold; drop early DataChanged events in ClientData again.

## 9 Dec 2026: Full-range reps at every size, hold 2 (rom-scale, saved v3394, NOT published)
- **Decision:** bench lockout over the shoulders, bar to the bottom of the pecs; row 75 -> 50 deg back angle; kid barbell (scale/1.4)^1.3 x 0.88; drive 0.45 s; lift camera ~2.1 body heights; LiftFramingClient also moves the lifter UP above the bottom plate strip (cap 0.18 of the screen).
- **Reason:** founder: bench >= 23, row >= 20, curl >= 22, deadlift >= 26% of height at every size; 5 of 6 top gym games do full reps in ~0.6 s. The new plate strip hid a 4'0" deadlift bar.
- **Where:** MachineClient (FEEL.Press, bars.kitScale, BenchPress, BarbellRow, lift camera fit), LiftFramingClient (freeBottom / currentUp). Backup: ServerStorage.RomScale2_Before9Dec.
- **Checked:** Play 4'0" / 7'0": bench 23/24, deadlift 27/27, row 21/27, curl 29/32, squat 25/25, OHP 29/31. Frame sheet GYM ARC/Research/rom_2026-12-09/rom_frames_v3394.jpg.
- **Don't:** shrink the bench bar clearance further (it touches the chest now); raise the drive past ~0.5 s without the economy check (each 0.1 s = ~9% fewer reps a minute).

## 9 Dec 2026: One popup at a time, the shared moment gate + DUMBBELLS sign + phone strip glass (ui-polish, saved v3399, NOT published)
- **Decision:** every popup that opens by itself takes a turn in `UIBus.ClaimMoment` / `MomentFree`. That means one at a time, 1.5 s after the screen goes calm, and never from a sit until the first rep (+2 s after rep 1 of each set).
  - Wired in: CANDY CANES!, the trainer gifts' roll, BODY ALTER READY, FREE ROLL, the chapter tip arrow, RANK UP, Dex's guide box, and THE RUNWAY / streak / gym banner (their first show).
  - A small kit card, a Dex tip, a gated top card or the RANK UP screen counts as busy.
  - After its 120 s cap a popup still never opens over another one, and never skips the gap.
  - Also: the dumbbell / arm-wrestle world label is plain outlined gold words (no pill), smaller, 2 studs higher, with a 0.75 s fade. On phone the plate strip's glass is lighter and 8 px shorter (chips unchanged).
- **Reason:**
  - Founder (shot 14): the trainer roll + CANDY CANES + BODY ALTER opened together.
  - The overstimulated-kid run on a late save found more: THE RUNWAY beside the tip arrow, RANK UP 0.3 s after the alter, and a 7 s pile-up (roll + Benny + Dex + CANDY CANES) when an old 120 s cap ran out.
  - The DUMBBELLS pill broke the kit rule. The phone strip covered the lifter's legs.
- **Where:**
  - UIBus (end of module + TopClaim)
  - AdventClient, TrainerClient, ProgressClient, RollNowClient, ChapterTipsClient, LiftRankClient, GuideClient
  - MachineSignsClient, PlateRack
  - Studio-only player attribute `GateWhy`
  - Note: GYM ARC/Research/2026-12-09 Overstimulated-kid check - moment gate (late save).md
- **Checked:**
  - 4 Play runs, phone 844, late save (AFK kid and reading kid). The last run had nothing stacked.
  - Kid model: overload 6.2 s → 0 s per kid; KEY popups missed 100% → 0% (RANK UP 12% for the slowest readers).
  - Console clean. Shots in Art/UIPolish/moment_gate_9dec.
- **Don't:**
  - Open a new self-opening popup without `UIBus.ClaimMoment` (or `MomentFree` + `TakeMoment`).
  - Put a long-lived card (a countdown, an event chip) in `UIBus.GatedTop`: it would hold the gate shut.
  - Bring back a pill plate behind world labels.
- **Open (toast lane):** KEY toasts are too short for 7-year-olds. "FILL EVERY MUSCLE GROUP TO GROW" shows 1.2 s and "CHAPTER 1 · Beat Benny…" 1.9 s.

## 2026-12-09 post-hof: overhead tag in 3 lines + a LEGEND never reads TINY (founder, on v3389 shot 2; saved v3401, NOT published)
- **Decision 1:** a save with a Hall of Fame star shows at least lift rank 4, HEAVY HITTER (HallOfFame.LegendRankFloor; 755 lb = what the 7'0" body takes), in LiftRankService.publish (the rank and its buff). TINY on the v3389 shot was the Studio test save having no lift records; a real reset save kept its records (EnterHallOfFameV1 never touched data.machines), so nothing else needed restoring.
- **Decision 2:** the overhead plate is three lines with gaps: name + ★ title (0.63 studs) / rank wordmark (0.76) / ALTER n · crew (0.4); plate 9 x 1.97, bottom edge unchanged. Before, the rank art and ALTER shared one row and covered each other.
- **Checked (Play):** ★5 save: LiftRank 4 with TOTAL 0, rows measured at y 0-16 / 18-38 / 41-51 px (no overlap, the rank art stays in its row); ★1 reset save: bronze ★1 / HEAVY HITTER / ALTER 15. Shots at ~6, 7, 16 and 35 studs: `Screenshots/2026-12-09 LEGEND bar titles ladder/10-13`. 0 errors.
- **Don't:** put the rank art and the ALTER text on one row again.

## 2026-12-09 rom-scale hold 3: slower reps pay the same per minute, deeper leg press, body-sized lift camera (saved v3405, NOT published)
- **Decision:** rep = 0.45 up / 0.6 down / 0.1 hold (1.15 s); everything paid per rep x `Gains.TempoScale` (1.15/1.05): EXP (Gains.PerRep), coins (MachineService, with coinCarry), TrainerService.OnRep gains, Advent repsToCane. Long rep quests 120->110, 200->180, daily 100->90.
- **Decision:** leg press knee bend 130 deg at the bottom (MachineClient; Studio tune attribute TestLegKnee) = 24% of height.
- **Decision:** lift camera zoom from standing height x 2.1 (phone 1.8), 6-14 studs, held via a token; front-first angle sort; LiftFramingClient counts the phone plate strip from 72% height.
- **Reason:** founder: the slower tempo must not cost progress per minute; 13-15% leg press read as a twitch; a 4'0" lifter was 16% of a phone screen and seen from behind.
- **Where:** Config.Gains, MachineService, AdventService, Config.Quests, Config.DailyQuests, MachineClient (legpress pose + frameCamera), LiftFramingClient. Backups: ServerStorage.RomScale3_Before9Dec.
- **Checked (Play):** 6 server reps paid 21-22 coins (carry works, no errors); plate_pace_sim unchanged; phone 4'0" body 38% front view above the strip; frame sheet rom_frames_v3405.jpg.
- **Don't:** change rep timing again without changing TempoScale; push the leg press knee past 130 deg (knees hit the chest); short quests were left on purpose.

## 9 Dec 2026: Stuck-window self-heal in Kit + PlateRack refit loop guard (ui-polish, saved v3407, NOT published)
- **Decision:** Kit checks every 0.5 s, outside cutscenes (scripted camera, roll/story/intro screens, loading/menu):
  - A window that counts as open but whose screen has been off for 2 s is closed properly.
  - An open count higher than the windows really open (+ full-screen holds) for 2 s is set back. WindowOpen, the blur and ProximityPromptService then return.
  - Each heal warns `[Kit] heal: ...` with the window's name.
  - Also: PlateRack's need-tag refit runs once at a time and writes only a real change (>0.01).
- **Reason:**
  - rework-the-old-a, v3401: after the trainer roll / FREE ROLL card, WindowOpen stayed true, the blur stayed at 28 and prompts stayed off with no window on screen, so no machine prompt worked. Seen once; no root cause found by reading. Kit.Modal open/close is balanced, TakeScreen isn't used there, and the moment gate never opens or counts windows. Likely suspect: a window whose screen a scene switched off.
  - Also "Maximum event re-entrancy depth" in PlateRack.refit / Theme.fit when the device switched mid-Play.
- **Where:** ReplicatedStorage.Shared.UI.Kit (after Kit.FreeScreen), PlateRack (refit).
- **Checked:**
  - Play: a window opened, then its screen switched off. 2.5 s later it was closed, WindowOpen false, prompts on, blur 0, and the warn was in the log.
  - On the bench, 5 device switches (PC / 844 / 667): no re-entrancy errors, console clean.
- **Don't:** turn the heal off; if `[Kit] heal:` shows in a log, fix the window it names.

## 2026-12-09 cameras + leave spot (live study bugs B1 B3 B5 B9 B10; saved v3412, NOT published)
- **Decision (B1/B5, MachineClient frameCamera):** the screen-cover test is now 5x5 rays over the middle of the screen against each nearby machine box. Before, a box with one corner behind the lens counted as a full cover, so every angle lost near a row of machines and the fallback was a bad one. Also: a lens within 1.5 studs of another machine costs 0.5. On standing lifts the machine's own frame pieces (Post / Rail / TopBar / TopSide / Brace / Upright / Frame; CanQuery off) join as boxes. Candidate angles now include ±90 and ±120. There are 3 more test lines close to the body.
- **Decision (B3, RoofCameraClient):** a big solid wall (CanCollide, face ≥ 4x4 studs, not a machine or body) between the focus and the camera stops the camera 0.7 studs in front of it, glass included. Roblox's camera ignores the 72%-transparent Pro Gym glass.
- **Decision (B9, MachineService leave):** freeExit tries the pose's exit spot, then spots every 45° round the machine at 1x / 1.4x / 1.8x the distance. A spot needs a free 2.4x4.4x2.4 box (own pads count), floor under it and no wall between it and the machine.
- **Decision (B10, MenuCameraPath.Shot1_XmasTree):** Start/End moved out into the yard (14,4.3,-130 → 19,4.8,-133.5, looking at the tree). Before, it sat inside the back hall looking through the window wall. Only the camera marker parts moved; no owner pieces.
- **Checked (Play):** crunch 35/27, squat -60/-31, hack squat 12/20, deadlift, row, OHP and pull-up all see 14-15 of 15 body parts, with no blocker and the ceiling above. A temporary wall on the crunch exit gave exit (31.5,-71.2), no overlap; the other exits are unchanged. Pull-up zoom-out stops at the glass. Title shot shows the tree from the yard. Console: 0 errors. Sheet: Research/gym_games_play_2026-12-09/camera_fixes_v3412.jpg. Backups: ServerStorage.CamFix_Before9Dec.
- **B3 roof itself:** the 7 Dec RoofCameraClient already holds the camera under the ceiling (y 13.4 under 16). A grid scan found no roof holes inside the gym.
- **Don't:** test cover with the projected-corner box method again; give machine frame pieces names outside that list without adding the name.
- **Left:** OHP (against the wall) is seen from the side with one rack post at the left edge; the leg press phone camera (plate in front) is still open.

## 9 Dec: live bugs B4, B6, B7, B8 (dup-systems, v3421, not published)
- **B4, players yanked onto machines (TutorialClient):**
  - **Decision:** nothing moves a player unless they tap. The tutorial's slot steps no longer dash you there by themselves. The old last-slot dash put a kid walking to the Winter Yard on the Pull-Up Bar.
  - **The picker:** "What will you train next?" no longer picks. After 15 s it closes ("Closes in Ns"). The machines still on offer glow, the GO button reads PICK A MUSCLE and opens it again, and sitting on a glowing machine yourself counts as the pick. A tapped card still dashes you there. The go step's 90 s timeout waits while the muscle is unpicked: it used to choose LEGS for the player.
  - **Reason:** owner rule, "you only sit on a machine by your own tap".
  - **Checked (Play, FreshPlayer):** the picker closed with no pick, the player moved 0 studs, and the line and button showed.
  - **Not checked:** sitting on a glowing machine as the pick. MCP-fired reps left the client machine state stale, so the self-sit test couldn't run.
- **B6, Mega Gift Lift approach (MegaLiftClient):**
  - **Decision:** within 45 studs of the pad, while it waits (idle / join / lifting without you), the LIFT THE GIANT PRESENT panel shows STAND ON THE PAD and STARTS IN m:ss (idle time + Join). There's no LIFT button until it starts. It also shows in the quiet start, because the player walked up themselves.
  - **Checked:** in Play, from the path.
- **B7, name tags on the spawn banner (NameplateClient + tag BigBoard):**
  - **Decision:** an overhead plate whose screen box touches a board tagged BigBoard is hidden until it's clear. The board must be within 80 studs and in line of sight (a raycast), and nearer than the plate.
  - **Tagged:** 22 sign/banner boards that are 12+ studs wide. Containers, murals and painted walls are not tagged.
  - **Don't:** tag wall-sized art: players stand in front of it all the time.
  - **Checked:** in Play at the spawn, the CHRISTMAS STRONGMAN banner was clear.
- **B8, plates on body-weight machines (PlateRack.perPlate):**
  - **Decision:** only Bar machines get the plate strip. Stack machines (body-weight and stack) keep BW with - / +.
  - **Checked:** in Play, the Crunch Bench showed BW with - / + and no strip.
- **Seen, not fixed:** after the tutorial's auto-leave from the bench (with reps fired by MCP), the machine HUD's STOP stayed on screen and the next machine prompt didn't take. This may be a test artifact; check it with real taps.

## 9 Dec: owner's step order after live play (one step at a time, owner says continue)
- Decision: Step 0 = finish the live-play bug wave, publish, gym-games-study replays live. Step 1 = first 5 min (bench cam, no auto-seat, PLAY camera move, number curve, body grows each set). Step 2 = middle game (Benny wall logging, PR moment + set summary, Growth Spurt prize + own avatar in Physique). Step 3 = session length (auto-train, server event 10-15 min, Gift Lift intro/meter/payout + brighter night yard, long goal on display, muscle glow per rep). Step 4 = money + likes (Plate Shop buy, store clean-up, like prompt after PR/GS, invite). Step 5 = ads only after D1 >= 10% and 5-min >= 45%. Step 6 = genes/random layer + big join event.
- Reason: owner, 9 Dec, via gym-games-study chat ("lets do step 0 ... ill say when to continue"). Full research: Research/2026-12-09 Everything left from live play.md + Why their games work and what we lack.md.
- Where: all GYM ARC work; workers hold prepared patches offline until the owner's go.
- Don't: start a step before the owner says continue; publish without the owner's OK.

## 2026-12-09 step 0: flat bench camera + decor vs camera (saved v3424, NOT published)
- **Decision (MachineClient frameCamera, lying lifts that face away from the room):** the angles are now 40 / 55 / 25 degrees off the feet line (open room first). Camera offset is 8.7 out / 5 up, about a 30 degree look-down at chest height; it was 6 / 9, a 56 degree top-down view. The zoom now uses the body-fit zoom (as standing lifts do) instead of the fixed push to 11. The cover-test ray grid is widened to 90% of the half screen width, so a neighbour's bar sleeve at the screen edge counts.
- **Reason:** the live study found the Flat Bench read top-down, so the bar path didn't read.
- **Decision (decor vs camera):**
  - 120 thin, non-solid yard decor parts in StarterGym.Xmas (under 6 studs across, no prompt or click) are now CanQuery off, so the camera stops popping in front of them. The list is in ServerStorage.DecorQuery_Before9Dec.
  - The other gyms' decor was already CanQuery off, so the camera passed through it and a bauble could sit on the lens. A new StarterPlayerScripts.DecorLensFade hides a decor part (Xmas / WallDecor / GymWallDecor / Decor, not solid, under 6 studs) on your screen while it's within 2.2 studs of the lens. It uses an 8-stud grid of parts (spatial queries skip CanQuery-off parts) and checks 10x a second.
  - Looks are unchanged.
- **Checked (Play, 4'0"):** both flat benches use the new view: 30 degree look-down, 7.7 studs out, 13 of 15 body parts visible. In the bar-up and bar-down shots the bar path reads. The incline (front view) is unchanged. The fade: a part 1 stud from the lens is hidden and comes back when the camera leaves; no other parts are faded. Console: 0 errors. Sheet: Research/gym_games_play_2026-12-09/flat_bench_camera_v3424.jpg. Backup: ServerStorage.BenchCam_Before9Dec.
- **Not checked:** 7'0" in Play. The test save can't reach 7'0" (settings.height is capped at your real height; RecordingMode has no player data, so it can't train; execute_luau's require gets its own module copies, so server patches don't reach the game). The angle is a fixed 30 degrees and the distance scales with the body-fit zoom, so 7'0" sees the same view from farther out.
- **Don't:** put the lying-lift camera high above the feet again; turn CanQuery back on for thin decor.

## 2026-12-09 step 0b: tutorial auto-leave + crunch camera under the floor (saved v3427, NOT published)
- **Checked (dup-systems' v3421 report: STOP stayed after the tutorial set, the next prompt didn't take):** NOT reproduced. On a FreshPlayer save, the flat bench tutorial set ends, the auto-leave fires, the server sends Exit, STOP hides, the body is freed, and the next machine picked in "What will you train next?" (Crunch Bench) seats you. Tested twice. MCP mouse clicks don't reach the game's input, so the reps were sent as the Lift action (the same message a tap sends).
- **Decision (TutorialClient autoLeave):** the auto-leave now asks again every second (up to 4 times) while you're still on, as the STOP button does; before, it was one Leave with no retry. **Reason:** one lost message would leave STOP up.
- **Found and fixed on the way (LiftFramingClient), on a fresh save's crunch bench (BW):**
  - The view showed the underside of the ground: the camera was at y -1 with zoom 0. "Lift the body above the plate strip" counted the plate rack even though its panel is hidden on a bodyweight machine, so the focus went down. The lying body is low, so the focus went under the floor and Roblox's camera collapsed onto it.
  - Now a piece counts only if every frame above it is shown, and the downward shift stops 0.5 studs above the floor under the body.
  - Second bug: once the offset reached -20.6 / -10.8 studs, the view sat far to the side. During GO TO the camera was far away for a frame, the offset is sized by that distance, and the script then kept the big offset as "another script's".
  - Now the distance used is capped at 14, the offset at 4 studs, and the offset starts clean whenever OnMachine changes.
- **Checked after:** crunch view shows the lifter (offset 2 studs, zoom 8.9), and the offset is 0 after leaving. Shots: Research/gym_games_play_2026-12-09/crunch_camera_before_v3427.jpg and crunch_camera_after_v3427.jpg. Backups: ServerStorage.BenchCam_Before9Dec (LiftFramingClient, TutorialClient). Console: 0 errors.
- **Don't:** count hidden GUI pieces as screen blockers; size any camera offset from an uncapped camera distance.

## 9 Dec: step 0 hold 2 (dup-systems, v3429)
- **Decision:** Mega Gift Lift gets a kit JOIN GIFT LIFT prompt (MegaLiftService builds a hidden `LiftRig.JoinSpot` 22 studs out from the pad toward its sign, on the path; ProximityPrompt Custom + KitPrompt, 9 studs). E or a tap puts you on the pad at any time (between rounds you wait there). MegaLiftClient turns it off for you while you're on the pad.
- **Reason:** B6 live bug: walking up showed nothing to press. The 4x4 spot in front is clear path stone; no other prompt within 14 studs.
- **Decision:** Plate Shop "72 taps, 1 plate" is a price/EXP wall, not a broken buy path. Tested by hand in Play: 100 LB bought with 13M EXP; the next tier shows a grey "NEED 237M MORE EXP" button. The PumpShopClient strip's plate BUY (used outside Coach Dex's plate tab) now shows "Needs X EXP" when short of EXP instead of a green BUY.
- **Decision:** The "floating slab" was the ceiling duct seen from a camera at ceiling height (it hung 0.6 below the ceiling). All 6 ducts (Shell + BackHall.Structure, placed by code in v8, not owner pieces) now sit flush with the ceiling (AuditNote); the 3 Shell DuctStraps are now bands round them.
- **Checked:** MapAudit BackHall.Structure + Showroom CLEAN; Shell's only duct lines are the straps wrapping the ducts (by design, there before). Console clean.
- **Don't:** test admin EXP above the next Growth Spurt goal: it auto-spurts and resets EXP, so a buy then fails correctly.

## 2026-12-09 (machines, STEP 0 small live details, v3431)
- **Decision:** GO TO hides when you're within 12 studs of the target's standing spot (GuidePath.Near) and comes back when you walk away; the "Get back on the X" line waits 20 s after you leave the machine and shows once (no 10 s repeat); another player's name plate hides while they're on a machine (OnMachine attribute); first-rep card says "Bonus: +100 coins! Every rep gives EXP."; Physique's goal % uses the Growth Spurt strip's Muscles.Shown sum.
- **Reason:** owner live play 9 Dec: GO TO SQUAT RACK at the rack, a nagging back line, tags inside the squat rack, "+100 coins" next to +3.7K pops, 38% vs 37%.
- **Where:** TutorialClient (refreshStep, timed loop, MachineState Exit, first-rep card), Shared/UI/GuidePath (Near), NameplateClient (refresh + watch), StatsClient (goal card). Backups: ServerStorage.Machines7_Before9Dec.
- **Checked:** Play 667x375 FreshPlayer: GO TO hidden beside the Flat Bench, shown 30 studs away, hidden again on return; plate strip shows 5 plates whole; console clean. Back line, lifter tags, rep card and % are code-checked only (Studio input sim registers no reps): look at them in the next live play.
- **Don't:** two players on one bench and height at 4'0" are not bugs (server refuses a taken machine; height changes only at a Growth Spurt).


## 2026-12-09 step 1 hold A (rom-scale): PLAY glide + clank pitch (saved v3437, NOT published)
- **Decision (MenuClient play):** the push-in after PLAY now always plays (it used to need the old flyover running; the menu is a live view of your character now, so it never ran and PLAY cut). Under the menu fade the camera jumps to a wide pose (14 back, 5 up, stopped 1.5 studs before any wall), then eases in over 1.3 s; the HUD fades in at 70%. The wide pose is in a pcall so a half-loaded character can never stop PLAY.
- **Reason:** owner/live study: "now it cuts straight to a busy HUD".
- **Decision (MachineClient + Shared Audio):** your own clank and the rep tick climb +1.5% a rep through each set of 10 (resets every set), in every set, not only the tutorial; Audio takes `opts.spread`, and your own clank / tick use ±1.5% instead of ±5% random pitch so the climb is heard. Other lifters' clanks are unchanged.
- **Checked (Play, PC 1354x801):** PLAY via Enter on the loading screen: camera samples every 0.1 s, distance 15.5 → 11.9, no hit between lens and head, no part within 0.4 of the lens, Custom at 1.4 s. Leg press, 8 real reps: clank 0.975, 0.966, 0.986, 0.999, 1.030, 1.044, 1.053, 1.055; tick 1.003 → 1.103. Console clean.
- **Not checked:** phone (pose math is screen-independent); the pull-back is short in the spawn hall (the wall behind stops it at ~4 studs), it still reads as a push-in.
- **Where / backups:** ServerStorage.MenuClient_Before9DecSwoop, ServerStorage.Step1_Before9Dec (MachineClient, Audio).
- **Don't:** gate the PLAY push-in on MenuFlyover.Running() again; test PLAY with the TestSkipMenu hook (it gives up after 40 s and blocks the real path); press Space on a machine to rep (it is Leave). Reps in Studio: real mouse down/up on the REP button works.

## 2026-12-09 step 1 Numbers (post-hof, saved v3441, NOT published)
- **Decision:** shown numbers in small units (Muscles.Small = EXP / (RepUnitXp x ExpPerXp), a first rep = +1); one pop per rep (main muscle); set end "+N GROUP · +X cm taller". **Reason:** owner: other games' numbers move slowly at start, ours the opposite; kid sim 15-min stay 12% -> 17%. **Where:** Config.Muscles FormatSmall + every display site. **Don't:** change saved EXP or quest goals (they stay big units).
- **Decision:** FADE diminish only from Growth Spurt 6 until Alter 2. **Reason:** fixes the GS6->A1/A1->A2 plateaus without retuning GS goals or saves. **Where:** Config.Gains.Diminish.
- **Decision:** top pill height = GrowthSpurts.LiveHeight (40% of the next spurt's gap by progress). **Reason:** height stayed 4'0" for 9 min. **Don't:** move it past the next spurt's real height.
- **Decision:** multiplier line = plain outlined text under STOP (not by REP: the plate strip covers it). **Reason:** founder: no pills; bottom row is full.
- **Decision:** plate Fix A (buy = main muscle at the tier's first step, OR old total rule; shop shows a / b + %) and Fix B (plates on the alter ladder 346..880, x1.07 a tier; a step pays the old x1.9 once the muscle meets its old gate). **Reason:** 100 LB was useless ~2.5 h after buying, 120 LB+ never opened. **Checked:** Calc/fixb_gate.py: no level pays less, Alter 15 -12.4% (x1.10 failed at -16.2%). **Don't:** drop oldGains/oldLevel (legends' pay).
- **Decision:** tutorial: start 7 studs in front of the Flat Bench; the three picked muscles 3 reps each. **Reason:** funnel steps 03/09/12. **Don't:** delete tutorial steps (saved step numbers).


## 2026-12-09 HOTFIX (rom-scale): set camera leaves the player after a weight-up / PR / critical (saved v3443, NOT published)
- **Live bug (v3433, every machine):** rep 1 fine, then after the weight auto-ups / a PR / a x3 critical the camera swings off and drifts through the brick wall or under the floor, for the rest of the set.
- **Cause (measured in Play):** LiftFramingClient's share of Humanoid.CameraOffset (the side/up shift that keeps you clear of the machine HUD) leaked. When the offset in a frame didn't match its last write by 1e-4, it treated the WHOLE value, its own share included, as "another script's" and added its share on top. Near-identical re-writes come in bursts around those moments, so the offset grew by exactly its share each time: 3.6 → 11 → 20 → 38 studs. The focus ended up behind the wall / under the floor, and Roblox's camera can't pull in past a focus inside geometry. The angle (frameCamera) is chosen once at sit and was not the cause.
- **Decision:** (1) a value within 0.25 studs of its own last write is still its own (no re-count); (2) while lifting, an "others" part that no script keeps writing is dropped after 0.25 s (the lane walk and muscle-up write theirs every frame, shakes end at zero); (3) every frame the focus is checked: if the line from the body to the focus hits anything solid, or the focus would go within 2 studs of the floor, the other part is dropped and its own share is shortened until clear.
- **Checked (Play, 6'0", no mouse look, REP taps):** Squat Rack (7 reps + weight change + a forced doubled write), Deadlift 10, Incline Bench 10 (from the sit), Leg Press 10, Overhead Press 10 (+ a simulated burst of 15 near-identical writes + MaxWeight). Max offset 3.1-3.9 studs everywhere (the 4-stud cap), the camera ≥4.9 studs above the floor, the head never hidden by a solid part. Before the fix the same squat test put the camera at y -1 (under the floor).
- **Not checked:** 4'0" / 7'0" (the test save can't change height); the yard candy cane / tree camera is a different code path (free-walk camera), so it's left for after the publish.
- **Where / backup:** StarterPlayerScripts.LiftFramingClient; ServerStorage.Hotfix_Before9Dec.LiftFramingClient.
- **Don't:** compare a script's own last CameraOffset write with an exact 1e-4 match and then treat the whole value as another script's.

## 9 Dec: B7b name tag over the spawn banner (dup-systems, v3445)
- **Decision:** NameplateClient alone decides whether a plate shows. OwnTagClient (moments/cards/tag overlap) and OverheadTitleClient (close to camera) now only set the flags `OwnHidden` / `CloseHidden` on the plate, and NameplateClient reads them. Any other script that switches a plate on (e.g. the SocialClient arm-wrestle restore) gets the rules re-applied at once.
- **Decision:** The board-cover test is a plain on-screen box overlap over the plate's full width, with no depth test. A board counts if its centre or any of 6 face points is in sight; a hit on a see-through part or on the board's own parent counts as in sight. The parent is NOT the top model, because ProGym's whole model made walls count.
- **Reason:** in the v3433 replay "TINY" sat on CHRISTMAS. OwnTagClient switched the own plate back on after a moment, past "covered"; the depth test failed at angles; and one ray to the centre missed boards behind a garland.
- **Checked:** Play: 13 spots round the banner with the camera behind the player, banner overlapping: plate hidden 13/13. 5 clear views: plate back 5/5. Console clean. Shot: banner clear at spawn.

## 2026-12-09 (machines, live v3433 hotfix: Physique 62% vs NEXT: ALTER 1 61%, v3447)
- **Decision:** one % for the Growth Spurt / Alter goal everywhere: GrowthSpurts.Share(goal) (Shown levels; a full group counts up to 1.2x for spurts, like Progress.ready), goal = the next spurt, or the next alter at 6'0". Every goal % is math.floor, never rounded up. Physique rows = each group's Shown share of that goal (floored); the big number and NEXT card = Share.
- **Reason:** at 6'0" the rows and big number measured the end-game LOOK (LookG) with +0.5 rounding while the NEXT card measured the next alter's goal with floor; the HUD strip / Road capped groups at the goal while the game's ready check counts overflow; GrowthBar + Tour rounded half up.
- **Where:** StatsClient (rows, big number, NEXT card), ProgressClient.spurtProgress, RoadClient.percentTo, GrowthBarClient caption, TourClient lines, TutorialClient rep card group %. Backups: ServerStorage.Pct_Before10Dec.
- **Checked:** Play, TestSpurts 6: even save -> big 28 = NEXT: ALTER 1 28% = rows 28 = GrowthBar 28% = HUD card; mixed save (Core 42, Legs 22, rest 0) -> big 10 = NEXT 10% = GrowthBar 10% = HUD 10%. Console clean.
- **Don't:** add +0.5 to any goal %. Use GrowthSpurts.Share for any new goal % (not your own have/need loop).

## 2026-12-09 pre-publish check of step 1 (post-hof, saved v3450, NOT published)
- **Found (blocker):** on a fresh save REP did nothing. The intro ("THIS IS YOU", FutureYouIntro / IntroCutscene) hides every enabled ScreenGui and re-enables them after; it caught MenuBackground mid-fade and turned it back on, and its full-screen Active "Back" frame (DisplayOrder 19) ate every tap.
- **Decision:** MenuClient: after PLAY, Back.Active = false and the menu's two screens are kept off (Enabled-changed guard while MenuOpen is false); IntroCutscene also skips MenuBackground/MenuScreen. **Checked:** fresh save in Play: start at the Flat Bench, TRAIN prompt at once, reps count (2/8, small EXP). **Don't:** add new hide-all/restore-all code that can re-enable the menu.
- **Checked:** no plate machine pays less a rep at L346..20000 (1,476 machine/level pairs, 0 worse, 738 better); old save Alter 3 + 3 plates keeps them, diminish = live past Alter 2, plate 4 buyable by the new rule. **Not seen:** the plate shop at 844x390 / 667x375 (popups queued in front of it).

## 2026-12-09: join GUI flash + SKIP cover (v3453)
- **Decision:** the loading cover leaves only when the game's UI is ready. That means MenuReady, the HUD icons preloaded, MainHud/RightColumn/HudBottom built, and no new screen for 0.5 s (max 6 s, step line "GETTING THE GYM READY..."). After a SKIP the picture stays, the HUD is switched on under it (player attribute HudUnderCover, read by GuiGuard), then ONE fade. Roblox's player list and toolbar are off from the loading screen's first frame; chat and emotes are off under the cover and come back as it fades. The kit SKIP/PLAY ImageButtons fade with the cover.
- **Reason:** owner live: "at the start, all the GUI's load for like a second", worst after SKIP. The capture showed the cover fading before the HUD scripts had built anything: bare world, then the HUD popping in area by area with blank icons (icons ~4 s late), plus a leftover blue SKIP face. CoreGui draws over every PlayerGui screen and was switched off only after the big UI modules had loaded.
- **Where:** ReplicatedFirst.LoadingScreen (fadeOut/uiReady, revealWorld, the CoreGui block after RemoveDefaultLoadingScreen) and ReplicatedFirst.GuiGuard (joinFinished). Backups: ServerStorage.LoadingScreen_Before9DecFlash, GuiGuard_Before9DecFlash. Patch: Patches/2026-12-09 Join GUI flash + SKIP cover (applied v3453).luau.
- **Checked:** probe log + video before/after: SKIP at 0.5 s PC, 3 s phone 844x390, normal PLAY. 0 errors. post-hof's MenuBackground guard kept. Strip: Research/join_flash_2026-12-09/before_after_strip.jpg.
- **Don't:** fade the cover on MenuPlayed alone, or reveal the live map behind a pressed PLAY. Don't let any client script turn the Roblox player list/backpack back on.

## 2026-12-09: Gift Lift findable (great-xmas-event, v3455, NOT published)
- **Decision:** MegaLiftClient: a gold light beam (2 Beams + PointLight, client-made `LiftBeam`) on the pad, dim between rounds, full from 3:00 before the start through the lift; the gold GuidePath + "MEGA GIFT LIFT" marker to the JoinSpot during join/lift (owner "MegaLift", never takes the path from the tutorial or a guide, not from >320 studs, not while any tutorial step is left); the objective card shows "Starts in m:ss" from 3:00 before; tapping the card (NextGoalClient) sets MegaLiftGuide = path for 2 min.
- **Reason:** live replay: a tester looked ~3 min and never found the pad.
- **Where:** StarterPlayerScripts.MegaLiftClient (after APPROACH, and the MegaLiftCard block in Heartbeat), NextGoalClient card.Activated lift branch. Copy: `GYM ARC/Art/WinterLegend/giftlift_find/`.
- **Checked:** Play (FastEvents): beam visible over the rig from the yard entrance; path + marker from spawn (80 chevrons); JoinPrompt enabled, 5.9 studs, its KitPrompt billboard on and on screen per WorldToViewportPoint ("MEGA GIFT LIFT / JOIN GIFT LIFT"). Studio's screen_capture doesn't draw ANY BillboardGui (a magenta test billboard didn't show either), so the prompt is confirmed by state, not by picture: check it by eye in the live game.
- **Don't:** don't raise the beam's dim level above 0.78/0.48 transparency (it is a Beam, not mesh VFX; owner prefers Blender mesh VFX: a mesh light pillar is a later upgrade). Don't set the test save's tutorial step: rongstrix/rongshop is a persistent real save.

## 2026-12-09: step 0 batch 2 (ui-polish, v3457)
- **Decision:** 6) Coach Lou keeps at least 4 studs + body widths from your centre and is pushed out of your body circle each step while following. 7) Roblox's Favorite prompt: the 10-min timer only arms it; it asks 12 s after the next NEW PR or Growth Spurt (Spurt 2 as before), only when calm (off machine, no window/guide, no teleport or window in the last 8 s), else waits for the next win. 8) Store COACH DEX link teleports AND opens his shop (PLATES); the first E at his counter opens the shop too once his lesson is done; tour tip box picks the spot covering none of the window's buttons (5 heights x 3 x; least covered if none clear); the tour's SKIP sits inside the tip box. 9) Physique subtitle says "% = READY FOR YOUR NEXT ALTER" once Growth Spurts are maxed.
- **Reason:** founder live replay v3433 (shots 14-16): Lou inside the player, Favorite right after a teleport, button didn't open the screen, tip covered UNEQUIP/EVOLVE and the Dex row, SKIP on EVOLUTIONS; subtitle wrong at 6'0".
- **Where:** StarterPlayerScripts TrainerFollowClient (targetOf follow spot + step push-out), FavoriteClient (rewritten), TourClient (box placement loop + setOrder), PumpShopClient (hint removed), StatsClient (refreshScreen Meaning); Shared.UI.SkipPill (TourSkip in the box); ServerScriptService.Server PumpShopService.teleportCoach, QuestService.talk. Backups: ServerStorage.UIPolishB2_Before9Dec.
- **Checked:** Play, FreshPlayer + 6 spurts, PC 1343x791: Lou min 4.8 studs centre-to-centre while backing into him; Physique says NEXT ALTER; COACH DEX opens his shop with the Gear tour tip off the GEAR tab and SKIP inside; Trainers tour tip on the preview, UNEQUIP/EVOLVE/EVOLUTIONS clear; no errors. Shots: Art/UIPolish/batch2_9dec. NOT checked: phone sizes, the Favorite prompt firing live (needs 10 min of play), the first-E shop open.
- **Don't:** don't put the tour SKIP back at the top-right (it sits over window headers); on Coach Dex's full-screen shop no spot is fully clear, so the tip takes the least-covered spot (edge of 2 locked plate tiles): don't force it to the bottom centre.

## 9 Dec ~11:32-12:20 UTC (worker: winter-gyms, sound job, saved v3460)
- **Decision:**
  - Music sits ~7 dB under the game sounds: Music group 0.22 → 0.10. The title/menu track keeps 0.22 while it plays, because there are no game sounds to sit under there.
  - Warm EQ "Warm" on the Music group: High -6, Low +1. The Muffle EQ stays separate.
  - Gapless music:
    - the next track of the list preloads while one plays;
    - a dead-air guard: PlaybackLoudness under 6 for 2.5 s → Audio.Skip(1). Config.Sounds.MusicQuiet / MusicDeadSeconds override it.
  - Settings Music row = a volume slider (Kit.Slider, 0-100%, "Off" at 0, saved as music 0..1). The handle is a small gold kit button (Kit.Slider KitKnob option, Interactable false so a drag can start on it).
  - LoadingScreen creates and plays MenuMusic at the very top of the script, the first download.
- **Reason:**
  - gym-games-study (MASTER step 0 sound table): we were as loud as the loudest and the most trebly, had ~10 s near-silent dips, a ~45 s silent title, and no volume control.
  - Scanned all 10 radio tracks + the menu track at 4x speed in Play: none has a silent stretch inside, only the last second.
  - So the dips are the next track downloading after Ended (live only; Studio has it cached), and the title silence is the menu track queued behind the logo/art/icon downloads.
- **Where:**
  - ReplicatedStorage.Shared.Audio (GROUP_VOLUME, MENU_MUSIC_VOLUME/menuOn, getGroup Warm EQ, preloadTrack, StartMusic guard, Adopt/StopMenuMusic);
  - Shared.UI.Kit (Slider KitKnob);
  - StarterPlayerScripts.SettingsClient (music row);
  - ReplicatedFirst.LoadingScreen (top block).
  - Backups: ServerStorage.Sound_Before9Dec.
- **Checked (Studio Play):**
  - menu track playing at t 1.4 s;
  - group 0.22 on the title → 0.10 in the gym;
  - NIGHT DRIFT playing, no false skips;
  - a slider drag from the handle to 50% → group 0.05, back to 100%.
  - Shots: Screenshots/2026-12-09 sound job/ (PC + phone 844x390).
  - Not checked on a live server (download timing).
- **Don't:**
  - require Shared.Audio from an execute_luau test: it makes a second copy that resets every group volume on load.
  - make the slider handle a round Frame with UIStroke (thin-ring rule).
  - raise the Music group back over ~0.12.


## 2026-12-09 batch 2 last (rom-scale): yard camera + step-0 final sweep (saved v3463, NOT published)
- **Decision (yard camera):** DecorLensFade also covers the Yard and Pines folders. A part under a Tree / Cane / Pine model (big ones too, not flat sheets under 1 stud, not the Gift Lift rig, arches or snow) fades on YOUR screen while the lens is inside it or within 1 stud of its box. Any tree / cane (solid ones too) that the camera-to-head ray hits goes see-through (0.7) as a whole model until it's out of the way.
- **Reason:** founder: the yard free-walk camera went inside the candy cane / trees. The pines are CanCollide off and the gyms' Xmas trees CanQuery off, so Roblox's camera can't stop at them; the giant cane is solid but thin, and it stood between the camera and you.
- **Checked (Play, PC):** camera behind the giant cane: the whole cane goes see-through, the player is visible (before: the red/white stripes covered the body); a yard pine between the camera and you: ghosted. Cost: ~300 parts at 10x/s, 10 raycasts = 0.16 ms.
- **Final sweep checks:** Crunch / Pull-Up / Flat Bench cameras good, no plate strip on Crunch / Pull-Up (the - / + card), plate strip on Flat Bench. Fresh save tutorial: 10 bench reps -> auto-leave -> STOP hides -> pick ABS -> seated on the Crunch. The funnel label bug reproduced: step 07 "got on the Squat Rack" is a fixed name in ServerScriptService.Server.Analytics for any pick (left for post-hof: renaming splits the funnel history). Plate Shop: GoForge -> shop open in 0.13 s; nothing in its path waits for the moment gate, and while it's open WindowOpen holds the popups back; DisplayOrder 25 is under Tour 29 / Celebration 30 / TrainerRoll 52. 844x390 + 667x375: shop fits, no clipping; the GEAR tour tip covers 3 locked cards + the requirements. 844x390: Coach Lou 6.2 studs while walking; Store COACH DEX link opens his shop; Gift Lift walk-up panel + timer show; JOIN GIFT LIFT prompt is up and on screen at 8 studs by data (screen_capture does not draw PlayerGui BillboardGuis: a magenta test billboard didn't show either); LiftBeam Wide/Core on. 0 game errors in the console.
- **Not checked:** Trainers tour SKIP vs EVOLUTIONS (the tour only runs once per new player); taps at phone size (MCP clicks don't reach the game while the device simulator is on; StudioDeviceSimulatorService:SetDeviceAsync("default") returns to PC).
- **Where / backup:** StarterPlayerScripts.DecorLensFade; ServerStorage.Hotfix_Before9Dec.DecorLensFade.
- **Don't:** fade the Gift Lift rig or flat snow sheets; leave the device simulator on a phone when releasing the lock.

## 2026-12-09: loading screen's first second (v3465)
- **Decision:** the loading screen starts on one solid colour, the picture's own snowy blue #3075A8. The logo and the picture preload side by side at the very start. The logo slams in (0.25 s fade) only once it is loaded, and the first picture fades in over 0.25 s once all its tiles are in. The snow appears with the picture, and the typed GYM ARC wordmark is never shown.
- **Reason:** founder/owner STEP 0: things popping in at the start. The night gradient + snow read as a starfield with a typed logo, and at ~1 s the picture and the 3D logo popped over them.
- **Where:** ReplicatedFirst.LoadingScreen (preload block, Back, snow, wordmark, logo slam, showArt first fade). Backup: ServerStorage.LoadingScreen_Before9DecStart.
- **Checked:** two Studio captures. Cold: solid blue → logo → picture fades in, no typed text after the fix. Warm: the picture + logo from frame 1. 0 errors. Shots: Research/join_flash_2026-12-09/start_frame_v3465_cold.jpg / _warm.jpg.
- **Don't:** bring back the typed wordmark or a dark gradient under the picture. If the loading picture changes, re-sample its main colour for Back.

## 2026-12-09: step 1 hold B, lift feel (rom-scale, saved v3474, NOT published)
- **Decision:** reps take 0.75 s (was 1.15) with pay per minute unchanged: Gains.RepSeconds 0.75, TempoScale and StaminaTempo scale XP and stamina per rep (fractional stamina carried), AUTO REP gap 0.52 (was 0.8), MaxRepsPerSecond 2.1, quests ThreeTitles 170 / Grind 280 / DailyGrind 140, Muscles.RepUnitXp follows so a first rep still shows "1". Cameras: standing lifts try 18 angles sorted by closeness to 30° off the face; a back view or a bar pointing at the lens costs 25; Incline, LegCurl, HipThrust and push-ups count as lying. Full ROM: pull-up rises 0.85 of the arm (chin to the bar), leg press knee 140° (feet travel 25% of height), leg press lens out 7 / up 5.5. Muscle flash: pooled warm-white Highlight on the pumped parts at lockout (0.15 s, no number). Grind: first rep of a heavy-tier or non-green weight gets +1.5 s press with BRACE → GRIND IT UP! → LOCKED OUT!.
- **Reason:** founder STEP 1 hold B (MASTER list "Animations + cameras"): top games do 0.6-0.8 s reps, full ROM, a clear per-rep body signal and a heavy grind.
- **Where:** StarterPlayerScripts.MachineClient (FEEL, frameCamera, POSE_ANIMS.PullUp/LegPress), ServerScriptService.Server.MachineService, Config.Gains / Quests / Muscles. Backups: ServerStorage.Step1B_Before9Dec.
- **Checked (Play, PC):** camera sweep starter gym at 4'0" (10 machines, all bars ≥61° across, 12-15/15 parts seen; Incline shins behind the seat only) and Pro/PL gyms at 6'0"; pull-up chin 0.03 over the bar at 4'0"; leg press feet 25%; deadlift bar 29%; squat ~parallel; flash on 8 parts; grind words shown; server accepted 0.75 s reps. Pay per minute checked by math only (PlayerData not readable from execute_luau).
- **Not checked:** 7'0" cameras; phone size; live server.
- **Follow-ups:** Coach Lou stands close and can block machine views; menu can stick if Return is pressed during load; HangingLegRaise lens sits at the wall (popper handles it).
- **Don't:** change Gains.RepSeconds without RepUnitXp and the quest counts; lower the pull-up rise below 0.85 (4'0" chin stays under the bar).

## 2026-12-09: HOTFIX set camera leaves the player (Follow mode) + yard black block (rom-scale, saved v3479, NOT published)
- **Decision:** StarterPlayer.DevComputerCameraMovementMode = Classic and DevTouchCameraMovementMode = Classic (were UserChoice). DecorLensFade switches a faded part's SurfaceGuis off with it and back on with it.
- **Reason:** live v3465 replay: on the bench / curl / incline the set camera swung away at rep 4-6 and kept moving until STOP. In Studio, CRITICAL forced + PUMPED + 30 reps on 4 benches held the camera still (yaw/distance unchanged every 0.4 s), because Studio uses Classic. Roblox's FOLLOW camera mode (the default on touch screens, a player choice on PC) turns the camera each frame to aim at the character itself; on a machine LiftFramingClient shifts the focus sideways (CameraOffset), so Follow kept turning toward a point the camera never looks at. Reproduced in Studio with Follow: the framed view (yaw -156) swung to -173/-176 behind the bench at the wall/window. With Classic the framed angle holds on all 4 benches. A LocalScript can't set Player.DevComputerCameraMode (RobloxScript capability), so it is the game setting. Every script that writes the camera on CRITICAL / PUMPED already returns to base: fovPunch tweens back to baseFov, LiftFX cameraKick is a position-only nudge (the camera module drops it next frame), LiftFramingClient takes its own offset back.
- **Yard (#13):** the pines fade (lens inside: hidden; tree between camera and you: see-through), checked in Play. The black block = the Titan sign's dark-navy SurfaceGui panel: its TextPlate faded at the lens but the SurfaceGui kept drawing in mid-air (dark at night). Now off with the part (Play: lens at the plate -> LTM 1, gui off; lens away -> LTM 0, gui on).
- **Where:** StarterPlayer properties; StarterPlayerScripts.DecorLensFade (backup ServerStorage.Hotfix_Before9DecCam.DecorLensFade). v3479 also carries step 1 hold B (v3474, tested).
- **Not checked:** a real phone; the live game.
- **Follow-ups:** four shakes rotate the Custom camera each frame and never undo it, so the turn stays (MachineClient TooHeavyShake, MaxOutClient record lift, TitanMode activation, FrostFX.Shake on the Gift Lift): a few degrees each time, not the reported bug. Make them undo before the camera module next frame.
- **Don't:** set the camera movement modes back to UserChoice while lift framing uses CameraOffset; put a SurfaceGui on decor that fades without this.


## 9 Dec: B7c other players' tags over the spawn banner (dup-systems, v3480)
- **Decision:** the NameplateClient banner check now covers other players' tags too. Three gaps closed:
  - the sight rays ignore non-solid parts (RespectCanCollide) and any model with a Humanoid (NPC, a legend's follower), so they no longer make the banner look "out of sight";
  - building a plate destroys every older Nameplate in the character and the previous plate for that player (one plate per player, always the one the check sees);
  - the plate is rebuilt when the muscle body swaps the Head part (character.ChildAdded "Head"), like TopRankClient.
- **Reason:** live v3465: a nearby player's full tag (★5 LEGEND / WORLD BREAKER) was drawn opaque over STRONGMAN. B7b only proved the check on my own plate.
- **Where:** StarterPlayerScripts.NameplateClient (build, watch, rect/seen).
- **Checked (Play, v3480):**
  - head swap: 1 plate, on the new head;
  - tag over the banner: hidden;
  - a 40x30 wall with a Humanoid between the camera and the banner: still hidden;
  - the same wall without the Humanoid: shown (real walls still count);
  - facing away: shown.
- **Not checked:** two real players (solo Play only; the same loop runs every player's plate); phone.
- **Don't:** filter sight by Players only again; build a Nameplate without clearing the old ones.

## 2026-12-09 (machines, live v3465: Physique showed 89% big, NEXT: ALTER 1 95%, "Needs 100%: Core 74%", v3481)
- **Decision:** one number on the Physique screen: the big number and the NEXT card are both floor(GrowthSpurts.Share(goal)); the requirement line names the weakest groups with no % ("Train next: Core, Back +N more"). The six bars keep their own per-group % (that's each group, not the goal).
- **Reason:** the v3465 shot's numbers are the pre-v3447 code (89 = the rounded mean of CumXp rows; 95 = the Shown share): the replayed server ran code from before the v3447 one-source fix, or v3447 did not reach the publish. The needs line added a 3rd %.
- **Where:** StatsClient NEXT card (goalMissing). Backup ServerStorage.Pct_Before10Dec.StatsClient_v3465.
- **Checked:** Play TestSpurts 6: big 4 = NEXT: ALTER 1 4%, line "Train next: Chest, Arms +4 more", subtitle "% = READY FOR YOUR NEXT ALTER". Console clean.
- **Don't:** put a % on the needs line again; after the next publish, re-check big = NEXT on a NEW live server (old servers keep old code).

## 2026-12-09 (ui-polish hotfix wave after live v3465: tour boxes, Lou level boost, Dex portrait, 3 leftovers; v3484)
- **Decision:** (1) TourClient: one `placeBox` places Dex's box for EVERY step (with or without a button): asked spot, then top / middle / bottom × centre / sides / quarters, at 100%, 85%, 72% (CoachDialog `SetFit`, pops scale with it); first spot clear of all the window's buttons wins (the step's button + arrow room ×5), else the least-covered full-size spot. SKIP stays inside the box (batch 2). (2) TrainersPanel boost lines show one decimal (LV6 Lou = +12.3% EXP / +8.2% stamina). (3) CoachDialog: the Dex photo is a sibling ON TOP of the portrait ViewportFrame, not inside it; the 3D copy inside is the fallback (retried every 2 s until Dex is ready); the frame is dark #2A3140, never flat blue. (4) GuideClient: top box slides left to 16 units before the right column's measured left edge. (5) MenuClient: PLAY's word starts 120 px wide (no plate-only first frame).
- **Reason:** live v3465 showed SKIP on EVOLUTIONS and the tip on UNEQUIP (the placement only ran when the step had a button); a level adds only `Trainers.MaxLevelBonus` (10% of the boost at LV20), so whole-% rounding hid it; Roblox no longer draws a 2D ImageLabel inside a ViewportFrame (the photo asset loads fine elsewhere: IsLoaded true in a plain ImageLabel, false inside the viewport) = the blue square; RightColumn.Width (164) is ~33 units narrower than the column's real cards. Dex photo re-uploaded as 81196176676058 (spare, not wired; the old 132759597126957 works).
- **Where:** StarterPlayerScripts TourClient / GuideClient / MenuClient, Shared.UI.CoachDialog / TrainersPanel. Backups ServerStorage.UIPolishHotfix_Before9Dec. Shots `GYM ARC/Art/UIPolish/hotfix_v3465_9dec/`.
- **Checked:** fresh save (FreshPlayer) + admin late save, PC 1354x801: tutorial box shows the photo; Coach Dex PLATES tip under the cards (clear of cards, requirements, BUY), GEAR tip bottom-left clear; Trainers tip off EVOLUTIONS/UNEQUIP with SKIP inside; LV formula 1/2/6/20 = 12 / 12.1 / 12.3 / 13.2%; guide box right edge measured 26 px clear of the column. Console clean. NOT checked: phone sizes (844x390 / 667x375), the Beat BENNY line live (computed, not seen), Lou LV6 in the panel (server data not reachable from the tool; formula checked).
- **Don't:** put any 2D image inside a ViewportFrame; size things off RightColumn.Width when the real edge can be measured; make a tour step place its box only when it has a button.

## 9 Dec ~13:55-14:40 UTC (worker: winter-gyms, sound job 2 after live v3465, saved v3487)
- **Decision:**
  - **Music right after PLAY:**
    - Audio.StopMenuMusic keeps the title track playing until the first gym track is loaded and playing (at most 20 s). Then the two crossfade (1.2 s) and the Music group drops from 0.22 to 0.10.
    - The first tracks a new player can start on (Radio[1], the Starter list's first, Music[1]) download while the title screen is up.
    - The first track after PLAY starts at its drop: INTRO_SKIP in StartMusic, NIGHT DRIFT 85735197482652 → 12.5 s.
  - **Volume in the music player:** opening the top-bar pill shows a kit card right under it: VOLUME, the kit slider with the gold kit handle, the percent.
    - ScreenGui MusicVolume: DisplayOrder 58 (over Coach Dex's box), not IgnoreGuiInset, card BackgroundTransparency 0.05.
    - It uses the same saved "music" setting as Settings and PAUSE.
    - On a phone the pill stays hidden; the Settings slider is the phone's control.
- **Reason:** founder, live v3465:
  - "(6) the music player shows only prev/pause/next/genre, no volume slider";
  - "(9) after PLAY ~17 s of total silence, then ~30 s near-silent".
  - Measured in Play: the first gym track took ~2 s to load even in Studio (cached), so it takes longer live. NIGHT DRIFT's first 12.5 s sit ~8 dB under the rest (PlaybackLoudness ~45 vs ~130).
- **Where:**
  - ReplicatedStorage.Shared.Audio (StopMenuMusic, StartMusic INTRO_SKIP, end-of-module preload);
  - StarterPlayerScripts.MusicPlayerClient (volume card block before the TrackChanged hookup).
  - Backups: ServerStorage.Sound_Before9Dec (Audio_v3465, MusicPlayerClient_v3465).
- **Checked (Studio Play):**
  - PLAY → title track holds → gym track plays 0.6 s later at 12.5 s, crossfaded; group 0.22 → 0.10.
  - In the card, a click on the bar went to 50% and a drag from the handle back to 100%.
  - Shot: Screenshots/2026-12-09 sound job/music player volume card pc.jpg.
  - Not checked on a live server.
- **Don't:**
  - make the volume card IgnoreGuiInset (the Studio mouse tool and the pill's AbsolutePosition use the inset space);
  - put it under DisplayOrder 56 (Coach Dex's box covers it);
  - fade the title track before the gym track plays.

## 2026-12-09: Gift Lift hotfix after live v3465 (great-xmas-event, v3490, NOT published)
- **Decision:**
  - While you're on the pad in a round (player attribute MegaLifting), the GO TO buttons (Tutorial, Guide, CoralTrainers) and the item bar hide. A Visible hook keeps them hidden with no flicker, and each goes back to what its owner last asked for.
  - Any screen tap or click that isn't on a button counts as a LIFT. The line under the button reads "N LIFTS · TAP ANYWHERE!".
  - The server sends a result to everyone on the pad, 0 lifts included ("TIME'S UP!").
  - A failed round plays CrowdOoh.
  - The event panel claims the top of the screen at priority 3 only during the lift, and at 1 otherwise. Before, it kept 3 while you stood at the rig, so the result toast never showed.
  - During the result, the panel moves down to y=150, under the toast.
  - The automatic path is blocked only by the core tutorial (UIBus.InTutorial), so chapter-1 players get it.
- **Reason:** live replay v3465 (`Research/gym_games_play_2026-12-09/replay_v3465/14-16`): LIFT! sat under GO TO BENNY and the hotbar, taps counted 0/90, and the round ended with nothing.
- **Where:** MegaLiftClient, HotbarClient (gui.Enabled), MegaLiftService.pay. Notes: `Art/WinterLegend/giftlift_find/hotfix_v3465.md`.
- **Checked:** Play with FastEvents, 3 rounds:
  - LIFT! is clear and taps count (3/90).
  - "LIFT 5+ TIMES" and "TIME'S UP!" toasts show with the panel under them, plus the CrowdOoh sound.
  - GO TO and the item bar come back in idle.
  - The beam shows from the yard; the path shows for a chapter-1 save (81 path pieces); the card reads "Lifting now!".
- **Not checked:** a real 2-player server (the Studio tools only run a single-player Play). The success burst and the paid toast weren't run because the test save is real (5+ lifts pay canes). The live JOIN prompt is only checked from its settings: screen captures don't draw floating labels.
- **Don't:** don't let the event panel hold the top of the screen at priority 2+ outside the lift: it blocks every toast.
- **Open (for ui-polish):** for a chapter-1 player, Dex's "Beat BENNY" box drew over the event panel until tapped, and toasts wait while that box is up.

## 2026-12-09: HOTFIX camera shakes return to base (rom-scale, saved v3491, NOT published)
- **Decision:** new ReplicatedStorage.Shared.VFX.CameraShake.Run(name, seconds, offset, stop): adds the shake turn after the camera scripts (Camera+1) and takes it back out before them next frame (Camera-1). TooHeavyShake (MachineClient), MaxOutClient record-lift shake, TitanMode activation shake and FrostFX.Shake (Gift Lift) now use it.
- **Reason:** each did camera.CFrame *= Angles every frame and never undid it; Roblox's Custom camera keeps the direction it finds, so every shake left the view a few degrees turned and repeats walked it off.
- **Where:** those 4 scripts + the new module (backups ServerStorage.Hotfix_Before9DecCam).
- **Checked:** Play, Custom camera: during max 0.50 / 1.11 / 0.13 / 0.86 deg, after 0.000 deg on all 4 (real FrostFX.Shake call; the other 3 via the same offset functions); the old way left 0.62 deg. No console errors.
- **Not checked:** each shake fired from its real in-game moment; a phone.
- **Don't:** write camera.CFrame *= rotation from RenderStepped again; use CameraShake.Run.


## 9 Dec: on-machine HUD = Mock C; bars = load cap + bend (founder picks, owner deferred: "idk what is the best?")
- Decision: on-machine HUD = Mock C (`Art/UIPolish/plate_column_mock_9dec/20_mock_C_sheet.jpg`): B's 8 removals + one slim plate list on the right, no panels; on phones REP far bottom-right, list inside it, bottom safe margin.
- Reason: owner "powerlifter gui is clean"; C is closest to that and keeps the lifter clear.
- Decision: upgradeable bars = proposal v2 (`2026-12-09 Upgradeable bars - study + proposal.md`): Steel free → Iron 15K → Titanium 30K → Ember 45K → Frost Prism 60K, each a load cap, visible bend from 60% of cap, barbell lifts only, BARS tab in the Plate Shop. Built in step 3 after the price check.
- Open (owner-gated, product): Iron Bar in the 49 R$ Starter Pack.
- Don't: make bars a multiplier; bend that breaks the bar; bar limits on stack/dumbbell machines.

## 2026-12-09: HOTFIX camera pivot stays on the lifter (rom-scale, saved v3494, NOT published)
- **Decision:** LiftFramingClient no longer moves the camera's focus (Humanoid.CameraOffset). The focus stays on the lifter; the "lifter left of the HUD panel / above the plate strip" framing is a small lens turn (yaw/pitch by the angle for the same screen share), added after the camera scripts (Camera+2) and taken off before them next frame (Camera-2). It's only undone if the camera still holds the frame it wrote, so a cutscene or frameCamera write wins.
- **Reason:** owner on v3491, Flat Bench: "when i turn my camera around, my camera pivot changes". The CameraOffset was along the camera's right, so the orbit centre sat ~2.6 studs beside the body and moved as you turned.
- **Where:** StarterPlayerScripts.LiftFramingClient (backup ServerStorage.Hotfix_Before9DecCam.LiftFramingClient).
- **Checked (Play, PC, Flat Bench):** start = 3/4 from the feet end (29 deg off the feet line, lifter at x 0.38), not behind the head. Orbit 8 x 45 deg: focus moved 0.00 studs, CameraOffset 0, back to the same yaw after 360; lifter stays in view left of the panel at every angle (chest x 0.34-0.46, the lying chest sits off the pivot). Off the machine and re-seated: yaw unchanged over 2-3 s. No console errors.
- **Not checked:** a phone / touch drag (same camera-direction path as the mouse, not tested on a device); MCP mouse drags barely turn the Studio camera, so the orbit was driven by script.
- **Don't:** frame the lift by moving CameraOffset sideways again.


## 2026-12-09 Store COINS tab: every pack shown, honest BEST VALUE (store-pass-hero r7, v3499, not published)
- **Decision:**
  - StoreClient builds a card for every coin pack, DNA token, Starter and Premium Pack. A paid random card is hidden only while `Monetization.Restricted()`, and the Store follows the `PaidRandomRestricted` answer when it arrives: it refreshes, and a tab with nothing left hides.
  - The server asks PolicyService up to 3 times (2 s and 4 s apart) before treating a player as restricted.
  - CoinsHuge is now in `Monetization.PaidRandom`.
  - COINS / BOOSTS: the picked card lights, and the left panel shows details instead of the same picture again: the real amount in big gold numbers with the kit coin, a caption, the name, and "N coins per Robux".
  - The short last row beside or under the FEATURE card is centred (every tab but PASSES).
  - BEST VALUE goes on the pack with the most coins per Robux for THIS player (PackCoins), worked out each refresh.
- **Reason:**
  - Owner on live v3491: "i only see huge coins and this in the boosts". The list was built once after an 8 s policy wait, so a late or failed answer dropped Small, Medium, Large, DNA, Starter and Premium for the whole session. Huge was the only pack missing from PaidRandom, so it stayed, and it was shown twice.
  - Huge pays a fixed 80,000 coins, while Small, Medium and Large grow with the coin rate (`PackMinutes`). At Growth Spurt 6 (rate 1,870), Large = 337,000 coins for 249 R$ (1,353 per R$) against Huge = 80,000 for 699 (114 per R$). Huge carried "BEST VALUE" and the text "The most coins per Robux": both untrue.
- **Where:**
  - StoreClient: `consider()` and the r7 block at the end of the script.
  - Monetization.PaidRandom.
  - MonetizationService `checkPolicy`.
- **Checked (Play):**
  - PC 1354x801 and 844x390, all 5 tabs.
  - Restricted: the COINS tab is hidden, BOOSTS = deal + Server Boost.
  - Flipping the attribute true/false hides and brings back COINS live.
  - Starter Pack's 5 lines fit.
  - Shots: Screenshots/2026-12-09 store real renders/r7_coins/.
- **Not checked:**
  - 667x375.
  - A real late PolicyService answer on live (simulated by setting the attribute).
- **Owner-gated (not changed):**
  - HUGE's amount: no PackMinutes entry, so it is 12x worse value than Large for a mid-game player, and it is still the big FEATURE card (FEATURE.Coins).
  - Fixing this needs an owner call: give Huge PackMinutes (about 500+ to beat Large), or drop it from FEATURE.
- **Don't:**
  - Build the Store list only once from a policy answer.
  - Set `best` from the fixed `coins` amounts.

## 10 Dec: owner on live v3506: remove RECORD LIFT; plate rows ugly; camera slants looking down
- Decision: RECORD LIFT feature removed (owner: "we should remove record lift feature").
- Lesson (owner eye): full-colour plate slabs with heavy italic text = "so ugly". Plate buttons need less colour, upright text, quiet REMOVE. 3 options mocked before building.
- Bug: the lens-turn framing (v3494) rolls the horizon when the camera points down. Rule: camera roll is always 0; no framing in camera space.

## 10 Dec: owner: no machine cameras, no STOP, HUD bottom-left (like Power Lifters)
- Decision: on machines the camera is the plain Roblox camera (Classic mode stays). No per-machine angles, framing, FOV/zoom, push-ins or lifting shakes.
- Reason: owner: "remove the camera tilt and camera machine system cuz powerlifters dont have it too. it just makes the game feel dizzy".
- Decision: no STOP button; jump or walk away to leave. Weight card + stamina go bottom-left; side buttons stay visible while seated; right side = plate list + REP.
- Don't: bring back machine camera framing (step 1 'cameras on every machine' is dropped); hide the side buttons on machines.
- 10 Dec, owner picked the plate list look = Power Lifters' ("look good while being clean"): dark rounded container + thin scrollbar, solid flat-colour rows, centred upright bold white text with a thin stroke, locked rows dark with a lock, a small solid red Remove Weight above. Lesson: clean = flat solid colour + plain upright text + one container; gloss, italics and per-row frames read as ugly.

## 2026-12-10: HOTFIX level horizon on machines + 60 deg look-down limit (rom-scale, saved v3507, NOT published)
- **Decision:** LiftFramingClient's lens turn is made round the WORLD up axis and the view is rebuilt with CFrame.lookAt(pos, pos + look, Vector3.yAxis): zero roll at every pitch. While seated on a machine the look is held at most 60 deg below level (written into the camera's own direction, so it acts like a normal limit).
- **Reason:** owner on live v3506, Deadlift, camera pointed down: "the camera becomes slanted when i look below". The v3494 turn used the camera's own up axis; looking down that axis leans, so the side turn became a roll (measured: 11.1 deg roll at 60 deg down with the Deadlift's 12.8 deg side turn).
- **Where:** StarterPlayerScripts.LiftFramingClient (backup ServerStorage.Hotfix_Before9DecCam.LiftFramingClient_v3494).
- **Checked (Play):** all 10 starter-gym machines, PC 1354x801: camera set 0/30/60/85 deg down -> 0/30/60/60, roll 0.00 deg, orbit 8 x 45 deg at 45 deg down: roll 0.00, focus moved 0.00, CameraOffset 0. Phone size (Galaxy A06 sim, 705x338): Squat Rack, Flat Bench, Deadlift the same; screenshots level, lifter left of the panel. No errors.
- **Not checked:** a real phone / touch drag; the other gyms' machines (same script).
- **Don't:** turn the camera with cam.CFrame * CFrame.Angles(yaw) when it can pitch; rebuild with world up.

## 2026-12-10: plain Roblox camera on machines, lift camera system off (rom-scale, saved v3516, NOT published)
- **Decision:** one switch, ReplicatedStorage attribute `LiftCamera` (unset/false = off, true = the old system back). Off: no LiftFramingClient framing / lens turn / 60 deg look-down limit (it also takes its old CameraOffset part out), no frameCamera angle or zoom-fit on sit (MachineClient), no fovPunch (every rep, PUMPED, CRITICAL, record), no too-heavy shake, no muscle-up camera bob, no LiftFX cameraKick, no "You grew" / Growth Spurt milestone FOV punch (ProgressClient), no drink FOV kick (DrinkFX). Kept: Classic camera mode, Roblox's own wall / occlusion handling, LiftViewClear part fading, Space = leave, all hold B animations.
- **Reason:** owner, 10 Dec: "remove the camera tilt and camera machine system cuz powerlifters dont have it too. it just makes the game feel dizzy".
- **Where:** StarterPlayerScripts LiftFramingClient, MachineClient (switch read inline: MachineClient is at Luau's 200-local limit, a new top-level local breaks it), ProgressClient; Shared.VFX LiftFX, DrinkFX. Backups ServerStorage.PlainCam_Before10Dec.
- **Checked (Play, PC, CRITICAL forced, PUMPED fired, 15 clicked reps each):** Flat Bench, Squat Rack, Deadlift, Incline Bench, Barbell Row: sit and stand turn the camera 0.00 deg, FOV 70 -> 70; during the set the camera moved 0.00 deg (Incline 0.02 = rounding) / 0.00 studs, FOV change 0.00, CameraOffset 0; 360 orbit: pivot moved 0.00; looking down 75 deg stays 75 (Roblox's own limit, no clamp of ours), roll 0, no drift. The first Incline run showed a 1.96 deg FOV change = ProgressClient's grow punch, then gated and re-run clean. No console errors.
- **Not checked:** a phone / touch; the Gift Lift FrostFX shake and Titan Serum shake stay (not machine lifting); GrowthFX GROW cutscene stays (pressed by the player, not during a set); the Winter Yard lane walk still follows the body like walking.
- **Don't:** add camera moves on lifting moments without the switch; add top-level locals to MachineClient (at the 200 limit).


## 2026-12-10: Store ribbons no longer flicker + OTHER SHOPS footer removed (store-pass-hero, saved v3519, NOT published)
- **Decision:** Kit.Slab's fit (UIScale "Fit12" on the tag's words) now measures ONCE at scale 1, a frame after the box / words / text size change, then holds the scale. Its own scale change never starts another fit. The Store footer (OTHER SHOPS + COACH DEX › + PUMP SHOP ›) is off (`refreshPumpLink`: `on = false`); the shops themselves are unchanged. When the taller PC grid turns the COLLECTION shelf on, the cards are squeezed into the height under it (they used to be only pushed down, which cut the bottom row in half).
- **Reason:** owner: "this most bought text size keep changing very fast", "this text too" (1ST BUY +2 ROLLS), EXCLUSIVE red ribbon too; "we should remove coach dex and pump shop in store". Cause: the fit re-ran on every content-size change, and its new scale changed the content size, read a frame stale, so overflowing tags saw-toothed between ~0.92 and 0.96 (1ST BUY 79 changes in 10 s, MOST BOUGHT 30 in 4 s).
- **Where:** ReplicatedStorage.Shared.UI.Kit (Kit.Slab `shrink`), StoreClient `refreshPumpLink` + collection shelf `layoutCards` wrapper.
- **Checked:** 10 s per Store tab in Play: every tag 0 Scale / 0 TextSize changes (MOST BOUGHT, 1ST BUY, EXCLUSIVE, timer, BEST VALUE, +1 SLOT, 4TH SLOT), also the HUD tags (2X EXP 15 MIN, PREMIUM, +1/+5 LVL, JOIN GROUP, FREE); 844x390 with TestTextCap: 14 tags, 0 changes. Shots of all 5 tabs at PC + 844: `Screenshots/2026-12-09 store real renders/r8_ribbons_footer/`.
- **Don't:** re-fit a Kit tag on AbsoluteContentSize changes; animate a tag's size except via a UIScale on the whole ribbon.

## 10 Dec ~18:32-19:20 UTC (worker: winter-gyms, saved v3521)
### Holly removed (Winter Yard Cane Shop NPC)
- **Decision:** the static shopkeeper Holly is out of the Winter Yard Cane Shop booth (Workspace.Gym.StarterGym.Xmas.Yard.CaneShop.Holly: pink LavanderHair, Santa hat, green sweater, arms crossed). She was moved, not deleted, to ServerStorage.Removed_10Dec.Holly (attribute WasAt).
- **Reason:** owner on live v3506: "remove this npc".
- **Checked:**
  - No script uses her; she has no spawner or route, and there is no other copy in the place.
  - The Cane Shop prompt is on CaneShop.PromptSpot.ShopPrompt (AdventService), so the shop still works.
- **Don't:** put her back without the owner.

### Music levels normalised (owner: "most of the music are so low in volume. i didnt even know the music was playing")
- **Decision:**
  - All 80 music tracks re-measured in Play and levelled to the same loudness:
    - covers phonk, title, every area and every Christmas list;
    - MusicGain = 200 / measured, kept within 0.35-2.5.
  - Radio.volume 0.22 → 1. The "phonk is 2-3x louder" guess was wrong: phonk measures 123-531, like the area tracks, and the factor put the default station ~13 dB under the area music.
  - Music group 0.10 → 0.48; the title track (MENU_MUSIC_VOLUME) is at the same level.
  - The default slider (100%) = this level; saved slider values stay.
- **Reason:**
  - At v3506 an average track reached only 1.9-6.4 "effective" on the phonk station and 2.7-14 on the area lists. Effective = PlaybackLoudness × Volume × group.
  - A rep clank peaks at ~111 effective (raw ~560 × 0.22 × Gameplay 0.9).
  - Founder's check: music ≈ 60-70% of a rep SFX peak. Now ~67 (60%).
- **Where:**
  - ReplicatedStorage.Shared.Config.Sounds (MusicGain, Radio.volume);
  - Shared.Audio (GROUP_VOLUME.Music, MENU_MUSIC_VOLUME).
  - Backups: ServerStorage.Sound_Before9Dec (Sounds_v3519, Audio_v3519).
  - Numbers: GYM ARC/Audio/music_levels_2026-12-10/ (measured.csv, table.md).
- **Checked:**
  - PlaybackLoudness does not depend on Volume (the same track at 1 and 0.25 read 157 and 157).
  - In Play after PLAY: NIGHT DRIFT Volume 1.14, group 0.48, raw 120 → 66 effective.
  - Not checked by a real ear or on a live server.
- **Known:** two Gem Mine tracks stay quiet even at gain 2.5: 9043371032 (~32) and 9042513808 (~58). Swap them if the Gem Mine sounds soft.
- **Don't:** go back to a per-station factor; level new tracks through MusicGain (measure the same way).

## 10 Dec: owner tests on his own
- Decision: workers no longer Play-test, screenshot or live-replay. They apply, compile-check in Edit, save, pass the lock, and report what changed + what the owner should look at.
- Reason: owner: "stop letting them test, ill just test on my own".

## 2026-12-10 numbers 1M+ always short (post-hof, saved v3528, NOT published, not Play-tested by owner rule)
- **Decision:** every shown number >= 1,000,000 uses the one short form, Muscles.FormatExpShort(n, 3) (1.0M -> "1M", 2.5B, 1T, 1.2Qa); under a million commas stay. **Reason:** owner: "in stats instead of 1T its like 1,000,000,000,000". **Where:** the shared comma formatters Muscles.FormatExp + Kit.Format, and the local copies in StatsLabelsClient, PlateForgeUI, MaxOutClient, MaxOutWorldClient, StandV6Client, Config.Leaderboards, Powerlifting.FormatWeight, LiftRanks.Commas, CodeService. **Don't:** add a new comma formatter; call Kit.Format / Muscles.FormatExp. Leaderstats stays a NumberValue (Roblox's player list sorts and formats it itself).

- 2026-12-10: join GUI v2 + windows built on first open (v3529). Owner on live v3506: 'we still have the GUI loading when i first join'; owner: 'load them when they first open the GUI'. Live recordings (Research/join_flash_2026-12-10) showed a bare frame after PLAY, the HUD area by area with blank icons, toasts/DAY 1 chip 2-3.5 s later, Daily Quests flashing over the loading screen (window pre-draw), bar going backwards. Fix: GuiGuard lets the HUD on as the cover starts fading (LoadingDone), all screens same frame + one 0.3 s fade, waits <=1.5 s for HUD pictures (preloaded while menu is up), late HUD screens (10 s) fade in; no window drawn/built at join, content builds on first open (Kit.Modal), window pictures download quietly 4 s after the fade; toasts wait 1.2 s after HUD, streak card 2.5 s; bar never goes back. Window ScreenGui shells are still created hidden at start, so no WaitForChild can hang. Backups: ServerStorage.JoinLazy_Before10Dec.

## 2026-12-10 leaderboards never show a blank board (gym-arc-leaderboards, saved v3530, NOT published, not Play-tested by owner rule)
- **Decision:** a board that has never read fine on this server is left out of LeaderboardData (it was published as an empty list), so the client shows "Loading..." instead of a blank board with "Your rank: 100+". Each missing board is published the moment its read lands (one slow or skipped read no longer holds back the rest). A board that read fine but has no rows shows "Be the first!". The cache (LeaderboardCacheV1) is saved only when every board has a real list; on a new UTC day yesterday's RepsToday is dropped, not shown. On the client, the WorldBoards folder is rebuilt if anything removes it, and each board's SurfaceGui is rebuilt from a clean copy of the panel's board if it was lost.
- **Reason:** a tester said "sometimes the leaderboard doesnt load". The 6 Dec fix (retry 8/16/32/64 s, cache at server start, stream-in refill, 3 s safety loop) was still in place. The remaining blank cases were: a failed first read published `{}`, which looked "loaded but empty"; and a lost PlayerGui folder left a board with no gui for good.
- **Checked:** live join on the published version: every Starter Gym board was filled within about 10 s. The new code is compile-checked only (owner rule: no worker Play tests). Founder's Play pass to do: join, check every board within 30 s, rejoin 3 times.
- **Where:** ServerScriptService.Server.LeaderboardService (refresh, publishCache, lastDay); StarterPlayerScripts.WorldBoardsClient (ensureHolder, template, "Be the first!"). Backup: ServerStorage.Leaderboards_Before10Dec.

## 10 Dec: EXP never resets at a Growth Spurt or Alter (owner idea, to build)
- Decision: EXP keeps counting; each Growth Spurt / Alter goal becomes a cumulative total. Same time per stage as today; old saves converted on load. Built by post-hof after endless stars (plan first).
- Reason: owner: "instead of reseting player exp when growth spurt, we should not reset and just make the next spurt goal higher and same with alters".
- Also 10 Dec: endless stars at ~10 min a star (flat time at every count); slower muscle look, 100% only at Alter 25 (max alter is 25).

## 2026-12-10 endless LEGEND stars built (post-hof, saved v3532, NOT published, not Play-tested by owner rule)
- **Decision:** training stars: a star every ~10 min of free play (~5 min with 2x EXP), the same time at every star count. Cost = 80,000 star points × Pace (earning power from the save, floor 1). Points = rep EXP without the star bonus, six group parts, Auto Rep half. Star bonus is +10% a star up to ★20, then +1% a star. Plate and Alter 20/25 stars stay on top. **Reason:** owner: "it must not be ez", "if the 100 star player gets 1 star slower than the 1 star player, they will lose motivation", and the old resets gave a top player a star every ~4.5 min, so the old 100+ star board was frozen. **Where:** Config/HallOfFame TRAINING STARS, PlayerData.AddStarPoints, MachineService lift, MachineClient Lift flag, StarTrackClient. **Checked:** Calc/endless_stars_sim.py v3; compile only. **Don't:** count the star bonus in points (it would snowball), or let the cost depend on a measured rate (playing slowly would make stars cheap). Tune with Stars_PointsBase and the StarTrainMinutes event.

## 2026-12-10 EXP never drops at Growth Spurt / Alter (post-hof, saved v3534, NOT published, not Play-tested)
- **Decision:** a per-muscle EXP bank (data.stats.expBank). A spurt banks all of a muscle's EXP and an alter banks the 75% it takes; shown EXP = bank + current. Muscles still restart inside, so gains, goals, gates and pace are unchanged, and the goal bars keep showing last→next %. Old saves get the bank once on load from the stages passed (each spurt's required level + each alter's lost share). **Reason:** owner idea "instead of reseting player exp when growth spurt, we should not reset and just make the next spurt goal higher and same with alters"; founder approved. **Where:** Config/Muscles (BankOf, ShownMuscleExp, ShownGroupExp, ShownTotalExp, StrengthText), PlayerData (backfill after levelBase, GrowthSpurt, Alter, leaderstats), TopBarClient, StatsLabelsClient, BodyMapClient, CrewService levelOf. **Checked:** compile + a pure-function check; Calc/exp_no_reset_table.py (GS2 578→764, A15 586K→2.74M). **Don't:** feed shown EXP into gates (plate gates, Forge, MAX OUT, LiftRanks, quests, look curve, star points all stay on internal EXP; pace would change). Pre-LEGEND reset runs aren't in the bank.

## 10 Dec: same GUI on every resolution (owner correction, laptop test of v3532)
- Owner: "the resolution is different so the GUI looks different. i told u to make every GUI look same even on different resolutions". On a ~1080p laptop the seated plate list, bottom-left card and Reps/LB text were far bigger than on his PC.
- Lesson: every GUI scales from ONE reference resolution with one UIScale, so it covers the same share of the screen everywhere; check PC + laptop + phone sizes before calling UI done.
- Also: Auto Train sits above the stamina card; Shift Lock must never turn a seated character (facing locked to the machine).

## 2026-12-10 (machines, owner on live v3532: Shift Lock turned the lifter; only Space leaves; phones need STOP, v3537)
- **Decision:** on a machine the lifter's facing is locked to the machine: new SeatFacingClient turns Humanoid.AutoRotate off for the whole seat and, every frame after the camera, keeps the root's seated rotation (the server-anchored pose). Camera orbits freely; Shift Lock itself is never touched; AutoRotate comes back on Exit / respawn.
- **Decision:** leaving = ONLY a jump press (Space, gamepad A). The walk-away leave (WASD / thumbstick held 0.2 s) is removed. Phones (TouchEnabled, no keyboard) get the kit's red STOP (Kit.Button Red, 84 x AutoHeight, x icon) at the right end of AUTO TRAIN's row above the stamina card; AUTO TRAIN shrinks to the rest of the card width. PC / console never see STOP.
- **Reason:** the server anchors the root but the client's Shift Lock rotation still turned it locally and it stayed turned. Phones have no jump button while seated (JumpButtonClient hides it), so STOP is their only exit.
- **Where:** StarterPlayerScripts.SeatFacingClient (new), MachineClient (walk-away block removed), MachineHud (exitButton + placePanel row). Backup ServerStorage.Leave_Before10Dec.
- **Checked:** compile-checked, saved; not Play-tested (owner rule).
- **Don't:** bring back leaving by walking or clicking; never show STOP on PC / console; never a code-drawn STOP.

## 2026-12-10 100-240 LB plates = the 5-45 design, premium finish (gym-arc-make-the-plates, saved v3541, NOT published)
- **Decision:** The 100-240 plates are now the same moulded shape as the 5-45 bumpers: rim lip, lettering band, raised centre with the step ring, V groove, steel insert, raised GYM-ARC and weight letters, built by `plate_mesh_v2.py` "p<lb>" at each tier's own size. They wear the 5-45 print (white GYM-ARC and weight; a dark edge on the light 120 silver and 140 gold). What makes them premium is the finish only:
  - each tier's own colour (100 copper-orange, 120 silver, 140 gold, 160 blue, 180 red, 200 ice blue, 220 violet, 240 olive) as polished candy metal (metalness 0.85, roughness 0.06);
  - a chrome lip ring round the face edge and a chrome insert;
  - letters as white paint.
  The fleck / swirl / speckle / camo patterns are gone. The 5-45 plates are untouched.
- **Reason:** owner: "i think the weight 100-200lb weight plate should have same design as the weight 5-45, just with superior colorings and reflection, making it look premium". This replaces the 8 Dec rubber photo-match look.
- **Where:**
  - GymAssets.PlateMeshes.forged_<lb>: new meshes; the old ids are in the `PhotoMesh_8dec` attribute.
  - GymAssets.PlatePrints.forged_<lb>: new maps; the old colour map is in `RubberColorMap_8dec`.
  - Shared.PlateLook: steel = Metal, was Rubber.
  - Shared.UI.PlateArt: tier1-8 icons re-rendered.
  - Vault: `Art/Plates` plate_mesh_v2.py, plate_tex.py "premium", plate_icons_v2.py, premium_ids.json, `check/icons_premium_10dec.png`.
- **Checked:**
  - PlateLook compiles, and `Build({tier=4})` gives the new mesh with the Metal material and the new print.
  - PlateArt compiles.
  - No world copies of the old plate meshes or prints.
  - No Play test (owner rule, 10 Dec).
- **Don't:** don't put the weight-band patterns back on 100+; don't use Rubber for 100+.

## 2026-12-10 leaderboards show EXP, not LB (gym-arc-leaderboards, saved v3546, NOT published, not Play-tested by owner rule)
- **Decision:** the TOP window (player list) ranks by and shows each player's total EXP, the top bar's number (Muscles.Small(Muscles.ShownTotalExp), never drops; leaderstats.Strength), short like the top bar: "742 EXP", "1.2M EXP", "7.4Qa EXP". It was the lift TOTAL in LB. The lift rank's emblem and word stay. The STRONGEST LIFTER world board ranks the same number in a fresh store LB2_Strongest_Shown (was LB2_Strongest_Exp, the best lifetime EXP). Its subtitle "Best ever" is now "Total EXP" on all 4 panels (starter, pro, town, intro set). The board cache moved to LeaderboardCacheV2, so no server shows the old numbers. "Loading..." and the retry/cache from 6 + 10 Dec stay. The Most stars board stays stars.
- **Reason:** owner: "in leaderboard, dont display the LBs and instead display exp".
- **Note:** the new Strongest store starts empty. It fills as players join: every player in a server is written each refresh. The MaxOut podium / record toasts still say LB (MaxOut* scripts are not this worker's to edit). The RANKS ladder stays in LB (it is the lift-rank system itself).
- **Where:** StarterPlayerScripts.LeaderboardClient (expText, sort), Config/Leaderboards (Strongest sub, Format, StoreName), Server.LeaderboardService (valueOf Strongest, CACHE_STORE). Backup: ServerStorage.ExpBoards_Before10Dec.

## 10 Dec 2026: HUGE coin pack scales like the others (v3547, creator-hub-ids)
- **Decision:** `Monetization.PackMinutes.CoinsHuge = 580`. Every coin pack = its minutes x the buyer's CoinRate (coins EARNED a minute while playing; Robux packs, admin gifts, codes and offline rewards don't count; never the balance), with its fixed `coins` as the minimum. Minutes per Robux: Small 0.60, Medium 0.67, Large 0.72, Huge 0.83, so amount and coins per Robux both rise with size, and BEST VALUE (StoreClient honestBest, the real rate) lands on HUGE.
- **Reason:** owner bug on live v3532: Small 252K, Medium 1.1M, Large 3.03M, Huge 80K with no BEST VALUE. HUGE was missing from PackMinutes, so it fell back to its fixed 80,000.
- **Table (coins):** new (~60/min, floors) 2,000 / 9,000 / 25,000 / 80,000; mid (~1,500/min) 22,500 / 99,000 / 270,000 / 870,000; late/admin (~16,800/min) 252,000 / 1,110,000 / 3,020,000 / 9,740,000.
- **Don't:** change Robux prices (owner's call), or add a coin pack without a PackMinutes entry.

## 2026-12-10 - AURAS tab on the kit card + Gingerbread / Frost Titan / Zombie EXCLUSIVE (v3548)
- **Owner (live v3532):** "in items, the auras still use the old design. and also gingerbread should be EXCLUSIVE and frost titan should be EXCLUSIVE and zombie should be EXCLUSIVE".
- **AURAS (TitlesClient):** tiles are Kit.Card (dark wash of the aura's colour, 3 px rarity edge, like the ITEMS tiles); picked = gold edge + soft gold UIShadow glow; detail panel is a Kit.Card. Removed: the thin-ring "???" circle + spinning spark loop, the round colour dot (now a small sparkles icon in the worn colour), the outlined benefit pill (now plain outlined text in the aura's colour).
- **EXCLUSIVE:** `exclusive = true` on the 3 skins in Alters.Variants (rarity kept: it picks the card face). SkinsPanel (Inventory SKINS + Coach Dex): the kit's red Kit.SlantTag "EXCLUSIVE" replaces the rarity word; the locked bottom line says "Christmas event" / "Halloween event", no "LIMITED" line. Store: hero tag "EXCLUSIVE", red tag on their tiles, foot words "EVENT ONLY" (none of the 3 is on sale now).
- **Don't:** show EXCLUSIVE twice on one card; bring back drawn rings/pills on aura tiles.

### 10 Dec 2026: Tutorial text matches the 9-10 Dec changes (funnels, v3551)
- **Decision:** text only, no step renumbered.
  - The "on another machine" lines and the end-of-tutorial line say how THIS device leaves, through a `{LEAVE}` token that TutorialClient's `leaveWords` swaps:
    - phone: "Tap STOP";
    - PC: "Press SPACE to leave";
    - gamepad: "Press A to leave".
  - The three "is growing" steps now promise what shows: "+EXP every rep! Do 3 LEG reps." / "Watch the +EXP pop! Do 3 CORE reps." / "Last one! 3 BACK reps fill your bar."
  - The "future you" intro says "...IF YOU KEEP LIFTING" (was "...IN A FEW HOURS").
- **Reason:** owner "do we need to change the early game or tutorial with these changes", then the founder-approved audit ([[2026-12-10 Tutorial audit vs 9-10 Dec changes]]).
  - Phones leave only with the red STOP (v3537), so "Jump to leave" was a dead instruction there.
  - The slower muscle look (v3535) moves the drawn body about 1% a 3-rep set (0 -> 0.10 by Growth Spurt 1).
  - The max build is now Alter 25, not hours away.
- **Where:**
  - `Config.Onboarding`: steps GoBench, GoSquat, GoCrunch, GoPullUp, GoBeach, plus FinishedText, SquatLift, CrunchLift and PullUpLift. StepsV2 history is untouched.
  - `TutorialClient`: `leaveWords`, used on the step line and the finish toast.
  - `VFX.FutureYouIntro`: `Lines.second`.
- **Checked:** each find unique, all three compile, saved v3551 (on north-star v3550), Test* clear. Not Play-tested (owner rule). Owner to check one "{LEAVE}" line on a phone and on PC.
- **Don't:** write "Jump" or "STOP" into a tutorial line directly (use `{LEAVE}`), or promise visible muscle growth in the first minutes.
- **10 Dec update (saved v3555):** owner on the bar: "i think the white outline should be black". The premium plates' outer lip is now dark GUNMETAL (near-black metal, roughness 0.22: a soft sheen, not flat) instead of chrome, on all 8 tiers. The chrome hub and the white letters stay. Prints `PlatePrints.forged_<lb>` have new maps (the chrome-lip ids are kept in the `ChromeLipColorMap_10dec` attribute); the PlateArt tier1-8 icons are re-rendered (`Art/Plates/check/icons_premium_gunmetal_10dec.png`, ids in premium_ids.json `gunmetal_10dec`). Compile-checked (PlateArt, PlateLook Build), no Play test.

## 2026-12-10 - Frost Titan skin wears its ice armour (v3556)
- **Owner (Studio test):** "the frost titan skin dont have the frost titan accessories".
- **Cause:** the 27 Nov Blender armour (PauldronL/R, BracerL/R, IceCrown + a Neon Glow piece each) was only ever welded on the Winter Yard statue (FrostArmour folder). No code put it on a player; the shop card is a shot of the statue. Not a regression (v3535 widths / v3548 EXCLUSIVE didn't touch it).
- **Fix:** ServerStorage.FrostTitanArmourKit (the 10 pieces copied from the statue, with Bone / Offset / RefSize / BaseSize attributes) + Script ServerScriptService.FrostTitanArmour: every character whose player has Alter = Alter_FrostTitan gets the set, Weld-ed to its arm parts and head, offsets and size scaled by the body part's size over the statue's. Server-side, so others see it. Re-fits on respawn, skin change and every 2 s (body rebuild / spurt). Crown hides under a worn Santa Hat / Blizzard Crown; own hats hide under the crown (hair stays).
- **Don't:** edit the statue's FrostArmour without rebuilding the kit (copy it again with the same attributes).
- **10 Dec update 2 (saved v3560, ready to publish):** owner: "its still ugly with black outline, how bout no outline". The premium plates have NO lip ring now: the lip is the plate's own candy-metal colour and finish, one continuous disc like the 5-45 plates (the lip stays as geometry). The chrome hub and white letters stay. New maps on `PlatePrints.forged_<lb>` (the gunmetal ids are kept in the `GunmetalLipColorMap_10dec` attribute) and PlateArt icons (`Art/Plates/check/icons_premium_nolip_10dec.png`, premium_ids.json `nolip_10dec`). **Don't:** add a contrasting rim band to these plates again (chrome and black were both rejected).

## 10 Dec (late): muscle look too slow -> front-loaded + grows while lifting + pump
Owner: after v3557 "muscles grow super super slowly". Decision (founder): look at stage end GS1 22%, GS6 55%, A5 68%, A10 80%, A15 89%, A20 95%, A25 100% (A25 = before). Growth comes from EXP progress inside each stage (not a jump at spurts; spurt step only guards the 2% dip). Thin/lanky early frame kept. New PUMP: worked muscle +6% after a set, fades over 45 s (visual only). Late content: last 11% + monster part/definition.

## 10 Dec (late): what systems to remove (owner)
From [[2026-12-09 Cut list]]. Owner: "yes remove completely except basketball court".
- Correction: Seasons KEPT (it runs the Winter season: Sled Pull, +25% coins, Snow Plow badge). Plate Forge leftovers, BETA badge, small popups were already removed in v3328.
- Remove: (see correction) small reward popups (spurt 25/50/75 coins paid quietly, CoinsSpent pop, corner notes).
- Merge: 4 boost shops → Pump Shop (one meal x1.5 EXP 10 min, EAT entry by the plate list); Rivals → Story; Run Cards + Talents → one card pick; right-column goal stack → one goal card.
- Hide until later: locked padlock tiles, Skate/Photo Mode/wardrobe (GS2), Crew, posing invites (GS1, max every 15 min).
- KEEP: basketball court mode.
- Server Lift-Off = 3x EXP (not 50x: would be ~8x faster game), #1 crown + x2 10 min, free roll for all who lifted. Worker: dup-systems (next batch).

## 10 Dec (late): new features are not always good (owner rule)
Owner: "new features = not always good. it can complicate the player or overstimulate them".
- Rule: every new feature must fit an existing piece or replace one (no net new HUD piece without removing one); all popups go through the one moment/toast gate; nothing new in the first 3 min.
- Batch 2 (Lift-Off, rolls, buddy, daily quests, merges) ships first; then 2-3 days of data (5-min stay, D1, playtime). Batch 3 (perfect rep, PR attempt, next small win, needed muscle, flex moment) goes out one or two at a time, each after an overstimulated-kid + impatient-kid sim pass; cut whatever doesn't move the numbers.

## 2026-12-10 (machines hold, owner items on live v3560, saved v3562)
- **Deadlift + Barbell Row looked like pushing:** both were top-start poses, so a rep opened with the slow move AWAY from the body. Now `contract = true` (Config.Poses), like DB_Row: rest at the bottom, the quick drive is the pull up to the body, then the slow way down. Same rep timing; VFX drive keys follow the contract phases. Side effects: rest between reps is at the bottom; the trainer watches instead of sinking with the deadlift.
- **Bar vanished near the camera:** LiftViewClear hid (FADE 1) any machine part between the camera and you; plates were exempt, the bar wasn't. Now a bar machine's `Bar` and `Rides` never fade (sleds / carriages still do).
- **Plate picker:** every plate on the bar shows xN (x1 too) and an EQUIPPED gold outline + glow; the last one added keeps the white outline + glow (wins when both). The counts already follow the bar (LOAD BEST included): the x1 was hidden on purpose (9 Dec MOCK C).
- **AUTO TRAIN missing:** the 9 Dec MOCK C rule hid the locked AUTO REP offer while seated (no button at all without the pass). Removed: it shows above the stamina card on every machine; the phone STOP centres on that row.
- **Premium plates grey/white on the bar (unverified guess):** premium print SAs (PlatePrints.forged_*) used a candy-metal map (metal 0.84) that likely reflected the bright Yard sky. They now use the bumpers' metal map (same UV layout); the old id is kept in attribute PreMetal10Dec. Owner check: 100 LB in the Yard.
- **Where:** Poses, LiftViewClear, PlateRack, MachineHud, GymAssets.PlatePrints. Backup ServerStorage.Hold_Before10Dec. Compile-checked, saved; not Play-tested (owner rule).
- **Next (own hold, end of chain):** bodyweight 3-plate picker (plan in shared notes).


## Giant present celebration sound quieter (v3563, 10 Dec)
- **Decision:** on a Gift Lift success, lifters on the pad hear HofBoom 0.6 + XmasBells at 0.8 (was 4). Everyone else hears only the bells at the present, positional (InverseTapered, 15-60 studs). The 12 s HofFanfare (1.7) was removed. The "GIFT LIFTED!" toast is silent, and QuestComplete plays 1.2 s later at ~0.6 (was 1.88).
- **Reason:** owner said "the celebration sound after lifting the giant present is so loud". Four sounds played flat, on top of each other, for everyone within 140 studs.
- **Where:** MegaLiftClient burst() and the Paid handler.
- **Checked:** compile only (no Play test, owner rule).
- **Don't:** raise the XmasBells def (4). The Blizzard uses it too; scale it per call with opts.volume.

## 2026-12-10: Station markers on every station + double glowing outline (lift-fx, v3565)
- **Decision:**
  - all 36 dumbbell spots get the full diamond (their main muscle), still DUMBBELLS / TRAIN;
  - the HUD-band rule hides only the machine NAME; the diamond hides only when its own centre is in the band;
  - the floor outline lies on the top visible surface (not the collidable floor);
  - both markers are double white lines (inner 0.15, outer 0.6 transparency) plus a soft glow (diamond: the kit's ReadyGlow 9-slice; floor: a white fade band between the lines).
- **Reason:** owner at the Incline Bench: "on some machines or exercises, it doesnt show up ... double white outline ... they have to glow too".
- **Where:** StarterPlayerScripts.MachineSignsClient (patch: Art/StationMarkers/patch_markers.luau; diagnosis: Art/StationMarkers/README.md).
- **Checked:** compile-checked in Edit; not Play-tested (owner rule).
- **Don't:**
  - give arm-wrestle tables a diamond (owner, 14 Oct);
  - put the corner pieces of the lines in one plane (flicker).

### 10 Dec 2026: JOIN GROUP always on + shorter chapter 1 (funnels, v3567)
- **Decision, JOIN GROUP:** the existing JoinGroupClient button (kit green Slab, drawn gift icon, gold FREE tag) now shows for every non-member all the time: tutorial, lifting, event cards. Only an open window hides it.
  - It sits centred just under Roblox's top bar.
  - While it shows, the top-centre lane moves down under it through `Kit.TopReserve`. `Kit.UnderTopbar` adds the reserve for the guis in `Kit.TopLaneGuis`; BlizzardClient and MegaLiftClient add `Kit.TopReservePx()` to their own y.
  - Side columns, the NEXT card and the top bar pills don't move. GuiGuard no longer hides it while lifting.
- **Reason, JOIN GROUP:** owner: "it doesnt even show the join group ... in the winter arc, it shows JOIN GROUP the entire time". Why it was missing:
  1. The owner's account is a group member, so it is hidden for him by design.
  2. For everyone else it stepped aside whenever anything was at the top centre (Blizzard card, hint band, captions), which was nearly always.
  3. It was hidden in the tutorial and on machines.
- **Decision, chapter 1:** BeachCore / BeachLegs / BeachBack (steps 24-26, funnel names 25-27) are auto-finished like GoAgency. They have no line and no target, so no arrow points at them, and step numbers are kept (28 steps).
  - The Stats beat says "Great chest! Now fill your GROWTH SPURT bar!", and then FillSpurt2 + GO TRAIN lead to Growth Spurt 2.
  - The old steps are kept as a block comment in Onboarding.
- **Reason, chapter 1:** [[2026-12-09 Growth levers - data check]] (forced beach lessons after Benny) + founder 10 Dec.
- **Checked:** each find unique, every script compiles, saved v3567, Test* clear. Not Play-tested (owner rule).
  - Owner to test: a non-member account on phone + PC (button under the top bar, nothing under it, stays on a machine).
  - Owner to test: a fresh save past Benny (CHEST, then straight to the spurt bar).
- **Don't:** make the button step aside again (move the lane instead); put a forced lesson back between CHEST and Growth Spurt 2 without funnel data.

## 10 Dec (late): Server Lift-Off DROPPED (owner)
Owner: "u sure we need lift-off? theres already blizzard lift off". The old 10-min LIFT-OFF contest + crown was removed earlier today with RECORD LIFT (v3511, owner). Re-adding a top-3/crown contest = the same thing back. Blizzard stays as it is (1.5x EXP, 3x canes); only its bells go 4 → 0.8. Study fix #1 not built; co-play comes from gym buddy (batch 2).


## Server Lift-Off dropped (10 Dec)
- **Decision:** the Blizzard is not upgraded: no top 3, no crown, no 3x, no length change. Only its bells go 4 → 0.8 at play time, and Rush Hour stays off.
- **Reason:** owner: "theres already blizzard". The 10-min LIFT-OFF contest + crown was already removed with RECORD LIFT (v3511).
- **Where:** `Art/WinterLegend/liftoff/` (archived, marked dropped).
- **Don't:** bring back a server-wide top-3/crown contest on the Blizzard without the owner asking.

## 2026-12-10 every new star gives a gift + tag colour every 5 stars (post-hof, saved v3569, NOT published, not Play-tested)
- **Decision:** each NEW star gives a coin pouch of 10 min of the player's own coin rate (the coin packs' rule; fallback PumpShop.Rate). Every 5th star also gives +1 DNA token (a Genetics roll). Both show on the existing Star card ("· +1.79K coins · +1 Genetics roll"). From ★15 the tag takes a new colour every 5 stars (Emerald, Ruby, Amethyst, Sun, Ice, Rose, cycling); colour only, no new art. Stars a save already had give nothing (fame.giftedTo), and one check pays at most 10 stars. **Reason:** 9 Dec note check: stars 7-9 / 11+ were "only a bigger number", and endless stars now come every ~10 min. **Where:** Config/HallOfFame (TagSteps, TierOf, StarGiftMinutes, StarGiftRollEvery), HallOfFameService recheck. **Checked:** compile + a TierOf pure check. Plate re-lock after an alter was already fixed (PlateTiers.TotalOf = ShownTotalExp; lifted steps stay via progress.best), so no change. **Don't:** gift retroactively for stars already owned.

## 10 Dec (late): pump veins at every stage (owner OK, batch 2)
- **Decision:** the pump also raises the existing MuscleRig vein layer on the worked muscles from Growth Spurt 3 up, scaled with the pump and fading with it (45 s); capped below the mass-monster vein level.
- **Reason:** owner: veins were only visible past an Alter goal; a visible reward per set at every stage, reusing the vein geometry already in the meshes (no new mesh, no HUD).
- **Where:** MuscleRig (north-star worker), batch 2.
- **Don't:** show pump veins on GS1-2 bodies (too thin); let pump veins match or beat monster veins.

## 2026-12-10 body-weight stations get the plate picker (3 plates max) + walking past a machine no longer seats you (machines, saved v3571, NOT published, not Play-tested)
- **Decision:** the 15 body-weight stations use the same right-side plate list as the bars, one plate each, with at most 3 plates (a 4th says "3 PLATES MAX"). The stations: PullUpBar, ProPullUpBar, PLPullUp, GemPullUp, Dips, GemDips, HangingLegRaise, GemHangingLegRaise, PushUps, PlanchePushUp, MuscleUp, CrunchBench, ProCrunchBench, PLCrunch, GemCrunch. The rule is `Machines.PlateCap` (Center layout, no bar, a 0 lb first step, never Strongman, dumbbells or cardio). - / + is gone there, like the bars.
- **Weight:** bodyweight (0 lb step) + the plates, snapped to the heaviest real step. The server (MachineService "Loadout") keeps 3 plates and picks that step, so TOO HEAVY, reps and EXP run on the existing tier maths.
- **Drawing (PlateClient):** the lifter's 2-3 plates are laid face to face (PlateLook.Lay spacing) where the single plate was: on the chest for crunches, at the Load point for the others. They stack outward from the lifter's root.
- **Walk-past seat:** machines have no Seats and no Touched handlers. The sign's tappable E key (a MachineSignsClient BillboardGui button) fired on any touch or click released over it, including camera swipes, so it now needs a clean tap (<0.3 s, <12 px). E and gamepad are unchanged.
- **Not done:** the dip belt mesh (`Art/DipBelt/DipBelt.glb`, built) is not in the game yet. It needs the 3D Importer (an owner step, or a later hold); until then the plates hang at the Load point with no belt. Push-up and planche placement (back plate vs belt) is still open.
- **Backups:** ServerStorage.BodyPlates_Before10Dec (Machines, MachineService, PlateRack, PlateClient) and WalkSeat_Before10Dec (MachineSignsClient).
- **Owner checks:**
  - On the Pull-Up Bar, add 3 plates; a 4th says 3 PLATES MAX. The weight = the plates' sum.
  - On the Crunch Bench, 2-3 plates stack on the chest.
  - Swipe the camera across a machine's E key while walking past: it must not seat you.
- **Don't:** give body-weight stations the bar's sleeve rule (PlateLook.Fits); count them as pairs.


## Blizzard bells quieter (v3572, 10 Dec)
- **Decision:** BlizzardClient plays XmasBells at opts.volume 0.2, so 0.8 (was 4, the loudest sound in the game). The def stays 4. Rush Hour was checked: Economy.RushHour.Enabled = false, so no timer, pill or toast can show.
- **Reason:** founder, after the giant present sound fix.
- **Checked:** compile only.

### 2026-12-10 Trainer roll heartbeat + rolls from the best agency (worker dex-shop / coachdex-prompt, v3573)
- **Decision:**
  - A free trainer roll at every quarter of a stage bar (25/50/75%).
  - Every free roll, plus a "+1 Roll" spot roll on the ROLL NOW card (one per quarter, max 3 a session), draws from the player's BEST open agency, with a 5% chance of the agency above.
  - The spot roll costs that agency's fixed desk price (150 / 2,500 / 6,000 / 15,000).
  - An auto-deleted heartbeat duplicate pays 5 min of coins; other duplicates still count toward evolution.
  - "N / 23 collected" shows on the card and on the Coach Dex window.
- **Reason:** Boredom study fix #2 (minutes 5-20 have no reward). Owner: "trainers roll are useless rn cuz no one is using starter gym trainers as a hall of fame trainer unlocked". Founder: the fixed desk prices stay, so the desks keep their value.
- **Where:** Config.GrowthSpurts.MilestoneRolls; Config.Trainers Heartbeat*; Server.TrainerService (bestPool/heartbeatPool/AddSpotRolls, roll mode "spot"); SpurtMilestoneService; RollNowClient; TrainerClient (duplicate coins, Starter desk line); PumpShopClient. Script: `Systems/RollHeartbeat/apply_rollheartbeat.luau`. Backups: ServerStorage.ScriptBackups.RollHeartbeat_10Dec.
- **Checked:** dry run + apply: all 7 scripts compile. Not Play-tested (owner tests): a free roll at each quarter, a HoF player gets HoF trainers, "+1 Roll" price, the Coach title fits on a phone.
- **Don't:** price spot rolls below their pool's desk; never let free rolls fall back to the Starter pool for players who have a higher agency.

## 10 Dec (late): Gene rework (owner yes, batch 3 first item)
- **Decision:** Genetics becomes one named gene per roll with a rarity (Common..Mythic): a muscle multiplier + a visible body change (MuscleRig), a ~2.5 s spin on the player's own body, a pity bar, a server chat line for Legendary+, the gene name under the title, the first free roll after Growth Spurt 1. One moment-of-need buy (out of rolls). No new HUD piece; Genetics stays in MENU. Study first (gym-games-study), then kid sims + revenue sim, then build.
- **Reason:** owner: nobody knows Genetics; ours is less interesting than Power Lifters; DNA token sales were high before the cleanup. Our edge over Power Lifters: genes change the body you see.
- **Don't:** gene slots, combining, a gene book (later, only if data shows heavy rolling); change roll prices without the owner.

## 10 Dec: GYM BUDDY x1.5 + invite card fix (batch-2 #3, worker playtime, saved v3574, NOT published)
Study: [[2026-12-10 Boredom + 1k CCU study]] fix #4.
- **Decision:** a Roblox friend in your server is your GYM BUDDY: x1.5 EXP for both while both are online (Config.Social.Friends GainsPer 0.5, Max 1; was +25% per friend up to 3). FriendService sets player attribute `GymBuddyId`; the BOOSTS row gets a "Gym Buddy" tile with the buddy's Roblox headshot (no ring), "x1.5" under it, tap = "Training with <name>". Friend-arrived toast: "<name> is your GYM BUDDY!".
  **Reason:** co-play is a Home ranking signal; Gym Monster's top line is "invite your gym buddy".
- **Decision:** the invite toast ("PLAY WITH FRIENDS", 4.5 s top lane) is now the MiniOffer kit card "GYM BUDDY X1.5" (Crew tile art, green INVITE, 14 s), shown once a session at 7+ min, only off a machine on a calm screen; Shown logged when drawn (offer `GymBuddy`). Text names both rewards (x1.5 for both; a friend who joins = +10% for 30 min).
  **Reason:** shows 300-450/day, taps 6 then ~0/day: at minute 7 kids are tapping REP on a machine and the toast flashed by (1.4 s when others wait); Shown was counted at queue time.
- **Decision:** new events Invite_Opened, Invite_Sent (value = friends invited, from SocialService.GameInvitePromptClosed), Invite_Joined (FriendService when an invite counts). ActionService handler `InviteEvent` (3 s throttle).
  **Checked:** compile-checked all 6 scripts; anchors matched once; not Play-tested (owner rule).
  **Don't:** put the card back in the top toast lane or show it on a machine. Read after publish: Offer_Shown/Tapped_GymBuddy, Invite_Opened/Sent/Joined, co-play days.

## 10 Dec: Daily quests + day 7 trainer (Boredom study fix #5), saved v3575, not published
- **Decision:** extend the existing daily quests and 7-day login streak; no second system, no new panel, no new popup in the first 3 min.
  - New quest "Lift N LB total" (type `liftLb`: rep weight added up). Its target is ~13x the Ranks TOTAL, 2 significant digits, at least 500 LB, saved per entry (`entry.target`).
  - Day 7 also gives an EPIC trainer, a new one each week: Coach Rex, Carla Chalk, Sunny Marino, Champ Marcus in turn by `stats.loginWeeks` (`Economy.WeekTrainer`). It goes through `TrainerService.Gift(..., "Streak")`, whose toast says "DAY 7 TRAINER!".
  - The day 7 tile shows that trainer's portrait. The rules line reads "DAY 7: A NEW EPIC TRAINER EVERY WEEK!".
  - The streak tiles lose their code-drawn pieces (owner UI rule): the DNA "+1" pill and the TODAY plate become outlined text, and the check circle becomes the check icon alone.
- **Reason:** D1 and days 2-7 are the ranking signals (study fix #5). A fixed LB goal would take 2 reps for a late player and 400 for a new one. A trainer is the reward kids care about most.
- **Where:** Config.DailyQuests, Config.Economy, DailyService, DailyClient, TrainerService (`Gift` `source` argument), TrainerClient (Gift toast). Backups are in `ServerStorage.Backup_Daily10Dec`.
- **Checked:** anchors matched once, all 6 compile, and the self-check reads "Lift 500 LB total" / "Lift 45,000 LB total". Not Play-tested (owner rule).
- **Don't:** add a separate quest panel or HUD chip (the right-column tracker already does this), or fix the day 7 trainer to one id (the rotation is the weekly reason to come back).

## 10 Dec (late): gene roll prices (owner OK)
- **Decision:** 1 roll 99 R$ / 3 rolls 249 R$ (unchanged), NEW 10 rolls 699 R$, coin roll 25,000 → 8,000 coins (parity: Huge 80,000 = 10 rolls, Large 25,000 ≈ 3). Coin-pack sizes stay fixed (29 Oct rule); if the revenue sim says sales drop, only the coin roll price goes up. Free rolls: 5 STARTER DNA after GS1, +1 every alter, +1 for all 3 daily quests.
- **Reason:** owner: "arent people just gonna buy coin packs" → parity so neither path is cheaper per roll.
- **Where:** gene rework, batch 3 (study: 2026-12-10 Gene rework - study + design.md).

## 2026-12-10: Store batch 2: each item once, no pill chip, saving shown, no arrow, DNA x3 order (store-pass-hero, saved v3577, NOT published)
- **Decision:** (1) On PASSES / SKINS / BOOSTS / COINS the left panel, until a card is tapped, is an overview (TabInfo, built like AURA BOOSTS): every item on the tab with what it gives, YOU OWN x / y on Passes and Skins, "Tap a card to see it." It only shows while the hero's own pick is a card in the grid, so it never repeats a card (the Passes Starter/Premium deal, not in the grid, still shows there). (2) "0/6 SET" is plain outlined gold words + check glyph, still tappable (was a gold Kit.Button). "1ST BUY +2 ROLLS" and "DEAL · timer" stay: they are kit-art ribbons (Kit.SlantTag). (3) Bundles and the Daily Deal read "Worth 498 · SAVE 149": the live sum of the parts and the saving against the item's own live price; no strikethrough (the "no crossed-out price" rule stands). (4) The bobbing "more below" arrow under the grid (under VIP) is gone; the dark fade stays. (5) Fair tags unchanged: LIMITED timer only on North Star and the Daily Deal (real ends), BEST VALUE only via honestBest(). (6) BOOSTS order: Starter, Premium, DNA x3, then the rest.
- **Reason:** MASTER list STEP 4 Store items (founder batch 2), founder: "Worth X · SAVE Y", DNA x3 right after Starter / Premium.
- **Where:** StoreClient: separatelyLine, dealSeparately, PASS_SELL placeholders, MoreCue12, CollectionChip, FEATURE.Boosts, last `do` block (TabInfo + orderBoosts).
- **Checked:** compile check (loadstring) only; no Play test (owner tests himself). Backup ServerStorage.StoreBatch2_Before10Dec.
- **Don't:** no price or product changed; don't bring back a crossed-out price.

## 10 Dec: like / favourite ask after a NEW PR or Growth Spurt (funnels, batch-2 #7, saved v3580, NOT published)
- **Decision:** one small ask a session on the kit reward toast (Notify.Reward, key "likeask", 7 s): "ENJOYING GYM ARC? FAVOURITE it: +1,000 coins. Tap!" opens the existing FAVOURITE window (LikeReward). Once that reward is claimed: "Give it a LIKE on the game page!" with no reward.
- **When:** after UIBus.PersonalRecord or a growthSpurts increase; only 10+ min into the session, not in the tutorial or quiet start (to GS2), never while a window is open, through UIBus.MomentFree("LikeAsk") after a 4 s wait (the PR banner / spurt plays first). If the screen stays busy 60 s, it waits for the next PR / spurt. Max once a session.
- **Reason:** MASTER step 4 (founder): ask at a happy moment, never at the start; reuse the one existing favourite reward, no second system. Like ratio 68.3% and 6,570 favourites as the baseline (Data - 11 Dec).
- **Where:** LikeRewardClient (block after the AfterTutorial line), LikeRewardService (AskShown / AskTapped / AskSkipped → Analytics LikeAsk_Shown / _Tapped / _Skipped, own Guard limit 3 per 10 s).
- **Checked:** both scripts compile (loadstring in Edit); UIBus.TutorialRunning / InQuietStart exist. Not Play-tested (owner rule).
- **Don't:** add a second like reward or show it before 10 min / during the tutorial.

## 10 Dec (late): Plate Shop + Pump Shop sell from anywhere (owner)
- **Decision:** the MENU tiles PLATE SHOP / PUMP SHOP open the shop windows in place (no teleport); the server drops only the at-the-counter distance check (price, coins, unlock and rate checks stay). World counters keep working.
- **Reason:** owner: teleporting across the map on a menu tap feels jarring; "let those shops sell from anywhere".
- **Where:** ui-polish, batch-3 hold #2.

## 10 Dec 2026: batch-2 #9 (cut list #5, #6) + batch-3 #1 gene core (dup-systems, saved v3584, NOT published)
- **#5 event spacing.**
  - Posing show every 15 min (Config.PosingComp.Interval 300 -> 900). Runway invites were already GS1+ (UnlockSpurts = 1).
  - Legend visits: arrival/leave calls only for Alter 1+ (data.alter.highest). A newer player who talks to one gets "Come find me after your first Body Alter" (LegendService.fromAlter1). The NPC still walks in.
  - Strongman showdown:
    - its call/banner goes only to players with the Yard (Strongman.Unlocked or stats.yardUnlocked);
    - a round never starts while a Mega Gift Lift (LiftState join/lift/done) or a Blizzard (BlizzardEnds) is on, within 60 s after one, or when one starts before this round + 60 s is over (LiftEnds while idle, BlizzardNext). It is pushed back and warned again.
    - With today's timers (Mega every 600 s from 120, Blizzard every 600 s from 420) about 60 s of each 10 min is free, so it still runs.
  - Rush Hour: Enabled = false, and nothing sets RushHourEnds, so no client can show its pill (checked).
- **#6 one meal.**
  - New Boosts item `GymMeal` "Gym Meal": x1.5 EXP 10 min, max 30 min (eating again adds time).
  - Price = 2 minutes of coins at your stage (PumpShop.Supplements `{ id = "GymMeal", minutes = 2 }`: 110 at GS0, 655 from GS6). This is an exception to the 30 Oct fixed-price rule, for this item only (founder).
  - Sold at Coach Dex (first), the Pump Shop shelf, and the beach stand. The stand (shop "Coconut") now opens as "Pump Shop": GymMeal, Coconut Water and the Pump specials.
  - Art: the old Chicken & Rice bowl.
  - No clash with "Protein Shake" (Boosts.Shake).
  - No EAT HUD entry (owner rule: no net new HUD piece).
  - The old Smoothie Bar / carts have been gone since 22 Oct; MealService only restores old meal boosts.
- **#7** skipped (founder: done since 1 Nov; Dante's squat card opens only after his story match). **#9 court, #13 Seasons, CoinsSpent float: KEEP** (owner/founder).
- **Backups:**
  - the old second `Config.Machines` copy (no `ownedOf` 10 Dec rule; every require resolved to the first, newer one);
  - the stray `Config.MusclesTest` (0 references in script_grep).
  - Both are in `ServerStorage.Backups` (`Machines_OldCopy_10Dec`, `MusclesTest_10Dec`).
- **Gene core (batch-3 #1; names = the Contract in `2026-12-10 Gene rework - study + design.md`).**
  - **Config.Genetics:**
    - Genes (16), GeneById, Rarities, RarityRank, Pity {Legendary 60, Mythic 200};
    - GeneOf, GeneGroupMult, GeneAverage, RollGene(rng, pity) -> gene, pity, pityHit;
    - FromGene(id), Convert(old);
    - GetMultiplier reads the gene when `genetics.gene` is set;
    - Starter() = Baseline.
    - Old Grades/Frames/BodyTypes kept for old readers.
  - **Conversion (PlayerData load, once):** the gene whose six-group average is the closest one not below the old (grade x frame x body) average. Checked: starter -> Baseline, all B/Average/Balanced -> Fast-Twitch, all A/Wide/Stocky -> Freak Density, all S -> Myostatin.
    - `data.geneticsOld` keeps the old table, `data.freeReroll = true` (the NEW GENES roll), `data.genesConverted` = time.
    - `data.genePity = {leg, myth}`.
  - **Roll (PlayerData.RerollGenetics):**
    - free roll first, else 1 DNA token; old per-grade locks gone;
    - pity counters;
    - the paid Gene Lock pass keeps your gene when the roll is a lower rarity (the roll still counts for pity);
    - player attribute `Gene` set (Baseline = nil), also on join;
    - analytics Gene_Rolled / Gene_PityHit;
    - Legendary+ -> PlayerEvent "GeneChat" to all -> new `GeneChatClient` puts ONE line in RBXGeneral in the rarity colour.
    - ActionService "Rerolled" now carries { gene, rarity, kept, pityHit, pity } for ui-polish's spin.
  - Sim of 200,000 rolls with pity: Common 54.5 / Uncommon 24.6 / Rare 12.7 / Epic 5.4 / Legendary 2.1 / Mythic 0.7% (pity lifts the top two).
  - **Prices:** DNA.CoinPrice 25,000 -> 8,000. New product `DnaTokenPack10` (10 rolls, 699 R$), listed at Coach Dex and in the DNA Lab, hidden while its id is nil.
- **PENDING:** the product ids. Fill them in from `GYM ARC/Assets/2026-12-10 ... product ids.md` (not written yet at save time):
  - Config.Monetization `XPass_Premium` / `XPass_Skip1` / `XPass_Skip5` (Christmas Pass, id = nil = can't be bought);
  - `DnaTokenPack10`.
- **Not done here (other workers, same publish):**
  - the Genetics screen/spin and GET ROLLS card (ui-polish). Until then the old screen shows all-B grades for converted saves;
  - body offsets (north-star); the gene line on the tag (post-hof); 5 STARTER DNA after GS1 (playtime).
- **Checked:** compile (loadstring) on all 11 changed scripts; the configs required in Edit; the gene roll/convert sim above. No Play test (owner tests himself).
- **Don't:**
  - multiply a gene's `all` with its group value;
  - delete `geneticsOld` or the old grade tables (undo);
  - give the meal a fixed price;
  - put the stand back on a Coconut-only shelf.

## 2026-12-10 gene name on the overhead tag (post-hof, batch-3 #4, saved v3587, NOT published, not Play-tested)
- **Decision:** the overhead tag gets a 4th line under "ALTER n · crew": "<GENE NAME> GENE" in the gene's Theme.RarityColor, plain outlined text (no plate), seen by everyone. Baseline, no gene or an unknown id = no line. The plate grows by 0.4 studs; its bottom edge stays put. **Reason:** gene rework step 5 (study: Power Lifters shows the gene under the rank title; status that others see). **Where:** NameplateClient (refresh, build, watch "Gene"); reads the "Gene" player attribute (set by dup-systems in PlayerData) and Config.Genetics.GeneById. **Checked:** compile only. **Don't:** draw a pill or badge behind it (owner UI rule).

## 10 Dec: STARTER DNA (5 free rolls at GS1) + 1 DNA every alter (batch-3 #5, playtime)
- **Decision:** at Growth Spurt 1 the server gives 5 DNA tokens once (`data.starterDna`). The roll is offered on a MiniOffer tap card "STARTER DNA!" (no timer): it shows only at a calm moment after the tutorial + chapter, with Genetics unlocked and OFF a machine; it hides when the kid gets on a machine, and the X means not this visit. ROLL! sets the attribute `StarterDnaRolls` and opens Genetics: the first roll spins, then ROLL N MORE / LATER (ui-polish #8b). Every alter gives +1 token (a skip gives one per alter passed); the tier tokens stay on top; the alter card shows "+N DNA".
- **Reason:** gene study section 6 #1/#2 (rolls were too rare). The kid sims failed a 2.4 s line (missed by most kids 7 and under) and a forced screen (~40% wanted to lift).
- **Where:**
  - Config.DNA: StarterTokens, PerAlter;
  - ActionService: GrowthSpurt, Alter, StarterDnaSeen;
  - AlterFX: the alter card line;
  - StarterPlayerScripts.StarterDnaClient (new);
  - Analytics OFFERS: StarterDna;
  - events: StarterDna_Opened, OfferShown / OfferTapped "StarterDna".
- **Checked:** compile-checked, saved v3588, no Play test (the owner tests). Genetics unlocks at GS2, so the card shows from then on.
- **Don't:** players already past GS1 get no starter gift. Don't put the card back on a timer or force the screen open.

## 2026-12-10: PERFECT REP + NEEDED MUSCLE applied (batch-3 #6, lift-fx, v3589)
- PERFECT REP: every 6-10 reps (random) a soft white kit ReadyGlow flashes on your chest for 0.8 s; a tap inside = +50% EXP for that rep, "PERFECT!" via the existing gain pop, crunch + ding. Miss costs nothing. Off in tutorial, Stamina/Strongman, auto, on PR attempts / RECORD LIFT and for 2 s after a new PR (kid sims). Anti-spam: opens only after a 0.35 s no-tap pause and never over a moment; server caps it at one x1.5 per 6 reps.
- NEEDED MUSCLE: the NEXT card's needed groups (SpurtNeeds) give x1.25 EXP on machines that train them (server + shown gain), gold double outline + "+25% NEEDED" on those stations, faint steady body glow (fill 0.93, no pulse). Fully off until the tutorial is done (kid sims).
- No new HUD piece. Not published: batch 1+2+3 ship as ONE publish.
- Lesson: Script.Source over 200k chars (MachineClient ~270k) can't be set from execute_luau; use ScriptEditorService:UpdateSourceAsync (probe ModuleScripts must be parented first).

## 10 Dec: NEXT SMALL WIN + all 3 quests = +1 DNA + streak card on the gate (batch 3 #8), saved v3591, not published
- **Decision: NEXT SMALL WIN.** The NEXT card's second line (ProgressClient `stripNeeds`) sometimes names the nearest reward, in kit gold text:
  - "12 REPS: FREE ROLL", "30 REPS: NEW PLATE", "8 REPS: QUEST DONE" or "BLIZZARD IN 2:10";
  - only the soonest, and only if it is ≤ 3 min away at the player's own measured pace (reps per reward, rep time);
  - a pick holds ≥ 20 s and its number counts down live;
  - never in the tutorial or the first 3 min of a session, and hidden while `UIBus.MomentBusy()`;
  - walking, "Needs X" wins; on a machine that trains what's needed (or with nothing needed) the small win shows; "LEGS FULL · TRAIN" always wins.
  - It lives in a new module `Shared.UI.SmallWin`.
- **Decision: all 3 quests.** Claiming all 3 daily quests also gives +1 DNA token (`DailyQuests.BonusDna`, `AddDnaTokens "Gameplay:DailyBonus"`). This applies to yesterday's leftover bonus too.
  - It shows on the same claim toast ("+1,000 coins · +1 DNA") and on the ALL 3 BONUS card.
  - It is never trainer `freeRolls`, so no FREE ROLL card opens.
- **Decision: streak card.** The login streak card also waits on `UIBus.MomentFree("Streak")`. It already waited for the tutorial, the chapter and 3 s off the machine.
- **Reason:** the batch-3 kid sims (`Calc/2026-12-10 Batch 3 kid sims.md`).
  - Small win: text only, no weight, no collisions; it gives the impatient kid a goal in view.
  - The all-3 roll as a card + toast was missed by 77% of kids aged 7 and under; as one claim line it passes.
  - Gene rework section 6 #4 asked for +1 roll a day.
  - Owner rule: no new HUD piece, nothing new in the first 3 min.
- **Where:** Shared.UI.SmallWin (new), ProgressClient (require, `SmallWin.Attach(stripNeeds)`, 2 lines before `stripTheme` in `refresh`), Config.DailyQuests, DailyService (`payLeftovers`, `claimBonus`), DailyClient ("Claimed" toast, bonus amount, streak gate). The vault copies are `Research/daily_quests_2026-12-10/patch_smallwin_allq_v1.lua` and `SmallWin.luau`. Backups are in `ServerStorage.Backup_SmallWin10Dec`.
- **Checked:** every anchor matched once, all 5 compile. Not Play-tested (owner rule).
- **Owner should test:**
  - after 3 min, on a machine for a needed group, the line under the NEXT bar counts reps down to a free roll or plate;
  - claiming all 3 quests gives +1 DNA.
- **Don't:**
  - show two small wins, or add a card or popup for it;
  - pay the all-3 roll as `freeRolls`;
  - let the small win override "LEGS FULL" or walking "Needs".

## 2026-12-10 FLEX MOMENT after a Growth Spurt / Alter + guide arrow hidden in the grow cutscene (v3593)
- **Decision:** after the grow cutscene (StatsClient) and after an Alter (ProgressClient onDone), `Shared.UI.FlexMoment` swings the camera to a 3/4 front shot (0.45 s) and the character flexes (FrontDoubleBiceps for a spurt, MostMuscular for an alter) for ~1.6 s, with the gold burst and a shutter sound. A tap skips it. It is in `UIBus.MomentGuis` (MomentBusy while it plays). It waits for StoryBusy/moments/machine/runway/tutorial for up to 4 s, else it is dropped. The tutorial guide marker (GuidePath) and Spotlight pointer hide while the "GrowthTransform" or "FlexMoment" gui is on (`UIBus.GrowMomentOn`) and come back after.
- **Reason:** owner-approved batch-3 #9. Kid sims (overstimulated + impatient): a BEFORE/AFTER height card would repeat the cutscene's height, so v1 has NO card. A card shows only with `info.look = {from,to}` once north-star's look % is exposed. `FlexMoment.OnShare` is the hook for a later SHARE button.
- **Where:** ReplicatedStorage.Shared.UI.FlexMoment (new), StatsClient, ProgressClient, UIBus, GuidePath, Spotlight.
- **Checked:** compile-checked only, not Play-tested (owner rule 10 Dec). Owner to test: GS1 in the tutorial (the arrow is gone in the cutscene and back after; the flex plays after Benny's call-out or is dropped), an Alter, a tap to skip, a phone camera.
- **Don't:**
  - add a height card (same value twice);
  - let the flex run over a story call-out or another moment;
  - gate the guide arrow on every moment (the tutorial points at buttons inside moment screens).

## 10 Dec (worker: leaderboards) Doubled board rows + no boost buy limit (v3596)
- **Decision:** (1) each world board keeps exactly ONE SurfaceGui. WorldBoardsClient `dedupe(panel, keep)` removes any other `Board` gui under the panel and any other gui in PlayerGui.WorldBoards aimed at it; rows are read only from the board's `List`; stray Row frames outside the List are removed; the 3 s safety net re-fills a panel whose Board came back. (2) `Config.Meals.MaxStack = math.huge`: every shake/meal purchase adds its full time, the FULL button never shows.
- **Reason:** owner (v3593 test): REPS (Today) and POSING WINS boards drew two row sets on top of each other. The map is clean (one panel, one gui each, checked in Edit), so it is runtime: the boards' guis move into PlayerGui to get input, and a panel that streams back in gets its server Board gui again while the moved copy still draws on the same face (10-row original + the 25-row scrolled List = two sizes, ranks 11-22 over 1-10). Owner: "remove coach dex boost limit" = the 3-purchase stack cap.
- **Where:** StarterPlayerScripts.WorldBoardsClient (guiOf, makeScroll, fill, safety loop); ReplicatedStorage.Shared.Config.Meals line 12. Backups ServerStorage.Leaderboards_Before10DecDup, Meals_Before10DecNoLimit.
- **Checked:** compile only (owner tests): Meals.CanBuy true with 10 h left; Extend/restore min() stay finite. Not touched: Economy.CoinBoostCap, Trainers.BoostCap, gains cap / MAX BOOST pill.
- **Don't:** put a board's gui back under its panel while a moved copy exists; look rows up with a recursive FindFirstChild across the whole gui.

## v3599: serpent never far above the head while lifting (10 Dec 2026)
- **Decision:** DragonAura measures the body top from the Head / ClassicHead / UpperTorso only (min with the full-body top); the rear-up peak is capped at the head top + 2.6 studs (REAR_MAX); a Crit while it already rears only extends the awake time (no re-hold at the peak).
- **Reason:** owner: "sometimes, the serpent is just so high up when i lift". The top was the highest of ALL body parts, so arms up on an overhead lift (and held items) raised the coil and the rear; the rear peak sat CLEAR 2 + 1.2 x scale + 0.6 over that; v3595's crit-continue re-held the peak on every crit, so a crit streak kept it high.
- **Where:** ReplicatedStorage.Shared.VFX.DragonAura (measureRaw, the rear upY, DragonAura.Crit).
- **Checked:** compiles; saved v3599. Not Play-tested (owner rule).
- **Don't:** measure the coil height from the arms or anything held; re-arm the rear clock while it is already rearing.

## 10 Dec late: every sold lifting VFX gets its own sounds
Decision: each paid lifting VFX gets its own themed sound set (rep hit, crit/set sting, equip); the free one keeps today's sound; the Store preview plays the sound.
Reason: owner: in Valorant the SFX is one of the main reasons people buy skins. Our VFX sell on look only.
Where: lift-vfx worker, next update. Checked: kid-sim sound rules (rep sound ≤ every 0.35 s, others' sounds quiet + range-limited). Don't: loud sounds on other players' reps.

## v3600: serpent motion pass: flat orbit + swimming body (10 Dec 2026)
- **Decision:** the coil's head path is ONE flat orbit at the neck/shoulder line (top - 0.9 x head height) with only a slow +-0.25 stud sway at 0.5 Hz; the old 2-wave height curve (+-1.5 studs over the hip-to-head span, 4x faster in a surge) and the camera-side dip are gone. The S-shape moved into the body: a travelling side-to-side wave (0.28 studs x scale, 1.5 waves per body, 0.6 Hz, 0 at the head ramping to full by 20% of the length), with each piece turned along the wave. Head: nose within +-15 deg of level, facing eased (tau 0.1 s), a slow look left/right while circling. Rear-up: one eased climb (no wave on the way), hold 0.45 -> 0.3 s, settle 1.8 -> 1.4 s.
- **Reason:** owner live: "the serpent keep turning up and down so much and also the animations arent that good". Top serpent pets/auras swim: the head leads level, the body follows the head's past path, and a wave travels down the body. Ours already did segment-follow (every piece sits on the head's path history); the up/down came from the head path itself.
- **Where:** ReplicatedStorage.Shared.VFX.DragonAura (constants ORBIT_*, WAVE_*, HEAD_*; headTarget; place()).
- **Checked:** compiles; saved v3600. Not Play-tested (owner rule). The shoulder drape (rest) is unchanged.
- **Don't:** put the S-curve back into the head's height; snap the head's facing.


## Christmas items: one home each (v3601, 10 Dec)
- **Decision:** the Christmas Pass keeps its 4 cosmetics. The rest of the game stops giving or selling them:
  - Advent day 14 (Gingerbread) became 250 canes;
  - Advent day 21 (Santa Hat) became 2 DNA + 60 canes;
  - the Shop's Santa Hat and Gingerbread moved to `Advent.Retired` (owners keep).
  - Climb step 1 (Frost Scarf) and Saturday 12 Dec (Candy Cane Aura) stay until winter-items-inv's new items land.
- **Reason:** owner: "some items in christmas rewards, climb, present, saturday are same as the ones in pass".
- **Where:** Config/Advent, AdventService buy(), AdventClient (shop share), Alters, UI, LiveEvents. Table: `Calc/2026-12-10 Xmas reward overlap.md`.
- **Don't:** list a Pass item in another source again. Retired items stay in ShopById; never delete them.

## v3602: serpent one-sided parts fixed at the mesh (10 Dec 2026)
- **Decision:** re-built the serpent meshes as v5b (`Art/NorthStarDragon/fix_backfaces.py`) and ApplyMesh'd them onto GymAssets.NorthStarDragon, keeping Size, CFrame, TextureID, colour, material and attributes. Open Cloud model asset 111991786631003 (group 33151111). Backup: ServerStorage.Backups.NorthStarDragon_v5_onesided.
- **Reason:** owner: "some parts only show one sided and not double sided in north star serpent". The backface gate (6-angle render, back faces magenta, `gate/backface/v5_sheet.png`) showed Seg01-Seg04 fully INSIDE OUT (the neck/upper body; you saw the far inner wall), the dorsal spike shells half-flipped (Seg02, 05, 06, 09, 10, 11), open side frills on every segment, 14 open head shells (whiskers / mane plates), 2 open Head_Glow whisker tips and 4 zero-thickness head plates. MeshPart.DoubleSided is not scriptable, so the mesh itself was fixed.
- **Where:** `Art/NorthStarDragon/check_backfaces.py`, `render_backfaces.py`, `fix_backfaces.py`, `mesh/NorthStarDragon_v5b.glb`, after: `gate/backface/v5b_sheet.png` (0 inside-out / open shells; a few pixels of magenta left).
- **Checked:** sizes identical to the live parts; no other MeshPart used the old ids; the Polaris Compass glb passes the same check (0/0). Saved v3602. Not Play-tested (owner rule).
- **Don't:** ship a glb without running check_backfaces.py on the exported file.

## 10 Dec 2026: new Saturday + Climb items (FAIRY LIGHTS aura, BLIZZARD BOARD)
- **Decision:** Advent.Saturday[1] = FairyLightsAura (Epic, 800 canes, +5% EXP, tier 3, look "fairy_lights": four Blender C9 bulbs orbiting as AuraCharms BulbRed/Green/Gold/White, evergreen + gold light-string ribbons, red/green/gold/white sparks). Advent.Climb[1] = BlizzardBoard (Epic, 400 canes, +4% EXP, Seasonal `back = true`, Accessory ReplicatedStorage.XmasItems.BlizzardBoard on BodyBackAttachment). Candy Cane Aura and Frost Scarf moved to Advent.Retired (Christmas Pass keeps them).
- **Reason:** founder: 4 Pass items were also sold elsewhere; the Pass keeps them, so both buy slots needed NEW items that look like nothing we have (study: `Research/2026-12-10 New Christmas cosmetics study.md`). Warm multicolour lights can't be mistaken for Candy Cane (red/white), Blizzard / Absolute Zero (ice) or North Star (gold star). A back item never fights the Crown or Santa Hat.
- **Where:** `Art/FairyLights/` (build_bulbs.py, FairyBulb.glb = model 98993100936714, IoU 0.946, 5.2k tris), `Art/BlizzardBoard/` (build_board.py, BlizzardBoard.glb = model 76188039527718, 10k tris, smooth worn item), card + icon: `Art/AuraPortraits/fairy_capture.py` (card 123363983388064, icon 80538989875036), board card 117094709749229. Code: AdventService + FrostTitanArmour treat `back` like `neck` (stacks with head items).
- **Checked:** every touched script compiles; fresh-require of Auras / Advent / Seasonal / AuraPrestige ok; the board's 9 parts sit where Blender put them (the glTF import turned the model 180° about Y, so its BodyBackAttachment is turned back). Saved v3604. Not Play-tested (owner rule).
- **Don't:** take an aura card screenshot as a worker: build it from the approved raw6 captures like fairy_capture.py. Don't give a back item `neck`; use `back`.
- **Update (10 Dec, founder):** the bulb was 5.2k tris and smooth; aura charms are PROPS, so the low-poly rule applies, and many bulbs times many players is lag. It is now a faceted 270-tri bulb (8-sided glass, 6-sided core, staggered rings, flat shaded; IoU 0.912; model 138670981935328). The board stays smooth because it is a worn item (owner, 6 Dec), but is cut from 10,048 to 2,530 tris (model 122291894916298). Both glbs pass `Art/NorthStarDragon/check_backfaces.py` (0 flagged). Saved v3606. **Don't:** build a charm smooth or over 300 tris; upload a glb without the backface check.

## 10 Dec 2026: v3607 North Star Polaris Compass replaces the 2 spinning stars (worker north-star)
- **Decision:** the North Star back piece is the Polaris Compass (Blender mesh, asset 111077248736863 -> GymAssets.PolarisCompass, normalised: star at the origin, front gem = -Z) built by the new module Shared.VFX.PolarisCompass, called from NorthStarFX v6. Star A / Star B (the sprite stars), their trails, their light and the collide burst are no longer built (the code stays as a fallback when the compass is missing). NorthStarFX:Burst() fires the compass unleash.
  - **Placement:** the compass sits 1.9 studs off the back and 0.4 below the shoulder line. Ring B is thinner (band 0.80-0.95, depth 0.22) and sits 0.3 studs behind the star.
  - **Layers:** a glow card (brighter at idle), a top-ray glint, ray-tip trails while lifting, wisps round ring A, and 4-point dust (texture 109841205107860).
  - **Unleash** (every 2.5 s while lifting): a flash and a streak (110206968658556), a shockwave of 2.2x, and shards flying 1.8 studs.
  - **Crit:** a halo at 60% see-through, a ring of 2.5x gone in 0.3 s, and a floor sigil.
  - **Serpent:** a crit wisp spirals up the body, and the roar burst comes through the DragonAura.OnRoar hook.
- **Reason:** the founder approved the Blade Ball mock (vfx_v2/02 Blade Ball study.md). The owner asked for "vfx like blade ball skins".
- **Where:** ReplicatedStorage.Shared.VFX.PolarisCompass and NorthStarFX; GymAssets.PolarisCompass; vault Art/NorthStar/vfx_v2 (build_polaris.py, PolarisCompass.luau, tex/).
- **Checked:**
  - Both modules compile.
  - A static Edit build on a rig put the compass behind the back, ring B behind the star and the gem facing out.
  - Not Play-tested (the owner tests).
- **Don't:**
  - Don't add SurfaceAppearance to the compass.
  - Don't put the 2 sprite stars back.
  - Don't move the compass closer than 1.9 studs: the serpent crossed the star's face.
  - Others get 40% particles; low graphics halves the particles and drops the wisps.

## 10 Dec 2026: North Star gauntlet VFX v3 (Blade Ball style) in game, v3609
- **Decision:** the gauntlets get mesh VFX layers: core + halo + knuckle seam, wrist wisps, one gold>white trail, lens-star sparkles, a small rep hit, an unleash burst on the serpent's 2.5 s beat, and a crit burst (gold ring 2.5x + red blades) fired on the same frame as the aura's crit.
- **Reason:** founder asked for "like Blade Ball skins" in north-star's colours; numbers from north-star's `02 Blade Ball study` so the gauntlets, aura and serpent read as one set.
- **Where:** `ReplicatedStorage.Shared.VFX.GauntletFX` (source `Art/NorthStarGauntlets/v3fx/GauntletFX_v3.luau`), templates `GymAssets.NSGauntletFX_R/_L`, MachineClient crit line (~4035). Backup `ServerStorage.Backups.GauntletFX_v2`.
- **Checked:** check_backfaces clean on both glbs (flat pieces are 0.02 closed shells), module + MachineClient compile, saved v3609. NOT Play-tested.
- **Don't:** add rings to other players' plain reps or raise the flash cap above 3/s; per-rep ring stays small (0.6 > 1.1, founder).


## 2026-12-10: Lift kit SOUNDS (owner-approved, lift-fx, v3611)
- **Decision:** a limited aura's lift kit has its own sounds (our own synth): a soft rep layer under the clank (yours only, at most every 0.35 s), a sting that replaces BigRep on a CRITICAL and SetComplete (at 80%) on a set end (one per 1.5 s), and an equip sound (you put the aura on; LiftKitEquipClient, not on join). Others hear only the sting, 3D, volume 0.13, 40 studs, through Shared.Audio (its others cap and "Other Players' Sounds" setting). The Store (LimitedShop) plays equip + rep + sting once when you pick the aura; the North Star stand stays silent. Kits without sounds keep today's sounds. North Star + ABSOLUTE ZERO now; others when their limited is scheduled.
- **Reason:** owner: "in valorant, one of the reason people buy skins is for the sfx"; study `Art/LiftVFX/sfx/00 study.md` (base skin = base sound, store preview sells, others' skin sounds are the noise problem). Owner listened: "sure good sound".
- **Where:** Config.Sounds LiftKit<Kit>Rep/Sting/StingFar/Equip (ids `Art/LiftVFX/sfx/ids.json`), Config.LiftFX.Sfx + SfxRepGap/SfxStingGap, Shared.VFX.LiftFX (kitSound, LiftFX.Sting, Preview withSound), MachineClient (4 lines), Shared.UI.LimitedShop (sfxOnce), StarterPlayerScripts.LiftKitEquipClient. Patch: `Art/LiftVFX/sfx/patch_sfx.luau`; backups ServerStorage.LiftSfx_Before10Dec. Vault AbsoluteZeroKit drops its own tink/shatter (no doubles when installed).
- **Don't:** play a kit sound on every rep for others, or loop the Store sound with the preview beat.

## 10 Dec late: held features, owner picks
Decision: build Gift Lift full event (intro, meter, result, LIFT button fix, path to pad), set summary card, upgradeable bars (design first), loading silhouette. Dropped: guide path (the guide arrow exists), what's-new popup (one more popup on join). Still held: star pedestal, full rank title ladder, rewarded ads, cash-buyable pass, hero pass cards.
Reason: owner: "we just need gift lift intro, set summary, upgradeable bars, loading silhouette".
Where: loading-screen → progress-bars → great-xmas-event → plates-too-heavy (bars after design OK, sets READY).

- 2026-12-10: loading silhouette (v3612). Owner approved showing the player's avatar on the loading screen. It sits right side, above the %. A dark silhouette fills with colour and grows as the bar fills. Shows only once its rbxthumb picture is loaded, so it never slows the load. Goes with the picture at revealWorld. Backup: ServerStorage.LoadingScreen_BeforeSilhouette10Dec. Study: Research/2026-12-10 Loading silhouette study.md (no confirmed top-game example found).

## 10 Dec: SET SUMMARY (owner-approved), saved v3613, not published
- **Decision:** the existing set-done line (every 10 reps, beside REP) becomes a small kit card (`hud_box`) for 2.4 s plus a 0.7 s fade, in the same spot:
  - "+12 CHEST" big;
  - "10 REPS · +1 CM TALLER" small;
  - "NEW PR! 135 LB" in gold, only when the set had a PR and the PR banner isn't on screen.
  - It shows only when `UIBus.MomentFree("SetSummary", true)`, and holds the gate while up. On a PR attempt, flex, Growth Spurt or popup nothing is added.
  - Tutorial and Auto Train keep the old one line.
- **Reason:**
  - **Study:** no gym game puts a centre card at set end. Power Lifters summarises on leaving with gains first; Silver's Gym uses one line.
  - **Kid sim** (`Calc/setsummary_kidsim.py`):
    - the old 1.5 s line was read by 14% of kids; the card is read by 89%;
    - overload 4.3 → 3.6 s per 100 set ends; never on a moment.
    - A naive 3-line card with the title first was read by 0% and repeated the PR banner's value.
- **Where:** MachineClient only: `POPUP.SetSummary` (after showPersonalRecord), the set-done call site, `current.setPR` (set in the result handler, cleared in the new-set block). No new top-level local (199/200). Study note: `2026-12-10 GYM ARC - Set summary (study + plan).md`. Backup: `ServerStorage.Backup_SetSummary10Dec`.
- **Checked:** the 4 anchors matched once, it compiles, the definition comes before its use. Not Play-tested (owner rule).
- **Don't:**
  - put a title line ("SET DONE") first;
  - show the PR line while the PR banner is up;
  - show it on top of a moment;
  - add a top-level local to MachineClient.


## Gift Lift full event (v3614, 10 Dec)
- **Decision:** checked items 1-5 against the code. 2-5 were already in since v3490:
  - (2) a meter + timer panel only while the event runs;
  - (3) LIFT! clear of GO TO and the hotbar, and screen taps count;
  - (4) a result + payout toast with sound;
  - (5) the gold beam + guide path.
- **Added:** (1) a FLY-OVER INTRO when a round opens:
  - 6 s, Cine letterbox + warm grade, 3 shots (the yard from high, the pad + beam, the present close);
  - captions "GIANT GIFT!" / "STAND HERE!" / "TAP TOGETHER!", tap anywhere to skip;
  - ONCE a session, through the moment gate. Not in the tutorial or the quiet start, not when seated or already within 40 studs.
- **Also added:** the countdown card waits for the intro, the meter hides when the present bursts, and the result toast comes 0.8 s after the burst flash.
- **Reason:** owner approved the full event; overstimulated-kid sim (`Calc/giftlift_overstim_sim.py`):
  - intro every round: 11 s of overload per 30 min, 40% of 7-year-olds miss a key line;
  - this version: 0.4 s and 6%.
- **Where:** MegaLiftClient. Patch copy: `Art/WinterLegend/giftlift_event/intro_patch.lua`.
- **Checked:** compile only. The owner should check the camera shots frame the yard, pad and present well.
- **Don't:** play the intro every round, or add new captions longer than 2-3 words.

## 10 Dec late: upgradeable bars = weight limit + bend (owner)
Decision: each bar has a max weight (Power Lifters style), bends visibly as the load nears it, and refuses a plate past it (creak + strain look + 'GET A STRONGER BAR' → Plate Shop). Never destroys an owned bar/plate. Bars also give a small rep speed so they help the moment you buy. Ladder: Iron ~10-15 min, Titanium ~45 min, Ember ~2 h, Frost Prism ~5 h.
Reason: owner: "the bar will take long to progress on", "add the bar bending effect like powerlifters. make bars handle only a specific amount of weight ... or it breaks". Replaces the earlier 'no gate' and '+1 plate slot' calls.
Where: plates-too-heavy, lock chain #4. Don't: a real break that removes an owned item.

## 10 Dec: UPGRADEABLE BARS part 1 = rep speed + shop + look (plates-too-heavy, v3615, not published)
- **Decision:** 4 coin bars on top of the free Steel bar: Iron 15K +5%, Titanium 60K +10%, Ember 150K +15%, Frost Prism 350K +20% rep speed. The best owned counts. Sold one at a time, in order, once 0 / 3 / 5 / 7 plates are owned.
- **How:** BoostService source "Bar" with `repSpeed` (multiplies with Pre-Workout like every rep speed source; there is no ceiling, so a paid boost never shrinks). MachineService's rep guard already scales with BoostService.RepSpeed; MachineClient animates from the RepSpeed attribute.
- **Where:** Config/Bars (new); DataTemplate `bar`; PlayerData.ApplyBar (on join + after a buy) / BuyBar; PumpShopService section "Bars"; PlateForgeUI BARS row (kit card under the plates, one Kit.Button); NextGoalClient PLATE SHOP card "Buy the IRON BAR: faster reps!" (only when a plate isn't next); PlateClient: the lifter's bar colours the shaft (+ material), sleeves, collars, caps (LEGEND BAR wins). Backup: ServerStorage.Bars_Before10Dec. Patch: `Patches/Bars/`.
- **Economy:** `Calc/bars_economy_nogate.py`: plates arrive between 2.8% earlier and 5.5% later than without bars.
- **Not done yet:** the 10 Dec late owner call above (weight limit + bend + refuse past the limit, faster ladder) arrived after the founder's "no gate" approval. Waiting for the founder on prices/limits before part 2.
- **Checked:** compile only. Owner should test: BARS row in the Plate Shop, buying Iron makes reps faster and the shaft dark, the card hint, Pre-Workout still stacks.

## 10 Dec late: UPGRADEABLE BARS part 2 = max load + bend + faster ladder (plates-too-heavy, v3616, READY TO PUBLISH)
- **Decision (owner via founder):** each bar has a MAX LOAD on barbells (bench/squat/deadlift/press/row and the sled machines; dumbbells and body-weight stations have none). Max = that machine's own top weight step for the heaviest plate band the bar is made for: Steel the 100s, Iron up to the 140s, Titanium the 180s, Ember the 220s, Frost Prism no limit. Examples: Squat Rack 513 / 591 / 695 / 773 / none LB; Gem Squat 1,189 / 1,423 / 1,631 / 1,839 / none.
- **Past the max:** the plate stays off, a creak (TruckCreak), the shaft flashes hot for 0.18 s, the rack line "IRON BAR MAX 591 LB · GET A STRONGER BAR" and one tap-able toast that opens the Plate Shop. Nothing ever breaks. LOAD BEST and the server (selectTier, Loadout) stop at the max too. TOO HEAVY is unchanged (strength vs bar).
- **Bend:** each side droops from its collar up to ~3.5 degrees as load / max goes to 1 (PlateClient, baked into the plate parts), and above 55% of the max it whips at the turn of each rep (MachineClient placeBar: decaying swing ~0.6 s, BarFlex attribute).
- **Prices:** 1,500 / 12,000 / 50,000 / 120,000 coins, +5/10/15/20% rep speed kept. Sold from the start, in order. Bought at ~11 / 44 / 104 / 249 min (`Calc/bars_ladder.py`). Every needed bar comes long before its plate. Cost: the 120s/140s/160s arrive +22/+30/+13% later (bar coins compete with 100K+ plates), the 200s/220s/240s -3/-7/-10% earlier.
- **Old saves:** once (data.barGrant), a save gets the bar its owned plates need, free (120/140 → Iron, 160/180 → Titanium, 200/220 → Ember, 240 → Frost).
- **Words:** BARS row "Heavier loads · reps +5%"; card "Buy the IRON BAR: heavier loads!". All in LB.
- **Where:** Config/Bars, PlayerData.ApplyBar, MachineService selectTier + Loadout, Shared/UI/PlateRack (state + change), PlateClient, MachineClient placeBar, PlateForgeUI, NextGoalClient. Backup ServerStorage.Bars2_Before10Dec. Patch `Patches/Bars/edits2.py` → `apply_bars2.luau`.
- **Checked:** compile only. Owner should test: adding a plate past the max on a squat rack with the Steel bar (creak, red line, toast opens BARS row), the droop near the max, the whip on a heavy rep, LOAD BEST stops at the max, an old save with 160s gets Titanium.
- **Don't:** destroy an owned bar or plate; show kg anywhere.

## 10 Dec late: bar names + slower ladder (plates-too-heavy, v3617, READY TO PUBLISH)
- **Decision (owner: "make the names sound tuff and realistic. also i think that progression of bar is fast now"):** GYM BAR (free, plain chrome) → POWER BAR (black zinc shaft, DiamondPlate as knurl, steel sleeves) → BLACK IRON BAR (raw black, dark sleeves) → TITAN BAR (gunmetal, brass collars) → JUGGERNAUT BAR (black shaft, gold sleeves/collars). No brands, no neon or glass. Every player text comes from Config/Bars names (BARS row, card hint, toast, "POWER BAR MAX 591 LB · GET A STRONGER BAR").
- **Prices:** 3,600 / 44,000 / 110,000 / 320,000 coins (speed +5/10/15/20% kept). Bought at ~20 / 90 / 242 / 602 min (`Calc/bars_ladder_v2_results.txt`). Each needed bar comes long before its plate (Power 20 min vs the 120s at 172; Black Iron 90 vs the 160s at 446; Titan 242 vs the 200s at 984; Juggernaut 602 vs the 240s at 1,742). Plates arrive -5% to +30% later; nothing is faster overall, so the speeds stay.
- **Where:** Config/Bars only (ids Iron/Titanium/Ember/Frost kept so saves and buy ids don't change). Backup ServerStorage.BarsNames_Before10Dec.
- **Checked:** compile only.

- **14 Dec (body-blender):** bodies start as the exact default R15 Blocky and grow by smooth displacement fields on the box surface (v8), not stuck-on muscle hulls (Silver's Gym blob flaw, owner) and not an organic loft (lost the Blocky identity). Joint ends stay flat. Proposed one-focus sentence: Lift -> Blocky avatar grows smoothly -> beat the next giant. See [[2026-12-14 GYM ARC - Silver's Gym body study + smooth Blocky growth + one focus]].


## 14 Dec: whole-game GUI = the calm charcoal HUD look (v3771)
- **Decision:** every window and card uses the v3767 HUD's calm charcoal (#1C1F22 / #24282B, warm #D5CCC0 hairline), set once in Theme.Surfaces / Theme.Colors; quiet buttons warm slate, no CTA shine streak, slower pulse; GlassClient no longer makes frames see-through glass; Kit.Calm normalises each window on open; a lone tab is hidden.
- **Reason:** owner: some GUIs good, some complicated and bad; wants all consistent and calmer. The HUD was done first by Codex.
- **Where:** Shared.UI.Theme, Shared.UI.Kit (Kit.Calm, Kit.Modal), StarterPlayerScripts.GlassClient (CALM), StarterPlayerScripts.CalmScreensClient.
- **Checked:** compile + Edit-mode runs of SetPiece/Button/Kit.Calm on test frames. Not Play-tested (owner rule).
- **Don't:** bring back glass rims, cyan quiet buttons or thick 3 px frame rims on windows; big moments (ceremonies, reveals) are exempt; opt a frame out with KeepLook = true, a window with spec.keepLook.

- **14 Dec 2026 - Plates are 45 then 100.** Owner: "keep it being 45 then 100". The free set is 45s + 35/25/10/5 change plates; no 55/65/75 main plates on any machine; the next main plate is the 100 LB tier. Where: PlateTiers.Main/StandardStack, Machines._No557565.

## 14 Dec: the map is ONE style, matched to the UI (map-one-style, v3784)
- **Decision:** every gym shell uses one palette: light grey wall panels #C3C6CB, charcoal steel #24282B, near-black ceiling #17191C, dark rubber floor #2F3338, black trims #1C1F22, ONE red neon accent #E8283C (wall lines, window-base lines, floor strips) and matte red #C42332 outlines round every station. White ceiling light strips stay white. One colour grade for every gym (Config/GymLighting.Look: tint #F8F9FC, contrast 0.10, saturation 0.08); GymMoodClient keeps only each gym's brightness.
- **Reason:** owner: "we gotta work on changing our map to one style too so that it actually fits our game". Each gym had its own palette (grey concrete, navy+gold, red brick, violet cave, wood+gold) and its own grade. Silver's Gym (white panels, black ceiling, red neon lines) shares one palette between map and UI; ours now uses the UI's charcoal + red.
- **Where:** ServerStorage.Tools.MapStyle14Dec (All / Apply / AccentLines / MatOutlines / MatBorders / UndoAll; old looks in attributes MS_Color / MS_Mat on 1,198 parts); ReplicatedStorage.Shared.Config.GymLighting (Look); StarterPlayerScripts.GymMoodClient (colour neutral). Backups: ServerStorage.Backup_MapStyle14Dec (GymMoodClient, GymLighting, LightingSnapshot attribute). Guide: [[2026-12-14 GYM ARC - Map style guide (one style)]].
- **Checked:** Edit-mode shots of Starter, Pro, Powerlifting, Golden Era, Gem Mine, Members, VIP (Screenshots/map_style_2026-12-14); all 3 changed scripts compile. Not Play-tested (owner rule): the runtime grade and phone look are unchecked.
- **Don't:** recolour white ceiling neon to warm white (neon lights the room: the Pro Gym went brown); add cyan / violet / gold neon lines; recolour crystals, machines, plates or Christmas decor with the shell tool.

## 14 Dec: map style part 2 = graphics 1 fixes + leftovers (map-one-style, v3786)
- **Decision:** floor #2F3338 -> #6E737A; 22 rubber-crumb zone mats -> plain Rubber #4E545B; Powerlifting front facade brick -> dark charcoal brick #3E4247; 96 navy sign/desk/screen panels -> charcoal #1C1F22 + red outline, gold sign frames -> charcoal metal; VIP machines pale blue -> white #E6E8EB, navy platforms/pads -> charcoal.
- **Reason:** owner: "do the ones not done if needed for a better experience, also check graphics 1 because thats where most players play on". At Level01 with the LowGraphicsLights cut and each gym's runtime exposure, the dark floor and the crumb mats went black and black machines vanished. The brick wall (owner shot) and navy/gold signs and pale-blue VIP racks broke the one style.
- **Where:** ServerStorage.Tools.MapStyle14Dec (PAL.floor, CrumbMats, PowerFacade, Signs, VipMachines, All2, UndoSigns). Shots Screenshots/map_style_2026-12-14/g1_*.
- **Checked:** Edit captures at EditQualityLevel 1 with light brightness x0.15/x0.4 and runtime exposure/fill, all restored after (776 lights, quality back to 21). Not Play-tested on a real phone.
- **Don't:** judge a map colour only at max graphics; use dark MaterialVariants (GA_RubberCrumb) on big floor areas under black machines. Pro yellow foot plates and town exteriors kept on purpose.

## 14 Dec: map style part 3 = every wall one tone (map-one-style, v3787)
- **Decision:** every wall surface a player sees in a gym = #C3C6CB Concrete, no MaterialVariant. Fixed: Pro GlassWall headers/piers + Windows.ProPanelTop (#68727B), Starter/VIP GlassWall + Starter Xmas.Windows wall units (#908C82/#68727B), Members/Starter Entrance walls, Town.GymFront fronts (cream -> wall tone, terracotta parapet + gold trims -> charcoal), Golden Era exterior ornaments -> charcoal #3E4247, street sign plates navy -> charcoal + red edge.
- **Reason:** owner showed 4 shots: "do u not see the wall color differences, that is what i was showing". Part 1 only styled folders named Shell/Makeover; walls living in GlassWall, Windows, Xmas, Entrance and GymFront kept their old tones, and leftover MaterialVariants gave the same colour different textures.
- **Where:** ServerStorage.Tools.MapStyle14Dec.WallSweep / All3 (old values in MS_Color / MS_Mat / MS_MV).
- **Checked:** raycast scan from inside every gym (6 heights, every 2 deg, 5 origins) lists no wall in an old tone; Edit shots of the owner's views (Screenshots/map_style_2026-12-14/walls_*). Not Play-tested.
- **Don't:** pick map parts to restyle by folder name only; check by raycast what the player actually sees.
- Owner, 14 Dec: "we can change entire map too btw, im reworking the entire game".

## 14 Dec: map style part 4 = the town is one city (map-one-style, v3788)
- **Decision:** town facades/pavers/props/backdrops use a small city set from the gym palette: light `#C3C6CB`, mid `#8A8F96`, slate `#4A4F56`, charcoal `#3E4247`, oxblood brick `#6B2A2E`, grey pavers `#A3A8AE`/`#7E838A`, props charcoal, awnings red, neon red. Hall of Fame (white+gold landmark), Beach, Gem Mine, wood, greenery and Xmas kept.
- **Reason:** owner: "we can change entire map too btw, im reworking the entire game", then "Yes, do the town". The pastel cartoon town did not match the charcoal/red gyms and UI.
- **Where:** ServerStorage.Tools.MapStyle14Dec.Town / All4 (undo via MS_Color / MS_Mat, `UndoAll()`).
- **Checked:** Edit shots overview/street/plaza/court/pump shop/skate park + graphics 1. Not Play-tested.

## 14 Dec: map style part 5 = beach + Gem Mine (map-one-style, v3789)
- **Decision:** Beach Gym floors grey plain Rubber (no crumb), shades red + light, beach props red/light/charcoal; Gem Mine brown dirt -> slate grey. Sand, water, palms, wood, crystals kept.
- **Reason:** owner: "the beach and gem mine too". The pastel floors also went black at graphics 1 (crumb variant).
- **Where:** MapStyle14Dec.BeachGem / All5 (undo: MS_Color / MS_Mat / MS_MV).
- **Checked:** Edit shots + graphics 1. Not Play-tested.

- 2026-12-14 Bodies: final-stage giant is built to a ChatGPT paintover of our own render (Silver's Gym Mammoth/Silver benchmark): overlapping muscle eggs, top-heavy, warm skin, real AO shadows. Big side-by-side masses (v7) rejected by the owner.

## 14 Dec: one main gym, step 1 = main-floor machines scale to the player (one-main-gym, v3790)
- **Decision:** Starter/Pro/Powerlifting machines become the player's best open copy (same pose) and pay their best open gym's boost; the club gyms keep their +10/20% on top; the Gem Mine keeps its extra weights; gym locks kept. A `GymMinute` analytics event logs where training minutes go.
- **Reason:** owner: "is having too many gyms ruining our game? ... all of them train together". At 4-11 CCU over ~9 training places, rooms are empty; strong players left the Starter floor for their newest gym. Study: [[2026-12-14 GYM ARC - One gym or many (study)]].
- **Next steps (not done):** spawn + meet + boards in the main building; open the walls between Starter/Pro/Powerlifting; Golden Era/Gem Mine as wings; Beach/Yard as event spaces. After the Christmas ad push for the map moves.

## 14 Dec: one main gym, step 2 = the meet is server-wide on the whole main floor (one-main-gym, v3791)
- **Decision:** the 10-minute Powerlifting meet is announced to every player and pays +20% on every Starter/Pro/Powerlifting machine, not only the platform. Spawn and leaderboards were already in the main building, so they were kept.
- **Reason:** owner: "do step 2 too" (study [[2026-12-14 GYM ARC - One gym or many (study)]]): a regular moment that pulls the whole server onto one floor.
- **Where:** PowerliftingService.tellAll / ExpBonus, PowerliftingClient texts.

## 14 Dec: one main gym, step 3 = the walls are open, rooms walk-in, machines locked (one-main-gym, v3792)
- **Decision:** Starter and Pro share an open 65-stud band. Starter and Powerlifting join through doorways and a covered crossing. Locked players may walk in (no teleport); only the machines stay locked. Keep the hall breathable: wide openings, clear doorways.
- **Reason:** owner: "do step 3 too" and "remember people want breathable space"; study [[2026-12-14 GYM ARC - One gym or many (study)]].
- **Where:** ProGym.GlassWall (parts removed), Gym.MainHallLink, ProGymService/PowerliftingService check(), GymMoodClient crossing box.

## 14 Dec: hall-sized openings; direction is ONE big gym (v3794)
- Doorways between gyms must be hall-sized (the 8-wide ones were rejected). Owner: "why connect all gyms ... in silvers gym its just one big gym": the target is one big gym, not linked rooms. 234 machines in 9 gyms were mostly duplicates. Plan in [[2026-12-14 GYM ARC - One gym or many (study)]].
- 2026-12-14 Bodies: one ladder GS0 (exact Blocky) -> GS25 (approved giant) from the same muscle eggs; height 5.18 -> 9.17 studs with the head kept Blocky size; muscles grow out of the body as domes, never pop on.

## 14 Dec: ONE BIG GYM: Starter + Pro are one hall, machines grouped by type, all open (v3796)
- **Decision:** remove the Starter/Pro divider. Lay the machines out in zones by type (power west, benches/legs/pull-ups middle, cables east, cardio at the windows). Every main-floor machine is open from the start and scales to the player. The hall is named "GYM ARC".
- **Reason:** owner: "in silvers gym its just one big gym and our one looks like 5 small gyms combined together" -> "Yes, build it".
- **Open:** the story still sells a "Pro Gym" at Growth Spurt 3 (Dante chapter, guide, rewards): reword it as a Pro weights level.
- 2026-12-14 Bodies R15: each growth stage = its own R15 rig (15 MeshParts, SurfaceAppearance per stage, Motor6Ds at the stage's joints) under ReplicatedStorage.BodyStagesR15; arms hang in the Roblox rest pose, giants 14 deg out so the arms clear the lats. Not wired into MuscleRig yet (per-muscle growth needs its own design).
- 2026-12-14 Bodies R15 in Studio: 26 stage rigs built in ReplicatedStorage.BodyStagesR15 (saved v3798, not published). Glbs are exported unturned because Studio's glb importer turns the scene 180 deg about Y itself.
- 2026-12-14 Players wear the growth-stage rigs (StageBodyClient, client-side overlay + client Motor6D joints; server body untouched; Config.Body.StageRigs switch). Stage = drawn look journey (MuscleG mean), height = the game's own height.
- 2026-12-14 Stage bodies v2: outfits are fabric layers (the stage piece's own mesh, padded, flat colour) instead of 2D shirt images (the Blender UVs don't match Roblox's shirt template); training = PumpGlow on the stage pieces + tint/pulse for others.
- 2026-12-14 Players are on the default Blocky R15 body under the stage rigs (owner). Character joints are AnimationConstraints now (avatar joint upgrade): body code must handle them as well as Motor6Ds. Skins (no alters) = SkinStages templates cloned onto the stage pieces.
- 2026-12-14 Owner saw the stage overlay break his character: players are plain Roblox Blocky R15 parts, no stage meshes on top (Body.StageOverlay = false; flip to true to bring them back).
- 2026-12-14 No body stretching on Blocky players: no per-part widening; the whole body scales evenly with height.
- 2026-12-14 Trainers use the Blocky R15 body like players (outfit = torso/leg colours); heads scale with height on Blocky bodies.
- 2026-12-14 Every NPC is Blocky R15 too while players are; the camera distance scales with body height.
- 2026-12-14 Muscles on Blocky come from the growth-stage overlay (players, NPCs, trainers); plain Blocky stays the body underneath. Compare joint CFrames with a tolerance (AnimationConstraint attachments lose precision).
- 2026-12-14 Owner: 25 Growth Spurts (one per body stage), Body Alters removed (complex, ugly textures). Spurt size per step: see the progression replan.
- 2026-12-14 **Bosses: 9 -> 6, living NPCs in the main gym** (owner: "should we lower amount of bosses too, and also i think the bosses should be npcs that goes around gym and trains and flexes like the silver's gym bosses").
  - **Decision:** Benny GS1 x1.10, Coral GS5 x1.50, Dante GS10 x1.90, Hank GS15 x2.30, Magnus GS20 x2.70, Onyx GS25 x3.00. Each win raises one strength multiplier for every machine. Vince, Flint and Ruby are cut (their owners keep everything; Vince's gold aura -> Magnus, gem plates -> Onyx). Bosses roam their zone, do real sets with real plates, flex, rest, and keep the aisles clear. The next boss glows and beaten ones show a crown. You challenge by walking up; the boss walks with you to ONE arm-wrestle stage at the centre aisle's edge. The 9-table boss corner is dropped.
  - **Reason:** one boss every 5 Growth Spurts is a clear rhythm, and the multiplier curve still ends at x3.00. 6 NPCs fit one gym without crowding it. One fixed table reads clearest on a phone (known camera and light, people watch). Silver's Gym's big guys are the benchmark.
  - **Where:** [[2026-12-14 Progression replan]] Q2. Code later: `Story.Bullies` (6 rows, need.spurts, zone, signature), new BossRoamService, `Machines.LadderGains`.
  - **Checked:** plan only; nothing built.
  - **Don't:** put bosses in the centre aisle or on a machine a player is waiting for; bring back a row of boss tables.
- 2026-12-14 **Launch plan** (owner said yes to 5 plans): [[2026-12-14 Launch plan - test, ads, days 2-7, calendar, money]].
  - **Decision:** the owner runs one test pass (12 must-work lines, phone + PC) and then there is one publish on Tue 22 Dec, with the version live before it as the rollback. Ads run Wed 23 Dec - Sun 3 Jan ($150 creative test, then $850 on the best 3-4), behind a gate (5-min >= 45%, D1 >= 10%, no new top error) with daily stop rules (like ratio -3 pts in 2 days = pause). Drop the 2 alter creatives and add "bosses walk the gym" and "GS0 -> GS25 line-up". Days 2-7 add a daily 18:00 UTC big meet, a weekly boss rematch and a weekly board on top of the live quests and streak. A weekly update calendar runs to World 2 on Fri 19 Mar 2027. No price changes during the ads. VIP text becomes "VIP gym in every world (x1.2 on your strength)", then price tests after the ads. Never sell a boss or spurt skip.
  - **Reason:** about 250 saves are untested. The last ad peak died in 3 weeks without updates. The revenue sim gives VIP-visible +8% (p50 $228 -> $247 / 30 d). The return model points to short spurts + a visible next boss as the biggest D1/D7 levers.
  - **Where:** `Calc/revenue/replan_*.json` + `replan_sim.txt`, `Calc/retention/day2to7_kidsim.py` + `.txt`.
  - **Checked:** sims only; nothing built.
  - **Don't:** spend on an untested build; raise prices during the ad push.
- 2026-12-14 **Arm wrestling = Power Lifters style** (owner: "make the arm wrestling system like powerlifters arm wrestling").
  - **Decision:** a 30-rung ladder with every 5th rung a boss (Benny ... Onyx), and small NPC opponents in between. The card shows your arm power vs theirs and the chance to win. Each ~15 s match = tap for power + closing timing circles (PC SPACE, phone tap the circle) + a PIN ZONE (taps x0.5, perfect circle x1.5). VS PLAYER at the stage. First win = big reward, repeats small. A loss costs nothing.
  - **Reason:** the owner's reference clip (Videos/Captures 14 Dec 00-13-16, 2:30-3:07); skill + power both matter, and every match is a show at the one stage.
  - **Where:** [[2026-12-14 Progression replan]] Q2; `Research/2026-12-14 Power Lifters arm wrestling/`.
  - **Checked:** plan only.
  - **Don't:** copy their opponent names or art.
- 2026-12-14 **World 1 look = the late-night premium gym** (owner: "realistic premium experience while having fun and chill").
  - **Decision:**
    - charcoal concrete, dark oak, matte black steel and chrome, ONE warm amber/brass accent (red only on the logo);
    - warm 3000K pools of light, night city windows;
    - real counters instead of cartoon stalls;
    - Christmas tasteful only and gone on 27 Dec;
    - chill music by default.
  - **Reason:** the owner sees white/black/red/green mixed with Christmas lights and childish shops; Silver's Gym fits one place.
  - **Where:** [[2026-12-14 Progression replan]] "The look of World 1".
  - **Checked:** plan only.
  - **Don't:** bring back white walls, yellow floor lines, green zones, toy-bright plates or the red neon accent line (it replaces that part of the 14 Dec map-style guide).

- 2026-12-14 **Replan built (v3811-v3818)** and **strongest lifter statue removed** (owner: "remove strongest lifter statue").
  - **Decision:** bosses roam as gym regulars (BossRoam) and fight at ONE stage (Benny's old table by the spawn); the next boss waits at the stage on your screen. Other places stored in ServerStorage.FutureWorlds; the main gym's west doorway closed. Tutorial Beach steps auto-finish.
  - **Where:** [[Progress/2026-12-14 Replan build]].
  - **Checked:** compile only, not Play-tested.
  - **Don't:** bring the statue back without the owner; put the stored places back in World 1.

- 2026-12-14 **ONE Trainer Agency with a pool picker** (owner: "combine all the trainer agency to the hall agency and they can select which agencys to choose but dont use the name powerlifters gym and golden era gym ... no starter gym agency name").
  - **Decision:** one agency, one desk in the main gym. Its window has a picker with four pools:
    - ROOKIE (always open);
    - IRON (GS5);
    - ELITE (GS10);
    - HALL OF FAME (GS17).

    The saved ids (Starter, Powerlifting, GoldenEra, HallOfFame) stay, so saves keep working. Prices, pity and odds are unchanged. The Town Hall of Fame desk is stored.
  - **Where:**
    - Config.Trainers, TrainerService, TrainerClient (`modal.pool`), HallOfFameClient;
    - AgencyClient is off;
    - backup: ServerStorage.AgencyMerge_Before14Dec.
  - **Checked:** compile only, not Play-tested.
  - **Don't:**
    - show gym names on pools;
    - add new top-level locals to TrainerClient (it is at the 200 limit).
- 2026-12-14 **Pace retune GS7-25** (pace check).
  - **Decision:** requiredLevel 115..1512 instead of the +18 rule (65..389), so each spurt takes its Targets minutes of normal play (GS25 ~28 h).
  - **Where:** Config.GrowthSpurts; backup: ServerStorage.PaceRetune_Before14Dec.
  - **Checked:** a sim with the real gains formula + boss multipliers, calibrated on GS1-6 = 27 min.
- 2026-12-14 **New bigger Members + VIP gyms = the club wing** (owner: "for every world ... members and vip gym ... like a bigger one").
  - **Decision:** the main hall's west doorway opens into a club lobby. Members (74x45) is to the north, VIP (87x57) to the west. Both have glass fronts with brass, warm pendants, an oak (Members) or black marble + brass (VIP) look, and 12 / 19 machines. Same child names, so the locks and perks are unchanged. The old front rooms are stored.
  - **Where:** Town.MembersGym, Town.VipGym, Gym.ClubLobby, Config.Town; old rooms: ServerStorage.OldClubRooms_14Dec.
  - **Checked:** MapAudit clean; not Play-tested.
  - **Don't:** put the clubs back at the front; crowd the open strip by each door.

- 14 Dec (replan 5d, Claude on autopilot): the late-night look keeps overall exposure (owner 13 Nov: dark = sleepy) and gets its mood from a warm 3000K grade, warm light pools and a night sky inside the hall; interior Christmas = one tree + one light run, auto-removed 27 Dec 00:00 UTC by XmasInteriorEnd (the Winter Yard goes with the next update); main-hall music = chill lo-fi, Pro shares the Starter list. VIP pass text = "VIP gym in every world (x1.2 on your strength)".

- 2026-12-14 **Main hall layout = organized zones** (owner: "our layout and map is so unorganized ... u can expand the gym and change layout and anything").
  - **Decision:**
    - FREE WEIGHTS west, POWER in the middle, MACHINES east, in straight rows facing the arena;
    - cardio along the street windows;
    - a promenade aisle across the hall and a main aisle from the door to the arm-wrestle ARENA in the back hall;
    - a clear walkway to the club;
    - one dark mat with a brass edge per zone.
  - **Reason:** gym games group equipment by type in rows with clear aisles; ours had mixed mats, facings and a stage in the middle of the floor.
  - **Where:** [[Progress/2026-12-14 Main hall layout]]; Workspace.Gym.Zones; ServerStorage.Tools.Layout14Dec (Undo), ServerStorage.Layout14Dec_Stored.
  - **Checked:** MapAudit, collision sweep and pathfinding; not Play-tested.
  - **Don't:**
    - put props or stations in the main aisle, the promenade or the club walkway;
    - mix facings within a row;
    - bring back the yellow outlines or the candy canes.

- 2026-12-14 **One machine design** (owner: "keep one design only").
  - **Decision:** all stations use the Pro design: matte black, chrome, one brass accent; no PRO badges or glow strips. Club machines match the hall.
  - **Where:** [[Progress/2026-12-14 One machine design, wall hole, exterior]]; backup ServerStorage.MachineDesign_Before14Dec.
  - **Don't:** give machines per-tier colours again; rarity and tier go in the UI, not the frame.
- 2026-12-14 **Exterior = one glass storefront** (owner: "make the exterior look good too").
  - **Decision:** the whole frontage (hall + club) shares one mullion rhythm, one dark spandrel band, ONE brass line at y 18, and warm uplights. No yellow neon lines.
  - **Where:** Workspace.Gym.Exterior14; stored pieces in ServerStorage.Exterior14Dec_Stored.

- 2026-12-14 **Low graphics never darkens the gym** (owner: "almost every player ... uses graphics 1 ... looked so bad").
  - **Decision:** graphics 1-3 / phones draw almost no lamps, so the low-end look *brightens* the fill (warm 235,214,188) and the exposure (+0.33) inside the gym.
  - **Don't:** darken the fill or desaturate on low end again; judge any lighting change at graphics 1 too.
  - **Where:** [[Progress/2026-12-14 Front corner hole + graphics 1 look]]; backup ServerStorage.LowGfx_Before14Dec.

- 2026-12-14 evening **Light floors, dark machines** (owner: "i feel suffocated ... the entire gym has no lighting ... silvers gym one is really good").
  - **Replaces:** the matte black floor/walls of the late-night look. Hall floors b9b5ae, walls 6b6a67, mats 4f4d4a, ceiling 34363a; machines stay black.
  - **Why:** graphics 1 (most players) draws no lamps, so the room must read from its surfaces.
  - **Where:** [[2026-12-14 GYM ARC - Silver's Gym at graphics 1 (lighting, space)]]

## 15 Dec: map depth = ChatGPT recipe, one zone first (v3898)
- **Decision:** build the Starter half to ChatGPT's stud recipe (pillars on walls only, thick beams between light rows, brick only on the back feature wall + behind champions, mirrors, champion stage), then roll out after the owner sees it.
- **Reason:** owner "start?" on the Silver's comparison plan.
- **Rule learned:** Roblox Brick at #393B40 reads tan under warm wall washers; use ~#1B1C20.
- 15 Dec: ONE FACILITY. The gym is one building to the owner's sketch. No Pro Gym: Machines.GymUnlock.Pro = 0, everyone uses the whole gym (owner). VIP and Members stay gated rooms where they are (ChatGPT's smaller slots didn't fit them). Centre path street door -> Winter Yard stays clear; arm-wrestle arena lives in the back-left hall; North Star right of the entrance; 2 boss stages on the back hall east wall. Machine remodel comes after the layout (owner).

- 15 Dec: the owner said the facility was 'completely different from ChatGPT's' plan, so it was rebuilt to it. VIP and Members stay locked rooms (now at the back of the left wing, x -160..-45), and everything else is open to all players.

## 15 Dec: lift rank = big premium wordmark over the head; 16-rank grindy ladder (v3940)
- **Decision:** NameplateClient order: crest (top ranks), rank wordmark (biggest), gold hairline, gene line, name. Each rank gets its own built-in font and a metal / fire / ice UIGradient (Shared/UI/RankStyle). Low ranks are plain bold italic, the top ranks are logo-like. There is no plate behind the text. Ladder: 16 ranks (6 new ids between the old ones). Thresholds: GOLIATH = today's heaviest plates (~GS25), and WORLD BREAKER .. THE UNKILLABLE (5,200 .. 8,700) take MAX OUT records + Hall of Fame stars. Saves convert `liftRank.seen` by rank id (v = 2).
- **Reason:** the owner wants the Powerlifters system (rank as a big logo over the head, gene under it, tough names, grindy ranks) in Silver's premium look, not Powerlifters' candy look.
- **Where:** [[Progress/2026-12-15 Rank wordmark over the head]]; backup ServerStorage.RankWordmark_Before15Dec.
- **Checked:** every changed script compiles; all 16 ranks seen in Edit on cloned NPCs at 7 / 14 / 30 studs (PC); not Play-tested; phone size not emulated.
- **Don't:** put a Frame / pill / badge behind the wordmark; use candy colours or Bangers / LuckiestGuy on the mid or top ranks; read `liftRank.seen` as an index without `LiftRanks.SeenOf`.

## Rank wordmarks as ChatGPT images (15 Dec, v3955)
- **Decision:** HEAVY HITTER to THE UNKILLABLE are drawn ChatGPT wordmarks (Shared.UI.Wordmark.Art.rank). UNTRAINED to LIFTER stay as RankStyle font text.
- **Reason:** owner: "in both silver gym and powerlifters, they use chatgpt for their rank fonts". Low ranks stay plain, so the art marks progress.
- **Where:** Wordmark (Ready/OnReady), NameplateClient, LiftRankClient, GoalBoardsClient.
- **Checked:** compiles in Edit; every one of the 11 names maps to art. Not Play-tested.
- **Don't:** hide the letters before the picture has loaded (a blank rank if moderation is slow or rejects it); add the crest, glow or shine over the picture.

## Money v2: chores + quests, no rep cash (15 Dec, v3958)
- **Decision:** reps pay no coins (`Economy.RepCoins=false`). Coins come from chores (ChoreService), 4 daily quests one per slot (flat coins + a boost item), arm wins and events. Flat prices, all cash items in Coach Dex, coin packs fixed amounts, gene roll max 10 a week.
- **Reason:** owner: "in their game, u dont get money from lifting and instead u get money from cleaning puddles, collecting trash and doing quests" + "their shop is so simple". Rep cash plus stage scaling had inflated saves to 100B coins; packs scaled with an inflatable `coinRate`.
- **Where:** Config.Economy (RepCoins, Chores), MachineService, ChoreService + ServerStorage.ChoreProps, Config.DailyQuests (Slots), DailyService, DailyClient, RetentionClient, Config.PumpShop/Bars/PlateTiers/DNA/Monetization, ActionService (DNA cap), Main. Backups ServerStorage.Money_Before15Dec. [[Progress/2026-12-15 Money system audit]], Calc/money_v2_pacing.py.
- **Checked:** every changed script compiles in Edit; quest picks give 4 slots with the right pay. Not Play-tested (chore spawning, prompts, toasts unseen).
- **Don't:** turn rep coins back on or scale quest pay with stage (inflation returns); make coin packs depend on a rate again; spawn chores on walkways or let the client say what it cleaned.

## Money v2 part 2: PRs, MOST WINS, quest giver, clean moment (15 Dec, v3984)
- **Decision:** PrRewards.OnPR pays 500 for the first PR, then 250 a PR (max 10 a day), x coin boost, and moves a "Set a new PR" quest (hidden until DailyQuests.PrLive = true). ArmDailyPrizes pays the day's top 10 FAIR arm wins (20K / 12K / 8K / 4K) after midnight UTC from a per-day OrderedDataStore. Riley (Workspace.NPCs.Riley, tag Legend, KitPrompt "Daily Quests") opens the quest window. Cleaning: Pose "ChoreBend" while holding + a client pop. Heavy plates 300-1,000 LB cost 210K / 290K / 400K / 560K / 780K.
- **Reason:** owner via replan: main income = quests, PRs, arm wins, events; cleaning a real side earner; "pay for PRs and milestones, not reps". Arm-ladder: unfair wins (rung 1 rematches, one weak friend) would let farmers take MOST WINS.
- **Where:** PrRewards, ArmDailyPrizes, ChoreFxClient (new), PoseData, ChoreService, DailyQuests, DailyService, DailyClient, PlateTiers, ArmWrestleService (1 line, fair flag, arm-ladder OK), Main. Backups ServerStorage.Money_Part2_Before15Dec.
- **Checked:** all 11 scripts compile in Edit; quest picks; MapAudit clean for Riley. Not Play-tested (pose look, pop, prize payout, DataStore unseen).
- **Don't:** pay PR coins anywhere else (call PrRewards.OnPR once per PR); count unfair wins for MOST WINS; give Coach Dex a second prompt (owner: one prompt).
- **Money v2 (15 Dec, unlock-pacing with money-system, v3995):** first bar (POWER BAR, Bars.List[1]) costs 600 (was 2,500) so the first upgrade lands at about 5 minutes; later bars unchanged.

## Unlock pacing: one feature at a time, first 10 minutes (15 Dec, v3995)
- **Decision:** early Growth Spurts at LVL 8 / 13 / 26 / 38 / 49 / 60 (were 9/20/31/34/41/47; GS7+ and heights untouched). Early stamina cheaper (x0.35 refill 6 s to GS2, x0.6/8 s to GS4, x0.8 to GS6). Features unlock by spurt through Config.Guides locks: GS1 poses + arm wrestling, GS2 items + gear, GS3 trainers, GS4 daily quests, GS5 crew, GS6 events, GS7 genetics + auras + supplements, GS9 PvP + advanced gear. Locked = hidden (menu tiles, top pills via UIBus.SetHudShown, world prompts locally, goal and event cards), then ONE LOADLINE "New · X unlocked" banner. Saves started before 16 Dec 2026 00:00 UTC (Guides.NewRulesFrom) keep the old rules (`legacy`). No paid offer in the first 10 min of playtime (Onboarding.NoOffersFirstSeconds 600, LiftBoost 600 s, side card 10 min); the Store button always works. The goal card shows the next arm-ladder opponent after GS2.
- **Reason:** ChatGPT mechanics review "simplify for kids on phones", owner OK 15 Dec: "ok sure do it all except for cutting genes". Kid sim (Calc/unlock_pacing_kidsim.py): stay at 10 min 8% -> 47%, mean 6.1 -> 9.3 min. GS2 at 13 beat the plain unlock version at 7 min (76% vs 42%).
- **Where:** Config.GrowthSpurts, Stamina, Guides (Locks/TabLocks, legacy, Grandfathered, Met always/legacy), Progression (lock labels), Onboarding, Monetization, Bars; UIBus (FeatureLocked, CalmOffers); new StarterPlayerScripts.UnlockGateClient; small hooks in NextGoalClient, DailyClient, LiveEventClient, MegaLiftClient, BlizzardClient, AdventClient, ChapterTipsClient, ProfileClient. Backup ServerStorage.UnlockPacing_Before15Dec. [[Progress/2026-12-15 Unlock pacing (ChatGPT simplify plan)]]
- **Checked:** all scripts compile in Edit; the lock table on fake new saves (GS0-9) and old saves (GS0/2/3) opens what's planned. Not Play-tested (banner look, prompts hidden, pills hidden).
- **Don't:** gate by playtime alone (spurts are the milestones); drop the `legacy` rules (old players would lose features); show a store popup before 10 min; add a second unlock toast (GuideClient plays the sound, UnlockGateClient the banner); cut genetics (owner).

## Extra daily quests for long sessions (15 Dec, v3997)
- **Decision:** after the daily bonus, every 20 min (DailyQuests.ExtraEvery) the oldest claimed row is replaced by a new EXTRA quest (entry.extra), max 8 a day; extras pay 50% coins (ExtraShare) and no boost item.
- **Reason:** unlock-pacing's layered-goal sim: 3 h/day players used up the 4 daily quests and had ~2 h dead stretches by day 14. Half pay keeps the money curve (Calc/money_v2_pacing.py) close for grinders.
- **Where:** Config.DailyQuests (ExtraEvery/ExtraMax/ExtraShare, CoinsFor(quest, spurts, entry), TextOf), DailyService (Start loop, claim, payLeftovers, claimBonus), DailyClient (row amount). Backup ServerStorage.Money_Part3_Before15Dec.
- **Checked:** compiles in Edit; extra LiftTotal shows 2,500 and no item. Not Play-tested.
- **Don't:** give extras full pay or items (doubles grinder income); spawn extras before the daily bonus.

## Monetization review applied (15 Dec, after v4008, money-system)
- **Decision:** ChatGPT monetization review, owner approved except two points. Aura roll products stay (the odds ladder with % is already shown before buying, and Monetization.Allowed gates it). DNA tokens stay on sale (they are earnable: daily bonus + Coach Dex Genes tab). Applied:
  - **Retired (off sale):** Lucky Auras, VIP 24h deal, Extra Trainer 1+2, Holiday Pass, 3K coins, Endless/Instant Stamina, paid Quest Reroll, Candy Cane packs, Advent restore, Titan Serum x1/x3, Monster Mix, Beast Formula, Gym Rat + Titan bundles, daily Deals, Christmas pass skips, Create Crew, and their gifts. Done with `Monetization.Retired`: the client clears their ids, so every shop hides them. The server keeps the ids, so owners keep passes and late receipts still grant.
  - **VIP is prestige only:** Members.VipGains 1.2 -> 1.0, texts changed ("VIP lounge gym").
  - **Coin boosts add up:** BoostService.Coins = min(raw, cap) + (pass - 1), so VIP + 2x = 2.25x (was 2.5x). Daily quests and the bonus are now x coin boost.
  - **Free now:** crew create, Advent catch-up (tap a missed present). The paid quest reroll is gone; free rerolls and old credits still work.
  - **Earnable:** trainer slots 3 and 4 at Growth Spurt 8 and 14 (Trainers.EarnedSlotsAt). Slot-pass owners keep +1 each, max 4.
  - **Holiday Pass merged** into Christmas Premium: Premium gives x2 canes.
  - **Starter Pack:** 10K coins, 3 shakes, 30 min 2x EXP, STARTER title. No rolls, DNA or rush, no "worth" price.
  - **New codes:** WINTERARC 100 canes, GYMARCFREE 5,000 coins, FROSTLIFT 2 shakes, CHRISTMAS 150 canes (25 Dec UTC only, new `starts` field), THANKYOU 15 min 2x EXP (WheyIsolate).
  - **Fallback prices:** Aura Pack 149, Auto+2x EXP 399, VIP+2x Coins 349, coins 49/129/349, Starter 79, Premium 249, Xmas Premium 299, supplements 19 / 5 for 79, North Star 499 / gauntlets 399 / pack 699.
- **Reason:** remove pay-to-win and pressure offers. Keep nothing anyone bought from being lost.
- **Where:** Config Monetization, Members, Trainers, Codes, Limiteds; BoostService, DailyService, CrewService, AdventService, CodeService; StoreClient, MembersClient, AdventClient. Backup ServerStorage.Monetize_Before15Dec.
- **Checked:** all compile in Edit; slots 1/2/3/4 at GS0/4/8/14. Not Play-tested (owner rule), not published.
- **Owner must do at publish:** set the real Robux prices on Creator Hub (config prices are only fallbacks): Aura Pack 149, Auto+2x EXP 399, VIP+2x Coins 349 (and their gifts), Coins 15K 49 / 45K 129 / 150K 349, Starter 79, Premium 249, Christmas Premium 299, supplements 19 / 79, North Star 499 / 399 / 699.
- **Not done yet (phase B):** supplements down to 3 types, training milestone coins, North Star perks off for new buyers, the offer trigger table, the 4-tab Store (inventory session), PvP stat normalisation + MOST WINS ranked-only + no 2x Coins on PvP (arm-ladder session).
- **Don't:** delete retired product ids (late receipts); bring back x1.2 VIP strength; multiply coin passes again.

## Milestone coins + paid-random safeguards (15 Dec, v4025, money-system part 4)
- **Decision:**
  - **Milestone coins:** a new player gets one-time coins (Config.Milestones, Server.Milestones), not boosted:
    - first 10 reps: 50
    - first set (20 reps in a row on one machine): 100
    - first rank-up: 150
    - first Growth Spurt: 250
    - 3 different exercises: 200
    - first arm win: 400
  - Saves that already have a spurt get no milestone pay.
  - **Aura roll:** the roller names spin in one plain colour; only the result is coloured, so there is no rare-colour near-miss.
  - **Genes:**
    - the odds panel is open by default when the screen opens;
    - after a roll the new gene shows on your body, and a KEEP <OLD> button puts your previous gene back once (PlayerData.KeepGene, ActionService "KeepGene").
  - **Policy:** for PolicyService-restricted players, the client also strips the ids of every paid-random product (belt and braces on top of Monetization.Allowed).
  - **Coin popup off:** the "can't afford" coin popup (Shared.UI.CoinOffer.Show) is off.
  - **Freeze:** no new products.
- **Reason:** ChatGPT re-rate with dashboard data (owner approved via replan). Paid-random safeguards; first upgrade costs ~80% of a free player's first 5 min (5-min pay without the arm win = 750, first bar 600, agreed with unlock-pacing). Never an offer on can't-afford.
- **Where:** Config.Milestones, Server.Milestones, Main (OPTIONAL_SERVICES), AuraRollClient, GeneticsClient, PlayerData, ActionService, UI.CoinOffer, Config.Monetization. Vault: Scripts/Milestones.luau, Scripts/Config.Milestones.luau. Backup ServerStorage.Money_Part4_Before15Dec.
- **Checked:** compiles in Edit. Not Play-tested (owner rule), not published.
- **Owner to test:**
  - milestone toasts in the first minutes;
  - KEEP <OLD> after a gene roll;
  - the aura roller shows no rarity colours before the result.
- **Don't:**
  - boost milestone pay (it breaks the 80% tuning);
  - bring back rarity-coloured spinning names;
  - pop a coin offer when a player can't afford something.
- **Gene Lock pass:** it still auto-keeps a lower gene; everyone can now keep by hand.
- **First-session offers:** the block is unlock-pacing's (v4017+).

## Monetization review, rest (15 Dec, v4026, money-system part 5)
- **Decision:**
  - **Supplements, 3 types:**
    - GAINS (GainsSupp), RECOVERY (StaminaSupp, renamed) and PUMP (the ElitePreWorkout product, now "Pump Supplement": +30% rep speed for 30 min, was +50% for 10).
    - Fallback prices 19 / 5 for 79.
    - The Pump Shop and Boosts shelves list only these 3 (featured GAINS).
    - Earnable: daily quests now give them (Lift = PUMP, Strength = GAINS, Compete = RECOVERY; were Pre-Workout / Creatine / Protein).
  - **North Star cosmetic only for new buyers:**
    - a limited bought after this change gets `cosmetic = true` in its save record and attribute `LimitedCosmetic_<key>`;
    - Auras.Perk(aura, key, who) and Limiteds.Perk then give 0, and there are no NorthStarCoins or Starlight;
    - earlier owners keep everything;
    - the shop and stand show "Cosmetic only" lines to non-owners.
  - **Offer timing:**
    - OfferClient.show blocks the stamina-out, shake-out, after-PR, after-spurt coins, too-heavy, MAX OUT "so close", lift-off, Titan and "your boost ends" cards.
    - New passive cards from the trigger table: PUMPED after a rank-up, 2X COINS after a bar change, VIP after 20 min, PREMIUM PACK after 60 min.
    - The existing need rules still apply: not on a first visit, not in the tutorial, once a session, 8 min apart.
- **Reason:** the rest of the owner-approved ChatGPT review: no pay-to-win sales, no pressure offers, everything paid also earnable.
- **Where:** Config Boosts, PumpShop, Monetization, DailyQuests, Auras, Limiteds, GrowthSpurts; LimitedService, AuraService, RetentionService, PosingCompService; PumpShopClient, OfferClient, StandV6Client, UI.LimitedShop. Backup ServerStorage.Money_Part5_Before15Dec.
- **Checked:** all compile; Auras.Perk("NorthStar") = 1 for an old owner, 0 for a cosmetic record. Not Play-tested, not published.
- **Owner at publish (Creator Hub):** Pump Supplement products (ids 3721357276 / 3721357343) renamed and priced 19 / 79; Recovery Supplement renamed.
- **Still open:**
  - VIP "exclusive equipment look + lift animation" needs art and an animation (not built);
  - triggers not wired yet: Aura Pack (first free aura), coin packs (first equipment buy), Christmas Premium (first event reward), North Star (Winter Yard visit), Server Boost, EXP boosts.
- **Don't:** give perks to `cosmetic` records; bring back the blocked fail and loss cards.

## Offer trigger table complete (15 Dec, v4027, money-system part 6)
- **Decision:** the last 6 rows of the review's trigger table are passive cards in OfferClient.
  - AURA PACK: 12 s after your first earned aura (PlayerEvent "AuraUnlocked").
  - COINS 45K: 10 s after your first gear buy (PumpShop "Bought", section Gear).
  - CHRISTMAS PREMIUM: after you claim a free pass reward (XPass "Claimed"), only while the pass is live and you don't own Premium.
  - NORTH STAR: when you walk into the Winter Yard (Xmas.Yard YardBoxCFrame/Size) while the limited is on sale and you don't own it. Its button opens the limited shop, never a direct prompt; the text says "Cosmetic".
  - 2X EXP 15 MIN: after 15 min in a session.
  - SERVER BOOST: after 30 min in a session.
- **Rules (same as every card):**
  - once a session, 8 min apart;
  - never on a first visit, in the tutorial, or over a window;
  - not for restricted players (ForSale).
- **VIP text:** VIP now shows only what it gives: +25% coins, +10% EXP, the lounge gym, the gold chat tag and the Royal aura. The exclusive equipment look and lift animation go to the lifting session.
- **Where:** StarterPlayerScripts.OfferClient. Backup ServerStorage.Money_Part5_Before15Dec.OfferClient (from before part 5).
- **Checked:** compiles. Not Play-tested, not published.
- **Don't:** prompt the North Star directly from a card (stock lives in the limited shop).

## Unlock pacing part 2: first session to the dashboard (15 Dec, v4028)
- **Decision:** first rank BEGINNER at 90 total (was 250); Events open at GS3 (was GS6); no paid offers anywhere in the first visit (UIBus.CalmOffers, meta.sessions <= 1); new "FirstSession" funnel + Exit_BeforeFirstRep event in Server.Analytics (FirstGrowthSpurt funnel retired for the slot); new NextChallengeClient card at session end.
- **Reason:** real dashboard 15 Dec: playtime 7.0 min vs 12.3 median, D1 4.98%; ChatGPT re-rate: first rank at 45-90 s, Christmas reward at 7-10 min, zero purchase prompts in the first session, a funnel per first moment, a next-challenge card as the reason to return.
- **Where:** Config.LiftRanks, Config.Guides, Shared.UI.UIBus, Server.Analytics, StarterPlayerScripts.NextChallengeClient. Backup ServerStorage.UnlockPacing2_Before15Dec. [[Progress/2026-12-15 Unlock pacing (ChatGPT simplify plan)]]
- **Checked:** modules require in Edit (Events GS3, BEGINNER 90), Analytics and the card parse. Not Play-tested (owner rule), not published.
- **Don't:** add an 11th funnel (Roblox shows 10: retire one first); show the card before GS1 or more than once per 10 min; put offers back into the first visit.

## Owner overrides: Create Crew stays Robux, North Star keeps its perks (15 Dec, v4032)
- **Decision:**
  - Create Crew is a Robux product again (99): taken out of Monetization.Retired, so CrewService prompts it as before.
  - North Star (aura, gauntlets, pack) gives its perks to every buyer: Limiteds.NewSalesCosmetic = {} and Auras.CosmeticFrom = {}. The code stays, but empty lists do nothing, and the shop shows the real perk lines.
  - The Winter Yard offer card says "with its own perks".
- **Reason:** owner: "i think create crew should be with robux" / "north star shouldnt be cosmetic only, i thought auras and accessories are suppose to give perks?". These override the ChatGPT review.
- **Where:** Config.Monetization, Config.Limiteds, Config.Auras, OfferClient, CrewService (comment).
- **Don't:** make auras or limited accessories cosmetic-only, or make crew create free, unless the owner asks.

- 2026-12-15 North Star lift VFX v2 (owner: overstimulating, bad quality): 3 layers only (idle / 0.25 s gold floor ring per rep that builds over the set / 0.7 s release with ice sigil at set end + crit); no compass/serpent/wings on reps, no idle auto-burst. v4045. Blind 6.5/10; next = own 8-point star texture. Note: [[2026-12-15 GYM ARC - North Star lift VFX v2 (3 layers)]]

## Unlock pacing part 3: first 15 min mini game + workout contract (15 Dec)
- **Decision:** a TODAY'S WORKOUT contract on the goal card from GS1 (7 auto-checked goals: Benny, POWER BAR, GS2, free trainer, 3 arm wins, GS3, GS4); supplements GS1, trainers GS2, genetics + auras GS3; GS5/6 levels 55/70; FirstSession funnel 15 steps.
- **Reason:** ChatGPT review 2 (first session 4.5/10: no full train-earn-upgrade-challenge loop; "optional guided goals, not a forced tutorial"); kid sim D3: 15 min 11% -> 17%.
- **Where:** NextGoalClient (workoutGoal), Config.Guides, Config.GrowthSpurts, Server.Analytics. Backup ServerStorage.UnlockPacing3_Before15Dec. [[Progress/2026-12-15 Unlock pacing (ChatGPT simplify plan)]]
- **Checked:** Guides lock table GS0-4 on fake saves, scripts parse. Not Play-tested (owner rule), not published.
- **Don't:** make the contract something to accept or claim; store it in the save (it's read from the save); lengthen the forced tutorial again.

## P0 economy: training pays through sets and PRs (15 Dec, v4049, money-system part 8)
- **Decision:**
  - **No pay per rep:** lifting still pays no coins per rep (owner's Money v2).
  - **Set pay (new Config.SetPay + Server.SetPay):**
    - every 10 valid reps on one machine (the existing "set done" beat) pays 6 coins per rep × the load factor × the coin boost;
    - load factor: under 60% of your working max ×0.5, 90% or more ×1.3;
    - anti-farm: auto reps count half; failed reps, reps on empty stamina and treadmill reps pay 0; the count resets when you leave the machine; after 25,000 set coins in a UTC day, sets pay half;
    - the set card shows "· +N COINS".
  - **PR pay:** every new top weight on a machine now pays through PrRewards (first 500, then 250, at most 10 a day). Until now no PR ever called it. DailyQuests.PrLive = true.
  - **Silver plate:** 10,000 → 6,000.
  - **Stamina:** Growth Spurt 2 row costScale 0.6 → 0.45 (~50 reps), Growth Spurt 4 row 0.8 → 0.55 (~45 reps). Refills stay 6 / 8 / 10 s, and stamina already refills 10 a second off the machine.
- **Reason:** ChatGPT mechanics review 2 (economy 3/10, "disconnected from lifting"), P0 via replan. Kid sim Calc/set_pay_kidsim.py:
  - 6 per rep gives ~370 set coins per active minute (review band 300-450);
  - with milestones, PRs and the arm-win bonus, the first bar (600) is at ~1.5 min (target 5-7 min is a ceiling, met);
  - the Silver plate at 6,000 is at ~12.7 min (at 10,000 it would take ~19 min even at 8 per rep);
  - stay % in the model is flat at 99/97/96 (5/10/15 min): its boredom model is too coarse to rank these options, so the real check is the funnel.
- **Where:** Config.SetPay, Server.SetPay, Main, MachineService (lift: workWeight, PR + set pay, RepResult setCoins/prCoins; leave: reset), MachineClient (set card), Config.PlateTiers, Config.Stamina, Config.DailyQuests. Backup ServerStorage.Money_Part8_Before15Dec.
- **Checked:** all compile. Not Play-tested, not published. No Robux prices changed, so the revenue sim was not re-run. Coins now come faster, so a coin pack buys fewer minutes of play (15K ≈ 40 min of lifting): re-run robux-revenue-sim with real data after launch.
- **Owner to test:** "+N COINS" on the set card every 10 reps; the PR toast adds coins; stamina from Growth Spurt 2 lasts ~50 reps.
- **Don't:**
  - pay per rep;
  - remove the auto-rep half or the daily half-pay (AFK farm);
  - raise PerRep without re-running the sim.

## Mechanics review 2: workout contracts, trainer focus, gene types, goal card (15 Dec, v4065)
- **Decision:** daily quests + 20-min extras = the DAILY WORKOUT (auto-pays, nothing to claim) + a WEEKLY STRENGTH GOAL (lift total +12%, 10k coins + supplements + DNA, from GS4); trainers get a focus (x3 EXP on 2 groups or Recovery = regen); genes get POWER / ENDURANCE / HYPERTROPHY perks on top of their old multipliers; the goal card shows next boss / rank / body step.
- **Reason:** ChatGPT whole-game mechanics review 2 (cut/merge: one contract system with three timescales; trainers = exercise specialisation; genetics = specialisation, not interchangeable flat %); owner: do the review changes, keep every owned item and its perks.
- **Where:** Config.DailyQuests, Server.DailyService, DailyClient, Config.Guides; Config.Trainers, TrainerService, Config.Gains, TrainersPanel, TrainerClient; Config.Genetics, Config.Story, GeneticsClient, ServerScriptService.GeneSpecRegen; NextGoalClient. Backup ServerStorage.MechReview_Before15Dec. [[Progress/2026-12-15 Unlock pacing (ChatGPT simplify plan)]]
- **Checked:** all scripts parse; Trainers.Bonus / TotalLines / perk text, weekly targets, Story.PowerOf with a gene, Guides / Gains require in Edit. Not Play-tested, not published.
- **Don't:** bring back claim buttons; give trainers a flat EXP again; change gene ids (saves keep them); start the weekly goal before GS4.

### 15 Dec: arm wrestling = the strength test; training partners + crew weekly goal (v4067)
- **Decision:** loss tips + rematch prompt + visible opponent push + Next up; legends only at the hall's Stage table; training partners (100 shared reps, 600 coins + 1.1x gains 10 min) and one crew weekly co-op goal (5,000 reps, 150 personal minimum, 3,000 coins).
- **Reason:** ChatGPT whole-game mechanics review (owner-approved via Replan): make arm wrestling the main readout of training, add social co-op that stays modest so solo players aren't behind.
- **Where:** Server.ArmWrestleService (lossTip, rematchCheck, push in info, Stage check), ArmLadderClient, ArmLadderNpcClient (hall tables, UseSign), SocialClient (Push label); new Server.PartnerService (DataStore CrewWeeklyV1), PartnerClient, Shared.UI.PartnerPanel; CrewService.CrewIdOf; CrewClient builds the section; Main starts PartnerService. Backups ServerStorage.ArmLadder_Before15Dec_part6.
- **Checked:** all 10 scripts parse; PartnerPanel builds in Edit. Boss multiplier audit: Story.Multiplier is a max, used once (no fix). Not Play-tested, not published.
- **Don't:** stack boss multipliers; pay partner rewards without the 25-rep share / pair cooldown / daily cap; let legends fight off the stage table.

## P2 store consolidation + SetPay on Config.Intensity (15 Dec, v4072, money-system part 9)
- **Decision:**
  - Off sale (Monetization.Retired; owners keep everything, and the server still reads the real ids):
    - the bundle passes AUTO + 2X EXP and VIP + 2X COINS, and their gift versions (each duplicates two passes already sold);
    - Whey Isolate x1/x5 (= 2X EXP 15 Min), BCAA x1/x5 (= Recovery Supplement), Mass Gainer x1/x5, Power Hour (= Gains + Recovery). These were already on no shelf.
  - **What's on sale now:**
    - 6 passes, one benefit each: 2x EXP, 2x Coins, VIP, Auto Rep, Pumped, Aura Pack;
    - 31 dev products, which come to about 22 offers when sizes, skins and the North Star items are each counted once: coins x3, shakes, DNA x1/x3/x10, Server Boost, Starter, Premium, aura rolls 75/199/799, Gains/Recovery/Pump supplements x1/x5, 2X EXP 15 Min, Christmas Pass, Create Crew 99, skins, North Star.
    - The "69 products / 17 passes" count included the items retired earlier.
  - **Store:** featured passes are VIP then Auto Rep. The VIP card gets the line "VIP gold barbell + rep glint" (the lifting session's v4062 VIP bar), and the VIP pass text mentions it.
  - **SetPay:** the load factor is now Config.Intensity.Coins(lifted/working, PR attempt): Light 0.5, Working 1, Heavy 1.3, PR 1.3. SetPay's own light/heavy numbers are gone, so nothing is counted twice. MachineService passes `pr = session.prAttempt`.
- **Reason:** ChatGPT mechanics review 2, P2 via replan (owner said do the review changes). Calc/store_consolidate_sim.py, 30 days, 1,100 new players a day:
  - stock skill model (every payer sees every offer every day): 58.8K → 49.8K Robux p50. This model counts a bundle sale on top of its parts, so a cut can only look like a loss;
  - with overlap and attention (each payer looks at ~8 offers a day): 15.0K → 18.5K Robux p50 (+23%), payers 0.34% → 0.43%. This one is close to the earlier calibrated ~20K.
- **Kept on purpose (owner):** aura rolls 75/199/799, aura and accessory perks, North Star perks, Create Crew 99, prices above the sim anchors.
- **Checked:** every Config module loads (required, not only compiled) and every script compiles. Not Play-tested, not published.
- **Don't:**
  - put a retired bundle back without re-running the sim;
  - delete passes (retire them).

## Genes: trait / height / body on one DNA token, never a silent downgrade (15 Dec, v4091)
- **Decision:** the Genetics screen rolls TRAITS (2 slots, slot 2 = 25,000 coins), HEIGHT (EXP multiplier class, lucky never Short) or BODY (looks only), with LUCKY (3 tokens), an Epic+/Legendary+ pity line, AUTO with "stops at", a LOCK per slot, and Keep old / Take new whenever a roll is not better. New trade-off traits and a SECRET rarity; old genes unchanged.
- **Reason:** Silver's Gym study item 9 (owner: "do the silver's gym changes in our game"), minus its worst part (a roll silently replaced a better trait).
- **Where:** Config.Genetics, PlayerData (RollGenes...), ActionService, GeneticsClient, GeneSpecRegen. Backup ServerStorage.Genes_Before15Dec. [[Progress/2026-12-15 Unlock pacing (ChatGPT simplify plan)]]
- **Checked:** scripts parse; Genetics require; 20,000 test rolls (rarity totals equal, no 15-roll run without Epic+, lucky height never Short). Not Play-tested, not published.
- **Don't:** let a roll replace a better or equal item without asking; show inches on height classes (height on screen = Growth Spurt); add paid slots 3-4 unless the money session sells them.

## Silver's Gym economy + daily gaps (15 Dec, v4097, money-system part 10)
- **Decision:** checked Silver's study (sections 3, 5 and 7; items 4, 8, 10, 11 and 13) against what we have, and built only the gaps.
- **Already had (unchanged):**
  - Fuel Bar: Coach Dex supplements (Creatine / Protein Powder +25% for 10 min, Pre-Workout), food that refills stamina (Gym Meal, Shake, Coconut Water), Belt/Wraps gear +5/10/15/20% at 1.5K-50K coins.
  - Plates: coloured tiers bought in order with coins, a cap on how much you can lift.
  - Playtime gifts that reset each UTC day; the 7-day streak (day 7 = an Epic trainer with perks + 5,000 coins); 4 daily quests including Chores, with 2 free rerolls a day.
  - The Auto Rep upsell chip on the machine screen.
- **Built:**
  - Quest rows show their difficulty as plain outlined text, and the bar takes the same colour: Chores EASY green, Lift MEDIUM blue, Strength and Compete HARD purple (DailyQuests.Difficulty).
  - The 60-min playtime gift is the big one: 6,000 coins + a trainer roll (was 1,800 + roll).
  - The Codes panel has a community like goal: "LIKE THE GAME · NEXT CODE AT 300 LIKES" plus "the code is for everyone, in the next update" (Codes.LikeGoal; 248 likes on 15 Dec). Never a reward for one player's like.
  - Fixed: the Codes result line's own "--" note had commented out its text, font and colour.
  - Plate shop: only the NEXT tier shows a coin price; later tiers show LOCKED. Your best tier reads ON BAR, lower ones OWNED. The tier list and prices are unchanged (agreed with the lifting session).
- **Not built:**
  - a 5th gear tier (+30%): it needs new Belt/Wraps icons from the art pipeline, not a placeholder;
  - body fat food: we have no body fat stat.
- **Watch:** the lifting session's 3 s stamina refill off the machine (v4087) makes the Recovery Supplement and the Shake Bundle worth less; review their prices or effects with real sales.
- **Checked:** 85 Config modules load (required), and every script compiles. Not Play-tested, not published.
- **Don't:** word the like goal as a reward for liking; raise LikeGoal past ~1.5x the current likes.

## Stamina items get in-set perks + Diamond gear tier (15 Dec, v4098, money-system part 11)
- **Decision:**
  - The 3 s refill off the machine stays (Silver's feel, replan).
  - **Recovery Supplement** (Robux 19/79, also a quest reward): it used to give full stamina and a +60% refill. It now gives full stamina, then every rep costs 35% less stamina for 30 min (effects.staminaCost 0.65).
  - **Shakes:** full stamina, +50% EXP and FREE reps for 30 s (Stamina.Shake.StaminaCost 0). Shake Bundle text: "3 shakes: free reps and +50% EXP for 30 s each." Prices unchanged.
  - **Code:** new BoostService.StaminaCost (product of every staminaCost source); MachineService multiplies each rep's stamina cost by it.
  - **New 5th gear tier DIAMOND:** +30%, 150,000 coins, colour #5CE1FF, sold at Coach Dex after Champion. Icons are ChatGPT renders matched to the old set (`Art/GearT5`).
- **Reason:** replan relayed the owner's "do the Silver's gym changes in our game"; Silver's top gear is +30%. Sim `Calc/stamina_items_sim.py`, attention model; the item values are judgement, not data:
  - with the 3 s refill and no rework, the two items earn 634 R$ a month;
  - after the rework, 702 R$ (back to the v4072 level);
  - the store total stays ~18.5K R$.
- **Checked:** 85 Config modules load (required) and every script compiles. Not Play-tested, not published.
- **Owner to test:**
  - a shake gives 30 s of reps with no stamina drop;
  - with the Recovery Supplement, a set lasts ~50% longer;
  - Coach Dex's Gear tab shows the Diamond belt and wraps after Champion.
- **Don't:**
  - give the shake a lower cost than 0;
  - stack free reps with Auto Rep AFK. A shake lasts only 30 s, so leave it.

## 15 Dec 2026: Run Cards removed (owner: "lets remove runcards completely"), v4105
- **Decision:** no CHOOSE A CARD pick, no Run Card UI, no RunCardService. Overrides 9 Dec "Run Cards stay as plain boost cards". Cards already working keep working; waiting picks = 25,000 coins each, stored Legacy cards / dead card ids = 1 lucky gene roll each, once on join (RunCardsSunset).
- **Reason:** owner's words above.
- **Where:** ServerScriptService.RunCardsSunset; callers in ActionService, AdminService, HallOfFameService, Main, UIBus, RightColumn, OwnTagClient, StoryClient, StatsClient, HallChoiceClient, LiveEvents, LaunchCutscenes. Backup ServerStorage.Removed_15Dec_RunCards. [[Progress/2026-12-15 Unlock pacing (ChatGPT simplify plan)]]
- **Checked:** 788 scripts compile, edited modules require. Not Play-tested, not published.
- **Don't:** bring back a card pick after alters or GROW; delete Config.RunCards (held cards and Skins art read it); clear held cards (earned value).

## Retired boosts swept out (15 Dec, v4110, money-system part 12)
- **Owner (15 Dec):** "Remove any boosts or things that we already removed because rn some people still have boosts of the removed stuff".
- **Decision:**
  - **Run Cards: gone completely.** Config.RunCards.Retired = true: Working() and HeldSet() return nothing, so held and active Legacy cards add no EXP, coins, stamina or trainer power. This overrides v4105's "held cards keep working"; the onboarding session was told.
  - **Retired boost items** (Config.Boosts.Retired): Whey Isolate → Gains Supplement, Mass Gainer → Gains Supplement, BCAA Recovery → Recovery Supplement.
  - **Never again:** BoostService ignores any `Item_` boost of a retired or unknown id; ItemService never runs one; PlayerData.AddItem hands out the live item instead. The codes STRONGMAN and THANKYOU now give a Gains Supplement.
  - **One-time migration** (Server.RetiredSweep, data.retiredSweep = 1, on join):
    - retired stacks become the live item 1 for 1, and a running one becomes 1 more. This was paid stock (25 R$ each → a 19 R$ item with more time), so it is never just deleted;
    - held and active Run Cards are cleared, with a flat 5,000 coins if the player had any (free stock; a small gift to avoid dislikes);
    - old data.talents is cleared (talents removed 9 Dec);
    - toast: "Old boosts retired · +N Gains Supplement · +5000 coins".
  - **Nothing to convert:**
    - Power Hour only ever started live boosts (Gains + Recovery);
    - the bundle passes grant live passes, which owners keep;
    - "Silver" was a UI module, not save data.
  - **Kept on purpose:** Titan Serum, Monster Mix and Beast Formula. Only their Robux sale was retired; they are live Christmas Pass and Advent rewards.
- **Checked:**
  - dry run on 5 sample saves: payer, free, clean, already swept, broken; a second run is a no-op;
  - RunCards.ExpFor with held cards = 0;
  - 85 Config modules load, and every script compiles.
  - Not Play-tested, not published.
- **Don't:** re-add a retired id to a reward; add it to Boosts.Retired with its live replacement instead.

## 16 Dec 2026: no MEGA GIFT cutscene, no arrow to it (owner: "we should remove the MEGA GIFT cutscene and the arrow that leads to mega gift since it bothers players"), v4134
- **Decision:** the Gift Lift's 6 s fly-over intro is off, the gold guide path + marker to its JOIN spot is off, and the goal card no longer turns into the Gift Lift countdown / GO. The lift itself stays in the Winter Yard and pays as before (canes, 2x EXP); its gold light beam on the pad stays as a quiet landmark.
- **Reason:** owner's words above. Nothing is taken away: the reward is still there for anyone who walks up.
- **Where:** StarterPlayerScripts.MegaLiftClient (intro call, setGuide, MegaLiftCard). Backup ServerStorage.Removed_16Dec_MegaGift. Onboarding / tours / guides never pointed at it (checked).
- **Checked:** 778 scripts compile; Advent / UIBus / GuidePath require. Not Play-tested, not published.
- **Don't:** bring back a forced camera, an auto path or a goal-card takeover for the Gift Lift.

## 16 Dec 2026: button words always inside the orange slab (owner: "the text is bugged"), v4168
- **Decision:** the LOADLINE orange fill of a primary Kit.Button lives in a Folder (`LoadlineLayers`) when the button has a list / grid layout, so it is drawn but never laid out. Before, it took the first slot of the button's word row and pushed "GO TO FLAT BENCH" out to the right of an empty orange bar, in dark text over the world. New `Kit.Button` option `minWidth`: at least that wide, wider for long words, 12 px of slab each side. Tutorial / Guide / Coral GO TO buttons use it.
- **Reason:** owner's screenshot (via the replan session). Every primary Kit.Button and every LOADLINE panel with a layout had the same fault, not only the goal button.
- **Where:** Shared.UI.Theme (clipOn / clipOff, layersHome, findFill), Shared.UI.Loadline (clear also removes LoadlineLayers), Shared.UI.Kit (opts.minWidth), TutorialClient / GuideClient / CoralTrainersClient GO TO buttons. Backup ServerStorage.Backup_16Dec_GoalBarText.
- **Checked:** Edit render test of all 130 goal labels ("Go to <machine>", Coach, Pick a muscle, Benny, Plate Shop, Trainer Agency): 0 outside the orange, smallest margin 12 px, widest button 301 px (GO TO OVERHEAD TRICEP EXTENSION; fits a phone), short buttons unchanged (240 btn / 216 orange); dark carbon words (#101214) on the orange. 779 scripts compile, Kit / Theme / Loadline require. Not Play-tested, not published.
- **Don't:** parent decoration layers (fill, edge, lit line) straight into a frame that has a UIListLayout / UIGridLayout; give a GO TO button a fixed width.

## 16 Dec 2026 (after v4168): the orange fill shows again (owner: "the gui just look like this now")
- **Decision:** v4168 moved the primary-button fill into a `LoadlineLayers` Folder, and Theme's hideOldLayers (built to hide the old Silver art) makes every image in ANY folder of a button transparent, so the fill vanished and only the words were left. hideOldLayers now skips `LoadlineLayers`, and clipOn sets the fill's ImageTransparency to 0 itself.
- **Where:** Shared.UI.Theme (hideOldLayers, clipOn). Backup ServerStorage.Backup_16Dec_GoalBarText.Theme_v4168.
- **Checked:** in a Play session someone else had open: the tutorial GO TO FLAT BENCH shows the orange cut-corner slab with dark words inside (screenshot); 186 LoadlineFills visible, the 4 transparent ones were all on closed screens (start menu, pose name, story bubble). Not published.
- **Lesson:** checking label bounds is not a visual check. After any kit change, look at a real screenshot.
- 2026-12-16 Owner: "even when im 5'0, i look like a 4'0 person ... npcs look so huge". The player was already exact stock Roblox size (scale 1, 5.12 studs = 5'0"); the NPCs were the problem. Saved v4174: bosses 5'6"-5'11" (Config.Story heights 66-71 in, were 78-120), GymGoerService Dante giant 68 (was 96), Coach Dex 88 in (reads 7'0", was 90), trainers mapped 56-88 -> 60-78 in (Config.Trainers), Mo the pump-shop clerk 1.2x (was 1.4, map model rescaled). Backups ServerStorage.Heights_Before16Dec. Measured in Play: stock R15 5.18, player 5.12, Kira 5.30, Benny 5.40, Onyx 5.84, Coach Dex 7.23 studs.

## 16 Dec 2026: GYM ARC switches to R6 (owner: "ok lets do r6")
- Replaces the same-day call to stay on R15. Why: Silver's Gym is R6; R15 elbow/knee splits break our muscle meshes; R15 lift animations are harder to make.
- How: one flip behind `Config.Rig` (stays "R15" until every area reports R6 ready). Owners and rows: `Progress/2026-12-16 R6 switch list.md`. The body-stages session coordinates and does the StarterPlayer flip, then checks every area in Edit.

## 16 Dec 2026, v4216: tutorial audit and redo (owner: "do we need to fix our tutorial", then "simple, not rushed, not long, no confusion after")
- **Decision:** (1) `Onboarding.StartSpot` moves to the open floor in front of the starter Flat Bench (-68, 0.2, -39), facing it. The pit/mezzanine layout had left it on the pit rail beside MAGNUS, facing a wall 28 studs away and 108 studs' walk from the nearest bench, and his gate taunt fired as soon as you landed. (2) After Growth Spurt 1, two doing-steps: `ShopBar` (buy the POWER BAR; GO = PumpShop GoForge, which takes you to Coach Dex and opens his shop on PLATES; while you're short of coins the line says keep lifting and nothing points at the shop) and `BeatNed` (GoTo target "Ned", the hold-F/tap lift-off you always win). Then the tutorial ends and the TODAY'S WORKOUT card takes over, with Beat Benny next. Both steps wait for the GROW transform (`waitGrow`) and have no timeout. (3) BeatBenny's `chapter` flag is off (the old chapter 1 couldn't be reached since NextStep jumps from GrowthSpurt1), so the new steps don't run in chapter mode: no goal card, story or Benny walk-up next to the tutorial line. (4) Dex's "My shop is open!" line waits for the tutorial's end and is skipped for players who already own a bar. (5) The Analytics funnel maps ShopStep to FirstGrowthStep, so it never logs the unreachable chapter steps.
- **Reason:** owner's 4 rules. One thing per step with one arrow and one GO, a step ends when you do it, 5-7 steps of the core loop, and the handoff goes to the goal bar. Audit: every other target exists and every path can be walked (pathfinding from the start: bench 10, squat 112, crunch 155, pull-up 26, Dex 75, Ned OK). No step waits on anything that was removed. The GO TO marker is AlwaysOnTop, so the 25-stud label cap doesn't hide targets. Kid sims in `Calc/tutorial16dec_kidsim.py`: 3-min stay 40% → 100% (model), longest dead stretch 12 s → 2 s, at most 2 things on screen at once, 0 messages missed.
- **Where:** Shared.Config.Onboarding (StartSpot, ShopBar/BeatNed, ShopStep, NextStep), StarterPlayerScripts.TutorialClient (barOwned/beatNed, waitGrow, GoForge GO, short-coins line), Shared.GoTo ("Ned" Valid/Point/Face), Server.Analytics (TutorialStep), Server.PumpShopService (pumpShopIntro). Backup: ServerStorage.Backup_16Dec_Tutorial.
- **Checked:** Edit only: 782 scripts compile; fresh requires of Onboarding and GoTo work; the step order runs 1→2→3→4→14→29→30→Done; an old chapter save (20) still goes to Done; paths start→bench→Dex→Ned succeed. Not Play-tested (owner rule), not published.
- **Don't:** add tutorial steps with a `timeout` or a `seconds` beat. Don't put arm wrestling, genes, auras, events, HOME or the Winter Yard inside the tutorial (they unlock later with one-line guides). Don't set `chapter = true` again on a reachable step.

- 2026-12-16 Aura perks (full audit items 7 + 9): Diamond Star = +50% EXP, Coins & Offline (beats the rolled Mythics' +40%); legacy Star Silver +20% / Star Gold +30% EXP & Coins. North Star 'Offline Coins +100%' checked real: RetentionService doubles the join offline coins while North Star is worn, shown by RetentionClient. v4218.
- 2026-12-16 Town court, skate park and sauna stay (owner: "Keep them"). The full audit's REMOVE 6 / FIX 10 (cut or rework the off-theme town pieces) is closed: don't remove `Town.SportsCourt` + CourtClient/CourtService, `Town.SkatePark` + SkateClient, or the Sauna. The audit cleanup at v4219 left all three untouched, including the 2 duplicate skate-park fence posts.

- 2026-12-16 Offline coins removed (owner): North Star's +100% Offline Coins -> Spurt Progress +15% -> +30% (now +100% EXP, x2 Coins, +30% Spurt Progress, +50% Show Prizes, Starlight, Lift VFX = '+ 4 perks'); Diamond Star +50% Offline -> +20% Spurt Progress (+50% EXP & Coins kept, above rolled Mythics). Texts updated in Config.Auras, LimitedShop + StoreClient fallbacks, NorthStarStandV6 SideScreen. v4221.

## 16 Dec 2026, v4224: goal card cleanup (full audit)
- **Decision:** remove the MEGA GIFT LIFT branch of the goal card (its attribute read, its click handler, its listener): nothing has set `MegaLiftCard` since v4134, MegaLiftClient only clears it. A maxed player's last fallback (all alters done, no Hall entry, no stars yet, no lift record left) now names a real target: "NEXT RANK · Reach <rank> · N lb to go on your total" (secret ranks shown as ???), or "TOP RANK · Beat your best total" past the last one. It was "Alter N complete · Train for a heavier bench record".
- **Where:** StarterPlayerScripts.NextGoalClient (refresh, the click handler, pick's maxed branch). Backup ServerStorage.Backup_16Dec_Tutorial.NextGoalClient.
- **Checked:** Edit: 766 scripts compile; no code reference to MegaLift is left in the file; rank fallback on totals 0 / 4,659 / 30,000 / 45,453 gives BEGINNER 90, WORLD BREAKER 1,641, THE UNKILLABLE 11,000, top. Not published. StatsClient's "READY FOR YOUR NEXT ALTER" is left to the ranks session.
- **Don't:** bring the gift card back without the owner (he removed the arrow and the takeover as annoying).

- 2026-12-16 Auras cut to 8 (owner: "how many auras in the game now, i think we should have 5-10 auras"). Before: 26 (10 rolled, 4 legacy, 12 exclusive: Titan quest, Diamond Star, 5 Aura Pack, Royal/VIP, Blizzard/Candy Cane/Fairy Lights Christmas, North Star). After, gettable: ROLL one per tier (odds + pity unchanged 60/26/11/2.5/0.5, pity L50 M300) Ember Common +5% EXP & Coins, Storm Rare +10%, Golden Epic +15%, Gemstone Legendary +25%, Living Legend Mythic +40%; Fairy Lights (Christmas Saturday drop + Christmas Pass L25) Epic +15% EXP & Coins; Diamond Star (10 HoF stars) +50% EXP & Coins +20% Spurts; North Star (limited) +100% EXP, x2 Coins, +30% Spurts, +50% Show Prizes, Starlight. 18 legacy: owners keep + wear them with perks (Frost, Toxic, Shadow, Forged, Elemental, Titan, Peak Human, Stone Skin, Silver/Gold Star, Inferno, Blood Moon, Void, Neon, Galaxy, Royal, Blizzard, Candy Cane). Fairness: Titan (all Coach Quests) -> 10 free aura rolls once for new finishers; Christmas Pass L25 Candy Cane -> Fairy Lights; Blizzard left the Advent climb (Retired, owners keep); Aura Pack pass hidden in game (store=false, off the ladder + offers), owners keep its 5; VIP text no longer lists Royal (VIP owners keep it, hidden). Fairy Lights kept over Blizzard because it is the only item in the live Saturday tab. OWNER TODO: turn the Aura Pack pass (2033954299) off sale in the Creator Dashboard. Backup ServerStorage.AurasTo8_Before16Dec. v4226.

- 2026-12-16 Auras 10 + 5 (owner: "5-10 auras and 5 more auras as exclusive"; REPLACES the 8-aura cut above). ROLL keeps all 10 (odds/pity unchanged): Common Ember +5% EXP / Frost +5% Coins, Rare Storm +10% EXP / Toxic +10% Coins, Epic Shadow +15% EXP / Golden +15% Coins, Legendary Forged +25% EXP / Gemstone +25% Coins, Mythic Elemental +40% EXP / Living Legend +40% Coins. 5 EXCLUSIVES: North Star (limited; +100% EXP, x2 Coins, +30% Spurts, +50% Show Prizes, Starlight), Diamond Star (10 Hall of Fame stars; +50% EXP & Coins, +20% Spurts), Blizzard (Advent climb, 1,500 canes; +25% EXP & Coins), Fairy Lights (Saturday drop, 800 canes; +15% EXP & Coins), Candy Cane (Christmas Pass level 25; +15% EXP & Coins). 11 LEGACY (owners keep + wear, perks): Titan (new quest finishers get 10 free rolls), Aura Pack 5 (pass hidden in game; OWNER TODO turn pass 2033954299 off sale in Creator Dashboard), Royal (VIP owners keep, not advertised), Peak Human, Stone Skin, Silver/Gold Star. v4228.

## 16 Dec 2026, v4229: opt-in events removed (owner: "what are atlas stone and tire flip model for? we arent gonna use it?", then "we dont need boulder drag and farmers walk too")
- **Removed from play:** all four opt-in events (Boulder Drag, Farmer's Walk, Tire Flip, Atlas Stones), with the invite card, JOIN, weight pick, timing bar, result card, winner banner, the Yard lanes and props.
- **Archived** in `ServerStorage.Archive_Events16Dec` (each item has a `WasAt` attribute): `EventService` (was ServerScriptService.Server), `EventClient` (was StarterPlayerScripts), `Config.Events` (was ReplicatedStorage.Shared.Config), `EventKit` (the Blender tire, stone and platform). `Main` no longer lists EventService. The runtime pieces (Remotes.OptEvent, Workspace.EventProps) are no longer created.
- **Player data keeps** `stats.eventsDone` / `eventWins` / `eventOptIn`, unused; no screen or leaderboard read them.
- **Not touched (different systems):** the Strongman machines (Tire Flip / Atlas Stones / Farmer's Walk lifts in Config.Machines + StrongmanService), the EventBoard (Live update events), the "Events" feature lock (Advent / Xmas Pass).
- **Don't:** bring timed opt-in mini-events back without the owner. To restore, move the 3 scripts back to their WasAt paths and add "EventService" to Main's OPTIONAL_SERVICES.

## Offline coins removed (16 Dec, v4231, money-system part 13)
- **Owner (16 Dec):** "offline coins are bad, remove them".
- **Decision:**
  - RetentionService pays no offline coins on join.
  - RetentionClient's "While you were away" line is off.
  - Economy.OfflineCoins is no longer called.
  - Nothing sold offline coins (no pass or product), so nobody needs paying back.
  - The auras session moved the North Star and Diamond Star offline perks to Spurt Progress.
- **Checked:** no script reads an "offline" perk any more (Edit grep); every script compiles.
- **Don't:** bring offline coins back as a perk or a pass.

## Audit money fixes (16 Dec, v4231, money-system part 13)
- **Quest reroll:**
  - The QuestReroll product is retired with no id, so after the free reroll the button hides.
  - The note says "Free reroll in Xh".
  - If a product ever comes back, its button uses the Quiet style, not Red.
- **Boost items:** the plan is GAINS / RECOVERY / PUMP (Robux) plus Protein Shake and Gym Meal (coins). Creatine, Protein Powder, Supplements, Pre-Workout and Coconut Water are retired (Config.Boosts.Retired).
  - **Coach Dex** sells only Gym Meal and Shake.
  - **Saved stacks and running copies** are paid back once in coins at their shop price (Boosts.RetiredRefund: 1,200 / 1,200 / 900 / 900 / 250), through RetiredSweep v2. Players already swept at v1 get the new pass too.
  - **Rewards:**
    - playtime gift 8 is a Gym Meal;
    - Advent rows: Protein Powder x2 → Gym Meal x2, Pre-Workout x2 → Shake x3, Creatine x2 → Gym Meal x3;
    - any other old grant becomes its live item (AddItem).
- **Playtime:** the 40 / 45 min gifts are now 1,250 / 1,350 (they used to go down, 1,450 then 1,300).
- **Smoothie Bar:** the beach-only Coconut Juice tile is hidden while the Beach is closed.
- **Pump Shop signs:**
  - the menu board now says GYM MEAL / PUMP SUPPLEMENT;
  - the plaques say RECOVERY / GAINS / PUMP SUPPLEMENT, with the live icons;
  - text and icons only, no parts moved;
  - the Whey/BCAA board and the Mass Gainer plaque were already removed by another session.
- **TITAN offer:**
  - the text no longer mentions RECORD LIFT;
  - titanReady() needs Supp_TitanSerum_1 to be on sale, and it's retired, so the card never shows.
- **Monetization.Bundles** is now an empty list: all 3 bundles were retired.
- **Kept on purpose:** Titan Serum, Monster Mix and Beast Formula, which are live Christmas Pass and Advent rewards.
- **Checked:** RetiredSweep v2 dry run on 3 sample saves: refunds of 4,500 and 6,000 are right, and an already-swept save is skipped. 85 Config modules load and 777 scripts compile. Not Play-tested, not published.

## 16 Dec: top-bar coin / EXP pills keep their round ends (GUI modern pass)
- **Decision:** the TopbarPlus coin and EXP·height pills keep fully round ends. They only take the HUD plates' graphite face. Every other HUD card uses the one-clipped-corner HUD plate (`Loadline.HudPlate`).
- **Reason:** owner, 16 Dec, asked whether to switch them to the clipped plate after ChatGPT's blind review named "mixed shapes" its #1 HUD weakness: "Keep round ends". This confirms the 4 Dec rule ("same corners with the roblox menu ones").
- **Where:** `ReplicatedStorage.Shared.UI.TopBar` (`TopBar.Style`: IconCorners radius 1,0, plus the HudFace gradient).
- **Checked:** v4258, screenshot-only Play on PC and phone.
- **Don't:** clip or square the top-bar pills to satisfy a reviewer. In blind reviews, say they are kept on purpose.

## 16 Dec 2026, v4271: visiting Legends and Coach Dex quests removed (owner: "remove coach dex quests. Remove Legends that come to the gym like Chad Gainsworth and more")
- **Legends gone:** no more visits (Lance Lats, Brody Pumpkins, Tank McFlex, Kyle Swole, Ricky Reps, Big Beefington, Tiny Tim Gains, Chad Gainsworth). That means no NPC, arrive/leave notes, challenge tracker, coins or titles.
  - Archived in `ServerStorage.Archive_Legends16Dec` (with `WasAt`): the original LegendService, LegendClient and Config.Legends.
  - `LegendService` is now a stub: OnRep does nothing, so MachineService needed no edit. Its Start clears `data.legends.active` once per player; `met` stays as history.
  - Config.Legends stays in place with `Legends.Retired = true`, because Titles still builds the old legend titles from it. Those titles are now `condition = never`, so the Profile collection no longer counts them.
- **Coach Dex quests gone:** `Config.Quests.Retired = true`.
  - Talking to Dex (E) only opens his shop on PLATES. The tutorial's ShopBar step (GO TO SHOP, POWER BAR) is unchanged; no current tutorial step waits on a quest.
  - QuestService gives, counts and claims nothing.
  - Once per player, a finished-but-unclaimed quest pays its reward (with a note) and `data.quests.active` is cleared. `data.quests.index` is kept.
  - Client side: the Coach-quest tracker card, the QUEST DONE / QUEST REWARD toasts, the Quests window's Goals tab (his chain) and the pill badge for a ready coach quest are all off.
  - Backups of the edited scripts (`*_Before16Dec`) are in the same archive.
- **Kept:** Coach Dex and his shop, the story bosses, Noodle Ned, rivals, the arm-wrestle ladder, and the Hall of Fame "LEGEND" rank (a different system). Daily quests are unchanged.
- **Unreachable now (auras owner's call):** the old Titan-aura / "finish every Coach Quest" 10-roll reward (AuraService). Players who already have it keep it.

## 16 Dec: active boosts move from the bottom middle to a right-hand column (GUI modern pass)
- **Decision:** the boost badges stack right-aligned under the growth card (under the fold tab when the column is folded). On phone-size screens they show only the icon and the number (e.g. "2.25x", "2x · 8h"), 28 tall; on PC the full words, 32 tall. When the stack would pass about 2/3 of the screen height, it wraps into a second column to the left.
- **Reason:** owner, 16 Dec, after HUD round 4 (Gemini had asked for it): "the boosts in middle arent good ... it has to not bother mobile players". In the middle they crossed the character on phones and sat in the thumb area.
- **Where:** `StarterPlayerScripts.ActiveBoostsClient` (`refresh`, `makeBadge`).
- **Don't:** put boosts back in the bottom centre or over the character; don't make the phone badges wordy.

## 16 Dec: the story bosses and Riley become sound-alike gym-bro parodies (each with his own look)
- **Decision:** the six story slots keep their ids, gates, coins and gains (saves read beatBenny...beatOnyx), but the characters are parodies:
  - Benny = SAM SULKY, "The Quiet Bulk";
  - Coral = ZAZZ, "The Aesthetic Prince";
  - Dante = CHRIS BUMSTEED, "The Classic";
  - Hank = ARNIE STRONGEGGER, "The Golden Oak";
  - Magnus = JAY CUTTER, "The Quad Stomper";
  - Onyx = RONNIE COLDMAN, "The Mass Monarch" (the final boss).

  Riley (the daily-workout helper) is MIKE O'HURN, the friendly titan. The ambient Marcus is TOM PLATTZ. Noodle Ned stays original. The arm-ladder ★10 legends no longer repeat story bosses: KAI GREENLY, DORIAN GATES, FRANK ZAINE, BIG RAMEE and BARRY WHEELZ (same save ids).
- **Reason:** owner, 16 Dec: "U havent done the boss reference changes to like zazz and stuff… The bosses are still benny, coral, dante, hank, magnus, marcus, noodlened, onyx, riley"; "no one knows what is riley, riley should be changed to a reference too"; "the bosses have to be different in characteristics like silvers gym bosses".
- **Rules:**
  - names are spelled differently and are clearly jokes;
  - no real faces, photos or catchphrases (all lines are our own);
  - tank + shorts, never shirtless;
  - all under 6'0";
  - each has his own muscle mix, skin, hair, tank colour, gear, soft aura, signature pose and corner.
- **Where:**
  - `Shared.Config.Story`;
  - `GymGoerService` (the PARODY looks, bossAura, cornerStand, the Riley build);
  - `Config.ArmLadder`, Titles, Onboarding, IntroCutscene, NPC NameTags;
  - backup in `ServerStorage.ParodyBosses_Before16Dec`.
- **Don't:**
  - rename the slot ids (saves);
  - use a real person's photo, face or trademarked line;
  - put two characters with the same name in the game.

## 17 Dec: body stages v7 + every NPC on Robloxian 2.0 R15 stage bodies
- Owner drew the torso: a square torso with sternum, lower-pec line, six-pack, obliques and V-lines; no love handles; legs start lower. fit_ai.py now carves those grooves into the body (CARVE) and moves the upper outer legs down with a warp (lower_warp), not a cut (the cut read as "legs cut off"). Torso made 1.1x shorter (SQBOT .235), legs 1.2x longer (BodyProportions.LEG_SHARE .516).
- Arms hang straight like Robloxian 2.0: arms_in turns them in, capped at 9 degrees (more sank the hands into the thighs).
- Smooth skin: export_glb welds UV-seam vertices (the split made every triangle show). Matte skin: RoughnessMap 104687159273674 on every stage piece.
- LowerTorso is a band at the leg line (it was one voxel strip: a bare skin wedge at the crotch). Stage model ids: cloth_models.json / BodyAIData.luau v7.
- All NPCs (gym-goers, trainers, Coach Dex, Ned, Riley, bosses, judges, Mo, statues, North Star figure) use the R15 Robloxian 2.0 base plus the shared stage meshes; their MuscleG picks each part's stage (bosses' mixes come from GymGoerService, owned by the ranks session). NpcService.DefaultLook gives any NPC without one MuscleG 0.45. Pillow muscles are off while STAGE_RIGS is on. NPCs re-dress before their pieces are built, so shirts show (they showed bare torsos).
- Cost: about 11.8k tris per body, 16 NPCs on stage bodies, about 190k tris in all.
- Not converted yet: cutscene and portrait models (TrainerPortrait, CoachPortrait, RollCinematic, TrainerStories, IntroCutscene, FutureYouIntro, AuraStandClient) still on old pillow meshes.

## 17 Dec (later): in-game bodies now match the Blender lineup 1:1; one head size for everyone
- Owner: "they dont match at all, even the definition and proportions and width height depth". Three causes, all fixed:
  1. BodyProportions stretched the legs again in height only (x1.09 to x1.61) on top of the Blender leg length: long thin legs and a narrow-looking torso. LEG_SHARE = 0 now: every stage part is the Blender mesh 1:1 (only the small neck sink stays).
  2. The classic-clothing normal maps were baked from the raw AI mesh (before the leg warp, arms-in and carved abs), so they smeared. tpl_bake.py now bakes each part from its own finished hi mesh, welded like the export.
  3. Even fixed, the classic template gives the whole torso front only ~220 px. So every part no clothing covers now wears the lineup's own mesh + 1024 normal atlas (BodyStagesR15.GSx.Bare; ids in bare_models.json). Covered parts keep the template mesh (clothes need its UVs; there the definition is the carved geometry). A worn skin keeps the template mesh (skins are painted for it).
- Tried 2x stronger normals: too dark in Roblox, reverted.
- Display figure (North Star) rebuilt from GS24 at 6'0" with the stage's own head; its head copy needed a weld (it fell out of the world).
- Owner: "head size should stay same throughout the entire progression. a 6'6 guy can have a 5'0 guy's head size." HeadScale 1 for every player stage, height and NPC (BodyService targetHead, NpcService blocky paths, GrowthSpurts.HeadPerAlter 0; Ned and Mo fixed). The Frost Titan statue (a giant monument, whole body x2.1) keeps its size.
- Owner: "fix gauntlet being too big". Gear.boundsOf measured a stage-body forearm (a rounded MeshPart) like a box, by its corner diagonal, and the cuff took 1.3x that: 3.6 studs on a 1.9 forearm. A stage-body part now counts as rounded (its box width), and a rounded arm's cuff is 1.1x: 2.24 studs. Shared Gear module, so players' gauntlets fit the same way.
- 17 Dec (round 11, saved v4286). Owner: "like the 3rd and 4th" (his hand-scaled North Star figure), "a thing at the neck like a throat", "why glossy", "clothes look buggy".
  - Shape: BodyProportions.SHAPE copies the figure's factors to every stage (upper arms 1.28x wide and set out by half the extra width, forearms 1.23x, chest depth 0.88x, thigh depth 0.915x, shin depth 0.935x; rig + Bare parts). GS24 vs the figure: within 2%.
  - Neck: the torso's neck ring stood in front of the head base. neckfix.py lowers it into a slope from under the chin (stages 0.8-1.4; 0.4/0.6 had none). lo_bake now bakes each part from its finished hi mesh (was the raw AI mesh), so the bare normals are sharper.
  - Gloss: parts under clothes have no SurfaceAppearance, so they were plain SmoothPlastic (shiny). They and the head now use MaterialVariant GA_SkinMatte (roughness ~0.9, image 109068659604768); the SA roughness is the same map.
  - New ids: bare_models.json / cloth_models.json (v8); the old ones are kept in *_v7.json. Template normal maps were not re-baked (no part shows them: covered = no SA, bare = atlas).
  - Clothes saw-tooth: NOT fixed. Cause: the classic template's panels are laid out for the stock box body; the bulging muscle mesh past the box gets squashed onto the panel edges (reuv.py), so hems tear and seam lines show. Splitting border triangles (reuv_split_try.py) didn't help. Real fix: clothes as their own meshes per stage (Blender), not classic templates on the muscle mesh.
- 17 Dec (wobble fix, saved v4288). Owner: "when npcs / players exercise, the body parts wobble around so much". Two client loops resized body parts every frame during lifts:
  1. StageBodyClient's contact solver (within 60 studs of the camera, near machines) cast rays from each part to the bar, bench and dumbbell boxes, and shrank and offset the parts to avoid clipping. Off: CONTACT_CAMERA = 0.
  2. MachineClient's rep pump grew the trained parts from the server's stock size, fighting the stage size. Stage parts now carry the StageBody attribute, and bars.sizeLocked skips them.
  Check: 13 NPCs and the player at the bench show 0.000 size change over 4 s. A scripted real rep could not be triggered: confirm with one bench rep in game.
- 17 Dec (player body, saved v4289). Players already wear Robloxian 2.0 (BodyService applyBody: bundle 311 parts, Body/Proportion 0, width/depth = height) on every spawn and refresh, keeping their head, face, clothes and accessories. Fixed: HeadScale followed the height scale on stage bodies; now 1 at every height. Check: the owner's avatar, user 1 (custom torso) and builderman all come out as the same Robloxian 2.0 torso with a 1.2-stud head, clothes and hats kept. Not done: a tank + shorts default for avatars with no classic Shirt/Pants (builderman has none).
- 17 Dec (player uniform, saved v4299). Owner: "change shirt to catalog 17424992678 tank top ... everyone has to wear that same shirt and pants ... not trainers and npcs". Every PLAYER now wears GymArcSafeTop (template 17424992648, already the default) + GymArcSafeShorts (97403092995181). BodyService drops the avatar's own Shirt/Pants/T-shirt and layered clothing from the description and in EnsureSafeClothes; a bought gym fit (CosmeticService "GymArcFit") stays. Trainers and NPCs keep their own clothes.
- Skin at the waist (owner screenshot): NOT fixed on big stages. Tried: (1) the UV step no longer uses the stock torsos' waist caps (kept, tpl v9 ids in BodyAIData); (2) black LowerTorso under our shorts (kept, StageBodyClient); (3) a taller/wider LowerTorso pad, UT UV clamps .608 and .52, wider display shorts: no effect, all reverted. The bare band is the UpperTorso's lower stomach: on the bulging mesh it gets template pixels the tank top leaves empty. We can't read that template (no asset permission). Real fix: our own uniform painted for the stage UVs, or clothing meshes.
- 17 Dec (waist + knee clothing fix, saved v4306). Debug colour template (image 97840032350701) on the display figure showed: the skin band above the shorts = LowerTorso faces on its crotch (bottom-end) square, which the shorts leave empty; the black bits in the knee crease = back-of-leg UpperLeg faces landing in the shorts' black band (the back island runs sideways). reuv.py now: no part takes its joint-end squares (LowerTorso neither end), and the UpperLeg's bottom 18% uses only the main leg island with v >= .42 (bare rows). Template meshes tpl v14 (cloth_models.json) on GS6-25 + display figure; BodyAIData ids swapped. Checked in Play on the 1.4 figure front + back knee; 1.0-1.2 use the same rule but were not shot (stage copies don't render clothes outside a character).
- 17 Dec (owner: "what happen to his hands? it looks messed up", saved v4311). Stages 0.8 and 1.4 had hands cut off half-way by fit_ai (hands resting on the thighs: a .45-.5 stud blob). handfix.py gives them the hand of the nearest good stage (1.0 -> 0.8, 1.2 -> 1.4), scaled by shoulder height (not muscle), hung from their own wrist. Re-baked; new ids: 0.8 bare 136936352941980 / tpl 95300114076191 / normal 110697573754492; 1.4 bare 89940579757425 / tpl 83630744657084 / normal 87550384351858. GS13-16 + GS24-25 hands swapped with the wrist joint kept, Bare normal maps + BodyAIData updated, display figure hands too. Checked in Play on Coach Dex (GS24): real fists. The clipboard trainer from the owner's screenshot was not found in Play to shoot.
- 17 Dec (owner: "make coach dex wear pants" -> "I meant the shorts", saved v4315): GymGoerService.makeCoach gives Coach Dex a Pants 'CoachShorts' = the players' black gym shorts (97403092995181). Play-checked.
- 18 Dec (owner: "hands still arent fixed" / "supposed to have the robloxian 2.0's hand", saved v4319): GS6-25 hands (rig + Bare) = the stock Robloxian 2.0 hands (from GS0), scaled by body height (Height/5.43), GA_SkinMatte, no normal map; wrist moved to 0.12 above the forearm bottom (centred) and the hand hung from 0.15 below its top, so it shows below the thick forearm instead of inside it. Play-checked on Coach Dex. Still open: the forearm meshes carry finger flaps near the wrist (armclean.py voxel opening ran out of memory; needs a lighter voxeliser).
