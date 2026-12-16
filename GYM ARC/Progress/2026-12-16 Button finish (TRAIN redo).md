# Button finish: TRAIN redo (16 Dec 2026, saved v4248)

Owner on the TRAIN button: "This looks so low effort and low quality" (a flat salmon slab with small black words).

## What changed (one lever, every button)
- New `Loadline.Finish(button, kind, home)` + `Loadline.FinishWords(label, spec)` in `Shared.UI.Loadline`.
- `Theme.SetButtonStyle` (LOADLINE lever): primary / secondary / disabled all go through it; `Loadline.SetButton` too. `Kit.Button` no longer thins the stroke on finished buttons.
- Layers (9-slice, own ZIndex steps under the content): lip, a 3-stop lit face, a painted sheen, a painted rim light, a thin tinted outline; the main CTA (attribute `MainCTA`, or a button named `GoTo`) gets a slow shine every ~3.4 s (off under reduced motion).
- Words: Montserrat ExtraBold, #FFF9F2, a dark tinted stroke of 6% of the text size (1-2 px).
- Press: face and words sink 2 px into the lip. Hover: the rim lights up.
- Layers are sized to the button's real edges (Kit.Button's 12 px side padding used to inset the slab: the old TRAIN slab was 50x33 inside a 74x40 button).
- The words are centred on the face, not on face + lip.

| kind | face (top / mid / bottom) | lip | outline | text stroke |
|---|---|---|---|---|
| primary (ember) | #FFA078 / #F17852 / #DC5030 | #A63B23 | #3A160B | #783823 |
| secondary (carbon) | #56616D / #3B444E / #292F36 | #171C21 | #0E1114 | #171C22 |
| disabled | #2A2F35 / #23272C / #1D2024 | #0E1012 | #07080A | none |

Art (group 33151111), source `Art/UIKit/button_16dec/make_button.py`: outline 140521866876023, rim 134564293617836, sheen 136523223708895. SliceScale 0.3 (corner cut ~8 px, outline ~1.8 px).

## Review (blind ChatGPT, phone shot, "a game I found")
| round | TRAIN | LATER | overall | main asks |
|---|---|---|---|---|
| 1 | 7.2 | 6.4 | 6.8 | muddy gradients, heavy outlines, oversized corner cut, heavy type |
| 2 | 8.1 | 7.7 | 7.9 | lighter text stroke, crisper top highlight, solid lip, livelier grey |
| 3 | 8.5 | 8.1 | 8.3 | words 4 px high (fixed), highlight could be a crisper 1.5 px line, 1 px bevel on LATER |

Target 8 met. Left for later: the crisper 1.5 px top line and the 1 px LATER bevel (both need a new rim PNG).

## Checks (Edit only, not play-tested)
- Phone 844x390 and PC: TRAIN, LATER, BUY with coin, CONTINUE, LOCKED, and "GO TO OVERHEAD TRICEP EXTENSION": every label fits (TextFits true), no clipping.
- Loadline, Theme, Kit compile. Backups: `ServerStorage.ButtonFinish_Before16Dec`.
- Owner to test: press feel on phone, the GoTo shine, hover on PC, every shop or window button.
