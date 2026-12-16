---
tags: [gymarc, anatomy, r6, bodies]
---
# Muscle anatomy for the R6 "pads" bodies (16 Dec 2026)

Owner: "go study about human muscle anatomy". Silver's muscles are inflated cushion pads with anatomical outlines, not blobs.
This note gives the real shape of each visible muscle, where it starts and ends, and where it sits on the R6 boxes. `sdf/build_pads.py` follows it.

R6 boxes (studs, z up, front = -y):
- Torso x -1..1, z 2..4.
- Right arm x 1..2, z 2..4. Shoulder top z 4; elbow about z 3.0; wrist about z 2.25; the hand (z 2..2.25) stays bare.
- Right leg x 0..1, z 0..2. Shorts cover z 1.25..2; knee about z 1.0; ankle about z .25; the foot stays bare.

## Rules that make it read as anatomy
1. **Every muscle tapers into a tendon.** Its outline is a teardrop or fan, not an oval: thick belly, thin end. The tendon end is bare box: elbow back, knee, wrist, ankle, the spine line, the sternum line.
2. **Muscles point the way they pull.** Pecs fan toward the armpit. The deltoid points down to mid upper arm. The forearm pads run diagonally from the outer elbow to the inner wrist. The lats sweep from the armpit down to the lower back.
3. **Big over small.** The big masses (pec, deltoid, lats, quads, calves) overlap the small ones (serratus, brachialis, teres).
4. **Gaps are anatomy:**
   - linea alba, down the middle of the abs;
   - the spine groove;
   - the sternum;
   - the triceps tendon plate above the elbow;
   - the knee;
   - the ankle;
   - the wrist.

## Torso front
| Muscle | Real shape | On the box |
|---|---|---|
| Pectoralis major | A fan from the sternum and clavicle to the armpit. Square-rounded, lower edge a curved shelf. The outer-top corner pulls into the armpit and arm. | Each side: x .04..1.0, z 3.25..3.95; widest at the sternum, a point at the top-outer corner. |
| Rectus abdominis | 3 pairs of blocks above the navel plus a long lower section. The top row is narrowest and sits under the pecs. Split by linea alba. | x .05..0.36 each side; rows at z 3.12, 2.86, 2.60; lower part z 2.25..2.48, tapering down. |
| Serratus anterior | 3–4 finger slips on the ribs under the armpit, slanting down and forward, meshing with the oblique. | x .62..0.95, z 2.85..3.25, rot ~30°. |
| External oblique | A flank pad over the hip bone (the "love handle" bulge), running down and forward. | Front x .62..1.0, z 2.25..2.75; continues on the side face. |

## Torso back
| Muscle | Real shape | On the box |
|---|---|---|
| Trapezius | One diamond centred on the spine. Upper part to the neck and shoulder tops; middle across the shoulder blades; lower part a V pointing down to mid-back. | Upper: z 3.55..4 and over the top face. Middle and lower: a long V down to z 2.95, narrow at the bottom. |
| Infraspinatus | An oval on the shoulder blade, under the trapezius edge. | x .40..0.78, z 3.25..3.65. |
| Teres major | A small thick pad from the shoulder blade's lower corner to the armpit. | x .70..0.98, z 3.05..3.30. |
| Latissimus dorsi | The biggest back fan, from the armpit sweeping down and in to the lower back. Its width at the armpit makes the V-taper. | x .30..1.0, z 2.45..3.30; widest at the top-outer corner, tapering down and in. |
| Erector spinae | Two thick columns either side of the spine, biggest at the lower back, fading by mid-back. | x .05..0.26 each side, z 2.25..2.95; wider at the bottom. |

## Torso sides and top
- **Side face:** lats at the back half (they wrap from the back), serratus slips at the front-top, oblique at the bottom.
- **Top face:** upper trapezius from the neck to the shoulder corner.

## Arm (right; mirror for left)
| Muscle | Real shape | On the box |
|---|---|---|
| Deltoid | A triangular cap with 3 heads (front, side, rear). It wraps the shoulder and points down to its insertion at mid upper arm. The side head is the biggest. | Top face all over; outer face z 3.35..4 pointing down to z 3.3; front and back faces z 3.55..4. |
| Biceps | A long oval on the front from under the deltoid to the elbow. The peak is in the lower half; it ends in a tendon at the elbow. | Front face x 1.18..1.82, z 3.05..3.62. |
| Brachialis | A flat strip peeking out between biceps and triceps on the outer side, near the elbow. | Outer face y -.30..0, z 3.0..3.35. |
| Triceps | A horseshoe: the side head (outer-back, high) and the long head (inner-back, longer, lower) meet in a flat tendon plate above the elbow. A small middle head sits low on the inner side. | Back face: long head x 1.08..1.45, z 3.15..3.85; side head x 1.55..1.95, z 3.3..3.85; the tendon plate x 1.3..1.7, z 3.0..3.25 stays bare. |
| Brachioradialis + wrist extensors | Starts above the elbow on the outer side and runs diagonally to the inner wrist. A thick top, tapering to a tendon. | Outer face and front-outer: z 2.45..3.2, tapering down. |
| Wrist flexors | An inner-front teardrop, thick near the elbow, tendons to the wrist. | Front face x 1.1..1.5, z 2.4..2.95. |
| Forearm extensors | Back of the forearm; teardrop, wide top. | Back face z 2.4..2.95. |

