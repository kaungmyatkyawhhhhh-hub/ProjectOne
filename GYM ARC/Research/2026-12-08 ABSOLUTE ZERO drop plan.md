---
tags: [gymarc, limited, drop, plan]
created: 2026-12-08
---
# ABSOLUTE ZERO: limited drop 2 (Sat 19 Dec 00:00 UTC -> Sat 2 Jan 00:00 UTC)

Worker absolute-zero (founder task, 8 Dec). Built on the North Star model ([[2026-12-07 Blade Ball limited stock study]], [[Decisions]] 8 Dec North Star pack). Method: Owner eye + Catalogue fix; every 3D piece through roblox-3d-model-from-sheet.

## The drop (4 products)
| Product | What | Price | Stock | Key (Config/Limiteds) |
|---|---|---|---|---|
| **ABSOLUTE ZERO** | LIMITED aura + its own **FROST lift kit** (the selling point) | **799** | 100 | `AbsoluteZero` |
| **ABSOLUTE ZERO HALO** | LIMITED wearable: a jagged ice ring floating upright BEHIND the head (the camera sees it straight on) | **799** | 100 | `AbsoluteZeroHalo` |
| **ABSOLUTE ZERO PACK** | aura + halo (1,598 apart, **SAVE 299**), takes one numbered copy of each | **1,299** | (no own stock) | `AbsoluteZeroPack` |
| **WHITEOUT** | mini aura: white/silver recolour of the aura body, no lift kit, no halo | **299** | 100 | `Whiteout` |

Why a HALO as the 2nd item (not gauntlets again, not a crown, not the mantle):
- The Frost Mantle (back) and Blizzard Crown (head) are the free grinder items. The North Star Gauntlets own the hands.
- A vertical ring behind the head is the one shape the 3rd-person camera sees face-on all the time: it reads at a glance, across the gym, like Blade Ball's back silhouettes (Starlit Halo Wings sold 75% in a day).
- It is a new slot, so a North Star owner can wear North Star gauntlets + Absolute Zero halo together: the collector reason to buy both drops.
- Different from North Star's small flat gold halo (above the head, part of that aura): ours is big, upright, ice, with shards.

## Perks (real Config/Auras.Perks keys; aura = while worn, halo = whenever owned, like the gauntlets)
North Star spreads EXP + coins; Absolute Zero is the **progress + stamina** drop, so collectors want both.

| ABSOLUTE ZERO aura (799) | | ABSOLUTE ZERO HALO (799) | |
|---|---|---|---|
| Muscle EXP | +80% | Coins | +60% |
| Spurt Progress | +30% | Offline Coins | +100% |
| Max Stamina | +60% | Show Prizes | +60% |
| Auto Rep Speed | +25% | Spurt Progress | +10% |
| Boost Duration | +40% | | |
| Lift VFX | FROST (custom) | | |

WHITEOUT (299): Muscle EXP +25%, Max Stamina +20%.

Keys: aura `{ exp = 0.80, progress = 0.30, maxStamina = 0.60, autoRep = 0.25, boostTime = 0.40 }`; halo (Limiteds GearPerks, like NorthStarGauntlets) `{ coins = 0.60, offline = 1.0, showPrize = 0.60, progress = 0.10 }`; Whiteout `{ exp = 0.25, maxStamina = 0.20 }`.

### Boost sim (`Calc/revenue/az_boost_sim.py` -> `az_boost_sim.txt`), spurt speed vs a free player
| Set | new player tap / auto | 6'0" tap / auto |
|---|---|---|
| North Star aura | 2.42x / 2.42x | 1.44x / 1.44x |
| North Star pack | 2.68x / 3.62x | 1.60x / 2.17x |
| **Absolute Zero aura** | **2.64x / 3.30x** | **1.74x / 2.17x** |
| **Absolute Zero pack** | **2.84x / 3.55x** | **1.87x / 2.34x** |
| AZ aura + NS gauntlets (both drops) | 2.99x / 4.78x | 1.97x / 3.15x |
| Whiteout | 1.32x | 1.11x |

