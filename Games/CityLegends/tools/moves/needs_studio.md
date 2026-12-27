# Moving parts: what only Studio can answer (27 Dec 2026)

Made offline. The rows in `tools/cars/cut_moves.json` were measured in the files the game's meshes came from (`imports/doors`, `imports/new_cars`). Nothing here has run in the game yet.

## 0. Before
`python build/moves/moves_hooks.py` (one new hook in CarLamps: the headlamps of a pop-up car stay dark until the unit is up). Then sync `LampLife`, `CarMoves`, `CarMovesData`.

Load the tool as its header says (local server in `tools/cars`, port 8762), wait for `_G.CM.say()` = true between the calls.

## 1. The one call for the rows still open

```lua
_G.CM.near({ "lambrini_lp750", "lexis_lfa", "lexis_lfa_circuit", "audy_r8", "bentlee_contgt", "astin_dbx", "bentz_gls", "bnw_m3_e92" })
```

It changes nothing. Put `_G.CM.lines` into `build/moves_near.txt`.

| Car | Rows | Why open |
|---|---|---|
| lambrini_lp750 | StalkTurn | that part's source is not in the files |
| lexis_lfa, lexis_lfa_circuit | Wiper1, StalkWipe | same (the circuit car also PaddleL/R if they stay unfound) |
| audy_r8 | Wing | 1038 of 1886 faces: probably only the number is too high (doubles in the first model), WingStrut is checked with it |
| bentlee_contgt | Wing | fits in the files (140 of 140), not in the game |
| astin_dbx | StalkTurn | source not in the files |
| bentz_gls | PaddleL/R, StalkTurn, StalkWipe | source not in the files |
| bnw_m3_e92 | PaddleL/R | source not in the files |

## 2. Cars whose rows changed
`check` first (only counts). Where a car was cut already: `undo`, then `run`.

- **See it first:** mclaran_12c (rods go down with the struts), lambrini_countach (tray stays, lamp and glass come up), toyoka_ae86 (lamp, lens, all trim), audy_r8, bugotti_chiron_supersport and lexis_lfa (struts deeper).
- **The wiper had taken something else along** (demister vents, dashboard, a wing vent): toyoka_ae86, nisun_r34, ronin_cp9a, ronin_cp9a_champ, ronin_ct9a, pleiad_gdb, bentz_sls, bentz_sl65bs, mclaran_12c, ferrara_599, lambrini_sto. dearb_focus_rs: a leather patch on the brake pedal.
- **Found now:** bugotti_chiron, bugotti_chiron_pursport, bugotti_chiron_supersport, bugotti_veyron, bugotti_veyron_sport, bugotti_veyron_top, lambrini_huracan, lambrini_sterrato, lambrini_performante, lambrini_sto, lambrini_lp570, lambrini_lp670, lambrini_lp700, lambrini_lp750, lambrini_svj, lambrini_svj63, lambrini_revuelto, lambrini_urusp, nisun_r34, toyoka_supra_mk4, ronin_cz4a, pleiad_gc8, audy_r8, audy_r8_lw, bentz_sl65bs, bnw_330i_g20, bnw_m5_f90, bnw_m4_f82, ferrara_california.

## 3. Dropped: the game's car has no such piece
lambrini_lp640 and lambrini_lp670 (paddles, stalks), ferrara_458spider (paddles).
