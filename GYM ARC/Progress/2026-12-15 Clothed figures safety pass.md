---
tags: [gymarc, safety, ui-art]
---
# Clothed figures safety pass (15 Dec 2026, saved v4106)

Why: the owner's account was warned for "sexual content". Rule: every person in UI art wears a tee or tank + shorts (or is replaced by a no-person icon).

## Scan
All 699 image ids in StarterGui, ReplicatedStorage and StarterPlayer (ImageLabel/ImageButton props + every `rbxassetid://` in scripts) were checked on contact sheets, with close-ups of every figure.
- **OK (clothed):** the 2X EXP card and every dark-haired avatar art (black tee/tank + shorts: store, VIP, trainers slots, Advent, Christmas, auras), the clothed portraits (#316-320, 637-640), trainer arts for Solar/Apollo/Titan/Heracles (white tops), Steel coach, gingerbread, ice/red/gold statue items.
- **Flagged and replaced (17):**

| what | old id | new id |
|---|---|---|
| ShowOff FrontDoubleBiceps | 73774194943594 | 128971404732916 |
| ShowOff FrontLatSpread | 105035812402198 | 90693600859378 |
| ShowOff SideChest | 103720897496233 | 76451443833845 |
| ShowOff AbsAndThigh | 120804830664786 | 95179502675477 |
| ShowOff MostMuscular | 125257294171837 | 103454471886372 |
| ShowOff BackDoubleBiceps | 116446819897442 | 71358706399693 |
| ShowOff HighFive | 126077445555039 | 135067519427712 |
| ShowOff VictoryWave | 118243993332945 | 136500907944196 |
| RunCards lopsided_legend | 101098604596337 | 128971404732916 (avatar front double biceps; v4108) |
| Trainer AtlasCoach (Duke Ironside) icon / art | 119463367552625 / 79742447995436 | 119455883656665 / 114156353961913 |
| Trainer AeonCoach (marble) icon / art | 78669611530685 / 80184899472119 | 121933038272898 / 133619871554047 |
| Trainer SolarCoach icon (= crop of its clothed art) | 73488322971985 | 87141728960019 |
| Trainer GEApollo icon | 127564526703547 | 138267833661092 |
| Trainer HFTitan icon | 89376505020209 | 109275996293378 |
| Trainer HFHeracles icon | 107199700066262 | 97333331340903 |

All in group 33151111, moderation Approved (Solar and Titan icons were "Reviewing" at upload, both load in Studio). Swapped by gsub in Config.ShowOff / Trainers / RunCards (+ ServerStorage copies and backups, and a FutureWorlds GoldenEra photo-wall ImageLabel). 0 old ids left in the place.

## Owner correction (same day)
First try re-dressed the old flat cartoon pose icons (blank-face tan figure in a tick ring) in a charcoal tee. Owner: "never use these icons again, theyre very ugly and doesnt fit our game". That style is banned; the pose icons are now our real avatar render (black tee + shorts, coloured energy glow) like the 2X EXP / aura cards. Rejected sheet kept in `Art/ClothedFix_15dec/rejected/`.

Files: `GYM ARC/Art/ClothedFix_15dec/` (orig, sheets, out). Made in ChatGPT (image edit with the old image or avatar renders attached). Not Play-tested; owner should check the Show Off emote wheel, Trainers and the Golden Era photo wall.

## Second correction (v4108)
The first replacement for the lopsided run card (84383998158699, two cream arms in a gold tick ring) got "i told u to never use these type of icons ever". The whole tick-ring glyph family is banned. Swapped to the avatar double-biceps art; 84383998158699 is unused (art in `rejected/`). Run Cards were removed in v4105, so the other ~25 per-card ring icons in Config.RunCards (ids #471-491 of the scan) are not shown in the live game; they stay in the dead config only. The muscle-group emblems (Art.Types, #466-470) are still used by StatsClient tiles: they're a similar look, so the owner may want them redone.
