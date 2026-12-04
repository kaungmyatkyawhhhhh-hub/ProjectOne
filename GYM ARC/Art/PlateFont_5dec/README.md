# Plate font + plate fixes (5 Dec 2026)
Owner: "having to click 2 times ... is a bad idea", "the plates look rubber plastic ... not metal shiny", "theres no texts ... the weight", "a good font from chatgpt", "these plates position in the menu look random", "the forearm is too big", "the trainers menu look messy and overstimulating", "in leaderboard, u cant scroll and the players profile pics are not there".

- **Font:** ChatGPT sheet (`sheet_raw.png`, athletic jersey numbers, white-silver + navy outline) keyed + cut by `cut.py` into `glyph_0..9, L, B` (256 tall). Uploaded under the group (Myanmar Builders Club): 0 101802140170910, 1 112366536082960, 2 115057167916575, 3 138246169323361, 4 70566206295171, 5 136218534047189, 6 96929740951117, 7 114629230608409, 8 77516765127365 (was Reviewing at upload), 9 132151827130733, L 86138025195097, B 119229605052916. Module `Shared/UI/PlateFont`; also `PlateTiers.DigitIds` (3D plates).
- **Plates in the world:** painted STEEL (Metal material + 0.2 reflectance); the chrome variant went dark/stripy on colours (test: `metal_test_chrome_vs_steel.jpg`, top = chrome, bottom = steel). Every plate shows its weight stamped on the band (NumberFace Rim), inner plates too when their band shows.
- **Rack:** opens by itself on a plate machine, stays open while lifting (one tap = change plates), sorted light -> heavy, weights + total in the plate font.
- **Forearms:** look max 2 -> 1.5 (`Muscles.Look.MonsterG.Forearms`).
- **Trainers menu:** cards one dark face, stage = edge colour + small word, no pips, no moving effects (`TrainerTile`).
- **Leaderboard wall:** head pictures filled, 25 rows in a scrolling list (`WorldBoardsClient`).
![[after_rack_auto_open_bar_numbers.jpg]] ![[after_trainers_calm.jpg]] ![[after_leaderboard_heads_scroll.jpg]]
