# Wordmarks (4 Dec 2026): rank, rarity and evolution names as logo images

Owner: "the player rank font and trainer rarity+evo font too. like the one from other gym game rank where it has different fonts i think the font was made by chatgpt it was obvious". Each name is its own wordmark logo (unique lettering per name, the name's colour, thick dark outline, bevel + top highlight, all caps, exact spelling, no extra words). Ranks rise in drama from TINY (plain, wobbly) to GYM GOD (divine gold, halo, wings).

- Made in **ChatGPT**, one chat "Create Rank Logos Image" (https://chatgpt.com/c/6b121876-fe98-83ec-9def-0b52e65cc0dc), 5 sheets, one wordmark per row. Magenta key; green key for sheets with pink/purple art (ranks 2, rarity 2, evo).
- Captured with the overlay + zoom method (no downloads). Sheets: `sheet_ranks1_raw.png`, `sheet_ranks2_raw.png`, `sheet_rarity1_raw.png`, `sheet_rarity2_raw.png`, `sheet_evo_raw.png`.
- `cut.py`: keying = `../HudIcons/drawn/boost_4dec/cut.py` key() (border flood on the measured border colour, near-pure pockets, un-mix, despill; green sheets get a full green despill so glows turn gold/purple, not green). Rows = coverage gaps; where two rows touch, the band is split at its lowest-coverage line and small slivers cut there are dropped; every blob goes to the row nearest its centroid. Trim, 1 px defringe, scale to **128 px tall** (4 px padding), specks < 100 px dropped. WORLD BREAKER drops the gold top of GYM GOD's halo that touched its B.
- `preview.png`: each at 128 px on dark navy, and at 20 px tall on light grey and on dark navy (all read at 20 px; SECRET reads on dark thanks to its silver rim).

## Style block (in every prompt)
"a game-title LOGO made of stylised 3D lettering like a Roblox simulator game's rank names: chunky bold readable ALL CAPS letters, a thick dark outline (#14121A) around every letter and around the whole word, a bevel with a bright top highlight and a darker lower shade, the given hex colour as the main letter colour, each word with its OWN unique letter style and decoration as described. Kid-readable, EXACT spelling, no extra words, no subtitles, no numbers, no icons other than the decoration described, no background plate or banner behind the letters. Each wordmark on its own row, centred, rows well apart." Per-name decoration: TINY small wobbly rounded; ROOKIE sturdy blocks; GYM RAT slanted + speed streak; HEAVY HITTER wide impact slabs; POWERHOUSE lightning notches; JUGGERNAUT steel plates + rivets; BAR BENDER bent like a barbell with plates at the ends; GOLIATH huge carved stone; WORLD BREAKER cracked + shards; GYM GOD gold, halo, wings, tight glow; COMMON plain rounded; UNCOMMON leaf accents; RARE gem facets; LEGENDARY crown on the L + ornate serifs; EPIC sharp angled cuts; MYTHIC horns + dark red bevel; SECRET near-black with purple glint, silver rim, shadow wisps; CELESTIAL gold with a starry lower half + small stars; BASE plain grey; IRON-BORN forged iron + rivets; BEAST-MODE claw marks + flames; COLOSSUS cracked titan sandstone; LIMITLESS cosmic nebula fill + energy edge.

## Assets (group 33151111, display names `GA_wm_<key>`)
| key | rbxassetid | w x h |
|---|---|---|
| rank_tiny | 124934876662151 | 328 x 128 |
| rank_rookie | 75147096040376 | 523 x 128 |
| rank_gym_rat | 81564667000895 | 686 x 128 |
| rank_heavy_hitter | 86363093738521 | 908 x 128 |
| rank_powerhouse | 113260225959199 | 924 x 128 |
| rank_juggernaut | 86796581647531 | 694 x 128 |
| rank_bar_bender | 132288201002554 | 680 x 128 |
| rank_goliath | 121234905558230 | 602 x 128 |
| rank_world_breaker | 129366394640936 | 948 x 128 |
| rank_gym_god | 108907156158076 | 612 x 128 |
| rarity_common | 134505960550598 | 590 x 128 |
| rarity_uncommon | 115613796634097 | 584 x 128 |
| rarity_rare | 138190750162835 | 425 x 128 |
| rarity_epic | 90002660527662 | 361 x 128 |
| rarity_legendary | 85448317811973 | 528 x 128 |
| rarity_mythic | 137509754175581 | 443 x 128 |
| rarity_secret | 108855520694779 | 575 x 128 |
| rarity_celestial | 70993510747072 | 586 x 128 |
| evo_base | 81169986437282 | 377 x 128 |
| evo_iron_born | 119203294760737 | 705 x 128 |
| evo_beast_mode | 73502422040153 | 602 x 128 |
| evo_colossus | 138508618170862 | 687 x 128 |
| evo_limitless | 137592733043641 | 786 x 128 |

All 23 Approved (4 Dec). Use as ImageLabels with ScaleType Fit and the width/height ratio above (height 128).
