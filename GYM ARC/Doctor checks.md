# GymArcDoctor checks (one row per owner correction; started 19 Dec 2026)

Code: `Roblox Playbook/Tools/GymArcDoctor.luau` (server) + `GymArcDoctorClient.luau` (client). Run in a screenshot-only Play on temporary data after every save. A FAIL blocks "done".
Rule: a new owner bug report gets a row here and a check that FAILS on it **before** the fix.

| Check | Catches (owner report) | Side | Status |
|---|---|---|---|
| Bodies.Head | head sunk into body (18 Dec) | client | written, not run |
| Bodies.Feet | NPC feet not showing (18 Dec) | client | written, not run |
| Bodies.Waist | torso not connected to legs while deadlifting (18 Dec) | client | written, not run |
| Bodies.Envelope | thing sticking out of elbow (18 Dec) | client | written, not run |
| Bodies.Tiers | neighbouring mesh tiers more than one step apart | client | written, not run |
| Clothes | NPCs naked while loading (18 Dec) | client | written, not run |
| Prompts.Usable | can't talk to Ned; no arm-wrestle prompt; F does nothing (18 Dec) | server | written, not run |
| Prompts.Lock | "Locked" at GS1 but still playable (18 Dec) | server | written, not run |
| UI.Overlap | screen packed; weight options on top of each other (18 Dec) | client | written, not run |
| UI.Centre | nothing covers the middle 50% while lifting | client | written, not run |
| Guide.Arrow | arrows overlap / point the wrong way; no arrows within 6 studs of the target (18 Dec; fixed v4387 + v4410) | client | written, not run |
| Bosses.Label | Sam Sulky says "Locked · Growth Spurt 1" at GS1 but F starts the match (18 Dec; fixed v4410); run at GS0 and GS1 | client | written, not run |
| Place.Health | instance count; backups inside the place | server | written, not run |
| NPC.Roam | roaming toggle really stops walkers (v4426) | server | written, not run |
| Lighting.GymLights | "the entire gym lighting never load" (16 Dec): GymLightsClient switched Pro's 89 lamps off while in Starter | client | written, not run (would FAIL before v4215) |
| Lighting.Fill | "it only lights up the one near me" (17 Dec): lamps carried all the light, far ones dropped in Play | client | written, not run (fill 0.69 before v4378 = FAIL, 1.00 after) |
| Headless | headless after using a machine (18 Dec) | client | written, not run |
| Trainer | trainer goes invisible (18 Dec; cause: the 27 Oct tutorial hide, fixed v4410) | client | written, not run |
| Chest | chest doesn't grow after lots of chest training (18 Dec): snapshot, server SetMuscle, +3% | server+client | written, not run |
| Stamina | stamina refills during a heavy rep (18 Dec): no rise between two rep drops of a set | client (server data) | written, not run |
| PrePlay | tutorial starts before Play is pressed (18 Dec; fixed v4376) | client | written, not run |
| Bosses | beaten bosses vanish / bosses not visible from afar (18 Dec): every story boss drawn at any distance | client | written, not run |
| Bosses.NpcHold (`GymArcDoctorBosses.luau`) | "i press f and i even click that button, it dont work" (17 Dec, v4377): every NpcPrompt HoldDuration 0 | client | written, not run (would FAIL before v4377: Ned 0.4) |
| Bosses.NpcPin (same) | "the F prompt was not on the character" (17 Dec, v4380): KitPromptOffset <= 2, drawn billboard SizeOffset 0 | client | written, not run |
| Bosses.Seen (same) | bosses not visible from afar (18 Dec, v4424): BossRoam model on the client at any distance, not hidden, name tag 120+ | client | logic run in Edit 19 Dec: 6/6 Persistent, tag 150 (Atomic + tag 25 before v4424 = FAIL); Play not run |
| Bosses.Hi (same) | "dont make boss disappear after beating ... friendly" (18 Dec, v4424): beaten = visible + BossPrompt "Say hi"; unbeaten never "Say hi". Server `TestStoryBeat = "Benny"`, wait ~15 s, run again | client | written, not run |
| Preview.Face (body-limbs, `D.Preview`) | limited-offer preview head has no face (money session, v4515 Play, 19 Dec): the PreviewBody head has a face Decal / face texture | client | written 19 Dec; FAIL confirmed by reading (stand Mannequin head: no Decal/SA/texture in Edit + Play); fix v4519 (face Decal on the Mannequin head); Play PASS = menus session's Doctor run |
| Preview.ArmPose (body-limbs, `D.Preview`) | preview muscle-shell arms hold a flex while the R15 hands stay low, arm and hand come apart (v4515, 19 Dec): hand within 0.15 of its wrist point, every arm shell piece inside its arm box + 0.5 | client | written 19 Dec, NOT reproduced: in v4519 Play the stand Mannequin carried no shell parts (only NSGauntlets welded to hands/forearms) and the shop could not be opened from the harness (start screen did not advance); needs the menus session's run with the shop open |
| Money.Offline | offline coins removed (money v4231): no "offline" text in PlayerGui or world signs | client | written, not run |
| Reveal (`D.Reveal`, `D.RevealBase`) | after a new Rare/Epic trainer's cutscene the TrainerRoll Flash stayed at 0.05, screen washed out white (money session Play test, 19 Dec): no Flash frame stuck under 1, no Roll* effect in Lighting once the reveal closes, CC/Blur back to the base taken before the roll. Repro: FreshPlayer, server `TestRollTrainer = "GESunny"` (an unowned Epic), roll 1, wait for the card, run `only = { "reveal" }`; close it, run again | client | FAILED on v4515 (flash stuck 0.05, Play 19 Dec); fix v4516 (GuiGuard easeIn skips reveal screens); PASS run owed by the menus session |
| Code.InlineComment | a `--` comment that swallowed code: Silver plate fields cut, game hung on "Getting the gym ready" (15 Dec v4049); OfferClient call cut off (16 Dec). Static, Edit: `Roblox Playbook/Tools/GymArcLint.luau` via execute_luau; FAIL = cut-close (code opens a bracket, comment closes it) or cut-entry (comment ends with a table entry) | edit (static) | re-run 19 Dec after v4520: **PASS** 0 FAIL, 116 WARN, 801 scripts, all read in full via GetEditorSource (MachineClient 288k, StoreClient 232k chars) |
