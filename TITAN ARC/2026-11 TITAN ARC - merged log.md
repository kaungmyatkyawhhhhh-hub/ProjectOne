---
tags: [log, merged]
created: 2026-12-23
---
# 2026-11 TITAN ARC - merged log

Short notes from 2026-11 that few or no other notes pointed to, merged on 23 Dec 2026. Each `##` heading is the old note's name; a quoted status line is what that note said then and may be out of date. Originals: git commit `dea90f46e`.

## 2026-11-12 Stomp Evolution - All armour sets (Stone v12, Iron v4, Magma, Storm, Crystal)

### Stomp Evolution - All armour sets (Stone v12, Iron v4, Magma v1, Storm v1, Crystal v1)

Date: 2026-11-12 (owner 18:43: "ok good now continue with all the next ones"). Place saved as version 29 (not published).

#### How
- ONE shared armour script for every set: `set_v1.py` (geometry) + `set_paint.py` (paint) + `export_set.py`, switched with SET_THEME = stone / iron / magma / storm / crystal.
- Every set inherits all the fixes from the owner's feedback: Iron v4 geometry, faceted crisp chamfers, hard edges over 32 deg, the detail pass, high-contrast paint, ROBLOX Boy hands with a SurfaceAppearance glove, sabaton boots, angled rims, symmetric.
- About 29-31k triangles per set.
- Only the signature parts and palette change per theme.
- dome_top() bug fixed: it could return the UNDERSIDE of the shoulder dome, so magma chimneys were built inside the shoulder. It now takes the highest surface point within 3 units.

#### Sets (design from the approved line-up v5 + owner rules)
| Set | Look | Signature parts |
|---|---|---|
| Stone v12 | sandstone, lime glow, carved glyphs, cracks, moss | 3 lime crystals seated on each shoulder, lime crystal fangs, knee gems, greave spikes |
| Iron v4 | dark forged iron, cyan | blade fin per shoulder, sapphire, crystal fangs, polished trims |
| Magma v1 | black basalt, glowing orange cracks | a basalt CHIMNEY vent (glowing mouth) on each shoulder plus 2 basalt spikes, a spine of basalt spikes down the back, GLOWING soles, orange fangs |
| Storm v1 | electric violet metal | jagged lightning-bolt pieces ROOTED in the shoulders (the line-up had them floating; owner rule: nothing floats), lightning-bolt fins on the forearms, puffy cloud collar, zig-zag glow channels |
| Crystal v1 | pale ice plates, cyan + pink | big cyan/pink crystal clusters on the shoulders, crystal WINGS on the back, crystal shards on the forearms, alternating cyan/pink fangs |

#### Asset IDs (group 33151111, all Approved, all textures loaded in Studio)
| Set | Model | Torso | LeftArm | RightArm | LeftLeg | RightLeg |
|---|---|---|---|---|---|---|
| Stone v12 | 138252396562248 | 132706939300282 | 92075542696935 | 96318076405091 | 117201072700673 | 73145645605923 |
| Iron v4 | 83216073305468 | 131686619369699 | 96239379245097 | 76939187330521 | 89513494330436 | 128787975293152 |
| Magma v1 | 95215636020983 | 92305065134493 | 107347107822712 | 89990896464678 | 78688435379046 | 103653919769702 |
| Storm v1 | 127144244448803 | 78868955212783 | 122106301821962 | 117787828540148 | 137538806270035 | 96304316788148 |
| Crystal v1 | 108276924851944 | 118106073155799 | 134407564777110 | 133229166674494 | 111162744147304 | 136891669023399 |

Attachments: the Iron v4 template's attachments plus the json centre shift per part, applied as (dC.x, -dC.y, dC.z).

#### Tested
- Studio, Edit: line-up of all 5 next to Korblox (all_sets_lineup.jpg). Every texture Success.
- Play: ArmourKit.Apply on the owner's avatar for each set in turn. All OK: 13 textured parts plus 2 SurfaceAppearance gloves each, accessories kept (magma_on_avatar.jpg).

#### Left / later
- Storm: "sparks at the boots" from the line-up not done yet (better as a particle effect in-game than geometry).
- Magma chimneys read a bit thin from far away; could be wider.
- Capes (Iron, Star) = accessories, later. Star set (stage 8) not built yet. Brawler and Starter stages not built.
- Delete Workspace test rigs (*Test, KorTest) and BundleRefs before publishing.

## 2026-11-12 Stomp Evolution - Armour sets finish (Starter, Brawler, Star, Magma v2, Iron v5)

### Stomp Evolution: armour sets, finish pass (12 Nov 2026)

All 8 stages built and tested in Play on the owner's avatar. Place saved. Group 33151111, all assets Approved.

#### Asset IDs
| Set | Model | Torso | LeftArm | RightArm | LeftLeg | RightLeg | Extra |
|---|---|---|---|---|---|---|---|
| Starter | 125889359808975 | – | – | – | 71466594645651 | 123651842609602 | – |
| Brawler | 92916546002824 | 95656537849910 | 101042518646545 | 92236207736236 | 87059187602884 | 140114315898318 | – |
| Magma v2 | 111660022569313 | 137186650904792 | 105257903050346 | 124430025130489 | 84682661160169 | 118638155687524 | – |
| Star | 113160683912171 | 78049931328668 | 128833518724152 | 119955074759344 | 77507626351348 | 73092899424923 | 86535098135155 |
| Iron v5 | 75998039938381 | 78675876819915 | 71321453647759 | 106364617922494 | 91693049918212 | 119040529627981 | 135645625421641 |

Earlier: Stone v12 model 138252396562248; Storm model 127144244448803; Crystal model 108276924851944.

#### What changed
- Starter: LowerLeg + Foot only (padded boots, 4 parts). Brawler: padded straps/rivets, 12 parts.
- Star: gold star shoulders with gems, long cape + gold halo ring with 7 stars (accessories, Extra map).
- Iron v5: short cape accessory. Cape handle attachment +0.24 Z so the back rune doesn't poke through.
- Magma v2: wider chimneys (r 27, h 86). Storm: 2 spark emitters on the boots.
- ArmourKit: Apply removes old ArmourPiece accessories; if the set has accessories it removes the player's accessories on the same attachment or WaistBackAttachment (a player's own cape covered the Star cape); Remove destroys ArmourPiece accessories and re-applies the description.
- Cleanup: Korblox BundleRefs moved to ServerStorage.StompEvolution.Raw.BundleRefs; workspace test rigs and _LineupTemp removed.

#### Lessons
- A player's own back accessory hides caped sets: always strip same-attachment accessories.
- dome_top must take the highest surface point within 3 units (it returned the underside once).
- Run the QA checklist before showing any set.

## 2026-11-12 Stomp Evolution - Iron set v1

### Stomp Evolution - Iron set v1

Date: 2026-11-12 (owner said "go" at 14:48). Place saved as version 26 (not published).

#### Design source
- Approved line-up v5, stage 4 (IRONBOOT): dark steel plates, cyan glow, blue chest gem, riveted plates, cyan-trimmed boots, a blade on one shoulder, a short cape.
- Owner rules applied on top: symmetric shoulders (a blade on BOTH sides, smaller), bundle body-part swap, bundle proportions, ROBLOX Boy hands, and the Stone v11 lessons (angled rims, no suit at joints, swept spikes, painted texture).
- The cape is not a body part: later, as an accessory.

#### Build (iron_v1.py, from stone_v11.py)
- No moss.
- Wandering rock cracks become straight engraved glow channels (thigh: two vertical lines; shin: a line and a chevron).
- Pauldron lames faceted (8 sides) instead of round.
- The shoulder crystals become one swept blade fin per shoulder, rooted in the top plate with dome_top() and raking back and up.
- Iron vs Stone v11b size changes, applied as attachment shifts: UpperTorso (0, .0271, -.028), LowerTorso (0, 0, .0151), UpperArms (+-.1006, .0737, -.0016).

#### Paint (iron_v1_paint.py, from stone_v10_paint.py)
- paint_metal():
  - steel blue plate (84,96,116), dark trim (46,52,66)
  - sky/ground reflection and a horizon highlight band
  - brushed streaks, sparse light scratches, grime in the gaps
  - dark outline on the edge with a crisp light bevel just inside
  - engraved border line on big plates
- Glow, grooves, suit cracks and spill switched to cyan. Gem is sapphire/cyan. Leather darker.

#### Assets (group 33151111)
| Asset | ID |
|---|---|
| IronSet_v1 model | 115266239952023 |
| Torso | 138661678798460 |
| LeftArm | 72227016594809 |
| RightArm | 116121710670876 |
| LeftLeg | 136447146842752 |
| RightLeg | 76217958325919 |
Studio: ServerStorage.StompEvolution.Armour.Iron. ArmourKit.Apply(character, "Iron") tested in Play on the owner's avatar: 15 pieces textured.

#### Notes / next
- In Studio light the steel reads lighter than in the Blender render. Fine for readability; can go darker if the owner wants gunmetal.
- Same size as Stone: the "each set bulkier" growth comes from the game's body scale.
- Test rigs in Workspace: IronTest, StoneTest, KorTest. Delete before publishing.
- Next sets: Magma, Storm, Crystal.

## 2026-11-12 Stomp Evolution - Iron set v2-v3 (matte iron + detail pass)

### Stomp Evolution - Iron set v2-v3 (matte iron + detail pass)

Owner 15:04: "ok good but u still did the same mistakes from when u made the first stage". 15:08: "the details too.... the korblox even have way more detail".

#### Repeated mistakes in Iron v1 (all were already in my Stone lessons)
- Plastic: a bright bevel on every edge, light smooth steel, a shiny sky reflection.
- Weird boots: the sky reflection made every upward face pale, so the boots looked like puffy shiny slippers.
- Too little detail: smooth plates and one gem. Korblox has a sculpted chest mask with crystal eyes, a crystal teeth row, crystal clusters, gems and spikes on forearms, knees and boots, a 2-tier skirt and pale trims everywhere.

#### v2 paint (iron_v2_paint.py)
- Matte forged iron: hammered mottling, a little rust, grime, fine wear lines, subtle scratches.
- Dark plate outlines with only a faint lip. No environment reflection.
- Dark values: plate (66,74,90), trim (40,45,56).
- Glyph band on big flat plates.

#### v3 geometry (iron_v3.py): detail pass, then everything scaled up about 1.8x so it reads
- spike() (faceted pyramid, any material) and trim() (thin polished band) helpers.
- **Chest:** a row of 6 glowing crystal fangs under the chest plate, a collar rivet row, polished collar and lower trims.
- **Shoulders:** blade fin plus a cyan gem in a polished socket on the front of each pauldron.
- **Forearms:** a big cyan gem in a polished socket, 2 swept fins down the back, 2 trims, rivets.
- **Upper arm:** trim plus a rivet row.
- **Waist:** belt edge trims, a 2nd tier of side tassets, rivets.
- **Knees:** a cyan gem plus a spike.
- **Shins:** 2 swept side fins, trims under the knee and at the ankle.
- **Boots:** heel spur, polished toe cap, rivets.
- Paint (iron_v3_paint.py): "metal" = polished steel trims (92,112,140 to 214,230,246), tube-shaded = the contrast colour.
- About 104k triangles (reduce before launch).

#### Assets (group 33151111), live as Armour.Iron
| Asset | ID |
|---|---|
| IronSet_v3 model | 91555232466764 |
| Torso | 127886890302429 |
| LeftArm | 93277664198090 |
| RightArm | 104099016499802 |
| LeftLeg | 70414883522183 |
| RightLeg | 70414499889879 |
Attachment shifts vs Iron v1: LowerTorso (0, -.0796, 0) json; UpperLegs z -.064; LowerLegs x +-.1188; Feet (+-.052, 0, .0742); LowerArms (+-.0612, 0, .1362), applied as (dC.x, -dC.y, dC.z).
Place saved as version 27.

#### Next
- Stone needs the same detail pass (now plain next to Iron v3).
- New: [[Armour set QA checklist (run before showing ANY set)]]. Run it before every set.

## 2026-11-12 Stomp Evolution - MEGA BITE lessons applied (v2 pass)

### Stomp Evolution: every MEGA BITE (+ Galaxy) lesson, applied (12 Nov 2026, evening)

Owner (20:12): "learn from ALL of the mistakes from mega bite mistakes and use the knowledge to make this game better".
Read: `Roblox Playbook/Lessons - Galaxy to +1 SHRINK` (all sections), the MEGA BITE Home + 19 build notes (owner corrections, lessons).
Back to [[2026-11-12 Stomp Evolution - First playable slice v0 (systems)]].

#### Built now (Studio, saved; not published)
| MEGA BITE / Galaxy mistake | What Stomp Evolution does now |
|---|---|
| HUD built piece by piece, 7 styles; plain text; "placeholder UI" (owner many times) | `ReplicatedStorage.StompEvolution.UIKit`: ONE palette (`K.Colors`), 3 families: PLATE counters, `K.Btn3D` (lip + own-colour outline + gloss + shadowed text), drawn icons (coin, up arrow, star; no emoji). Every text sits on a plate (HEIGHT, NEXT bar, coins, quest card, toasts, hint, pad signs, lock badges, tags). |
| Phone overlaps; text under 14 px; HUD under Roblox buttons | ScreenInsets = CoreUISafeInsets; small-phone size class (height < 450 → x0.8, text floor 14 px); quest card moves top-left on phones (out of the thumbstick zone); narrower toast lane on phones; STOMP button left of Roblox's jump button; hint above it. `SE_UIAudit` (Studio) checks overlaps + smallest text: PC CLEAN, 14 px. Geometry check for SE 667x375 / Android 800x360 / 14 Pro 852x393: clean. |
| First quest was a walk, not the core action | NEXT UP quest card (white card, gold sticker, lime bar, reward pill): 15-step chain, first = "Stomp 5 things to GROW"; counted on the server where it happens (never by watching an attribute). Reward coins fly into the counter. |
| Big evolve had no build-up; evolve sound missing on some paths | 2.5-3.5 s evolve cutscene: dark + letterbox, orbit camera, flash timed to the armour swap (waits for FormId), light burst + rings + sparkles, name card "YOU EVOLVED! STONE!" + FORM n / 8 pips (new pip pops last). The cutscene itself plays the Evolve sound. Controls off during it. Others get a small toast + 3D sound only. |
| Rewards just appeared; UI "no motion" | +MASS popup, coins fly into the coin counter, stars into HEIGHT; counters bump; numbers roll up; toasts punch in; quest card bumps. |
| Size tags in pixels covered the screen; no "who is bigger" | Height tags drawn per viewer, sized in studs, nearest 12, MaxDistance; badge by SHAPE: up arrow on coral = taller, down on lime = shorter, "=" on white = within 5%; drawn crown. |
| Crown flickered between players | Crown: checked every 2 s, needs 6 s strictly taller, changes at most every 20 s. |
| Lock badges / arrows at hand-typed spots | Lock badges ("LOCKED BE 6 m") on the prop's top, studs-sized, nearest 8 only; quest guide arrow adorned to the target (nearest prop of the quest's kind, or the nearest pad). |
| Studio tests wrote the real save (Galaxy) / Studio session lock wait (MEGA BITE) | Studio never saves unless `workspace.SE_StudioSave = true`; the `SE_Debug` hook marks the session no-save; UpdateAsync save. |
| Swapping a body mid-step | Root anchored during armour swap + rescale, then GettingUp (the character used to fall over). |
| Highlight cap (outlines missing) | Golden props capped at 12 Highlights. |
| Neon bloomed to white blobs | Pads: smooth saturated plate + thin neon rim (Transparency 0.3). |
| Dark lighting (Galaxy x2) | Ambient 120 / Outdoor 140, warm top light, mild colour correction, bloom 0.6, no depth of field. |
| Placeholder / Fish Audio sounds | 13 own code-made sounds (below), C-major pentatonic UI family (same key as MEGA BITE), mid-range body so stomps read on phone speakers. Uploaded to group 33151111, waited until Approved before Studio used them (failed fetch sticks), universe 10775970272 granted Use. |
| Streaming: client saw empty props | Center/Size attributes + Atomic streaming (v0). Void / out-of-town rescue on the server. |
| Kids waited for the first action | A welcome patch of 7 props (3 kinds) right in front of the spawn; spawn faces down the street; reach 8 studs. |

