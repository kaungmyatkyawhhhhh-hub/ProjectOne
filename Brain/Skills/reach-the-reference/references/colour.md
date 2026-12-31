# Colour, light and value: where the eye goes (GYM ARC)

## What the sources say (read, linked)
- Pixar plans hues for every scene in a colour script, so each scene fits the story; Danielle Feinberg: WALL-E's opening is tan and orange with no green, so the first plant hits hard. A colourist in the same piece: colour works best without drawing attention to itself. [TED Ideas](https://www.ted.com/ideas/how-color-helps-a-movie-tell-its-story/)
- *Up*'s colour script: saturated while Ellie is there, colour drains after, returns later. [SlashFilm](https://www.slashfilm.com/cool-stuff-lou-romanos-color-script-for-pixars-up)
- Games: eyes go to differences in colour, shape, light and movement; light the way and the points of interest; keep one colour for usable things; landmarks and collectible trails guide. [Unity](https://unity.com/blog/level-design-basics)
- Roblox: global plus local lights to make points of interest (seen as a search summary only). [Creator Hub](https://create.roblox.com/docs/tutorials/use-case-tutorials/lighting/enhance-indoor-environments)
- Contrast 3:1 for meaningful icons and parts; colour alone is not enough. [W3C](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast). Text 4.5:1, large 3:1. [W3C](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html) (search summary)
- Computer "attention maps" compare each spot with its surroundings in brightness, colour and line direction. [Itti, Koch, Niebur 1998](https://sites.krieger.jhu.edu/cns/files/2021/08/Itti_etal98.pdf) (search summary)

**Not read:** Pixar in a Box (Khan Academy blocks fetching), the Eggleston and Calahan interviews (403). Nothing here is quoted from them. The numbers in the rules are **mine**, set on our pictures, not Pixar's.

## Ten rules
| # | Rule | Check |
|---|------|-------|
| 1 | Name ONE thing to see first on each screen. | In the tool's top 3, and first you see at half size. |
| 2 | Value or strength first: it differs from its surroundings by 25 L* or by 30 chroma. | Tool's "box brightness" line; grey panel. |
| 3 | Walking screen: strong colour (chroma over 40) on at most 10% of it. Today 4 to 9%. | Tool's "strong colour" line. |
| 4 | One colour, one meaning: green = go, red = stop/close, gold = our brand/premium, plate colour = weight. | List every green and red thing on the screen. |
| 5 | Never colour alone: a state also changes shape, text, icon or value. | Grey panel: can you still tell? |
| 6 | Text 4.5:1; big text and icons 3:1, against the worst part behind them. | Contrast checker on two picked pixels. |
| 7 | For a payoff, quiet the rest (dim, less colour), then release the colour. | Before/after frames: the background gets darker or greyer. |
| 8 | Light marks the way: the destination is the brightest mid-size patch ahead. | Blurred panel from the spawn. |
| 9 | One moving or pulsing thing calls at a time. | Watch 3 seconds, count: at most 1. |
| 10 | One "go here / new" marker, the same everywhere. | Count markers in the shot: at most 1. |

## The 8 most useful changes (my judgment from the pictures; nothing tried in the game)
1. **Map, goal marker** ("BEAT SAM SULKY", phone): thin yellow letters on a faint plate among snow and white-text boards; 18 L* from surroundings, peak 0.37. Give it a solid gold plate with dark text, a bit bigger, no snow drawn over it.
2. **UI, new player's first screen:** two TRAIN controls, the E picture sits on the player's face, plus a "Mid Chest" diamond. Keep the green button (tool rank 1) and drop or move the other two. Check on a real phone: this shot has a mouse cursor.
3. **Map, way from spawn:** warm, dim-to-bright floor light (or the existing brass line) ending at the current goal; a lit pool there. Tone down the pale door threshold, which pulls the eye at spawn. Keep the 15 Dec lighting overall; local accents only.
4. **Map, boards at spawn** (Community Goal, LIVE, Christmas): lower their white to light grey so they stop competing with the marker.
5. **UI, lifting faces:** four saturated faces, one green ("go") and one red ("stop"). Full colour on the chosen one only; the others muted. LIFT! stays the only bright green.
6. **UI, windows:** the gold title bar is the strongest spot in Items; USE! comes behind it. Make the title bar about 15% darker, keep the gold rim. The Shop VIP card already passes (rank 1): leave it.
7. **VFX, new best / growth:** for 0.6 s lower Brightness and Saturation with a ColorCorrectionEffect (cheap), then a gold-white burst. Keep idle auras and sparkles clearly dimmer than that burst.
8. **Map, "!" and NEW markers:** several small yellow "!" at once, and NEW scores 0.26. Show only the next one, larger, with a dark outline.

## The tool
`python attention_check.py shot.png --box x0,y0,x1,y1` (Pillow + numpy). Writes original, grey, blurred and attention panels; marks the top 3; PASS/FAIL (exit 1 on FAIL). `--no-centre` turns the centre bias off.

**How far to trust it** (7 runs, sheets in `tests/`, looked at by me):
| picture, "should be seen first" | tool | my eye |
|---|---|---|
| Shop, VIP card | PASS 1 | agree |
| New player, green TRAIN | PASS 1 | agree |
| Phone, goal marker | FAIL | agree |
| PC walking (older HUD), quest card | FAIL | agree |
| Map, NEW marker | FAIL | agree |
| Items, USE! | FAIL | half: it is easy to see, though the title bar is stronger |
| Lifting, LIFT! | FAIL | **disagree**: it is plain to see |

It favours big bright shapes (bodies, plates) and under-rates small sharp buttons and text. Use it as a warning light for markers and layouts; for buttons use the "box brightness" line and your eyes. It knows no faces, words or motion, and was not checked against real players.

## Second study, 31 Dec 2026 (page summaries read by a fetch tool, check wording before quoting)
- **Quiet stage, few strong colours:** Ratatouille's Paris and kitchen stay muted so food, skin and copper stand out. [Harley Jessup](https://animationartconservation.com/ratatouille.html)
- **Light the subject, let the rest fall back:** [Science Behind Pixar](https://sciencebehindpixar.org/pipeline/lighting)
- **One colour, one meaning:** green is kept for WALL-E's plant. [Ralph Eggleston](https://www.animationartconservation.com/design-with-a-purpose,-an-interview-with-ralph-eggleston.html)
- **Pockets of light, the rest near silhouette:** Coco. [CGW](https://www.cgw.com/Press-Center/In-Focus/2018/A-Night-to-Remember-Coco.aspx)
- Still not read: Calahan's course chapter, Pixar in a Box.

**What worked in GYM ARC (v5490):** mute competitors before adding anything. One NEW tag at a time (was 4) and a room that goes grey before the growth spurt, then gets its colour back. Two blind checkers: both preferred the tip screen, both found the street calmer; dimming a glowing floor line and two boards alone was hardly noticed. So: fix how many things call, before how bright they are.
