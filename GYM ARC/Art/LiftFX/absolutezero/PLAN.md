---
tags: [gymarc, art, vfx, liftfx]
---
# ABSOLUTE ZERO Frost lift kit: plan (8 Dec 2026, worker lift-fx)

Ask (drop session "ABSOLUTE ZERO limited drop", live Sat 19 Dec; plan [[2026-12-08 ABSOLUTE ZERO drop plan]]): the FROST lift kit is the drop's selling point. Built on the Frost Titan / Frost pieces, upgraded to the North Star bar (roblox-3d-model-from-sheet strictly: sheet, build_spec, gates; every glow layer an EEVEE render). Deadline: Studio-installed and Play-checked by **15 Dec**. Don't save over the release candidate until the founder says the publish is out (prepare offline).

## Look
- Ice cyan #6FD3F7, white-hot edges, deep navy #0B1E3F.
- Every rep: a crystal tink (glint sprite + a short tink sound) and a thin frost ring at the feet.
- CRITICAL (1-1.5 s):
  - a ring of ice spikes erupting from the floor (camera side kept clear, as every kit);
  - a white-hot freeze flash;
  - shards that hang in the air a beat, then shatter into chips;
  - a soft frost patch that fades (decal, no hard edge).
- Set done: a frozen emblem/star glint over the head.

## Pieces (Blender, HD: bevelled clear ice shell + dim inner core, like the Frost Titan HD set; no crack slabs)
| Piece | Use |
|---|---|
| AZ_Spike | tall bevelled hex crystal + 2 small base crystals (CRITICAL ring) |
| AZ_Ring | thin flat frost ring with crystal teeth on the outer edge (rep ring, CRITICAL shock ring) |
| AZ_Shard | double-pointed bevelled shard (hangs, then shatters) |
| AZ_Chip | 3 small chips (the shatter) |
| glow sprites (EEVEE renders) | freeze flash (white-hot core + cyan halo), glint star (tink), ring glow |
| frost patch | the soft decal from the Frost Titan feet fix (79965927356277) |

## Code
- Config.LiftFX set key **AbsoluteZero** (`liftfx = "AbsoluteZero"` on aura AbsoluteZero).
- LiftFX: the set has `custom = "AbsoluteZero"` -> Shared.VFX.LiftKits.AbsoluteZero handles Rep / Drive / Critical / Finish; everything else (others cap, Preview, Reduced Motion) stays in LiftFX.
- `LiftFX.Preview(character, "AbsoluteZero")` works for the Store TRY.

## Gates
Silhouette IoU vs sheet per piece (side + top), tris budget, a moment render (CRITICAL at ~0.15 s around a stand-in lifter) beside the sheet; Play: own lift (rep + CRITICAL), Store TRY, others + cap, Reduced Motion, phone size.

## State (8 Dec, offline build DONE; Studio install waits for the founder's "publish is out")
- Meshes gated + uploaded: model **75395849328358** (AZS spike, AZR ring, AZH shard = Shell+Core pairs; AZC1-3 chips). IoU: shard .90/.90, spike .77/.80, chips .75/.64, ring .75/.63 (sheet's side/top views disagree; split).
- EEVEE glows: flash **119792313445119**, ring **131447541702802**, glint **81209078865265**. Frost patch reused **79965927356277**.
- Sounds (synth, sound/make_tink.py): tink **81970327954728**, shatter **98827333247343** (moderation "Reviewing" at upload).
- Code: `AbsoluteZeroKit.luau` (= Shared.VFX.LiftKits.AbsoluteZero), Config set **AbsoluteZero** (`custom`), LiftFX `kitFor` delegation for Rep + Critical (vault copies patched).
- Install: `insert_asset 75395849328358` (ServerStorage), then paste `install_az.luau` (regenerate with `python absolutezero/make_install.py`). It patches the live sources by plain find (idempotent), never overwrites them.
- Play check list: own rep (ring + tink), CRITICAL (flash, ring, 6 spikes far side, shards hang + shatter, patch fade), Store TRY `LiftFX.Preview(char, "AbsoluteZero")`, others cap, Reduced Motion, phone shot.