#### Sounds v1 (`TITAN ARC/Audio/sfx_v1`, script `stomp_sfx_make.py` + `kit.py` from MEGA BITE)
| Sound | ID | Use |
|---|---|---|
| Stomp | 107950930870682 | every stomp (pitch drops as you grow) |
| GroundPound | 73652539577102 | every 15th stomp |
| CrashSmall | 111692367024345 | flowers, bins, mailboxes, bikes |
| CrashBig | 71596024671826 | cars and bigger |
| Coin | 127787196295450 | coin lands in the counter |
| Star | 79210169635704 | mass star lands, new form pip |
| Golden | 119076190483232 | golden prop |
| Upgrade | 76367347298858 | pad bought |
| Deny | 130617372213874 | not enough coins |
| Quest | 88850026682370 | quest done |
| Evolve | 104133985467401 | cutscene (hit at 1.05 s) |
| Crown | 127535480012206 | you take the crown |
| Toast | 106951237438237 | toast pop |

#### Live-config bot run (Studio, best-choice bot, 2 min)
Brawler at once (the first golden landed as it started), Stone 9 s, Iron 29 s, Magma 70 s, 6.95 m at ~2 min; quests 2-4 chained inside 5 s.
That is about 2x faster than the impatient-kid sim plan (version H) for the middle forms. A bot has no walking or thinking time (kids ~1.3-1.5x slower), so re-tune after the owner's phone test, with the real kid sim.
Fixed from the run: the "IS MAXED" toast repeated on every pad touch (now once); the stomp hint stayed for players who never clicked (now leaves once you have broken something).

#### Still open (from the same lessons)
1. **Music:** the rule is an upbeat licensed playlist (APM / Monstercat, 115-140 BPM). Picking by name in the store search is a guess; needs listening. `C.Music = {}` is wired (crossfade, 30 s load wait).
2. **HUD mockup approval:** Galaxy rule "design the whole HUD once, owner approves". This HUD is the proposal: owner to judge.
3. **Props are part-built blockouts:** the HIGH QUALITY model rule (reference study → sheet → Blender → owner approves) still has to run for the 9 prop kinds.
4. **Icon art:** coin / height / crown are drawn in code; the ChatGPT pipeline can replace them with real icon art.
5. **Real phone test** on the owner's phone (thumbstick reach, STOMP button, text).
6. **Impatient-kid sim on the live config** + a 2-player test with streaming.

## 2026-11-12 Stomp Evolution - Parchment build window + stud UI kit (BuiltByBit research)

### Stomp Evolution: parchment MY BUILD + shrine panels, and the stud UI kit (12 Nov 2026, 22:08-22:50)

Owner (22:08): "do it and after that do the builtbybit best ui".

#### 1. Parchment windows (MY BUILD, Reforge Shrine, Awaken)
- Second sheet in the same ChatGPT chat ("same exact style"): empty wide panel with footprint corners, ribbon banner, tag, gold tag. Our own ornament.
- IDs (group 33151111, Approved): Panel 94393290747721 (copy "_b"), Banner 79742019041982 ("_b"), Tag 78831100399111, TagGold 108712005277748 ("_b"). The first uploads (139422449257540, 120628829612476, 121061412966695) were fetched by Studio while still Reviewing and stayed blank for the session, so byte-different copies were uploaded and used (MEGA BITE lesson, again).
- `window()` in TalentUI now = 9-slice parchment panel + ribbon title (Merriweather) + the stud close X. MY BUILD: family medallion + "QUAKE 4/5", every card a parchment tag (gold tag for Advanced, faded when not owned, "Needs 3 QUAKE (2/3)"). Shrine text in sepia ink.

#### 2. BuiltByBit "best UI" research
- The Roblox Graphics & UI category's best-rated and best-selling paid packs are all STUD-STYLE: "Complete Stud-style UI pack with Shop, Rewards, Rebirth, Upgrades, Settings" (5.00, 4 ratings, 24 buys), "Clean and colorful Stud-style GUI pack, 20+ editable frames" (5.00, 31 buys), "Stud UI Pack" (99 buys, most sold). Most-downloaded free item: a simulator/RNG/tycoon icon pack (10,964 downloads, 5.00).
- Trends: stud-style and cartoony looks, animation as a selling point, modular editable frames, rarity colours, shop/rewards/rebirth/upgrade screens.
- The listing pages sit behind a Cloudflare "verify you are human" check in the browser (not passed by Claude), so thumbnails were not studied; text listing only (WebFetch).
- Decision: our OWN stud kit (not a copy of any pack): thick navy outline, darker lip, top gloss, small raised Roblox studs embossed on the plates.

#### 3. Stud UI kit (ChatGPT chat "Create UI Kit Image", one try)
| Piece | ID |
|---|---|
| Counter (indigo) | 92692127376173 |
| Counter gold | 104366273859634 |
| Button orange / lime / sky / violet | 120269934784679 / 83048447014788 / 121264334192822 / 87235413312494 |
| Close X | 99703777669345 |
| Tile | 131272008320303 |
| Bar track / fill | 132837132531877 / 83181347337765 |
| Panel | 116994926973632 |
- Keying lesson: the violet button is close to magenta, so the plain colour-distance key made it see-through. Fixed with a BORDER FLOOD-FILL key (only magenta connected to the image edge is background) - always use the flood key for purple/pink art.
- Wired in `UIKit`: `K.Img`, `K.StudImage` (9-slice, SliceScale follows the height so the round ends stay round). `K.Plate` uses the stud counter for navy/dark plates and the gold counter for gold; orange/lime/sky/violet plates map to the stud buttons. `K.Btn3D` uses the stud buttons (press = drop + darken) and the round X for every close button. So the HUD, pad signs, lock badges, toasts, quest sticker, TALENTS and STOMP buttons all changed at once. UIAudit (PC): CLEAN, smallest text 17 px. Place saved.

#### Next
- Phone check of the stud HUD; the quest card (cream) could get a stud frame too.
- Real icons (height, coin) from the icon pipeline to match the stud kit.

## 2026-11-12 Stomp Evolution - Props v1 (high-quality pass)

### Stomp Evolution - Props v1 (high-quality pass) — 12 Nov 2026, 23:40-00:30

Owner: "yes do it" (the props pass). Source of truth: design doc §5 + the approved concept sheet `Art/Concepts/stomp_city_props.png` (chunky premium-toy cartoon, bevelled blocks, bright flat colours).

#### How
- Blender 5.3 headless in the workspace, one generator `props.py` + `lib.py` (box / cyl / blob / torus / gable / hip / window helpers, bevel modifier, faceted flat shading).
- Colour = ONE shared 16x16 palette texture (UVs collapsed to swatch centres), 1024 px (64 px cells, mip-safe). No baking needed.
- 9 kinds x 3 variants = 27 meshes in ONE FBX -> one Model asset.
- Triangles: flower ~1.6k, mailbox ~0.5k, bin 0.4-1k, bike ~1.3k, car ~2.6k, bus ~3.9k, house ~4.5k, shop row ~7k, tower ~10k.

| Variant | 1 | 2 | 3 |
|---|---|---|---|
| Flower bed | wooden planter, mixed | round stone pot, yellow/orange | brick planter, violet/pink |
| Mailbox | blue, metal post | red, wood post | green, black post |
| Bin | green round | blue round | grey wheelie |
| Bike | red + basket | sky | yellow + streamers |
| Car | red + stripes | sky + roof rack | yellow taxi |
| Bus | orange (cream roof box) | blue | green |
| House | cream, red gable, round attic window | yellow, blue hip roof, chimney, balcony | pink, teal flat roof, water tower |
| Shop row | 3 shops, striped awnings, sign boards (no text), coloured roof decks | other colours | other colours |
| Tower | concrete + water tank | sky + balconies + antenna | cream + red roof hut |

#### Assets (group 33151111, Approved)
- Model SE_props_v1: 97277524258390 (in Studio: ServerStorage.PropLibrary_v1.SE_props_v1)
- Palette image: 82719681295515

#### Wiring
- Every prop model in ToyTown.Props: old parts deleted, one MeshPart "Body" (Box collision, SmoothPlastic, palette texture), ground found by raycast, yaw only (old bins had a rolled pivot = lay on their side).
- Variants cycle 1-2-3 along the street per kind, so neighbours are never copies. Center/Size/Variant attributes updated.
- FBX import: Blender -Y front ends up as Roblox -Z = the original front. NO extra 180 flip (first try had shops facing away).
- FBX units: imported 26.07x too big (cm). Divide by 26.0667.
- Tested in Play: stomping hides/breaks the new Body, mass goes up. Saved v55.

#### Next
- Crumble states (cracked -> rubble) per material; rubble that stays.
- Shop rows: more detail above the shopfront (pilasters, upper windows on short shops).
- Old layout overlaps near spawn (a mailbox and a bin overlap flower beds).

## 2026-11-12 Stomp Evolution - Stone set v10 (Korblox-style texture, per-limb maps)

### Stomp Evolution - Stone set v10 (Korblox-style texture, per-limb maps)

Date: 2026-11-12. Place saved as version 23 (not published).
Owner (13:36): "korblox details and textures and materials are just so good, our one look plasticky"

#### Research: how Korblox General is textured (vault: Art/Stone/research/korblox_textures.jpg)
- The textures are SMALL: torso 388x272, arms/legs 264x284. Quality comes from how they are painted, not resolution.
- One map per limb (torso, left arm, right arm, left leg, right leg), and nearly all of each map is surfaces you can see.
- Painted look:
  - grey stone with soft cloudy light and dark mottling
  - a dense web of thin dark cracks
  - DARK outlines around every plate
  - carved glyph rows only along plate borders
  - crystals painted with facets and colour streaks
  - light trims shaded like tubes
- Material is plain Plastic + TextureID, same as ours.

#### Why ours looked plastic (v8/v9 paint)
- Smooth fill: no grain, almost no cracks.
- A bright light rim on every edge (reads as toy plastic).
- Too few texels on visible plates: 3 shared 1024 maps, many texels spent on hidden faces. Studio also shows textures well below 1024, so fine detail turned to mush.

#### v10 changes (stone_v10_paint.py + export_roblox_v10.py)
- **Paint:**
  - soft cloudy mottling and light grain
  - three crack layers (big, medium, fine web)
  - dark plate outline with only a faint light lip
  - carved meander glyphs (17-unit cells), only on FLAT faces of big plates in a band along the border. On curved faces the glyphs turned into scribbles, so they are limited to flat ones.
  - crystals with streaks, a teal inner tint, dark joins and bright ridges
- **UV:** islands are scaled by visibility (rays cast outward; if they hit armour the face is hidden), then re-packed, so visible plates get the texels.
- **Maps:** 5 maps (Torso, LeftArm, RightArm, LeftLeg, RightLeg), 1024 each. Hands get none (ROBLOX Boy hands).

#### Asset IDs (group 33151111)
| Asset | ID |
|---|---|
| StoneSet_v10d model | 94102153622943 |
| Torso | 130939370815458 |
| LeftArm | 99633326313899 (re-upload; first copy 106231277186867 failed in Studio) |
| RightArm | 114069920832994 |
| LeftLeg | 115954500908928 |
| RightLeg | 104734870875290 |

#### Gotchas found
- **UVs change on every export** (smart project and packing are not repeatable). A texture-only swap onto an older mesh is misaligned. Always upload the FBX and its maps as one set.
- **A texture can fail its first fetch in Studio and stay failed** for that session. Wait about 60 s after Approved before using it; if it fails, upload a byte-different copy.
- Chrome tab with the Creator Hub freezes on long awaits: start the upload without awaiting, then poll.

#### Studio
- Armour.Stone = v10d. Raw holds v10c, v10a, v9, v8, v7 and the raw imports.
- Workspace: StoneTest (our set) and KorTest (Korblox) stand at x 10 to 13 for comparison. Delete them and BundleRefs before publishing.

## 2026-11-12 Stomp Evolution - Stone set v11 (less stiff)

### Stomp Evolution - Stone set v11 (less stiff)

Date: 2026-11-12. Place saved as version 24 (not published).
Owner (14:17): "our armor look stiff but korblox dont look stiff"

#### What "stiff" was (walk test: same R15 walk animation, frame 0.25 s, ours vs Korblox)
- Our limbs were thick straight drums with flat horizontal rims, so every line was horizontal or vertical and read as robotic.
- The dark under-suit showed at hip, elbow and knee like robot joints.
- Crystals stood straight up.
- Korblox: limbs taper, plates are angled and overlap the joints, and the spikes sweep back. It reads as moving even when standing still.

#### v11 changes (stone_v11.py, from v9 geometry + v10 paint)
- loft() takes a tilt per section (front/back and inside/outside), so rims can be angled.
- **Arms:** about 12% slimmer (under-suit, upper-arm plate, gauntlet, wrist cuff, elbow). The elbow guard rises at the back, the upper-arm plate sweeps down on the outside, and the wrist cuff is swept. Pauldron lames are about 13% smaller.
- **Legs:** the thigh guard now covers the hip (no suit gap), sweeps up at the outside and points down over the knee. The greave top peaks up at the front (knee guard).
- **Crystals** sweep back and outward.
- Attachments shifted with the rule (dC.x, -dC.y, dC.z) from the v10 to v11 json.

#### Asset IDs (group 33151111)
| Asset | ID |
|---|---|
| StoneSet_v11 model | 84442616355103 |
| Torso | 115073119561987 |
| LeftArm | 74666423381428 |
| RightArm | 124000426846614 |
| LeftLeg | 102241387048217 |
| RightLeg | 101424147678582 |

#### Next ideas if still stiff
- The pauldron is three stacked domes and still looks a bit like tyres. Try overlapping angled plates instead.
- The torso back slab reads like a backpack; make it thinner and angled.
- Triangle count about 91.5k, still needs reducing.

## 2026-11-12 Stomp Evolution - Stone set v7 (rounded, gloved hands)

> status: STONE v7 IN STUDIO (saved, version 13, not published).

### Stomp Evolution: Stone set v7 (rounded, gloved hands) — 12 Nov 2026, 12:30 to 13:20

Follows [[2026-11-12 Stomp Evolution - Stone set v6 (full cuirass, crystal crests)]].

#### Owner (12:29, 12:35)
- "korblox models are not blocky, thats the main reason"
- "the roblox catalog bundle hands are different from ours too"

#### Rule for every armour set (from these two)
- **Not blocky.** Limbs have ROUNDED cross-sections (superellipse), every plate and box edge is a wide 3-segment round bevel, everything is shaded smooth. Only crystals and glowing runes keep sharp edges.
- **Hands are gloved hands, not fists or boxes:** a relaxed open hand with the palm towards the leg, four fingers together and slightly curled in (shallow finger gaps), a thumb in front, a cuff at the wrist. Size like the bundles: about 0.75 W x 0.9 H x 0.8 D studs.

