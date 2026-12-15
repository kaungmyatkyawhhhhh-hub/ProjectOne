---
tags: [gymarc, plates, textures]
created: 2026-12-15
---
# GYM ARC: plates in satin dark-grey rubber (v4034)

Owner note (via Replan): Silver's Gym plates are dark-dark grey, not pure black, with a matte-satin rubber finish, grainy roughness, lighter wear on the rim and lettering, and coloured plates deepened, not glossy.

Script: `Art/Plates/free/free_tex_satin.py` (derived from `free_tex.py`). Output: `Art/Plates/free/tex_satin/`. Meshes unchanged, no LOD. Only the colour and roughness maps of the 5 bumpers (45/35/25/10/100) changed; normal and metal maps unchanged. The steel 5 is unchanged.

| | Before | After |
|---|---|---|
| Rubber base | #212327 (33,35,39) | #2A2B2F; face measures RGB 38-43 |
| Rubber roughness | 0.82, faint variation | 0.74 mean, grain std 0.04 (crumb 0.30 + grain 0.16 + blot 0.12) |
| Rim / edge | +10% lighter, roughness -0.18 | +10% plus up to +18% blotchy wear; roughness -0.22 (the soft highlight) |
| Raised "GYM ARC" letters | flat #BFC3C8 | #BFC3C8 x (0.86 + crumb), so they read as worn |
| Colour code ring / label | code x0.85 (ring), x1 (label); ring roughness 0.6 | x0.72 / x0.8 (deeper); ring roughness 0.7 |

- **New image ids:**

  | Plate | Colour | Roughness |
  |---|---|---|
  | 45 | 129502842102609 | 127615106285752 |
  | 35 | 91154598424832 | 127027248799543 |
  | 25 | 86486306093709 | 109326186415519 |
  | 10 | 106592181689073 | 93314896208138 |
  | 100 | 125739736787627 | 88426550814720 |

- **Applied:** to 165 SurfaceAppearances across the game, including the templates. The old ids are in the `PreSatC` / `PreSatR` attributes for undo.
- **Checked:** Edit close-ups of a plate tree and a bench (`Screenshots/plates_satin_2026-12-15/`).
- **Not checked:** Play, phone, and outside review.
