# North Star dragon v4: gate (8 Dec 2026, worker north-star)

**Why v4:** the owner on v3 said "serpent body is too thin and looks like skinny bone ... no shape ... just a stick with a head of an old dragon".

**Sheet:** `sheet/turnaround_v4.png`. It is Gemini's v4 turnaround (`turnaround_v4_gemini.png`, 1248x832) resized to the 1536x1024 contract. Attached refs were our own only: the v3 sheet and the v3 renders.

**Build:**
- `build_dragon_v4.py` + `run_v4_headless.py`.
- The body is lofted from the sheet's measured profiles (`profile_v4.py` writes `profile_v4.json`).
- Renders: `render_v4.py` writes `v4/r_*.png`.
- Head part fit: `fit_head_parts_v4.py` writes `head_offsets_v4.json`.

## Numbers (gate_iou.py, fit by length)
| | side | top |
|---|---|---|
| v3 vs v4 sheet | 0.688 | 0.545 |
| **v4 vs v4 sheet** | **0.934 PASS** | **0.787 FAIL** |
| v4 top, leg conflict masked | | 0.867 |

- **Side breakdown:**
  - tail flame 0.969
  - body 0.937
  - head 0.924
- **Why top fails:** the sheet contradicts itself, and one model cannot match both views.
  - **Legs:** in the top view the legs sit about 100-160 px further toward the head than in the side view. Moving them halfway dropped side to 0.87 and only raised top to 0.75.
  - **Crest:** the sheet draws a full disc from the side, the top and the front. That is a ball, and a ball looked like a beach ball, so the crest stays a side-facing peppermint disc.
  - **Mane:** the top view's mane is wider than our moderate fan.
  - **Choice:** side wins (rule 1b). Width-only changes, which cost nothing on the side view, were taken: a skull 1.4x wider, the mane fanned out, the horns spread.

## Shape
- **Body thickness at the neck:**
  - 0.95 tall, 1.17 wide (units).
  - v3 was 0.71 tall, 0.77 wide, so about 1.35x taller and 1.5x wider.
  - The body is now wider than the skull, as the sheet shows.
- **Taper:**
  - full at the neck;
  - a slight swell before the front legs;
  - a fine tail ending in the sheet's traced gold flame fin, with a Neon core (Tail_Glow).
- **Belly:** a cream band with alternating plates (cream / cream2), one per ring segment.
- **Spikes:** 11 short red back spikes at the sheet's positions.
- **Joints:** 12 segments, split at the sheet's mint gems.
- **Legs:** two pairs traced from the side view (3 gold claws each, red bands sampled from the sheet), as bevelled slabs tucked under the body's sides.
- **Head:**
  - v3 skull 1.4x wider; eyes 1.35x bigger, with Neon glow almonds (Head_Glow);
  - NO whiskers;
  - swept gold horns spread wider;
  - the peppermint disc crest with a gold star.
  - DragonAura's TipA/TipB sparks now come off the two gold horn tips.
- **Triangles:** 3,420 total (v3 about 3,300). Pieces keep the same names.
