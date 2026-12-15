- 15 Dec, v4025 (MILESTONE COINS + FAIR ROLLS): new players get one-time coins for 10 reps / first set / first rank / first spurt / 3 exercises / first arm win (50-400, ~750 in 5 min, first bar 600). Aura roller has no rare-colour tease, gene odds shown by default, KEEP OLD gene after a roll, restricted players can't be prompted paid-random items, no can't-afford coin popup. Not Play-tested, not published.
- 15 Dec, v4020: STORE IN 4 TABS (money review): PASSES / COSMETICS (Robux auras + skins; internal id still "Auras") / BOOSTS (sections Coins, Boosts, Aura Rolls; + a Supplements card that opens the PUMP SHOP boost window, an Aura Rolls card that opens the roll window = odds first) / BUNDLES (Starter, Premium, Christmas Premium while XmasPass.Live and not owned). Old OpenShop names map (Coins->Boosts, Skins->Cosmetics). Gift tiles off on cards (product page keeps its gift). OfferClient TOO HEAVY pass card off. Backups ServerStorage.OldUI_Backup_15Dec.*_Before_4Tabs. Compile-checked only, not Play-tested, not published.
- 15 Dec, v4013: inventory MOTION from ChatGPT's spec (Art/UIKit/loadline_15dec/motion_spec_chatgpt.md): cards rise in on open, lift on hover, sink on press; equip = tape slap + clink + chalk + ring flash on one beat; take off = tape peel; tab content slides in by direction; counter roll; denied knock; ring breathing + knurl glint idle; reduced-motion respected. Not Play-tested, not published.
- 15 Dec (MONETIZATION REVIEW): pay-to-win and pressure products off sale (owners keep them), VIP prestige only, VIP + 2x Coins = 2.25x, quests get the coin boost, free crew create and Advent catch-up, trainer slots 3/4 earned at GS8/14, Holiday Pass merged into Christmas Premium, Starter Pack 79 honest, 5 new codes. Owner: set the new Robux prices on Creator Hub at publish (list in Decisions.md). Not Play-tested, not published.
- 15 Dec, v4007: inventory polish: Locker line under the title, chalk puff + plate clink on Wear/Equip/Use, lower rack clink on Take off/Hide. Not Play-tested, not published. [[Progress/2026-12-15 Simplify inventory and menus]]
- 15 Dec, v4000 (IRON CULTURE, owner: "no creativity"): ChatGPT paintover built into Loadline + inventory: plate-ring wells, IPF plate tier tags, WORN tape, knurled grip strip, pinned slab tabs, cropped ARC mark in every Loadline window header. Silver module deleted. Not Play-tested, not published. [[Progress/2026-12-15 Simplify inventory and menus]]
- 15 Dec, v3997 (EXTRA QUESTS): after the daily bonus, a claimed quest row becomes a new extra quest every 20 min (max 8 a day), paying half coins and no boost item, so 3 h/day players don't hit dead stretches. Checked in Edit only (compiles), not Play-tested, not published.
- 15 Dec, v3995 (UNLOCK PACING, ChatGPT simplify plan): GS1 ~2.5 min, GS2 ~5 min (LVL 8/13/26/38/49/60 for GS1-6), less early stamina wait; features open one at a time and are hidden until then (GS1 poses + arm wrestling, GS2 items + gear, GS3 trainers, GS4 daily quests, GS5 crew, GS6 events, GS7 genetics/auras/supplements, GS9 PvP), one LOADLINE "New · X unlocked" banner; saves from before 16 Dec keep everything; no paid popups in the first 10 min; first bar 600. Edit-checked only, not Play-tested, not published. [[Progress/2026-12-15 Unlock pacing (ChatGPT simplify plan)]]
- 15 Dec, v3993 (LOADLINE = GYM ARC's own UI look, replaces Silver's, owner: "copycat"): Shared.UI.Loadline; Theme/Kit/UIFonts levers draw it so every screen switches; inventory on it; Silver = retired stand-in (warns; ArmLadderClient still calls it). Kit.Bar fill crash fixed. Not Play-tested, not published. [[Progress/2026-12-15 Simplify inventory and menus]]
- 15 Dec, v3991 (RANK TOTALS CALIBRATED): WORLD BREAKER 6,300 / LEVIATHAN 10,100 / GYM GOD 16,000 / GODSLAYER 25,500 / THE UNKILLABLE 41,000 (the heavy-plate ceiling is ~43K after HeavyGrowth 1.59); secret ranks 56K-118K wait for the LV5-7 bars. Ranks 1-11 are unchanged. Earned ranks are kept.
- 15 Dec, v3984 (MONEY V2 PART 2): cleaning has a bend-down pose (PoseData ChoreBend) + a pop (sparkles, ring, +coins, sound); Riley, a quest-giver NPC left of the spawn, opens Daily Quests; MOST WINS daily prizes (top 10 fair arm wins a UTC day: 20K/12K/8K/4K, paid after midnight); PR payout hook PrRewards.OnPR (first PR 500, then 250, 10/day) waits for the lifting session to call it (PR quest hidden until DailyQuests.PrLive); heavy plates priced 210K-780K. Checked in Edit only (compiles, MapAudit clean for Riley), not Play-tested, not published. [[Progress/2026-12-15 Money system audit]]
- 15 Dec, v3973 (SECRET RANKS): 4 secret ranks above THE UNKILLABLE (BLOODIRON 138k, GRAVEBORN 180k, HOLLOW KING 230k, THE NAMELESS 290k) with ChatGPT wordmarks; shown as SECRET in the RANKS window and inventory until it is the next rank. Out of reach until the 16 normal totals are recalibrated for the heavy bars. Not Play-tested.
- 15 Dec, v3961 (OLD STYLE REMOVED AT THE SOURCE): Theme/Kit's look functions (panels, buttons, painted overlays, colours, fonts, bars) now draw Silver's style, so every old screen turns Silver at once; old art can't come back. UIBus.SetHudShown(id, shown) = per-button show/hide for the unlock owner. Backup ServerStorage.OldUI_Backup_15Dec. Not Play-tested, not published. [[Progress/2026-12-15 Simplify inventory and menus]]
- 15 Dec, v3958 (MONEY V2, Powerlifters-style): lifting pays no cash. Coins come from gym chores (trash / puddles / loose plates beside the machines, 40-70 each), 4 daily quests (2K-5K + a boost item each, 3K bonus), arm wins and events. Flat, grindy prices (gear 1.5K-50K, bars 2.5K-90K, plates 10K-150K, gene roll 10K max 10/week); Coach Dex is the one cash shop; coin packs are fixed amounts. Balances untouched. Checked in Edit only (compiles, quest picks), not Play-tested, not published. Owner to test: chores spawn and pay, quest window with 4 rows. [[Progress/2026-12-15 Money system audit]]
- 15 Dec, v3956 (SILVER'S UI STYLE + HUD SIZE RULE): new Shared.UI.Silver style module (brushed panels, corner brackets, Titillium caps, flat bar buttons). The inventory is in it now (no empty cards, no lone buttons, bars send you to Coach Dex's plate shop). Kit.HudScale rule: HUD text never under 13 px on PC / 10 px on phone; the player list on a laptop is 15.6 px names (was 12). Next: HUD layout + Stats screen + other menus in Silver's style. Checked in Edit only, not published. [[Progress/2026-12-15 Simplify inventory and menus]]
- 15 Dec, v3955 (RANK WORDMARK IMAGES): HEAVY HITTER and up use drawn ChatGPT wordmarks (11 images, ids in Progress/2026-12-15 Rank wordmark over the head.md) over the head, in the RANKS window and on the goal pedestal screen. A picture shows only once it has loaded (else the RankStyle font). The low 5 ranks stay as font text. Not Play-tested: owner to check on a phone that the images show (uploads were Pending review).
- 15 Dec, v4015: ranked PvP = FIND MATCH at equal strength (paid boosts don't decide it); MOST WINS counts only ranked PvP + fair NPC wins; 2x Coins/VIP no longer boost PvP wins. Not Play-tested. [[Progress/2026-12-15 Arm-wrestle ladder (50 opponents, PvP tab)]]
- 15 Dec, v3996: ARM WRESTLING window switched from Silver to LOADLINE (GYM ARC's own look); it was the last Silver caller. Edit-checked only. [[Progress/2026-12-15 Arm-wrestle ladder (50 opponents, PvP tab)]]
- 15 Dec, v3964 (ARM LADDER part 3, mechanics plan 7-8): 5 opponent styles (beginner/speed/endurance/technician/power), legends fight in 3 phases (SECOND WIND, LAST STAND), short rival lines, tier-clear bonus; server-judged circles (fakes do nothing), taps x0.6 capped 9/s, no fake win % (MATCH-UP words), PvP divisions for FIND MATCH, streak only vs near-equals. ARM WRESTLING window on Silver's style. Edit-checked only, not published. [[Progress/2026-12-15 Arm-wrestle ladder (50 opponents, PvP tab)]]
- 15 Dec, v3954 (ARM LADDER part 2): arm wins pay 100 + 10 x tier (110..200), first win 10x, legend first win 20x, all x coin boost (money session's rework: lifting pays no cash). Arm-room opponents have Silver's-style flat plates (READY % / LOCKED + power to go + bar / BEATEN) and grow 3% per tier. Checked in Edit only, not published. [[Progress/2026-12-15 Arm-wrestle ladder (50 opponents, PvP tab)]]
- 15 Dec, v3953 (SIMPLE INVENTORY, Powerlifters-style): one INVENTORY window, 4 tabs ITEMS / AURAS / BARS / RANKS, owned things only as simple cards (one main button + HIDE/SHOW chip), hover/tap tooltip with up to 3 stat bars, no filters. Removed: running-boost list (HUD has it), DNA tile (Genetics), aura shop tiles (Store/Roll), ALTERS + SKINS tabs, Physique GENES tab (opens Genetics). Same remotes, no save change. Checked in Edit only (PC + 844x390), not Play-tested, not published. [[Progress/2026-12-15 Simplify inventory and menus]]
- 15 Dec, v3950 (ARM-WRESTLE LADDER, Powerlifters-style): 50 opponents in 5 tiers (DAY ONE / BULK SEASON / GOLDEN ERA / MASS MONSTERS / TABLE KINGS), story boss at ★9 and a legend at ★10 of each tier (ZAZZ, SAM SULKY, ARNIE STRONGEGGER, RONNIE COLDMAN, BARRY WHEELZ final); new ARM WRESTLING window at the tables (LADDER: tags, win %, power vs power, rewards, WRESTLE; PLAYERS: challenge anyone here, FIND MATCH this server, W/L/streak, challenges on/off); your next 2 opponents stand at the room's tables with plates. Old 30-rung saves mapped, story BEATEN kept. Checked in Edit only (preview at PC + 844x390), not published. [[Progress/2026-12-15 Arm-wrestle ladder (50 opponents, PvP tab)]]
- 15 Dec, v3940 (RANK WORDMARK + 16-RANK LADDER): the lift rank is now the big premium wordmark over every head (own font per rank, metal/fire/ice finish, crest + glow + shine on top ranks only, no plates or images), then the gene line, then the name; the Hall of Fame crown floats above it. Ladder is now 16 ranks (UNTRAINED .. THE UNKILLABLE), grindy (GS25 ~ GOLIATH, top ranks weeks-months; hours are estimates, not run through tests/pacing), old saves keep their rank by id (liftRank v2). Secret ranks not built (need unlock rules). Checked in Edit only; not published. [[Progress/2026-12-15 Rank wordmark over the head]]
- 15 Dec: ChatGPT full Silver's lighting guide for GYM ARC saved (rectangular pools + continuous bay wash instead of polka dots, baked floor light, ceiling beams + 10x2 fixtures, palette, zones, phone budget, 25 mistakes, order of work). Not applied yet. [[Progress/2026-12-15 Silver's lighting guide (ChatGPT)]]
- 15 Dec, v3895 (SILVER'S MOOD LIGHTING): owner: "not vibey, moody ... no creativity" + Silver's shots + "same at night and day". Low-key hall: darker walls/floor, light pools + wall glows built in as decals (show at graphics 1), black ceiling with glowing strips, crisper grade, clock pinned to 21.5 everywhere, a colour outline on every player (yours white). Checked in Edit only (owner tests); not published. [[Progress/2026-12-15 Lighting fixed for graphics 1 (phone + PC)]]
- 15 Dec, v3885 (LIGHTING AT GRAPHICS 1): fixes the owner's "the lighting absolutely sucks!". Three stacked warm grades and heavy contrast had made the gym amber mud on phones; the grades are now near-neutral with a slight late-night warmth, contrast is lower and the fill is brighter (phone hall exposure 0.27 -> 0.45, street -0.40 -> -0.15). PC is a little less brown. Studio Play checked on the phone sim and on PC; not on a real phone; not published. [[Progress/2026-12-15 Lighting fixed for graphics 1 (phone + PC)]]
- 15 Dec, v3883 (ROBLOX PROMPTS): owner asked for Roblox's own ProximityPrompt instead of the custom one; every prompt is Default style now, the gold TRAIN button is gone. E checked on PC; phone tap not checkable in Studio. [[Progress/2026-12-15 Phone prompts fixed (TRAIN button, prompt switch, arm wrestle)]]
- 15 Dec, v3882 (PHONE PROMPTS FIXED): phones get a big TRAIN / WRESTLE button above jump that picks the nearest machine you can see (server runs that prompt's own guarded handler); PromptGate replaces 7 save/restore writers that could leave every prompt off for the session; arm wrestling no longer errors on sit (strengthOf nil). Studio Play on a phone sim; not published. [[Progress/2026-12-15 Phone prompts fixed (TRAIN button, prompt switch, arm wrestle)]]

- 15 Dec, v3887 (WALL CHECK): Pro back wall + mirror confirmed in the map (they had been loose in ServerStorage during another session's Play test); every side of the hall closed. Not published.

- 15 Dec, v3898 (WEST ZONE PASS): Starter half gets the ChatGPT/Silver's recipe: charcoal palette, thick beams, 6 concrete pilasters with gold bands + sconces, mirror bank, dark brick back wall, empty champion stage (waits for the new body). Not Play-tested, not published. [[Progress/2026-12-15 West zone pass (ChatGPT recipe)]]

- 15 Dec, v3899-v3903 (ONE FACILITY): the gym is one building to the owner's sketch (front glass on the street, walls all round, gaps filled); Pro Gym lock removed (everyone uses every machine); VIP + Members stay gated; arena moved off the centre path to a new back hall, North Star next to the entrance, 2 boss stages, cardio on the street glass, core zone back-left. Not Play-tested. Next: remodel all machines. [[Progress/2026-12-15 One facility (owner sketch + ChatGPT masterplan)]]
- 15 Dec, v3917 (EXTERIOR + ENTRANCE + ROOF + PUBLIC WALLS, ChatGPT spec): the building now has a concrete-pilaster storefront, a raised GYM ARC entrance crown with an open 24-wide portal and a canopy, a full roof with parapet, HVAC units, skylights and walkways, clad side and rear walls, finished public walls (HALL OF CHAMPIONS), a ceiling light spine, and 7 new architecture textures (GA_ArchConcrete/StandingSeam/CharcoalStone/RoofMembrane/DarkBrick/AcousticPerf/Walnut). VIP and Members were rebuilt to ChatGPT's spec in v3913. Not Play-tested.
- 15 Dec, v3906 (FACILITY TO CHATGPT PLAN): VIP and Members rebuilt as glass rooms at the back of the left wing (z -125..-68), public machines moved into the ChatGPT districts, arena front-left, leaderboards and PR bell on the back wall, owner-reported bugs cleared (brick walls, OPEN 24/7 sign, front mullions, snow through the floor). Not Play-tested.
- 14 Dec, v3863 (AURA ROLL): auras are now a tiered RNG roll (10 auras, Common 60% .. Mythic 0.5%, 1,000 coins/roll, 3 welcome + 1 per spurt free, pity 50/300); exclusives stay apart; 4 legacy auras are hidden unless owned. Robux products still need ids. Not Play-tested. [[2026-12-14 GYM ARC - Aura Roll (tiered RNG, exclusives apart)]]

- 14 Dec night, v3873 (EVEN SCALING): players now get BlockyBody, so no golden-ratio reshape. Width = depth = height = head at every height: 0.8, 1.1 and 1.4 at 4'0", 5'6" and 7'0", also after alter and respawn. Shells checked solid in close-up. Not published. [[2026-12-14 GYM ARC - Muscle shells round 4]]
- 14 Dec night, v3872 (MUSCLE SHELLS, round 4): the stock Blocky R15 never changes. Smooth muscle shells, one per part, are welded on top and grow through 7 SDF stages. GS0 = pure Blocky. There is a normal map and the skin is tinted. Bench at max does not clip. Still narrower than the paintover; the shorts are thin from the back. Not published. [[2026-12-14 GYM ARC - Muscle shells round 4]]
- 14 Dec night, v3868 (SMOOTH STAGE BODIES, round 3): the owner rejected the pads. Bodies now use the smooth BodyStagesR15 meshes on the 10 body parts only, with the stock Blocky head, hands and feet. Growth is smooth through 26 stages, and the skin follows the player's head colour. Contact squash is kept. Still far from the paintover: max too narrow, no grey shorts, thin legs, weak back. Next is a mesh re-sculpt. Not published. [[2026-12-14 GYM ARC - Smooth stage bodies round 3]]
- 14 Dec evening, v3860 (BLOCKY R15 MUSCLES): bodies are now Roblox's own Blocky R15 (stock head/hands/feet/joints) with smooth muscle pads that grow every set; the old custom stage bodies are off (Config.Body.StageOverlay=false, BlockyPads=true). Pads flatten against benches/bars/racks each frame so lifts don't clip. Play-checked on PC (idle low/mid/max, bench, squat); phone layout not emulated. Not published. [[2026-12-14 GYM ARC - Blocky R15 muscle pads]]

- 14 Dec evening, v3852: club rooms opened (glass band to the main gym, VIP street window, lit like the hall, THE CLUB sign); RECORD LIFT client disabled again (was re-enabled). Not Play-tested. [[Progress/2026-12-14 Club rooms opened + Record Lift off again]]

- 14 Dec evening, v3845-v3847: PR Bell doorway cleared; HALL RELIT FOR GRAPHICS 1: light concrete floors + lighter walls for everyone (Silver's Gym benchmark), low-end lift retuned. Not Play-tested. [[2026-12-14 GYM ARC - Silver's Gym at graphics 1 (lighting, space)]]

- 14 Dec, v3840-v3841: front-corner wall hole closed (x 43.5..46.2 above y16); GRAPHICS 1 LOOK: low-end devices now get a bright warm fill + exposure +0.33 inside the gym instead of being darkened (GymMoodClient phoneAmbient, PhoneGrade warmer, hall night fill warm). Not Play-tested. [[Progress/2026-12-14 Front corner hole + graphics 1 look]]

- 14 Dec, v3837-v3839 (ONE MACHINE DESIGN + WALL HOLE + EXTERIOR): every machine (hall + club) is the Pro design in matte black/chrome/brass, PRO badges gone; the open strip above the Pro back wall is closed; the street front is one glass storefront with a brass line and warm uplights, PRO GYM sign -> OPEN 24/7, club wing has its own storefront + THE CLUB sign. Not published, not Play-tested. [[Progress/2026-12-14 One machine design, wall hole, exterior]]

- 14 Dec, v3838 (town requests + walk fix): ONE big skate park (old + beach halves on one slab, x -164..44), sauna hut moved east, Runway 42 studs west beside the park (Config.Town.Stage X 70), Beach Road sand cleared, beach car park off the sidewalk, west park inside the town wall; ARM WRESTLE walk now steps you to the table after its 5 s cap (far machine rows were ~70 studs short). Not published, not Play-tested. [[Progress/2026-12-14 Town cleanup]]
- 14 Dec, v3829-v3835 (TOWN CLEANUP): Gem Mine cave rock terrain cleared; the old Golden Era / Gem Mine / Powerlifting sites are now asphalt car parks, a plaza and a pocket park (Town.LotFill, low-poly kit); dirt -> paving, west snow hills -> grass, floating wreaths and stray lamps stored (ServerStorage.TownLeftovers14Dec); the skate park grows onto the beach with a bowl, mini ramp, funboxes, rails, ledges, benches and lamps (Town.SkatePark.BeachExtension), sand + water's edge kept. Not published, not Play-tested. [[Progress/2026-12-14 Town cleanup]]

- 14 Dec, v3830-v3831 (MAIN HALL LAYOUT): the hall is organized in zones: front cardio row at the windows, promenade aisle, FREE WEIGHTS west / POWER middle / MACHINES east in straight rows facing north, main aisle from the door to the ARENA (arm-wrestle stage moved to the back hall), clear walkway to the club; old floor outlines, candy canes and clutter stored. Undo: ServerStorage.Tools.Layout14Dec.Undo(). Not published, not Play-tested. [[Progress/2026-12-14 Main hall layout]]

- 14 Dec, v3820-v3827 (replan build, ALL BUILT): Power Lifters-style arm wrestle (30-rung ladder, timing circles, pin zone, VS PLAYER, v3820); raised stage + walk + meet/PR bell in the main hall (v3823); late-night premium look: warm grade, night windows, charcoal/oak/brass palette, amber accents, Coach Dex counter, one tree + one light run, interior Christmas auto-removed 27 Dec 00:00 UTC, chill music (v3825); VIP pass text "VIP gym in every world (x1.2 on your strength)" (v3827). Not published, not Play-tested. [[Progress/2026-12-14 Replan build]]
- 14 Dec, v3822-v3826 (owner build): GS7-25 levels retuned to the pace targets (GS25 ~28 h, was ~20 min); ONE Trainer Agency with a pool picker ROOKIE / IRON / ELITE / HALL OF FAME (GS0/5/10/17); new bigger Members (74x45) + VIP (87x57) gyms west of the main hall through a club lobby, old front rooms stored. Arm wrestle ladder + stage = replan build session (v3820-21); late-night look in progress there. Not published, not Play-tested. [[Progress/2026-12-14 Owner build - pace, one agency, club wing]]

- 14 Dec, v3811-v3818 (REPLAN BUILD): 25 spurts to 7'0, 6 bosses on GS1-25 with one strength multiplier, alters off (rewards on spurts, old saves migrated), strongest lifter statue removed, one arm-wrestle stage + 6 roaming bosses with NEXT BOSS / BEATEN / GS tags, Beach / Powerlifting / Strongman / Golden Era / Gem Mine stored in ServerStorage.FutureWorlds (tutorial no longer goes to the Beach). Not published, not Play-tested. [[Progress/2026-12-14 Replan build]]

- 14 Dec, v3796 (ONE BIG GYM): Starter + Pro are one hall named GYM ARC, machines grouped by type, all open from the start. Story/guide texts still say Pro Gym. Not Play-tested by Claude.

- 14 Dec, v3794: Starter<->Powerlifting link is now 28 wide (racks moved, column removed). Owner wants ONE big gym like Silver's instead of linked rooms: plan in the one-gym study note. Not Play-tested.

- 14 Dec, v3792 (one-main-gym step 3): Starter/Pro/Powerlifting open into one walkable hall; locked players can walk in, machines stay locked. Not Play-tested by Claude.

- 14 Dec, v3791 (one-main-gym step 2): the 10-min meet is told to everyone and pays +20% on every main-floor machine. Not Play-tested by Claude.

- 14 Dec, v3790 (one-main-gym step 1): Starter/Pro/Powerlifting machines give your best weights + best gym boost (train with everyone, lose nothing); GymMinute analytics event. Not Play-tested by Claude.

- 14 Dec, v3789 (map-one-style part 5): beach + Beach Gym (grey floors, red/light shades) and Gem Mine (brown dirt -> slate) in the one map style. Not Play-tested by Claude.

- 14 Dec, v3788 (map-one-style part 4): the town is one city (pastel facades -> greys + oxblood brick, grey pavers, charcoal props, red neon); Hall of Fame, beach, Gem Mine kept. Not Play-tested by Claude.

- 14 Dec, v3787 (map-one-style part 3): every gym wall one tone (glass-wall headers, window units, entrance walls, street front were old blue-grey / grey / cream), street-front signs charcoal. Owner: the whole map may change (reworking the entire game). Not Play-tested by Claude.

- 14 Dec, v3786 (map-one-style part 2): checked at graphics 1: floor lightened to mid grey, black crumb mats -> plain grey rubber, Powerlifting brick -> charcoal brick, navy/gold signs -> charcoal + red edge, VIP racks white. Not Play-tested by Claude.

- 14 Dec, v3784 (map-one-style): the map is one style matched to the UI: every gym = light grey wall panels, black ceiling/steel, dark rubber floor, ONE red neon accent line, red station outlines; one shared colour grade for every gym (each keeps its brightness). Guide: [[2026-12-14 GYM ARC - Map style guide (one style)]]. Undo: ServerStorage.Tools.MapStyle14Dec.UndoAll(). Not Play-tested by Claude.

- 14 Dec, v3780 (gui-consistency): winter cone trees + Sled Pull machine removed; Coach Dex plate pictures are the real plate renders. Not Play-tested by Claude.

- 14 Dec, v3779 (gui-consistency): FOV safety net (NormalFovClient + StoryClient give-back); Coach Dex PLATES tab rebuilt with plate pictures; grey (Disabled) buttons visible again everywhere. Not Play-tested by Claude.

- 14 Dec, v3776 (gui-consistency): plate stand-ins removed completely (MobilePerfClient far plate/tire cylinders, PlateClient far / loading merged cylinder); owner: FPS cost is the muscles, never bring back plate LOD. FOV restored after the post-grow flex shot. Not Play-tested by Claude.

- 14 Dec, v3775 (gui-consistency): bottom height bar (GrowthBarClient) removed; tutorial lines show once (no 10 s repeats); guides and window tours wait for the whole tutorial. Not Play-tested by Claude.

- 14 Dec, v3773 (gui-consistency): tutorial no longer stuck after the bench (server refused the StopBench -> GrowthSpurt1 jump, so the save stayed at step 4 and the goal card never showed); Physique + advent calendar errors from the calm pass fixed (Theme.SetPiece sheen). Not Play-tested by Claude.

- 14 Dec, v3772 (gui-consistency): end-of-tutorial line names what to train (no more pointing at a missing Growth Spurt card); a closed window no longer hides the right column. Root cause of the missing card not confirmed (no Play). See [[2026-12-14 GYM ARC - GUI calm pass (every window)]].

## 14 Dec: GUI calm pass, Studio v3771 (saved, not published, not Play-tested)
Every window now uses the calm charcoal HUD look Codex made in v3767, through the shared kit (Theme surfaces/colours/buttons, Kit.Calm on every Kit.Modal open, GlassClient CALM, new CalmScreensClient for non-modal windows; lone tabs hidden). Big moments stay loud. Per-window list + test list: [[2026-12-14 GYM ARC - GUI calm pass (every window)]]. Backups: ServerStorage.Backup_GUICalm14Dec. Note: Codex had left Studio in Play (idle iPhone sim); stopped it. ThumbnailRigBuilder.RestoreTemplates errors (Config.StageMeshBackup missing); the 14 arm templates were checked intact by hand.

## 14 Dec: body work (Blender, no Studio change)
**Stage bodies on players (14 Dec, saved v3799, NOT Play-tested, not published):** every PLAYER now wears the R15 growth-stage rig (new LocalScript StarterPlayerScripts.StageBodyClient): stage = mean drawn look (MuscleG capped at 1, 0.10 fresh -> 1.0 at Alter 25) mapped onto GS0-GS25 with hysteresis; the rig is scaled so its neck sits at the player's real neck height (Growth Spurt height stays the truth); on each client the character's Motor6Ds get the rig's joints (scaled), the 14 stage pieces are welded on, the plain Robloxian parts are hidden, the player's own head stays. Server body, physics, widths and every script that reads part sizes are untouched. MuscleClient no longer draws MuscleRig muscles on players (NPCs, trainers, statues keep them). Switch: Config.Body.StageRigs (false = old bodies). Backups ServerStorage.StageBody_Before14Dec. v2 (saved v3800): CLOTHES = thin flat-colour fabric layers over the stage pieces (top on the UpperTorso: gym fit colour, else the tank top; sleeves on the upper arms for tees / pump covers; shorts colour on the LowerTorso + thighs); TRAINING = your own body's PumpGlow now glows the stage pieces (fit layer first), other players' stage bodies get the warm training tint + a rep pulse (new MuscleRig.OnFlash hook). Height cleanup (saved v3810, owner: "remove everything outdated"): Growth Spurts end at 6'0" (MaxHeightInches 72), so every stale 7'0" was fixed: loading-screen ruler now 4'0"-6'0", tip "Can you reach 6 feet?", the two Body Alter tips removed, Admin panel text, 91 comment lines in 41 scripts (backups ServerStorage.Outdated7ft_Before14Dec). Still alter-gated (for the progression replan): Strongman, Golden Era and Gem Mine open via Alters.Progress (their message now says 6'0" but still BODY ALTER). Owner 14 Dec: 25 Growth Spurts now (one per body stage GS1-GS25), alters out because their textures were ugly and complex. v9 (saved v3809, owner: "Yes, fix the fit"): stage-mesh overlay back ON over the Blocky body for players AND Blocky NPCs / trainers (StageBodyClient also walks workspace.NPCs + LocalTrainers with BlockyBody + MuscleG; their part colours become fabric layers; anchored NPCs placed down the joint chain on the client). Root cause fixed: AnimationConstraint attachment CFrames read back a hair off, so the exact compare re-captured our own stage joints as the originals every 0.5 s (skeleton creep); now a fuzzy compare + read-back store. Blocky rules (no stretching, head = height, Blocky NPCs) follow StageRigs alone. Edit-mode check on anchored dummies GS0/5/12/19/25: joints overlap 0.06-0.31, feet on the ground, height kept. Studio-only "[StageFit]" Output lines every 5 s report the worst joint gap on your own body. Earlier: v8 (saved v3807): Blocky trainers wear their outfit as part colours by coverage (TrainerService paintOutfit: sleeves none/short/long, legs shorts/long) and their BodyColors is removed (it repainted clones in skin = "trainers clothes are gone"). Owner noticed NPCs/trainers have no muscles on plain Blocky: muscle detail on Blocky needs the stage-mesh overlay fixed (StageOverlay), open. Earlier: v7 (saved v3806): ALL NPCs Blocky R15 (NpcService BLOCKY_ALL, BlockyBody attribute; BodyShape.ApplyWidths / ApplyProportions skip BlockyBody models; MuscleClient skips BlockyBody NPCs); camera zoom follows body height (new HeightCameraClient: spawn zoom = 12.5 x height scale, grows with spurts) for the owner's "tiny at 4'0" feel (Blocky and Robloxian are both ~5.2 studs at scale 1, so the body itself isn't smaller). Vanish: probe v1 saw on bench entry only PlatformStand (no part hidden / removed, torso on screen) and root jumps of 3-6 studs; probe v2 logs per frame the farthest body part, see-through and camera distance. Earlier: v6 (saved v3805): TRAINERS on Blocky R15 too (NpcService spec.blocky / BlockyBody attribute, outfit colours on torso + legs, no muscle meshes, no widening); players' HEAD scales with the height (owner: "why is my head so big when im small"); growth spurts grow width + depth with the height. Open bug: the body vanishes for a second entering / leaving an exercise; Studio-only StarterPlayerScripts.BodyVanishProbe logs "[VanishProbe]" lines in Output to find it (delete after). Earlier: v5 (saved v3804, owner: "turn off the body stretching"): plain Blocky players get no per-part widening (BodyService applyFrame skipped) and grow evenly: Width/Depth scale = HeightScale, BodyType/Proportion 0. Earlier: v4 (saved v3803, owner 14 Dec: "just set my bodyparts into the roblox blocky r15"): the stage mesh overlay is OFF (Config.Body.StageOverlay = false, StageBodyClient idle); players are plain Roblox Blocky R15, classic gym-fit shirts show natively, PumpGlow falls back to the plain parts, old muscle meshes stay off players (StageRigs still true). Earlier: v3 (saved v3802): FIX = the stage body never attached in Play (Roblox's avatar joint upgrade makes character joints AnimationConstraints, not Motor6Ds; StageBodyClient now reads/writes both); players wear the default Blocky R15 body under the stage (BodyService, while StageRigs is on); SKINS (alters are gone) = the worn skin's SkinStages SurfaceAppearance on the stage pieces (_T set on the torso). Known gaps for the owner's Play test: under a skin the stage's baked muscle normals are replaced by the skin's own, tank tops / stringers also cover the shoulders (the layer is the whole torso piece), the aura-stand 'you' copy and portraits that clone the character may double up, all 26 rigs download with ReplicatedStorage.
**R15 rigs v10 (latest, IN Studio, saved v3798, not published):** all 26 growth stages are R15 rigs at ReplicatedStorage.BodyStagesR15.GS0-GS25 (15 MeshParts + HumanoidRootPart, 15 Motor6Ds + RigAttachments, Humanoid R15, SurfaceAppearance colour + normal per stage, attributes GrowthSpurt/Height; heights 5.18 -> 9.17). Built by ServerStorage.ClaudeTools.BodyR15Builder + BodyR15Data (vault `Art/BodyMid/sdf/BodyR15Builder.luau`, data `BodyR15Data.luau`, Studio has a compact copy `sdf/r15/_data_compact.luau`); asset ids in `sdf/r15/ids.json` (26 models + 52 maps, group). Nothing reads BodyStagesR15 yet: next = MuscleRig / avatar hook-up. Owner should look in Play: big round delt caps at GS12+, faint seams at the cut lines, patchy briefs edges. Blend `body_r15_v10.blend` local only (114 MB).
**Growth stages GS0-GS25 v9 (latest, owner OK'd the GS25 giant):** `Art/BodyMid/sdf/build_stages_v9.py` maps the giant's 95 muscle eggs onto a skeleton growing from the exact R15 Blocky (5.18 studs) to the giant (9.17 studs, Blocky head size); muscles rise as broad domes (per-muscle stat sizes json supported). Game meshes 9k (GS0) -> 24k (GS25) tris incl. briefs + Blocky head/hands/feet, colour+normal maps in `sdf/stages/` (1024 to GS12, 2048 after). Lineup `stages_v9_lineup.png`. Blend `body_stages_v9.blend` is local only (>100 MB, rebuild with `sdf/blender_stage_bake.py`). Next: R15 split (arms rotated down to rest pose), Studio import under the Founder lock, MuscleRig hook-up.
**Final stage (GS25) giant v8, latest:** owner called the v7 big-mass giant "super trash"; ChatGPT painted over our render (`Art/BodyMid/sheets/gymarc_giant_paintover_v1.png`) and v8 is built to it: 44 overlapping muscle eggs per side, top-heavy wing arms, overhanging pecs, warm skin, SDF ambient-occlusion shadows. Game mesh 22k body + 2k briefs (+ Blocky head/hands/feet), colour + normal 2048 maps. Compare: `Art/BodyMid/giant_v8_game_24k_vs_paintover.png`. Script `sdf/build_paintover_v8.py` (sizes json per muscle stat), blend `body_giant_paintover_v8.blend`. Next: owner's verdict; then GS0-GS24 ladder from the same eggs, R15 split, Studio import.
Owner: the starter is the default R15 Blocky; Silver's Gym grows in blobs; the game needs ONE focus. Built **v8 smooth Blocky growth**: exact Blocky boxes + smooth muscle fields x growth g (0 = plain Blocky), 3,532 tris, `Art/BodyMid/build_body_morph.py`, glbs g000/050/100/170. Study + focus proposal ("Lift -> your Blocky avatar grows smoothly -> beat the next giant"): [[2026-12-14 GYM ARC - Silver's Gym body study + smooth Blocky growth + one focus]]. Next: owner picks the focus; then v8 into Studio (Founder lock, new asset IDs, MuscleRig base + per-muscle disp).

