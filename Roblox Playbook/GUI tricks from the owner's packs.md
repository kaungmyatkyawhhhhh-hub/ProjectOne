# GUI tricks from the owner's packs (24 Dec 2026)

Owner: "use tips from the GUI packs because theyre really good in GUIs". Measured in the pack files (3D UI Pack, CRATES GUI, MERCHANT GUI, anime gui pack). **Learn the tricks, keep each game's own colours. Never put pack files, scripts or pictures in a game or online.** Owner's pack page: `GYM ARC/Art/Bought packs/`.

| Trick | Numbers from the packs | Why it works |
|---|---|---|
| Black outline round every panel and button | 4 to 5 px | Every piece reads on any background |
| Black outline on text | 1.5 to 2.6 px in Roblox (`UIStroke`), thinner on small text | No box needed behind it |
| Light at the top, dark at the bottom | 3 colours, `UIGradient` turned 90, on every surface | Looks solid, not flat |
| One solid window | Title band in the game's colour, sticks out top left; X sticks out of the corner | One object, not floating cards |
| The product breaks out of its card | Car or item taller than the card | Depth, the eye goes there first |
| One big banner in a strong colour | About 40% of the window, cards below | You know what to look at |
| Rays behind the product, faint dots on the window, two light streaks on bands | 5 to 20% visible | Detail without clutter |
| Nearly square corners | 20 `UICorner` in 2,949 pieces (3D UI Pack) | Not the soft rounded AI card |
| Small tilted ribbon | 6 degrees, one per window | A little life |
| Icon big, its word over the bottom edge with an outline | HUD buttons | Bigger icon in the same space |
| Whole window tilts towards the mouse | at most 10 degrees sideways, 7 up or down; opens in 0.6 s | Feels 3D (idea: 3D UI Pack by SLICE, credit in the code) |

**Traps:** a ribbon must be true (no fake LIMITED or BEST VALUE). Outlines over about 1/6 of the letter height clog small words. Tilted windows: check that taps hit where things are drawn.
