# GYM ARC text look restyle (30 Nov 2026)

Owner: "in the revamping texts, it just revamped the text, not the fonts or anything or details" and "every texts in the game, theyre so ugly ... the big games never do ugly things" (the Frost Titan sign was his example).

Saved as place version **2275** (not published). Spec, art and review sheets: `GYM ARC/Art/TextPlates/` (`Text look spec (ChatGPT + Gemini, 30 Nov).md`, `after_round1..5_30nov.jpg`).

## Review scores (real uploads, 8-9 in-game captures per round, PC + phone 844x390)
| Round | ChatGPT (Titan / world signs / HUD / store / phone) | Gemini |
|---|---|---|
| 1 | 9.6 / 9.2 / 9.0 / 8.8 / - | 7.5 / 7.0 / 6.0 / 6.5 / - |
| 2 | 9.9 / 9.8 / 9.5 / 9.3 / 9.1 | 8.5 / 8.2 / 7.5 / 7.8 / 7.0 |
| 3 | 10 / 10 / 9.8 / 9.8 / 9.6 | 9.0 / 8.6 / 8.2 / 8.5 / 7.8 |
| 4 | 10 / 10 / 10 / 10 / 10 | 9.2 / 8.8 / 8.5 / 8.8 / 8.2 |
| 5 | 10 / 10 / 10 / 10 / 10 (final pass) | 9.4 / 9.0 / 8.8 / 9.1 / 8.5 |

**Not yet 10/10 from both.** ChatGPT passed everything. Gemini rises about half a point a round and each time asks for the small text 5 to 8% bigger. Its round 5 list: Titan purchase line +5%, Gem Mine lock plate second line +8%, toast second line 15 px, store grid prices 18 px, phone store names and prices +6%.

The two reviewers disagree on outlines (ChatGPT 5 to 5.5%, Gemini 8.5 to 9.5%). We hold 7% and told both.

## Every detail that changed
### One text system (kit, so it reaches every window)
- Fonts by role (`Shared.UI.UIFonts`): titles, buttons and hype words stay Montserrat Black Italic; numbers and prices are upright Montserrat ExtraBold; labels, tile words and tabs are upright Builder Sans ExtraBold.
- Outline (`Theme.StrokeFor`): 7% of the text height in ink #080C14, round joins (was 1 to 1.5 px). Small label outline 10% (min 1.3 px). Outline is nearly solid now (`Alpha.TextShadow` 0.05, was 0.55).
- Depth copy (`Theme.TextDepth`): a darker copy 8% under every display word 20 px and up (slate #39475B under white, bronze #82500D under gold). It follows the label's words, size, place, fade and visibility.
- Sizes: Title 34 (was 30), BigNumber 36, Value 26. The small roles stay (a +1 px bump overflowed tight pills in the Trainers window, so small text grows where it is used).
- Window titles: white to #CCD9E8 gradient with a depth copy (`Kit.Modal`).
- Tabs upright (`Kit.Tabs`).

### HUD
- Top bar pills (TopbarPlus, `TopBar.Style`): the kit's pill plate (lit top band, body, dark bottom lip, rim #3C5279), numbers 19 px with a dark outline. The POSING SHOW pill was see-through; it now keeps the plate.
- Side menu tile words 13 px (were 10).
- Toast (`Notify`): headline 20 / 19 px with an outline, second line 14 px, card up to 520 wide (the second line was cut with "..."), lit rim, a pop on arrival (0.94 to 1.025 to 1), in 0.16 s, out 0.16 s.
- Nameplates: upright Montserrat ExtraBold, outline 2.8 px.
- NEXT BOSS card (another task rebuilt it): label 12, objective 18, line 13.

### Store
- Window 760 x 330 (was 660 x 290), hero card 200 wide.
- Tile names 19 px (were 13), tile prices 17 px (were 12), hero price 21 px, hero description 14 px on up to 5 lines (the long STARTER PACK text is no longer cut), bottom links 15 px.

### World signs
- `ServerStorage._Builders.SignKit` (v2) on all 148 signs: plate art (face + rim PNGs, 9-sliced, tinted per area), title outline 6.5%, depth copy 8.5%, sub-lines upright Builder Sans ExtraBold with a 5.5% outline in a 26% taller box. Depth copies now copy the title's padding (SAUNA came out bigger than its title).
- Frost Titan sign: new taller mesh (thinner snow cap, shorter drips, no neon strip, two-tone gold), an ice panel face, FROST TITAN 100 px (outline 7, depth 9), LEGENDARY SKIN 40 px on a gold ribbon, candy cane + 750 at 70 px in a gold-rimmed pill, BUY AT THE CANDY CANE SHOP 48 px with outline and depth (`_Builders.TitanSignFace`).
- CHRISTMAS STRONGMAN banner: a ceiling lamp poked through the cloth; moved 3 studs behind it.
- Lock signs: both lines 18% bigger, upright top word; Gem Mine lock plate taller text with more line spacing.

## Checks
- Play test, PC and phone size (TestPhoneSize 844x390): HUD, toast, store, reward card, Trainers window, Titan sign near and far, Gem Mine sign, banner. Console clean.
- Not checked: every other window at phone size (only Store and Trainers were opened); the remaining billboards (machine signs, quest and rival tags, title tags) still have their old outline numbers.

## Found on the way (not mine to fix here, passed on)
- Phone: the MEGA GIFT LIFT "STARTS IN" card sits on top of the NEXT BOSS card (`MegaLiftClient`).
- The RUNWAY invite card draws over an open window (it covered the Store's tabs).
- The Frost Titan loading picture still shows the OLD sign (the picture was shot before the sign was rebuilt): it needs a reshoot.
- Reviewer notes for the height bar caption: 15% bigger and #E8EEF7.
