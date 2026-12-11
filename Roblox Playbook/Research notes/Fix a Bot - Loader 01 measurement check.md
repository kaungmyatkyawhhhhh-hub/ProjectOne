# Loader 01 — Measurement check

The [Gemini conversation](https://gemini.google.com/app/bfb56f82c84a3c30) contains the turnaround, exploded assembly with battery cutaway, and correction sheet. The Studio installer supplies the following dimensions in studs.

| Component | Verified dimensions |
|---|---|
| Chassis, excluding wheels and fork | 2.45 wide × 1.42 high × 2.50 deep |
| Battery pack, seated | 0.95 across the robot × 0.60 high × 1.50 front-to-rear |
| Side wheels | Two total. Each is 1.03 diameter × 0.47 thick. Overall width at the wheels is 2.83. |
| Fork crossbar | 1.90 wide × 0.30 high × 0.25 deep |
| Each fork tine | 0.23 wide × 0.22 high × 1.25 long. Center spacing is 1.24. |
| Fork travel | 1.00 vertically on a successful lift |
| Test parcel | 1.26 wide × 0.90 high × 1.05 deep |

## Conflicts to resolve before modeling

1. **Turnaround:** It depicts four wheels. Its width callout spans the outside of the wheels, although 2.45 studs is the chassis width and 2.83 is the wheel-to-wheel width. The parcel height is labeled 0.30 in the small detail. Use 0.90. The fork callouts also mix tine length and parcel width.
2. **Exploded view:** Most numbers in the table match, but the four-wheel layout and the proposed 1.32 wheelbase do not match the single-axle greybox. The side cutaway is useful for the latch and rail concept. Use a transverse insertion path from the robot's left.
3. **Correction sheet:** It shows two wheels and a left-to-right insertion arrow in plan view. The battery label says the 1.50 dimension runs front-to-rear, but the drawn pack spans more across the chassis than along it. Use the numerical envelope and direction above. Keep the pack's front-to-rear long axis perpendicular to its slide direction.
4. **Pocket fit:** The Studio slot is a snap target at X = -1.20 from the chassis center. With a 0.95-wide seated pack, it leaves 0.45 protruding past the 2.45-wide body's left face. A 0.09 inset is a proposed art adjustment. It implies a pocket center at X = -0.66 from the chassis center, or 0.54 deeper than the current target. Check hatch clearance, rail clearance, and grip before updating the Studio snap target. The hatch and mast dimensions remain open.

Use Gemini's sheets as design references. Build to the verified numeric dimensions, then inspect orthographic views and the actual moving clearances before import. Blender was not modified.

## Saved sheets

![[Fix a Bot - Loader 01 turnaround.jpeg]]

![[Fix a Bot - Loader 01 exploded view and cutaway.jpeg]]

![[Fix a Bot - Loader 01 correction sheet.jpeg]]

## Blender and Studio preview

Approved group asset: 87526225743755, group 113349183. Inserted in Fix a Bot as Workspace.Loader 01 Preview, separate from the current Loader. It rendered in Studio Play with six mesh pieces and the embedded material texture. The upload initially imported at 0.28 of design scale. The preview was uniformly scaled by approximately 3.5714. Wheel diameter is now 1.03 studs and width 0.47. Overall dimensions 2.83 wide × 1.775 high × 4.186 long. It rests on the workshop floor at Y=0.5, and the fork faces +Z like the current Loader.

Swap blocker: at that facing, the imported hatch is on +X and the existing battery interaction is on -X. Either produce a mirrored export with corrected normals and repeat the clearance checks, or deliberately move the interaction and routing to +X. The current Loader and controls were kept intact. The Blender source has a 0.09-stud recessed pack and 2,045 sampled mesh-pair checks with zero intersections. The source was modeled through Blender's background runtime because no Blender MCP tool was exposed. The saved file is open in a separate Blender window alongside the user's original unsaved scene.

## Installed left-side Loader 01

The Studio-specific mirrored export fixes the previous handedness mismatch. Group asset 97473675276793. Wheel diameter 1.03, fork faces +Z, hatch center X=-1.281, seat center X=-0.664, and the original prompt remains at X=-1.2. Reflection was baked in Blender and face winding corrected. Repeated 2,045 sampled mesh-pair checks with zero intersections. The pack still recesses 0.09 studs. In Studio, moved the nearest bench support to clear the service path and passed 621 sampled hatch and pack versus bench bounds checks. Added a narrow depot stand that contacts the parcel but clears both tines.

Replaced the old loader and tray pack, with the greybox assets and earlier controller source preserved in ServerStorage.Loader01GreyboxBackup. Tested through actual E inputs in Studio Play: 13 V failure, hatch open, recovery by returning to tray, battery slides and hatch closes, 23 V proof, dispatch and seated pack, parcel lands on the stand, and one $420 payout. Pressing E again kept the balance at $420. Stopped Play and saved the Team Create place as version 6.

ProximityPrompt is temporary. Next interaction pass should preserve this validated sequence while making pickup, carry and placement feel physical through target-aware mouse/touch inputs, a preview at the matching slot and a snap. Prototype the keyboard and touch paths before retiring the temporary prompts. No new interaction controls were implemented in this pass.

## Aim, hand carry, and touch placement

The first repair uses aim and left-click on desktop, and world taps on touch. Target the tester, spare pack, service bay, and dispatch pedestal. The pack is held by the avatar's right hand with an R6 arm fallback. Hover on desktop to see the pack's exact seated pose, then click to snap. On touch, tap the bay to preview and tap again to seat it. The pack slides onto the rails and the hatch closes. Clicking or tapping the tray while carrying returns the pack. The server still owns phase, range, line of sight, ownership and the one-time payment. Removed the four live ProximityPrompts and kept a rollback copy in ServerStorage.RepairPromptBackup.

Validation: desktop Studio Play sent world mouse clicks through the normal LocalScript and server actions, checked the RightHand weld and slot ghost, and completed the 13 V failure, replacement, 23 V proof and single $420 delivery. Samsung Galaxy A06 Studio emulation emitted genuine TouchTapInWorld events through the same flow. First tap previewed without changing phase; second tap seated; payout $420. Landscape and portrait completion HUD fit. Verified that the workshop has zero live ProximityPrompts and reset Studio to the default viewport. A physical phone was not used.

## First repair feedback polish

Four original group-owned sounds synthesized locally and placed at their source: motor stutter 134434133199071, battery latch 82308882897379, smooth lift 92500665200762, depot confirmation 90056640816078. The failed fork hesitates with the motor and holds the 13 V reading in amber. The latch cue plays at the seated pose. The repaired motor rises smoothly, and green and pass feedback arrive after the fork reaches full height. After the parcel lands, the depot sign reads PARCEL RECEIVED, its indicator turns mint, and the first award plays one short chime. No large overlay or effects were added.

Desktop mouse and Samsung Galaxy A06 Studio touch simulation completed the full job after the final changes. Both clients loaded and played all four cues with nonzero playback loudness and received exactly $420. The phone's touch HUD was capped at 270 × 112, with text fit checked at the active repair phases. A physical phone and its speaker were not tested.
