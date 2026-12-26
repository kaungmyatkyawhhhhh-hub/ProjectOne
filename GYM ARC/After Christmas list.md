---
tags: [gymarc, todo]
started: 2026-12-24
---
# GYM ARC: after Christmas list

Small things set aside for after the Christmas update. One line each: what, why, where. Any session may add its own.

> **25 Dec, owner: "do all those before publish".** This list now goes in before the publish, in the order of [[2026-12-25 Everything before the publish]].

## FIRST SMALL UPDATE (coordinator, 24 Dec; starts when the owner says "published")
0. **FreshPlayer back ON and saved, before anybody presses Play.** Until then a Play writes real saves. Onboarding does it.
1. **Frost Titan keeps his ice after a respawn** (vfx-lead): `Patches/after Christmas/frost titan respawn/`. Tested offline only; then onboarding's five respawns in Play. He is the Christmas skin, so this goes first.
2. **Whatever the owner's phone check or the first players show.** A blocker goes before 1.
3. **Menus with the owner's bought icons** (menus): **MOVED INTO THE CHRISTMAS VERSION, 24 Dec (owner: "get it in the game, i dont want one at a time"): all screens and the tilt together, before the publish.** Older plan: **owner's yes 24 Dec 13:33 PC clock ("Yes, build it")** to `Art/UIKit/icons_24dec/`. Prepared offline now in `Patches/after Christmas/bought icon menus/`; Studio and uploads only after the publish and with FreshPlayer back on. One switch per screen, walking screen last. With the real 3D tilt from the owner's recording (13:34, "its like this right? the 3d effect"), own switch `Tilt3D`, smaller on phones.
4. **Body v19, all 25 stages** (body-limbs, offline): **the owner approved the look on 25 Dec ("Looks right", to the now/new sheet of the three fixes)**. Files and steps: `Art/BodyAI/r54_sculpt3/v19/ladder/`, README "For the game, later". Not in the game and not tested in Studio. Still needs, each with the owner's own yes: (a) the upload of the body meshes (no body goes up from any account until then: the account was warned), (b) a Studio test on test rigs, (c) the swap.

One change at a time, one Studio order in the Founder lock, onboarding checks each one before the owner publishes it.

## Bodies, clothes and skins (body-limbs)
- **New bodies, size 25 from the side:** the upper arm still reads as one big ball in the gym's light (coordinator, 25 Dec, from the in-game pictures). Needs a deeper groove between biceps and triceps on the big sizes: new shapes, so the owner's yes for the look and for an upload. No shape changes before the Christmas publish.
- **New bodies, wrist seam:** shows at normal picture size on 20 and 25 (coordinator, 25 Dec). The hand is the stock one; the forearm's edge needs to run into it. Same conditions.
- **New bodies, bent elbows:** the forearm's cut edge shows behind a strongly bent elbow on machines and in arm wrestling (body-limbs, 25 Dec). Idea: a round cap on that end, in the same upload.
- **DONE, v4988 (25 Dec).** **Grey patch at the knees** of the long black pants, between the two leg pieces (coordinator, 24 Dec: after Christmas).
- **DONE, v4988 (25 Dec).** **A new skin takes 5 to 9 s** to go on the first time, the clothes stay on until then (coordinator, 24 Dec: after Christmas). Idea: load the skins a player owns ahead, one at a time. `Shared.SkinReady`.
- **DONE, v4988 (25 Dec).** **Hall of Fame statues** of players wear the old white tank and shorts (coordinator, 24 Dec: after Christmas).
- **The body is gone for up to 0.35 s** when the first skin of a session goes on. Cause not found.
- **DONE, v4988 (25 Dec).** **A big body shows its small starting shape** for about half a second after a respawn, in clothes.
- **DONE, v4988 (25 Dec).** **Aura pieces and glowing cuffs float** for the 0.4 s without a body at a respawn.
- **DONE, v4988 (25 Dec).** **A skin can stay off for the whole visit** if Roblox goes on reporting one of its files as "failed" or "loading" although it has arrived; the clothes stay on, a rejoin helps (review; seen on other pictures, never on a skin). It tries again every 30 s since v4826. Idea: judge by `ImageLabel.IsLoaded`, after looking at it in Play on a real slow line.
- **After a try-on** the body can stay in the tried skin on the player's own screen if their own skin never loads (review).
- **Skin over skin or a growth spurt in a skin on a slow phone:** shins or tank show for about 0.2 to 0.4 s (review; also in the old game).
- **DONE, v4988 (25 Dec).** **Another player takes a skin off:** their arms and hands keep the skin's colour on your screen until they respawn (review; also in the old game). `AlterSkinClient`, the branch that removes the skin.
- **New skins need their `Pictures` attribute:** the number loop is only in `install.luau`; without it a new skin never goes on, and the outfit check does not notice (review). Make it a small script of its own + a check, before the next skin (Aurora, Inferno and so on).
- **When the new Store window is switched on** (`Config/GlowUI` Switch.Windows): start loading the skin there when its card is opened (review).
- **Look with a second real player and on a phone:** outfit, skins, respawn. Only tested offline so far.
- `Config.Alters` lists other pictures for Frost Titan and Gingerbread than these skins really wear.

