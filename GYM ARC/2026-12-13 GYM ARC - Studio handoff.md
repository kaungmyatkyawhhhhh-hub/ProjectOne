# Gym Arc Studio handoff · 13 Dec 2026

Resume from Team Create save **3733** for GYM ARC, place **80031260599632**, experience **10769199336**. The updates were saved in Studio. The owner plans to publish the combined update.

## Studio changes through version 3733

- **Navigation and HUD** — The side column is Shop, Items, Muscles, and More. Trainers, Genetics, Stats, and Poses are in More. The column and drawer hide on a machine, and the column returns on exit. Verified the drawer and seated hide/exit behavior in the iPhone simulator. The Genetics arrow targets the actual drawer tile. GuiGuard bypasses HUD fade for top-bar layers and RightColumn. SpurtNeeds can open while seated and closes before Growth Spurt or Alter, but still needs an end-to-end tap-and-close retest.
- **Bar geometry and capacity** — PlateLook uses 0.175 studs for 5–100 lb plates (including forged 100). Forged 120–240 lb thickness compounds by 1.05 per step. Standard plates now fit 8, 10, 12, 14, and 16 per side across the five bars. Sleeve space limits loading. Removed the old weight cutoff, its stale MachineService caller, and the unused eight-plate splitter. Floor-lift posing no longer scales the bar or plate parts, and simplified rendering keeps round plates and fixed sleeves. Verified thickness and capacity in a Studio server and sleeve length on the starter deadlift after load/distance changes.
- **Strength and fatigue** — Bench, squat, and deadlift use exact loaded weight, a fresh strength ceiling, and relative-load stamina costs. Near the ceiling, a max single costs about 65% of full stamina, preserves the remainder for lighter work, and requires at least four seconds before another max attempt for that lift (including Endless Stamina). Failed lifts stall without reaching lockout or recording a PR. Heavy reps slow at lift-specific sticking points. Best targets eight reps from full stamina and is labeled Working Set on bench. The old generic effort label no longer sets the true Too Heavy warning. Bodyweight stations now increase stamina cost with actual added plates even at a 0 lb working tier. Unweighted reps retain baseline cost.
- **Progression** — The optional 65 → 95 lb bench goal shows after Growth Spurt 1 when coaching is quiet. Verified the card, 25 lb per side instruction, server PR event, and best-record update on a temporary Growth Spurt 1 save in the iPhone simulator. Existing Next Goal can recommend one attainable lift that raises the three-lift total. Early rank totals now include 600 / 900 / 1,250 lb for Gym Rat / Heavy Hitter / Powerhouse, with previously earned ranks preserved. Alter 5/10/15/20 grant upgraded bars; 10/15/20 emphasize arms, legs, and shoulders/back. Forged 120–240 lb purchase gates rose 20–32%. The existing meet runs squat, bench, and deadlift rounds and scores successful best attempts in all three. Verified round one starts, with a full meet/payout still pending.
- **Loading** — One barbell indicator loads pairs as progress advances. After the menu camera is ready it reveals the live flyover, with the Starter Bench as the initial shot. Skip to Play stays available during loading; Play is below the bar. Verified the loading and ready layouts in the iPhone simulator.
- **Recovery panel (3733)** — Tap the recovering stamina bar to open the darker card. “Rest to refill for free” is the heading. Verified the Studio preview shows “Refill now · R$5” and “Unlimited stamina · R$49” with the instant-refill and 15-minute descriptions. Prices come from the product configuration. No automatic offer on recovery.

## Highest-priority checks

1. Start a real fresh session on a physical phone. Reach Growth Spurt 1 and try 95 lb without a seeded save. Check first-rep motion, PR feedback, Next Goal while seated, and whether the player understands what to lift next.
2. Compare same-machine bar-only, Working Set, near-max, and failed lifts. Check actual server stamina drain and repeat the warm-up and heavy sets on a weighted bodyweight station. Confirm a max single blocks a second attempt while removing plates permits a lighter rep. Check that the exact loaded weight, display, and server agree on the earlier 495/605/750 lb deadlift repro.
3. Profile graphics level 1 on real mobile and PC in empty and crowded Starter Gym. The Studio iPhone-sized sample was around 15 FPS and is not a physical-phone benchmark. Shadow toggling did not show a reliable steady-state gain. Check aura sizing and plate geometry under streaming.
4. Play a complete three-lift meet and verify the podium and payout. Check existing ranks and Alter bar grants on old saves, and review visual clipping on the longest bar sleeves.


