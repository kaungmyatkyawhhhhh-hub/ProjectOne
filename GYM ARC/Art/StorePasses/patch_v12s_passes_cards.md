# patch v12s: PASSES cards in the aura-card style + jerk fix (APPLIED, saved v3136, 8 Dec 2026)

Applied live in Studio (StoreClient + Kit); this note records what changed. Not published.

## StoreClient
- `dressPass12(card)` (called from `dress10` when a pass is on the PASSES tab): a PassClip12 CanvasGroup with a face tinted in the pass's own colour (`PASS12`, then `RIM[key]`), a glow, the pass art, a bottom fade; a perk line with an icon (`PERK12` short words: +15% EXP, 2X EXP, 2X COINS, 5 AURAS, AUTO REPS, +25% COINS, 2X CANES, +1 TRAINER; bundles join their part names); a Kit.Slab price at the LIVE Roblox price (`info[key].PriceInRobux`, falling back to config); OWNED label; SEPARATELY N on the feature bundle; Gift tile (`giftTile12`, BackTab Passes). The old price button / foot / OwnedRibbon are hidden. The pass name label is hidden: every pass picture already bakes its name.
- MOST BOUGHT / +1 SLOT / 4TH SLOT stay the old flat top-edge ribbons (no second tag).
- Default pick: the first unowned, visible `FEATURE.Passes` entry, so the picked card and the left panel always match.
- layoutCards on PASSES: 5 columns when >7 cards, rows sized to whole rows (never half-cut), the short last row centred, a MoreCue12 fade + bobbing arrow on the grid's real bottom edge (measured from AbsolutePosition / UIScale), hidden at the scroll end.

## Kit (FancyTitle loop)
- One shared clock: `now = os.clock()` drives ring, conveyor and the peppermint slide. Before, each label kept its own `st.t`, which reset whenever the Store rebuilt the AURA BOOSTS rows (on coins change), so the stripes jumped back every ~2 s.

## Checked
- 844x390, 1334x750, 1024x768, 1366x768, 1600x900, 1920x1080, 2560x1440 as one live resize: no half-cut row, cue on, picked = AUTO + 2X EXP = panel.
- Cue hides at the scroll end, back at the top. Gift tile -> picker -> close returns to PASSES.
- 12.7 s video, 382 frames, NORTH STAR list row + big card title: zero frame-diff spikes (no jump).
- Shots: `Screenshots/store_v12_2026-12-07/v12s_before_844/1920.jpg`, `v12s_after_844/1920.jpg`.
