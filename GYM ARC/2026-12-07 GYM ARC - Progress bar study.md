---
tags: [gymarc, ui, research]
created: 2026-12-07
---
# Progress bar study (7 Dec 2026)

**Why:** the owner pointed at the red "40 / 40" bar on the Christmas window's SANTA HAT card: "this type of look isnt good, the progress bar have like an another bar that is transparent white on top. study how to make good progress bars".

**What was wrong (ours):** `Kit.Bar` drew the fill with a gradient that went 55% toward white at the top (`Kit.Metal`), then laid a white frame at 60% transparency over the top 30% of the fill (`Highlight`). On red, that reads as a milky pink slab floating on the bar: cheap "gloss" hack. The track was flat #0C0C0E. Near 0% the round fill squashed into an oval.

## Sources looked at
- Brawl Stars Brawl Pass "5/75", Brawl Stars Power Points "10/20", Clash Royale upgrade card "0/4" (interfaceingame.com screenshots, zoomed).
- Roblox HUD meters tutorial (create.roblox.com, use-case tutorials, "create HUD meters"): pill track + fill, UIStroke ~3 px, fill tween 0.5 s Exponential Out.
- DevForum: "UICorner progress bar" (ClipsDescendants ignores UICorner: use min width or CanvasGroup), upgraded UIGradients (linear blending, radial).
- Ghost / trailing bar guides (Godot, Unity), Svelte tween tutorial (400 ms cubic out; an un-eased bar looks "robotic").
- Vault: `Roblox Playbook/Research notes/MEGA BITE/Bible/2026-11-11 Bible notes - ui_motion_juice.md` (fill 0.3-0.6 s Quad/Quint Out, ghost bar, flash at 100%), PS99 shop notes (bar under tabs, "135 / 300" inside), TDS quest tracker (thin outlined bar).
- PS99, TTD, TDS, Blox Fruits, Anime Vanguards, Grow a Garden: no written spec found online; they follow the same pill + in-hue fill + counter-inside pattern seen in the vault's video notes.

## What makes a bar look finished (H = bar height)
| Part | Rule | Numbers |
|---|---|---|
| Track | much darker than the card, sits like a groove: shadow at the top inside, a faint lit lip at the bottom | near-black #040405 top → #0E0E11 at 40% → #22222A bottom; fill inset 2 px |
| Fill | two-tone IN ITS OWN COLOUR: a lighter band on top with a crisp edge, the body, a darker bottom lip | top 0-40%: colour +30% → +20% white; 43-83%: base; bottom 14%: -30% black |
| Highlight | if any, a thin crisp line or painted shine inset from the ends. **Never** a flat see-through white slab | ours: none needed, the two-tone band IS the highlight |
| Ends | full pill on track and fill; the fill never thinner than it is tall, so a sliver is a round dot | UICorner 1,0; min fill width = inner height |
| Outline | one opaque near-black outline, same weight as the kit | 1-2 px on our 8-20 px bars (~0.1H) |
| Text | count inside, centred, white, thick dark stroke | ~0.65-0.72H; stroke max(1.5, 0.14 × size) #0F0F11 |
| Full | the caller swaps words ("MAX", "CLAIM!") or colour (gold); the bar plays its shine once | `Full` attribute on the track |
| Motion | ease to the new value; a narrow shine crosses the fill on a gain; reduced motion = instant | 0.3 s Quad Out; sweep 0.5 s, max once per 0.5 s; only on changes ≥ 2% (per-frame countdowns stay instant) |
| Colour | by job: gold rewards, teal progress/stamina, ice/blue event climb, red candy canes, green rank | unchanged per call site |

## Not done on purpose (simple beats complex)
- No ghost/trailing bar and no looping pulse: the one-shot shine already says "you gained"; a looping pulse on many cards at once would be noise (overstimulated-kid rule).
- No painted image fill: the in-hue gradient is crisp at every size from 5 px (machine HUD) to 26 px (Mega Lift), an image would blur on the thin ones.

## Built
`Kit.Bar` / `Kit.Metal` / new `Kit.PaintFill` + `Kit.PaintTrack` in `ReplicatedStorage.Shared.UI.Kit`, plus the chip family (`Kit.Badge`, `Kit.Tag`, `Kit.RarityTag`). Saved v2908 (not published). See Decisions.md (7 Dec, progress bars + kit chips).

Images (896x414 phone layout, before/after zooms):
![[Research/progress_bars_2026-12-07/01_bars_before_after.png]]
![[Research/progress_bars_2026-12-07/02_bar_vs_reference.png]]
![[Research/progress_bars_2026-12-07/03_chips_tags_before_after.png]]

Tuning learned while checking: at 18 px a grey multiply shade + an edge in the colour's own dark shade made rarity tags MUDDIER than the flat old ones. Rarity tags keep their colour full on the top 55%, only a short lip darkens, and the edge is the kit's near-black (like the approved Coach Dex tag).

## Leftovers (v2973)
- The Ranks lift strips are now Kit.Badge strips.
  ![[Research/progress_bars_2026-12-07/04_ranks_strips_before_after.png]]
- The plate pill inside a live Squat Rack: finished frame, x1 badge.
  ![[Research/progress_bars_2026-12-07/05_machine_plate_pill_live.png]]
- Bar gain motion: a 0.3 s ease plus one shine sweep. Reduce Motion On (the Studio test account's setting) skips both on purpose.
  ![[Research/progress_bars_2026-12-07/06_bar_gain_shine_sequence.png]]
- Phone-size full screens: [[Research/progress_bars_2026-12-07/07_ranks_before_phone.jpg]] and [[Research/progress_bars_2026-12-07/08_ranks_after_phone.jpg]]
