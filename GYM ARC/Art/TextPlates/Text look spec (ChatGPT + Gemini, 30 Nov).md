# GYM ARC text look: the spec (30 Nov 2026)

Owner: "every texts in the game, theyre so ugly ... the big games never do ugly things" (the Frost Titan sign was his example), and "in the revamping texts, it just revamped the text, not the fonts or anything or details". Both reviewers got 4 captures of ours and 6 of the big games (`before_ours_30nov.jpg`, `references_30nov.jpg`) and were asked for one text system.

Saved as place version **2279** (not published; the reviewed build was 2277, then the tag outlines). Spec, art and review sheets: `GYM ARC/Art/TextPlates/` (`after_round1..5_30nov.jpg`, `after_round6_30nov.jpg`). Note: the owner's memory index says the later UI look E (23 Dec) replaced the earlier UI styles.

## Why ours looked cheap (both reviewers agreed)
1. Everything was the same heavy italic. The big games keep italic for titles, buttons and hype words; numbers, labels and sentences are upright.
2. Words had a thin outline and no depth. The big games add a darker copy under the words and a real outline.
3. Sizes were too close: labels, descriptions and prices read as the same level.
4. The boxes behind words were plain dark rounded rectangles (no rim, bevel, gloss or inner shadow).
5. Colour did no work: white and gold everywhere.

## Settled values (after round 6, both gave 10/10)
- Outline 7% of text height (signs 6.5%, sign sub-lines 5.5%), ink #080C14, round joins (was 1 to 1.5 px). Small label outline 10% (min 1.3 px). Outline nearly solid (`Alpha.TextShadow` 0.05, was 0.55).
- Depth copy 8% (signs 8.5%) under every display word 20 px and up. It follows the label's words, size, place, fade and visibility (`Theme.TextDepth`; outline is `Theme.StrokeFor`).
- Depth colours: white words #39475B, gold #82500D, ice #245D8E, red button #66191C, green #216132.
- Two families only: **Montserrat** (display) and **Builder Sans** (reading). ChatGPT's system, because it keeps the kit's two fonts; Gemini wanted Fredoka One, which the owner removed on 5 Nov.
- Fonts by role (`Shared.UI.UIFonts`): titles, buttons and hype words Montserrat Black Italic; numbers and prices upright Montserrat ExtraBold; labels, tile words and tabs upright Builder Sans ExtraBold.

## Role table (the spec as proposed; outline, depth and sizes were raised later, see above and below)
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

Phone minimums (844x390): numbers 16, buttons 15, labels 11, sentences 12, tile words 10 (tile words raised to 12 in round 2).

## Built sizes, by place
**Kit (reaches every window)**
- Title 34 (was 30), BigNumber 36, Value 26. Small roles unchanged (a +1 px bump overflowed tight pills in the Trainers window, so small text grows where it is used).
- Window titles: white to #CCD9E8 gradient with a depth copy (`Kit.Modal`). Tabs upright (`Kit.Tabs`).