## Small faults from the v4819 recheck (onboarding, 24 Dec)
- **Menus:** names of locked plates run into each other ("8.45M EXP10.7M EXP"); with many plates nothing says the small ones are to the left.
- **Menus, iPhone 16 Pro:** a talking bubble covers the left of the growth card; the music menu lies over the top right buttons.
- **Tutorial:** the FLAT BENCH card lies over the bar and the hands.

## Small faults from the final check of v4826 (onboarding, 24 Dec)
- **Frost Titan's ice effects are gone after a respawn** (UGLY, vfx-lead has the fix ready). `FrostTitanClient`.
- **Menus:** the top tiles (XMAS, HOME and so on) look tappable while a window is open, but the first tap only closes that window.
- **Menus:** the calendar's Frost Titan card shows a trophy, not the skin.
- **Menus:** Dex's shop, GYM MEAL: the last word of the text runs under the x1 button (phone).
- **Menus:** Physique on a phone: the box above "50%" is empty, because the real body stands beside the window.
- **Menus, phone:** the orange "You can afford" bar runs out its 6 s behind the Gym Buddy card, so nobody sees it. `PumpShopClient`.
- **Lifting:** a walking NPC can stand between the camera and the lifter for 1 to 2 s.

## Set aside before 24 Dec (moved here from Progress)
## Growth Spurts and stars (owner, 23 Dec: asked "should we make each growth spurt longer because we remove hall of fame resets and should we remove stars", got the advice "no to both", answered "ok sure do it")
- **Growth Spurt times stay.** Stars can't speed up spurts 1-25 for new players: `HallOfFame.Qualified` lets a new player in only at the last spurt (25), while alters are off (16 Dec). First star = x2 EXP, so it only counts after that.
  - Checked by reading today's config copy (`Patches/2026-12-23 vanished body/test/config`). The levels for spurts 12-25 give an even speed (index 8.95-9.27) with the boss multipliers and without any star, so the 14 Dec times (~28 h) have no star in them. Simulated, not measured on real players.
  - Players from before 14 Dec who already have stars do go faster. That is what they earned; leave it.
- **Hide stars from new players.** The owner heard "until spurt 17" from the coordinator, which was wrong: the first star comes at spurt 25. So: no stars, Star Track or Hall of Fame goal on screen before spurt 25, except for players who already have a star. Nobody loses stars, skins or bonuses.
- **Fix the road:** `Config/Progression` puts the HALL OF FAME stop right after spurt 17 (`alterSpurt(15)`), but the door opens at 25. Move the stop after spurt 25. The HALL OF FAME trainer pool still opens at 17: that is on purpose (14 Dec); check that its name doesn't promise the Hall itself.
- Check: a new player at spurts 0, 17 and 24 sees no star and no Hall goal; at 25 the Hall opens; an old save with stars looks as before.

