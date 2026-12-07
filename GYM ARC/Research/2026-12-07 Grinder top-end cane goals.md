# Grinder top-end cane goals (7 Dec 2026, design only, not built), v2: NO titles

Owner: "we need more for the grinders". Owner correction: titles are COMPLETELY removed, so no reward may be a title.

**The problem:** with the Crown at 5,000 (v3031), a grinder (2 h a day) owns every item by ~17-20 Dec and then sits on 10k+ spare canes.

**Rules for the fix:**
- Free to earn, no paid wall.
- Boosts stay small.
- One line each to explain.
- Reuse the existing UI.
- Rewards you can SEE on the character or in the world.

**Files:** model in `Calc/grinder_topend_sim.py` (results: `Calc/grinder_topend_sim_results.txt`). It uses the same earning model as [[2026-12-07 Candy cane economy check]].

## Checked: the nameplate glow is out
The overhead "nameplate" is the **TitleTag** billboard (`OverheadTitleClient` styles it: shine on Legendary titles, the owner's own one faded). It exists only to show a title, so it goes with titles. **Use an aura instead.** The aura system is live, with v6 looks, try-on in ITEMS > AURAS, and unlock type "xmas".

## Proposal

**One saved stat, "canes lifted":** every cane EARNED during the event, never reduced by spending. Robux packs don't count; the Holiday Pass x2 does, like any shortcut.

| Item | Price / goal | What it gives (all visible, no titles) | Grinder gets it (0.7 / 0.5 reps/s) | Regular |
|---|---|---|---|---|
| Winter Legend I | 5,000 lifted | **Winter Legend aura, stage 1** (soft frost ring) + **+1% EXP** forever | 12 / 14 Dec | 22-25 Dec ✅ |
| Winter Legend II | 10,000 lifted | The same aura **grows to stage 2** (snow swirl, ice sparks) + **+1% EXP** (total +2%) | 18 / 22 Dec | — |
| Winter Legend III | 20,000 lifted | **Stage 3** (gold-ice storm) + **+1% EXP** (total +3%) + Roblox badge "Winter Legend 2026" | **30 Dec / 6 Jan** | — |
| Sat 19 Dec grinder drop (was "Elf Trainer 900") | 2,500 | **Snowflake Halo** (picked 8 Dec): a glowing ice snowflake ring floating above the head, slow spin + bob, frost sparkle. Own "halo" slot (stacks like the scarf, so it works with any hat or the Crown), +6% EXP while worn. Reads at a glance from any camera, nobody else has a head-top glow | 20 / 23 Dec | — |
| **Frost Mantle**, Climb step 4 (the showpiece), an ITEM in the back slot (worn over any skin, stacks with Frost Titan; owner OK 7 Dec), +15% EXP while worn | **10,000** | A big ice cape on the back. HIGH-detail Blender mesh (not low-poly, see Model detail), bone chain so it sways when you walk, frost shimmer. Shown on its own step above the Crown | **~1 Jan** (12k: 4 Jan) / not reached at 0.5 | — |
| Sat 26 Dec drop (plan) | 1,000 | **Reindeer Antlers** (head slot, velvet antlers + tiny bells that jingle-sway on a bone chain), +5% EXP. Mid price: Boxing Day, regulars who saved since Christmas can buy it | 26 Dec | ✅ |
| Sat 2 Jan goodbye drop (plan) | 300 | **2027 Party Crown** (head slot, gold foil party hat with "2027" and a little popper tassel), +2% EXP. Cheap so every player leaves with something | 2 Jan | ✅ |
| CANES LIFTED board (event only) | top 100 on 6 Jan | A spot on the board (Hall of Fame board kit, in the Winter Yard) + Roblox badge "Top 100 · Winter 2026" | live rank to the last day | can climb too |

**On 1 Jan a grinder still has:**
- the Frost Mantle (10k lands ~1 Jan, 12k on 4 Jan);
- Legend III (30 Dec-6 Jan);
- the 2 Jan drop;
- their board rank.

**Casuals and regulars are unaffected:** their shop dates don't move, and Legend I is a bonus a regular reaches around Christmas.

**Fair to free players:**
- Track EXP is +3% at most (Pumped pass +15%, Candy Cane Aura +5%, Blizzard Aura +8%).
- The Legend aura is one aura slot, like any other.
- The Mantle and the drops are looks only.

**One-liners for the HOW? card:**
- "Every cane you lift counts: 5k / 10k / 20k = the Winter Legend aura grows + EXP."
- "Frost Mantle: the top of the Climb."
- "Top 100 lifters on 6 Jan get a badge."

## Model detail (owner rule, 7 Dec: "for skins we shouldnt do low poly. theyre designed to be rare and only a few people in the server will wear it")
Every rare wearable or aura model in this plan is **HIGH-detail, not low-poly**. That covers the Frost Mantle, the Saturday 19 Dec grinder drop if it's a wearable or skin, and any mesh parts of the Winter Legend aura stages.
- **Shape:** smooth-shaded, or finely bevelled hard edges. Never faceted paper-craft.
- **Materials:** real materials (SurfaceAppearance colour + normal maps, ice / velvet / metal) plus glow (Neon accents, light, emitters).
- **Budget:** up to ~10-20k tris per item.
- **LOD:** a lighter mesh beyond ~60 studs, so a full server stays smooth.
- **Pipeline:** roblox-3d-model-from-sheet (sheet first). The Mantle follows the wearable rules: one skinned mesh, a bone chain so it sways, colour + normal maps baked at 2048 → 1024.
- **Judge it in Play** next to the Santa Hat and Frost Titan from the game camera.
- Low-poly stays for world props and decor only.

## My pick
- **Legend track + Frost Mantle at 10,000 + the board**, with the Saturday 19 Dec drop at 2,500.
- **Why 10k, not 12k:** at 12k a fast grinder finishes on 4 Jan, only 2 days before the end, so a slightly slower grinder misses it after weeks of saving. 10k lands at New Year.

**Build order:**
1. The "canes lifted" stat + Legend track. Reuse the Climb tab: a 4th row with 3 stage pips. The aura reuses AuraVFX v6 with 3 intensity presets.
2. The 19 Dec drop before Sat 19 Dec.
3. The board (Hall of Fame kit).
4. The Frost Mantle via roblox-3d-model-from-sheet (sheet first, smooth wearable).
5. The owner creates the 2 badges in Creator Hub.
