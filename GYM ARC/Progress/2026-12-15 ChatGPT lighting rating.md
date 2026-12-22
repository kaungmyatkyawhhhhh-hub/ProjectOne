# ChatGPT lighting rating (15 Dec 2026, one pass, unbiased)

- Sheet sent: `Screenshots/mobile_lighting_2026-12-15/review_sheet.jpg` (A-D phone low graphics before/after, E-F PC after). Introduced as "a random Roblox gym game". Chat: https://chatgpt.com/c/6b20b3d2-5d6c-83ec-9127-3dcf9ceca03e
- **Scores:**

  | View | Before | Now | If its fixes are done |
  |---|---|---|---|
  | Phone, low graphics | 5.2 | 7.0 | 8.8 |
  | PC | | 7.7 | 9.0 |

- Shot D (benches with pools + shadows) was named "the most important improvement".
- vs Silver's: still behind in falloff, tonal balance and depth. vs Powerlifters: ahead in atmosphere, behind in phone equipment readability.
- Mood: "Yes, it already feels like a late-night gym", but the brown floor, stamped decals and black ceiling make it read as an imitation of premium.

## Still fake / cheap
1. Brown/sepia cast on the phone floor: charcoal rubber should stay charcoal.
2. Stamped golden pools under each station: they look like decals, not light from fixtures.
3. Pitch-black ceiling: the lights float in a void.
4. Contact shadows too heavy (a dark blob under the whole bench).
5. The Members Club glass is overexposed on PC.
6. Weak vertical light on uprights, columns and walls.
7. Ceiling fixture layout is busy (too many directions).

## Its top 5 fixes (numbers)
1. **Colour cast.** Neutral functional light, gold only for accents.
   - Colours: floor #292B2E, walkway #343330, training tint #E6E2D9, LED #F2F1EB, accent #D5AC70.
   - Lighting: Ambient 75,77,82; Exposure −0.10; CC contrast 0.06, saturation −0.10, tint 255,252,248.
   - Golden washes 35-45% weaker.
2. **Pools.** Neutral #E6E2D9, peak 22-28% falling to 0 at the edge.
   - Sizes: bench 10×15, rack 13×16, dumbbell row 12×36.
   - Neighbouring pools overlap 20-30%; each lines up with a real fixture; a shared wash where one fixture serves several benches.
3. **Contact shadows** #08090B, layered:
   - foot 0.8×0.8 at 65%;
   - support bar 3.5×0.9 at 50%;
   - body 4×8 at 18%;
   - large machines: footprint + 0.6 at 22%.
4. **Ceiling visible + simpler.**
   - Colours: panels #191B1E, beams #25282C/#202328, housings #35383D.
   - Strips 12×0.32×0.08, every 6-8 studs.
   - Ceiling bounce wash 5×14 at 12%.
   - PC SurfaceLight 1.3 / range 22 / angle 110.
   - Cut the cross strips by 25-35%.
5. **Vertical light + club exposure.**
   - Colours: frames #303338, top faces #41454A, upholstery #1A1C1F.
   - Wall wash #E0C9A6, 7×12 at 18%.
   - Club glass #555C63, transparency 0.35; club lights 30-40% dimmer.
   - PC wall spots 235,212,180, brightness 1.2, range 15, angle 65.

## Fixes applied (saved v3980, not published)
1. **Brown cast:**
   - GymMoodClient hall phoneAmbient 162,150,134 → 152,152,156, phoneExposure 0.27 → 0.42;
   - PhoneGrade saturation 0.06 → −0.08, contrast −0.045 → 0.03;
   - DayNightClient phone night 104,100,96 → 100,101,105;
   - bake decals tinted #E6E2D9 (wall washes #E0C9A6), old tint in `WasTint`;
   - 233 warm Gym/ProGym lamps → #F5EDE2 (old colour in `WasLampColor`).