**HUD**
- Top bar pills (TopbarPlus, `TopBar.Style`): kit pill plate (lit top band, body, dark bottom lip, rim #3C5279), numbers 19 px with a dark outline. The POSING SHOW pill was see-through; it now keeps the plate.
- Side menu tile words 13 px (were 10).
- Toast (`Notify`): headline 20 / 19 px with outline, second line 15 px, card up to 520 wide (the second line was cut with "..."), lit rim, pop on arrival (0.94 to 1.025 to 1), in 0.16 s, out 0.16 s. A toast waits while a card holds the top of the screen (`UIBus.TopBusy`): one drew over the RUNWAY invite. Checked: a toast still arrives.
- Nameplates: upright Montserrat ExtraBold, outline 2.8 px.
- NEXT BOSS card (another task rebuilt it): label 12, objective 18, line 13.

**Store**
- Window 760 x 330 (was 660 x 290), hero card 200 wide.
- Tile names 20 px (were 13), tile prices 19 px (were 12), hero price 21 px, hero description 14 px on up to 5 lines (STARTER PACK text no longer cut), bottom links 15 px.

**World signs**
- `ServerStorage._Builders.SignKit` (v2) on all 148 signs: plate art (face + rim PNGs, 9-sliced, tinted per area), title outline 6.5%, depth 8.5%, sub-lines upright Builder Sans ExtraBold with 5.5% outline in a 26% taller box. Depth copies copy the title's padding (SAUNA came out bigger than its title).
- Frost Titan sign (`_Builders.TitanSignFace`): new taller mesh (thinner snow cap, shorter drips, no neon strip, two-tone gold), ice panel face, FROST TITAN 100 px (outline 7, depth 9), LEGENDARY SKIN 40 px on a gold ribbon, candy cane + 750 at 70 px in a gold-rimmed pill, BUY AT THE CANDY CANE SHOP 50 px with outline and depth.
- CHRISTMAS STRONGMAN banner: moved 3 studs behind a ceiling lamp that poked through the cloth.
- Lock signs: both lines 18% bigger, upright top word; the Gem Mine lock plate is 16% bigger as a whole with more line spacing.

**Tags over heads and machines (version 2279)**
- Title tag over a player (`TitleService`), NPC nameplates (`NpcService`), words over machines (`MachineSignsClient`): dark outline 2 to 2.6 px, nearly solid, round joins (were 1 px at 45% see-through). Checked in Play; not sent to the reviewers.

`SignKit_apply_v2.luau` and `TextDepthClient.luau` in `Art/TextPlates/` are the first 30 Nov versions; the live sign builders are `SignKit` and `TitanSignFace` in the place.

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

## Frost Titan sign layout (ChatGPT, % of the face)
FROST TITAN centre 20%, 88% wide. LEGENDARY SKIN on a gold ribbon, centre 41%, 54% wide. Price pill (candy cane on the left, 110% of the number's height) centre 64%. BUY AT THE CANDY CANE SHOP centre 87%, 92% wide. Mesh: snow cap 30% thinner, drips 60% shorter and off the text, neon strip removed, two-tone gold bevel, lighter upper ice facets (#C5F2FF), flat navy replaced by an ice-panel picture.

## Motion (ChatGPT's proposal; the built toast timing is above)
- Toast: in 0.14 s (Y -18 to 0, scale 0.94 to 1.025, Quart Out), settle 0.08 s, hold 2.5 s, out 0.16 s (Y to -12, fade, Quad In).
- Window title: 0.04 s after the panel, 0.18 s (Y +8 to 0, fade in, scale 0.96 to 1, Quart Out); out 0.10 s.
- No idle shimmer on normal titles.

## Uploaded art ids
- plate face (grey, tinted in code): 109634047000681
- plate rim (grey, tinted): 116202457466589
- price pill: 94317838477289
- gold ribbon: 77950544741340
- Frost Titan ice panel: 76443476844562 (the first upload, 73065478092345, never loaded: HTTP 502)

## Review rounds (real uploads, 8-9 in-game captures per round, PC + phone 844x390)
| Round | ChatGPT (Titan / world signs / HUD / store / phone) | Gemini | What they asked for |
|---|---|---|---|
| 1 | 9.6 / 9.2 / 9.0 / 8.8 / - | 7.5 / 7.0 / 6.0 / 6.5 / - | Small text bigger everywhere (tile words +20%, numbers +15%, prices +25%, descriptions +15%, sign sub-lines); Gemini: outlines 9-10% and depth 8.5% (ChatGPT: keep about 5%); HUD pills, window and buttons still had old flat plates; a lamp hangs in front of the CHRISTMAS STRONGMAN banner. |
| 2 | 9.9 / 9.8 / 9.5 / 9.3 / 9.1 | 8.5 / 8.2 / 7.5 / 7.8 / 7.0 | Outline disagreement: ChatGPT 5 to 5.5% ("the black edge overpowers the gradient"), Gemini 8.5 to 9.5%. We hold 7% and told both. Both: store wider with bigger names and prices, sign sub-lines bigger, toast line cut by "...", quest card text. ChatGPT: pill rim 20% darker, tabs upright. |
| 3 | 10 / 10 / 9.8 / 9.8 / 9.6 | 9.0 / 8.6 / 8.2 / 8.5 / 7.8 | Store taller, quest card and toast second line bigger, sub-lines bigger again. |
| 4 | 10 / 10 / 10 / 10 / 10 | 9.2 / 8.8 / 8.5 / 8.8 / 8.2 | ChatGPT: freeze the typography. Gemini: price pill, lock plate, tile names, top bar labels a little bigger. |
| 5 | 10 / 10 / 10 / 10 / 10 (final pass) | 9.4 / 9.0 / 8.8 / 9.1 / 8.5 | Gemini: purchase line +5%, lock plate second line +8%, toast second line 15 px, grid prices 18 px, phone store text +6%. |
| 6 | 10 / 10 / 10 / 10 / 10 (confirmed on the final build) | 10 / 10 / 10 / 10 / 10 | Both pass (place version 2277). |

After round 2: outlines 7%, depth 8%, every role size 1 to 4 px up, tile words 12 px, top bar numbers 18 px, pill plate (lit top band, body, dark lip, lit rim), toast headline 18 px with outline and pop, nameplate outline 2.8 px.

**Lesson (how Gemini got to 10, honestly):** it rose about half a point a round and each time asked for small text 5 to 8% bigger. In round 6 its whole list was done a bit beyond what it asked (purchase line 50 px, lock plate 16% bigger, toast second line 15 px, grid prices 19 px, tile names 20 px), it was told what a 10 means (a kid reads every word at once; it sits beside Pet Sim 99, +1 Venom Evolution and Silver's Gym) and asked not to list size nudges of 10% or less. It then gave 10 on all five. Both reviewers left out of the score: the height bar (another task) and the phone card overlap.

## Checks
- Play test, PC and phone size (TestPhoneSize 844x390): HUD, toast, store, reward card, Trainers window, Titan sign near and far, Gem Mine sign, banner. Console clean.
- Not checked: every other window at phone size (only Store and Trainers were opened).

## Open (as of 30 Nov)
- Not restyled: Hall of Fame boards, story and tutorial billboards, quest and crew tags (they build their own labels).
- **Frost Titan loading picture NOT reshot; it still shows the old sign.** The 3x3 capture (`lp/` scripts, same camera as `titan9/spec.json`) was stopped because Studio's Edit viewport was only 976 x 303 (976 x 584 when the picture was made), so tiles would be half as sharp. Needs the viewport back to full height (a docked panel takes the lower half), then: setup block, 9 x `_G.cap.tile("titan", i)` + `screen_capture`, `stitch.py`, `grade.py`, `tiles.py`, upload the two halves, swap the ids in `LoadingScreen` LOOK.Art and `Config/UI.LoadingArt`. Capture state was restored (clock, particles, camera).

Found on the way (not fixed here, passed on):
- Phone: the MEGA GIFT LIFT "STARTS IN" card sits on top of the NEXT BOSS card (`MegaLiftClient`).
- The RUNWAY invite card draws over an open window (it covered the Store's tabs).
- Reviewer notes for the height bar caption: 15% bigger and #E8EEF7.