## Now (10 Dec night): v3551 READY TO PUBLISH (owner away, publishes on return)
Live = v3532. v3551 adds: EXP bank, slower look by proportions, one GUI scale, Shift Lock/Space-only/phone STOP, premium plates, plate gates = total EXP + x1.5 prices, NEXT card back, coins→Store, EXP leaderboards, coin packs fixed, auras restyle + EXCLUSIVE, PL details, North Star serpent/stand, tutorial text. Test list: [[2026-12-10 What to test (next version)]]. Rules: nobody Play-tests; no PC-control requests.

## Now (10 Dec): PUBLISHED v3532
In it since v3506: plain machine camera, tap-anywhere reps (no STOP/REP), PL plate list + bottom-left card, reps pop / low-stamina pulse / plate click, Record Lift + Holly + Store links removed, ribbon flicker fixed, music normalised, short numbers (1T), join one-fade + windows built on first open, leaderboards never blank, full top bar while seated + no Posing Stage tile, endless stars (~10 min a star at any count).
Next (building): EXP never resets (post-hof, EXP bank) -> slower muscle look by proportions, 100% at Alter 25 (north-star). Workers no longer Play-test; owner tests.

---
tags: [gymarc, handoff]
updated: 2026-12-09
---
# GYM ARC: current state (read first, update last)

