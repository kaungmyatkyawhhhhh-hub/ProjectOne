# Glass review, 4 Dec: why the HUD glass looks AI-made (Gemini)

Owner: "the glass looking effect makes it look AI generated", same for the top bar.
Asked Gemini (chat "Gym Arc UI Recipe") with `owner_boost_and_itembar.png`, `topbar_crop.png`, `full_hud.jpg` and the TDS reference `../../HudIcons/drawn/tds_style_left_column.jpg`.

**Mockup image: not made.** Gemini's image limit was reached (resets 5:28 AM). The exact word mockup is below instead. Ask again after the reset if a picture is still wanted.

## The tells (ranked, worst first)
1. **White rim highlight + glossy shine.** The white top-left arc and cyan/gold edge wash look like the standard AI "dark glass button". Top games use clean, solid, colour-coded borders (TDS: teal, green, red, gold).
2. **See-through, low contrast.** Gym lights, green aura and floor show through, so the numbers and icons are harder to read.
3. **Soft gradients and a blur look.** Mushy fades. Real Roblox UI uses bold tone steps or near-solid fills with crisp edges.
4. **Too round.** Full capsules and very round tiles look bubbly. TDS uses firm rounded rectangles that feel like solid plaques.
5. **No physical depth.** No dark bottom lip or offset shadow, so the tiles float and don't look pressable.
6. **Held slot is weak.** Slot 2 only changes its border a little.
7. **Text is uneven.** Thin labels (x2.5, BOOST, 256M EXP · 6'2.4") sit next to heavily outlined numbers. Counters should all be bold with one heavy outline.

## Recipe A: square item and boost tiles (40 x 40)
| Layer | Values |
|---|---|
| Tile Frame | 40x40, BackgroundColor3 #232936, BackgroundTransparency 0.08, BorderSizePixel 0 |
| UICorner | 9 px |
| UIStroke | #0A0C10, Thickness 2.5, Transparency 0, ApplyStrokeMode Border |
| UIGradient | Rotation 90. Color: 0 #323B4E, 0.55 #232936, 1 #171B24. Transparency: 0 0.05, 0.6 0.08, 1 0.14 |
| Lip / shadow Frame | same size, offset +3 px down, #090B0F, transparency 0.25, UICorner 9 |
| Icon | 26x26, centre at (0.5, 0.46) |
| Count (x17, x2.5), bottom-right | FredokaOne (or GothamBlack) 12, #FFD43B (or #FFFFFF), UIStroke #090B0F 2 px |
| Slot number, top-left | GothamBlack 11, #E2E8F0, UIStroke #090B0F 1.5 px, transparency 0.1 |
| **Held / selected** | fill #2E3748, transparency 0. Stroke #FFB800, 3.5 px. Lip offset 1.5 px, #8A5A00, transparency 0.15 (looks pressed). Optional top bar inside: (1,-8) x 2 px at (4,2), #FFE066, transparency 0.35 |

## Recipe B: top-bar pills (40 tall in the 44 px row)
| Layer | Values |
|---|---|
| Pill Frame | height 40, width to fit (about Coins 126, EXP/height 192, Timer 104), 8 px gap, clear of Roblox's own controls. #1E2430, BackgroundTransparency 0.06 |
| UICorner | **12 px, not a full capsule** (Gemini's final answer: a plaque, not a bubble) |
| UIStroke | #0A0C10, Thickness 2.5, Transparency 0, Border |
| UIGradient | Rotation 90. Color: 0 #2C3445, 0.5 #1E2430, 1 #141821. Transparency: 0 0.04, 0.5 0.06, 1 0.12 |
| Lip / shadow Frame | same size, +3 px down, #080A0E, transparency 0.25, UICorner 12 |
| Icon | 24x24, x = 10 px, centred vertically |
| Value text | starts at x = 40, FredokaOne (or GothamBlack) 16, left-aligned, UIStroke #090B0F 2 px. Coins #FFD43B. EXP #FFD43B (or #4ADE80); "·" and height #F8FAFC. Timer #FFFFFF |
| Alert / urgent | stroke goes #38BDF8 (cyan) or #F59E0B (amber), 2.5 px |
| Gain pulse | 0.15 s tween: stroke goes #FFE066 / 3.5 px, text 18, then back to #0A0C10 / 2.5 px, text 16 |

## Word mockup (the visual target)
- **Top bar:** three dark iron plaques with 12 px corners and a solid near-black 2.5 px outline. A 3 px dark lip sits under each one. No white sheen. Coin icon + gold "124,765". EXP pill: gold "256M EXP", white "· 6'2.4"". Trophy/timer pill: white "1:03". All text chunky with a heavy black outline.
- **Boost row:** ticket, crown, dumbbell coin ("x2.5" gold under it), green plus. Each sits on a 9 px slate tile with a black outline and a 3 px lip, with no glare. "BOOST" in white with a black outline.
- **Item bar, slots 1-5:** shaker, tub, bottle, canister, vessel on the same slate tiles. Slot numbers in the top-left, gold/white counts (x17, x8, x81, x43, x2) in the bottom-right. **Slot 2 is held:** thick 3.5 px gold border, solid fill, a thin pale-gold bar at the top inside, and a short dark-gold lip so it looks pressed in.

## Builder notes (ours, not Gemini's)
- **UIGradient multiplies BackgroundColor3.** With a #232936 base, the gradient colours above come out much darker. Either set BackgroundColor3 to #FFFFFF and let the gradient carry the colours (recommended), or use a white-to-grey gradient on the coloured base.
- **The lip must be a sibling placed behind the tile, not a child.** In Sibling ZIndex mode a child always draws on top of its parent. Wrap the tile in a holder Frame: lip at ZIndex 1, tile at ZIndex 2.
- **GYM ARC UI kit rule:** build these as new kit components (Kit.HudTile / Kit.HudPill) in the kit style and reuse them. Do not hand-make one-off frames. Do a phone screenshot check next to the Store and Pump Shop screens.
- Roblox's own top-bar pill is a near-black capsule. Gemini still chose 12 px plaques so the game reads as its own. Check this on the phone screenshot. If it clashes, the fallback is a 14-16 px radius with the same stroke and lip.
