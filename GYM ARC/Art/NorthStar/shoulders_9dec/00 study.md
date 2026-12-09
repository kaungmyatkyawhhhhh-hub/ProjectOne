# Showcase body: "narrow clavicles" (9 Dec, north-star)

Owner (via founder): "shoulder width is wrong here, he look like he have narrow clavicles".
Founder read of the shot: the black-shirt torso is narrow at the top and the arms + gauntlets hang far out, so there is a step between the neck-shoulder line and the arms. No deltoid cap, no trap slope.

## Reference ratios (bodybuilding + game bodies)
- **Shoulder (bi-deltoid) width : waist width.** Classic physique ideal ~1.6 (the "Adonis" ratio). Pro bodybuilders at a front double-biceps / most-muscular are ~1.8-2.0. A game "max build" reads best at ~1.9-2.1.
- **Bi-deltoid width : head width.** An average man is ~2.6-2.8 heads. A pro bodybuilder is ~3.2-3.6. The Gym League hero bodies (`Art/StorePasses/v2/ref/style_ref_gymleague.jpg`) are ~3.5-4 heads.
- **Deltoid cap.** The outer edge of the shoulder is the DELT, not the arm. The delt is a round cap that covers the shoulder joint, starts on the clavicle/trap line, and sits wider than the upper arm below it. From the front there is never a step between torso and arm: the delt bridges it.
- **Trap slope.** From the side of the neck down to the delt at ~20-30 deg on a big body (a straight horizontal clavicle line reads as narrow and weak). The traps fill the neck base.
- **Gym League look:** round delts that overhang the arm, traps rising to the jaw, the lats flaring under the arms, a small waist.

## Where the body comes from
- Other players, NPCs and the stand mannequin use MuscleRig with **BodyStages**: static stage meshes per region (torso, both upper arms, both thighs, the waist) from ReplicatedStorage.BodyStages, scaled to the body part sizes. Only your own character has live EditableMesh muscles.
- So the showcase shoulder look is the SHARED max-stage look of every big player as others see them. A fix helps every big player. It must be checked at 3 sizes (mid, Alter 15, showcase).
- The tools that made the stage meshes (tools/gen_body_stages, body_stages_setup) are not on this PC, so a mesh rebuild would be new Blender work. First check whether it is placement (arm sockets too far out / torso stage too narrow for the UpperTorso width) or shape (no delt on the arm stage).

## Plan in the hold
1. Play: before shots of the stand mannequin front, 3/4 and back, framed like the owner's. Measure the torso stage's width at the shoulder line, the arm stage's inner edge, the gap, and the delt.
2. Fix placement first (cheap, shared): the arm-socket X vs the torso stage shoulder edge, and the upper-arm stage scale at the delt.
3. If the stage mesh itself lacks a delt cap, build delt caps in Blender (model-from-sheet skill), per stage, as a region piece.
4. Test 3 sizes, the serpent drape (it rides the shoulders) and the gauntlets. Shots before | after.
