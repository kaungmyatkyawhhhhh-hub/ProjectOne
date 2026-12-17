# Boss / rival win feel (16 Dec, v4241)
Owner via Replan: polish the core loop's FEEL, no new features. This pass covers beating a boss, a rival or Noodle Ned. Saved in Team Create as **v4241**. Not published. Checked in Edit only: compile check over 780 scripts with 0 failures, and WinMoment loads by require. No Play test and no screenshots (owner rule).

The arm wrestle itself (tension, slam, ladder card) was done in v4239 by the arm-ladder session (`Shared.VFX.ArmFX`). This pass adds what story bosses, rivals and Ned were missing, using the same LOADLINE card (`ArmFX.ShowCard`) so there's one look.

| Moment | Tier | Effects | Sound |
|---|---|---|---|
| Noodle Ned lift-off | 0 | gold + ember sparks off you, light pulse; first win: a card "Beat Noodle Ned", +250 coins, Next boss | RivalWin |
| Rival beaten | 1 | sparks; LOADLINE card (quote, coins, title earned, Next) replaces the old small panel | RivalWin |
| Story boss (Benny 1 … Onyx 6) | 1–6 | more and bigger sparks per boss; tier 4+ (Hank, Magnus, Onyx) a soft gold wash | HofCheer (+HofBoom at 4+); on a first win, his fall plays the cheer |
| Boss card | | "Beat Hank": gym / strength line, reward in brass, worn reward in green, **Next boss: Magnus · Growth Spurt 20 · 3,000 lb total** (last boss: "The Hall of Fame is next") | |
| Rematch | | he says his defeated line, card "Beat Hank again" + who's next | |
| Loss / draw | | card "Lost to Hank": "So close: 12 more strength." (≥85% of his strength) / "He's stronger: N more strength to go." / "You were stronger. Tap faster and hit the circles." + Next step "Train your arms, then rematch any time." Replaces the old red toast. | RivalLose (as before) |

- New module: `ReplicatedStorage.Shared.VFX.WinMoment`: `Play(tier, {cheer})`, `BossTier(Story, id)`.
- **No FOV punch and no camera kick** (owner rule): WinMoment never touches the camera.
- Throttles: Reduced Motion gives half the sparks and no wash; phones get half the sparks; one moment per 1.5 s; one card at a time (ArmFX replaces its card). Your own BossBanner no longer shows on your screen, because the card already says it (`BossGateServer` sends `userId`). Everyone else still sees "X BEAT HANK!".
- Server: StoryService's loss Result now carries `you` and `him` (strength).
- Changed scripts: StoryClient, BossGateClient, RivalClient, StoryService, BossGateServer. Backups are in `ServerStorage.BossWinFeel_Before16Dec`.

## Owner should test (Play)
1. Beat Benny the first time: his fall, then sparks on you, then the card with "Next boss: Coral · Growth Spurt 5 · 300 lb total". Check that no "YOU BEAT BENNY" banner shows on your own screen.
2. Lose to a boss: the card says how close it was, and the next step.
3. Ned's first lift-off and a rival win: sparks plus the card.
4. Hank or later: the gold wash shows under the card. Turn on Reduced Motion and check there's no wash.