## Earlier changes through version 3702

- **All aura presets** — `StarterPlayer.StarterPlayerScripts.AuraClient` now compares named body-part sizes for aura rebuilds. Pose changes, accessories and effect geometry previously affected the character bounds and could trigger rebuilds. A Studio rig check confirmed that changing the pose and adding large effect geometry leaves the resize check stable, and that body growth changes it.
- **North Star** — `ReplicatedStorage.Shared.VFX.NorthStarFX` caps the floor-ring diameter at 4.5–9 studs and samples the floor every 0.08 seconds. Added local fill lighting to the stand mannequin in `Workspace.Gym.NorthStarStand`.
- **Starter Gym and plates** — `PlateClient` caches unchanged loads and displays simple plate geometry while detailed meshes fetch. It uses a 32/38-stud detail transition. Repeated seasonal decorations use lower mesh detail and fewer decorative shadow casters. `MobilePerfClient` also hides selected decorative wire and garland meshes on mobile.
- **Bench PR** — `NextGoalClient` shows the 65-to-95 lb bench goal, current best, chest-strength progress and the required plates when ready.
- **Loading** — `ReplicatedFirst.LoadingScreen` uses a barbell progress display with plates that light up. The larger button says **Skip to Play**. Studio logged that it appeared and loading completed.
- **Gem Mine** — Raised 32 low ceiling rocks by up to 3.5 studs. The entrance and floor are at their original elevations.
- **Growth and tutorial UI** — Removed `SpurtNeeds` from `GuiGuard`'s lifting hide list, raised its modal order, and close it before Growth Spurt or Alter starts. `ChapterTipsClient` switches the prompt from **Open Menu** to **Tap Genetics** when possible.

## Additional checks from the earlier pass

1. Playtest several ground-ring auras, including North Star, while walking, starting and stopping a lift, changing body size, and crossing floor transitions. Watch for flicker, size changes, or duplicate rings. Visual checks across presets and FPS impact are still unverified.
2. Reproduce the seated **Next Goal** tap with a loaded player. The prior Studio check did not open the modal. Confirm it opens while seated, and confirm the close button works after a Growth Spurt or Alter and leaving the machine. Check that **Tap Genetics** points at the actual drawer tile.
3. Check the Starter Gym on a phone and PC, especially graphics level 1. Confirm plates remain visible across distances and under cold asset loads. The initial matched Studio sample showed no frame-time improvement. Verify the bench PR card before and after unlocking 95 lb.
4. Check Gem Mine headroom from the entry and under the raised rocks. Check North Star preview lighting and the loading screen layout on a notched phone, including tapping Skip and reaching Play.


## Mobile performance handoff · Studio version 3755

Resume from unpublished Team Create save **3755** for place **80031260599632**. The mobile goals are **around 200k rendered triangles** at Starter Gym and **60 FPS (16.7 ms per frame)** on a physical baseline phone, including a crowded lift.

- Starter Gym streams normally now. Low-end clients simplify distant decorative tire stacks, machine display plates, and the North Star mannequin. They also reduce nearby machine badges, limit full-detail muscles to four nearby other players, and build simplified auras for up to three nearby other players. The local player's visual detail is preserved.
- Machine-sign rep listeners disconnect when a machine streams out. Distant sign anchors are released. Aura handles drop on character removal or when they fall outside the low-end budget. Repeated North Star and Ember previews returned to baseline object counts after closing. Multiplayer cleanup and repeated rep effects still need verification.
- The local character retained the same muscle rig while orbiting the camera and leaving the starter bench. The elbow gap fillers now fade as the arms straighten. Verified the fade and stable rig on bench exit.
- Spawn-view snapshots went from about **400k to 325k triangles**. Two recent Studio comparisons showed **10–14 fewer draw calls** in low-end mode across combined changes. The Studio bench sample remained near **67 ms per frame**. Neither the triangle target nor physical-phone FPS has been verified.

