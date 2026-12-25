# Skin cards and Trainers window, v4998 (25 Dec 2026, gui-modern)

On top of v4997. Saved, not published. FreshPlayer ON.

| What | Before (v4997) | Now |
|---|---|---|
| Inferno, Frostbite, Black Marble in the Shop | old pictures with bare legs | your own character in the skin, clothes on; the skin's round badge until it has loaded |
| Trainers window at 739 x 596 | X 20 px and panel 25 px off the screen | 17 px inside, all buttons on the screen |

**Changed scripts (4):** `Shared.UI.IconMenus.Shop`, `Shared.UI.GlowStore`, `Shared.UI.IconMenus.Dress`, `StarterPlayerScripts.StoreClient`. Only shop and window code.

**Checked in Play, temporary data:** 23 windows opened at 739 x 596 and on an emulated phone (667 x 375). X and buttons on screen, nothing jumps on opening (the Shop shifts 4 to 7 px once). No old picture left in the open menus, live copies go away when the Shop closes, no new errors.

**Not seen:** a real big PC screen. The emulation of 1366 x 768 mixes two sizes, so its numbers do not count. At that size the Trainers window does not grow, so the fix only puts it in the middle.

**Open, for the next update**
- Royal, Patina and Rose Gold still have the old pictures (short clothes, bare legs).
- Trainer Agency: the second row of trainers sticks out under the panel. The tiles are taller than the layout counts on.
- Emotes on the emulated phone: X 23 px over the edge (possibly the emulation, not checked further; my change does not touch that window).

Patch: `Patches/after Christmas/bought icon menus/patches/20_skin_cards.luau`.

Goal: cards show what players really get, Trainers fits the screen | Check: old pictures and X 20 px off before, both right now | Verified by: an independent checker on the pictures; onboarding re-checks | Buffer: 3 lines | 3D gate: no 3D made