#### How (`Art\Stone\stone_v7.py`)
- `bevel()`: offset x1.8 (env `STONE_ROUND`), at least 3 segments, clamp overlap.
- `loft()`: 20-point superellipse sections (exponent from the old chamfer value: bigger chamfer = rounder) instead of 8-point chamfered rectangles.
- Smooth shading on all faces except crystal/glow/groove.
- Tried first: one Catmull-Clark subdivision over every piece (`STONE_SUBD=1`). It barely rounded the already-bevelled shapes and broke the carved runes. Off by default.
- Hand: stone cuff with rivets, dark glove palm with a small glowing rune on the back, a finger mitten that curls inwards with 3 dark finger gaps, a thumb in front.

#### In Roblox
- Model `115908084006170`; Torso `73617726776577` (TextureID); Arms `72958019055805` / glow `130019059521644`; Legs `91291155444792` / glow `118877981287433`. All waited for Approved before use (no more cached failures).
- v6 template kept in `ServerStorage.StompEvolution.Raw.Stone_v6`.
- Picture: `Art\Stone\v7\studio_stone_v7_vs_korblox.jpg`.

#### Known issues
- **Triangle count is high: ~87k for the whole set** (torso 13.7k, each upper arm 8.2k, each hand 7.2k). Korblox-style bundles are far lighter. Fine for testing; before launch cut it (2 bevel segments, fewer loft points on small parts, decimate) and test on a phone.
- Some forearm runes became short dashes on the rounded surface.
- Colour/contrast gap vs Korblox (see the v6 note) is still open.

## 2026-11-12 Stomp Evolution - Stone set v8 (ROBLOX Boy hands, painted material)

### Stomp Evolution - Stone set v8 (ROBLOX Boy hands, painted material)

Date: 2026-11-12. Place saved as version 14 (not published).

#### What changed from v7
- **Hands:** our modelled glove/mitten hands are gone. Each hand is now Roblox's own **ROBLOX Boy** hand mesh (bundle 109): LeftHand 8650495301, RightHand 8650495280, size 0.69 x 1.10 x 0.74. Cloned from a model built from the bundle's outfit, so they keep their own rig attachments and OriginalSize. Real 5 fingers, same as the classic catalog bundles.
- **Hand colour:** dark glove, RGB 46,44,52, done as a flat 64 px texture (TextureID 79371441323137) on a white part, because BodyColors arm colour would repaint a plain coloured hand.
- **Material:** v8 paint, smooth painted stone: low noise, no pits or grit, strong top light, gradient per plate, crisp light edge trim, very few cracks and little moss.
- **Every piece is TextureID on Plastic, Color white.** No SurfaceAppearance anywhere (the torso one never rendered in Play).
- ArmourKit now sets all BodyColors fields (torso, arms, legs) to white so the textures are not tinted.

#### Asset IDs (group 33151111, all Approved)
| Asset | ID |
|---|---|
| StoneSet_v8 model (FBX) | 81568327977913 |
| Stone_Torso_v8 | 115412150789109 |
| Stone_Arms_v8 | 111084519148715 |
| Stone_Legs_v8 | 92947049062733 |
| Stone_Glove_v8 (flat dark) | 79371441323137 |

#### Studio
- ServerStorage.StompEvolution.Armour.Stone = v8.
- Raw: Stone_v7 (old template), StoneSet_v8_raw (the imported model; note LoadAsset nests it one level deeper: Raw.StoneSet_v8_raw.StoneSet_v8).
- Rig attachments and OriginalSize copied from v7 (same geometry scale).

#### Tested
Play test next to Korblox General: 15 textured parts, hands correct, crests symmetric. Screenshot: stone_v8_play.jpg.

#### Still to do
- Upper legs read almost black in Play: lift the thigh value in the Legs map.
- Triangle count (about 87k body) must come down before launch.
- Delete Workspace.BundleRefs before publishing.
- Iron, Magma, Storm and Crystal sets with the same rules.

## 2026-11-12 Stomp Evolution - Stone set v9 (sabaton boots, clean gloves)

### Stomp Evolution - Stone set v9 (sabaton boots, clean gloves)

Date: 2026-11-12. Place saved as version 18 (not published). Follows the v8 note.

#### Owner feedback (13:12)
- "our hand texture is messed up now"
- "also our shoes look weird compared to korblox"

#### Correction to the v8 report
The v8 screenshot I sent showed **Korblox General** (dark stone, ice crystals), not our set. Our set is the khaki stone with lime glow and a green chest gem. Lesson: always identify our model by its part/texture IDs or by placing it alone before screenshotting; Studio screen_capture has no labels.

#### Fixes
- **Hands:** the ROBLOX Boy hand mesh with a TextureID showed beige blotches on the palm and fingertips (the bundle hand mesh blends a skin layer under a classic TextureID). Fix: TextureID "" and a **SurfaceAppearance** with ColorMap = the flat dark glove (79371441323137). Renders clean in Edit and in Play.
- **Torso white:** the v8 torso texture (115412150789109) failed its first fetch in this Studio session and stayed failed. A fresh upload fixed it. PreloadAsync can report Failure while the texture actually renders; judge by looking.
- **Boots (stone_v9.py):** the bucket shin cuff and the lime glowing sole slab are gone.
  - The shin greave is deeper at the top and tapers toward the ankle.
  - A tall ankle cup covers the greave's lower end, so the leg flows into the foot.
  - Three overlapping plates step down the instep to a rounded toe cap.
  - Thin dark sole with a light stone rim, plus a side rivet.

#### Asset IDs (group 33151111, all Approved)
| Asset | ID |
|---|---|
| StoneSet_v9 model | 72210073531095 |
| Stone_Torso_v9 | 93590416067029 |
| Stone_Arms_v9 | 93980354356530 |
| Stone_Legs_v9 | 130718632308866 |
| Glove (flat dark, used as SurfaceAppearance ColorMap) | 79371441323137 |
| Hands | ROBLOX Boy meshes 8650495301 / 8650495280 |

#### Rig attachments when a part's size changes
The parts sit in the rig rotated 180 deg about Y. If the json centre moves by dC (v9 minus v8, character space), each attachment's local position changes by (dC.x, -dC.y, dC.z), and OriginalSize = the new Size. Feet and lower legs were shifted this way.

#### Studio
- Armour.Stone = v9. Raw: Stone_v8, Stone_v7, StoneSet_v8_raw, StoneSet_v9_raw.
- Test rigs removed. Workspace.BundleRefs still there (delete before publishing).

#### Still to do
- Triangle count (about 91k) must come down before launch.
- Iron, Magma, Storm, Crystal sets with the same rules (bundle hands with a SurfaceAppearance glove, sabaton boots).

## 2026-11-12 Stomp Evolution - Talent cards v2 (Deepwoken-style look, our art)

### Stomp Evolution: talent cards v2 - Deepwoken-style look, our own art (12 Nov 2026, 21:48-22:40)

Owner (21:48): "make it 1:1 deepwoken style but make it our style too. go research https://builtbybit.com/resources/roblox/graphics-ui/".
Back to [[2026-11-12 Stomp Evolution - Talent cards, builds and resets (Deepwoken-style)]].

#### Research
**BuiltByBit Roblox graphics-UI listing (12 Nov):** the store is dominated by stud-style / cartoony simulator packs (shop, rewards, rebirth, upgrades, spin wheels), animated toast stacks and HUDs, modular editable frame kits (13-40+ elements) and colour-coded rarity tiers. No card/talent/RPG kits on the page. Takeaway: the kid market's UI language is chunky, colourful and animated; a dark serious RPG screen would stand out but must stay readable.
**Deepwoken power-up screen (watched: YouTube "How to pick Talents/Cards in DeepWoken", Hkplayzzs, frames at 0-10 s):**
- no window: the cards float in ONE row across the middle of the screen over the dimmed world;
- an italic serif flavour line above the row ("...comes from many sources...");
- cards arrive FACE DOWN (ornate patterned back) and flip to parchment faces;
- face: aged parchment, thin dark double-line border with corner studs, title in a banner at the top (serif), an ink icon on a round plaque in a square frame, a small category line, the effect text in serif, a grey requirement line under each card;
- a "stat INCREASED" banner with flourishes after a pick; freeze/burn are "Aces" used on cards (Wiki: freeze keeps a card until picked; burn removes it forever; burning the whole hand redeals).
Rule: copy the LAYOUT, FLOW and FEEL, never their art, ornaments, fonts' exact look, card names or text.

#### What was made
- **ChatGPT sheet** (one try, chat "Create Game Asset Sheet"): our own ornament = giant footprints + cracked ground + four-point stars (asked explicitly: NOT celtic knotwork, not from any game). Card back, empty sepia front, gold-foil front (Advanced), and 6 ink medallions (boot slam = QUAKE, coins = GREED, winged boot = STRIDE, sprouting arrow = GROWTH, snowflake = FREEZE, flame = BURN).
- Processed in the browser (no Downloads access): magenta key with soft global pass + un-mix, cut by coverage runs (3 cards + 6 icons cleanly separated), 1 px alpha erosion + magenta-fringe pull, previewed on navy, sent by postMessage to a Roblox tab and uploaded (group 33151111, all Approved):
  | Piece | ID |
  |---|---|
  | Card back | 124294156214734 |
  | Card front | 135412578741169 |
  | Card front gold | 94410676338113 |
  | Quake / Greed / Stride / Growth | 115228780513435 / 74903840536819 / 106125081753067 / 136813707198423 |
  | Freeze / Burn | 106593517356359 / 79976697001779 |
- **Hand screen rebuilt** (`TalentUI` openHand): world dims, our flavour lines ("Your weight is starting to matter..."), POWER line, cards deal face down and flip one by one (sound per rarity), hover lifts, pick = glow + rise + "— QUAKE GROWS —" banner + flies into the TALENTS button; FREEZE / BURN are ace medallions beside the row (tap ace, tap card); burn scorches the card bottom-up and it falls away; frozen cards show frost.
- **Our style kept:** the purple TALENTS button and kit buttons (MY BUILD / LATER), family colours on the category line, our sounds, kid-readable sizes (serif Merriweather, text >= 13-14 px).
- Config: `C.CardArt`, `C.CardFlavour`. Place saved v47.

#### Next
- Build window + shrine panels in the same parchment style.
- Burn embers as real particles on a 3D layer if wanted.

## 2026-11-13 Stomp Evolution - 1-second evolve, stomp animation v2, UI scale

### 2026-11-13 Stomp Evolution - 1-second evolve, new stomp animation, UI scale for every screen

Owner 09:34: "make the cutscene 1 second. stomping animation needs to be better. stomping animation can override the running animation if stomp during running". 09:40: "the ui's are not consistent and changes size based on monitor ... on mobile theres joystick and jump button too". Place v109.

#### Evolve cutscene = 1.0 s
- Timeline: bars/dim 0.15 s, camera swing 1.0 s, reveal (flash + burst + "YOU EVOLVED" card) at 0.3-0.4 s, close at 0.82 s + 0.18 s fade.
- Found the real reason it felt slow: controls() did WaitForChild("PlayerModule", 2) twice; PlayerModule is no longer in PlayerScripts, so every cutscene waited 4 s extra. Now it never waits (falls back to freezing WalkSpeed/JumpHeight). Burst/card/charge FX run on their own threads. Measured: 0.83 s + 0.18 s fade.

#### Stomp animation v2 (StompClient legAnim)
- Full body, keyframed, overrides the Animator (each joint Transform lerped to the stomp pose with weight 1), so stomping while running is a clean stomp.
- Keys (t of the stomp): 0.12-0.34 wind-up (stomp knee to 100 deg, slight lean back, both arms up 140 deg); 0.46 SLAM (root drops 0.85 x scale, lean forward 26 deg, other knee bent 78 deg, arms down/out); 0.62 hold; 1.0 recover. Length = cooldown x 1.15 (0.26-0.42 s). Alternates legs.
- Axes checked in Studio (AnimationConstraint joints): Waist -X = lean forward, Shoulder +X = arm forward/up, Hip +X = knee up, Knee -X = bend.
- Studio-only freeze: workspace attribute SE_FreezeStomp = t holds a pose for screenshots.

