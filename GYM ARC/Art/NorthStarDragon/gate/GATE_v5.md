# North Star dragon v5: gate (8 Dec 2026, worker north-star)

**Owner on v4** (no limbs): "dont put legs and hands on the dragon. he still dont look cool or tough".

**Sheet:** `sheet/turnaround_v5.png`. It is Gemini's `turnaround_v5_gemini.png`, resized to 1536x1024. The attached ref was our own v4 sheet only. Blade Ball's look was described in words, because Gemini refuses other games' art.

**Build:**
- `profile_v5.py` traces the side/top profiles, the spikes, the flame and the gems into `profile_v5.json`.
- `build_dragon_v5.py` + `run_v5_headless.py` build and export `mesh/NorthStarDragon_v5.glb`.
- `fit_head_parts_v5.py` writes `head_offsets_v5.json`.
- `render_v5.py` writes `v5/r_*.png`.

**Roblox asset:** 85722314303572 (group 33151111, Approved). **Installed** in ReplicatedStorage.GymAssets.NorthStarDragon, saved v3237, not published. v3 is backed up at ServerStorage.Backups.NorthStarDragon_v3.

**Play shots** (`v5/play/`):
- idle, from above on the bench and as a head 3/4;
- the rep swoop;
- the crit rear with the jaw open.

The shots are in the Studio viewport, not phone size.

**Budget:** 3,028 tris and 17 MeshParts, inside the fps-pass limit (at most 3.5k tris and 35 parts).

**Known:** on the flat bench the coil passes through the barbell plates. That comes from DragonAura's path, not this mesh.

## Numbers (gate_iou.py vs turnaround_v5.png)
| | side | top |
|---|---|---|
| v3 (live) | 0.69 (vs v4 sheet) | 0.55 |
| **v5** | **0.919 PASS** | **0.902 PASS** |

Side breakdown: tail flame 0.968, body 0.926, head 0.899.

## What changed vs v3
- **No limbs.** A pure serpent.
- **Body is thick.**
  - It measures 1.30 tall and 1.46 wide at the neck; v3 was 0.71 and 0.77, so about 1.8-1.9x.
  - A chest keel swells under the front third, then the body tapers to the tail.
- **Spikes:** 12 tall blade-like back spikes. Each flank has two facets, with a dark-red #8B0A1A flank and a white leading edge.
- **Colour weight:** red bands go dark red on their lower half.
- **Belly:** cream belly plates, alternating cream / cream2, one per ring segment.
- **Tail tip:** a gold flame blade, thicker so it reads from above, with a Neon core.
- **Head, tough:**
  - a heavy brow ledge (0.11 proud) and a deeper socket;
  - narrow slanted mint eyes with Neon glow;
  - the jaw dropped open, with a pink mouth line, 3 upper fangs and 2 lower fangs a side;
  - 3 cheek spikes a side;
  - the mane fan tilted out so it has width from above;
  - long swept gold horns;
  - the peppermint disc crest with a gold star;
  - no whiskers, no beard.
- **Triangles:** 3,028.
- **Pieces:** Head, Head_Glow, Head_Edge, Seg01..12, Tail, Tail_Glow. Same names, so DragonAura works unchanged.
  - Head_Glow TipA/TipB = the horn tips, from `build_info_v5.json` tips.
  - Model attributes: Diam 1.2958, HeadLen from the build.

**Pose:** coiled and ready to strike, with the head up. This comes from DragonAura's flight path in game, not from the mesh (the sheet is a straight turnaround by contract).
