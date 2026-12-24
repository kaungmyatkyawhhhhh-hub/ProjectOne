---
tags: [gymarc, progress, ui, quality]
---
# No slop: what must be right before the publish (24 Dec 2026)

Owner, 24 Dec, after v4849 and the three looks: **"Make sure the game dont become slop too"**. Slop = looks cheap, mixed or careless; not "made with AI".
Seen by the coordinator in `refs_2026-12-24_icon_menus/v4849 PC.jpg` and `v4849 phone.jpg`. The new menus are clean and belong together. The danger is what is around them.

| # | Fault | Who | Before the publish |
|---|---|---|---|
| 1 | Two styles in one game: Pass, Trainers, Genes, Crew, Emotes (Poses), Settings, Physique and Home still look old, right behind the new More menu | menus | yes: same window, title band, tabs, X, cards, buttons |
| 2 | Christmas pages Prizes, Climb, Present, Saturday: new frame, old inside, tiny words, one nearly empty page | menus | yes |
| 3 | Saturday page says "Sat 12 Dec" on 24 December | menus | yes |
| 4 | Phone: the walk stick and the jump button lie over the open Xmas window (on day 19 and on Invite) | menus | yes, in every window |
| 5 | Walking screen: grey boost labels are the old style and stand on Noodle Ned's name and on the Top list | menus | yes |
| 6 | Premium Pack and Starter Pack have the same chest picture | menus | yes: another icon we already own |
| 7 | Mixed writing: "FROST TITAN skin!", "CHRISTMAS CROWN", small text in three sizes on one pack card | menus | yes: normal words, two sizes at most |
| 8 | Everything that is not a menu, in the first ten minutes: world, signs, NPCs, pop-ups, arrows, sounds, empty or doubled things | onboarding | look now, list, fix what is quick |

**Rule for all sessions:** one look in the whole game; finish it everywhere before starting another. Every window through `IconMenus.luau`. Nothing overlaps, no old dates, no placeholder, no word under 12 px on a phone, never the same picture for two different things that are for sale side by side.
The look stays 1 (bright cards, rays) for this update. The gym metal look (`Art/UIKit/pack_tricks_24dec/Three looks ...jpg`, number 3) is a change in that one file and can come later if the owner picks it.

## Number 8: everything that is not a menu (onboarding session, 24 Dec, v4849 played, v4853 saved)
Played on temporary data: a new player on the smallest phone (twice), a returning player on PC (after 8 Growth Spurts) and on the smallest phone (after 3). Not published, FreshPlayer still on. Pictures: `refs_2026-12-24_slop_check/`.

**Fixed in v4853** (each failed before and passes now; checked only by the session that made them, someone else still has to look)

| What was wrong | How bad | Before -> now | Script |
|---|---|---|---|
| Arm wrestling crashed at every GO: no "GO!", no start sound, no tension effect, clock stood on 0:00 the whole match (`arm wrestling clock before after.jpg`) | blocks | clock 0:00 all match, error in the log -> 0:15 down to 0:05, no error | SocialClient |
| Ghost on the Flat Bench: the bar went up and down alone with "Sam Sulky" over an empty bench (`ghost lift on the flat bench (before).jpg`). Happens to everyone whose next boss is Sam Sulky, on whatever machine he uses | ugly | bar moved 1.23 studs, name showing -> 0.00 over 5 counted reps, no name | StoryClient, MachineClient, OwnTagClient |
| Last tutorial step: a machine's TRAIN key lay on Noodle Ned's key; a tap put you on the machine | blocks | TRAIN on top -> only Ned's key (`ned key after.jpg`) | MachineKeyClient |
| GO TO button over the word TRAIN | ugly | overlapped -> apart | MachineKeyClient |
| "55 lb lifted! Press SPACE to leave to keep going." | ugly | -> "65 lb lifted! Tap STOP." | TutorialClient |
| Pose name lay over GO TO SHOP after a Growth Spurt | ugly | covered it -> above it (for 0.2 s it still starts on it) | PoseClient |
| Growth card: "46 reps: quest done" (not done yet) | small | -> "46 reps: quest prize" | SmallWin |

**Still open: menus session** (old look, missing in row 1)

| What | How bad | Quick? |
|---|---|---|
| Boss card before a fight (StoryCard): grey box, tiny words, for the biggest moment of the game (`boss card old look.jpg`) | ugly | with the shared window |
| Win card "Beat Sam Sulky" / "Beat Noodle Ned" (ArmResult) | ugly | same |
| Coach Dex's shop (PumpShop); "GROWTH SPURT: Train ..." window (SpurtNeeds), where the walk stick and jump button also show through | ugly | same |
| Trainer roll card and its bar: NEW! plate, 1 NEW plate, "TAP TO CONTINUE" beside ROLL AGAIN and CLOSE | ugly | same |
| Coach Dex's talking box in tours: old look, a whistle instead of his face; in the Daily tour it covers the title "Daily" (`daily tour box covers title.jpg`) | ugly | place it under the window |
| Orange GO TO / TRAIN bar in the tutorial | ugly | same buttons as the menus |
| Toasts ("GOLDEN PLATE", "New: Poses ...") lie over the coins, the EXP and the Growth card on a phone | ugly | yes |
| Gold name pill over Noodle Ned and Sam Sulky is drawn in code (owner's rule: never) | ugly | yes, plain outlined name |
| More menu for a new player: 6 cards + 1, lower half empty | small | yes |

**Still open: others**

| What | How bad | Who / quick? |
|---|---|---|
| Your trainer stands between the camera and you nearly everywhere and fills up to a third of the screen (`trainer in the gym white and in the way.jpg`). The owner said on 16 Dec: no see-through. So move his standing place, not the fade | ugly, all the time | needs one decision; then quick: walk in front or beside |
| Coach Lou is yellow GET PAID clothes on his card and in his film, but walks in the gym barefoot in a white top (`trainer card yellow.jpg`) | ugly | body-limbs; clothes = owner's taste, not touched |
| After Noodle Ned there is no arrow or line about what to do next for a minute | ugly | onboarding, not one line: after the publish or on the coordinator's yes |
| First step says TRAIN twice (key on the bench and bar below) | ugly | coordinator: it is the first tap of the game |
| Arm wrestling: the moving green TAP circle lies over the big red TAP! and over the fighters' faces | ugly | lifting / later |
| Growth Spurt film: counts to 5'1", card and top bar say 5'0.7"; the line under the title is tiny | small | later |
| "Beat Noodle Ned" says +250, you get 1,000 (750 is the tutorial prize, said nowhere) | small | yes, one line |
| Dark shadow spots with nobody on them on the title screen floor | small | later |
| Codes: "until 18 Dec" (SNOWDAY); update text "15 Dec", "5 Dec" | small | yes, old dates |
| Danny Dumbell is in the list of rivals but not in the gym; "LIKES 248/300" has no number behind it | small | later |

**Looked at and fine:** Items tour and Daily tour point at the right button and the taps work on the tilted menus (Daily tour waits for the second visit on purpose); Winter Yard; the bosses' bodies (feet, hands, heads) up close; Noodle Ned's fight; the whole fight with Sam Sulky; 461 checks of the Doctor pass (4 prompts, 1 hidden boss and 1 name distance reported: the boss is hidden on purpose, the others not looked into). 237 sign texts without typing mistakes.
**Not looked at:** a blizzard from start to end, respawn, sound by ear (this session cannot hear), the second fight and later bosses.