Every session: read this first; at the end, rewrite it (short). Why things are the way they are: [[Decisions]].

## Now (9 Dec ~17:15 UTC): PUBLISHED v3506 by the owner (step 0 hotfix wave + part of step 1)
Plan = [[2026-12-09 MASTER step list (everything)]], one step at a time, owner says continue.
In v3506: set camera fixed (Classic camera mode, shakes return to base, orbit pivot stays on the lifter), other players' tags hide over the spawn banner, Physique one number, Trainers/Coach Dex fixes, music right after PLAY + volume slider, Gift Lift (LIFT! visible, taps count, payout), step-1 hold B (cameras every machine, full ROM, faster reps, squat bar on shoulders, muscle flash, grind), North Star display body widths, Store Coins tab lists all 4 packs, on-machine HUD = Mock C (slim right plate list, stamina always on, REPS·LB, seated declutter, toasts wait until STOP, HUD off on every stand-up).
Running: gym-games-study live replay of v3506 (results go into the MASTER list).
- 10 Dec, v3543 (plates-vip): plate requirement = top-bar total EXP (140K..6.4M), prices x1.5 a tier (100K..1.14M), PLATE SHOP card only when EXP + coins are both met. Compile-checked, saved, not published, not Play-tested.
- 10 Dec, v3615 (plates-too-heavy): UPGRADEABLE BARS part 1: 4 coin bars (15K..350K) = +5..20% rep speed, BARS row in the Plate Shop, card hint, bar colours on the barbell. Compile-checked, saved, not published. Part 2 (weight limit + bend, owner's late call) waits for founder numbers.
- 10 Dec late, v3616 READY TO PUBLISH (plates-too-heavy): BARS part 2: max load per bar on barbells (creak + strain + 'IRON BAR MAX 591 LB · GET A STRONGER BAR'), bend + whip, prices 1.5K/12K/50K/120K (bought ~11/44/104/249 min), old saves get their bar free. Compile-checked, not Play-tested.
- 10 Dec late, v3617 READY TO PUBLISH: bars renamed GYM / POWER / BLACK IRON / TITAN / JUGGERNAUT (realistic finishes), slower ladder 3.6K/44K/110K/320K (~20 min / 1.5 h / 4 h / 10 h).
Next: replay fixes, then step 1 continues (post-hof numbers/tutorial, north-star body grows per set, winter-gyms map, dup-systems step bar + chevrons). Bars (load cap + bend, [[2026-12-09 Upgradeable bars - study + proposal]]) = step 3.
Owner calls open: Iron Bar in the 49 R$ Starter Pack; Huge Coins gives ~12x fewer coins per Robux than Large mid-game (re-price?). Small: North Star display waist ~66% of shoulders (goal 60%).


## BLOCKER 9 Dec ~03:10 UTC: Roblox account moderated
An image upload (store art round 3, real avatar renders) returned 403 "User is moderated" and Studio dropped the GYM ARC place. No uploads and no Studio until the owner checks the account's moderation notice and the founder says go. Last save v3342 (serpent on shoulders), live still v3291, nothing published. Round-3 re-apply list: Art/StoreRenders/ids.md "Round 3" (~10 min once the account is OK).

## Now (8 Dec ~19:22 UTC): PUBLISHED v3291
9 Dec: owner spent $20 on ads -> peak 31 CCU for ~3 min, then back to ~8. Blockout thumbnail live as #2 + in a 5-thumbnail home test (read after ~7 days). To read: Ads Manager plays / cost per play / CTR for this run, and that cohort's session length + D1. Update: after ~7 h only $6 of $20 spent, CTR 4.6% (good) -> delivery is limited by the bid/targeting, not the creative.
Live since v3244: plates-only weights (LOAD BEST = real plate combos, no "Train X to lift 341"), award pills over heads removed, idle bars on PlateLook.Best, EXP/plate pace (gates x2 per tier, plate EXP x1.9 per tier: 2-26 min per tier, no 1B->2B wall), one-tap Store buy, Starter/Premium side card with X + new Premium art, arm-wrestle camera capped + wall/floor clamp for every opponent + GO TO waits for streaming, new-player pass (no auto-moves, GO buttons, Coral/Dex no overlap, TRAIN in current gym, locked-gate messages, no Dex timer lines, ROLL NOW once, one popup at a time, GENETICS tip -> MENU), gym entry banner (name + xN GAINS), admin panel (6 tabs, player picker, logged), side column fixed SHOP/TRAINERS/ITEMS/STATS/MENU, North Star round 2 (curved serpent, fixed max-build mannequin float pose, 1-slant rainbow, live stock), HUD uniform scaling (leaderboard + banner).
Not seen live yet: full-machine hint, ROLL NOW once, canes popup order, stray SKIP gone, NS with 2 clients/phone, 7 fixed-pixel popups, ultrawide roll overlap.
- 9 Dec, v3401 (post-hof): overhead tag in 3 lines (name+★title / rank / ALTER); a legend shows at least HEAVY HITTER. Saved, not published.
- 9 Dec, v3389 (post-hof): LEGEND BAR (gold bar / gold dumbbell handle from ★1), titles ★5 LEGEND / ★10 ICON / ★20 IMMORTAL over the head, Star Track title ladder, ClientData join-race fix. Spawn pedestal held for the owner (shots only). Saved, not published.
- 9 Dec, v3367 (plates-vip): held dumbbells are black steel with the tier only on the ring (no more "brown" heads). Plate-phase EXP follows the weight on the bar (share 0.867 to 0.981). Saved, not published.
- 9 Dec (v3359): weights are real weights only (no 101-104 lb steps anywhere; bars = plates only, - / + off on bars, server rejects odd picks); not published.
- 9 Dec (v3372, post-hof): LEGEND built (founder approved): Hall of Fame resets nothing; stars = entry + each plate tier LIFTED + Alter 20/25; old reset saves get their peak body back once (no peak: Alter 15 + 7'0" + level-880 muscles) and keep their old EXP/coin bonus as a floor; Fastest Run board = Most stars; MAX OUT star part capped at 10. 3 saves tested in Play. Not seen: Star Track screen itself (onboarding cards blocked it), phone size. Saved, NOT published. [[2026-12-09 After Hall of Fame - why it's tiring and the fix]]
- 9 Dec, v3441 (post-hof, STEP 1 Numbers): small per-rep numbers everywhere (+1 first rep), +cm taller per set, live height in the pill, multiplier line under STOP, FADE diminish GS6->Alter 2, plate shop Fix A/B (alter ladder x1.07), tutorial start at the bench + 3 reps per muscle. Saved, NOT published. Not seen: fresh-save start spot, phone check of the plate shop %.
Next: live check on phone; read numbers 10-11 Dec before the 12-13 Dec ads; 5-75 LB bumpers matte? (owner, unanswered).