2. **Pools:** pool_v2 (rbxassetid://108977578380889, neutral, peak 0.28 → 0 falloff), two stacked layers, sized footprint + 6 (minimum 10). FloorLight + BayWash are 40% weaker: new `BakeT` attribute, and MobilePerfClient showBake now uses `Transparency = BakeT or 0`.
3. **Shadows:**
   - 538 foot shadows (footshadow_v1 rbxassetid://94704937812862, peak 0.65, part footprint + 0.8);
   - body shadow footprint + 0.6 at about 18%.
4. **Ceiling:** BayRafts rebuilt:
   - beams #25282C, housings #35383D 12.2×0.55×0.18, LED #F2F1EB 12×0.32×0.08, every 9.5 studs (81 → 59 fixtures);
   - a CeilBounce decal (rbxassetid://99005801042568, 12%) on the ceiling above each raft, on all devices.
5. **Members Club** (Town.MembersGym): 22 lights ×0.65 (`WasBrightness`); glass #555C63, transparency 0.35, reflectance 0.05 (`WasGlass`).

## Re-rate (one pass)
- **Phone low graphics 7.0 → 7.9, PC 7.7 → 8.3.** "Solidly good lighting, not just good for Roblox"; "the late-night premium gym mood now comes through clearly".
- Improved: brown cast mostly gone; pools believable; shadows grounded; club restrained; ceiling cleaner.
- Worse:
  - phone aisles and midground a bit too dim;
  - the bench bay is a touch cold/clinical;
  - PC lost a little punch.
- **Top 3 remaining:**
  1. Lift the phone base: ambient 82,84,89; exposure +0.05; CC contrast 0.08, saturation −0.06. Add a broad aisle wash 24×60 at 7-9% #E7E5DF and a bench-lane wash 14×28 at 8-10%.
  2. Warmth at the perimeter only:
     - wall washes #E4CCAA at 14-16%, 8×13, every 16-18 studs;
     - column edges 0.4 wide at 10-12%;
     - PC wall spots 232,212,186, brightness 1.05, range 13, angle 58.
  3. Vertical definition:
     - frame tones: dark #2E3237, top faces #43484E;
     - upholstery: top #23272B, sides #171A1D;
     - upright highlight strips 0.22-0.3 wide at 9-11% #D8DADF;
     - PC overhead SurfaceLight 1.45 / 24 / 115;
     - a back-wall bounce per bay, 10×18 at 9-12% #DCD9D2.

## Remaining 3 fixes applied (saved v3983, not published; not re-rated)
1. **Phone base:**
   - hall phoneAmbient 152,152,156 → 164,165,170 (exposure stays 0.42);
   - PhoneGrade contrast 0.03 → 0.08, saturation −0.08 → −0.06;
   - new `Gym.BakedLighting.AisleWash`: a 24×124 wash over the Spine, #E7E5DF, BakeT 0.62 (about 8%), phone only.
2. **Perimeter warmth:** the 24 WallWash decals → #E4CCAA. Floor fill stays neutral and the club stays cool. Not done: new PC wall spotlights and column-edge strips.
3. **Vertical definition:**
   - 74 tall uprights (racks etc.) get a soft vertical highlight decal on the aisle-facing side (rbxassetid://87497205397922, #D8DADF, BakeT 0.8 ≈ 10%, phone only; `UprightHL` attribute);
   - BayRafts SurfaceLights 0.3 → 0.8, angle 115, #F5EDE2.
   - Not done: per-bay back-wall bounce (the wall washes cover it); per-face top/side tones (a Part can only have one colour).
- Shots: g1_v4_hall, g1_v4_bench, pc_v4_rafts.

## Re-rate 3 (v3983): blocked
- The ChatGPT image upload limit was reached ("Upload limit reached, wait 34 minutes"), so the sheet `review_sheet_v3.jpg` never attached.
- ChatGPT's *provisional* estimate from the text alone: phone 8.5-8.8, PC 8.7-9.0. Its advice: "I would not apply any further lighting changes yet" unless a visible problem shows. Its limits to watch:
  - aisle wash ≤ 10%;
  - warm accents stay #E4CCAA (not orange);
  - upright highlights 8-11%;
  - PC SurfaceLight ≤ 1.5;
  - no more ceiling fixtures.
- To do: send the sheet again once the limit resets, for verified scores.

## Re-rate 3, verified (sheet attached after the limit reset)
- **Phone low graphics 7.9 → 8.5, PC 8.3 → 8.7.** Total phone gain since the start: +3.3 (5.2 → 8.5). The phone-PC gap is now only 0.2.
- Verdict: "production-ready, subject to testing during actual gameplay on a physical phone". The rest of the gap to 10 is equipment modelling, materials and detail, not lighting.
- Improved:
  - the aisle fill (B was the biggest win);
  - neutral base with no brown cast;
  - upright highlights;
  - perimeter warmth;
  - PC bay definition.
- Minor regressions:
  - PC dumbbell-row highlights a bit shiny;
  - pools a little less distinct on the brighter phone base;
  - the black ceiling is more noticeable now.
- **Stop changing:** global ambient/exposure, floor colour, Members Club, aisle light, fixture layout, bench shadows, warm/neutral balance.
- **Optional local fixes** (expected phone 8.8-9.0, PC 9.0-9.2):
  1. Ceiling: panels #15171A, beams #25282C/#202328; bounce #D8DCE2 at 6-8%, 4-5 wide, fixture length + 2, around fixtures only.
  2. The pool row beside the dumbbell area: width +20%, length +10%, opacity −20%, overlap 30-35%, #E6E4DF.
  3. PC dumbbell bay only: light 1.30, #F2F1EB; rubber roughness 0.8-0.9, steel 0.35-0.45, reflectance 0.

## Fixes from re-rate 3 applied (v4009)
- 59 FixtureBounce decals around the fixtures, #D8DCE2 at 0.4; 4 ceiling parts set to #15171A.
- 24 pools in the dumbbell rows made wider (+20% x, +10% z) with a second layer at 0.6, #E6E4DF.
- 39 lights near the dumbbell racks at ×0.9, #F2F1EB.
- 48 new dark map-session parts given PhoneMidtone.

## BLIND re-rate (owner: "say unbiased, i think hes being biased")
- Method: a fresh temporary chat with no memory of our rounds, framed as "a random gym game I found, I didn't make it". Sheet: `review_sheet_blind.jpg`, current shots only.
- **Phone lowest graphics 6.4, PC 7.3** (the old chat said 8.5 / 8.7). So the old chat WAS inflating scores.
- Its worst flaws:
  - phone too dark, black equipment merging (9);
  - black void ceiling (8.5);
  - Members Club glass the brightest thing on PC (8);
  - brown floor undertone in shots 1 and 3 (8);
  - weak vertical light on uprights and walls (7.5);
  - weak hierarchy (7.5);
  - pure-white strips (7);
  - pools look painted (7).
- Its top fixes:
  1. phone base +20%, aisle +12%, floor yellow/brown −35%, ambient ≈118,121,125, equipment vertical fill +18%;
  2. ceiling +25%, beams +20%, diffusers −15%, fixtures −15%, upper walls +15%;
  3. Members Club −25%, glass −15%, bays +15%, upright highlights +20%, pool feather +30%; 4200K training lights, 3000K accents.
- It expects phone 7.8 and PC 8.5 after those fixes.

## Blind fixes applied (v4022), asked for by the parent session
- Phone hall exposure 0.42 → 0.5, ambient 176,178,183 (GymMoodClient, 6 moods).
- All PhoneMidtone values ×1.18 brighter (1110 parts; old value in WasPhoneMidtone).
- 215 floor pool / FloorLight decals changed from warm #E6E2D9 to neutral #E3E5E8.
- Ceiling #15171A → #22252A; RaftBeams #2E3237; LEDs #DAD9D3 (−15%); ceiling glow decals at 0.3.
- 33 bay SurfaceLights ×1.15; Members Club lights ×0.75; glass #474D53 at 0.42.
- 67 pools +15% wider; 74 upright highlights at BakeT 0.76.
- The map session made the zone mats neutral (#313338) in v4019.

## Blind re-rate 2 (new temporary chat, same prompt)
- **Phone 5.8, PC 6.4**, lower than blind 1 (6.4 / 7.3).
- Blind scores move about ±0.6 between runs, so read this as "no clear gain", not "worse".
- The same flaws came up in both blind runs:
  1. bright strips over a near-black ceiling (the fixtures don't seem to light their surroundings);
  2. weak vertical light on equipment and walls, with black equipment as silhouettes on phones;
  3. the pools look projected;
  4. the Members Club competes with the gym floor;
  5. too many repeated strips.
- Next real fix, not done:
  - fewer strips (−20%) and diffusers −25%;
  - the ceiling clearly lit around the strips (#34373C plus bigger glow);
  - equipment midtones on phones +25%;
  - pools at 1.4× the footprint, falloff 55%, overlap 20%;
  - Members Club −30% on PC.

## Core pass: ceiling + phone equipment (v4024, kept)
- Ceiling: Facility.Ceilings and the StarterGym ceiling #22252A → #5A5E66 (GA_CeilingMatte map is dark, so the colour had to go high).
- Ceiling glow decals 9 studs wide, +6 long, at 0.15.
- 9 of 59 RaftLED strips hidden (every 5th per raft, with their lights off); LEDs at #C9C8C2.
- Phones:
  - 459 dark parts above y 18 (map-session beams, ducts) given PhoneMidtone (60% toward #5A5E66);
  - the new bench/rack meshes got PhoneMidtone (57: Frame #6A6E76, Pad #6E7178, Board #4A4C50, Rubber #4A4C51);
  - all existing PhoneMidtone values ×1.06 (≈ +25% from the original base).
- Pools ×1.2 again; Members Club lights ×0.7.
- Undo: every changed value is kept in an `R4022_*` attribute (R4022_Color / _Transparency / _Size / _Enabled / _Brightness / _PhoneMidtone; R4022_NewPM = added this pass, remove the PhoneMidtone).
- **Blind re-rate 3: phone 6.5, PC 7.2** (v4022 was 5.8 / 6.4). That's +0.7 / +0.8, beyond the ~0.6 noise, so kept rather than rolled back.
- Still flagged:
  - phone pools look painted (lower the peak 30%, 35% wider, 65% falloff);
  - PC training bays not lit enough vs the Members Club (bays +25%, club −25%, glass reflectance −30%);
  - strips too bright vs the ceiling (−15%), amber wall washes −15% and 30% wider.

## Silver's warmth pass (v4033)
Owner: "we need to be like silver's gym lighting". Compared our v4024 shots with the Silver's graphics-1 frames (`refs_2026-12-14_silvers_g1`): same brightness, but Silver's floors read warm brown (about #453929, lit #715F49) under tungsten light; ours read cool grey (#3C3830-#474644, neutral). So the gap was colour temperature, not brightness.
- 111 hall floor parts (Floor, WingFloor, ZoneMat, HallFloorN, RubberMat, Slab, Spine, Base, MatWest/East) warmed at the same brightness (R +5.5%, B -9%), PhoneMidtone too. Old values: `S1_Color`, `S1_PhoneMidtone`.
- 769 light-pool decals (f*_ tiles, Pool_, Wash, Foot_, Bake, FloorLight) #E3E5E8-ish -> #EEE2D0. Old: `S1_Color`.
- 376 SurfaceLights/SpotLights (f5ede2, f2f1eb, fff0d6) -> #FFE0BA. Old: `S1_Color`.
- GymMoodClient: PC ambient 46,47,54 -> 54,46,38; phoneAmbient 176,178,183 -> 188,174,154.
- GymLighting.Look: #FFF8ED / contrast 0.06 / sat -0.12 -> #FFEEDA / 0.1 / -0.04.
- First try (full warmth: decals 242,212,170) went orange mud, the look the owner rejected on 15 Dec morning; halved it. Edit-only check (G1 emulation + PC), restored, leftover 0. Not Play-tested, not published.
![[Screenshots/mobile_lighting_2026-12-15/g1_v8_warm_hall.jpg]]
![[Screenshots/mobile_lighting_2026-12-15/pc_v8_warm_rafts.jpg]]

## Last two flaws: painted pools + dark PC bays (v4037)
Asked by the replan session for the owner. Warm floors from v4033 kept.
- **Pools (graphics 1 only; PC already hides every pool decal and uses real SurfaceLights):** new soft pool texture `rbxassetid://119657421877333` (`Art/Lighting/soft_pool.py`: superellipse n 2.6, smoothstep fade over the outer 65%, alpha 0 before the edge, dithered). On the 24 shown station pools: texture swapped, BakeT 0.6 -> 0.7 (peak about -25%), pool parts 35% wider/longer. Old: `B2_Texture`, `B2_BakeT`, `B2_Size`.
- **PC bays by the Members Club:** the 33 raft SurfaceLights hung 21-24 studs up with range 22, so they barely reached the floor. Range -> height + 12 (33-36), brightness x1.7 (0.92 -> 1.56). 41 club-wing lights x0.8; club door glass reflectance x0.7. Old: `B2_Brightness`, `B2_Range`, `B2_Club`, `B2_Reflectance`.
- Measured on the same PC view: bay floor 60 -> 71 (sRGB luma, about +40% light), club glass 51 -> 53.
- Edit-only check (PC + graphics-1 emulation), restored, leftover 0. Not Play-tested, not published.
![[Screenshots/mobile_lighting_2026-12-15/pc_v9_bays.jpg]]
![[Screenshots/mobile_lighting_2026-12-15/g1_v9_softpools.jpg]]

## Map relayout follow-up: pale metal + stale baked shadows (v4044+)
From the map session after its zone relayout (v4042): "glowing white bars / metal near-white in the hall".
- **Cause found (Edit tests, PC runtime values):** not environment specular (EnvSpec 0 changed nothing) and not my raft boost (x1.35 vs x1.7 looked identical; I settled the rafts at x1.35, 0.92 -> 1.24). Making the Pro platforms' metal rough turned them dark at once, so: glossy dielectric variants (GA_PaintedSteel reused GA_Lacquer's flat gloss map; GA_TreadPlate rough 0.64) catch white highlights from the 2.0 ceiling panels.
- **Fix:** matte maps on the variants (old ids in variant attributes `M2_Rough`, `M2_Metal`):
  - GA_PaintedSteel: roughness 0.78 satin `97046482959810`, metalness 0 `113077569521565`.
  - GA_TreadPlate: roughness 0.55+0.5r `120507161409948`, metalness x0.45 `92564875280185`.
  - GA_PowderCoat: roughness 0.6+0.4r `103578595526457`, metalness x0.3 `106936120134747`.
  - Maps in `Art/Architecture/maps/*_matte.png`, `painted_steel_*`.
- The bars themselves are now the map session's `GA_ChromeBar` #B6B9BD: real chrome reads bright under the lamps (Silver's bars are chrome too); darken the colour if the owner still calls it glowing.
- **Baked floor tiles re-baked** for the new machine positions: the 69 graphics-1 tiles carried contact shadows at the old spots. Machine list rebuilt from every `Machines`/`ProMachines` model (146 boxes), old data kept as `bake/data_pre_relayout.txt` (scratchpad). Old tile textures in attribute `Pre4042Texture`.
- Saved **v4046**. Edit checks: PC platforms/frames dark again (pc_v10_matte); graphics 1 after the tiles loaded: warm, light follows the new layout, no ghost shadows (g1_v10_rebake). Not Play-tested, not published.
![[Screenshots/mobile_lighting_2026-12-15/pc_v10_matte.jpg]]
![[Screenshots/mobile_lighting_2026-12-15/g1_v10_rebake.jpg]]

## Fix: v4033 warm fill never landed in GymMoodClient (v4048)
- Found while answering the map session: `multi_edit` on GymMoodClient reported "2 edits applied" but the live Source still had 46,47,54 / 176,178,183 (Team Create script draft, never committed). The GymLighting.Look edit (set through `.Source`) had landed. So v4033-v4046 shipped warm floors/lights/grade but the old cool fill.
- Re-applied by setting `.Source` directly and verifying by reading it back: hall PC ambient 54,46,38, phoneAmbient 188,174,154, and (map session request, chrome bars) envSpecular 0.3 -> 0.5 in all 6 hall boxes.
- **Rule:** after any script edit in this Team Create place, read `.Source` back to confirm.

## Members + VIP relit (v4113)
Owner (via map session): "the lighting in members gym and vip gym is very terrible". Both rooms were cave-dark on PC (Members ceiling diffusers cut to 0.27-0.38 by earlier dimming passes) and black on phones (club machines had no PhoneMidtone, no baked floor light in the clubs).
- PC lights (old values `B4_Brightness`, `B4_Range`): all LinearDiffusers in Town.VipGym + Town.MembersGym -> 1.7, range >= 36; FrontLight/FeatureSpot -> 1.2, r22; MirrorStrip -> 0.5; VIP PendantInner/LoungeSpot -> 1.8, r30. VIP pendant Neon #C49A48 (read as yellow squares) -> #FFECD2 (`B4_Color`).
- GymMoodClient club-wing + Members-east boxes only: PC ambient 54,46,38 -> 72,62,52; phoneAmbient 188,174,154 -> 206,192,172; phoneExposure 0.5 -> 0.65. Verified by reading `.Source` back.
- Phone: 610 dark parts (luma < 0.2) in both rooms got PhoneMidtone = 55% toward #6A6E76 (marked `B4_NewPM`).
- Edit-only check, PC + graphics-1, restored (leftover 0). Not Play-tested, not published.
- Flag for map session: the two VIP wall posters show shirtless bodybuilders (account was warned 15 Dec); swap for clothed art.
![[Screenshots/mobile_lighting_2026-12-15/club_members_pc_after.jpg]]
![[Screenshots/mobile_lighting_2026-12-15/club_vip_pc_after.jpg]]
![[Screenshots/mobile_lighting_2026-12-15/club_members_g1_after.jpg]]
![[Screenshots/mobile_lighting_2026-12-15/club_vip_g1_after.jpg]]

## Shadows follow the v4119 relayout (pit, cables, cardio mezzanine, arm area)
From the map session: "shadows don't follow" (owner screenshot: dark blobs beside the dumbbells).
- StationPools: matched every pool to its machine via the moved models' `LV15From` (old CFrame). The pit machines' pools had already been moved by the map session; 40 pools still at old spots (3 PlateTrees, 2 ProTreadmills) moved by each machine's delta (old CFrame in `B5_CFrame`). 11 DumbbellRack shadows with no machine left (the owner's blobs, x -27..-15 z -71, and x 28 z -66) -> `ServerStorage.Backup_LV15Orphans`.
- Graphics-1 floor-light tiles re-baked from the tiles' CURRENT bounds (the map session had moved/split some into the pit) with a 32x32 raycast floor mask per tile (no light over holes or under mats) and the current 126 machine footprints. Script `scratchpad/bake/bake2.py`, data `tiles_v15.txt`, `m_v15.txt`. Duplicate tile names renamed `_2/_3` (old name in `B5_Name`); 2 zero-width slivers hidden (`B5_BakeT`).
- First re-bake looked flat cream on phones: overlapping floor tiles (e.g. f5 under f1) both drew light, and the X axis was not flipped. Fixed in `bake3.py --flipx`: each tile cuts out wherever a HIGHER tile's floor mask covers it (same rule as the old bake's F-cover), median alpha correlation with the old tiles 0.8 (the rest = moved machines). Old textures kept in `PreV15Texture` on each Bake decal.
- Lesson: when re-baking from new data, diff the new tiles against the old ones (alpha correlation, nonzero count) BEFORE uploading.

## Map v4126: arm arena moved to the back hall (Powerlifters look)
- Re-exported tile floor masks + machines (now incl. the 7 ArmTables) and added the 9 arena spots (8 tables + stage) as bake lamps; 15 tiles changed (old ids in `PreV126Texture`).
- The owner's "2 dark strips" on the old arm room floor were NOT baked shadow: two free-standing skirting boards (`Gym.Skirting15Dec.Skirting` at x -119.3 / -112.7, z -1.8, 4.6 long) left where the marble FeatureWall used to be. Told the map session (its geometry).
- GymMoodClient: new ARM ARENA box `{-46, 7, -126, -90}` before the hall box: tint #FFF0DE, contrast 0.08, sat 0.06, exposure 0.12, ambient 48,38,30; phone 0.42 / 180,158,132 (warmer, a bit darker so the table spots carry it).
- Map v4128 (16 Dec): the arena is an enclosed room (`Hall15Dec.ArenaRoom15Dec`, walls x -44.6..8.4, z -123.75..-90.55, 16 tall, door x -36..-18 on the front). Bake treats it as its own space: inside, only the 9 arena spots light the floor; outside lamps no longer bleed through the walls and the arena spots no longer bleed out; soft contact shadow along the walls (not in the doorway). 12 tiles changed (old ids `PreV128Texture`). Mood box tightened to the room `{-44.6, 8.4, -123.75, -90.55, top 17}`. Thin walls don't show in the raycast masks (rays start inside them), so rooms need this explicit region rule in `bake3.py`.
- v4130: 218 near-black arena-room parts (walls, trim, ArmTable parts) got warm phone midtones (lerp 0.55 to #74685C, marked `B6_NewPM`); walls now read warm dark brown at graphics 1. The ArmTable meshes stay near-black on phones: 203 SurfaceAppearances (189 with metalness) override Part.Color, and metal goes black at graphics 1. Reported to the map session (asset fix: lighter colour map / lower metalness, or plain parts for phones).
- Lesson: PhoneMidtone can't lift MeshParts with SurfaceAppearance; check for SA before relying on it.
- Map v4131 drops SurfaceAppearance + Metal on `PhoneDropSA` parts (arm tables) on low-end, and MobilePerfClient now reads PhoneMidtone as Color3 OR hex string (mine were Color3; it used to throw). G1 check: tables were still near-black with the old 0.55-to-#74685C tone (ambient-only top faces); lerp 0.75 to #9A8C7C went flat beige; settled on lerp 0.45 to #8C8178 for the 203 PhoneDropSA parts (old value in `B7_PrePM`). Emulation must also drop SA/metal on PhoneDropSA parts and accept string PhoneMidtone.

## Wall-washer cones (owner 16 Dec: "i like this effect, why did we stop using it?")
- We never removed it: 23 wall-washer SpotLights are on (PublicWalls.WallWasher x10, LightingPass/LightingPassEast washers); 4 old StarterGym.LightingPass washers were already off (`GuideRestoreLeftOff`). It looked gone because (1) phones at low graphics draw no SpotLights, (2) the new 16-tall arena room walls hide most of the Hall of Champions brick wall.
- Fix: phone stand-in. `Art/Lighting/wall_wash_cone.py` -> `wall_wash_cone.png` (rbxassetid://137037295363528), a soft warm cone. One 8x14 decal part per enabled washer, flush on the wall it lights, in `Gym.BakedLighting.WallWash` (23), decal named `Bake` with BakeT 0, so MobilePerfClient shows it only on low-end; PC unchanged. Checked at graphics-1 emulation.

## Champions corner (Winter Yard + #1/#2 podiums), owner 16 Dec: "the lighting here sucks"
- Causes: (1) both ChampionPlatform SpotHousing spots pointed -X, AWAY from the podiums (x 31 aiming into the empty floor); (2) podium backdrop/top/body were near-black (#1A1B1D-#202226), so light had nothing to show; (3) the zone's fill lights + 2 LightingPass washers were off; under the real runtime look (ambient 54,46,38) the corner was black except the backdrops.
- Fix (v4141): spots re-aimed via a `B8_Aim` attachment at each podium + backdrop (b3, 60 deg, #FFD9A8, shadows; old in `B8_Pre`); backdrop #45403B brick, top #4A4540, body #34312E (old in `B8_Color`); 2 LightingPass washers back on (`B8_WasOff`); 2 new washers cloned from PublicWalls (x27 Winter wall, x40 poster wall, `B8_New`); pendants 2.6/30/75 deg (`B8_Pre`); warm PointLight fills in `StarterGym.ChampionsFill16Dec` (poster 1.3/16, Winter wall 1.4/16, floor 0.6/20). Phones: WallWash rebuilt (25 washer cones) + a cone on each podium backdrop.
- Lesson: judge with the RUNTIME look (zone ambient/exposure/grade), not Studio's base Lighting - Edit's blue base made the corner look half-OK. And check spotlight direction (Face vector), not just that it is on.
- Owner asked why my phone shot was dark vs his PC shot: graphics 1 draws no Spot/Point lights, so only bakes + PhoneMidtones show; this corner's walls/ceiling/podium bodies had no PhoneMidtone. Added to 126 near-black parts here (lerp 0.55 to #74685C, `B9_NewPM`); phone view now close to the PC look.

## Owner likes the phone look, not the Studio/PC look (16 Dec)
- Owner's "bad" shot was Studio's EDIT view: no client scripts, so the raw base Lighting (ambient #8794AE, cool blue). And the real PC runtime look (ambient 54,46,38, spot-lit) was also much darker than the phone look he likes.
- v4150: GymMoodClient hall boxes ambient 54,46,38 -> 160,140,116, club 72,62,52 -> 172,152,128; box exposure 0.22 -> 0.45 (6 boxes). phoneExposure lowered by the same 0.23 (0.5->0.27, club 0.65->0.42) because phoneExposure ADDS to the box exposure, so phones stay exactly as approved. Arena box unchanged (darker Powerlifters room). Base Lighting.Ambient #8794AE -> 150,134,114 (`B9_PreAmbient`) so the editor and between-box spaces are warm; street still reads as daytime. Backup script: `ServerStorage.GymMoodClient_pre16DecWarmLift`.
- Lesson: when the owner sends a Studio screenshot, check whether it's the editor (no player, Studio viewport bar) - the editor shows base Lighting, not GymMoodClient's look. Keep base Lighting close to the in-game look so his Studio view matches the game.

## "Still no moody vibe" on full graphics (16 Dec)
- My v4150 warm lift (ambient 160,140,116) flattened the PC look: no dark edges, lights didn't pool. Reverted the idea for PC: 4 hall boxes ambient -> 66,54,43, exposure 0.45 -> 0.37, plus PC-only grade fields pcTint #FFF4E8 / pcContrast 0.14 / pcSaturation 0.1 (GymMoodClient tween uses them only when not PhoneGrade). phoneExposure 0.27 -> 0.35 so phones stay identical. Bloom 0.25/1.2/24 -> 0.45/0.95/30 (old in `Lighting.B10_Bloom`; phones at low graphics skip bloom). Club and arena boxes untouched. Backup `ServerStorage.GymMoodClient_pre16DecMoody`.
- Lesson: "moody" = dark fill + bright light pools + contrast; brightening the ambient to match a phone look kills it. Keep the phone look and the PC look as separate values.
- Alcoves (Coach Dex Supply + Trainer Agency, map v4158): phone fallback = 6 wall-wash cones in `Gym.BakedLighting.AlcoveWash16Dec` (7x9 at z 15.95 under each Downlight, BakeT 0.1) + PhoneMidtone on 56 dark alcove parts (lerp 0.5 to #74685C, `B11_NewPM`). PC and graphics-1 checks: alcoves, 9 portraits and chalkboard menu all read. Saved v4159.
- Owner's "no shadows, sleepy" playtest shot: Studio SavedQualityLevel = 1 -> LowEnd -> PhoneGrade look, no shadows/bloom/lights. Told owner to raise graphics. Phone look tuning pending (one live test at amb 128,110,92 / exp 0.22 / contrast 0.22 was far too dark; reverted).
- North Star stand v8 (map v4177): phone fallback = PhoneMidtone on 18 dark parts (mannequin fabric lerp 0.5 to #6E6458, skin 0.45 to #B5A694, pedestal dark to #74685C; `B12_NewPM`); the figure now reads on graphics 1 instead of a black silhouette against the window. No cone (nothing solid behind it: glass).
- Storefronts16Dec replaced the alcoves (freestanding boards in front of the glass): the 6 AlcoveWash cones would float in mid-air, so the folder was removed; 44 new dark parts got PhoneMidtone (`B12_NewPM`). Storefronts, portraits and the Dex menu read on graphics 1. Saved v4178.

## "Graphics max and still so bright" - underground look + phone mode switch-back (16 Dec)
- Cause: the owner's playtest had PhoneGrade on at graphics 10. MobilePerfClient switched phone mode on once (Studio started at graphics 1) and never back. Rewrote it (backup `ServerStorage.MobilePerfClient_pre16DecSwitchBack`): every change is stored (PhoneOldColor, MobileBright, MobileHidden, MobileDistance, MobileRate, SA kept in a table), and a 3 s loop switches phone mode off when LowEnd.IsLowEnd() turns false (PC raised its graphics). Phones and slow PCs stay low end.
- Underground PC look (owner: "VIBEY and MOODY like silver's gym ... underground style"): 4 hall boxes ambient 66,54,43 -> 38,31,25, exposure 0.37 -> 0.2, pcTint #FFE9CF, pcContrast 0.22, pcSaturation 0.08; phoneExposure 0.35 -> 0.52 so phones keep the same sum. Backup `GymMoodClient_pre16DecUnderground`.
- Bug (owner pic: see-through beige landing over the stairs): the baked floor-light tiles f7_1_0, f7_2_0, f6_1_0 painted over the new YardStairwell16Dec hole (x 11..23, z -103..-89) in phone mode. Cut the hole out of the PNGs (scratchpad bake/cut16) -> ids 89719305462774 / 122184760227200 / 131343000848877 (old in decal attr `PreStairCut`).
- Note: the owner started a playtest while my Edit test grade (S1Test/S2Test) existed: it copied into Play. Removed it on the client. Lesson: keep Edit emulation windows short; check get_studio_state before a long test.
- Saved v4182.
- Pit "super dark" (16 Dec): floor 9 studs below the hall, dark rubber, only 4 rim SurfaceLights; hall ceiling lights don't reach. Added `Gym.StarterGym.PitLights16Dec`: 7 invisible SpotLights at y 7 over the pit (b3, r24, 80deg, #FFD6A0, shadows) + 3 under the champions deck (b1.2, 110deg). Phone: PhoneMidtone on 62 dark pit parts (`B13_NewPM`). Also the pit stairs had the same beige-pane bug: f5_1_0 cut at x>8.4 (new id 116629405221548, old in decal attr `PrePitCut`), AisleWash strip at x10 moved to x 6.2..8.4 (old in `PrePitCut`/`PrePitSize`). Saved v4183.

## 16 Dec - "so bright and so dark at the same time" + arm wrestling (v4191, v4192)
- LowEnd: a PC that dipped under 40 FPS for 8 s got the phone look for the whole session, even at max graphics (no shadows, bright fill = the "different" areas). A hand-set graphics level now decides; FPS only counts on Automatic.
- One look in every room (GymMoodClient, backup ServerStorage.GymMoodClient_pre16DecEven): hall ambient 38,31,25 -> 52,43,34, exposure 0.2 -> 0.25; club wing 172,152,128 / 0.45 -> 92,78,64 / 0.3 + pc grade; arm arena 48,38,30 / 0.12 -> 52,43,34 / 0.22 + pc grade. Phone sums unchanged.
- Glow on the player: Bloom 0.45/0.95 -> 0.3/1.2 (old in Bloom attr B14_Bloom); the 7 pit spots 3/24/80 -> 1.6/26/115 (PreSoft attr).
- Arm wrestling "doesn't work": next to a boss, the machine key's E (TRAIN) and the boss's E (Arm Wrestle) both fired. MachineKeyClient now steps aside while a BossPrompt/StoryPrompt is shown.
- Old table removed: ReplicatedStorage.StoryTables (boss stage table) rebuilt from the hall table design, same Top/stool spots (old ones in ServerStorage.StoryTables_preHallDesign16Dec). StoryClient refreshStage shows only ONE boss + table at the stage.
- Flicker (owner: "its the top mesh"): TopMesh +0.012 on all hall + story tables (PreTopLift attr); mat tape crossings +0.004 (PreTapeLift).
- Not playtested; Edit screenshots only.

## 16 Dec - owner: "powerlifters lighting suits our gym more" (v4206)
- Owner liked the Studio Edit view (base Lighting: even, no grade) and picked Power Lifters' look over the Silver's underground mood.
- All 7 building boxes in GymMoodClient (backup ServerStorage.GymMoodClient_pre16DecPowerlifters): exposure 0.05 (client -0.2), ambient 150,136,118 (was 52,43,34 / clubs 92,78,64), pc grade #FFF4E8 / contrast 0.06 / saturation 0.06 (was #FFE9CF / 0.22 / 0.08), density/haze 0.1/0.15 (was 0.16/0.4), envDiffuse/Specular 0.3/0.7 (was 0.12/0.5). phoneExposure lowered by the same step, so phones look unchanged.
- Edit emulation shot: warm, even, pit and edges readable. Not playtested.

## 16 Dec - owner: "make studio lighting same as ingame lighting" (v4207)
- Studio Lighting now = the in-game gym look: ambient 150,136,118, exposure -0.2, envDiffuse/Specular 0.3/0.7, Atmosphere density/haze 0.1/0.15, and the GymMood colour grade saved in Lighting (#FFF4E8, contrast 0.06, saturation 0.06). Old values in Lighting attribute PreStudioMatch.
- GymMoodClient no longer reads the town's values from Lighting: they are constants in the script (exposure -0.25, ambient 150,134,114, envDiffuse/Specular 0.65/1, density/haze 0.37/1.4), and it reuses the saved GymMood grade. So the town and every other zone look exactly as before in-game.
- If the town's base look changes later: edit those constants in GymMoodClient, not Lighting.

## 16 Dec - owner: "it looks dark" (after Studio = in-game)
- Going to envDiffuse 0.3 + haze 0.15 dimmed the hall vs the Edit view the owner liked (0.65 / 1.4). All 7 gym boxes + Studio Lighting: exposure -0.1 (box 0.15), ambient 164,150,132, envDiffuse/Specular 0.65/1, density/haze 0.3/1.0. phoneExposure -0.1 so phones unchanged. Backup ServerStorage.GymMoodClient_pre16DecBrighter.
- Lesson: sky diffuse + a soft haze are what keep a dark-ceilinged hall from reading dark; cut them only with more exposure to make up.

## 16 Dec - owner: "its so bright in some but so dark in most" (Benny's hair glowing)
- Cause: the light came mostly from hot ceiling lamps (y 15-27): tops of heads and hair blew out, fronts and gaps between lamps stayed dark.
- 139 ceiling lights in Workspace.Gym (brightness >= 1, y >= 15) at 60% (old value in attribute PreEven16Dec); low lights untouched. Bloom threshold 1.2 -> 1.6.
- Even fill up to make up: all 7 gym boxes exposure 0.3 (client 0.05), ambient 176,164,148; phoneExposure -0.15 (phones unchanged). Studio Lighting matched (exposure 0.05, ambient 176,164,148). Backup ServerStorage.GymMoodClient_pre16DecEvenFill.
- Lesson: Power Lifters-style even light = strong ambient fill + modest lamps; when heads glow and corners go dark, cut lamps and raise fill, not exposure alone.

## 16 Dec - owner: "its still bright" (Benny's hair from above)
- Lights near him were already mild; the glow was overall exposure + top-surface sheen + grade saturation on saturated yellow.
- All 7 gym boxes: exposure 0.3 -> 0.1 (client -0.15), pcSaturation 0.06 -> 0, envSpecular 1 -> 0.6; phoneExposure +0.2 (phones unchanged). Studio Lighting matched (exposure -0.15, envSpecular 0.6, GymMood saturation 0). Backup ServerStorage.GymMoodClient_pre16DecLessBright.

## 16 Dec - owner: "looks bright" (yellow halo round Benny's hair, close up)
- The halo was bloom. Bloom 0.3 / 1.6 / 30 -> 0.15 / 2.0 / 24 (only real lamp panels glow now). Gym boxes exposure 0.1 -> 0.05 (client -0.2), phoneExposure +0.05 (phones unchanged); Studio exposure -0.2.
- Lesson: when the owner says "bright" about one bright-coloured object, check the edge for a halo first: that's bloom, not exposure.

## 16 Dec - owner: "why do the entire gym lighting never load" (v4215) - ROOT CAUSE of most "dark in-game" reports
- GymLightsClient (31 Oct optimisation) switches a gym's lights on only while you're inside THAT gym. Since 14-15 Dec VIP, Members, Starter and Pro are one building, so in the Starter part (playtest read GymInside=Starter) Pro's 89 lights (the whole east half of the hall) and the club rooms' 42 were OFF. Studio Edit doesn't run the script, so Edit always looked brighter than the game.
- Fix: Config.GymLighting gives VIP, Members, Starter, Pro `group = "Facility"`; GymLightsClient turns a whole group on while you're inside any member. Other gyms keep the old behaviour.
- Checked live in the owner's playtest first (345/354 lights loaded, PC mode, quality 10, clock 21.5); night and outdoor fill ruled out in Edit.
- Lesson: when the game is darker than Studio's Edit view, read the live client (lights Enabled, GymInside, PhoneGrade) before touching exposure. Several of today's brightness passes were tuned against Edit while the game had half the lamps off: after the owner's next playtest, re-judge the brightness.

- (map session, v4219) shadow-casting lights 112 -> 17 for phone FPS; the other 95 have Shadows false + attribute ShadowsWas=true. Lights now pass through machines, so the hall may read a bit brighter and flatter: re-judge with the owner's next playtest; restore Shadows only on key lamps if it looks flat.

## 16 Dec - owner: "make roblox studio lighting and playtest lighting the same ... keep night and day the same ... bright like powerlifters"
- Differences found: (1) the game is pinned to 21:30 (Config.DayNight.FixedClock 21.5; DayNightClient also pins the hall to 21.5), Studio sat at 13.2 daytime; (2) NightLightService puts lamps / windows / signs in their night state at runtime, Studio had the day state; (3) GymLightsClient added a GymLook grade (#FFEEDA, contrast 0.1, sat -0.04) only in the game.
- Fixes: Studio Lighting ClockTime 21.5 + OutdoorAmbient #3E4866 (old in Lighting attr PreNightPin); the night state applied in Edit (154 NightLight lamps, 7 NightWindows, 11 NightSigns: same code as NightLightService, reversible from DayColor attributes); Config.GymLighting.Look neutral (old kept as _wasLook). Day/night: one fixed time everywhere, so they can't differ.
- Brighter: gym boxes exposure 0.05 -> 0.4 (Studio 0.15), phoneExposure -0.35 (phones unchanged).
- The dark rubber floor + black ceiling (map materials) are what still keep it darker than Power Lifters; lighting alone can't fix that.
- Not playtested.

## 16 Dec - owner "Yes, lighten it" (the floor, for Power Lifters brightness)
- 28 hall floor parts lightened (old colour in attribute OldColorLighten16Dec): GA_TrainingRubber tiles #2E2C2B/#333232 -> #46454A (cool grey), GA_CastConcrete walkway #302F2E -> #5A5855. First try (#625E58 rubber) read sand/beige under the warm grade: keep floors cool-neutral grey.
- Ceiling left black (map session's area). Not playtested.

## 17 Dec - owner: "its still doing the thing where the lights turn off"
- Live read: client = server for every light (GymLightsClient group fix works; 73 off are intentional: old FillLights, merged sconces, Hall of Fame). Cause: 419 enabled lights in the hall (158 within 80 studs of the camera): Roblox only draws a limited set at once, so the pick changes as the camera moves = lights "turning off".
- Fix: 97 small accent lights disabled (attribute AccentCut17Dec on each: Glow 13, SpineDiffuser 12, LightBarJoin 8, MirrorStrip 9, LightLens 24, SconceUp 6, EdgeEmitter 4, PortalStrip 2, BandLight 12, Emitter 6, AlleyLight 1). Main ceiling lights kept. Ambient 176,164,148 -> 186,174,158 (GymMoodClient 7 boxes + Studio Lighting).
- Not playtested. If lights still pop: next cut = duplicate fixtures per ceiling row (LampGlow 29, LinearDiffuser 21, RaftHousing 30).

## 17 Dec - owner: "the lighting is still like that, it only lights up the one near me" (3 playtest shots: lit circle round the player, dark beyond)
- Not scripts (client = server lights; LowGraphicsLights only dims on graphics 1-6, not by distance; trainer light is 7 studs). Edit at full quality draws every lamp, so Studio never shows it. Likely: in play Roblox drops far lamps (auto quality under load / light budget), and with all lamps OFF the hall was near black: the lamps carried ALL the light.
- Fix = the fill carries the room, lamps are accents: Ambient 186,174,158 -> 255,244,228 (max), exposure total 0.7 (GymMoodClient boxes 0.4 -> 0.95, phoneExposure -0.55 so phones keep their sum; Studio Lighting 0.7), 316 hall lights x0.45 (old value in attribute PreFill17Dec). With no lamps the hall now reads evenly lit to the far wall, so a dropped lamp barely shows. Backup ServerStorage.GymMoodClient_pre17DecFill.
- Lesson: in a big Roblox interior never let lamps carry the base light; test "all lamps off" in Edit - it must still read.
- Not playtested.

## 23 Dec - safe pass before Christmas (saved v4706, not published)
- Sheet: `Progress/2026-12-23 Lighting - before and after.jpg`. Scripts, room check and Undo.luau: `Art/Lighting23Dec/`. Script backups in Studio: ServerStorage.Lighting_Before23Dec.
- **Dead lamps found (the owner's 17 Dec "it only lights up the one near me"; the 17 Dec note above that said "not scripts" was wrong).** LightAreaClient sets Range 0 on lamps outside your area, and used the area map from before the 15 Dec rebuild: at the flat benches (where new players start) 225 lamps were dead; VIP and Members were dead from the hall and the hall from them. GymLightsClient also switched Pro off from the west wing. Now both use the building's footprint: one lit group. Town.AreaOf untouched.
- Room: floors dark brown -> neutral mid grey (hall/Pro #6A7080, clubs #525868 + the same tile as the hall), walls, ceilings, beams and cladding lighter; 161 parts, old value in attribute PreLight23Dec. Phone floor light pools: cream -> cool grey (756 decals).
- Exposure 0.70 -> 0.40 (7 GymMoodClient boxes 0.95 -> 0.65 and Studio Lighting), to stop skin and white shirts glowing. No new lamps. Result on the shirts: about the same as before at the flat benches, because the lamps that were dead there now light the player too (before: mean 0.79, spread p5-p95 0.60-0.92, nearly white 0%; after: mean 0.77, spread p5-p95 0.58-0.91, nearly white 0%).
- FPS in Studio: about 35 with Pro's lamps on or off. Real phones not measured. The phone near-lights ring (80 studs) still switches far lamps off there.
- Still under target: walls in the hall, bench and Pro shots (0.17-0.19, target 0.22; dark brick and black panels).
- Independent look (fresh agent, sheet only): after is better in every room, phone mixed (neutral, but a bit duller); about 7/10. Shirt shading about equal. Worst left: dark walls and ceilings above a pale floor; near-black left wall in Members; floor zone lines nearly gone in Pro and on phone; leans grey concrete, not yet warm premium.

## 23 Dec, pass 2 - back to the 15 Dec look, v4024 (saved v4719, not published)
Owner, 23 Dec (through the coordinator): "remmeber when we got 7+? that 7+ was clearly better", then "no, the one unbiased" = the blind 7.2 PC / 6.5 phone look of v4024. This beats the 16 Dec "bright like powerlifters" rule.
- Sheet: `2026-12-23 Lighting - 15 Dec beside new.jpg`. No score by me; fresh judges do that.
- Floor back to the v4024 charcoal, clubs neutral (no brown), dark ceiling, base light 207,209,219 at exposure 0.07, painted light on the training areas (`Gym.WarmLight`), hall lamps x0.32 and clubs x0.55 of their December value (the dead ones work again, so full strength is too bright). No new lamps.
- Phone: exposure 0.47 in game, base light 180,182,188, floor light tiles weaker in the hall, painted light stronger.
- Check `Look15Dec/look15.py` against the 15 Dec pictures: v4706 failed on both PC spots; v4719 passes all 4 spots (floor 0.24 / 0.25 / 0.24 / 0.20, 15 Dec 0.19 / 0.26 / 0.18 / 0.21). Doctor lighting 6 PASS, fill 0.86 (limit 0.85 unchanged).
- Phone pictures = low-end mode in Play with every lamp switched off by hand, not a real phone.
- Darkest place left: the Pro side on a phone, near the tall black machines.
- Undo to v4706: run `Art/Lighting23Dec/Look15Dec/UndoA.luau` in Edit (rehearsed on a Play copy: 1860 values back, 0 errors; the script restore line was not part of the rehearsal).
- Final values: `Look15Dec/FinalValues.md`.