## Waiting from other work
- New bodies (limbs): the look of all 25 stages is approved (25 Dec), see item 4 of the first small update.
- New skins (Inferno, Frostbite, Black Marble) with the new bodies (vfx-lead, commit d6ae7891c).
- The late muscle change after GROW: pieces that jump more than one stage come ~1.3 s after the flash (limbs, PLAY RESULTS.md).
- **Big guys wear dark clothes** (owner, 24 Dec, to limbs: "Ok big guys get dark clothes"): stages 20-25 the default tank in dark grey through `Clothing.Color3`, no upload; which stages is limbs' reading. Plan in Decisions.md (0168fb5fc). Try it in Play first; goes in with the new bodies.
- **Owner's clothes for the big guys** (24 Dec, to limbs; later the same night: "Do before christmas update", so it's tried on the saved bodies before 09:00, and stays here only if it fails the check): black T-shirt 92537534231812 + black track pants with a white stripe 16932477837; tried offline, picture `Art/BodyAI/r54_sculpt3/v16/outfit_try.jpg` (a8effd2af). **Final, owner 24 Dec: "Sleeveless dark top"** = our own tank tinted dark grey (88, 92, 102) + the track pants; the black T-shirt is out. The pants belong to another creator: check that they load and may be used, keep our black shorts as fallback, StageBodyClient stops painting shorts on the thighs, Play check.
- **Replace the default white tank** (picture 17424992648, another group's): no logo, but it is cut short with thin straps and soft shading on the chest (body-limbs, 24 Dec). Offer the owner two or three plain gym tanks to pick from; the owner picks the clothes.
- **Hall of Fame statues** still wear the white tank (body-limbs, v4802): give them the dark outfit too.
- **PR ATTEMPT can load less than Heavy** (515 against 525 lb): a rule, not a wrong number; changing it touches EXP, stamina and coins (lifting, 24 Dec).

## Small faults from the last check of v5021 (onboarding, 26 Dec)
- **Pictures:** the North Star item pictures (Star Gauntlets too) are uncut dark squares that stick out over the card; all six bars share one picture.
- **Small words, phone:** "Next: Alter 26 (soon)" is 9 px, dumbbell names on the LIFTS page 9 to 11 px. On a 1080 screen the shop's words stay small in big cards.
- **Tour:** says EQUIP but points at UNEQUIP when the trainer is already on.
- **Two TRAIN buttons:** the E key picture and the green bar show at the same time.
- **Words over words:** "Keep training" stays about 4 s after STOP; a gym person's talking line lies over a hint card on the bench (PC); in a new player's first seconds the "Mid Chest" sign lies over their own name (PC).
- **Offers_Off = all:** the Shop opens on an empty BEST page.
- **Size 25, flat bench:** the rack's two posts stick through the upper arms.
- **Grey name tag "Mike O'Hurn · Daily Workout"** = Roblox's own tag of NPCs.Riley (Humanoid.DisplayName).
- **Pull-up:** turning the camera along the bar while already hanging still brings the bar close to the lens (left like that on purpose, the player turns it).
- **Old backup folders** in ServerStorage (16, Doctor BACKUP).
- **Trainer pictures load late:** the first time, the roll card and the Elite cards show only a coloured blur for some seconds; the second time they are there. Load them earlier.
- **Small words:** on 667-wide phones (iPhone 7 size) some words in the Trainer Agency are 10 to 11 px (Duke Ironside, The Shadow, MY TRAINERS, the prices under X3 and AUTO). On the Galaxy A06 the gear prices and X3 / AUTO are 11.3 px.
- **Trainer Agency on 568x320 phones:** the roll chances are still hidden (menus, by the code).
- **Trainer Agency on a big PC:** the chance sits half above its grey pill; words under X3 and AUTO are small. On a small PC window the title touches the coins with 6 digits.
- (done in v5026: the chances on 568x320)

## Seen while the first minute went in (gym-arc-first-minute, 26 Dec)
- **Trainer desk, locked:** opens with E, the sign says F (TrainerService, about line 1167).
- **Old start, Growth Spurt 1:** after the tutorial nothing says where to go next. The new start has the line "Tap here to train ..." (`IconMenus/Calm`, step).
- **"10 LB" floats** in every growth picture: plate numbers of hidden dumbbells.
- **After Ned is beaten standing (F):** GO TO SHOP flashes for 0.4 s before the win card.
- **The Sam Sulky scene** comes about 8 s after the first minute and lies over the hint for 3 s.
- **`FirstMinuteClient.nedLaughs`:** if it ever errors, Ned's copy stays standing there.
- **Doctor check STOCKENDS** is outdated; warnings about EventService and Danny Dumbell are old.

## Owner, 26 Dec (live version)
- **"how do i take off this ugly skin"** (Gingerbread): two things. Today only at Coach Dex > Skins. (1, now in the next version) What you wear is hard to find: in Items, worn things first, with a clear WEARING mark and Take off on the card. (2) The Gingerbread skin has painted white squiggles all over: redo it in the way of the three approved skins (person first, calm areas), one picture for the owner's yes.