## Earlier (8 Dec ~14:20 UTC): PUBLISHED v3244, the full Christmas update
Live: North Star limited stand (GL-style header, grey stock, white price, red Robux icon, sharp icons, "North Star Aura" with a Gemini figure icon), North Star Aura + Gauntlets as EXCLUSIVE and shown in Items, serpent dragon v5 (no limbs, thick body), Coach Dex big shop (detail pass, fixed 3D sign), owner hand layout, Santa hats on NPCs (refit loop fixed = the FPS/network fix), lighting box over the back hall, 28 SFX re-levelled + treadmill SFX, leaderstats +10%, hotbar max 9, Genetics hides the HUD + one multiplier size, Leg Press camera, STATS labels above the hotbar. North Star items end Sun 27 Dec 08:00 UTC.
**Next:**
1. Live check: join live, confirm v3244, no new errors, real phone FPS, treadmill volume by ear (owner).
2. Read numbers 10-11 Dec (D1, 5-min stay) before the 12-13 Dec ads.
3. Owed: dragon coil passes through bench plates on the flat bench; dragon body slimmer than the sheet near the tail.
4. Unpark absolute-zero (19 Dec limited) when the owner asks.
**Founder shift schedule is PAUSED (owner 8 Dec: usage).** Work only on owner asks; park idle workers.
- 9 Dec (v3277): award pills over heads removed (LIFT-OFF CHAMP, TITAN); name + one title kept; idle bars use PlateLook.Best; barbells live-checked; not published.
- 8 Dec (v3265): barbell weights are plate loads only (LOAD BEST = best owned plate combo, MAX/goal numbers plate-made, server step from plates); not published.
- 8 Dec (v3262): empty barbells now always show sleeves/collars/end caps (PlateClient); not published.

