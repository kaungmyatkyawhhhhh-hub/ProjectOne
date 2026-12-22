---
tags: [gymarc, bodies, brief]
date: 2026-12-22
---
# Body brief: the lihfolk method in full detail (for the limbs and bodies sessions)

Owner, 22 Dec: these two sessions "need them the most in super super ultra details".
Method: skill section 1e. Pictures: `2026-12-22 body brief - row D vs Mammoth and Iron Vik.png` (top: row D stage 25 front, back, stage 8; bottom: Mammoth, Iron Vik) and `r53/y_28.png`, `r53/y_150.png` (looked at 23:21, still being worked on).
Facts are from the files named. **Numbers marked (try) are my starting points, not measured rules.** If the owner told you something newer, that wins.

## 0. What the owner has said (fixed)
- Picked **row D**: "These are good but we should keep the robloxian 2.0's hand and feet because its gonna be our style".
- On its muscles: "**the definition looks fake and it looks just like a black outline around each muscle and it just looks bad**".
- Blocky, chunky, detailed like Mammoth and Iron Vik. Not skinny, not thin.
- Young bodies grow in **bumps, not balls**.
- Stage 0 = the exact stock body. Nothing goes on stages 1-25 before the owner has seen a normal-camera picture.

## 1. What the owner couldn't put into words: groove against overlap
Look at the picture, top row against bottom row.

| | Row D | Mammoth / Iron Vik |
|---|---|---|
| Where two muscles meet | Two pads of the **same height** with a thin groove between | One muscle **lies over** the other, like roof tiles |
| The dark part | A line of **even width** all round every pad | A soft shadow on **one side only**, on the lower muscle |
| Edge | Dark on both sides | Crisp on the upper muscle, fading out on the lower one |
| Size of masses | Many pads of similar size | One big, one or two medium, a few small |
| Result | Drawn-on, quilted | Heavy, real |

So "remove the lines" is only half the fix. With the lines gone and nothing in their place the muscles melt together. **The separation must come from overlap: a real height step.**

**Overlap order (upper lies over lower):**
- side delt over biceps and triceps
- front delt over the outer chest edge
- chest over the top belly row
- biceps over the upper inner forearm at the elbow
- outer quad over the hamstring; middle quad over the inner teardrop
- glute over the hamstring top
- trap over the rear delt's inner edge; lat over the lower-back columns
- calf heads over the soleus

**How to build one overlap (try):** the upper mass stands 0.05-0.10 studs above the lower one along the seam at stage 25, about half that at stage 8. The upper edge turns down in about 0.06 studs; the lower surface runs in flat under it. Vary the step along the seam: deepest in the middle, fading to nothing at both ends. **A seam that closes at both ends reads as muscle; one that runs all the way round reads as an outline.**

## 2. Polish pass 1: what I see now
Fix top to bottom. Tick each with a before/after crop next to Mammoth.

**Arms (most important; r53 lost what the owner liked in row D)**
1. Upper arm reads as **one balloon** from shoulder to elbow. Row D and Mammoth both show delt, biceps and triceps. Bring back three masses with overlap, not grooves. My guess at the cause: `KO = .05` plus the grouping blends delt into biceps. Keep the heads of ONE muscle flowing together; give delt against biceps a real step.
2. The delt should be a **cap in 2-3 broad lobes** ending in a point about halfway down the arm, not at the elbow.
3. From the front the biceps must be visible below the delt; from behind, the triceps horseshoe.
4. Elbow: a torn, bright, zigzag edge front and back. It should be one clean fold, the forearm starting **under** the upper arm.
5. Forearm: one big barrel. Mammoth's has a large outer mass, a second inner mass, then a quick taper into a thick square wrist.

**Wrist and ankle (stock hands and feet are the signature)**
6. The forearm ends in a **jagged edge** where it cuts into the hand. Finish it with one flat ring, a hair wider than the hand's top (try 0.01-0.02 studs) and the same squareness, so the join is one straight line all round.
7. The ankle is a narrow post on a wide block. Keep it thick: at least 85% of the foot's top width (try), and let the calf taper into it over the lower third.
8. Skin colour must match across both joints. `finish30.py` already fades the shade there: keep that.