## Leg (right; mirror for left)
| Muscle | Real shape | On the box |
|---|---|---|
| Vastus lateralis | The long outer-thigh sweep, squashed under the IT band; the biggest quad. | Outer face and front-outer, z 1.05..2 (mostly under the shorts). |
| Rectus femoris | An upside-down teardrop in the centre front of the thigh. | Front x .3..0.7, z 1.2..2. |
| Vastus medialis | A teardrop low on the inner thigh, just above the knee. | Front x .05..0.45, z 1.0..1.35. |
| Adductors / sartorius | An inner-thigh mass, with a sartorius strip running diagonally. | Inner face z 1.2..2. |
| Hamstrings | Two long columns on the back of the thigh: biceps femoris on the outer side, semi-t/m on the inner side. | Back face x .1..0.45 and .55..0.9, z 1.1..1.9. |
| Glutes | Rounded masses under the shorts. | Back face z 1.6..2. |
| Gastrocnemius | Two heads (calf diamond). The inner head is bigger and lower; the outer head is higher. Both end in the Achilles tendon. | Back face: inner x .08..0.5, z .45..1.0; outer x .52..0.92, z .55..1.0; bare from z .25..0.45 (the Achilles). |
| Soleus | A flat pad under the gastrocnemius, showing on both sides of the lower calf. | Inner and outer faces, z .35..0.7. |
| Tibialis anterior | A strip down the front-outer shin, thick at the top, tendon at the ankle. | Front x .55..0.85, z .3..0.95. |

## Sources
- Eliot Goldfinger, *Human Anatomy for Artists*: https://archive.org/download/Human_Anatomy_for_Artists_Eliot_Goldfinger/Human_Anatomy_for_Artists_Eliot_Goldfinger.pdf
- Ephraim Rubenstein, *Drawing Solutions: Drawing the Arm*: https://ephraimrubenstein.com/writing/drawing-solutions-drawing-the-arm/
- drawingforall.net (arm muscles): https://www.drawingforall.net/?p=22612
- Robert Marzullo, *Dynamic Anatomy for Artists: Muscles of the Leg* (Skillshare): https://www.skillshare.com/en/classes/dynamic-anatomy-for-artists-muscles-of-the-leg/293358509
- LibreTexts, *Human Anatomy*, Anatomical Atlas (muscular system): https://med.libretexts.org/Bookshelves/Anatomy_and_Physiology/Human_Anatomy_(Lange_et_al.)/09%3A_Muscular_System/9.08%3A_Anatomical_Atlas_-_Muscular_System

## Aesthetic + ripped (owner, 16 Dec: "we're trying to be aesthetic and ripped")
- **Aesthetic = V-taper:** shoulders about 1.6x the waist (the classic Reeves/Zane look). The lateral delts and upper lats make the width. The waist stays small and tight; abs defined, obliques NOT thick.
  - build_pads: Shoulders x1.25, Lats x1.2, Obliques x.55, Abs x1.1.
- **Ripped = conditioning:** dense full muscles with deep, crisp separations ("tie-ins") between them, plus striations; a soft, watery look loses.
  - build_pads: RIM .075 (sharper creases) and fibre grooves on delts, chest, triceps and quads from g .6. Pec fibres run to the armpit; the others run lengthwise. No grooves on top faces.
- **3D, not 2D:** bellies dome to their centre (DOME .75), big bellies stand taller, and pads roll over the box edges (quarter round, WRAP .6). Box corners still peek out (CORNER .16).
- Sources: coachweb golden-ratio body https://www.coachweb.com/exercises/3329/golden-ratio-body-how-create-classic-physique ; biologyinsights aesthetic physique https://biologyinsights.com/what-makes-an-aesthetic-physique/ ; BarBend how bodybuilding is judged https://barbend.com/how-bodybuilding-is-judged ; Fitness Volt open bodybuilding judging https://fitnessvolt.com/how-open-bodybuilding-competitions-judged/