## Older notes (before the v3244 publish)
**8 Dec lighting + sound pass (saved v3226, not published):** back hall now lit like the gym (GymMoodClient box), 28 SFX outliers re-levelled, treadmill sounds added (in Roblox review), Ambience SoundGroup. See [[Lighting + sound pass 2026-12-08]]. Publish blocker cleared on this side.

**8 Dec ~04:00 UTC numbers read: the ads gate is NOT met; hold the ads.** D1 8.74% (5 Dec cohort, the newest readable; Roblox analytics is late, so v2780's own D1 isn't in), 5-min stay 37.5% (gate 45%), 0 new errors. Biggest problems: the first 5 minutes (39% leave before the tutorial ends), GS2 -> GS3 (71% lost), nobody shops or invites (91 Store opens a week, invite card 0.9% taps, Plate Shop 72 buy taps -> 1 plate). [[Founder queue]] re-ranked: first 5 minutes on top. Next read 10-11 Dec. See [[Data - 8 Dec (after v2780)]].

**8 Dec 02:00 UTC founder shift (2nd): Studio STILL HUNG** (get_studio_state times out; Claude may not restart it). Owner: end RobloxStudioBeta in Task Manager and reopen GYM ARC. Done without Studio: Saturday wave 3 is now the **Aurora skin** (Frost Giant would have been the 4th ice-blue skin); maps ready in `Art/SkinTextures/maps/skin_aurora_*`, study in [[2026-12-08 GYM ARC - Live data read + Saturday waves 3-4]]. First Studio steps once it's back: v6g + `patch_v12q_snow_title.lua` on v3121, then publish, then Aurora + Sparkler Dumbbells config.

**8 Dec 13:30 UTC founder shift: STUDIO IS HUNG** (Not Responding since 7 Dec 21:05; Claude may not restart it). Owner: end it in Task Manager and reopen GYM ARC; then re-apply north-star v6g + `Art/StorePasses/patch_v12q_snow_title.lua` on v3121 and PUBLISH. Live D1 is 5-8% (ads gate 10%): **hold the 300 USD of ads until the new build is live and its D1 has been read.** Live v2872 has no new script errors. Saturday waves 3-4 are now a Frost Giant SKIN (26 Dec, free) and Sparkler Dumbbells GEAR (2 Jan, 300 canes), queued. See [[2026-12-08 GYM ARC - Live data read + Saturday waves 3-4]].

**Owner, 7 Dec: about to spend 300 USD on ads. All DAU / conversion numbers so far (1,469 DAU, 0.24% payers) are BEFORE ads.** **Past peak (owner):** 150 USD of ads once gave 5k+ R$ a day, and it died after 3 weeks because no updates came. **Ship an update every week while the ads run.** Back then the game was cash-grabby and messy, and the like ratio dropped a lot; it has since been revamped. **Watch the like ratio as a guard rail during the push:** offers stay honest (real stock, real sums, no fake timers). Get the new first-buy items live before the ads start: PUMPED 39, AUTO + 2X EXP bundle 349, North Star limited (Creator Hub ids still needed). See [[2026-12-07 GYM ARC - Bundle, PUMPED entry pass, ads (sim + decision)]].
- **v3141 (saved, NOT published), plates-vip:** PLATES tab cards have one weight label (no pill), requirement ticks are drawn icons. See [[Decisions]].
- **v3138 (saved, NOT published), plates-vip: LIVE BUG "can't buy plates" fixed.** Server wrongly needed the Gem Mine (Alter 15) and the desk with no message; toasts were held under open windows. Plates now buy for everyone at Coach Dex; every refusal shows a reason. **Publish soon.** See [[Decisions]].
- **v3132 (saved, NOT published), plates-vip: BAR FULL.** A bar side holds only what fits (one rule, PlateLook.Fits): the rack refuses and greys, the bar never squeezes plates and has a spring collar after the last one, and the server trims spammed lists. See [[Decisions]].