### Claude Ultra · Blender prototype

1. Make a lower-poly version of **one existing muscle set** for rendering **other players on low-end clients**. Start with an existing body stage. Preserve silhouettes, pivots, scale, material slots, and skin/clothing alignment. Keep source assets and upload the prototype under separate asset IDs.
2. Validate on at least a smaller and a larger physique and during idle, bench, squat, and deadlift poses. Check elbow and knee seams, especially when leaving a machine. Compare matched views before converting the other stages.
3. Handle auras in Studio first. Reduce overlapping translucent rings, beams, and particles before rebuilding geometry. Keep position, radius, and recognizability consistent across floors and character sizes.

### Verification before publishing

On a physical baseline phone, hold graphics setting and camera angle constant. Capture the same Starter Gym bench idle and lifting, empty and crowded, with other-player cosmetics enabled and disabled. Record median and p95 frame time, CPU and GPU time, draw calls, and triangles. Repeat enter, lift, stop, aura preview, respawn, and stream-out/back-in cycles. Check that effect and sign counts return to baseline and that nearby cosmetics remain readable.

### Art direction for Claude · Mid-game physique prototype

Make **one original mid-game Gym Arc body in Blender**. Target **2,500–4,000 triangles after triangulation** for all visible base-body and muscle geometry combined, including overlapping geometry that renders. Track hair, accessories, and aura geometry separately. Keep the current asset intact and use a separate asset ID if the prototype is imported.

**Direction.** A stylized strength athlete who still belongs in Gym Arc. Keep the simple Roblox face, chunky hands and feet, and visible muscle progression. Give the mid-game body a stronger back taper and a grounded stance. Reserve the most extreme size for high Alters. The reference screenshots show rounded shoulders and arms that sometimes read as individual pieces, especially in a bent pose. Sculpt the major forms together before adding definition.

- Blend the deltoid into the upper arm, narrow the elbow slightly, and taper the forearm toward the wrist.
- Shape the chest as a broad form under the shirt. Let the lats give the back its width and keep the waist readable during the deadlift brace.
- Give thighs an outer sweep and calves a taper. Preserve readable knees, planted feet, and grip contact during lifts.
- Keep the existing R15 joint positions, pivots, scale, and skin/clothing compatibility for the first prototype. Put topology into the silhouette and bending joints. Use restrained shading for small muscle separation and remove hidden shells where possible.

**Explore before committing.** Spend the first blockout on two quick silhouettes in the same Blender file. Try a compact, thick-backed powerlifter and a broader-shouldered athlete with a stronger taper. Sketch the differences with basic volumes and keep the one that reads best from behind and while lifting. Finish **one** prototype. Use references for anatomy, proportion, and posing. Build Gym Arc's own shape language. Keep one deliberate visual idea that makes this stage memorable, such as a distinctive upper-back silhouette.

**Review.** Compare old and new using identical clothes, neutral lighting, and the normal mobile camera. Show front, side, and rear silhouettes plus the deadlift brace, bench bottom, and squat bottom. Check wrist/bar contact, elbow and knee seams, and clipping. Report the exported triangle count and compare draw calls in Studio when several copies are visible.

References for the art pass