- The AZ pack is level with the NS pack early (3.55 vs 3.62 auto) and a bit better late (progress perk): fair to NS buyers, still worth it.
- Coins: AZ halo +60% (adds). NS aura x2 still multiplies; NS + halo = x3.2. North Star stays the coin king.
- The full collector stack (4.78x auto, new player) sits near Gym League's x4.5 pack. Never higher.

## The look (one hue: ice cyan with white-hot edges, deep navy dark)
- **Aura (ABSOLUTE ZERO):** energy ON the body: frost wisps spiralling up, a cold body glow, ice-dust sparkles at varied depth, 6 small bevelled ice shards orbiting at different heights, mist that hugs the floor (soft decal, fades to nothing; never in front of the face). Blender meshes + EEVEE glow sprites (owner rules 7 Dec).
- **FROST lift kit (selling point, built by the lift-vfx worker):** every rep = a crystal tink + a thin frost ring; CRITICAL (1-1.5 s) = a ring of ice spikes erupting from the floor around you (camera side kept clear), a white-hot freeze flash, shards that hang in the air a beat then shatter, a frost patch that fades. Base: Config/LiftFX `FrostTitan` / `Frost` pieces, upgraded to HD.
- **HALO:** 1 upright jagged ice ring (about 1.3x head width), 12 radiating shards (long/short), a white-hot inner rim, slow spin, shards breathe out of phase; on CRITICAL the shards flare out and snap back. High detail (rare wearable), LOD past 60 studs.
- **Stand:** the North Star v6 layout (dark glass, ONE neon: ice cyan, thin neon tubes, full-bleed art, one shared slow bob, STATS board with every line). Swapped in at the same spot on 19 Dec 00:00 UTC by the clock (same stand, Config-driven art + colours), so no second stand and the entrance stays clear.
- **Icons:** anime key-art like the North Star icon: our buff avatar (black tee, black hair, smile), ice-cyan energy, frost shards, deep navy background.

## Release
- Config/Limiteds: startsAt 1797638400 (Sat 19 Dec 00:00 UTC), endsAt 1798848000 (Sat 2 Jan 00:00 UTC), stock 100 each.
- Products + gift path through create-products (4 dev products, managed pricing OFF).
- Studio-only test switch for the window: `TestLimitedNow` (a fake clock) so the drop shows live in Play; cleared after.

## Reusable for MIDAS (2 Jan)
- The same 4-product shape (aura + wearable + pack + 299 mini), the same Config entries with new keys/dates, the same stand with new art and neon colour, the same sim file (add a MIDAS block).
- MIDAS = the coin drop (coins x2 multiply + showPrize), Gold lift kit, its wearable = chrome plate wings (back).

## Status (8 Dec, worker absolute-zero)
- Done offline + uploaded: halo mesh (model 124095791201632), aura meshes (model 71886474929773), icons (image ids in Art/AbsoluteZero/ids.json), AbsoluteZeroFX (aura + WHITEOUT variant), ZeroHaloFX + ZeroHaloClient, config rows (config_entries.lua), Studio patch `Art/AbsoluteZero/install_az.luau` (AuraVFX fallback presets, AuraClient, AuraStandClient, LimitedShop HALO word + previews). Lift kit = lift-fx's AbsoluteZero set.
- Products: asked create-products for the 4 + gift twins (icons sent).
- Waiting for the founder's "publish is out": insert the 2 models into GymAssets, run install_az.luau, add config rows + Gear/halo perks (generic gear fields from ns-gauntlets), stand swap (north-star's per-drop table), then the Play test (Studio-only clock override: window, each buy, pack, stock, gift, sold out) and reset.

## MIDAS reuse (2 Jan)
- Same pipeline: ChatGPT VFX sheet -> analyse_sheet.py / shell_contour.py -> build_aura.py -> gate_render/gate_compare (IoU) -> glb -> AbsoluteZeroFX-style module with a PALETTE table (a MIDAS gold palette + new sheet outline is most of the work).
- install_az.luau pattern (idempotent marker patches) and the per-drop `drop` field in Limiteds carry over; the 2nd-item slot logic (halo = head-back) means MIDAS's 2nd item should take another free slot (waist/belt or a cape) to stack with AZ owners.
