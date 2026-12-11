# Dragon v3 silhouette gates vs the Gemini v3 sheet (8 Dec 2026, worker north-star)
Sheet: `sheet/turnaround_v3_gemini_b.png` (Gemini, from turnaround_v2_peppermint + the v3 renders; 2nd pass slimmed the top view).
Tool: `python -I gate_iou.py gate/tris_v3.json gate/v3_gemini_b turnaround_v3_gemini_b.png` (fit by length).

| view | IoU | gate 0.85 |
|---|---|---|
| side (all) | 0.901 | PASS |
| side body | 0.923 | PASS |
| side head | 0.886 | PASS |
| side tail star | 0.733 | low (small part: 1072 px sheet-only) |
| top (all) | 0.618 | FAIL |
| top tail+body | 0.767 | FAIL (model ~20% narrower from above) |
| top head | 0.469 | FAIL (sheet's spines + whiskers fan far wider sideways) |

- First Gemini pass: top 0.534. It kept the old v2 fat top view (top width / side height 1.5, model 1.2), so the sheet disagreed with itself (skill step 1b). The 2nd pass is consistent (1.14-1.19).
- vs the old v2 sheet: side 0.666, top 0.457 (expected: v3 was slimmed on purpose).
- NOT fixed: widening the body / spreading the mane goes against the founder's v3 "slim body" call and needs a mesh rebuild + re-import. Founder decides which view wins.