- [Blender Studio full-body sculpting](https://studio.blender.org/training/stylized-character-workflow/3-full-body-sculpting/) — proportion and stylized anatomy.
- [Valve's illustrative rendering study](https://cdn.steamstatic.com/apps/valve/2007/NPAR07_IllustrativeRenderingInTeamFortress2.pdf#page=2) — use the silhouette readability principle with original Gym Arc designs.
- [Roblox character body specifications](https://create.roblox.com/docs/avatar/character-bodies/specifications) — R15 compatibility and import requirements.

### Creative approach for future Gym Arc UI

Start with what the player should notice or do in that moment. Build two quick layouts around different ideas and choose by testing at phone size. Give each surface one focal point tied to lifting. The loading screen uses a barbell that loads plates as progress advances. The lifting HUD gives the rep, weight, stamina, and Stop room to breathe. These are examples of designing around the action. For new screens, find a fresh visual idea grounded in that screen's purpose. Keep labels short and let motion show progress or state. Check the design during ordinary play on a phone, especially when a tutorial hint, joystick, or other overlay is present.

### Owner preference and visual references

The owner wants creative, original character art and UI with a clear idea tied to lifting. Treat a generic clean layout as a starting point. Show the owner a genuine design choice with two different explorations and explain what each would make the player see, feel, or do. Preserve Gym Arc's personality in the selected design. The plate-loading screen is the reference for how a simple interface can still feel specific to the game.

- [Snow body sculpt](https://studio.blender.org/training/stylized-character-workflow/timelapse-sculpting-snows-body/) — study how the torso, shoulders, and arms connect into clean forms.
- [Snow finished character](https://studio.blender.org/blog/introducing-snow/) — compare how the sculpt reads with clothing and in poses.
- [Regie Ramirez powerlifting photos](https://lifestyle.inquirer.net/55258/regie-ramirez-powerlifter-is-unshakeable/) — use the braced torso and planted stance as pose reference.
- [Roblox BlockyCharacter.fbx](https://create.roblox.com/docs/avatar/character-bodies/project-files) — use the R15 template as a joint and scale reference. Keep the original Gym Arc silhouette.

### Approved body base and taper

Use **Blocky R15** as the base for the one original mid-game Blender prototype. Keep its R15 joint positions, scale, and pivots, with a recognizably blocky head, hands, and feet. Use **Robloxian 2.0** as a visual reference for taper through the waist, forearms, and calves. Sculpt the shoulders and upper arms into cleaner connected forms while keeping an original Gym Arc silhouette. Keep the **2,500–4,000 triangulated triangle budget** for the visible base body and muscle geometry combined, including visible overlapping geometry. Track accessories and auras separately.

### Mid-game body turnaround

![[Screenshots/Gym Arc - Mid-game body concept.png]]

ImageGen concept prompt in brief. Show the same original Gym Arc mid-game athlete from the front, right side, and back. Use a Blocky R15 base with Robloxian 2.0-inspired waist, forearm, and calf taper. Keep the muscle shapes connected, the stance grounded, and the surfaces simple. Use the turnaround for proportions and silhouette. Preserve the existing rig joints and verify the combined visible body and muscle budget of 2,500–4,000 triangles after triangulating the Blender prototype.

### Physique direction and premium lifting prototype · 14 Dec 2026

![[Screenshots/Gym Arc - Mid-game body concept v2.png]]

Use v2 for the first Blender blockout. Keep the defined deltoid-to-arm transition, thicker upper back, quad sweep, and taper. Soften the hardest facets and avoid separate muscle lumps. Start with Blocky R15 joints and use Robloxian 2.0 as a taper reference. Keep the mid-game body at **2,500–4,000 visible body and muscle triangles** and use that range for nearby remote players on mobile. Start the own-character or close-up late-game body at **6,000–8,000**, with a lighter distant representation. Track accessories and auras separately. Validate joints, clothing, and the silhouette from behind and in the bench bottom, deadlift brace, and squat bottom. These are prototype budgets. No Blender mesh has been built or benchmarked yet.

The Flat Bench is the Studio prototype. Unpublished save **3762** uses charcoal and warm white in the lifting HUD, a restrained gold PR card, and less flash, camera punch, chalk, and steam on ordinary bench sets. Genuine PR effects and the red Stop control keep their roles. Verified that the fresh-player bench registered a 45 lb rep with the updated HUD. Test the PR card in motion and on a real phone. Use this complete view to evaluate map materials, lighting, equipment silhouettes, and HUD together before carrying the style through the remaining gyms and menus. Use competitor recordings as references for consistency and clarity. The recordings were returning-player sessions and provide no FPS measurement.

### Current reference sheets

![[Screenshots/Gym Arc - Physique progression.png]]
![[Screenshots/Gym Arc - Deadlift physique comparison.png]]

Use these sheets in place of the earlier single-body concept for art direction. The goal is a visibly appealing progression from the same Blocky R15 starter to a tapered mid-game athlete and a thick-backed late-game lifter. Model one complete mid-game prototype first. Use the whole-body anatomy references to tie smaller forms to existing stats. Keep the mid-game visible body at 2,500–4,000 triangles and start late-game close-up at 6,000–8,000. Use the deadlift sheet for silhouette and bend checks. Bar clearance and hand contact should be checked on the actual rig in Studio. Confirm budgets on triangulated assets.

### Primary muscle references and next prototype

Use the last part of the owner's Silver's Gym recording as the primary visual reference. Study **Mammoth at 3:14–3:16** and **Silver at 3:20**. The smaller player in earlier frames is an example of early growth. Use the advanced characters to study how much definition is visible around the shoulder, upper arm, elbow, forearm, back, and legs while the core character still reads as blocky. Design original Gym Arc meshes, proportions, clothes, and face. [[Screenshots/Silver Gym - Mammoth at 3m14s.jpg|Mammoth at 3:14]] · [[Screenshots/Silver Gym - Mammoth at 3m16s.jpg|Mammoth at 3:16]] · [[Screenshots/Silver Gym - Silver at 3m20s.jpg|Silver at 3:20]]

![[Screenshots/Silver Gym - Mammoth at 3m16s.jpg]]
![[Screenshots/Silver Gym - Silver at 3m20s.jpg]]

The [[Screenshots/Gym Arc - Late-game muscle detail study.png|Gym Arc late-game detail study]] is a secondary reference for muscle placement. Its arms and calves are too round for the approved direction. Keep straight block edges, flat joint planes, and connected muscle contours. Use anatomy references across the whole body. Smaller visible forms follow the nearest relevant existing muscle stat. Keep the complete mid-game visible body at **2,500–4,000 triangles** and the late-game close-up target at **6,000–8,000**. Measure the triangulated result.

**Hands.** Fix the cube-like wrist and fist. Give each hand a readable wrist, thumb, and shallow knuckles. Make a relaxed idle shape and solid closed lifting grip, using the existing R15 attachments. Verify thumb and finger contact on the bar in deadlift and bench close-ups. Check that the hand and bar still read clearly from the normal mobile camera. Count hand geometry in the body budget.

### Proposed progression consolidation

Use one player-facing track named **Growth Spurts 1–25**, with distinct physique gains at selected milestones. Strength, equipment progression, and all-time PRs should continue past the final physique. Audit dependencies on both Growth Spurts and Alters before changing live logic, including gym access, bars, titles, physiques, quests, and any prestige rewards. Migrate existing players by earned progress. Preserve strength, PRs, equipment, physique and all unlocked access or rewards. Keep legacy fields available through migration and verify old and new saves in Studio before retiring the old track. This is a design handoff. No Studio progression changes have been made.

### Latest owner direction · Blocky physique and both forearms

Use this section when older hand and grip notes conflict. The owner chose the layered Blocky R15 construction and marked the exact forearm shape in red. Previous generated paint-overs missed the shape. Start from the sketch and build the volume directly in Blender.

![[Screenshots/Gym Arc - Owner forearm outline.png]]

- **Both arms.** Trace the owner's red outer silhouette and interior contour curves at the original scale. The left from the viewer's perspective is the source. Mirror that construction for the other arm using the rig's local axes. [[Screenshots/Gym Arc - Mirrored owner forearm stencil.svg|Two-sided stencil]]
- **Wrist and hand.** The outside edges stay broad to the end. Keep the compact blocky hand shape integrated into the lower arm and apply only a tiny roundover at the corners. Preserve the wrist joint for animation. The interior curves are raised muscle forms with shallow valleys, and they stay inside the silhouette. Give the sculpt real front-to-back volume and readable side and underside planes. Use a three-quarter angle to check the depth. Avoid pinching the wrist, flattened grooves, a protruding rectangular wrist cap, separate fingers or thumb, or a carved grip slot. Verify contact with the bar in Studio.
- **Original art direction.** Keep straight block faces under fitted muscle forms. Use Mammoth at 3:14–3:16 and Silver at 3:20 only to study which volumes read. Give Gym Arc its own silhouette, clothing, and muscle shapes. Use [[Screenshots/Gym Arc - Early-mid construction.png|early-mid construction]] for how the forms sit on the blocky arm. The [[Screenshots/Gym Arc - End-End sculpted forearms.png|three-quarter render]] only illustrates side faces. Its wrists are too flat for the target.
- **Anatomy and genetics.** Sculpt small forms wherever they change the silhouette or catch visible light. Map them to existing stats rather than adding new gameplay stats. Examples include brachialis under Biceps, vastus medialis under Quads, forearm contours under Forearms, and fuller flanks under Obliques. As the obliques grow, give the waist more support under the rib cage and keep the underlying genetics distinction. Preserve the existing Narrow, Average, Wide, and V-Taper starter frames and Lean, Balanced, and Stocky detail pacing. Check Narrow and V-Taper at the same training level.
- **Progression reference.** The [[Screenshots/Gym Arc - Eight physique stages v2.png|eight-stage sheet]] shows Early-Mid, Mid, Mid-Late, Late, Late-Late, Early-End, Mid-End, and End-End. Use it for body progression and the stronger late-game waist. Match the owner stencil for wrists. Prototype one complete Mid body first. Grow individual regions so stages feel earned and readable from the normal phone camera. Use the largest forms toward End-End while keeping the blocky identity.
- **Budgets and checks.** Mid and nearby-mobile bodies target 2,500–4,000 triangles for all visible base body and muscle geometry combined. Late close-up starts at 6,000–8,000, with lower detail for distant players. Put geometry in silhouette, bend zones, and visible muscles. Bake smaller details where possible and measure the exported triangulated mesh. Check both arms in idle, deadlift brace, bench bottom and squat bottom. Compare bar contact, clipping, draw calls, and crowded mobile frame time before rolling out.

The separate progression design proposal remains one Growth Spurts 1–25 track, preserving existing players' earned progress and keeping strength and PRs open-ended. Audit legacy dependencies and verify old saves before changing live progression or retiring Mass Monster.

### Next pass · Skins, lifting HUD, and physique

- **Skins and progression.** The owner wants to retire Alter-specific skins from progression and keep the regular optional skin system. Growth milestones should show through physique changes and preserve the player's equipped skin tone. Preserve earned Alter skins as legacy cosmetics in existing collections. Audit save fields, equipped legacy skins, unlock paths, and migration before changing live behavior. This is a design decision and has not been implemented in Studio. The existing proposal is a single Growth Spurts 1–25 track with open-ended strength and PR progression.
- **What shipped to Studio.** Unpublished Studio save 3762 changed the lifting stamina card to charcoal, changed the rep and weight text from pure white to warm white, and restyled the PR banner with a charcoal panel and a restrained gold border. The card only shows on a machine and the PR banner only shows after a record. The button styles and HUD layout stayed the same. Ordinary Flat Bench sets also use less camera punch, flash, chalk, and steam. Verified a 45 lb rep and the stamina color in Studio. PR motion and a real-phone pass remain unverified. Check the current Team Create version before editing.
- **What the owner sees.** The owner could not see a noticeable HUD style change. For the next pass, put an ordinary bench view and a PR moment side by side with the current build at phone size. Establish one consistent visual hierarchy for stamina, reps and weight, Change Weight, and the red Stop control. Use the loading screen's plate progression as an example of a simple idea that feels native to Gym Arc. Start with one coherent lifting view and show it for review before carrying the style across menus and the map.
- **Physique source of truth.** See the section directly above for the owner's exact forearm sketch and mirrored stencil, eight-stage lineup, genetics, and Blender budgets. The owner wants original Gym Arc art. Reference Silver's Gym for readability and scale cues only. Prototype one mid-game body first, preserve broad 3D forearm ends on both arms, and account for oblique growth on the player's existing genetics frame.
