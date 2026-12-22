# GUI look E: build sheet (APPROVED, LOCKED)

**Owner, 23 Dec, on the My Body screen: "Yes, use this".** This is the GYM ARC GUI style from now on. It replaces LOADLINE, IRON HOUSE and looks A to D. The walking, lifting and phone pictures were drawn after that yes, in the same style; the owner has not commented on them yet.

- Approved picture: `2026-12-23 GUI look E - My Body.jpg`
- Full set: `2026-12-23 GUI look E - full set, PC and phone.jpg`
- Exact sizes, colours, positions: `Art/UIKit/gui_22dec/glow/screens.py` (all phone screens, PC walking + lifting) and `gen.py` (PC My Body). PC 1220x745, phone 844x390. `E_*.png` = each screen at full size.
- Muscle pictures: `glow/m_*.png` (from the unfinished new body, r54_sculpt3). Icons: `Art/UIKit/gui_22dec/modern/icons/`. Keep all image ids in one table; both sets will be swapped later.

## The style
1. **Calm dark glass.** Panels #23262e to #101216, slightly see-through, thin border, soft top highlight, soft shadow.
2. **One soft glow colour per card.** Weak by default. Only the thing to do next glows strongly, one per screen.
3. **Colours:** chest #ff5a4a, legs #4aa3ff, back #a878ff, core #ffc23d, shoulders #ff8a3a, arms #3ddc97. Ember #ff8a3a is our brand glow. Green button = do this now. Red = close or stop.
4. **Nothing slanted.** Straight Montserrat Black, normal capitals (My Body, not MY BODY).
5. **Size order:** character, then numbers, then names, then the rest.
6. **Real 3D, lit.** Muscles and the character are shaded 3D, not flat drawings.
7. **Ours:** the glowing weight plate behind the character and the height ruler beside them.

Not allowed: sunbursts, slanted slabs, paper or tape, clay icons, white corner brackets, many bright cards at once.

## Building it
- My Body: the player's live avatar in a ViewportFrame, hair and clothes included, so the finished body appears by itself. No face or hands drawn by us.
- Glows are soft pre-made images, not many stacked frames. Check speed on a low phone.
- Text must fit: 999.9M coins, 1,000+ lb, 100%, 6'6", Shoulders.
- Phone touch targets at least 44 px, clear of thumb stick, jump and Roblox buttons.
- Keep the round 2 layout logic, button order and 16 fixes unless the picture shows otherwise.
- Motion: panels fade and rise a little (0.2 s), bars fill, numbers count up, plate glow breathes slowly, buttons press in. Reduce Motion: fade only.

## Scope and proof
My Body, walking and lifting first, behind an off switch, old GUI intact. Founder lock, vault backup, Play on temporary data. Real PC and phone screenshots of all three, no console errors. Do not publish. Other windows wait until the owner has seen the real screenshots.

## All windows (owner, 23 Dec, after seeing the real screenshots: "Yes, all windows")
This replaces "Other windows wait" above.
1. **First** finish the five fixes on My Body, walking and lifting (`2026-12-23 GUI look E v4690 rating (Claude).md`).
2. **One kit, no copies:** glass panel, card, green / ember / red button, tabs, close button, bar, dot, tile, title. Every window is made from it. It replaces the older kit pieces for new work.
3. **Order, most seen first:** Shop and Store; Items and Locker; Daily, Quests and Xmas; weight picker and plate list; growth spurt and rewards; trainers and aura rolls; boss and arm wrestle screens; ranks and leaderboards; settings, codes, crew; pop-ups, banners and prompts; loading and PLAY screen last.
4. **Each window has one star** in the middle or on top (your character, the item, the boss), one thing that glows strongly, and one clear next button. Prices and odds stay exactly as they are.
5. Batches of three or four windows. Every batch: PC + phone screenshots, long numbers and names, no console errors, then the coordinator rates it before the next batch.
6. Same off switch for everything, so players never see half old, half new.
