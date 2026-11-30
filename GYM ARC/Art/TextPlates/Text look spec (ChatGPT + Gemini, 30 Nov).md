# GYM ARC text look: the spec (30 Nov 2026)

Owner: "every texts in the game, theyre so ugly ... the big games never do ugly things". Both reviewers got 4 captures of ours and 6 of the big games (`before_ours_30nov.jpg`, `references_30nov.jpg`) and were asked for one text system.

## Why ours looked cheap (both agreed)
1. Everything is the same heavy italic. The big games keep italic for titles, buttons and hype words; numbers, labels and sentences are upright.
2. Words have a thin outline and no depth. The big games add a darker copy under the words and a real outline.
3. Sizes are too close: labels, descriptions and prices read as the same level.
4. The boxes behind words are plain dark rounded rectangles (no rim, bevel, gloss or inner shadow).
5. Colour does no work: white and gold everywhere.

## The system we use (ChatGPT's, because it keeps the kit's two fonts; Gemini wanted Fredoka One, which the owner removed on 5 Nov)
Two families only: **Montserrat** (display) and **Builder Sans** (reading).

| Role | Font | Italic | Size vs window title | Fill | Outline (% of text height) | Depth copy |
|---|---|---|---|---|---|---|
| Window title | Montserrat Black | yes | 100% (36 px at 1080p) | #FFFFFF to #CCD9E8 | 5%, #080C14 | 6%, #39475B |
| HUD number / currency | Montserrat ExtraBold | no | 67% | #FFF5BC to #FFB82E | 5% | 4%, #82500D |
| HUD label | Builder Sans Bold | no | 44% | #E1E7EF | 3% | none |
| Button label | Montserrat ExtraBold | yes | 67% | white | 5%, #16090A | 5% |
| Body sentence | Builder Sans Medium/Bold | no | 50% | #DFE5ED | 0 to 2% | none |
| Toast headline | Montserrat ExtraBold | yes | 72% | white | 5% | 5% |
| Tiny tile word | Builder Sans ExtraBold | no | 44% | #FFFFFF | 4% | none |
| Nameplate | Montserrat ExtraBold | no | 61% | #FFFFFF | 7% | 4% |
| World sign title | Montserrat Black | yes | 100% of the sign | theme gradient | 5% | 7% |
| World sign sub-line | Builder Sans ExtraBold | no | 48% | theme colour | 3% | none |
| Price | Montserrat ExtraBold | no | 78% | #FFF5BC to #FFB82E | 5%, #211504 | 5%, #82500D |

Depth colours: white words #39475B, gold #82500D, ice #245D8E, red button #66191C, green #216132. Phone minimums (844x390): numbers 16, buttons 15, labels 11, sentences 12, tile words 10.

## Plates behind words (drawn in SVG, `make_art.py`, uploaded as PNG, 9-sliced)
| Plate | Fill top to bottom | Corner | Rim | Bottom lip | Top gloss | Inner shadow |
|---|---|---|---|---|---|---|
| HUD pill | #384353, #303B49, #202936, #141B26 | 44% | 3%, #596678 | 6% | 15% at 12% | 5% at 30% |
| Window | #303A48, #293340, #202936, #171E29 | 2.5% | 0.6% | 1% | 2% at 8% | 1% at 30% |
| Red button | #FF8C79, #FF6055, #EA3434, #B41A27 | 22% | 4%, #62161E | 10% | 18% at 24% | 4% at 20% |
| Gold button | #FFF1A5, #FFDA64, #EAAF32, #B97C18 | 22% | 4%, #79501A | 10% | 18% at 24% | 4% at 20% |
| Price pill | #293241, #222A37, #151D29, #101620 | 38% | 3%, #B68A38 gold | 4% | 10% at 8% | 6% at 40% |
| World sign | #293B51, #202D43, #151F33, #10182A | 8% | 5%, themed | 6% | 8% at 10% | 4% at 35% |

Gold frames only on valuable things (prices, premium rewards, special places).

