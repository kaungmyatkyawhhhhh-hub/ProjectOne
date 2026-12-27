# North Star as light only (27 Dec 2026)

Owner, second time: "Btw change north star aura, i already told u that the props look annoying". Before (26 Dec): "auras are just light and effects".

## Card
| Line (can be checked) | Today |
|---|---|
| 0 solid parts, 0 things on the floor | fails: star compass, wreath, bow, candies, dragon, ring, floor ring |
| Face, hair and clothes clear, front and back | fails: the wreath covers the back |
| A child names the shape at a glance from the game camera | fails from the front: almost invisible |
| Not the ABSOLUTE ZERO wings in gold, not the flat cards of 26 Dec | |
| Leaves the player's own view free (`cover.py`: far less than the ABSOLUTE ZERO wings, nothing in the free view above the head line) | not measured |
| Works small, big, lifting, and in the pictures of the shop | |
| Not slower than today | |

Stays: perks, name, sounds, who owns it. The gauntlets are gear and stay.

## Ideas (`test_run.luau`, only pictures already on Roblox)
- **rays:** a north star of long gold rays behind the shoulders, breathing and slowly turning, red and green tips.
- **tail:** one star high over the head, its light pours down behind the shoulders.
- **shower:** shooting stars fall slanted behind the player.

## Calm looks (owner, 27 Dec: "Another one, because the one rn will be annoying for the player")
He meant the ABSOLUTE ZERO wings; the same rule counts for North Star. Light that hugs the outline of each limb, drawn behind it, nothing on the head: `smallstar`, `stardust` (North Star), `coldfire`, `frozen` (ABSOLUTE ZERO). The big ones above stay only as a comparison.

## Measured in the player's own view (27 Dec, first Play, biggest body, standing, PC)
`cover.py`, free view = middle half above the head line. Empty against empty: 1.8 and 2.2%.
| Look | Free view covered | Whole picture |
|---|---|---|
| ABSOLUTE ZERO wings (rejected) | **16.4%** FAIL | 5.2% |
| North Star today | 2.2% (it hides the player's back instead) | 2.5% |
| coldfire / smallstar / stardust | 2.0 / 2.2 / 0.2% | 1.7 / 1.9 / 1.1% |

Limit: at most 5% of the free view. Not measured yet: `frozen`, walking, bench, 844x390.
Seen: the light licks lay flat like dashes (now upright), the wisps were too few. Round 2 looks `frost2`, `rim2` (ice; everything stops for a moment on a big rep) and `gold2`, `dust2` (gold; a star of light only on a big rep) are written, not run yet.