**Chest**
9. Two smooth ovals. A big male chest is a **slab**: flat front, nearly straight lower edge, square outer corner tucked under the front delt. Iron Vik's is the target. Highlights should be broad, not one round dot on each side.
10. Keep the middle gap short and shallow; it closes at the top.

**Belly**
11. Stacked rows are the right idea, but there are too many thin ones and they look like piled noodles. Mammoth has about **3-4 broad rolls** that run right round to the sides. Fewer, taller, flatter fronts.
12. Row ends break into small shards. End each row by sinking it under the side roll.
13. The side rows repeat the same sausage three or four times. Make them different in length and angle.
14. The top row starts **under** the chest shelf.

**Hips and thighs**
15. A waistband ring and a hip block still show above the thighs. At big stages the thighs start right at the band.
16. The inner thigh has a ball on it. Make it a long teardrop, lowest just above the knee, tucked behind the middle quad.
17. Front lobes: 3-4 long lobes pressed together with no gap (Mammoth's grey legs), the outer one biggest.
18. Behind: four equal balls (two glutes, two hamstrings). Glute wide and low, overlapping; hamstrings longer, with one soft split.

**Calves**
19. Balls on a pipe. Two unequal heads: the inner lower and bigger, the outer higher and flatter, both fading into the ankle.

**Back (the best part now)**
20. Keep the lat sweep and trap columns. Clean the shards beside the spine and at the lower trap tips.

## 3. Baked shadows for bodies, exactly
**The danger:** baked shadow done as lines is what the owner rejected. Shadows are **wide, soft and one-sided**. No crease painting at all.

What the scripts do now: `ao30.py` shades **each part on its own**, with rays of 0.55 studs. `finish30.py` already dropped painted lines and warms skin shadows (`c, c^1.30, c^1.55`), with cloth neutral. Good, keep all of that.
What's missing: his strongest shadows sit where **parts meet** (neck fur, tail roots). Ours can't see the neighbouring part.

1. **Contact pass (new).** Shade once more with the neighbouring parts in the rest pose, rays about 1.2 studs (try), and mix it in at a low strength. Only where the neighbour doesn't move away:
   - yes: neck base under the head, belly under the chest shelf, thigh top under the band, calf top under the shorts hem, forearm just under the elbow fold
   - weak, 10% darker at most (try): armpit, side of the chest and lats, inner thighs. Arms go overhead and legs open in lifts, and a strong shadow would stay behind like a stain.
2. **Width:** every fade covers at least 2-3 vertices. If a shadow is one vertex wide, it's a line: remove it.
3. **Strength:** deepest skin shade about 65-70% of full brightness (try), only in the armpit fold, under the chest and behind the knee. Between two heads of one muscle: almost nothing.
4. **Colour:** skin goes warm and more saturated, never grey or black. Check on the lightest, a medium and the darkest skin tone; on dark skin use less. White shirt: a slightly cool light grey. Shorts: neutral.
5. **No sun direction.** The soft top light is fine because bodies stay upright; keep it weak, since bench press lies the body down.
6. **Never bake highlights.**
7. **Line check:** keep your thin-dark-line number. Row D was 22.5%, r53 3.1%. FAIL above 5% (try). Add the opposite check, so nothing melts: at stage 25 the delt, biceps, triceps, forearm, chest, 3 belly rolls, 3 quad lobes and calf must each be pointed out on a **shape-only grey render**.

## 4. One-page sheet for the body (make it before more sculpting)
Clothed figure only (tank and shorts). Use the owner's Mammoth / Iron Vik frames as the thickness reference; our own design, not a copy.
- **A** stage 25, front 3/4, in our look
- **B** front, right, back, left, arms straight down
- **C** the same body as plain **grey blocks**: how thick each part is, no muscles
- **D** shoulder and arm pulled apart: delt cap, biceps, triceps, forearm masses, and which lies over which
- **E** the hardest part as a sum: chest slab + belly rolls + side rolls = finished front
- **F** close-ups: elbow fold, forearm meeting the stock hand, ankle meeting the stock foot, knee, back of the shoulder
- **G** three skin tones with their shadow colours, shirt and shorts shadows
- plus a strip of stages 1, 4, 8, 12, 16, 20, 25 as grey blocks

The sheet decides shapes and overlap. **Measured numbers decide thickness.** Mammoth, as a share of chest width: upper arm 0.66, forearm 0.62, thigh 0.66, calf 0.45, waist 0.94. Measure ours on the finished picture, not from the tables: the r53 log (upper arm 1.36, torso 2.72) looks closer to 0.50 than 0.66.

## 5. The order to work in
1. **Grey blocks only.** Match thickness and outline at stages 8, 16, 25. Fill the body black: arms, waist and legs must look chunky as a silhouette. Don't go on until they do.
2. **Big masses with overlap**, about 12 in front and 10 behind, plain grey, no colour. It must already look good here. Shading can't rescue it.
3. **Second-level shapes:** delt lobes, triceps split, belly rolls, quad lobes. Then stop. Small bumps are lost at game distance.
4. **Joins:** elbow, wrist, knee, ankle, neck, waistband, hem.
5. **Shadows**, section 3.
6. **Polish pass 1:** six angles (front, 3/4, side, back 3/4, back, above). List everything, then fix.
7. **Polish pass 2:** the three worst areas only, each cropped to fill the frame next to Mammoth's.
8. **Pose test:** arms down, bench press, overhead, squat, curl. Look for torn joins, stains and gaps.
9. **Game picture** for the owner.

Finish stage 25 and stage 8 through step 7 before building the others.

## 6. Growing: bumps, not balls
- A young muscle is **wide and low**: height at most a quarter of its width (try), its edge melting into the block. Never a full circle outline.
- Order: chest and shoulders fuller first, then arms, one faint belly line, legs, back, then the splits inside a muscle.
- Overlap steps grow with the stage; the masses don't pop in from nothing.
- Every spurt is still visible (your 2.5% check), and stage 1 must sit close to the stock stage 0, so the first spurt isn't a jump to another character.
- Also look at **mixed** bodies (stage 0 torso with stage 12 arms), because each muscle grows on its own.

## 7. Proof sheets
- **Four columns, same body, camera and light:** grey shape only / no baked shadow / baked / baked + game light. If "baked" shows outlines that "grey" doesn't, the shading is faking it.
- **Against the reference:** ours next to Mammoth and Iron Vik at the same height, front and 3/4. Never only against our own older round.
- **For the owner:** normal camera, in Play, clothed, stages 0, 8, 16, 25, front 3/4 and back, stock hands and feet. One picture, with row D beside it.

## 8. Done means
- [ ] Silhouette reads chunky at stages 8, 16, 25
- [ ] Each muscle in 3.7 is visible in grey, with no colour
- [ ] Thin dark lines under 5%
- [ ] No torn or jagged edge at elbow, wrist, knee, ankle, hem
- [ ] Hands and feet are the exact stock meshes (your check)
- [ ] 12k triangles or fewer, arms straight down, 5'0" to 6'6"
- [ ] Three skin tones and low graphics look right
- [ ] Five lift poses without tears or stains
- [ ] The bodies session, which didn't build it, has looked at every crop
- [ ] The owner has said yes to the picture

## 9. Who does what
- **Limbs** builds: sections 1 to 6.
- **Bodies** checks: goes through sections 2, 7 and 8 on limbs' pictures and sends back a numbered list. It doesn't sculpt and gives no scores; it names what's wrong and where.
- PC memory is very tight (0.4 GB free seen tonight): one capped job at a time, no renders beside a Studio Play. Founder lock as usual. Don't publish.
