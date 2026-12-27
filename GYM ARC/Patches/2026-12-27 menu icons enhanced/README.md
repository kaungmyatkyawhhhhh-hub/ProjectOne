# Enhanced menu pictures + four small fixes (27 Dec, session gym-arc-older-look)

The owner chose "2, enhanced" and with it the upload of the enhanced versions of exactly these 109 object pictures. Pictures: `Art/UIKit/look_a_26dec/ready_enh` (107 new; `aura` and `roll` are pure light and stay ours). How they were made: `look_a_26dec/enhance` (sheets, prompts, ChatGPT's pictures `enh_*.png`, `cut.py` / `cut2.py`, `contact.py`).

**All 107 uploaded on 27 Dec, one by one, all Approved, no warning** (ids: `look_a_26dec/ids_enh.json`; the old ones stay in `ids.json`).

**IN THE PLACE since v5133 (27 Dec, saved, not published).** To put it in (place v5124 or later, Edit, lock taken):
1. Run `patch.luau` as it is: it must answer "all pieces fit". Then with `local WRITE = true` in the first line.
2. Play with FreshPlayer ON: `look_check.luau` as `ReplicatedStorage.Tools.LookCheckTemp`, `Run()`; look at the Starter Pack, the Auto Rep bundles and Settings on phone and PC. Take the module out before the save.
3. Way back: the old ids are the left sides in `patch.luau`.

| Small fix | Where |
|---|---|
| X3 no longer stands on the shaker's label | `ShopPages`, Starter Pack tiles |
| Auto Rep has its stopwatch in the bundles too | `ShopPages`, `wide` |
| 2X EXP is blue everywhere (the 30 minute tub was yellow) | picture `f_StarterBoost` |
| Settings: every row keeps its gold line icon (it was a mix of line and 3D icons) | `Dress`; **only seen in code, the screen has to be looked at in Play** |

Still yellow: the 30 minute tub held in the hand (3D model). With the look off nothing in the windows changes (50 screens x 7 sizes identical).

The patch was run offline on the exact text of v5124: every piece fits, 109 ids land right, the code equals the tested one. A fresh checker looked at all 109 twice before the upload (first list of drifted colours fixed: gold, Regular, Graveborn, Hollow King, Bloodiron, belt, Mass Gainer, Shake). Left, only seen enlarged: a thin pink line on the leaves of Leviathan and Unkillable, a dark red dot under the tree's star. The unreadable side numbers on the plates (45 LB) and the meal's tiny line are gone.

## In the place: v5133
Put in on top of v5129 (all old texts fitted). All 109 pictures load; looked at in Play on PC: main screen, Bag, Bars, Ranks, Shop (Best, Boosts, Packs), Daily (workout), More, Settings; in the 844x390 layout: main screen, Shop (Best, Packs), Ranks, Daily (workout), Settings. Not looked at by eye: Shop > Auras, Daily > Gifts, and Bag, Bars, Boosts and More in the phone layout (all their pictures load, no screenshot taken).

Fixed on the way (all only with `IconLookA` on, except the last two):
- **Settings:** half of the rows had coloured 3D art (bell, heart, bolt). Now `SettingsClient` has `rowIcon`: the gold line icon of the same name (`Config/UI.Icons`).
- **Candy cane over Boosts:** with 2 or 3 digits the cane hung 7 px left of its tile. Now cane and number share the middle of the tile (`AdventClient`, showCanes). Seen failing with 28 canes, then passing.
- **GO TRAIN button over the Ranks and Aura Roll windows** (new players): `ProgressClient`, one more condition: not while a window is open.
- **Check "christmas":** after the end of the North Star offer "no" is the pass; before it, the page must open.

FULL: 21 of 25 pass (hud, windows, christmas too). The other four:
- `place`: only my own test canes; removed, then PASS.
- `bosses`: Benny's name tag hidden for a moment after he is beaten; alone in the same place PASS.
- `apart`: two bosses on one spot don't part in the check's own run (Benny is always one of them; he stands on the upper floor, 13.6 high). By hand they part in 1 to 4 s, 6 of 6. Not touched, open.
- `roam`: 14 of 746 way points go through a machine (v5127: 9 of 636). Open, as before.

Once `firstmin` said "SquatRack: 0 reps in 22 s", then passed 3 times. Cause still not found.
