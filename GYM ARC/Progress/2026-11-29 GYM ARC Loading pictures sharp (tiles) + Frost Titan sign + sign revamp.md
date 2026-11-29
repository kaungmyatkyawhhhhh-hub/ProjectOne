# GYM ARC: loading pictures sharp (tiles), Frost Titan sign, and the whole sign revamp (29 Nov 2026)

Saved to Roblox as **version 2239** (Team Create). **Not published.**

## Loading screen pictures: sharp
- Every picture is a 3x3 rotation-only stitch (FOV 31.7 tiles into a 3200x1800 FOV-70 frame), graded warm, and cut into two 960x1080 tiles. They sit side by side in one holder; the crossfade, preload and order are unchanged, and the old one-id config still works.
- Scripts are in the scratch `lp/` folder: `stitch.py`, `grade.py`, `tiles.py`. The vault has the full 1920 images: `Assets/xmas_art/loading_titan_1920.png` and `loading_giftlift_1920.png`.
- Final ids (LoadingScreen LOOK.Art and Config/UI.LoadingArt):
  - Frost Titan: 110960756891376 / 110260012590110
  - Mega Gift Lift: 114124068004824 / 70407272538679 (FocusY 0.15 kept)
- The Frost Titan picture has the leg mist 15% lighter (ChatGPT).
- MenuClient does **not** use these pictures. The menu is a 3D flyover.

## Logo
- The logo is Christmas red (hue shift).
- The glow behind the logo is removed from both the loading screen and the menu (owner: "there is a red glow which makes it look worse").

## Frost Titan sign
- FROST TITAN / LEGENDARY SKIN (it is a skin, not an alter) / a 750 pill with the candy-cane icon on the left / "BUY AT THE CANDY CANE SHOP" in warm white, 25% bigger. See `Art/TitanSign/`.

## Sign revamp (owner: "all the signs are trash rn")
- ChatGPT and Gemini designed one sign system. `ServerStorage._Builders.SignKit` (copy in `Art/Signs/SignKit.luau`) restyled **148 signs in place**: themed panel and rim, Montserrat Heavy Italic titles with a gradient and ink stroke, Bold subtitles, and the same label names, so no script broke.
- Themes: xmas, standard, street (upright, plain), gem, members, vip, golden, hall, lock, strongman, pro.
- Realistic signs stay realistic: shop fronts, posters, plates, treadmill screens and leaderboard rows.
- Fixes after the reviews:
  - Mega Gift Lift: themed title and ribbon "LIFT FOR REWARDS".
  - Plate Forge tags: coin icon on the left, gold number, no "COINS". The icon hides when OWNED, and Standard shows OWNED in green. `PlateForgeClient` was edited to match.
  - Locks use one voice: "LOCKED / REACH ALTER 15", "LOCKED / REACH ALTER 8" and "REACH GROWTH SPURT 2". `AreaSignsClient` now writes "REACH GROWTH SPURT N" in caps.
  - Powerlifting is one colour.
  - 1V1 COURT / FIRST TO 5 WINS / GROWTH SPURT 4+.
  - Members Gym subtitle is bigger.
  - Leaderboard headers have a thicker stroke.
  - The Powerlifting yard lock has a big centred gold padlock.
  - Candy Cane Shop subtitle: "SPEND CANDY CANES HERE".
- Before and after sheets: `Art/Signs/signs_before_29nov.jpg` and `signs_after_29nov.jpg`.

## Reviews
- ChatGPT, round 7: **loading screen 10/10, sign system 10/10** ("Freeze the design").
- Gemini, round 5: loading screen 9.5, signs 8.5. Every fix it asked for went in except two:
  - A dark backdrop behind the menu logo. The owner asked for no glow, so it was skipped.
  - Un-stacking the vertical MEMBERS blade sign. Kept stacked, like a real blade sign.
- Gemini then hit its daily limit ("Resets Nov 30"), so it has **not yet re-scored** the fixed version.

## Checks
- Play on PC and phone (844x390):
  - Every slide shows and the hand-off to the menu works.
  - The menu has no logo glow.
  - The console has no errors.
  - Plate tags show the coin icon and OWNED at runtime.
- Pre-save done:
  - RestoreTemplates
  - FreshPlayer = true
  - the test attributes cleared
  - the ZZ_ objects removed (ZZ_SignSheet, ZZ_SignBackup)

## Open
- Gemini re-score after 30 Nov.
- The NPCs in Studio Edit mode don't show their in-game build. This is not fixed here; the Candy Cane shopkeeper only appears tiny at the left edge of the gift picture.
- ChatGPT's earlier note, not done: snow drips on the Titan sign mesh about 25% shorter.