#### UI the same size on every screen (SE_UIScale)
- One UIScale per HUD gui (StompHUD, StompFX, TalentUI, SE_UpgradesHUD, SE_DistrictName, SE_GuideEdge). Desktop: screen height / 820 (0.8-1.7). Touch: short side / 560 (0.62-1.2). The old px() 0.8 factor is divided out. Checked: right/centre-anchored parts stay put.
- Touch screens: the upgrades card is a popup opened by an UPGRADES square next to TALENTS (the old bottom row hit the joystick); AWAKEN moves to x 198 on touch.
- Phone STOMP button: own unscaled gui (SE_TouchStomp), sized 1.15 x Roblox's JumpButton and placed right next to it, re-placed on screen size change.
- Not checked on a real phone yet (Studio MCP can't switch the device emulator).

## 2026-11-13 Stomp Evolution - All UI on the best-seller plates

### Stomp Evolution - all UI on the best-seller plates (13 Nov 2026, 02:49-03:30, autopilot)

Owner, showing the Buttons v4 picture (ChatGPT plates + icons that poke out + Title Case round font): **"i mean for all the ui's, like these ones look good"**.
- Reference: [[2026-11-13 Research - BuiltByBit best-selling Roblox UI packs (button look)]]
- Plates: [[2026-11-13 Stomp Evolution - Buttons v4 (ChatGPT plates, best-seller look)]]

#### How (changing the kit = changing every UI at once; backup `ServerStorage.UIKit_preAllPlates_13Nov`)
- **`K.PlateFor(color)` / `K.SetPlate(img, color)`:** the nearest of the 6 ChatGPT plates (lime, violet, gold, sky, coral, white).
- **`K.Card` is now a 9-sliced plate:** SliceCenter (30, 30, 627, 170), SliceScale = height / 208 clamped to 0.13-0.34. It returns (holder, body ImageLabel). `slab` and `radius` are ignored.
  - This changes the quest card, quest reward pill, COMING NEXT tiles, toasts, height tags, evolve card ("You Evolved!" sticker + BRAWLER!), lock badges and the upgrades card.
- **`K.Sticker`:** a small plate with Title Case FredokaOne and a black outline ("Next Up!", "Upgrades", "Height").
- **`K.Square`:** a plate; the icon is big and pokes out of the top; Title Case label (TALENTS → "Talents").
- **Fonts and outlines:**
  - `K.Big` uses FredokaOne with a black outline (was LuckiestGuy + navy);
  - `K.Body` is FredokaOne (was GothamBlack);
  - `K.Track` has a black outline.
- **Toasts:** the extra gradient on the body is removed (it would tint the plate).
- **SE_Upgrades price pills:** use `K.SetPlate` (lime / white / gold MAX).
- **TalentUI:**
  - windows are the white plate (no parchment), with the title as a K.Sticker in the window colour; window text uses FredokaOne in dark navy;
  - MY BUILD tags are plates: owned = the family colour plate with white outlined text; not owned = a faded white plate; locked Advanced = a faded gold plate;
  - the kid hand cards are plates in the family colour, with a white plate strip for the line and the rarity as a K.Sticker.
- **QUAKE's colour is now coral red** (245, 70, 80), so its plate is red and doesn't clash with GREED's gold.

#### New family icons (ChatGPT, one try)
Prompt: 4 icons in a row on magenta. A red/orange boot stomping with impact lines and cracked ground; a gold coin stack with a sparkle; a sky-blue winged sneaker with speed lines; a green sprout with an up-arrow. Glossy 3D cartoon, thick near-black outline, no badge behind. Chat: https://chatgpt.com/c/6af620f4-54e8-83ec-bf5d-da0d23f30776

Keyed and cut in the browser, then uploaded through a Roblox tab (postMessage).

| Family | Icon ID |
|---|---|
| Quake | 94810581165522 |
| Greed | 98363583092365 |
| Stride | 78215721281151 |
| Growth | 99074864807034 |

They replace the sepia medallions in `C.CardArt`.

#### Bugs found and fixed
- **Height counter lost its " m":** the self-sizing label kept TextWrapped on, so " m" wrapped onto a hidden line. TextWrapped is now false for every AutomaticSize X label in StompClient.
- **Fresh images showed blank plates/icons for a few seconds:** new `StarterPlayerScripts.SE_Preload` preloads every plate, K.Img icon, card art and the sparkle at startup.

Checked in Play: the HUD, the MY BUILD window, the evolve card and the hand. Saved.

#### UI motion + sound set v3 (03:01, owner: "add tons of animations to the ui and motion effects, also super satisfying sounds effects")
Calm rule from the same night: motion ANSWERS something; nothing loops forever on screen; idle motion is rare and small. All of it is off under Reduced Motion.

**Sound set v3** (code-made, `Audio/sfx_v3/` + `make3_py.txt`; group 33151111, universe Use granted):
| Sound | ID | Use |
|---|---|---|
| UI_Pop | 127705911134682 | bubbly pop for presses and panels |
| UI_Tick | 115063563106247 | soft tick for hover and wiggles |
| Coin_Tick | 107695457364195 | rising coin ladder while the counter counts up |
| Cash | 103045931849837 | the cha-ching when you buy an upgrade |
| QuestDone | 101845737545868 | the fanfare |
| BarStep | 112926602705344 | each 10% of the way to the next form, and quest progress |
| Unlock | 94750113825601 | the shing when a COMING NEXT tile goes |
| ToastIn | 70645274609439 | toast swoosh |
| LevelUp | 99311842030964 | upgrade level up |
| Whoosh2 | 126137201866415 | windows and the HUD entry |

New audio says "Asset has not been reviewed" for a few minutes after upload. It worked on the next play.

**New `StarterPlayerScripts.SE_UIMotion`:**
- **Entry:** coins, quest, Talents, upgrades, height and next bar slide in from their edges one after another (Back ease, soft whooshes).
- **Coins:** the counter punches (elastic) and the coin icon spins 360°; Coin_Tick climbs in pitch for quick gains (ladder resets after 1.2 s).
- **Height:** punch + the arrow hops (max 4/s). BarStep plays each 10% toward the next form and the next bar punches.
- **Quest:** BarStep on progress; quest done = fanfare + a confetti burst from the card + an elastic pop.
- **Windows:** a soft blur (10) behind any open window + a whoosh in and out.
- **Talents:** with picks waiting, it wiggles once every ~4 s + a tick (no breathing).

**StompClient:**
- toasts drop in from above with a tilt and a Back bounce + ToastIn, and leave upward (the plates fade too);
- buying plays Cash, quest done plays QuestDone;
- a COMING NEXT tile vanishing plays Unlock + a confetti burst.

**SE_Upgrades:**
- hover = the icon tile tilts + a rising tick;
- can't afford = the row shakes no;
- buy = 4 coins fly in an arc from the coin counter into the price pill (each lands with a tick), then the row pops, the tile spins back from -30°, a confetti burst from the pill, the level text pops 1.5x and LevelUp plays.

**Fix:** SE_Preload used Decals for image IDs, which spammed "No asset content representation" warnings. It uses ImageLabels now.

Checked in Play: spam stomps + buying Stomp Power; console clean. Saved.

## 2026-11-13 Stomp Evolution - Buttons v1 (glossy candy plates)

### Stomp Evolution - Buttons v1: glossy candy plates (13 Nov 2026, 01:00, autopilot)

Owner, about the flat K.Btn3D pills (MY BUILD / LATER / PICK / REFORGE / AWAKEN): **"those ui's are very ugly"**.

#### Why they looked bad
The Modern UI research note calls it "stone-age": flat plates, plain strokes and simple pills. Ours had:
- a flat 2-stop gradient;
- a thin lip;
- a navy outline on every colour;
- an ice-tinted title that looked washed out;
- a stuck-on shine strip.

#### Fix
- **Plates drawn in code** (Pillow, 3x supersampled, 600x220), in `Art/UI/buttons_v1/`, preview `preview.png`. Each plate has:
  - a thick navy outline and a thick darker 3D lip;
  - a 3-stop face gradient;
  - an inner bottom shade and a top rim highlight;
  - a glossy band across the top third;
  - faint diagonal stripes;
  - 2 four-point sparkles (not a ray ring).
- I didn't use ChatGPT: another session was using the ChatGPT tab at the same time, and plain plates are cleaner and more consistent drawn in code.
- Text: solid white, outlined in a dark shade of the button's own colour (green ink on lime, brown on gold), not navy everywhere, plus a 3 px drop copy. The white plate gets slate text with a white outline.

#### Asset IDs
| Plate | ID |
|---|---|
| lime | 106751242849864 |
| violet | 82311942647898 |
| gold | 82997998257270 |
| sky | 134609106602451 |
| coral | 94985997709007 |
| white (for grey) | 96429861662492 |

#### Code
- `UIKit.K.BtnPlates` holds the plates. `K.Btn3D` picks the plate nearest the colour it's asked for.
- The image is 9-sliced: SliceCenter (95,60,505,150), SliceScale = height / 220.
- On press, the plate moves down 5% and dims.
- The return values are unchanged, so every click handler still works.
- The close X keeps its own image.

Checked in Play with all 5 buttons on a white card; no errors. Saved as v71.

## 2026-11-13 Stomp Evolution - Calm pass, kid cards, client breaking, city grid

### Stomp Evolution - calm pass, kid cards, client-side breaking, city grid (13 Nov 2026, 01:36-02:30, autopilot)

Owner messages (01:36-01:39):
- "my legs sink in the ground when im star"
- "cards should be simple cuz its kid audience ... use the kid audience ui"
- "screen shaking is making me dizzy"
- "i feel like the game is overstimulating"
- "make breaking client sided"
- "on evolving ther is like a 2 second delay before the cutscene"
- "when the player first joins / after awakening, the bundle doesnt fully get in the player"
- "make it a city instead of a straight line"

Saved as v80 (not published).

#### 1. Star legs sinking
- **Measured** at Star (scale 9.18): the feet were 7.5 studs under the ground; Starter at scale 1: 0.6.
- **Cause:** the R15 idle animation (also the player's pack idle) moves the root down about 0.8 per scale unit. The Humanoid's HipHeight (which matches the rig at rest) doesn't know that.
- **Fix:** new `StarterPlayerScripts.SE_FeetFix`. The client owns its body, so after every swap or growth (FormId / HipHeight change) it:
  - waits until the player stands still on the ground;
  - raycasts the ground and averages the gap to the lowest leg/foot corner over 8 samples;
  - lifts HipHeight by that gap.
- Star after the fix: -0.23 (just on the ground).
- **Lesson:** characters now use AnimationConstraint joints, not Motor6D. Measure feet against the ground in Play, don't compute them.

#### 2. Armour not fully applied (join / after Awaken)
- **Cause:** `standardBody` only called ApplyDescription when the description "changed". After Star → Starter (boots only) it didn't change, so the Star torso and arms stayed on.
- **Fix:** ArmourKit now calls `ApplyDescriptionReset` every time. It also sets the animation slots to the defaults, so a pack idle can't lower the hips.
- Checked: going from Star back to Starter left no Star pieces.

#### 3. Evolve cutscene delay
- **Cause:** the server fired `Evolved` only inside `applyBody`. When a growth job was already in flight (most stomps), the announce was swallowed and the cutscene waited for the body.
- **Fix:** `Evolved` now fires from the stomp handler the moment the form index goes up. The camera orbit starts at once, and the flash still waits for the new body.

#### 4. Screen shake
`shake()` in StompClient is now a no-op: no camera shake anywhere.

#### 5. Calm pass (overstimulation)
- StompFX `k()` uses 55% of the particles everywhere.
- Normal stomp: no white impact flash, 2 cubes (was 4).
- Ground Pound: no speed lines, no ripple ring, 7 cubes (was 14), a smaller flash.
- Prop crumble: no impact flash.
- Evolve burst: 12 cubes (was 22), a smaller flash.
- Aura particle rate 0.9 (was 1.7).
- Coins flying from a stomp: 1-4 (was 2-7); no flying stars.
- Buttons: no twinkles and no breathing; one slow sheen every 5-7 s on lime/gold only; the click burst has 8 pieces (was 16).
- The TALENTS square doesn't breathe any more.
- Music volume 0.2 (was 0.3).

#### 6. Kid cards (TalentUI hand)
Replaces the Deepwoken-style parchment hand (backup `ServerStorage.TalentUI_preKidCards_13Nov`).
- A big "Pick a Power!" title (FredokaOne, white → gold).
- 3 bright cards in the family colour: a chunky slab, black outline, the family picture on a soft white circle, the name in big white letters, and ONE short line in kid words on a white strip ("Walk faster", "5 stomps in a row = x2!").
- A RARE / SUPER RARE sticker on rarer cards.
- No flips and no freeze/burn aces; MY BUILD and LATER underneath.
- Pick: the others shrink away, the picked card grows, "You got X!", then it flies to TALENTS.
- TODO: the family pictures are still the sepia medallion art. Make 4 bright kid icons with ChatGPT.

#### 7. Client-side breaking
- **Server** (backup `StompServer_preClientBreak_13Nov`):
  - `brokenBy[plr][prop]` = when the prop is back for that player; `aliveFor(plr, m)` replaces the global "Alive".
  - Golden stays shared: whoever smashes it first takes it.
  - The stomper gets `props` + `back` times; everyone else only gets the stomp (dust/sound).
- **Client** (backup `StompClient_preClientBreak_13Nov`): `localBreak()`:
  - hides the parts locally and sets a local `Alive` = false;
  - drops a rubble pile (templates moved to ReplicatedStorage.StompEvolution.Rubble);
  - after `back` seconds the prop rises out of the ground, with the rebuild sparkle and sound.
- Checked: smashed a flower → hidden for me with rubble; the server shows 0 hidden props.

#### 8. City instead of a straight road
- **Street grid** (`ToyTown.City`, same Road/Sidewalk/Curb/Dash style):
  - cross streets at x = 230, 420, 700, 930 (z -334..334);
  - avenues at z = ±300 (x -50..1270), plus the main road;
  - sidewalks and curbs are cut at every intersection.
- **Street dressing** (`Dressing.Streets`): lamps every 40, benches, hydrants, traffic lights at the intersections, and 10 clouds put back.
- **New props** follow the same districts as before:
  - x < 300: small things;
  - 300-680: houses + cars/buses;
  - 680-1000: shop rows;
  - x > 1000: towers.
  - Buildings face their street. Parked cars, buses and bikes are in the lanes, curb items on the sidewalks.
  - Nothing sits on the roads, the train line, the landmarks or the pads.
  - 399 new props (marked with the attribute `City`): about 690 in total.
- Play check: 60 fps in Studio, no errors.
- **Mistake:** the first dressing clean-up also removed the main road's lamps, hydrants, traffic lights, benches and 9 clouds. The new street dressing put lamps, benches, hydrants and traffic lights back on every street, including the main road. Undo did nothing.

#### Next
- 4 bright family icons for the kid cards (ChatGPT).
- The interiors of the big blocks are mostly grass: add parks/playgrounds or more houses.
- Phone test by the owner.

## 2026-11-13 Stomp Evolution - City v2 built (landmarks, district props, on-screen Awaken)

### 2026-11-13 Stomp Evolution - City v2 built (landmarks, district props, on-screen Awaken) - autopilot 03:30-05:00

Owner (03:22): "ok lets do it". 03:29: "remove the awaken alter shrine on map and it should be on screen, also reforge shrine should be removed cuz alter shrine already does reset talents". 03:30: "do all the steps, auto pilot mode, no questions ... quality > quantity".
Plan: [[2026-11-13 City layout v2 (7 districts, compact)]]. Research: Roblox Playbook "2026-11-13 Research - STOMP CITY 10-10 map blueprint (ChatGPT chat)".
Place saved up to v103 (not published).

#### 1. Awaken on the screen, shrines gone
- ToyTown.Shrines (ReforgeShrine + AwakenAltar) moved to ServerStorage.Map_preV2_13Nov.
- TalentUI: a gold AWAKEN square (K.Square, IconGift) right of TALENTS (px 110, 206). Hidden until STAR; pops in with Unlock sound + burst; opens the same AWAKEN window (pick a Legacy card, press twice).
- Server: "awaken" no longer needs the altar; the REFORGE action is removed (awaken resets the build already). Backups: ServerStorage.TalentUI_preScreenAwaken_13Nov, StompServer_preScreenAwaken_13Nov.
- Tested: Star -> button shows -> awaken -> back to 1.70 m, button hides, no errors.

#### 2. Landmarks (one per district), ChatGPT turnaround sheet -> Blender code -> Roblox
Skill: roblox-3d-model-from-sheet. Sheets + scripts + render checks: TITAN ARC/Art/Landmarks/. One ChatGPT chat (4-view sheets: hero, front, side, top on magenta).
| Landmark | District | Pieces (collapse) | Tris | need m | mass | coins | Placed (x, z) |
|---|---|---|---|---|---|---|---|
| Giant Playground | Starter Park | base, tower, slide, ladder, swings | 5.2K | 2.6 | 24 | 14 | -320, -40 |
| School | Suburbs | floor 1, floor 2, entrance, clock tower | 7.8K | 7 | 380 | 150 | 310, 470 (x1.25) |
| Mega Mall | Downtown | wings, centre, dome | 8.4K | 14 | 1100 | 420 | 792, -465 (x1.3) |
| Harbour Crane | Harbour | legs, boom, container | 4.5K | 24 | 2600 | 900 | 1075, -420 (boom over the sea) |
| Cargo Ship | Harbour | hull, bridge, cargo | 6.3K | 28 | 3200 | 1100 | 1255, -540 (in the sea) |
| Twin Towers | Skyline | plaza, 2x low, 2x top, sky bridge | 7.0K | 45 | 9000 | 2600 | 1235, 110 |
| Titan Stadium | Titan District | bowl, wall, floodlights | 10.9K | 65 | 18000 | 5000 | 1190, 455 |
| Crown Tower | Crown Core | base, 3 tiers, crown | 13.3K | 90 | 40000 | 10000 | 610, 515 on the plateau (x1.6) |
- Asset SE_landmarks_v2 = 107729546347794 (ServerStorage.LandmarkLibrary_v2). Lesson: the first FBX upload failed with "Unknown Error"; TRIANGULATE before export (ngons) and it went through.
- Import quirk: the Roblox FBX import mirrored X and scaled x6.927 (divide by 6.927 per piece; mirroring is harmless for these symmetric models). The props FBX imported at a different scale, so templates are resized to the Blender dimensions.
- Each landmark = Model in ToyTown.Props (PropKind, Landmark=true, Center, Size) with an invisible Body hitbox (75-85% footprint) and Piece_* MeshParts (palette texture, Home attribute).
- Config: C.Props + C.Crumble entries with landmark = true. Server: bare stomps and Overgrowth ignore landmarks (else a bare stomp would pay the playground's mass).
- Client (StompClient, backup _preLandmarks_13Nov): landmarkCollapse = a local copy of the pieces sinks, squashes and tilts from the top down + dust ring + CrashBig + crumble sound; rebuild = pieces rise bottom-up one by one. Rubble pile for landmarks capped at 20% height.
- Tested: playground collapse + rebuild; Crown Tower at 96 m pays 10K coins.

#### 3. District props v3 (sheet se_props3_sheet: one 3x2 prop sheet)
| Prop | District | need | mass | coins | Tris |
|---|---|---|---|---|---|
| Containers (2 colourways) | Harbour | 12 | 300 | 110 | 1.4K |
| Oil Tank (red/blue band) | Harbour | 18 | 700 | 260 | 1.6K |
| Warehouse (yellow/blue door) | Harbour | 26 | 1500 | 520 | 1.9K |
| Glass Tower (sky/teal) | Skyline | 40 | 3200 | 950 | 1.3K |
| Neon Tower (pink/sky strips) | Titan | 55 | 6000 | 1700 | 0.7K |
| Gold Palace (blue/violet windows) | Crown Core | 75 | 12000 | 3200 | 5.6K |
- Asset SE_props_v3 = 80174312755472; templates ServerStorage.PropTemplates_v3. Placed: 17 container stacks, 3 tanks, 3 warehouses, 8 glass towers, 7 neon towers, 2 palaces. Old residential towers in the harbour and Titan strip moved out (ServerStorage.Map_preV2_13Nov.ClearedForLandmarks).
- Late game now has stomp targets between Star (21 m) and 90 m instead of ending at the 32 m tower.

#### 4. Filling the empty parts (ServerStorage.SE_MapKit helper; new things in ToyTown.FillV2 + Props with Fill="v2")
- Starter Park: paths (fountain -> playground ring, N/S paths), benches + lamps round the playground, 16 flower beds along the path, bins/mailboxes/bikes, ~70 trees (kept off the track and paths).
- South street (z -450, x -60..700) + 2 connector streets: houses both sides (jittered), parked cars, lamps, mailboxes, bins; trees before the beach.
- North street (z 390, x -60..370) + connector: houses, cars, lamps, a hedge line, trees up to the hills.
- Crown Core: cream paths, lamps, hedges, blossom trees, two gold-ball gate pillars at the ramp.
- Train loop shortened to the west bank (x -220..820, mirrored east curve, TrainPath Pts rebuilt), rail bridges removed. 118 new small props, ~260 dressing pieces.

#### 5. District identity
- StarterPlayerScripts.SE_Districts: soft light tint + haze colour per district (Park, Suburbs, Downtown, Harbour, Skyline, Titan, Crown Core) and a name sticker under the NEXT bar when you walk into a new district (calm: event only, Reduced Motion respected).

#### 6. Performance
- StreamingTargetRadius 1024 -> 640 (min 160). Landmarks ModelStreamingMode Persistent + LevelOfDetail StreamingMesh (always visible goals, no pop-in); 66 tall props get StreamingMesh LOD; hills RenderFidelity Performance.
- Estimated prop triangles 2.1M over the whole map (houses 780K, cars 330K, towers 300K) - streaming + automatic mesh LOD cut what a phone draws. Owner should still test on a real phone.

#### 7. Quality-nerd kid (Calc/nerd_city_v2.py, results in nerd_city_v2_results.txt)
| Version | tells/10 min | wows/10 min |
|---|---|---|
| L1 live at 02:00 | 10.3 (pop-in 6.3) | 22 |
| L2 + hill ring / sea edge | 8.4 | 22 |
| L3 + 8 landmarks | 11.9 (pop-in 10) | 30 |
| L4 + persistent landmarks / LOD | 2.0 | 30 |
| L6 + district light + names (built) | 0.0 | 32 |
Under the 3-tells goal. It's a model; the real check is screenshots + likes after a test.

#### Not done / for the owner
- Phone test (layout + fps). Console shows "No asset content representation" for 86535098135155 (Star cape/halo mesh) - existed before tonight, check that asset.
- Subway, rooftop secrets, the extra industrial branch: skipped on purpose (owner agreed to keep it tight).
- Per-district music (only light + name now).

## 2026-11-13 Stomp Evolution - Cons audit + fixes (quality-nerd pass)

### Stomp Evolution - Cons audit + fixes (quality-nerd pass, 13 Nov 2026 ~02:15-03:00, autopilot)

Owner (00:41): "lots of cons, try to find them." Method: quality-nerd kid (Brain method), done BY EYE on the live build from the player's views (spawn, street, giant overview, town edge, shrines, evolve card, talent hand) and counted against the K06 "never looks like AI slop" tells. (No Python run this time: honest note, the real check is the owner's eyes and phone.)

| # | Con (tell) | Fix | Status |
|---|---|---|---|
| 1 | Empty generic map: one street on an endless flat green plane, nothing beyond the houses | Dressing kit (Blender, palette texture, asset 88676441844516): 3 trees + pine + blossom, lamp post, bench, hedge, picket fence, hydrant, traffic light, 2 hills, 2 clouds. 866 placed: lamps every 34 studs, fences/hedges along the property line, benches/hydrants, 4 traffic-light pairs, ~260 garden trees, a forest band, a ring of hills that hides the plane edge and the invisible walls; 26 clouds that drift (client) | fixed |
| 2 | Invisible walls at the map edge | hidden behind the hills ring + forest | fixed (visual) |
| 3 | Traffic jam: 61 cars bumper to bumper in two rows, 12 buses in a conga line | cars re-spaced evenly x 100-1010 per lane (both directions, a little yaw), buses alternate lanes x 230-1000, kept clear of pads | fixed |
| 4 | Same prop again: 79 near-identical bins in sidewalk rows | 23 became mailboxes, 11 flower beds (same need 0, similar mass), 45 bins left | fixed |
| 5 | Placeholder set pieces: Reforge Shrine and Awaken Altar were plain parts (cubes, slate discs) | Blender models (asset 95101753759190): Reforge = round stone steps, violet inlay, 4 pillars with rooted crystal clusters, an anvil with a crystal growing out of it + a leaning hammer, violet light + motes; Awaken = tiered white/gold plaza, 8 fluted pillars with chunky gold star finials, a central star on a pedestal, gold light. Old functional bases kept (invisible) for the step-on check | fixed |
| 6 | Star sprites (the blue stud star icon was huge and cartoony; earlier the shark game's glints) | no star sprite anywhere: confetti cubes + soft motes only | fixed |
| 7 | Big blurry yellow orbs in the evolve burst | fewer and smaller | fixed |
| 8 | Evolve card on the old purple stud plate | white card on a slab in the new form's colour, "YOU EVOLVED!" sticker, the form name in the form's colour, navy FORM n/8 | fixed |
| 9 | Other players' height tags on the old stud plate | white card + blue text | fixed |
| 10 | "CLICK TO STOMP!" stayed on screen for big players and under the talent hand | hides after the first stomps (Mass > 3) and while any talent window is open; the COMING NEXT column too | fixed |
| 11 | Lock signs filled the screen near the camera | capped to ~1/5 of the view | fixed (earlier) |

#### Still open (next pass)
- MY BUILD / LATER buttons in the talent hand are the old stud buttons (the parchment cards themselves stay, owner asked for Deepwoken style).
- Houses still sit on a perfect grid with equal gaps; no side streets, no set pieces beyond the shrines (design doc: clock tower, fountain square, train station, ferris wheel).
- Nothing moves on its own except clouds (no driving cars, birds, people).
- Phone check of the whole new HUD.
Saved: version 69.

## 2026-11-13 Stomp Evolution - Depth pass (grinder sim, 20 forms, bosses, combo)

> game: Stomp Evolution
> build: v138

### Stomp Evolution: depth pass (grinder sim, 20 forms, bosses, combo, statue, footprint UI), v138

Asked: "how do we make it better" → "do all in order". Based on [[K02 First session and retention]], [[K03 Incremental design and pacing]] and [[2026-11-11 Reference study - +1 Venom Evolution (art, models, UI, VFX, loop)]].

#### 1. Grinder sim (hour 1 / day 7) on the LIVE v132 numbers: `Calc/grind_v1.py`, `grind_v2.py`
Live economy:
- Height = 1.7·(1+Mass/40)^0.24.
- Every click pays 1.2× the biggest prop you can smash, × (1 + 0.35·Power).
- Cards, combo, events and index multiply on top.
- AWAKEN at STAR resets for ×1.5.

**Two problems found:**

| clicks/s | STAR reached | height at 60 min |
|---|---|---|
| 3.4 (holding) | 2.5 min | 149 m |
| 1.5 (casual) | 5.4 min | 112 m |
| 0.7 (kid-sim pace) | 11.2 min | 72 m |

- **All 8 forms were done in 2.5-11 min.** By an hour you can smash everything (Crown Tower needs 90 m).
- **The AWAKEN loop collapsed.** It needed the same STAR height but compounds ×1.5 each time. Runs went 5.4 → 3.9 → 2.7 → … → 9 s. A holder did 1,270 Awakens in 30 min, so the economy was broken within the first hour.

#### 2. Fix: 20 forms + AWAKEN that needs more height each time
- **Forms:** STARTER, BRAWLER, then STONE / IRON / MAGMA / STORM / CRYSTAL / STAR, each in 3 tiers (base, WARDEN, TITAN).
  - Heights: 2.4 / 3.2 / 4.2 · 5.5 / 7 / 9 · 11.5 / 14 / 17 · 21 / 25 / 30 · 35 / 41 / 48 · 56 / 65 / 75 m.
  - All tiers of a set share the same armour kit.
  - A tier shows as a stronger aura (×1.7 / ×2.6 particles, bigger) plus a glow light.
  - Character attribute: `FormTier`.
- **AWAKEN:** needs STAR TITAN and 75 m × 1.25^n (`C.AwakenNeed(n)`), still ×1.5 Mass per Awaken.
- **Power-ups:** one per evolve (19), then one every +15% of height after the top form (max 30). The hand opens 2.6 s after the evolve card.
- **Areas spread over the run:** Suburbs 2.4, Downtown 4.5, Harbour 10, Titan 28, Crown 50.
- **Quests:** form indices moved to STONE 3, IRON 6, MAGMA 9, STORM 12, CRYSTAL 15, STAR 18.
- **Sumo:** brackets = ceil(form / 5).
- **Evolve card:** "YOU EVOLVED!" or "TIER UP!", the name, one story line per set (C.FormStory, Venom-style, our own words), 20 pips, "FORM n/20". The cutscene stays at 1 s (owner rule).

**Result (sim v2/v3, with the bosses and combo below):**

| player | runs (min) | longest gap with nothing new in 30 min |
|---|---|---|
| holder | 10 → 8 → 8.6 → 10.7 → 15 → 23 | 4.3 |
| casual (chases props) | 17 → 16 → 17 → 21 → 29 → 44 | 3.4 |
| slow kid | 35 → 33 → 36 → 44 | 4.6 |

Runs now grow instead of collapse. Cards, city events every 90 s and the Rogue Alert every 8 min fill the gaps.

#### 3. District bosses (`ServerScriptService.SE_Bosses`, C.Bosses)
| gate | boss | kit | HP (hits × players^0.85) |
|---|---|---|---|
| Harbour 10 m | SCRAP KING | Iron | 140 |
| Titan 28 m | STORM COLOSSUS | Storm | 280 |
| Crown 50 m | CRYSTAL TYRANT | Crystal | 450 |

- Each stands at its gate at about 2× the gate player's size.
- You stomp near its glowing feet; damage uses the same formula as the Rogue.
- It stomps every ~4 s with a knockback shockwave, but only when players are near. With nobody near it heals.
- **On death:** everyone who hit it is paid (bestProp × 60-220 × 0.3 Mass); players tall enough get the **KEY**.
  - The key is saved in `d.keys` and shown as the attribute `Key_<area>`.
  - The area opens only with height + key (`C.AreaOpen`). Lock signs say "NEED 10.0 m + BOSS"; the toast says "BEAT THE SCRAP KING TO ENTER …".
- The boss topples and gets back up after 25 s.
- **UI (SE_Modes):** a red HP panel when you are near, with the hint "STOMP ITS GLOWING FEET! KEY: …". Then "<BOSS> DEFEATED!" + "<AREA> IS OPEN!". The pay comes 4.6 s later so the evolve card doesn't cover the cards.
- Tested in Play: hits register, the kill gives the key, Harbour opens.

#### 4. Stomp combo (C.Chain, `SE_Combo` client)
- +2% Mass per smash in a row, max ×25 (+50%), lost after 2.5 s without a smash.
- Only stomps that HIT a prop count; holding the click on bare ground doesn't. Otherwise it would just be a free ×1.5.
- The counter sits low in the middle, clear of the phone joystick and jump button, and hides while a window or cutscene is open.

#### 5. End goal in view from spawn + UI ornament
- **STAR TITAN statue** in the plaza at (-100, 0): the real Star armour kit at scale 11 (80 studs), on a stone plinth with a gold trim, the plaque "STAR TITAN · FORM 20 · 75 m · CAN YOU GET THIS BIG?" and a soft glow.
- **Footprint ornament** (ChatGPT, one try, magenta key cut in the browser): a cracked stone slab with a gold boot print.
  - Ids: A 102110357361041, B 119344319326107.
  - `K.Footprint` in UIKit is stamped on the bottom-left (A) and top-left (B) of every window built by `UI.window` (shop, daily, top, codes, index, awaken, talents).
- Prompt: a cartoon giant boot footprint pressed into a round grey stone slab, zig-zag cracks, chips flying, gold glow inside, chunky glossy Roblox UI sticker, thick navy outline, on #FF00FF.

#### Backups (ServerStorage)
Config_preForms20_13Nov, StompServer_preForms20_13Nov, TalentUI_preForms20_13Nov, StompFX_preForms20_13Nov, StompClient_preForms20_13Nov, SE_AreasClient_preBoss_13Nov, SE_Modes_preBoss_13Nov, StompServer_preCombo_13Nov, UIKit_preFootprint_13Nov.

#### Studio test hook
In Studio only, `plr:SetAttribute("SE_DevMass", m)` sets that player's Mass. It never runs live.

#### Still for the owner
- Play a full first run (about 20 min at a normal pace) and judge whether the WARDEN/TITAN aura steps feel different enough.
- Test a boss with 2 players.
- Phone check of the combo counter position.
- The store video is next.

## 2026-11-13 Stomp Evolution - Feel pass v1 (music, sound set v2, UI motion, VFX kit)

### Stomp Evolution - Feel pass v1 (music, sound set v2, UI motion, VFX kit) — 13 Nov 2026, 00:07-01:30 (autopilot)

Owner (00:07): "pick music for me like what u think the game audience will play and also make the sfx and uis better and more interactive and LOTS AND LOTS OF VFX like the shark game".
Read first: K06 (sound, UI motion, VFX rules), Lessons (hype music rule, group-audio universe grant), MEGA BITE VFX + UI sound notes.

#### Music (picked by MEASURING the audio, not by name)
- Candidates from the Creator Store (APM / licensed partners). The browser fetched each track's audio and measured tempo (onset autocorrelation), key (Krumhansl major/minor), brightness, loudness, and whether the energy stays up (no long quiet parts).
- Rule used (K06 + Lessons 7 Nov "music needs hype"): 110-145 BPM, major, bright, steady energy, 2-4 min.
- Playlist (Config.Music, crossfaded, volume ~0.3-0.35):
  | Track | id | why |
  |---|---|---|
  | Scoreline (a), APM Juice "GAME ON" | 1839885070 | "upbeat uplifting guitars and beats", busiest beat (4.4 onsets/s), bright |
  | Big League (c), APM | 1837768143 | ~124 BPM, major, steady |
  | To The Brink, APM | 1842980833 | major, bright, steady |
  | Into a Groove, APM | 1841070181 | ~115 BPM groove, major, steady |
  | Press Start | 99739896065273 | game feel, steady |
- Rejected: Superball, Radioactive (long quiet sections), "GAME OVER" (name), most "Most Used" tracks (hip-hop/vocal, not our audience).
- Owner can swap any track by ear: Config.Music.

#### Sound set v2 (code-made, `Audio/sfx_v2/make2.py`, group 33151111, universe Use granted, all Approved)
UI_Tap 90835350365026 · UI_Hover 120027345310007 · UI_Open 117784907849517 · UI_Close 76258214991476 · Card_Deal 139758581164111 · Card_Flip 87102369204036 · Card_Pick 101466415977958 · Card_Freeze 103612827923019 · Card_Burn 107485687744721 · Crumble_Garden 78284932978280 · Crumble_Plastic 125279689402024 · Crumble_Metal 83699135578421 · Crumble_Brick 130692923201986 · Crumble_Concrete 111735287440167 · Rebuild 133509328696606 · Step 102581148294795 · Ting 113164375799351 · Tick 106262203636729 · EvolveRise 113101928118566 · Whoosh 139225906773558 · Combo 105909413179325
- Wired: crumble sound by the prop's material; coins land as Tings climbing a pentatonic ladder through a combo; giant footsteps (scale >= 2); rebuild pop; talent window open/close; card deal/flip/hover/pick/freeze/burn.
- Check done: energy below 150 Hz (phones can't play it). Step/Brick/Concrete got mid-band bodies.

#### UI motion (`StarterPlayerScripts.SE_UIFx`)
- Every button of ours: hover 1.05 + glass tick (mouse only), press 0.92 then Back-out release. Buttons with their own scale tweens and full-screen backdrops are skipped.
- TALENTS with picks waiting: a sheen sweeps across the stud button every ~2.5 s and it breathes (1.045). Off under Reduced Motion.
- The talent UI hides during an evolve cutscene; the auto-opened hand waits until the cutscene ends (it used to pop over "YOU EVOLVED").

#### VFX kit (`ReplicatedStorage.StompEvolution.StompFX`)
Sprites reused from MEGA BITE's code-keyed sheet (ring, thin ring, star4, orb, flare, speed lines, swirl, beam, sparkle trail, ripple, impact).
- Stomp: impact flash + ground ring (form colour) + star chips + dust. Ground Pound: 3 rings, flare, radial speed lines, star fountain, more dust.
- Prop break: flash + chips in the prop's real colours + dust; tall props a dust column; golden = gold flare, star fountain, gold ring.
- Rebuild: ring + rising sparkles. Golden props: rising gold stars + a soft flare while waiting.
- Evolve: charge (orbs pulled in, swirl) then burst (white flash, 3 rings, star burst, light beam, rising orbs) in the new form's colour. Other players' evolves get the burst too.
- Form auras (tier budget, others at half rate): Stone dust motes; Iron cyan sparks; Magma embers + smoke; Storm violet sparks + trail; Crystal cyan/pink glints; Star gold orbs + stars + flare.
- Giant footsteps (scale >= 2): ring + dust per stride, tiny shake above scale 5.
- Crown holder: gold halo flare + rising stars. Pad buy: ring + star column + flash.
- Budget: others' effects at half count, 40% under Reduced Motion.

#### Bugs found and fixed
- `FX` name clash: StompClient already had `local FX = Folder("ClientFx")` further down, so the module calls hit the folder. The module is `SFX` in the client.
- `NumberRange.new(-6s, -8s)` errors (min > max) and it broke the evolve cutscene. VFX calls in the cutscene are now pcall'd: an effect must never break a cutscene.

#### Tested in Play
Evolve to Magma and Star (burst, beam, stars), stomp a car (coloured chips, wreck), giant walk at Star (footstep rings/dust, gold aura), music playing (Big League), no errors except the old Star cape texture (86535098135155, open item).
Saved: version 61.

## 2026-11-13 Stomp Evolution - Giant fixes (streaming, jump, run, camera, evolve load)

### 2026-11-13 Stomp Evolution - Giant fixes (streaming, jump, run, camera, evolve load)

Owner 09:18: "the optimization is too harsh for big players ... map keeps reloading ... stuck in loading screen ... jump so high ... running animation bugs out when im big". 09:20: "the evolve cutscene takes a while to load and its delayed. and camera bugs when ur big too".
Place v106.

| Problem | Cause | Fix |
|---|---|---|
| Map reloads, loading screen, map missing when big | Last night's StreamingTargetRadius 640 + StreamingIntegrityMode PauseOutsideLoadedArea: a giant walks out of the loaded area in seconds and the game pauses | TargetRadius 3000, MinRadius 1100 (the compact city ~1,900 x 1,300 stays loaded), IntegrityMode Disabled (never pauses). Landmarks stay Persistent + StreamingMesh LOD. |
| Jump too high | JumpHeight 7.2 x scale^0.6 (55 studs at Star 96 m) | JumpHeight = min(7.2 x scale^0.3, 18) |
| Running anim bugs when big | Default Animate scales the anim speed by HipHeight/2, and SE_FeetFix lifts HipHeight (28 vs 20 at scale 9): legs played in slow motion and slid | Own Animate in StarterCharacterScripts (copy of the default) with getHeightScale = model scale^0.7. Star walk now blends walk/run at speed 1.0 |
| Camera bugs when big | Zoom occlusion (Popper) snapping in/out on big buildings + invisible hitboxes; min zoom 8 x scale | Server sets player.DevCameraOcclusionMode = Invisicam when scale > 3 (clients can't set it). Min zoom 5.5 x scale (outside the armour), max 32 x scale |
| Evolve cutscene slow / delayed | New armour meshes downloaded only when first worn; the reveal waited up to 3.5 s for the swap | ReplicatedStorage.StompEvolution.PreloadKit = copy of all 105 armour pieces, SE_Preload runs ContentProvider:PreloadAsync on them at join. Reveal waits 0.5-2.0 s (was 0.9-3.5). Measured swap visible 0.52 s after the evolve |
- Note: PreloadAsync on bare mesh id strings errors ("Asset type does not match requested type"); preload INSTANCES instead.
- District name banner moved below the toast lane (px 244).

## 2026-11-13 Stomp Evolution - Height-locked areas + click-for-Mass

### Stomp Evolution - Height-locked areas + click-for-Mass (13 Nov 2026, 11:13-11:30)

Saved as v126.

#### Areas (owner: "make areas and the areas need a certain height to unlock")
| Area | Unlocks at | Wall |
|---|---|---|
| Starter Park | open | none |
| Suburbs | 2.4 m (Stone) | x = 230 |
| Downtown | 4.5 m (Magma) | x = 700, up to the Crown plateau |
| Harbour + Skyline | 8 m (Storm) | west river bank, x = 884 |
| Titan District | 13 m (Crystal) | z = 250 on the east bank |
| Crown Core | 21 m (Star) | a ring around the plateau |

- **Best height:** unlocks use your best height ever (`BestH`, saved as `best`), so Awaken never locks you out again.
- **Gate heights:** each gate sits below the cheapest landmark or big prop of its area.
- **Walls:** drawn on each client, only for areas still locked. Each one is a ForceField wall plus:
  - a tinted see-through curtain;
  - a neon base strip and neon posts every 60 studs;
  - kit lock signs every 160 studs ("SUBURBS / NEED 2.40 m").
- **Bumping a wall:** shows a toast "NEED x TO ENTER ...".
- **Unlocking:** the wall sinks into the ground and an "AREA UNLOCKED!" card appears after the evolve card.
- **Server check (`SE_Areas`):** anyone inside a locked area is pulled back to their last allowed spot.
- **Kept out of locked areas:** the guide arrow, quest targets, the golden keeper and Gold Rush never point at props behind a locked wall.
- **Config:** `C.Areas`, `C.AreaAt(pos)`, `C.AreaNeed(id)`.

#### Clicks give Mass, props give coins (owner: "like titan simulator")
- Every click pays `C.BareMass` = 0.8 x the Mass of the biggest prop you can smash, whether or not it hits a prop. Stomp Power, Ground Pound, events and index stars all multiply it.
- Props give only coins: golden props give x25 coins, plus the NEW! and star bonuses.
- Clicks give no coins (`C.BareCoins` = 0).
- Test: 10 clicks gave +24 Mass and 0 coins (with one Ground Pound); a Bin gave +1.6 Mass from the click and 12 coins (including the NEW! bonus).
- Quest 1 now reads "Smash 5 things for COINS"; the golden toast reads "x25 COINS!".

#### Owner question: "why are my boots the only transformed ones"
That's by design: STARTER is boots only (the staged transformation from the Venom study). BRAWLER at 1.9 m is the first full set.

#### To re-check
Re-run the impatient-kid sim with clicks giving Mass, because the first-evolve timing has changed.

## 2026-11-13 Stomp Evolution - Impatient kid rerun (click-for-Mass)

### Stomp Evolution - Impatient kid rerun after "clicks give Mass, props give coins" (13 Nov, 11:45)

- **Code:** Calc/kid_1311b.py, built on livekid3.py (livekid2 plus a click option).
- **Results file:** kid_1311b_results.txt.
- **Model:** live build v126: guide arrow, 1 s evolve, landmarks, smash index, golden 1/80, an event every 90 s.

| version | 5 min stay | @7 s | @16 s | 1st buy | 1st evolve | forms in 5 min |
|---|---|---|---|---|---|---|
| A before (props give Mass, bare clicks 30%) | 96% | 81% | 100% | 8.4 s | 15.8 s | 6 |
| B v126 (every click 80% Mass, props coins only) | 92% | 64% | 99% | 12.2 s | 13.0 s | 5 |
| C clicks 100% | 97% | 78% | 100% | 15.9 s | 9.9 s | 5 |
| **D clicks 120% (now live, v127)** | **99%** | **89%** | 100% | 17.4 s | 8.4 s | 6 |

**Why B dropped:** props stopped feeding Mass, so the later forms came slower (5 forms instead of 6 in 5 minutes). Coins also come only from props now, so the first upgrade comes later.

**Fix:** `C.BareMass` 0.8 → 1.2. The very impatient kids (7 s patience) go from 64% to 89%, better than before the change. The first evolve is at ~8 s.

**Watch:** the first upgrade now comes at ~17 s (it was 8 s). If the real onboarding funnel shows kids missing the upgrade step, raise the welcome coins (10) a little.

This is a model; the real check is the onboarding funnel after publishing.

## 2026-11-13 Stomp Evolution - Impatient kid sim on the LIVE city build + guide arrow

### Stomp Evolution - impatient-kid sim on the LIVE city build + the guide arrow (13 Nov 2026, 02:15-03:00, autopilot)

Owner: "ok how do we make the game better" → "start it rn".
- Method: [[Brain/Methods]] impatient-kid simulation, run on the LIVE numbers (Config read from Studio).
- Code: `Calc/livekid.py`; results: `Calc/live_results.txt`.

#### Live inputs (read from ReplicatedStorage.StompEvolution.Config)
- **Props** (need m / mass / coins): Flower 0/1/1, Mailbox 0/1.5/1, Bin 0/2/2, Bike 2.05/4/3, Car 3.5/14/8, Bus 6/45/22, House 10/150/60, ShopRow 18/520/180, Tower 32/1900/550.
- **Forms** at 1.9 / 2.4 / 3.0 / 4.5 / 8 / 13 / 21 m. Mass needed: 24 / 128 / 386 / 2,270 / 25,354 / 191,954 / 1.4 M.
- **POWER card hand:** every third of a form.
- **Other numbers:**
  - welcome gift: 10 coins;
  - Ground Pound: first at stomp 6, then every 15th (x6, +3 props);
  - first golden prop at 22-32 s, golden rate 1/200;
  - pads only on the main road (x 40 / 330 / 800);
  - 15-step quest chain.
- **City build:** props are spread over 7 streets. A kid finds the next bigger kind by wandering: 3-12 s of searching each time.
- **Calm pass:** a stomp gives a little less juice (1.3 vs 1.6).

#### Kid model
- The owner's model: a boredom meter, patience lognormal (median 11 s), rewards that wear off, NEW things count most; 2,000 kids per version.
- Live extras:
  - hold = auto stomp, with time per stomp from the density of each prop kind;
  - the evolve cutscene freezes boredom;
  - each card hand costs 2-5 s;
  - the body grows in visible 4% steps (a small reward each).

#### Results (5-min stay at median patience)
| Version | 60 s | 2 min | 3 min | 5 min | 5 min @7 s | 5 min @16 s | Longest NEW gap |
|---|---|---|---|---|---|---|---|
| A LIVE | 90% | 68% | 47% | **11%** | 1% | 36% | 70 s |
| B + guide arrow | 100% | 100% | 97% | **67%** | 29% | 91% | 60 s |
| C + "NEW!" smash index | 100% | 100% | 97% | 67% | 28% | 90% | 59 s |
| D + playtime gifts 1/3/5 min | 100% | 100% | 97% | 70% | 32% | 90% | 54 s |
| E + city event every 3 min | 100% | 100% | 97% | 67% | 32% | 89% | 54 s |
| F + pads at every crossing | 100% | 100% | 100% | 73% | 36% | 93% | 52 s |
| G + golden 1 in 80 | 100% | 100% | 99% | 74% | 38% | 93% | 51 s |
| H + city event every 90 s | 100% | 100% | 99% | **79%** | 44% | 94% | 48 s |

Also tested (no gain, within noise): compressing the form gates (Magma 3.9, Storm 6.5, Crystal 10), cars at 3.2 m, buses at 5 m, and new card art in every hand.

##### What it says
1. **The city made finding things the problem.** On the straight road the next bigger thing was always ahead. In a city, kids wander and quit. **The guide arrow is the biggest lever by far** (5 min: 11% → 67%).
2. Kids who still quit are stuck at IRON → MAGMA (386 → 2,270 mass). The fixes are things that HAPPEN (events, golden, gifts, pads nearby), not cheaper gates.
3. Regular city events (every 90 s) are the next biggest win: +6-12 points.

#### Built tonight: guide arrow (`StarterPlayerScripts.SE_Guide`)
- **Where it points, in order:**
  1. an upgrade pad you can afford (from quest 3 on, so never in the first seconds);
  2. the current quest's prop;
  3. the biggest kind you can smash that you haven't smashed yet, with a "NEW!" tag;
  4. if nothing smashable is near, the nearest thing you can smash.
- **When it shows:** never while a window or the cutscene is up, and never when smashable things are right next to you (calm).
- **Look:** a chunky gold drawn arrow bobbing above the target, plus a gold arrow on the screen edge when the target is off screen. The green HEIGHT icon vanished against the grass.
- Checked in Play: at 2.06 m it pointed to the nearest Bike ("NEW!"), the edge arrow showed with the bike off screen, and it hid while the card hand was open. Saved.

#### Next (in this order, from the sim)
1. City event every ~90 s (giant toy robot / golden rush / bus parade, x5 Mass for 20 s, everyone together = also the social moment).
2. Upgrade pads at the crossings (or one pad trio per district).
3. Playtime gifts at 1 / 3 / 5 min.
4. Golden props 1 in 80.
5. "NEW!" smash index popup.

It's a model: the real check is the onboarding funnel after the next test.

#### Spam stomp (02:21, owner: "it still dont feel like titan simulator, in titan simulator u spam punch and not like punch stuff")
The design doc v0 already planned this ("Every stomp pays, even on bare ground"; `Calc/anytap.py`), but the live server paid nothing for a stomp that hit no prop.

**Built** (backup `ServerStorage.StompServer_preSpamStomp_13Nov`):
- Every stomp grows you. A bare stomp pays `C.BareMass = 0.3` of the Mass of the best prop you can smash (with Stomp Power, Awaken, shards and the Heavy Heel/Big Bones cards).
- It also pays `C.BareCoins = 0.15` of that prop's coins, kept as a fraction until it adds up.
- Bare stomps count toward Ground Pound, so spamming builds up to the x6 hit.
- Props stay the bonus: full Mass, coins and the crumble.
- Client: each spam stomp shows a "+0.6" style number (one decimal under 10) and a coin when one is earned; Ground Pound shows its toast.
- Checked in Play: spamming on an empty road reaches BRAWLER in 9.0 s, no errors. Saved.

**Sim with spam:**
| Version | 5 min | 5 min @7 s |
|---|---|---|
| Live + spam | 8% | 1% |
| + guide arrow + spam (both built) | **77%** | 41% |
| + events / pads / golden + spam | **94%** | 72% |

Spam alone doesn't fix the city search problem, but on top of the arrow it adds about 10 points, and with the events it's close to the goal.

#### Upgrades on the screen, not pads (02:33, owner: "it shouldnt be buttons but instead it should be on ur screen?")
- The 9 step-on pads (3 trios on the main road) are out of the world, kept in `ServerStorage.OldPads_13Nov`.
- New `StarterPlayerScripts.SE_UpgradesHUD`: three rows on the left under TALENTS (Stomp Power / Shockwave / Speed). Each row has:
  - an icon chip and the level;
  - a price button: the lime plate when you can afford it (it bumps once when it becomes affordable), the white plate when you can't, MAX when done.
- New RemoteEvent `Remotes.Upgrade` (server: the same checks as the old pads + a 0.15 s debounce; the quest and toasts are unchanged).
- Quest 3 now says "Buy an UPGRADE".
- In the sim this is the same as "pads near wherever you are" (version F) and better: zero walking.
- Checked in Play: buying Stomp Power took 8 coins and gave Lv 1 with the toast. Saved as v85.

#### UI pass + COMING NEXT tiles (02:41, owner: "make the ui's better also the brawler and awaken and crown disappear when the requirments has been reached on the screen")
**Upgrades v2** (SE_Upgrades) in the kid-card style:
- each upgrade is its own coloured card (gradient, dark slab, black outline, a shine strip);
- the icon pokes out on the left, tilted;
- a white FredokaOne name, a dark "Lv N" pill and the plate price button with a coin;
- a tilted gold "UPGRADES" sticker on top.

Layout:
- Desktop: a column under TALENTS.
- Phones (SMALL): one row along the bottom middle, clear of the thumbstick and jump.
- It hides while a window or the cutscene is up.
- Bug found: the new ScreenGui defaulted to ZIndexBehavior Global, so the price plates drew under the cards. It is set to Sibling now.

**COMING NEXT tiles** (`refreshLocks` in StompClient). A tile now pops (x1.25) and goes away for good once its requirement is reached:
- the evolve tile only teases BRAWLER (the height bar already says what's next after that);
- AWAKEN goes at STAR or after the first Awaken;
- CROWN goes once you wear the crown.

Checked in Play (BRAWLER vanished at 1.94 m). Saved as v86.

## 2026-11-13 Stomp Evolution - Landmarks + ambient life + final cons fixes

### Stomp Evolution - Landmarks + ambient life + final cons fixes (13 Nov 2026, autopilot)

Owner: "fix all those" (the cons left after the quality-nerd audit). Place saved as version 70 (not published).

#### Fixed
| Con | Fix |
|---|---|
| No set pieces | Landmarks v1 (asset 133315763624130) in `ToyTown.Landmarks`: clock tower (150,-105), fountain square (-100,0), ferris wheel (600,-140, 8 gondolas), train station (500, z≈195) + a 156-rail loop (x -220..1420, z ±175). Dressing near them cleared. |
| Nothing moves except clouds | `StarterPlayerScripts.SE_Ambient` (client only, no collision): the train loops at 26 studs/s with smoke, the wheel turns at 0.12 rad/s with swinging gondolas, 2 bird flocks of 6 in a tight V, and balloons rise from the fountain (max 7). |
| Houses on a perfect grid | 40 houses jittered: x ±2.5, setback 0-4, yaw ±4°. |
| MY BUILD / LATER / PICK / REFORGE / AWAKEN in the old stud style | `K.Btn3D` now draws the modern pill: darker slab underneath, gradient body, navy outline, shine strip, K.Big title. The close X stays the image. The STOMP button (mobile) uses the same pill. The return values are unchanged, so the click handlers still work. |
| Lock column near the jump button on phones | `lockCol` moved to 0.43 height. Layout math at S=0.8 on a 390 px tall landscape phone: the column covers about 57-279 px and the jump button starts at about 300 px. TALENTS is clear of the thumbstick. |

#### Bug found in the play test
- With StreamingEnabled, the wheel and the fountain had not streamed in yet when SE_Ambient started. Result: the wheel stood still and the gondolas sat at its centre.
- Fix: find them lazily with LM.ChildAdded / ChildRemoved.
- Lesson: **never cache workspace landmarks at script start in a streamed place.**
- The birds were spread over about 200 studs. They now fly as a tight V (same speed, arc gap 0.035).

#### Checked
- Play test: no script errors. The only console output is the normal Studio DataStore warning.
- The wheel turns, the gondolas hang on the rim, the train moves along the loop and the birds flock.
- Screenshots taken: the wheel above the jittered houses, and all 5 new pills.

#### Still for the owner
- Test on a real phone.
- Check the train facing in person: it turns by 90° in code because of the mesh front.

## 2026-11-13 Stomp Evolution - Modern HUD v1 + toy VFX

### Stomp Evolution - Modern HUD v1 + toy VFX (13 Nov 2026, ~01:30-02:15, autopilot)

Owner (00:28): "the UI's need to be better, its so bad rn... also the star vfx dont match with the game".
Reference used (already in the vault, owner-approved for MEGA BITE): the Tap Simulator REBORN recording = "THE modern UI reference" ([[2026-11-11 Research - Modern UI direction (owner feedback + all TikTok UIs)]], [[2026-11-11 Research - Tap Simulator REBORN art style + 3D reveal]]).
"Stone-age" (owner words) = flat plates, plain strokes, static panels. The purple stud plates were exactly that.

#### UIKit modern kit (`K.Big`, `K.Card`, `K.Sticker`, `K.Track`, `K.Square`)
- K.Big: huge LuckiestGuy text, white -> ice (or cream -> gold) vertical gradient, thick navy outline.
- K.Card: body on a darker solid copy offset down-left (chunky 3D slab), navy outline, round corners.
- K.Sticker: tilted yellow sticker with navy outline ("NEXT UP!", "HEIGHT").
- K.Track: dark navy bar with a white inner rim, lime gradient fill with a top shine.
- K.Square: labelled square button (icon inside, outlined word under it).

#### HUD now
- Top centre: HEIGHT sticker + height icon + huge outlined number; the NEXT-form bar under it.
- Top left: big coin + big gold number (no plate); the NEXT UP quest card (white card on a blue slab, blue text, lime bar, gold reward pill).
- Left: TALENTS as a violet labelled square (badge kept, sheen/breath from SE_UIFx).
- Right edge: COMING NEXT column (next form, AWAKEN, CROWN) behind padlocks; tap = the lock wiggles + a toast saying how to unlock.
- Bottom: "CLICK TO STOMP!" as breathing outlined cream/gold text.
- Toasts: coloured pills on a darker slab with outlined text (colour = meaning).
- Check: no overlaps between HUD pieces at 1138x841, smallest text 17 px.

#### VFX that "didn't match"
- The 4-point white glints were the shark game's sprite (a sparkly anime look). Replaced everywhere:
  - stomp / Ground Pound / evolve / pad buy / golden break = 3D TOY CONFETTI CUBES that tumble and bounce (Tap REBORN hatch style) in game colours, plus our own stud-kit star / coin icons;
  - golden props now float our coin icons; the crown sprinkles our star icon;
  - auras use soft glowing motes (Star form keeps our star icon).
- `FX.cubes(pos, n, colours, size, speed, life)` in StompFX.

#### Not done yet (next)
- World signs (pad plates "STOMP POWER LV 0", lock badges "BE 6.00 m") are still on the old stud plates: move them to the white-card look.
- Phone check of the new HUD (S = 0.8 class), the talent square vs the thumbstick.
Saved: version 63.

## 2026-11-13 Stomp Evolution - Modes pass (sumo, rogue alert, events, smash index, wild titans, district music)

### Stomp Evolution - Modes pass (13 Nov 2026, 10:05-10:55)

This pass builds the five items the three kid sims v2 called for (see [[2026-11-11 Stomp Evolution - Three kid simulations (impatient, quality nerd, debate)]]).
- Place saved as v120.
- Backups are in ServerStorage, all named `*_preModes_13Nov`.

#### 1. Sumo Ring + Rogue Alert (the "no real fighting" objection)
##### Sumo Ring
- **How you join:** the SUMO button on screen. You are matched with someone in your size bracket (forms 1-2, 3-4, 5-6, 7-8). If nobody joins within 12 s, you get a SUMO BOT of your size instead.
- **The arena:** a Blender model built from a ChatGPT turnaround sheet, following the roblox-3d-model-from-sheet skill.
  - About 11K tris; asset 73098494052351; kept in ServerStorage as SumoArena.
  - Files are in Art/Sumo: sheet, sumo.py, renders, FBX.
  - It floats high above the town and is scaled per match: ring radius = 12 x the fighter's scale.
- **Fighting:** a stomp near the other titan shoves them; every 4th shove is a SLAM (x1.6). Push them over the rope or off the stage to win. A round lasts 45 s; if time runs out, whoever is nearer the middle wins.
- **Rewards:** a win pays coins (40% less against the bot) and adds 1 to the "Sumo" count in the leaderboard. It never gives power.
- **Code:** SE_Sumo (server) and SE_Modes (client).

##### ROGUE ALERT (design doc "Rampage", renamed)
- **When:** every 8 min (the first about 3.5 min after the server starts), lasting 90 s.
- **The titan:**
  - About 2x the size of the biggest player, wearing the armour one form above theirs.
  - It has a red outline and glowing feet.
  - It drops in from the sky and hunts the crown holder (or a random player). Its own stomps knock players back; nobody loses anything.
- **Fighting it:** players hit it by stomping near its feet.
- **Pay:** based on each player's share of the damage, with a floor. If it escapes, players get 25%. During the alert, its own music track plays.
- **Code:** SE_Rogue.
- **Studio test:** set the workspace attribute SE_RogueNow = true.

#### 2. City events (every ~90 s)
- Each event gives a 5 s warning, then runs for 20 s, shown in a banner with a draining bar under the NEXT bar.
- The three events:
  - MASS FRENZY: x2 Mass.
  - COIN RAIN: x3 coins, with coins falling around you.
  - GOLD RUSH: golden props appear all over town.
- Each event changes the lighting slightly, always brighter, never darker.
- Events never run during a Rogue Alert.
- **Code:** SE_Events, plus `shared.SE_Event` multipliers in StompServer.

#### 3. Smash index + golden props at 1 in 80
- **NEW!:** the first smash of each kind gives a toast and 5x that prop's coins.
- **Stars:** each kind has 3 stars, at 10/100/1000 smashes (landmarks: 1/10/50). Each star gives coins and +1% Mass forever.
- **INDEX window:** opened from the INDEX button. It shows 23 kinds with ChatGPT icons, counts, stars and the next goal. Kinds you haven't smashed show as a silhouette with "???".
- **Golden props:** a keeper keeps about 1 in 80 of the props each player can smash nearby golden. An unclaimed golden prop turns back after 90 s. The old random spawns were removed.
- **Index icons:** 2 sheets plus a tower icon, keyed and cut in the browser and uploaded to group 33151111. Asset ids are in `Config.IndexIcons`.

#### 4. Full servers: Wild Titans
- These are NPC giants with real armour sets (Magma in the west, Storm downtown, Crystal on the east bank).
- **How many:** 3 when the server has 1-3 players, 2 at 4-6 players, 1 at 7 or more.
- **Behaviour:**
  - They walk the town and smash props they are big enough for.
  - They turn away from props that are too big and from landmarks.
  - They never smash anything within 70 studs of a player.
  - Their breaks happen locally on each client and rebuild normally.
- Each has an honest "WILD TITAN" tag above it.
- **Code:** SE_Wild and the NPCKit module (ServerStorage).
- **Owner to do (can't be set from a script):** Game Settings > Places > server fill. Fill the fullest servers first and set max players to about 10 (it is 60 now).

#### 5. District music
Each district now has its own track, with a 2.5 s crossfade (`Config.DistrictMusic`):

| District | Track |
|---|---|
| Park | Happy Moves |
| Suburbs | Into a Groove |
| Downtown | Scoreline |
| Harbour | Big League |
| Skyline | To The Brink |
| Titan district | Press Start |
| Crown Core | Born to Win |
| Rogue Alert | Heroic Brass And Beats |

These are APM tracks from the Creator Store. The owner can swap any of them by ear.

#### Owner feedback fixed during the pass
- **Awaken icon looked like a rewards logo.** It is now a new icon: a violet crystal egg with a golden flame and loop arrows. SUMO got two fists and INDEX got a collection book; all three were made in ChatGPT and replace the duplicated crown/star icons.
- **"Why are my legs in the ground".**
  - Cause: SE_FeetFix measured while the body was stomping, shoved or teleported. The bad reading lowered HipHeight to its 0.5x floor.
  - Fix: it now measures only when calm (1.3 s after the last stomp, no velocity, not in sumo). It retries if the readings disagree, and never goes below the avatar's own hip.
  - Checked: the feet now sit at ground level.
- **Tilted UI should sway.** Every tilted sticker (NEXT UP, HEIGHT, window titles, event banners, big cards) now rocks gently around its tilt via `K.Sway` in UIKit. It is off under Reduced Motion.

#### Tested in Play
- Rogue: drop-in, hunt, foot hits, beaten in ~23 s solo, payout, topple.
- Sumo: queue, bot match, out, reward, teleport home; also tested at Storm size.
- Events: Coin Rain and Gold Rush banners.
- Index window.
- Wild titans: walk animation and tags.
- No script errors.

#### Open
- The NPCs wear the default dynamic head, with no hair.
- Max players and server fill are game settings the owner has to change.
- Real multiplayer sumo (2 players) is untested here; the checklist is the same as the multiplayer test.

## 2026-11-13 Stomp Evolution - Props v2 (rubble, rebuild, shop fronts)

### Stomp Evolution - Props v2: rubble that stays, visible rebuild, shop fronts — 13 Nov 2026, ~00:00-00:30 (autopilot)

Owner: "ok do those stuff on autopilot" (the 3 open items from Props v1).

#### 1. Crumble by material
- 5 rubble piles from Blender (`Art/Props/v2/rubble.py`, same palette texture): Garden (soil, petals, planks, leaves), Plastic (shards, lid, bent post, flag), Metal (crumpled body, tyres, glass, rods), Brick (bricks, roof tiles, window frame, beam, door), Concrete (slabs, rebar, glass).
- Vehicle wrecks come in 6 colours (red, sky, yellow, orange, blue, green) so a yellow taxi leaves a yellow wreck.
- Assets: SE_props_v2 76209997370421 (shop rows v2 + 5 piles), SE_rubble_metals 101365876908623. In Studio: ServerStorage.StompEvolution.Rubble.
- Config.Crumble[kind] = {rubble, rubbleV (per variant), cols[variant]}.
- Server breakProp: the prop hides and a pile (scaled to its footprint, max 45% of its height, random yaw) stays until respawn.
- Respawn = visible rebuild: the pile goes and the prop rises out of the ground (0.55 s Back ease).
- Client debris: chunk colours now come from Crumble cols by kind + variant (the one-mesh props made every chunk grey), and more chunks for bigger props.
- "Cracked" middle state: skipped on purpose. Every prop breaks in one stomp, so a cracked state would never be seen. The debris + pile + rebuild carry it.

#### 2. Shop rows v2
- Upper windows on every shop, pilasters, a band under the windows, a stone skirting, sign brackets, windows on the end walls. ~9k tris.

#### 3. Overlaps near spawn
- Small props (flower, mailbox, bin, bike) pushed apart so footprints never touch (1 stud gap). Checked top-down at spawn.

#### Tested
- Play: stomping a car leaves a wreck in its own colour, the taxi a yellow wreck; props rebuild at home position; no errors. Saved.

## 2026-11-13 Stomp Evolution - Starter Park v3 (hand-made park)

### Stomp Evolution - Starter Park v3 (13 Nov 2026, 10:50-11:15)

**Owner (10:49):** "this area look so bad". The overhead shot showed the K06 tell "empty generic map": a flat lawn with scattered tiny trees, straight paths to nowhere, and a playground alone in a field. This is the spawn district, so it is the first impression.

- Saved: v124.
- Backup: ServerStorage.Park_preRedo_13Nov (old trees, paths, benches, 30 park props). The original ground slab was split into pieces.
- Builder: ServerStorage.SE_ParkKit (smoothed paths with an edge strip and round joints, a path-distance check, keep-out zones). Everything new is in ToyTown.ParkV3.

#### What's there now
- **Spawn plaza (fountain, -100,0):**
  - A round paved plaza with an inner ring.
  - Flower planters (smashable), benches with bins, and lamps.
  - 4 blossom trees in round beds.
  - The east side is open to the main street.
- **Paths:** curving paths (Catmull-Rom) connecting everything.
  - Routes: plaza → playground ring → pond loop → back down to the playground; plaza → flower garden → playground; pond → suburbs.
  - They cross the train loop on the level.
- **Pond (-255, 330):**
  - A terrain pond with a wobbly organic outline, a sandy shore and a sloped bed.
  - A path loops around it.
  - The ground slab has a hole cut for it, made from strips, with terrain grass filling the gaps.
- **Flower garden (-250, -330):**
  - A hedge square with 4 gates and cross paths.
  - 4 soil beds of 16 flowers each (smashable), and a big blossom tree in the middle.
- **Trees:** about 545 trees in groves (bigger in the middle, varied mix).
  - Groves frame the pond, playground, garden and the plaza ring.
  - North and south belts, and the west edge.
- **West hills:** terrain hills along the west edge with trees climbing them, so there is no flat edge.
- **Props:** about 73 smashable props along the paths (flowers, bins, bikes, mailboxes), 48 lamps and 23 benches. Nothing sits on the rails.

#### Fixed on the way
SE_Modes had a syntax error that I introduced (a comment swallowed an `end`), so the INDEX/SUMO buttons didn't load. It's fixed and checked in Play.

#### Open
- The terrain grass around the pond is a slightly different green from the part slab (colour tuned to 124,204,84). Trees hide most of it.
- The pond has no ducks or lily pads yet. Those would be new models, so they need the model-from-sheet skill.

## 2026-11-13 Stomp Evolution - Three kid simulations v3 (live v127)

### Stomp Evolution - Three kid simulations v3 (live v127, 13 Nov 11:55)

What was tested: the live Studio build v127, with:
- clicks giving Mass and props giving coins;
- 6 height-locked areas;
- Sumo, Rogue Alert, events every 90 s, the smash index, golden props at 1 in 80;
- wild titans, district music, and the Starter Park v3 rebuild.

Code and results are in `Calc/`: `kid_1311c.py` + `livekid4.py`, `nerd_v127.py`, `debate_v127.py`, and the `*_results.txt` files.

These are models built on estimated scores. The real check is a friends test plus the onboarding funnel after publishing.

#### 1. Impatient kid (2,000 kids, median patience 11 s)
| version | 5 min stay | @7 s | @16 s | 1st buy | 1st evolve |
|---|---|---|---|---|---|
| A v126 + clicks 1.2 | 99% | 89% | 100% | 17.4 s | 8.4 s |
| **B LIVE v127** (+ AREA UNLOCKED at 2.4/4.5/8 m, Rogue Alert ~3.5 min) | **99%** | 89% | 100% | 16.9 s | 8.5 s |
| C + welcome coins 20 | 100% | 89% | 100% | 16.7 s | 8.5 s |
| D + first Rogue Alert at ~2 min | 99% | 86% | 100% | 17.5 s | 8.6 s |

- The first minutes are solved: 100% of kids are still playing through minute 2, with a NEW thing every ~3-6 s in the first 30 s.
- The area unlocks land at 29 s, 99 s and 176 s, and fill the old 3-5 minute gap together with the Rogue Alert at 212 s.
- An earlier Rogue Alert doesn't help, so it stays at ~3.5 min.
- More welcome coins make no real difference.
- No change is needed.
- Model fix during the run: the Rogue Alert first counted as "busy but no rewards", which wrongly cost 11 points. It now counts the HIT popups on every stomp.

#### 2. Quality nerd (2,000 kids, 10-min walk that starts in the spawn park)
- **Honest miss:** the 13 Nov model said 0 tells while the owner saw an empty Starter Park. It used one prop density for the whole city. The walk now starts in the spawn park (the first ~2 minutes of every session).

| version | tells/10 min | top tells |
|---|---|---|
| P0 v120 (old park) | 5.1 | empty field 5.1 |
| P1 v124 park v3 | 0.0 | none |
| **P2 LIVE v127** (+ wild titans, Rogue, area walls) | **3.5** | wall in the way 1.5, plain NPC heads 1.5, grass patch 0.5 |
| P3 + NPC giants get faces/hair (or helmets) | 2.0 | wall in the way 1.5 |
| P4 + pond grass blended to the slab green | 1.5 | wall in the way |

- The area walls are a design choice (the lock signs explain them), so this tell is accepted.
- **Fixes to build:** give the NPC giants a proper head look, and blend the pond grass patch.

#### 3. Debate kids (3,000 friend groups, rivals = top games Nov 2026)
| version | agree | 1st pick | top objection |
|---|---|---|---|
| **V0 LIVE v127** | **59%** | 67% | "nobody plays it, it's dead" (1,239 of 3,000 groups) |
| V1 + visible weekly-update board | 59% | 68% | it's dead |
| V2 + silly squeaky props | 59% | 69% | it's dead |
| V3 + launch push (ads, code, Saturday event, 10-slot servers filled fullest first) | 100% | 93% | none |
| V4 + 2-3 weeks of Saturday drops | 100% | 94% | none |

- "There's no real fighting" is gone (Sumo + Rogue).
- The ONLY objection left is the player count. That is a launch and marketing problem, not design: no design change moves it.
- Robust to every score ±1 once the crowd is there.

#### Next
1. **NPC giant heads:** faces/hair or helmets.
2. **Pond grass patch:** blend it to the slab green.
3. **Launch plan:** set servers to 10 slots, filled fullest first (owner, in Game Settings), an ad push, and a code with a Saturday event.
4. **After launch:** a weekly-update board in the plaza.

## 2026-11-13 Stomp Evolution - v139 kid rerun, logo, Saturday plan

> game: Stomp Evolution
> build: v139

### Stomp Evolution v139: kid rerun, logo, Saturday update plan

#### Impatient kid on v138 (`Calc/kid_v138.py`, `kid_v138b.py`; 2,000 kids, patience median 11 s)
| version | 5 min stay | 5 min @7 s patience | cards by 5 min |
|---|---|---|---|
| v127 (8 forms, 3 power-ups per form) | 99% | 89% | ~21 |
| v138 as built (1 power-up per evolve) | **84%** | **59%** | 9 |
| + 2 per form | 99% | 90% | 18 |
| **+ 3 per form for the first 9 forms, then 1 per evolve (BUILT, v139)** | **100%** | **96%** | 24 |

**Lesson:** the card picks between minute 2 and minute 5 are what keep impatient kids. Fewer, bigger evolves didn't make up for losing them. Adding the combo on its own made it slightly worse (faster growth, same number of rewards).

`C.Power` now gives 3 per form for forms 1-9 (to MAGMA), then 1 per evolve, then +1 per +15% height after the top (max 40). Cards run out at 20; after that each power-up is a +10% shard.

#### Logo v1 (stomp_logo_v1.png, owner's Downloads)
- ChatGPT, one try, magenta key: "STOMP" in lime candy-metal, "EVOLUTION" in gold, on a cracked-stone boot print with a navy cloud behind.
- It reads at 130 px.
- On thumb1 (before/after) at 20.5% of the width, top-left: `stomp_thumb1_beforeafter_v2_logo.png`.
- Not on thumb2 (boss): the stickers fill its top-left, and the recipe allows no logo on busy art.

#### Saturday update "HARBOUR GIANTS" (board: new form, new district props, new code)
1. **New form set: HARBOUR KRAKEN**
   - A sea-monster armour (barnacle plates, tentacle shoulders, teal glow).
   - Slots in as forms 21-23 (KRAKEN / WARDEN / TITAN) at 86 / 99 / 114 m. The AWAKEN target moves to form 23 at 114 m.
   - Build with the roblox-3d-model-from-sheet skill (ChatGPT turnaround sheet → Blender → gates). This is the long part.
2. **New props:** Lighthouse, Ferry, Fishing Boat and Dock Crane, around the Harbour (need 80-110 m).
3. **Boss refresh:** the KRAKEN CRANE replaces nothing; it's a new top boss on the harbour pier, beaten for a title.
4. **Code:** HARBOUR (coins + 10 min of Mass).
5. **Run the grinder sim** with the new forms before release.

## 2026-11-13 TITAN ARC - Icon and thumbnails v2 (research + grade)

> game: Stomp Evolution

### Stomp Evolution: icon + thumbnail research and set v2 (13 Nov)

Method: skill roblox-icon-thumbnail, recipe [[2026-11-05 PLAYBOOK - Roblox icon, thumbnail and logo recipe]].

#### Live genre check (Roblox search API, 13 Nov, players at the time)
| Game | Players | Icon | Thumbnail |
|---|---|---|---|
| +1 Venom Evolution | 16.7K | dark split face bacon / venom | before/after halves, sky blue, +1 / +7M stickers |
| +1 Sukuna Evolution | 13.8K | bright blue, bacon + "+1" | bacon close-up roaring, sky, +1 stickers |
| Bug Evolution | 9.7K | plain spider photo | plain in-game render |
| +1 Spider Arm | 8.9K | pink/cyan, bacon climbing | bacon on a wall, sky |
| +1 Power Fruit | 7.9K | purple fruit face | bacon + fruits, lava, +1 |
| Tap Simulator REBORN | 39K | red dragon | pet card + arrow |
| +1 Titan Evolution | 1.6K | titan +1 on green | muscle titan crouch, green grass, lightning, +1 |
| Titan Training Sim | 249 | gold titan | NOOB vs PRO halves |
| Giant Sim REBORN | 160 | cartoon giant | Halloween |

**Conclusions:**
- **Icon:** dark split face, the Venom formula and our GYM ARC 23x winner.
- **Thumbnails:** the genre leaders are BRIGHT, with a sky-blue background, white "+1" stickers, one big bacon, and before/after halves. My first (dark lime) thumbnails broke this, so they were redone bright.

#### Character refs
- Real avatar render: `GYM ARC\Assets\thumbs_nov\bacon_real_v1.png` (Blender Cycles).
- Real in-game armour (Studio capture, NPCKit forms): `TITAN ARC\Assets\thumbs\refs\stone_form_ingame.jpg`, `forms_lineup_ingame.jpg` (Star / Magma / Stone / Starter).
- Lime = the STONE form's crystal colour, so the icon's titan half is the real Stone armour.

#### Icon v2 (stomp_icon_v2_graded)
Attachments:
1. the bacon render;
2. the Stone form capture;
3. the GYM ARC 23x winner as the composition reference.

Raw ChatGPT grade: mean 0.44, 30% black, face/corners 4.7x (failed). Fixed in code:
- protected the face mask, gamma 1.25, radial vignette (r 0.30-0.70, 6% at the corners), green background x0.7;
- then pushed the face 55% toward white.

Result at 64 px: mean 0.315, 47% black, 10% white, 7.5% clip, face 22x the corners. It reads at 60 px next to Venom and Sukuna.

#### Thumbnails v2 (bright, genre style)
- **thumb1 before/after** (`stomp_thumb1_beforeafter_v2`): the small nervous bacon next to "+1" stickers, then a white line, then the colossal STONE titan stomping a house, with "+1M" stickers. Measured at 384x216: mean 0.57, 8.5% black (bright style, like Venom and Sukuna). Reads at 384.
- **thumb2 boss** (`stomp_thumb2_boss_v2`): the MAGMA-armour bacon lunging a punch at the camera, the Rogue Titan smashing a tower behind him, avatars fleeing, "+1M" stickers. Mean 0.52. Reads at 384.
- Both used one chat: the icon first, then "same exact style" plus the forms lineup attached.
- Suggested home page set (2-3 active): thumb1 + thumb2, plus v1 dark stomp (`stomp_thumb1_stomp_v1`) as a contrast test.

#### Files
In the owner's Downloads (the copy into the vault was blocked):
- stomp_icon_v2_graded.png, stomp_icon_v2_raw.png;
- stomp_thumb*_v2 files;
- v1 (dark lime set, superseded): stomp_icon_v1_*, stomp_thumb1_stomp_v1, stomp_thumb2_evolution_v1.

Setting the icon and thumbnails live is the owner's call (Creator Dashboard > Places > Thumbnails).

## 2026-11-13 TITAN ARC - Meta pass (shop, daily, codes, leaderboards)

> game: Stomp Evolution
> build: v132

### Meta pass: shop, daily, codes, leaderboards (v132)

Built after "ok do all those". Tested in Play: daily pays, codes pay, leaderboard window fills, shop shows passes.

#### Shop (live on universe 10775970272, group 33151111)
| Item | Type | Id | Robux | Effect |
|---|---|---|---|---|
| Auto Stomp | pass | 2088338400 | 399 | auto clicks 150/min (off in Sumo / UI open) |
| Double Mass | pass | 2089880379 | 249 | Mass x2 |
| VIP | pass | 2088656393 | 299 | Mass x1.25, VIP tag, gold sparkles |
| Starter Pack | product | 3730819116 | 39 | 10 min boost + coins, once |
| Boost S | product | 3730819128 | 15 | 5 min boost |
| Boost M | product | 3730819137 | 39 | 15 min boost |
| Boost L | product | 3730819147 | 99 | 45 min boost |

ProcessReceipt in SE_Meta: grant, save, then PurchaseGranted.

#### Daily + playtime
- Daily streak (UTC days, 1 grace day): coins 20/30/45/60/80/110/250, Mass minutes 0/0/2/0/3/0/10. Window opens itself once per session.
- Playtime gifts at 5/10/20/40/60 min.

#### Codes + update board
- Codes: STOMP, TITAN, RELEASE (once each, saved in d.codes).
- Update board: next "HARBOUR GIANTS", Saturday 15:00 UTC.

#### Leaderboards
- OrderedDataStores SE_BestHeight_v1, SE_SumoWins_v1 → workspace attribute SE_Boards (falls back to server players in Studio).

#### UI layout
- Top-right row: SHOP / DAILY / GIFT / TOP / CODES, sized to fit beside HEIGHT.
- AUTO square at x 374 desktop / 462 touch, y 206.
- Icons: Shop 105151991588633, Daily 87713927305425, Trophy 76516285491403, Code 99625808694855, GiftClock 92580653532111, Auto 120774137798937, X2 79112720198763, VIP 115927989276821, Chest 120407150216421.

#### Still for the owner
2-player Sumo test, live save test, real phone test, server fill "fullest first". The console "No asset content representation" warnings are armour TextureIDs and harmless.
