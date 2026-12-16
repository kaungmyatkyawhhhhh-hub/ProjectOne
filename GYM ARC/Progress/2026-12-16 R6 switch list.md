---
tags: [gymarc, r6]
---
# R6 switch list (16 Dec 2026)

> **SHELVED (16 Dec, v4214).** Owner: "ok lets go back r15 robloxian 2.0 and use the old muscle meshes but fix them like ALOT, players hate how the muscles look". Config.Rig = "R15", Body.StageRigs = false. All R6 code stays dormant behind the flag.


Owner, 16 Dec: **"ok lets do r6"**. This replaces the same-day decision to stay on R15. Silver's Gym is R6; R15 elbow and knee splits break our muscle meshes, and R15 lift animations are harder to make.

**How the switch works:** ONE flip behind a flag.
- `Config.Rig = "R15"` until every area below reports **R6 ready**.
- Each session builds its R6 version behind `Config.Rig`.
- Then the body-stages session flips StarterPlayer to R6 in Edit, checks every area, and reports to the planning session.

**Rules for every owner:**
- Build behind `Config.Rig`.
- Don't flip anything.
- Take the Founder lock one at a time.
- Don't publish.
- Report "R6 ready" to the body-stages session.

**R6 part names:**
- Torso, Head, Left Arm, Right Arm, Left Leg, Right Leg, HumanoidRootPart.
- Motor6Ds: Neck, Left/Right Shoulder, Left/Right Hip, all in Torso; RootJoint in HumanoidRootPart.
- Grips: RightGripAttachment / LeftGripAttachment sit on Right Arm / Left Arm.
- R6 has no elbows, knees, hands, feet or waist, and no BodyHeightScale / BodyWidthScale. Scale by part Size and mesh instead.

**How this list was made:** a scan of every live script in place 80031260599632 (Edit, 16 Dec) for UpperTorso, LowerTorso, Upper/LowerArm, Upper/LowerLeg, Right/LeftHand, Right/LeftFoot, RigType, Body*Scale, HumanoidDescription, GripAttachment, Elbow, Knee. Backups in ServerStorage (*_Before*, Backups, Removed_*, ScriptBackups) are left out. The `U`/`L` counts below are UpperX/LowerX hits.

**Also check (not scripts):** NPC and mannequin models, Animation assets (every R15 AnimationId needs an R6 version), StarterCharacter / Animate, and accessory attachment names.

## Body stages session (me): bodies, scaling, flip
- ReplicatedStorage.MuscleData.* (Index, SnatchedLowerTorso, UpperTorso__Unified__cap)
- RS.Shared.BodyShape, BodyStages, LimbStages, MuscleMeshes, MuscleRig (UTorso24 UArm27 ULeg27), Outfit
- RS.Shared.Config.Body (+HumanoidDescription), BodyStages, Genetics, LimbStages, Muscles, AlterLooks
- StarterPlayerScripts: StageBodyClient (RigType), MuscleShellClient (RigType), BlockyMuscleClient (RigType), MuscleClient, AlterLookClient, AlterSkinClient, BodyVanishProbe (Body*Scale), HeightCameraClient (BodyHeightScale), BlobShadowClient, NeededGlowClient, HeadLookClient
- RS.Shared.VFX.BodyPump, PumpGlow, GrowthFX
- ServerScriptService: Server.BodyService (BodyHeightScale ×3, HumanoidDescription ×3), GeneSpecRegen (Body*Scale), Server.CosmeticService, Server.MirrorService (RigType, HumanoidDescription)
- ServerStorage tools: ClaudeTools.BodyR15Builder / BodyR16Builder / ShellInstaller, _Builders.ThumbnailRigBuilder (RigType), _Builders.GFXPoser
- StarterPlayer avatar type flip (last)

