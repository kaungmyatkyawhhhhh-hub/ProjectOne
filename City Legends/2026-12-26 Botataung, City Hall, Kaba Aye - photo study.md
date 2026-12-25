# Botataung, City Hall, Kaba Aye: photo study (26 Dec 2026)

Three scripts came out of this, in `Games/CityLegends/tools/yangon/`: `BotataungYard.luau`, `CityHallPaint.luau`, `KabaAyeGold.luau`. Each has an undo. **All three were run in Studio on 26 Dec** and looked at in Play (not published yet); Kaba Aye also got its stone plaza (`KabaAyePlaza.luau`). Photos are linked, not copied (they belong to other people).

Scale: **1 m = 3 studs** (`geo.py`, `YANGON_SCALE=1to1`), not 3.571.

## Sources
| What | Date | Link |
|---|---|---|
| Satellite of all three places (Esri / Vantor, 0.34 m) | 8 Feb 2026 (Shwedagon 11 Feb) | [Esri World Imagery](https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer) |
| Botataung court, walks, tiles, lamp | posted 29 Jun 2026 (post 147543804) | [Trip.com](https://www.trip.com/moments/detail/botataung-2186856-137586982) |
| Botataung stupa and halls | 17 Nov 2016, 13 May 2018 | [Commons](https://commons.wikimedia.org/wiki/Category:Botahtaung_pagoda) |
| City Hall, sharpest colours | 22 Jan 2020 | Commons, `02f-Yangon City Hall (NgnL)-09793.jpg` |
| City Hall today | 13 Mar 2026 | [Eleven Media](https://elevenmyanmar.com/news/thingyan-pavilion-being-built-in-front-of-yangon-city-hall-for-2026-thingyan-festival) |
| City Hall today | posted 30 Jun 2026 (post 147553996) | [Trip.com](https://www.trip.com/moments/theme/poi-yangon-city-hall-10354633-comprehensive-guides-993136/) |
| City Hall repainted lilac in 2011 | text | [yangongui.de](https://www.yangongui.de/?p=50982) |
| Kaba Aye | 14 Mar 2015, 13:03 | [Commons](https://commons.wikimedia.org/wiki/File:Kaba_Aye_Paya_2.JPG) |
| Kaba Aye plaza | no date | [yangongui.de](https://www.yangongui.de/?p=50406) |

A post date is not proof of the day the photo was taken.

## Botataung
**Seen:** the middle of the compound really is mostly tiled, but the tiles are light grey-white with thin dark lines, not snow white. Round the court stand long walks with faded maroon sheet roofs on thin grey posts. A big tree stands south-west of the stupa, a dense grove fills the south-east, and clipped round trees line Strand Road.

**Measured** (satellite, about 1 m exact): the six walks, the single trees, the dark lines, the outlines of the halls (kept in `M.HALLS`).

**Guessed:** the ground under the halls (bare concrete) and under the grove (earth), the place of each tree inside the grove, the four lamp places (the lamp type is in a photo). Posts stand every 7 to 9 m; the real ones are closer together.

**Not built, because no dated photo shows the walls:** all the halls, the marble arch pavilion's sides. The June 2026 photo also shows seats and a table under the middle walk: too unclear to copy, not added.

**Wrong in the model, not touched:** the real pond has a roofed bridge through its middle and a roof on its south side; ours has walks on the north and west. Ours also has a square fence 41 m wide that the 2026 satellite does not show. The stupa stands about 1.6 m too far west.

## City Hall
The first finding was partly wrong. In every photo since April 2018 the walls are **white**, the carving is **light grey**, the tiers are **white with grey crests**. No gold and no blue-green trim. The blue-green is the **metal roof** (pale sea-green). Lilac was the 2011 paint; cream comes from the night lamps.

Paint = photo colour divided by the sunlit wall beside it, times white masonry paint (232,232,228: an assumption).

| Part | Was | Now |
|---|---|---|
| Wall, Block, Drum | 238,230,212 | 232,232,228 |
| Trim, BlockBand | 218,206,182 | 214,215,210 |
| Eave | 70,120,84 | 226,226,222 |
| Roof, RoofCore, RoofHip | 132,104,156 | 198,206,207 |
| Horn | 232,180,70 | 184,191,192 |
| Spire | 232,180,70 | 192,198,200 |
| SpireRod, SpireBud (guess) | 232,180,70 | 146,152,154 |
| Visual.SLB (main roof, less exact) | 168,164,156 | 174,196,184 |

Still missing: the carved panels, the arched lattices, the crest rows.

## Gold
Red/green and blue/green, in linear light, balanced on the white beside the gold:

| | red/green | blue/green |
|---|---|---|
| Real: Kaba Aye, Shwedagon, Botataung (satellite Feb 2026, middle tones) | 1.31 to 1.35 | 0.48 to 0.51 |
| Real: Kaba Aye 2015 photo, bell | 1.31 to 1.42 | 0.50 to 0.55 |
| Game at 13:00: Kaba Aye | 1.37 | 0.41 |
| Game at 13:00: Botataung | 1.35 | 0.39 |

- The three real stupas have **the same gold**.
- At noon our hue is right, only **too strong a yellow**. It looks orange in the late-afternoon picture of 24 Nov: that is mostly the game's warm light.
- New tints: Kaba Aye bell 196,202,255, its trims 212,206,255 (both were 226,222,245, Metal + YgnGoldLeaf). Shwedagon's main stupa the same as the bell. Botataung 255,190,104 (was 255,187,84, plain Metal).
- The change is small. A tint moves the leaf picture's red/green by about 60% and its blue/green by about 30% (from the two test pictures of 16 Nov; the older note says "barely"). For a bigger change the leaf picture needs more blue: about 212,175,102 instead of 212,175,92.
- No dated ground photo of Kaba Aye from 2024 to 2026 was found. The 2026 satellite shows its plaza as white tiles with green-roofed walks; ours is dark grey.
