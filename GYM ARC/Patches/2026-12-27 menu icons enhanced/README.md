# Enhanced menu pictures + four small fixes (27 Dec, session gym-arc-older-look)

The owner chose "2, enhanced" and with it the upload of the enhanced versions of exactly these 109 object pictures. Pictures: `Art/UIKit/look_a_26dec/ready_enh` (107 new; `aura` and `roll` are pure light and stay ours). How they were made: `look_a_26dec/enhance` (sheets, prompts, ChatGPT's pictures `enh_*.png`, `cut.py` / `cut2.py`, `contact.py`).

**All 107 uploaded on 27 Dec, one by one, all Approved, no warning** (ids: `look_a_26dec/ids_enh.json`; the old ones stay in `ids.json`).

**Not in the place yet.** To put it in (place v5124 or later, Edit, lock taken):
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
