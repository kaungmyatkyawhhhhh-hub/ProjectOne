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
The owner meant the ABSOLUTE ZERO wings; the same rule counts for North Star. Light that hugs the outline of each limb, drawn behind it, nothing on the head: `smallstar`, `stardust` (North Star), `coldfire`, `frozen` (ABSOLUTE ZERO). The big ones above stay only as a comparison.

## Measured in the player's own view (27 Dec, first Play, biggest body, standing, PC)
`cover.py`, free view = middle half above the head line. Empty against empty: 1.8 and 2.2%.
| Look | Free view covered | Whole picture |
|---|---|---|
| ABSOLUTE ZERO wings (rejected) | **16.4%** FAIL | 5.2% |
| North Star today | 2.2% (it hides the player's back instead) | 2.5% |
| coldfire / smallstar / stardust | 2.0 / 2.2 / 0.2% | 1.7 / 1.9 / 1.1% |

Limit: at most 5% of the free view.

## Round 2, all views (27 Dec, `final_looks.luau`: az, ns, whiteout)
| Look, own view | Free view | Whole picture |
|---|---|---|
| wings again | **18.7%** FAIL | 6.9% |
| North Star today | 0.4% (covers the player's back) | 6.5% |
| az standing, two Plays | 4.2 / 0.4% | 4.3 / 3.0% |
| ns standing / big rep | 4.3 / 4.5% | 4.1 / 4.7% |
| bench: today / az half strength / ns half strength | 11.4 / 9.1 / 10.1% | 5.3 / 2.8 / 4.3% |

On the bench the body itself is in the "free view", so that number says little there: judged by eye, face, bar and counters are clear. Speed: 39.5 (az), 43 (ns), 44.5 without. Works on the smallest and the biggest body.
Not tested: the phone layout, first person, another player's view.
**Two blind judges (trap pair found by both):** never in the way, but "a free starter glow", "muddy red and green", not worth a high price; the wings and today's star look more expensive. So: not good enough yet.

## Round 3, the ones shown to the owner (`final_looks.luau`: AZ, NS, WO = WHITEOUT)
ABSOLUTE ZERO = freezing mist that falls off shoulders and arms, deep blue, small ice lightning on the arms, a few ice glints. North Star = pure gold, slow, a few crisp stars at the edge of the body. Strong solid colour (LightEmission .35) under a thin bright core (LightEmission 1).
| Own view, biggest body | Free view (limit 5%) | Whole picture |
|---|---|---|
| az / ns standing | 0.2 / 0.2% | 2.7 / 2.8% |
| az big rep | 0.2% | 3.2% |
Seen in Play: standing, walking (stays on the body), big rep, bench at half strength, smallest and biggest body. Speed 40 (az) and 34.5 (ns) against 38 without, in Studio with other work running: too noisy to prove "free"; measure again when it is built. North Star's big rep was only seen before the white line was taken off.
**The white line round the body is the game's own** (`PlayerOutlineClient`, white at 75% strength while no muscle colour is reached). It was missing in the older pictures, there in the new ones, and both blind viewers named it as the main fault, so the pictures were taken again without it. When building: line off (or 80% clear) while an aura is worn.
Not tested: phone layout, first person, another player's view, middle body, other lying lifts.
**Two fresh blind viewers on the final pictures (both found the trap pair):** the wings are in the way, the new blue is not, but both still find the wings worth more and the blue "a free / cheap starter glow", "flat halo, no shape". North Star: both say today's star hides the player's back; from the front the new gold wins clearly with both; from behind one picks new, one picks today's, both narrowly. The gold may tire the eyes over an hour. So: calm is reached, "looks like 799" is NOT proven. Three rounds are used up; the owner decides on the pictures.

## Other auras with things in them (looked at in Play, nothing changed)
Elemental (rock and ice ring, floor light), Living Legend (gold ring, floor light), Blizzard (3 ice pieces, ring), Candy Cane (2 canes, 1 candy), Fairy Lights (4 bulbs), Golden (coins), Gemstone and Diamond Star (small cubes, ring). With the solid parts hidden, Elemental and Living Legend stay rich, only too bright behind the head.