## Frost Titan sign (ChatGPT's layout, % of the face)
FROST TITAN centre 20%, 88% wide. LEGENDARY SKIN on a gold ribbon, centre 41%, 54% wide. Price pill (candy cane on the left, 110% of the number's height) centre 64%. BUY AT THE CANDY CANE SHOP centre 87%, 92% wide. Mesh: snow cap 30% thinner, drips 60% shorter and off the text, neon strip removed, two-tone gold bevel, lighter upper ice facets (#C5F2FF), the flat navy replaced by an ice-panel picture.

## Motion (ChatGPT)
- Toast: in 0.14 s (Y -18 to 0, scale 0.94 to 1.025, Quart Out), settle 0.08 s, hold 2.5 s, out 0.16 s (Y to -12, fade, Quad In).
- Window title: 0.04 s after the panel, 0.18 s (Y +8 to 0, fade in, scale 0.96 to 1, Quart Out); out 0.10 s.
- No idle shimmer on normal titles.

## Review rounds
| Round | ChatGPT (Titan sign / world signs / HUD / store) | Gemini (same order) | What they asked for |
|---|---|---|---|
| 1 | 9.6 / 9.2 / 9.0 / 8.8 | 7.5 / 7.0 / 6.0 / 6.5 | Small text bigger everywhere (tile words +20%, numbers +15%, prices +25%, descriptions +15%, sign sub-lines); Gemini: outlines 9-10% and depth 8.5% (ChatGPT: keep about 5%); the HUD pills, window and buttons still had the old flat plates; a lamp hangs in front of the CHRISTMAS STRONGMAN banner. |
| 2 (+ phone as a 5th score) | 9.9 / 9.8 / 9.5 / 9.3 / 9.1 | 8.5 / 8.2 / 7.5 / 7.8 / 7.0 | They disagree on outlines: ChatGPT wants 5 to 5.5% ("the black edge overpowers the gradient"), Gemini 8.5%. We hold 7%. Both: store wider with bigger names and prices, sign sub-lines bigger, toast line cut by "...", quest card text. ChatGPT: pill rim 20% darker, tabs upright. |
| 3 | 10 / 10 / 9.8 / 9.8 / 9.6 | 9.0 / 8.6 / 8.2 / 8.5 / 7.8 | Store taller, quest card and toast second line bigger, sub-lines bigger again. |
| 4 | 10 / 10 / 10 / 10 / 10 | 9.2 / 8.8 / 8.5 / 8.8 / 8.2 | ChatGPT: freeze the typography. Gemini: price pill, lock plate, tile names, top bar labels a little bigger. |
| 5 | 10 / 10 / 10 / 10 / 10 (final pass) | 9.4 / 9.0 / 8.8 / 9.1 / 8.5 | Gemini: purchase line +5%, lock plate second line +8%, toast second line 15 px, grid prices 18 px, phone store text +6%. |
| 6 | 10 / 10 / 10 / 10 / 10 | 10 / 10 / 10 / 10 / 10 | Both pass (`after_round6_30nov.jpg`, place version 2277). |

Settled values after round 6: outline 7% (signs 6.5%, sub-lines 5.5%), depth 8% (signs 8.5%), the role table above for fonts, and the sizes listed in `GYM ARC/Progress/2026-11-30 GYM ARC Text look restyle (fonts, outlines, depth, plates).md`. The live sign builders are `ServerStorage._Builders.SignKit` and `TitanSignFace` in the place; `SignKit_apply_v2.luau` and `TextDepthClient.luau` here are the first 30 Nov versions.

Round 2 answer: outlines 7% (signs 6.5%), depth 8% (signs 8.5%), every role size 1 to 4 px up, tile words 12 px, top bar numbers 18 px, pill plate (lit top band, body, dark lip, lit rim), toast headline 18 px with an outline and a small pop, nameplate outline 2.8 px.

## Uploaded art ids
- plate face (grey, tinted in code): 109634047000681
- plate rim (grey, tinted): 116202457466589
- price pill: 94317838477289
- gold ribbon: 77950544741340
- Frost Titan ice panel: 76443476844562 (the first upload, 73065478092345, never loaded: HTTP 502)
