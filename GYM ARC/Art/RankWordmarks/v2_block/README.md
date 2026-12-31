# Rank titles v2: flat block letters (1 Jan 2027, owner: "Use look 2")
20 titles, ChatGPT, one chat (/c/6b36c5ae-802c-83ee-a8a7-18fa5710a291). Raw sheets A (green), B (magenta), C (BLOODIRON + HOLLOW KING again, the first were too dark when small). Cut with `../cut.py`, check sheet `preview.png`.
Uploaded 1 Jan with Studio's upload_image, all approved. Ids and sizes: `ReplicatedStorage.Shared.UI.Wordmark`; list colours: `Config.LiftRanks`. Old set: `ServerStorage.RankTitles_Before1Jan`.
Traps: `ContentProvider:PreloadAsync` with id TEXT answered Failure for every picture (also ones on screen), so the drawn titles stayed hidden; pass ImageLabels. New titles have no ornaments, so over the head their height factor is 0.91, not 1.3.

## New names (1 Jan, owner: "reference names like small fry, big fry, and more" + "what about the secret ranks too")
SMALL FRY, BIG FRY, NOODLE ARMS, GYM RAT, GYM BRO, EGO LIFTER, MAD GAINS, ABSOLUTE UNIT, BUILT DIFFERENT, BAR BENDER, FINAL BOSS, WORLD BREAKER, LEVIATHAN, GYM GOD, GODSLAYER, THE UNKILLABLE; secret: NOT HUMAN, TOUCH GRASS, GOD MODE, HIM. Same chat, sheets D (green) + E (magenta), cuts in `out_names`, check sheet `preview_names.png`. Rank ids, totals and buffs unchanged. Old names: `ServerStorage.RankNames_Before1Jan`.
Trap: other scripts turned the plain letters back on behind the art; `Wordmark.hideText` now also sets MaxVisibleGraphemes 0.
