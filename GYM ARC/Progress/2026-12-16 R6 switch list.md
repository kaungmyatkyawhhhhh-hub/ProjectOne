---
tags: [gymarc, r6]
---
# R6 switch list (16 Dec 2026)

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
| Bodies, scaling, flip | body stages | no |
| Lifting | local_86ac8ba1 | no |
| Arm ladder | local_8da6947f | no |
| Inventory | local_a33e3d5e | no |
| Ambience/events | local_a8f39738 | **yes** (v4194: EventService, SkateClient, AnimIds.R6 + For, GymGoerService idles/walk) |
| Ranks | local_584a106a | no |
| Map | local_ddc25762 | no |
| Onboarding | local_10dccb89 | no |
| Auras | local_8192b071 | no |
| Money | local_bfb7ca03 | no |