## Lifting (local_86ac8ba1): lifts, held weights, machine poses
- StarterPlayerScripts: MachineClient (UTorso27 LTorso17 ULeg14 LLeg14, BodyHeightScale ×3, elbows/knees), HeldItemAnimClient, LiftVibeClient
- ServerScriptService: Server.MachineService, Server.ItemService (RightHand), Server.MealService (RightHand)
- RS.Shared.Gear (Right/LeftHand, LowerArm ×8), RS.Shared.UI.RepFeel (Right/LeftHand), RS.Shared.VFX.LiftFX (feet)

## Arm ladder (local_8da6947f): arm wrestle
- StarterPlayerScripts: ArmWrestleClient (RightHand, HumanoidDescription, elbows/knees), CourtClient (UArm, LArm, hands, elbows/knees; check whether it's yours or inventory's)

## Inventory (local_a33e3d5e): poses, emotes, avatar renders
- RS.PoseData (RightElbow8 LeftElbow8, knees)
- StarterPlayerScripts: PoseController (HumanoidDescription, elbows/knees), EmoteClient
- ServerScriptService: Server.ShowOffService (RigType, HumanoidDescription ×3), Server.PosingCompService (feet), Server.HallOfFameService (RigType, HumanoidDescription)

## Ambience / events (local_a8f39738): events and the walk set
- ServerScriptService: Server.EventService (RightHand ×3, LeftHand; Boulder drag, Farmer's walk)
- StarterPlayerScripts: SkateClient (full limbs)
- Idle, walk and run Animate set; gym-goer idles

## Ranks (local_584a106a): bosses, rivals, rank glow
- ServerScriptService: Server.NpcService (RigType, HumanoidDescription, Config.Story heights)
- StarterPlayerScripts: BossIdleClient (RightFoot, elbows), StatsLabelsClient (overhead labels on UpperTorso)

## Map (local_ddc25762): gym-goers, mannequin, stands
- ServerScriptService: Server.GymGoerService (NPC templates, hands/feet)
- StarterPlayerScripts: StandV6Client (elbow/knee poses)
- RS.Shared.VFX.NorthStarFX (hands), RS.Shared.VFX.PolarisCompass (UpperTorso); North Star mannequin model

## Onboarding (local_10dccb89): cutscenes, trainers, tutorial
- RS.Shared.VFX: IntroCutscene (elbows ×10, knees ×6), FutureYouIntro, TrainerStories, TrainerAura
- RS.Shared.TrainerMotion, Config.Trainers (HumanoidDescription), UI.CoachPortrait, UI.TrainerPortrait
- StarterPlayerScripts: CoachDexClient, TrainerFollowClient, TutorialTapsClient
- ServerScriptService: Server.TrainerService (RightHand ×9, HumanoidDescription)

## Auras (local_8192b071): auras, accessories, gauntlets
- StarterPlayerScripts: AuraClient, AuraStandClient
- RS.Shared.VFX: DragonAura (UTorso ×6), FrostTitanFX (feet), TitanMode (UArm ×6, LArm ×6, RightHand; gauntlets)
- Accessory attachment names on every aura/limited accessory

## Money (local_bfb7ca03): shop previews
- RS.Shared.UI.LimitedShop (elbow/knee preview poses)
- ServerScriptService: Server.PumpShopService (UpperTorso, RightHand)
- RS.Shared.VFX.RollCinematic (UpperTorso, UpperLeg)

## Duplicate to check
`ServerStorage.Shared` holds a full copy of ReplicatedStorage.Shared (the same R15 hits). Whoever owns a module should check whether this copy is live or a stale backup, and delete or update it.

## Status
| Area | Session | R6 ready |
|---|---|---|
| Bodies, scaling, flip | body stages | **flipped in Edit, v4213** (Config.Rig = "R6"; avatar type NOT flipped, see below) |
| Lifting | local_86ac8ba1 | **yes** (v4196: Shared.RigCompat, per-body RigType; lifts not play-tested on R6 yet) |
| Arm ladder | local_8da6947f | **yes** (v4200: ArmWrestleClient + CourtClient pose both rigs, CourtService uses AnimIds.For) |
| Inventory | local_a33e3d5e | **yes** (v4204: PoseController + EmoteClient fold onto R6, statues by Config.Rig, RunwayClient AnimIds.For) |
| Ambience/events | local_a8f39738 | **yes** (v4194: EventService, SkateClient, AnimIds.R6 + For, GymGoerService idles/walk) |
| Ranks | local_584a106a | yes (in v4194) |
| Map | local_ddc25762 | **yes** (v4198: GymGoerService R6 rebuild, StandV6 poseR6, NorthStarMannequinR6 + NorthStarRigSwap) |
| Onboarding | local_10dccb89 | **yes** (v4202) |
| Auras | local_8192b071 | **yes** (v4197: R6 fallbacks; see Auras note below) |
| Money | local_bfb7ca03 | **yes** (v4199: LimitedShop, PumpShopService, RollCinematic) |

## Notes from owners
- Ambience/events (16 Dec, v4194): CourtService, StoryClient, IntroCutscene and RunwayClient still read the R15 AnimIds directly. Their owners should switch to `AnimIds.For(model)`. CourtService goes to arm ladder; StoryClient and IntroCutscene to onboarding; RunwayClient to inventory.

### Ranks: R6 ready (16 Dec)
- **NpcService:**
  - `Build` makes R6 NPCs when the rig switch says R6. It reads a ModuleScript `Config.Rig` returning "R6", or `{Type="R6"}`, or `Config.Body.Rig`. With none of these it stays R15.
  - R6 NPCs are plain blocks scaled with `Model:ScaleTo(HeightScale)` and set back on their soles. The torso gets the shirt colour, and the torso and root collide.
  - `ApplyBody` sees an R6 NPC by its parts and scales it the same way, feet kept on the floor.
  - Edit test: height 1.3 gives a 6.5-stud NPC with 0.00 gap to the floor. ApplyBody to 1.6 keeps 0.00 gap.
- **BossIdleClient:** the breath, look, shift and lat flare run on R6's Neck, RootJoint, shoulders and hips, converted into R6's rotated joint frames. R6 has no waist or elbows, so those parts of the idle are dropped. It picks the rig by the parts the body has.
- **StatsLabelsClient:** the label anchors use R6's Torso, Left/Right Arm and Left/Right Leg, and the body's bottom is measured from the leg's sole (R6 HipHeight is 0).
- **Rank glow:** GlowTier and PlayerOutlineClient use Highlights only, with no part names, so nothing changed.
- Backups: ServerStorage.R6Ranks_Before16Dec.
- Note for the flip: in the same Edit test, an R15 NPC at height 1.3 measured 5.4 studs, against 6.5 for R6. Check NPC heights against players after the flip.
- Ranks (16 Dec, v4194): NpcService accepts Config.Rig = "R6", {Type="R6"}, {Rig="R6"} or Config.Body.Rig, and defaults to R15. **At the flip, check NPC heights against players:** an R15 NPC at height 1.3 measured 5.4 studs, an R6 one 6.5 studs.
- The flag module `ReplicatedStorage.Shared.Config.Rig` (returns "R15") doesn't exist yet. Lifting (lock holder) was asked to add it with its RigCompat save.

## Auras: R6 notes (16 Dec, v4197)
- No Config.Rig needed: every lookup tries the R15 name, then the R6 one, so it works on both rigs.
- Fixed: AuraStandClient (UpperTorso or Torso); TitanMode (torso x2, hand -> Right Arm, gold veins -> Right/Left Arm once each); PolarisCompass (R6 Torso +0.4 so it sits the same distance under the shoulders).
- Already fine: DragonAura (torso box, falls back to Torso), FrostTitanFX (Left/Right Leg), NorthStarFX hands, AuraClient part list.
- Accessories in ReplicatedStorage: Hat x2, BodyBack, Neck = all exist on R6. None to rename.
- Tested in Edit on a stock R6 rig: NorthStarFX, DragonAura, TitanMode (veins on the arms), FrostTitanFX build with no errors. The compass / serpent positions were not seen placed (they move on RenderStepped; check in Play after the flip).

### Money-system: R6 ready (16 Dec, v4199)
- LimitedShop: a preview body with Torso (no UpperTorso) poses with its 6 R6 joints. RootJoint stands in for Waist. The elbow bend folds into the shoulder (the double-biceps = arms up and out). Directions were checked numerically on an R6 rig.
- PumpShopService: the teleport height uses the leg height on R6 (HipHeight is 0 there). The VIP shirt band and badge, and Brann's apron, use Torso. Brann's hammer sits at the end of Right Arm.
- RollCinematic: the stand height uses the leg height on R6; the clothes colours come from Torso and Left Leg.
- Each change is a fallback that picks the rig it finds, so R15 runs the old code and nothing needs Config.Rig. Not Play-tested.
- Not mine, still to check: PlateForgeClient swings Brann's arm (it may look for RightShoulder / RightElbow); NpcService.Build makes the rig; MuscleRig on R6.

## Flip checklist (body stages, collected from owner reports)
- **Config.Rig exists (v4201):** ReplicatedStorage.Shared.Config.Rig ModuleScript returns "R15"; the flip = change it to return "R6".
- **Flag form:** Map reads Config.Rig as a ModuleScript (string or .Rig), a StringValue, or a "Rig" attribute on the Config folder. Ranks reads "R6", {Type}, {Rig} or Config.Body.Rig. Lifting, auras and money detect the rig per body. Use a ModuleScript returning "R6"; both readers accept it.
- **Play-check after the flip:**
  - lifts on R6 bodies (never play-tested);
  - the compass and serpent aura placement;
  - NPC heights vs players (R6 NPCs come out about 20% taller at the same scale);
  - Dex at 7.33;
  - PlateForgeClient (Brann's arm swing);
  - NpcService.Build rig type;
  - MuscleRig on R6 (mine).
  - an arm table, a ladder NPC and a court match (arm ladder, v4200).
  - onboarding cutscenes, trainers and the tutorial on R6 (v4202). Open: trainer emotes (Clap etc.) are R15 ids and will not play on R6, need R6 versions.
- **R15 to R6 joint tip (arm ladder):** convert a Transform with q * R * q:Inverse(), q = R6 motor C0.Rotation (not q:Inverse() * R * q).
- **Muscles on R6 bodies, the mannequin and NPCs:** mine (the pads bodies, still in progress).

## Onboarding R6 (v4202, 16 Dec)
Works by each body's own Humanoid.RigType, so R15 runs exactly as before until the flip. Trainer / Coach Dex / Benny rigs come from NpcService.Build, which already builds R6 behind Config.Rig.
- **Shared.PoseApply:** R6 joints (new `PoseApply.Target`). Shoulder = shoulder + half elbow; hip = hip + half knee, less the waist; RootJoint = the waist. This is the inventory session's planned "PoseApply R6 fold", done here (they were told).
- **Shared.TrainerMotion:** R6 goes through RigCompat.ApplyR6 when idle and ApplyR6Upper when walking. Tested in Edit on an R6 rig: crossed / clipboard / hips / guard stances and a wave while walking.
- **Posing:** CoachDexClient (lean / point / nod via ApplyR6). TrainerFollowClient: jabs, PoseData flexes via PoseApply.Target, R6 walk / idle / run (AnimIds.For), stand height from the soles (R6 HipHeight is 0).
- **Cutscenes:** IntroCutscene, FutureYouIntro, TrainerStories, StoryClient use AnimIds.For for walk / idle; sit drops and floor heights use the leg length on R6; feet are planted with the R6 legs; the Future You bar follows the R6 grip points.
- **Part lookups:** TrainerAura, CoachPortrait, TrainerPortrait, TutorialTapsClient and TrainerService props use RigCompat.Part (hand props sit at the bottom of the R6 arm).
- **TrainerService paint and marble:** cover Torso / arms / legs (sleeves only when long).
- **Not R6-ready, left as is:** trainer emote animations (Clap etc.) are R15 ids and won't play on R6; the code poses still work. Backup: ServerStorage.Backup_16Dec_R6_Onboarding. Not Play-tested.

## Inventory R6 (v4204, 16 Dec)
- **Shared.PoseApply** (built on onboarding's v4202 `Target`):
  - RootJoint now also takes the pose's `Root` turn, so BackDoubleBiceps faces away and SideChest turns.
  - New `IsR6(model)`.
  - New `R6FromRecord(model, record)`: the same fold for CFrame records (keys Root, Waist, Neck, RShoulder, RElbow, ...). It gives the same result as `Target`; checked on 4 poses.
  - New `RigType()`: reads `Config.Rig` and falls back to R15.
- **PoseController** (Show Off poses and the HOME pose): on an R6 body it collects the angles and blends the 6 R6 motors through `PoseApply.Target`. The R15 path is unchanged.
- **EmoteClient** (HighFive, Chug, VictoryWave): on R6 the pose's joint writes are collected and folded with `R6FromRecord`. Only the motors the emote moves change, so walking legs stay. Reset is the same.
- **ShowOffService and HallOfFameService statues** are built with `PoseApply.RigType()`, so they follow `Config.Rig` at the flip.
- **RunwayClient** uses `AnimIds.For(model).Walk`.
- **PosingCompService:** no change needed. Its R15 leg colouring finds no parts on R6, which is harmless.
- **No viewport avatar renders left:** HomeClient, StatsClient and GeneticsClient have none.
- **Checked in Edit, no Play:** all 7 PoseData poses on default R6 rigs, compared with R15 copies. Not play-tested.
- **Backups:** `ServerStorage.R6_Inventory_Before16Dec`.


## FLIP done in Edit (body stages, v4213, 16 Dec)
- **Config.Rig now returns "R6"** (saved, not published).
- **Avatar type (Game Settings > Avatar) NOT flipped.** It is a universe setting that goes live the moment it is saved, while the live game still runs R15 scripts. **The owner flips it to R6 at the same time as publishing v4213 or later.** Until then Studio Play spawns R15 players; to test R6 in Play, add an R6 `StarterCharacter` on the Server during Play (not in Edit) and `LoadCharacter`.
- **BodyService (players):** on R6 the height is `Model:ScaleTo(1.038 x height scale)` (stock R6 5.00 studs vs Blocky R15 5.19, so every height is unchanged); growth spurts rescale; the every-second reapply check no longer looks for an UpperTorso mesh on R6. Play test: R6 player 5.17 studs at stock, HUD 5'0", tank + shorts, no errors.
- **NpcService heights:** Build on R6 now matches the R15 heights: R15 NPCs are 5.19 + 0.78 (s - 1) studs after the proportion pass (scale 1.3: 5.41, was 6.5 on R6). ApplyBody (gym-goers, Coach Dex 88") scales linearly, s x 5.19 / 5, like R15's BodyHeightScale. `NpcService.R6Factor` exposed.
- **HeightCameraClient:** follows the R6 torso size for the zoom.
- **Muscle meshes:** Body.StageOverlay stays off (owner OK pending); the new anatomy-map bodies (build_anat.py) go in once the owner approves the look.
- **Still R15 after the flip (built outside NpcService.Build):** Noodle Ned, Riley, Mo, FrostTitanStatue. Owners: map / ranks / onboarding. The North Star Mannequin is R6 at scale 1.91 (9.55 studs).
- Backups: ServerStorage.R6Bodies_Before16Dec (BodyService; NpcService after the first height edit).

### Post-flip play-check list for the owner
1. Arm wrestling: sit at a table, play a match; then a ladder NPC.
2. Court: a full court match.
3. Auras: North Star compass and the serpent, placement while standing and lifting.
4. Lifts: every machine once (never play-tested on R6).
5. NPC heights: Coach Dex reads about 7'0" next to you; bosses under 6'0".
6. Onboarding intro, trainers, tutorial (trainer emotes like Clap are R15-only and won't play).
7. Brann's hammer swing at the plate forge (PlateForgeClient).
