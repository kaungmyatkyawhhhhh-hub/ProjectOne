# Santa hat (GYM ARC) - prompts and notes, 2026-12-06

Gemini, owner's Chrome, chat "Santa Hat Turnaround".

## 1. Turnaround sheet -> santahat_turnaround.png
Create an image: a technical orthographic TURNAROUND design sheet of a cartoon SANTA HAT for a Roblox game, low-poly faceted paper-craft style: big flat triangle facets, flat shading, flat colours only, no textures. Parts: red cone crown (#C8202C, slightly darker facets allowed) built from 8-sided faceted rings, that flops over to one side and back with a soft bend, tapering to a point; a chunky white faceted fur brim ring (#F2EFE8) around the bottom; a white faceted low-poly pom-pom ball at the tip. The hat is tipped back about 15 degrees. Layout 1536x1024: TOP ROW the SIDE view (front of the hat facing right); BOTTOM LEFT the TOP view directly under it at the same scale; BOTTOM RIGHT the FRONT view. Each view labelled small (SIDE, TOP, FRONT). Flat solid MAGENTA #FF00FF background everywhere, orthographic, no perspective, no shadows, no head or mannequin, no other objects.

(Gemini drew 4 views: side, front, top, plus a second front. Output 1264x848, not 1536x1024.)

## 2. Exploded sheet -> santahat_exploded.png
Now create an image: a technical EXPLODED-VIEW diagram of this exact same santa hat, same low-poly faceted style and colours. Orthographic side view, the parts pulled apart vertically along the hat's axis with thin dashed alignment lines, each part labelled with a short name: POM-POM (white faceted ball), CROWN (red faceted cone with the bend and droop, open at the bottom), FUR BRIM (white chunky faceted ring). Flat solid MAGENTA #FF00FF background, no shadows, no perspective, 1536x1024.

Useful: the crown continues DOWN inside the brim (the build does the same: crown base is buried in the band, so no gap shows).

## 3. Build spec (text) -> build_spec.json ("gemini_raw")
No image this time, text only. From your two images above, write a numeric "3D Build Specification" for this santa hat as a JSON code block. It is worn on a Roblox R15 head (head box 1.2 x 1.2 x 1.2 studs). Origin = top centre of the head. Units = studs. Include: overall width/height/depth; for each part (fur_brim, crown, pom_pom): shape, sides/segment count, key dimensions (...), colour hex; the hat's back-tilt angle; a triangle budget under 1500; object count and build order.

Overrides (see build_spec.json "applied_by_build_script"): Gemini's brim inner radius 0.56 is smaller than the head, so 0.64 is used; tilt 12 deg instead of 15 (see report).

## Build
`build_santahat.py` (Blender 3.6, headless) -> SantaHat.glb, build_report.json, gate/*.png. Rebuild from the script, never hand-edit.

## Round 2 (coordinator, same day)
Clean 16-sided brim band (no jitter, 5 deg tilt, back bottom -0.53), crown = dome + separate 6-sided droop arm, pom at the arm tip.
Silhouette IoU vs the sheet (`iou_gate.py`, brim-width normalised): see gate/iou.json. The sheet's side, front and top views disagree on where the droop goes, so the arm hangs at 45 deg back/side and the top render is turned to point the droop right like the sheet's top view.