**Founder shift 7 Dec 17:28-19:00 UTC: newest save = v2949 (NOT published). PUBLISH it from the main session (top of [[Founder queue]]):** launch gate PASSED on it (fresh player intro -> tutorial -> GS1 -> Benny -> Beach, funnel 01-13, 0 errors). It carries every worker save since v2872 plus: your trainer hides in story shots (was a gold ghost over you at Benny's call-out), he rests beside you instead of on the camera line, the daily-reminder sender no longer floods the Error report (416 of 416 new V2872 rows), NOTIFY ME re-checks before prompting. Live V2872 has no new script errors. See [[Decisions]] 7 Dec ~17:30.

**Auras v6 (christmas-saturday, saved v2977 + v2981, NOT published, waiting on the founder's OK):** every aura was rebuilt as real energy (shell, sparks, glow; paid / event / Mythic get spiral ribbons). Candy Cane gets striped ribbons and 3D canes, Blizzard gets ice crystals, and Blizzard has its own look. v2981 removed the stray streaks (wisp art -> soft haze, sparks -> twinkles) and re-rendered all 25 Store aura icons + 8 cards in the v6 look. See [[Decisions]] 7 Dec AuraVFX v6 and Aura v6 streaks.
**Christmas pills (christmas-saturday, saved v2978, NOT published, waiting on the founder's OK):** the SATURDAY DROP chip is now a red kit badge with a gift icon and a live countdown ("NEW AURA IN 4d 16h"); NEXT DROP is a green countdown badge; the canes pill is a green kit badge. v2989 (owner: v2983 "doesnt look good at all"): SATURDAY rebuilt as one lit showcase (aura cut-out big left; name, chips, canes, DAYS/HOURS/MINS flip tiles, EVERY SATURDAY page strip right). See [[Decisions]] 7 Dec Christmas pills + SATURDAY tab round 2.

**Store redesign + North Star stand (store-design, saved v2969, NOT published):**
- themed Store frame, rarity cards with perk pills, the North Star showpiece (real stock and end date), the AURA INFO panel;
- the SKINS tab turns on once `Alters.SkinPerks` exists;
- the North Star world stand by the spawn shows the player's own avatar wearing it, and its prompt opens the Store.

See [[Decisions]] 7 Dec store-design.

**North Star v3 (worker north-star, saved v2996 + Christmas colours v3000, NOT published):** now in CHRISTMAS colours (gold tree-top star, red sun, evergreen + red, snow white; lift kit too). the 799 R$ limited gives +100% EXP, 2X Coins, STARLIGHT and now its own LIFT FX kit. Its look is one whole Blender-MESH aura (ice star + gold sun orbiting each other on a tilted drawn path round the head, comet tails, crystal shells, ground sigil, collide burst), no particle layer; the lift-fx kit (30 meshes) is installed. Store card: 4 chips incl. LIFT FX + "Custom lifting effects only on North Star". Still to do: re-render the Store portrait (old look), a phone-size check. See [[Decisions]] 7 Dec north-star v3.

**North Star stand v2 + outdoor snow (worker north-star, saved v3014, NOT published, founder's freeze exception):** the stand now stands in the entrance hall where the Progress Mirror was (right of the gym door, back to the wall, door path clear). The podium and sign are one Blender low-poly mesh from a ChatGPT sheet (navy/evergreen tiers, gold trim, modelled NORTH STAR + LIMITED, star emblem, light ring, pine corners). The sign sits above the avatar's head and shows name, 4 perk chips (Kit.Tag), live stock bar, ENDS IN countdown, STORE > AURAS. The "blank board / bacon mannequin" was the Edit view (the client fills it in Play); Edit now shows the static words. Outdoor snow: BlizzardClient's camera emitter snows calmly outdoors all event long, off under roofs. See [[Decisions]] 7 Dec north-star stand v2. **v3 (saved v3018):** modelled navy/gold posts with pine swag, board fills (2x2 chips, big gold countdown), star B is a tumbling 3D mesh sun, calm snow = small crisp flakes. See [[Decisions]] 7 Dec north-star stand v3. **v4 (saved v3021):** moved to the owner's spot LEFT of the street doorway (by the REST poster / Muscle of the Day board); North Star stock now 100 (owner), ends Sat 19 Dec.
**North Star stand v5 (worker north-star, saved v3046, NOT published):** Gym League-style showpiece on a neon navy dais: 3 floating neon-framed boards that turn to the camera by yaw and bob (aura card, CUSTOM LIFT VFX still, boost board), 2 spinning Blender-mesh star swirls, bolts, sparks, feet ring, crystal shards (StandV5Client, Reduced Motion = calm). Tilted BUY 799 screen with an E prompt = the Store's LimitedBuy. Floating header: aura + kit icons, NORTH STAR, live 100/100, 799. The mannequin flexes with the lift kit every 4 s. The sign is scaled 0.85 so it clears the wall garland, and MapAudit is clean for the stand. Open: Gemini measured the board captions and the header count/price at 8-12 px, so they need bigger text for phones (queued). See [[Decisions]] 7 Dec north-star v5.
**North Star stand v6 (worker north-star, saved v3074, NOT published):** modern Gym League rebuild replaces v5: dark glass + thin red neon, full-bleed boards (product icon + lift art), dark STATS screen, green BUY 799 screen, HD swirl portals with particles/trails/bolts, glass header with live stock + real ENDS IN. Back sign and podium plaque removed. One shared slow bob. MapAudit clean, console clean. See Art/NorthStarStand/README v6.
**North Star v6b (worker north-star, saved v3089, NOT published):** burst v4 soft glow (core, red/gold halo, rays, sparks) above the head for every owner; aura perks = EXP +100%, Coins x2, Offline +100%, Show Prizes +50%, Spurt +15%, Starlight, Lift VFX (stamina/autoRep/boostTime go on the Gauntlets); 7-row STATS board moved clear of the avatar; deck lines gone; E prompt opens LimitedShop. Next: NORTH STAR PACK stand once the gauntlets exist. See [[Decisions]] 8 Dec.
**North Star v6c (worker north-star, saved v3097, NOT published):** stand WIDER along the wall (dais 14.2, the max between the doorway and the Coach desk), dark backing panel with a red edge, Muscle of the Day board + chalk moved left of the doorway, REST poster to the back wall, trash can to x 35; GL-style header (one framed aura tile, no plate); boards level with the mannequin, stats beside the right board; the mannequin wears the full-bright aura in its rest pose. Pack header ready (PACK = true after the publish). See README v6c.

**LIVE: v2872** (v2871 = WINTER LIFTS phase 2 + real materials, plus 3 live fixes).
- Live checks on v2871 found 3 fixes; done in Studio and saved as v2872 (NOT published): TOO HEAVY one number, RoofCameraClient keeps the camera under roofs, Dex portrait + Starter trainer art in the loading screen's first preload. Founder to publish.
- Error report: only 1 new warning since v2808 (one script ran over 15 s, 1 hit). v2871 rows not in yet (Roblox analytics delay). Re-read later (queue).
- **Saturday wave 1 BUILT, saved v2963 (NOT published):** the Candy Cane Aura (Epic, +5% EXP, 800 canes, its own peppermint art) in a new SATURDAY tab. It opens by the real date, 00:00 UTC Sat 12 Dec. The next drop shows as a plain date (Sat 19 Dec). Waves 2-4 go into `Config.Advent.Saturday`. See [[Decisions]] 7 Dec Saturday wave 1.

- **v2940 (saved, NOT published), plates-vip:** TOO HEAVY left the top-centre toast. The weight card now says "Too heavy! Max 591 LB, take plates off" in red. The deadlift white-out is fixed: trainer aura and stage lights x0.35, softer pump glow and flash, pendant over the bar 9 to 5. HUD panels fit at 8 PC and phone sizes (the owner's cut-off is not reproduced). See [[Decisions]].
**Owner phone test, 7 Dec evening: the open list (each with a worker; the founder publishes when all are done and tested):**
- **phone-pass:**
  - HUD on a wide phone: the "79/40" XMAS tile spills; BLIZZARD SOON is too big and can't be closed; HALL OF FAME text truncates.
  - BOOSTS row: floats over the character, its "PASS" labels mean nothing, and the frame is wrong with 2 boosts.
  - The hotbar overlaps SPRINTING / SKATE.
  - Progress mirror window: placeholder look, the HUD shows through, the world prompt shows.
  - The phone jump button makes a sound.
  - The loading screen PLAY button is off-centre.
- **great-xmas-event: DONE, saved v2890 (not published).** Titles gone (Frost Scarf is Climb step 1; Blizzard Boss owners get it free once), Inventory = ITEMS / AURAS / ALTERS / SKINS with GEAR inside ITEMS, Christmas window fits the phone, green BUY / READY!, 4 gift tiers + reward badges, kit OPEN! tag, OPEN ALL, footer fixed. The 4 toasts say "ITEMS > ..." again (v2903). See [[Decisions]] 7 Dec great-christmas-event.
  - **Still to do (founder):** the Saturday waves of 26 Dec and 2 Jan were titles; they need non-title items.
- **payer-conversion round 2: DONE, saved v2900 (not published).** Tempting AUTO REP locked button (green R$ tag), Store passes with new art + benefit lines + MOST BOUGHT, Starter card in the NEXT BOSS glass style (green buy), Shake Bundle / Endless Stamina out of the Store grid. Founder: Creator Hub free pass trials + Shop button. Next: Extra Trainer at slots-full, 2x Coins in CoinShort, bundle ladder, Aura TRY ON; ASK OWNER about alter skins. See [[Decisions]] 7 Dec round 2.
- **playtime: DONE, saved v2902 (not published).** ROLL NOW card at Growth Spurt steps (free and coin rolls, where you stand), COME BACK TOMORROW card at 30 min (was 10), guides 120/150 s apart, new Session funnel + Session_End event. Sim 9.1 → 12.7 min. Read after 3 days: [[2026-12-07 GYM ARC - Playtime study]] section 6. See [[Decisions]] 7 Dec Playtime push.
- **progress-bars:**
  - Progress bars have a see-through white slab on top (study and rebuild as a kit bar).
  - Placeholder chips: "5 LB", "x7", RARE/EPIC/LEGENDARY, +1 SLOT / 4TH SLOT.
- **plates-too-heavy:**
  - Show the next 5 locked plates (v2879).
  - The TOO HEAVY toast sits mid-screen and its wording is confusing.
  - The lift glow whites out the player.
  - Side panels are cut off at the screen edges.
- **armwrestle-ui:** Benny talk box redesigned; seat prompts and prompts during a match removed (v2878, done).
- **posing-runway:** the camera stays on the player during the 30 s wait (the owner likes the rest as it is).
- **ui-polish:** the overhead rank label 2x bigger.
- **payer-conversion:**
  - AUTO REP button not tempting.
  - Store passes basic (plus a stray white corner and shared pictures).
  - Starter card in the new glass style.
  - Study all of monetization, then fix / merge / cut each weak item ([[2026-12-07 GYM ARC - Catalogue and weak items]]).
- **store-pass-hero:** 8 new pass icons.
- **store-design: DONE, saved v2910 (not published).** Store PASSES + Starter card rebuilt to the ChatGPT target ("Premium Iron Arcade": steel cards, light behind the icon, green Robux buttons, hero stage + check rows; Starter card: product breaking the top, ONE-TIME, 4 content tiles). Checked at PC size only; phone sizes and Premium mode not yet. Sheets: [[2026-12-07 GYM ARC - Offer and store design study]].
- **store-design aura portraits: DONE, saved v2916 (not published).** Every aura icon is now the real in-game aura on our buff avatar, with a glow in the aura's colour (was 24 identical glass orbs). Ids in `Config.Auras.Portraits` (old orb kept as `OrbIcon`); used by Store AURAS, ITEMS > AURAS, Pump Shop. Store aura tiles no longer clip heads. Try-on already lives in ITEMS > AURAS (Store VIEW AURAS opens it). Art + renderer: `Art/AuraPortraits`. Weak ones (Shadow, Void, Inferno, Blood Moon) are small effects in-game too.
- **store-design offer cards: DONE, saved v2921 (not published).** PUMPED is the first PASSES card (new gold-bicep art, "+15% EXP forever"); the AUTO + 2X EXP bundle card (two icons joined by "+", "Separately <real live sum>", only for players who own neither part); North Star = first AURAS card with LIMITED tag, live "312 / 500 left", "On sale until 7 Jan", green 799 → server LimitedBuy, SOLD OUT / ENDED / "#7 OF 500" for owners, hidden while its product id is 0. All three stay hidden until the founder pastes the Creator Hub ids. Not done: a North Star card in the Christmas window.
- **coachdex-prompt:** "ITEMS" wording (v2884, done).
- **loading-screen: DONE, saved v2938 (not published).** PLAY centred on every device (root cause: GuiGuard disabled the safe-inset probe), per-side notch pad, Kit.Bar gauge, logo preloaded first + text fallback, logo/PLAY slam + clanks, heavy italic words, kit SKIP. PLAY 13.2 → 11.0 s (Studio). Left: key art arrives late (dark gradient); real-phone cold join not checked. See [[Decisions]] 7 Dec loading-screen.
- **thumbnails:** 4 new thumbnails live; read the click rates on 14 Dec.
- **Owner liked:** the frost gift icon, the Blender lifting VFX, and the new glass card style over the old gold frames ([[Owner eye]]).

Christmas update is LIVE. **Founder mode (owner away from 5 Dec):** Claude runs the game from [[Founder queue]].
**Saved v2813 (scheduled founder shift, 7 Dec 05:28-06:40 UTC, NOT published; on top of live v2808):** a 4'0" lifter's row no longer sinks big plates (up to 0.39 studs) into the platform on every gym: the bar stops at its floor rest and still travels; Gem Mine crystals moved off the deadlift plates. Deadlifts / OHPs were already clear. Ticked as already done: Barbell Row aura (v2806), roll hero shot, Studio lock rule, PC tour check. Next: publish v2813 from the main session; the Studio-impossible items (real-phone roll card art, live TOO HEAVY re-check, 2-player plates) wait for a live session ([[Decisions]] 7 Dec ~05:40).
**Saved v2883 (worker payer-conversion, 7 Dec ~23:30 UTC, NOT published):** Starter Pack on sale until bought (card from GS2 + 8 min), first-purchase bonus (+2 rolls + SUPPORTER title, gold seal in the Store), FirstPurchase / CoinShort / FirstBuySeal logging. Read the data 3 days after publish ([[Decisions]] 7 Dec "Payer conversion", [[2026-12-07 GYM ARC - Payer conversion study]]).
**Saved v2879 (worker plates-vip, 7 Dec ~22:55 UTC, NOT published):** plate column shows the next 5 locked plates, each with a kit tag saying what it needs (EXP gate, then coins). ([[Decisions]] 7 Dec ~22:36)
**Saved v2874 (worker plates-vip, 7 Dec ~22:40 UTC, NOT published):** plate menu taller on PC (down to just above BOOSTS) and STOP beside it, like the phone already had; layout reads still things only. ([[Decisions]] 7 Dec ~22:07)
**Saved v2798 (scheduled founder shift, 6 Dec 13:57-14:30 UTC, NOT published; needs the main session's publish, carries v2790):**
- The live TOO HEAVY / RECORD LIFT findings do NOT happen on the current build: loading past 130%, the TOO HEAVY toast (no stamina), locked-plate toasts, the +25% record cap and its stamina all checked in Play. The live test ran during the v2780 publish (old servers). Re-check live after the next publish (queue).
- Fixed: overloaded goal line says the next real step; record-lift FAILED flash says FAILED!; GO TRAIN no longer under the FAILED ring; no "E Roll trainers" prompt in roll reveals; Christmas string lights leave the lens in the normal camera.
- Open: Barbell Row heavy-aura white wash (cause found: LiftFX heavy aura), roll card art late on a Studio cold join ([[Decisions]] 6 Dec ~13:57-14:27).
**Saved v2817 (worker plates-vip, 6 Dec ~17:00 UTC, NOT published):** VIP / Members gyms use the current plates (ruby / diamond club plates removed), boost = your best gym's x1.20 (VIP) / x1.10 (Members); plates load up to a full sleeve (8 a side), lifting over your max = TOO HEAVY + the record-lift struggle (no EXP); the treadmill has no plate; pin-stack machines use − / +. ([[Decisions]] 6 Dec ~16:20-17:00)
**Saved v2849 (worker plates-vip, 6 Dec ~19:10 UTC, NOT published):** plates never go see-through: LiftViewClear skips any plate part (bar, rack, loose); other machine parts still clear the view. ([[Decisions]] 6 Dec ~18:51)
**Saved v2806 (worker studio-queue follow-up, 6 Dec ~17:45 UTC, NOT published):** on top of live v2800: ARM WRESTLE works on a card left open >2 min; the GENETICS/INVENTORY tip arrow hides the FREE TRAINER card + GO pill while it points; Dex's 'Tomorrow' line waits 4 s after any tap; bigger GO TO turn for giants (unverified in Studio: camera ignored CFrame writes); tour side-arrows avoid words; Barbell Row HEAVY aura deeper blue at 0.3. Dante dead-card NOT reproduced (Studio emulator). ([[Decisions]] 6 Dec ~16:00-17:45)
**Saved v2790 (worker studio-queue, 6 Dec ~13:00-13:56 UTC):** plates others see, kid / 7'0" deadlift bar, roll hero shot, 1 playtime toast, SNOWDAY code ([[Decisions]] 6 Dec ~13:00-15:30).
**Saved v2824 (worker winter-lifts, 6 Dec ~17:40 UTC, NOT published):** Christmas music in every area while the event is on (`Config.Sounds.XmasAreaMusic`, auto-off after the event); winter decor (tree, garland, wreaths, warm lights, sill snow) in the Pro and Powerlifting gyms, the only gyms without it ([[Decisions]] 6 Dec ~16:50-17:40).
**Saved v2856 (worker great-christmas-event, 7 Dec, NOT published): WINTER LIFTS teaches itself to new players** (blind kid test): no canes in the tutorial, a CANDY CANES! card on the first cane, the XMAS tile = next reward + "5/40", Blizzard says LIFT NOW / OVER + next time; fixed a new player's lost +5 ([[Decisions]] 7 Dec).
**Saved v2835 (worker great-christmas-event, 6 Dec ~17:50 UTC, NOT published): WINTER LIFTS phase 1:** every rep fills a cane bar (1 cane / 15 reps, first rep +5, golden canes), a BLIZZARD every 10 min in every gym (3x canes, +50% EXP, snow, top chip), one WINTER LIFTS explainer + HOW? in the CHRISTMAS window, progress bars on Rewards cards. Next: phase 2 (BLIZZARD CROWN 1,500 + 3 ladder items, HUD goal chip, Mega Gift presents with odds, Saturday waves), a snowflake icon ([[2026-12-06 GYM ARC - WINTER LIFTS great event design]], [[Decisions]] 6 Dec ~17:40).
**Live: v2808** (6 Dec ~16:10 UTC; v2806 + record lift grind/FAILED crash/LIFTED lockout animation): SNOWDAY code (to 18 Dec), group announcement posted. Game-page video + 7 ads ready in `Marketing/2026-12-06 Game page video/` (owner uploads). 8 Dec numbers read scheduled.

## In v2722-v2731 (6 Dec 07:57-08:40 UTC scheduled shift; [[Decisions]] 6 Dec 08:10 / 08:20 / 08:27 / 08:33)
- Bench lift camera from your FEET end (straight first, then 25° / 50°), steeper look, zoom pushed to 11 once if you were zoomed in close. Was over your head on the Pro Flat Bench.
- Plate rack opens with your best plate at the top (no sliver of the plate above).
- After every GROW the view turns back behind you (was stuck facing you: desk edge + plates at the lens).
- Preloads that did nothing (bare id strings): TrainerClient + 6 more (Genetics locks, run cards, plate digits, rank emblems, HUD tiles, Dex's portrait) now load ImageLabels. Roll card icons show.
- Spotlight (tours): arrow + word avoid panel edges and pills, not only words (Agency tour: under ROLL / MY TRAINERS).
- Coral lesson's GO TO TRAINER AGENCY button waits while you're on a machine.
- Next: publish v2731; the roll hero shot (head cut on big trainers, video check); Pro Gym GS4 -> GS5 -> Dante.

## In v2718 (6 Dec 05:58-06:45 UTC scheduled shift; [[Decisions]] 6 Dec 06:00-06:40)
- Live error fixed: `UIBus:88 attempt to index boolean with 'IsA'` (the only new error after v2703).
- Your coach no longer floats over / stands on the Pull-Up Bar frame (spot floor must match the lifter's floor; no cached fallback floor).
- Benny's tutorial challenge card is solid (kit "card" surface). The Agency quick-sell bin sits clear of the rarity word. No "CLOSE ▶ CLOSE" tour word. The hidden coach's speech bubble hides with him. Stamina clamps when the max drops (no "108 / 100"). The Agency window can't stay hidden under its blur.
- Spawn turned 15° left: Benny in view at join, not under the HUD column.
- Launch gate passed on v2718: fresh player intro -> tutorial -> Benny -> Beach, funnel 01-20, 0 errors.
- Next: publish v2718; Pro Flat Bench lift view (big trainer fills the top-left); post-GROW view at the Agency desk; Pro Gym GS5 -> Dante match.

## In v2693 (6 Dec, owner session + forks; [[Decisions]] 6 Dec)
- Plate prints drawn at 4096 and sharpened to 1024 (one print per weight, 45 = 77781784742192); 8 plate tiers (220, 240 added).
- Plate rack: free plate loading (your own plates stay), steady place (no moving with the camera), phone fits above the boost row; GROWTH SPURT strip dark and readable.
- Santa hat rebuilt from a design sheet, sits on the head (v2698: smooth plush, the droop wiggles on walk / jump). Leaderboards scroll, no tree in front (fork). Funnels: 8 + onboarding (fork).
- Not checked: touch scrolling of boards on a real phone; grip prints on a high-tier save.

## In v2690 (6 Dec, worker: exercise animations + lift VFX; [[Decisions]] 6 Dec "animations = the exercise")
- Players keep their OWN walk / idle / run / jump (AnimSwapService removed). NPCs keep Shared.AnimIds.
- Every lift family (Press / Squat / Hinge / Pull / Curl / Core) has a setup on sit-down, an idle on the machine, a rep with a strain hold near the top, and a CRITICAL rep (deeper coil, faster drive, a shaking hold, then the pop): `Shared.LiftMotion`.
- Lift VFX modelled + animated in Blender (`Art/VFX/lift_vfx.py`): CRITICAL = ring + lava crack + shards + gold aura + speed lines; heavy reps = faint aura + sweat drops; set done = steam. `Shared.VFX.LiftFX`. Test switch: workspace `TestCritical` (Studio only).
- VFX v2 built from a Gemini design sheet + build spec (roblox-3d-model-from-sheet): 3-layer crack, crest ring, slab shards, flame auras; Model 105420957548395.
- Bench / incline (owner): idle no longer dips the bar; feet go on the floor outside the pad, knees out; short avatars go up on their toes.
- Trainers (owner: "rework all trainers animation"): one motion module `Shared.TrainerMotion` (layered idle + own fidgets, a spotter that sinks with your rep, Clap / Pump / Cheer / Point / Wave gestures with anticipation), Bold walk / run, and a live trainer on the Trainers screen. Study: `Research/2026-12-06 Trainer animation study/`. Play-tested 6 Dec: the spot sinks with your rep (press / squat / hinge only), no errors. Published in v2698; trainer walk paces re-tuned for the new walk/run clips (no foot slide) in v2700. Lift VFX ring and crack resized to the key-pose sheet (`Art/VFX/sheet/liftvfx_keypose_sheet_gemini.jpg`).
- Not yet seen in Play by eye: squat / pull-up / curl setups (curves checked). Others don't see your CRITICAL yet (no server flag for them).

## In v2671-v2679 (6 Dec 02:00-02:55 UTC scheduled shift 2; [[Decisions]] 6 Dec 02:00 / 02:25 / 02:45 / 02:50)
- Coral -> Pro Gym played on a GS3 save at 844x390: story lines hide under the roll; NPC tags hide in story shots; boss / result / READY TO GROW cards solid (4% see-through); NEXT BOSS card says ARM WRESTLE at the boss; view turns behind you after a boss match; MY TRAINERS picture off the EQUIPPED line; spawn pad moved off Benny (8x12 at x 6).
- Lift view hides parts in the way whole (no 75% ghosts). MEGA GIFT LIFT: GO puts you between the canes facing the present, view turned, own tag hidden, LIFT bar holds the top lane.
- Spotlight arrow goes under a target when above would cover a word. Dex's come-back line waits 12 s of calm.
- Next on the top item: Pro Gym training -> GS4 GROW -> Dante.

## In v2665 (6 Dec 00:00-00:57 UTC scheduled shift; [[Decisions]] 6 Dec 00:25 / 00:45 / 00:54)
- GS6 GROW -> body alter played: NPCs right at the lens hide whole (big NPCs counted by their whole body; the fade rewrites 4x/s); the legend visit spot moved off the join camera to (-8, -44); READY TO GROW and boss challenge cards on the darker kit "card" surface; BODY ALTER READY no longer comes back over CHOOSE A CARD (only Show turns it on; it steps aside for other moments).
- GS2 -> Benny -> GS3 -> Coral played: no GO BEAT button when you're at the boss; the GO button waits for Dex's guide; NPC tags hide behind centre cards; the boss card is a moment (right column steps aside); the trainer's WORKOUT sheet hides with him; GO TO turns the view so the target stands right of you.
- Coral's "See you, rookie" and GS3 call-out shots seen clean.

## In v2650 (saved 5 Dec night; [[Decisions]] 5 Dec 22:10-23:45)
- Crunch Bench camera fix, window tours 19 -> 8 steps, GO TO AGENCY opens the Agency, match tags, story shot clear view.
- Next after publishing: 2-3 days later re-read Onboarding funnel step 09 and the like ratio.

## In v2630 (published 6 Dec)
- Real UV'd plate meshes in (owner approved the upload folder): flat faces, square edge, steel insert, GYM-ARC print as a SurfaceAppearance (PBR). All bar plates + 475 static plates swapped; hub cylinders gone. PLATE SHOP goal card shows the plate, not a coin. [[Decisions]] 6 Dec v2630.

## In v2627 (published 6 Dec, founder polish)
- Real plates and bars (study first), PBR gloss, GYM-ARC print, one PLATE SHOP (forge removed), drawn glyph icons, machine HUD controls (STOP, AUTO REP, GROWTH SPURT bar), Titan card art, plate shop locked look. [[Decisions]] 6 Dec v2627.
- Open for the owner: check the game-wide reflections (EnvironmentSpecularScale 1); test the joystick after STOP on a phone.
- Next: close-up polish pass of every screen, Christmas limited-grind items, like prompt timing.

## In v2598 to v2617 (5 Dec ~16:16 to ~17:30 UTC)
- v2617: the top live error (1,676x, MEGA GIFT LIFT "Pad is not a valid member", streaming) fixed. [[Decisions]] part 19.
- The "Out of stamina!" offer is logged now (StaminaOut); TRAINERS shows "!" while a free roll waits; Studio switch TestPlaytimeMinutes. [[Decisions]] part 18.
- The Trainer Agency desk's E prompt shows again: the Deadlift next to it reached the desk's standing spot; machines can set a shorter reach (PromptDistance attribute, Deadlift 6.5). [[Decisions]] part 17.
- GS6 GROW says what it unlocks (NEW: BODY ALTERS · UNIVERSE CHAMPIONSHIP); the right column hides for result, READY TO GROW and alter cards. [[Decisions]] part 16.
- One offer card at a time, none in the first 3 minutes; RECORD LIFT wording everywhere (was MAX OUT).
- Coral trainer lesson: Agency window always shows, Dex's box never on another card or window, spotlight words off other buttons, MY TRAINERS -> BEST EQUIP; result cards are moments; intro camera FOV fix. [[Decisions]] part 14-15.

## In v2595 (published 5 Dec ~15:52 UTC, after a batch test + re-test)
- Owner live notes: boost row wraps above the hotbar; overhead rank = RANKS wordmark; leaderboard comes back after Ranks/Profile and has a PROFILE button per row; MENU drawer no longer blocks camera / closes on outside taps; no free auto reps without AUTO REP; SPRINT button only on touch (PC: double-tap W hint).
- Weight card rework: fixed 5-row card, one goal line ("Train CHEST to lift 135 LB"), RECORD LIFT (was MAX OUT); machine prompts say just "Flat Bench · CHEST".
- Old animations reworked (lift curve, head, breathing, emotes, spotters, arm wrestling, poses); stock avatars get Roblox's Bold pack (head stays up when running).
- Plates glossier (no variant, Reflectance 0.25); whole-gym material pass (metal glossy, pads matte, 6,552 parts, rollback in ServerStorage).
- Hall of Fame card wording kid-clear; forever boosts say PASS / TALENT / PLUS / ON; own name tag stays hidden on a machine.
- Workers + batch testing: [[Progress/2026-12-05 Worker log]].

## In v2553 (published 5 Dec 11:33 UTC)
- 4 Dec:
  - the 3-video study (clippable MAX OUT fail, analytics events, console controls);
  - icons v3;
  - trainer body types and animations;
  - the early-game / tutorial TOP 15;
  - FPS pass 3;
  - POWER RING;
  - gym gains zones;
  - 145 flicker spots fixed.
  - See [[Decisions]] (4 Dec).
- 5 Dec plates:
  - one weight picker = the plate rack, everywhere (the tutorial too);
  - plates v6, glossy; the bar = the rack's plates;
  - plates named by weight (75 LB free; 100-200 LB forged grip plates);
  - PLATE SHOP at Coach Dex's desk (F);
  - the rack loads freely, with REMOVE;
  - phone layout fixed.
- 5 Dec playtest, fresh player to top-5 ([[Playtests/2026-12-05 GYM ARC - Fresh player to top-5 playtest]]):
  - one thing on screen at a time (windows and Dex's tour line count as moments);
  - a soft window shade;
  - fixed: windows could open as an invisible dot after the loading screen;
  - the broken "Strongest lifters" muscle wall is retired;
  - the card says "WEIGHT 2/12";
  - no LIFT-OFF in the tutorial;
  - intro / Benny / roll camera fixes.
- 5 Dec top-player pass 2 (same note, [[Decisions]] "last+3"):
  - STAR TRACK button in the Hall window (it was unreachable);
  - the Hall card beats the launch countdown card when you can enter;
  - alter question, ceremonies, story scenes and arm wrestling are moments: nothing opens over them;
  - news windows 2 minutes apart; Dex's line and story captions never sit on a window;
  - Kit fix: shrunk-to-fit text no longer 1.6x too small on phones;
  - Star Track stars in true tier colours;
  - arm wrestling: camera framed for big bodies, own name tag hidden, honest result line, readable opponent lines;
  - TITAN card clears the height bar; hotbar off on the runway; judges' tags apart.
- 5 Dec founder shift 1, GS2 -> GS3 at 844x390 ([[Decisions]] "founder shift 1" + "part 2"):
  - no ghost trainer at spawn; record banner / runway invite / toasts use the top lane;
  - recovery hint is a kit pill above the stamina bar; prompts say TRAIN;
  - Dex's come-back line names the reward;
  - after GROW: own tag hidden, Dex's box is a moment, SKIP below the box;
  - GROW camera shows the whole body; READY TO GROW waits for the join roll;
  - a loose-plate spot moved off the whiteboard's foot.
- 5 Dec founder shift 2: the launch countdown no longer hides the goal card (leads only in its last hour); phones preload Starter trainer portraits; UI icons preload. Runway NOT NOW checked.
- 5 Dec founder shift 3 (launch gate PASSED: fresh flow to the Beach, 0 errors, analytics firing; [[Decisions]] "founder shift 3"):
  - 10 taps = 10 reps (a stuck queued tap); Benny's challenge / match framing; opponents' tags hide at the table;
  - machine parts fade out of the lift view (LiftViewClear); rank-up hides the task card;
  - the 10 lift-rank emblems are in (RANKS window, leaderboard);
  - PLATE SHOP says "PLATE 4 OF 7" like its header;
  - GO TO seats you on the machine you picked; the roll cutscene fades a pillar at the lens; no standing on Benny's table;
  - GS3 run on a realistic test save: no dead stretch.
- 5 Dec founder shift 4 ([[Decisions]] "founder shift 4"): the strip says "LEGS FULL · TRAIN CHEST" when your machine can't fill the spurt; LiftViewClear works on every machine (plates, NPCs in the lens line); your trainer stands beside you in the lift camera.
- 5 Dec founder shift 5: WRESTLE prompt; Dex's line never over the opponent picker; no machine sign over GROW; racks and plates fade in the normal camera; boss tags lower; MEMBERS ENTRANCE sign fits.
- **Owner's real save:** a test (TestExisting without FreshPlayer) wrote test values into it on 5 Dec 08:59 UTC; restored the same hour from the 4 Dec 20:15 UTC DataStore version and checked. TestExisting alone is temporary data now.
- 5 Dec part 5-6: launch end to end (lens clear, HUD waits for the join window, toast order); after-launch NEW popup ("NEW: CHRISTMAS", GO TO the Winter Yard); [[Decisions]] "part 5", "part 6".
- Test attributes are cleared (FreshPlayer, Test*). RecordingMode / ReplayTutorial are false.

## Open
- **Needs the owner:** a real phone (ring, rack, jump button), a real controller, 2 real players, the F prompt for the PLATE SHOP by hand, v6 plates' FPS on a phone.
- **Owner, Creator Hub:**
  - the Christmas products (Holiday Pass 399, cane packs, restore-a-present);
  - the config keys, including Xmas_CaneMult;
  - the notify_key secret;
  - a bigger pack than 549 needs a new product.
- **Data (read 8 Dec):** D1 8.74% (5 Dec cohort), 56-day D1 6.39%, D7 1.29%, 5-min stay 37.5%, payer 0.21% (7 days). Full read: [[Data - 8 Dec (after v2780)]]. Next read 10-11 Dec. Analytics account in Chrome: HEINHEIN1922.
- **After launch:**
  - more plate steps (a ladder rebuild);
  - Duels (owner: later);
  - ads: a video on the game page first.

- store-design DONE 7 Dec (v2931): Store v3. Robux-only auras with full-bleed card art; OWNED = green ribbon, owned cards last; one 2x2 FEATURE card per tab; hero perks bug and no-id pass cards fixed; North Star count is real (500/500). Not published. Open: phone small-card size (a 3-column grid?), new pass art from the pass-art worker.
- store-design DONE 7 Dec (v2942): Store v4. v2 Gym League-style card art wired (20 keys + DNA x3); bundle 2 VIP + 2X COINS card + art; DAILY DEAL card (real countdown); owner-count line; NEXT chip on owned passes; GIFT button + player picker; COLLECTION shelf (PC only). Not published. Waiting on Creator Hub ids: VipCoinsPack, CoinsHuge, Deal_* x4, Gift_* x5.
- store-design DONE 7 Dec (v2998): Store v9. Aura cards: anime art, painted rarity frames/badges, Display names, name + price under the art (perk on tap). Not published. Open: hero panel still shows the old aura portrait; SKINS cards have tiny icons.
- 8 Dec (north-star): NorthStarFX v5 LIGHT (light, not parts) + stand v6d pack layout (PackMode=false; flip after ns-gauntlets' keys are live), neon darker, per-drop stand (AZ 19 Dec). Saved v3104.
- 10 Dec, v3590 (plates-vip, batch-3 #7): PR ATTEMPT moment (new plate tier, tap to LOCK IT OUT, holds the moment gate, max 7 per player and 1 per 3 min) + RANK UP folds into the NEW PR line. Compile-checked, saved, not published, not Play-tested.
- 15 Dec, v3921: player height cap 6'6" (owner: "our height cap should be 6'6" and not 7'0""). GrowthSpurts.MaxHeightInches 84 -> 78; the 25 spurt heights are re-spread 4'0" -> 6'6" (49..78, about +1.2 in each); requiredLevel and bonus unchanged. Also the leaderboard's seed Tallest is 78 and the admin text says 25 = 6'6". Backups: ServerStorage.Height66_Before15Dec. Saves above 78 clamp on load through GetHeight. Bosses stay under 6'0", Coach Dex 7'0". Not Play-tested.
- 2026-12-15: Silver's guide lighting build: see Progress/2026-12-15 Silver's guide build (lighting).md (saved v3924; Studio closed mid-test, check restore list)
- 2026-12-15: Silver's mood pass v3931 (dark concrete walkways, warm bay lamps reaching the floor, cool dim fill, no indoor sky light): Progress/2026-12-15 Silver's guide build (lighting).md
