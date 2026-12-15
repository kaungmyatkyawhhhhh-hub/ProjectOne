# ChatGPT: how Silver's Gym muscles are built (15 Dec 2026, temporary chat)

Sources shown to ChatGPT: `Art/BodyMid/chatgpt_silver_refs/` (Iron Vik frames, Mammoth/Silver, player body + giants, brown bench giant, low player back, ours v13). ChatGPT says the numbers are reconstruction targets, not values read from the game.

**Scores for our v13:** Silver's style fidelity 4.5/10, standalone model 7/10.
- Proportions 7, organic shapes 4, muscle hierarchy 5, overlap/creases 4.
- Surface 3, skin material 3.5, legs/shorts 4.

## The core difference
- **Silver's look:** a stock Blocky avatar with irregular, organic clay masses growing OUT of its surfaces. At the giant stage the masses engulf the boxes.
- **Ours:** polished rounded armour pads assembled side by side.
- **The rule:** irregular ellipsoids, wedges and kidney shapes. Big dominant masses with smaller ones half-buried under them. The masses grow INTO each other. Creases vary in depth. The surface is slightly uneven and the skin is diffuse.

## Muscle by muscle (giants)
- **Traps:** thick tapered mounds rising toward the neck, outer end buried under the delt. Not horizontal tubes.
- **Delts:** the dominant mass. An asymmetric pear (not a ball), with front and rear heads as smaller lobes underneath.
- **Pecs:** an irregular rounded wedge plus an upper lobe blended in. Not square cushions; no straight edges.
- **Abs:** broad, irregular horizontal bulges of varied size, not identical tiles. The upper abs tuck under the pecs.
- **Obliques:** diagonal leaf shapes wrapping the waist, not vertical handles.
- **Back:** paired leaf-shaped lats, mid/lower traps, scapular masses and erectors. Not one butterfly plate.
- **Arms:**
  - Biceps and triceps are inflated pears, one dominant per group, with secondary heads half-hidden.
  - The arms must be bigger: delt +35–55%, upper arm +25–40% (vs v13).
- **Forearms:** thick near the elbow, tapering, two curved masses plus one small one. The block hand stays.
- **Legs:**
  - Glute: a pear.
  - Quad: a long front mass, an outer sweep and an inner teardrop.
  - Hamstrings: two long masses tapering to the knee.
  - Calves: rear lobes (the inner one lower), a shallow tibialis, a narrow knee.
  - All volumes run lengthwise, not as stacked horizontal blocks.
- **Player body:** clay lumps on box limbs, box mostly visible. They grow and merge until the boxes vanish.

## Recipe (H = stock head width)
**Shape**
- Superellipsoid p 2.0–2.25, pec 2.15–2.4, never above 2.5. Ellipsoids deformed by taper (12–30%) and a bent axis (0.03–0.10 H).

**Count and sizes**
- About 80 primitives: 34 torso, 11 per arm, 12 per leg. Only 12–18 should dominate the silhouette.
- Sizes are full diameters in H:

| Muscle | Size (H) |
|---|---|
| Pec | 1.05×.82×.90 |
| Upper chest | .83×.48×.37 |
| Upper trap | .85×.74×.58 |
| Mid trap | .64×.34×.64 |
| Lower trap | .40×.30×.78 |
| Lat | .83×.69×1.35 |
| Rhomboid major | .43×.34×.64 |
| Erector | .27×.34×.94 |
| Abs | about .45×.3×.32 |
| Oblique | .43×.53×.88 |
| Serratus (×6) | .25 |
| Lateral delt | 1.23×1.12×1.14 |
| Front delt | .70×.69×.83 |
| Rear delt | .74×.71×.82 |
| Biceps long | .83×.91×1.02 |
| Biceps short | .56×.65×.84 |
| Triceps long | .83×.81×1.13 |
| Triceps lateral | .71×.70×.86 |
| Brachialis | .41×.49×.60 |
| Brachioradialis | .64×.65×1.06 |
| Forearm flexors | .66×.62×.96 |
| Forearm extensors | .43×.47×.89 |
| Glute max | .89×.78×.91 |
| Glute med | .52×.53×.49 |
| Rectus femoris | .62×.76×1.18 |
| Vastus lateralis | .68×.66×1.14 |
| Vastus medialis | .48×.52×.70 |
| Adductor | .48×.49×.85 |
| Outer hamstring | .59×.65×1.09 |
| Inner hamstring | .48×.58×1.05 |
| Medial calf | .57×.70×.96 |
| Lateral calf | .46×.59×.83 |
| Soleus | .53×.46×.67 |
| Tibialis | .30×.25×.87 |

**Blend radius (k, in H), and overlap as % of the smaller diameter**

| Join | k (H) | Overlap |
|---|---|---|
| Muscle to block | .015–.035 | 25–45% |
| Pec to upper chest | .07–.11 | |
| Pec to pec | .005–.018 | |
| Delt heads | .04–.08 | |
| Delt to biceps | .025–.045 | |
| Biceps heads | .045–.075 | |
| Abs | .008–.02 | |
| Lats to back | .03–.06 | |
| Quad heads | .035–.06 | |
| Calf heads | .025–.045 | |
| Glutes | .04–.07 | |
| Default | .045 | 25% |

**Noise**
- Coherent 3D noise on the coordinates: low frequency amplitude .012–.025 H at wavelength .25–.5 H, fine .0015–.004 H at .04–.09 H.
- 1–3% left/right asymmetry. Never per-vertex noise.

**Growth (7 stages)**
- Growth factor .12/.23/.36/.52/.69/.86/1.0.
- Visible block 80–90% at stage 1 down to 0–5% at stage 7.
- Width lerps with g, length with g^.8, depth with g^1.4.
- Secondary muscles grow more slowly than primary ones.

**Colour (sRGB) and material**

| Skin | Colour |
|---|---|
| Starter | #C3AA8B |
| Iron Vik pale | #CBB69A |
| Mammoth | #85563C |
| Silver | #302F2C |
| Shorts | #242527 |
| (v13 was #BF8054, too orange) |

- Roughness: pale .76, brown .70, shorts .82. Specular IOR level about .24. Subsurface .015.

**Shorts**
- Gym shorts covering 65–80% of the thigh, following the glute and quad bulges.
- Cloth offset .015–.035 H, hem .02 H, waistband .05–.07 H. Not briefs.

**Light**
- Overhead area key (3×1.2 H, elevation 65–80°, 4500 K), second overhead light at 25%, front fill 15%, rim 5–10%.
- World .1, dark charcoal background, AgX Medium High Contrast, 65–85 mm camera.

**Mesh**
- Voxel .008–.012 H, 1–3 light smoothing passes.
- Giant 8–14k tris, starter 4–8k, separate R15 segments.