## One name tag per NPC (v4245, 16 Dec)
Owner, on Benny: "There is 2 nametags texts too, just keep the one in 2nd pic". Each boss, rival and Noodle Ned now has only the single italic NameTag (NpcService's).
- **Story bosses:** the "BENNY / THE NEW KID / LOCKED · …" tag stack (StoryClient) is gone. His state is now on the Arm Wrestle prompt: "Locked · Growth Spurt 5", "Locked · 300 lb to go", or "Arm Wrestle" when open. The taunt bubble is still there within 12 studs, and the next boss's gold outline is unchanged.
- **Noodle Ned:** his tag stack (BossGateClient) is gone, and he gets a copy of the standard NameTag, "Noodle Ned" (he had none before). The prompt reads "Noodle Ned · always weaker than you" with "Lift-off · free win", or "Rematch" once he's beaten.
- **Rivals:** the small "RIVAL" tag (RivalClient) is no longer shown, since their prompt already says "<name> (rival)".
- Compile check: 780 scripts, 0 failures. Saved as v4245; not published.
- **Owner should test:** walk up to Benny (one name only; the prompt shows the lock), Ned, and a rival.

## NPC prompts only up close (v4272, 16 Dec)
Owner, on a shot of Benny's prompt over the flat bench: "His proximityprompt is showing from very far away".

| Prompt | Was | Now |
|---|---|---|
| Roaming boss BossPrompt (StoryClient, on his HumanoidRootPart) | 16 studs | 8 studs |
| Stage boss StoryPrompt (StoryClient) | 10 | 8 |
| Noodle Ned LiftOffPrompt (BossGateServer + client) | 9 | 8 |
| Rival RivalPrompt (RivalService) | 8 | 8 (unchanged) |

- New module `ReplicatedStorage.Shared.UI.NpcPromptGate`, client only:
  - **machines win:** while any other prompt (a machine or station) is in range of you, the boss, rival or Ned prompt hides;
  - **tutorial:** a locked boss's prompt is hidden entirely while the tutorial runs (`UIBus.TutorialTarget` is set);
  - it only turns prompts off, and gives back only what it took.
- The prompts sit on the NPC's own HumanoidRootPart, so distance is measured from the NPC. No chest attachment was needed.
- Line of sight was left off. These prompts sit inside the NPC's own body, so a sight check could be blocked by his own torso, and I can't verify that without Play. The 8 studs plus machines-win cover the bench case.
- Not changed: Coach Dex (8) and Riley (9). The quests-removal session owns those.
- Compile check: 780 scripts, 0 failures; the gate loads by require. Backups: `ServerStorage.NpcPromptRange_Before16Dec`. Saved as v4272; not published. No screenshot (owner rule).
- **Owner should test:** in the tutorial at the flat bench, no boss prompt shows. Walk right up to a boss, then to Ned: the prompt appears only within about 8 studs. Stand by a machine near a rival: the machine prompt shows.

## Parody boss roster + distinct looks (16-17 Dec; Studio save failed, see below)
Owner: "U havent done the boss reference changes to like zazz and stuff…", "riley should be changed to a reference too", "the bosses have to be different in characteristics like silvers gym bosses".

| Slot id | Now | Look | Pose | Corner |
|---|---|---|---|---|
| Benny | SAM SULKY, The Quiet Bulk (5'10") | soft wide bulk, grey tank, pale skin | Relaxed | SamSulky |
| Coral | ZAZZ, The Aesthetic Prince (5'7") | lean V-taper, neon teal tank, glowing pink cuffs, long hair, pink aura | AbsAndThigh | Zazz |
| Dante | CHRIS BUMSTEED, The Classic (5'9") | classic tiny waist, black set + gold belt/wraps, slick black hair, gold aura | FrontLatSpread | arena |
| Hank | ARNIE STRONGEGGER, The Golden Oak (5'10") | Golden Era chest/arms, retro orange tank, red-white wristbands | FrontDoubleBiceps | ArnieStrongegger |
| Magnus | JAY CUTTER, The Quad Stomper (5'7") | mass with huge legs, blue tank, knee sleeves, blue aura | BackDoubleBiceps | arena |
| Onyx | RONNIE COLDMAN, The Mass Monarch (5'11", final) | biggest everywhere, Christmas red tank, white belt/wraps, Santa hat, frosty aura + snow | MostMuscular | RonnieColdman |
| Riley | MIKE O'HURN, friendly titan (daily workout) | red-black set, sleeves + straps | - | - |

- Marcus (ambient) = TOM PLATTZ. Noodle Ned is unchanged. The ladder ★10 legends are KAI GREENLY, DORIAN GATES, FRANK ZAINE, BIG RAMEE and BARRY WHEELZ, so no story boss appears twice.
- All boss lines were rewritten in our own words (no catchphrases). Cliffs and Dex lines now name the next parody.
- Name lookups now use the slot id (ProgressClient, NextGoalClient, StoryService). Titles, onboarding, the intro speaker, "SAM IS TIRED!", "Sam gave up!", NameTags and the Riley prompt are updated.
- Checks:
  - compile check: 782 scripts, 0 failures;
  - require check of Story, ArmLadder, Titles, Onboarding and Rivals;
  - grep of player-facing strings: no old boss names left (analytics step names and save keys keep the ids on purpose).
- **Not done:**
  - **Studio save failed twice** ("Internal server error" from Roblox; the tutorial-audit session hit the same failure). The edits are in the open Team Create session; save again when Roblox recovers.
  - No lineup screenshot (owner rule: no screenshots).
  - The old story portraits (Config.UI) still show the old art; new ones wait until uploads are allowed again.
- Owner to test: each boss's look and pose in Play; RONNIE's Santa hat fit; ZAZZ's glow cuffs; corner walks; Mike at the daily-workout spot.

### Hotfix 17 Dec
- poseNow read AESTHETIC_GIANTS before it was declared, so every regular's pose errored in Play (body-stages session report). It now reads `GymGoerService.Looks`.
- Owner rule: the head is the same size at every height. makeGiant now passes HeadScale 1, with no HeadScaleFor and no headBoost.
- Studio save is still failing (Roblox internal server error). The fix is in the Team Create session only.

## Distinct looks round 2 (17 Dec, v4294-v4295, saved)
- I re-checked after the Team Create restart: the parody pass and the pose/head hotfix were all in the place.
- Blind "tell them apart" review (fresh subagent, letters only, no names). Round 1 scored **6/10**: the big red/dark guys (RONNIE, MIKE, CHRIS, JAY) blurred together. Fixes:
  - RONNIE: white Christmas tank with red belt, wraps and knee sleeves;
  - MIKE: bright red tank, his own long black hair, skin #D9A066, belt and straps (no knee sleeves, those are JAY's), a side-chest pose ("Poser" tag);
  - CHRIS: silver trim and a white glow, so ARNIE is the only warm one;
  - ARNIE: plain white wristbands;
  - CHRIS: a cockier taunt ("Cute arm. Come back with a classic one.");
  - SAM: green glow (orange tinted his grey toward ARNIE).
- Round 2 scored **8/10**, which meets the target. Every tank colour now differs: grey, neon teal, black, orange, royal blue, white and red.
- Left for later (no art or uploads yet): a rice-bowl prop in SAM's hand, a bigger leg mesh for JAY, and one spoken line for MIKE.
- No lineup screenshot: the owner rule bans screenshots of the game. The owner should look at the lineup in Play.
- Backups are vault files, per the new rule: `GYM ARC/Backups/2026-12-17/parody-bosses-r2/` (GymGoerService.luau, Story.luau, from before round 2).

- **17 Dec, v4303:** RONNIE COLDMAN no longer wears the Santa hat (owner, v4171: "remove the santa hat from all npcs"). He now has a clean shaved head; the white tank, red belt/wraps/knee sleeves and frosty glow with snow keep his Christmas look.

## NPC prompts on F, machines on E (17 Dec, v4361)
Owner, on Noodle Ned beside a machine: "i cant talk to this guy cuz the machine is there, i think talking to npcs should be F keybind and there can be multiple proximityprompts because of that". This replaces v4272's "machines win".
- `Shared.UI.NpcPromptGate`: every prompt on an NPC (a Humanoid model that isn't a player), plus the Trainer Agency desk prompt, now gets:
  - F (gamepad Y) and Exclusivity OnePerButton;
  - the kit's in-world prompt (WorldPrompt: a gold name pill and the F key, drawn at the chest under the name tag);
  - the tag "NpcPrompt".

  This covers prompts made now or later, by the server or by any client script, and the style is re-applied every 3 s. The "machine in range hides the NPC prompt" rule is gone. The tutorial-locked boss still hides, and the 8-stud range stays.
- `Shared.UI.WorldPrompt`: if an NPC prompt would sit on the machine's screen key (MachineKeyClient), it slides a bit more than its own width to the side, so both keys stay visible and tappable on phones.
- `MachineKeyClient`: the bossNear() workaround (the E key stepped aside for a boss prompt on E) is removed, since bosses are on F now. Machines keep E / TRAIN.
- No "press E" text for NPCs was found. Compile check: 0 failures.
- Not checked in Play: the owner rule bans Play tests and screenshots. Owner to test: stand at Noodle Ned beside a machine on PC and phone; E and F should both show, not overlap, and F should talk to Ned.
- Backups (vault files): `GYM ARC/Backups/2026-12-17/npc-prompts-F/`.

### URGENT fix 17 Dec, v4377: the F prompt did nothing
Owner: "i press f and i even click that button, it dont work" (at Noodle Ned).
- **Cause (mine, from v4361):** Ned's lift-off prompt had HoldDuration 0.4 s.
  - The F switch also moved NPC prompts to the kit prompt look, which draws no hold ring, so a normal F tap (under 0.4 s) never fired.
  - The kit key's tap began the hold and ended it on the next frame, which cancelled it.
- **Fix:**
  - NpcPromptGate sets HoldDuration 0 on every NPC prompt (a press);
  - BossGateServer sets Ned's prompt to 0 as well;
  - WorldPrompt's tap now holds for the prompt's own HoldDuration before letting go, so any kit prompt with a hold also works.
- No other NPC prompt had a hold. Gamepad Y is only taken by MachineClient while you are on a machine.
- Compile check: 0 failures. Not Play-tested (owner rule). Owner to test: at Ned, press F once and tap the key on a phone; the lift-off should start. Also check a boss, a rival, Coach Dex, and the E key of the machine beside Ned.

### 17 Dec, v4380: the F prompt stays ON the NPC
Owner: "the F prompt was not on the character and it was somewhere else".
- **Cause (mine, v4361):** WorldPrompt slid an NPC prompt more than its own width sideways whenever it would touch the machine's E key on screen, so near a machine it drew away from the character.
- **Fix:** the slide is removed (SizeOffset is always 0). NPC prompts on a root part draw at the chest, a little toward the camera (KitPromptOffset 0, 0.2, 1.2). The machine's E key stays on the machine.
- Compile check: 0 failures. Not Play-tested (owner rule). Owner to check at Ned beside a machine: the F prompt sits on Ned and the E key on the machine.

## Bosses visible across the gym, stay after a win, friendly to winners (18 Dec, v4424)
Owner: "the bosses also should appear even when they are not near you"; "dont make boss disappear after beating, they can just walk around the gym and they can be friendly to the players that beat the boss already".
- **Why they vanished:**
  - streaming was Atomic with a 64-stud minimum radius;
  - NpcCullingClient hid any NPC past 110 studs (70 on phones);
  - name tags had MaxDistance 25;
  - after a win your stage copy of the boss "broke up in gold".
- **Visible:**
  - the 6 story boss models (Workspace.NPCs Benny..Onyx, BossRoam) are Persistent, and their NameTag MaxDistance is 150. Other NPCs are unchanged, which keeps phones light;
  - NpcCullingClient never hides a BossRoam boss for distance, and a far boss stays on the Mid tier (still walks, effects thinned, never frozen mid-stride).
- **After a win:** he falls, then gets back up and gives his flex (FRIENDLY_POSE = his signature pose), the stage copy fades out softly, and the real boss keeps walking the gym. The roaming code is the npc-pathfinding session's (bosses use machines and go back to their corner 1 turn in 3).
- **Friendly F prompt:** for a player who beat him, it shows "SAY HI" and "<NAME> · BEATEN". He says a line from `Story.Friendly` (our own words, his voice) and flexes, with a 2.5 s throttle. Players who haven't beaten him still get the challenge or locked prompt. This is decided per player on the client, so one boss model serves everyone. The 8-stud range and the tutorial lock stay.
- Compile check: 0 failures. Not Play-tested (owner rule). Owner to test: beat Sam Sulky, check he gets up and walks off, press F on him for SAY HI; a second player still sees ARM WRESTLE; bosses visible from across the hall on a phone.
- Backups: `GYM ARC/Backups/2026-12-18/bosses-visible-friendly/`.
