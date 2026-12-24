# FINAL CHECK, finished (24 Dec, 06:26 to 06:45 UTC): READY, publish v4828

**READY. No blocker. The version to publish is v4828**, which is v4826 with FreshPlayer off. The Studio save button said "nothing to save" because Team Create had it already; Roblox's own version list shows v4828 at 06:34:00 UTC, after FreshPlayer went off (v4827 at 06:21:42 was the place saving itself after it was opened, before my Plays).

**Nobody presses Play in GYM ARC until the owner has published:** with FreshPlayer off a Play writes real saves.

| Last open points | Result |
|---|---|
| PC size: title, HUD, lift, reps, Stop, Inventory | whole, nothing cut or covered |
| Gold, respawn, every frame on film | body back 0.5 s after the old one is gone, in clothes; gold 1.4 s later; never bare |
| Gym Buddy + orange "You can afford" bar, PC | both readable, card at the bottom, bar at the top |
| Same on iPhone 16 Pro | card at the top; the bar came up while it was there and stayed hidden |
| Script errors | 0 on server and client in the PC Play; 0 on the client in the phone Play |

New SMALL: on a phone the orange bar's 6 s run out behind the Gym Buddy card, so the player never sees that note (the next one can come 5 min later).
Not a fault: the camera stood still after a trainer reveal; Studio's log shows my test tool put it back, without the tool it is right.

Not tested: two players, a real phone, a real purchase, a real player's old save, Auto for an owner, what happens after Roblox's own Favorite and Notification windows.

Receipt: Goal: is the frozen version fit to publish | Check: bare for 0.3 s after a respawn on v4819, never bare now, also in gold | Verified by: onboarding, not the authors | Buffer: 1 line added | 3D gate: no 3D

---

# FINAL CHECK of the frozen v4826 (24 Dec, 00:20 to 00:58 UTC): NOT FINISHED

**No blocker found. Not READY yet:** the Studio with GYM ARC stopped at 00:58:13 UTC (07:28 PC clock) with "Device removed (0x887a0007)", a reset of the PC's graphics card. The owner has to press OK and open GYM ARC again. Nothing was edited or saved by me. Test* flags were cleared in Edit before it stopped; FreshPlayer is still ON in the place.

Probably the PC or Studio (the log counts about 128 play sessions in that Studio), not the game. Not proven. Windows logged nothing, the other Studio kept running.

| What | Result |
|---|---|
| New player, Galaxy A06, graphics 1 | PASS: tutorial, first growth, Shop step, Ned beaten, 0 server errors |
| First spawn on film | body and clothes from the first visible frame |
| Respawns: 2 standing, 1 in a lift, 1 after a growth spurt | body back after 0.3 to 0.5 s, never bare |
| Frost Titan: calendar, first wear, respawn | clothes stay on, then the skin (1.4 s here); respawn 0.15 s hidden, clothes, then the skin; never bare. UGLY below |
| Gold, jade, Inferno preview from the Shop | right, clothes back afterwards |
| Money's three signs | readable, nothing removed is named |
| Old save, version 0 | loads, right body, right coins |
| Old save that had reset | body back: 6'6", spurt 25, all muscles 400, gold; 0 errors |
| Sam's fight, start to end | works, "VICTORY!", paid |
| Shop, Dex's shop, Items, Physique, Daily (paid 100), More, Trainers, calendar, pass | open and close, bodies in them right |
| Lifting: miss, New best, cable weight, North Star worn | all whole, nothing covers the lifter |
| Doctor | new player 500 PASS, strong player 523 PASS; what is left is known or on purpose |

## Faults
- UGLY (vfx-lead, fix written, for after Christmas): Frost Titan loses his ice effects after a respawn, 5 of 5; wearing him again brings them back.
- SMALL ones: in `After Christmas list.md`.

## Not checked
- Left for after Studio is open again: a short look on PC size, a gold respawn on film (the Doctor says PASS, 0.33 s hidden, never bare), Gym Buddy together with the orange bar.
- I can't: a second player, a real phone, a real purchase, a real player's old save, Auto for an owner, what happens after Roblox's own Favorite and Notification windows.
- Last step before READY: FreshPlayer off, save, check that the version number went up.

Receipt: Goal: is v4826 fit to publish | Check: bare respawn on v4819, never bare on v4826 | Verified by: onboarding, not the authors | Buffer: 1 line | 3D gate: no 3D

---

# v4819 recheck (24 Dec, 23:37 to 23:46 UTC): lifting screen on phones, dark outfit, skins

**New lifting screen: YES, it can stay on.** **Dark outfit and skins: YES, with one UGLY left: about 0.3 s without clothes right after a respawn.** No blocker. No switch was turned off, nothing edited or saved. 0 server script errors in the second Play.

| What | Result |
|---|---|
| New player's first lift, Galaxy A06, up to "Tap STOP" | whole: stamina, bar, Change, all plate names; "Tap 10 LB" points at the 10; 65 lb lifted (vezcrd, vvbe0e, 8mx5ow, lfsodi) |
| iPhone 16 Pro (62 px safe on both sides) | nothing cut, 5 lb plate and name whole (nozpt4, hi6aw0) |
| All coloured plates owned (5 to 200 lb) | the row scrolls to both ends, every name readable; +10 gives 475 and the plates match (u61dmp, hi6aw0, beg5mg) |
| Squat rack from the front, left and right | lifter clear 3 of 3 (nozpt4, o896ae, r85esb) |
| Gold, then jade, first wear in this Play, on film | dark outfit, then the skin, no bare frame in between; body never gone |
| Skin off | dark outfit back at once |
| Shop, Inferno, preview on avatar, on film | clothes, skin after 0.2 s, clothes back when the Shop closes (zoo3vq) |
| Gold after a respawn, on film | **bare from 19.68 to 19.96 s**, clothes, then gold at 20.32 s |

## Faults
- **UGLY (body-limbs, known to them): after a respawn the plain body stands there with no clothes at all, chest and hips, for about 0.3 s** (7 frames). Old fault, happens without a skin too according to their note; I filmed one respawn. Picture: `v4819_respawn_bare_0.3s.jpg` in the shared notes folder.
- SMALL (body-limbs): a skin needs about 6 s to appear again when it was not worn for a while; 5 to 6 s was not enough for jade and gold in my second film.
- SMALL (menus): the names of locked plates run into each other: "8.45M EXP10.7M EXP13.6M EXP" (f1ue9c).
- SMALL (menus): with many plates the row opens at 140 to 200; nothing says the small plates are to the left (u61dmp).
- SMALL (menus, iPhone 16 Pro): a talking bubble covers the left of the growth card, "ROWTH SPURT 9" (mzuzb4). Doctor: the music menu lies over the top right buttons (7 lines; not looked at with the menu open).
- SMALL (tutorial): the FLAT BENCH card lies over the bar and the hands (nwes1n).

## Still open, goes into the final check
Gym Buddy card with the orange bar; North Star worn with the dark outfit; Gold and Jade from the Alters window's own preview (I gave them with the admin command); several skins at once; a real phone.

Receipt: Goal: is the lifting screen whole on phones and does nobody stand bare | Check: cut off on v4802, whole now; first wear bare on v4802, clean now on film; respawn still 0.3 s bare | Verified by: onboarding, not the authors | Buffer: none | 3D gate: no 3D

---

# v4802 second check (24 Dec, 21:56 to 22:20 UTC): new lifting screen, dark outfit

**Dark outfit: YES, switch it on.** **New lifting screen: NO on phones until one fault (S1) is fixed; everything else in it works, PC is fine.** After the fix I need about 5 minutes on the phone size.

Four Plays on temporary data: new player and strong player on a phone (Galaxy A06 size with a notch), strong player on PC, old screen on a phone at graphics 1. Doctor: 0 clothes or body faults, 0 server script errors. Nothing saved or changed in Edit. Pictures: shared notes folder, `second_check_lifting_phone_cut_off.jpg` and `second_check_outfit.jpg`.

## New lifting screen
| What | Result |
|---|---|
| New player's tutorial, bench, plates, LIFT!, Stop | works (8xceom, yab7bc); the cut-off below hurts here most |
| Four levels, deadlift | Light 295, Normal 455, Heavy 515, New best 455; weight = plates each time (3d75yl) |
| Plates, Undo, Max | right on phone and PC (195, +10 plate = 215, Undo = 195) |
| Reps, stamina | reps count; low stamina is clear: orange ring, sweat, flame (uoz00n) |
| Change three times | the old Light / Working / Heavy boxes stay away (70ubt8) |
| Weight-stack machine, dumbbells | work: - and +, no loose plates (yc2z7e); the exercise picker opens and picks (439tkc, up8epd) |
| Big lift won | screen clears, "455 LB NEW RECORD" on top (int2h0) |
| Big lift lost | goes back to normal, no fail words in my pictures (anzup3); the code has "SO CLOSE!", I did not catch it |
| Ready to grow | the machine says nothing; after Stop the growth card is there and he grew beside the machine (ndbs46, k98tba) |
| PC | complete and good looking (48gew8, w93j31) |
| Switch off | old screen, as before (xsn73r) |

**S1 UGLY, must be fixed before the switch goes on (menus): on a phone with a notch the bottom and right are cut off.** All plate names (5, 10, 25, 45) are gone while the tutorial says "Tap 10 LB"; stamina number, timing bar and Change lose their lower half; the hint "WAIT FOR THE ..." is cut in the middle (5jsxs5, yew6sb, 8o5z5q). Measured: the screen is laid out 799x358, its ScreenGui is only 705x338 (DeviceSafeInsets, clips). On PC both are the same size. Fix idea, untested: `ScreenInsets = None` on the LiftSoul ScreenGui, or lay out from the ScreenGui's own size. TestPhoneSize does not show it; the device simulator does.

SMALL:
- lifting/menus: "New best" (455) is lighter than "Heavy" (515), and "Max" gives 485, less than Heavy. Existing rule, now easy to see.
- menus: the + touches LIFT! on weight-stack machines (yc2z7e); no weight on screen while lifting there (w8yk5n).
- menus: "NEW BEST" runs under Stop (pnwsz5).
- lifting: a strong player on an exercise without a record starts at 45 lb and the bar jumps to 115 after one rep, without a word (5wo654, dp4wxn). Seen after I had set the stage back by hand, so maybe only then.
- lifting: on the deadlift the camera can start from the side; then the timing bar covers the lifter's hands (y3z8wi).
- tutorial: "Press SPACE to leave to keep going" on a phone (yab7bc). Studio has a keyboard, so check on a real phone.

## Dark outfit
| Question | Answer |
|---|---|
| Easy to see on a dark floor, phone, graphics 1? | Yes. The outline does it, in the hall, the squat pit and the arm room (iriwh6, nacalz) |
| Does growing still show? | Yes: taller and wider at 8, 20, 25 from the same spot (smujuw, ceb4pe, 8lgmgu); off for comparison ay7fqt. I had the muscles on full at all three, so body-limbs' own pictures show the muscle part |
| Same clothes in the previews? | My Body yes, it is the player himself (qgeazf). Trainers and Shop show no player, only trainers and drawn art (7jfmtv, waemxu). Win card not seen |

- From the first visible second, through the tutorial and the first growth: dark tank, long pants, never bare, never gone.
- Stage 25 squat, bench and deadlift, low and from behind: nothing through the pants (s4c7m4, t4yskh, w73yqm).
- Respawn and a new Play: same clothes (x4fcm9, 67l5d8). A skin tried on in the shop wins; afterwards the pants are back (fzim1m). The bare chest on a skin's first wear is known and has its own slot.
- Trainers, Sam and the other NPCs keep their own clothes. "top" = dark tank with black shorts (r0emdd). Switch off = white tank, and the Doctor check then FAILS as it should.

## Older things I passed (menus, not from these two switches)
- UGLY: the Gym Buddy card lies on the orange "you can afford wraps" bar (6npyy1).
- SMALL: on a phone the My Body window covers half of the player (qgeazf).

## Not tested
Auto Rep for someone who owns it. MAX PUMP. TestLift with TestGlow. The Watch Intro "future you" (body-limbs has a picture). Win card. A bought gym fit. Poses at stage 0 and 12. A rejoin with a real save.

**For the owner to know:** tapping Auto without the pass opens Roblox's own Robux window right away (MachineClient 4667, old rule). I tapped it twice before I read that. Screenshots do not show that window. I pressed nothing in it and stopped the Play.

Receipt: Goal: say if both switches are safe to turn on | Check: outfit Doctor FAIL off, PASS on; lifting phone layout FAILS (S1) | Verified by: onboarding, not the author of either | Buffer: 24 Dec line on phone size | 3D gate: no 3D

---

# v4793 re-check before the freeze (23 Dec, 20:38 to 21:08 UTC, phone size, old look first)

**Old look: no blocker. Heavy lift: YES. North Star: YES. New look: NO for now** (the owner rejected its lifting screen: "it looks too much of a corporate game's GUI with no personality or feelings"; its fault A1 is fixed).

| What | Old look | New look |
|---|---|---|
| A1 ready to grow on a machine | PASS: after STOP the player grew beside the rack (68wqe5). On the machine nothing says you are ready, as before | PASS: "Tap to GROW", one tap, grew beside the rack, no teleport (1ohlk4, rhoq0e, 6zodf2) |
| A2 Sam's F | PASS: 0 switches in 10 s, first press opened his card (vqjvkw) | PASS: 0 in 10 s (ybfnbe) |
| A3 Gym Buddy | PASS: under the money, clear of the growth card; the X closes it (ewpc80). Shown with a copy made by the game's own card module: the real card had not come after about 2 minutes (the game's quiet start) | not seen by me |
| A4 hint over the growth card | PASS: ends just before it (4crsta) | n/a |
| Coloured plates | PASS: bar and picker match, 160 mint (yf4a2s), 240 lime (w7bjm2), 220 purple; label = plates each time (365, 515, 525, 805) | same plates |
| Big lift on | PASS on the bench: bending bar, dust, readable words, weight stays right (tiu9jf) | - |
| Big lift and plates off | PASS: old record banner, dark plates on the player's bar (a12e3a) | - |
| Won PR attempt | PASS: won and paid, label stayed 515 (6wls0c). The big effect on that win was not caught in a picture | - |
| Tap beside DONE | PASS: two taps, still 1 rep (l47jgk) | - |
| North Star | PASS: Christmas dragon, wreath compass, gold star (308376, kqubrk); off = the plain one (t2f8sy); Store card picture is right (s2as3p) | - |
| HOME | opens (b2o2yz) | - |

## Faults
- **B1 UGLY (lifting): the squat rack can hide the player.** In 2 of 5 entries the start camera stood beside the rack at plate height: a post and the plates covered the lifter, once for the whole big lift (j0er1n, yiegou) and once for a new player with 45 lb (1ohlk4). It depends on where the camera looked before getting on. I got there by teleport, not by walking.
- **B2 UGLY (menus): the BLIZZARD banner covers the left part of the growth card** on a phone in the old look, and its X sits on that card (9vb5km, 0vexvm).
- SMALL (lifting): during a record the words touch: "1 Rep515 LB" (yiegou, tiu9jf); with the big lift off, "0 RepsNEW PR" (a12e3a).
- SMALL (lifting): PR ATTEMPT loads 515 lb while 525 lb is called only "Heavy" (w7bjm2, otnu51).
- SMALL (lifting): the faint CLICK! word lies on the plate, and says CLICK on a phone (7em5en; Studio has a mouse, so check on a real phone).
- SMALL (menus): HOME's small words are very hard to read at phone size (b2o2yz).
- SMALL (menus, new look): the trainer card's stat icons are plain dots (l80qc0; old look iyfdsz has icons).

## Not tested
A boss after Sam; Gym Buddy in the new look, and the pill coming back after its X; the big lift on low graphics (plates are fine there, ryquh8); a second player's view; several North Star wearers; the star in the Items and Auras menus (the test player doesn't own it); the red glove on the smallest body; a real phone.

Nothing edited or saved. Lock pictures: file names end with the six letters above.

`Goal: is v4793 fit for Christmas in the old look, and are the four faults gone | Check: A1 to A4 failed in v4778, pass now (A3 with a copy of the card) | Verified by: tutorial-audit, not the authors | Buffer: one line | 3D gate: no 3D`

*(Older checks below. Where they differ, this one counts.)*

# v4778: body fix, rods, heavy lift, Sam Sulky, menus' fixes, new look

Checker: onboarding session, 23 Dec, about 14:00 to 15:15 UTC, 6 Plays on temporary data, nothing edited or saved. Pictures are named by the last six letters of the screenshot file.

**Can the new look go on for Christmas? Yes, after one fix: A1. No blocker found in v4778.** A2 and A3 should go in the same pass.

## A. Fix first (menus)
| # | Grade | Fault | Picture | Which look |
|---|---|---|---|---|
| 1 | UGLY, holds back the new look | Ready to grow while still on a machine: the pill says "Tap GROW" but there is no GROW button. Tapping the pill moved the new player from the squat rack to the flat bench. It should say "Tap Stop" first, or grow at once. GlowWalk line 52 (no check for being on a machine) and 287 (in the tutorial the pill runs the tutorial's action) | gd0qnc, v308yw | new only. The old look says nothing on the machine and shows "TAP TO GROW" after Stop (txp78r, tz9kwc) |
| 2 | UGLY | Sam Sulky's F prompt flickers twice a second during part of the tutorial after Growth Spurt 1. It is on for about 0.04 s each time, so most presses do nothing. StoryClient line 1312 turns it on, line 2190 turns it off again. The tutorial points elsewhere at that moment, and after the tutorial the first press works | log; card q2j3x4 | seen in the new look; 0 flickers in 5 s in the old look at a similar step. The code is shared |
| 3 | UGLY | The Gym Buddy offer covers the player in the middle of a phone screen | s7erqu, xdgb8l | both |
| 4 | UGLY | The hint "Your Growth Spurt card (top right) shows what to train next" lies over the left half of that card, on a phone | d7unju | old (live today) |

## B. Passed
| What | Where | Picture |
|---|---|---|
| Vanished body fix (v4773) | phone | sent to body-limbs |
| No bare rod with a plate on: Dips, Pull-Up, Crunch, Leg Raise | phone | jbo1vm, z96b2z, 5nigrt, b2baxp |
| Heavy lift ON: first record about 2.9 s, tapping ends it sooner, next reps count, no flying chunks with Reduce Motion | phone | bzlk45, 62jaow, v0elrx |
| Heavy lift OFF: the usual small record line, dark plates | phone | kjybw0 |
| The tutorial's first record with heavy lift ON: the small version, nothing held up | phone, old look | puvsct, kjygn4 |
| Sam Sulky: card, fight, win, coins, win card with the next boss, no "You can afford" left behind | PC + phone | q2j3x4, vv69qr, tcagr1 |
| Brand new player from the first second to Growth Spurt 1 | PC new look, phone old look | lj0bw5 to o2qbin, xl7u0d to lpa190 |
| New look, phone: More, HOME, Body, Trainers, Shop, Genetics arrow, Inventory, Christmas, Pass, Crew, Poses, Settings | phone | 6ue740, vb352u, phuf7i, qlzil7, nnxtia, izoe10 |
| New look, PC: More, Genetics, Shop (4 tabs), Body (3 tabs), Inventory, Daily workout, Christmas, HOME, Trainers | PC | uhojsu, ckljyh, 4x3gyi, bf06p7, 37i616, l00a2f, 6j0sla |
| Old look: Store, Physique, Pass, Christmas, Trainers, More | phone | 78o581, 6ougka, aoss14, 0mtbwb, rfb42u, qut86e |

**Taps that did nothing:** I got the same thing after claiming a daily reward. Roblox's own "Turn on Notifications" question was open. It does not show in Studio screenshots and takes every tap until it is answered. Real players see it. This probably explains menus' three dead taps, but I did not see theirs happen.

## C. Small (menus)
- A trainer reveal opened over the Christmas window, and its scene first filmed an empty corner (9n15bl, n0tuyt).
- Win card: Dex's box and Skip lie under its top edge (vv69qr).
- PC More: "Tap Genetics" lies on the Poses tile; eight red "!" at once (lt9rm7).
- Genetics: "Roll · free" is grey while "Done" is green (74crwj).
- Body on PC: Dex's box covers the head (4x3gyi).
- Items: Dex says "Tap one" when there are no items (9i338o).
- Auras says "1 aura" but shows none (hu5fpa).
- Gifts opens a window called "Daily workout"; its clean-up quest has a plain line icon (bf06p7).
- Christmas: "OPEN ALL" beside a lime "23 READY!"; a black blob on Invite (37i616).
- Trainers: "TOTAL +12%..." is cut off (6j0sla).
- HOME: the pose note shows over it (l00a2f); its board texts are tiny on a phone (tcagr1).
- Sam's card: both buttons are grey (6osjrf); the fight clock shows 0:00 from the start (ijjuin).
- Christmas Pass on a phone: "PREMIUM" is tiny (r0t3au).
- Phone: the "Tap on green" bar touches the weight box when "New PR" shows (kg7idc).
- PC: the machine signs go behind the top pills (rxum96).
- Old look, phone: aura cards have no names (malpy5), "NEXT: GROWTH..." is cut off (6ougka), Jay Cutter's line touches the growth card (grdqze), TRAIN shows twice (xl7u0d).

## D. Small (lifting)
- During a record the bar and the label already show the NEXT weight: 155 while 135 is lifted (p97t68, 62jaow).
- A tap beside Done counts as a rep while the plate rack is open (ixkngg).

## E. Not tested
The five other bosses once unlocked; the win card while a trainer card waits; NEXT CHALLENGE and Gym Buddy with HOME open; a won PR ATTEMPT; regulars cheering; a second player's view; a real phone; the old look on PC; old-look HOME; Items, Stats, Poses, Top, Pass and Settings in the new look on PC (all seen on the phone). Camera shake with Reduce Motion was not measured cleanly.

Console: "EventService is not a valid member" at every start, and SocialClient line 20 once ("index nil with 'Character'"). No errors on the client in the last Play.

`Goal: tell the owner whether v4778 is safe and whether the new look can go on | Check: v4754's list A failed before, passes now on the phone | Verified by: onboarding (not the author) | Buffer: line added | 3D gate: no 3D`

---

# v4754: menus' fixes, the new look (PC and phone), boss match, shop

Checker: onboarding session, 23 Dec, 10:50 to 11:20 UTC. Returning player, temporary data, nothing edited or saved. Pictures are named by the last six letters of the screenshot file.

**Can the new look go on for Christmas? Not today. Nothing I tried is broken in it, but the phone has ugly spots a player meets in the first minutes. It can go on once list A is fixed and re-checked on a phone.**

## A. In the way of the new look
| # | Fault | Where | Picture | Only the new look? |
|---|---|---|---|---|
| 1 | HOME: the left buttons cover your name, Growth Spurt and KEEP LIFTING | phone | 20oscq | yes |
| 2 | "Tap ITEMS" points at More; there is no Items button to see (patch 8 may fix it) | PC + phone | ymji33, 36atcg | yes |
| 3 | Dex's box and Skip cover tiles in More, and the trainer picture in Trainers | phone (Trainers also PC) | 1maqka, olkjj0, ctgkep | More also in the old look |
| 4 | My Body: orange height text on the hair, Train button over the Arms and Legs bars | phone | dru5y3 | yes |
| 5 | My Body shows a bare "0" while Stats says Chest 27; it is progress to the next growth, so it needs a "%" | PC + phone | 6csu2l, 3y7rdc | yes |
| 6 | Store: perk words on Royal and Black Marble far too small to read | phone | k0lakk | yes |
| 7 | More: Invite, Roll ready and Free coins words tiny | phone | 7tlepj | yes |

## B. Wrong whichever look is on (old look not re-opened for 1 to 6)
| # | Grade | Fault | Picture |
|---|---|---|---|
| 1 | UGLY, first to fix | Sam Sulky, the first boss, still says "LOCKED · GROWTH SPURT 1" after Growth Spurt 1, and F starts the match anyway (the owner's 18 Dec complaint). Seen at spurt 1 and 12 | cmr2r2, 0j8323 |
| 2 | UGLY | Arm Wrestling window hangs off the bottom of a phone; Wrestle / Challenge is half cut | tj3h43 |
| 3 | UGLY | Boss match on a phone: his line covers the word TAP!; the win card opens on top of a waiting Coach Lou card | 8eiy2s, 9zovwa |
| 4 | UGLY | Christmas > Rewards: an empty glowing blue box at the bottom | si3o8c, 7ypnnt |
| 5 | UGLY | Christmas on a phone uses under half the width; Invite covers the end of "DAY 24: FROST TITAN SKIN TOMORROW" | gwu8i5 |
| 6 | UGLY | Christmas Pass on a phone sits left of centre and "PREMIU / M" breaks | 5qwxeh |
| 7 | UGLY | Old-look HOME: boost pills over LIMITED OFFERS and the card off the edge (narrow PC); X on the 2.25x pill (phone) | rolq68, ztp45m |
| 8 | UGLY | NextChallenge card hides the HOME tabs | e85lzu |
| 9 | SMALL | Inventory bottom about 14 px off a phone screen; low camera after closing HOME; green "23 READY!" plates look like buttons; "SAT 12 DEC" on the Saturday tab; trainer reveal and evolutions still in the old style | bco97z, f4whpy, zvp920, b9y1zh, sgyk4v |

B1 cause: `StoryClient` line 1419 skips to the next boss while his roaming body is hidden, before line 1440 updates his table prompt. The 18 Dec fix updates only the roaming body's prompt (line 1408). Re-check: at Growth Spurt 1, `StoryPrompt.ActionText` must read "Arm Wrestle".

## C. Passed
- **Menus' fixes, old look:** Dex's box and the WRESTLE key, Gym Buddy steps away, workout card words, Core line, HOME camera by the tree and the wall.
- **New look, PC:** every window opens and closes and reads well, apart from the faults above.
- **New look, phone:** lifting screen, weight picker, Store, Daily, Genetics, Lifts, Christmas Climb and Saturday.
- **Pro Leg Press:** reps count, picker good. **Boss match:** starts, wins, pays 900 coins, and the screen comes back clean.
- **Saturday tab** (Fairy Lights Aura, 800 canes) works. **Shop:** the North Star timer matches its end, 27 Dec 08:00 UTC; the pack shows 1,299.
- **6'6" body:** checked in the run below.

## D. Not checked
- Powerlifting and Gem benches: the VIP room sends you out without the pass.
- New look on a phone: Crew, Emotes and Settings windows. Other bosses' matches. A real phone. Live Robux prices and prompts (the owner's).
- **Labels that are "always on top" (the F prompts on NPCs) never appear in Studio screenshots.** So no picture here or in earlier runs can show one overlapping something. For cmr2r2 I turned that off and moved the label for the photo.

# Re-check of lifting's fixes (Play on v4745/v4752 copy): the rod blocker is closed, still NOT READY

Checker: onboarding session, 23 Dec, 04:21 to 04:34 UTC. Returning player, PC size, old look, temporary data, nothing edited or saved. 5'8" and 6'6" bodies.
**One blocker is left: the body that vanished once on ProFlatBench. The body-limbs session has it and tests it next.**

| Asked | Result | Picture |
|---|---|---|
| Rod at 0 lb hidden: Crunch, Hanging Leg Raise, Dips, Pull-Up Bar | PASS on all four | q4nmq9, t7bfg9, 1olqsa, 5pj97m |
| Rod comes back with a plate | PASS on Hanging Leg Raise (25 lb); the other three were seen with a plate before I took it off | md2w2m |
| Tilt after getting off | PASS: Crunch, Flat Bench and Incline all back to -24 degrees. A sideways turn by hand on the bench is kept. My drag did not change the tilt on the bench, so "unless you tilted it yourself" is untested | hdxzop, 9u3k1n |
| Incline Bench from above the head end | PASS, face visible | vagsw7 |
| Cable Woodchop from the stack side and the front | PASS | eswrf1, 7x5vxr |
| Triceps, Biceps, Reverse Fly, Lateral Raise, from the stack side | PASS on all four | tp5f59, 78v8d1, 339xgv, ivvsjq |
| 6'6" body: Hack Squat both sides, Squat Rack front, Members bench, dumbbell row both sides | PASS | ol5kb0, 51c6ee, xn4kj7, huzj2d, 5ai3zf, hcdgqu |
| Menus' fixes: E works while Dex talks; SKIP is clear of the GROWTH SPURT title | PASS | 8pn0ei |

## New faults
| Grade | Fault | Goes to | Picture |
|---|---|---|---|
| UGLY (picture risk) | With plates on, the rod still shows at the hips: on Dips it points straight at the camera out of the plate, on Crunch it is a dark stub through the plate's face, on Hanging Leg Raise it shows between the thighs from behind | lifting | icxt0m, ry5f00, md2w2m |
| UGLY | Squat Rack from behind, 6'6" body: the rack post and the next rack's plates cover the legs | lifting | d8nl07 |
| UGLY | The Gym Buddy offer opens on top of the dumbbell window and covers One-Arm Row | menus | ge8e0q |
| UGLY | Today's Workout card: its - and > buttons cover the title ("TODAY'S WORKO", "Buy the POWER") | menus | jn3b27 |
| SMALL | `BodyVanishProbe` (14 Dec, temporary) is still in StarterPlayerScripts. It only runs in Studio, so players never see it. Useful for the vanished body, delete it after | body-limbs | |

## Not checked
VIP room benches (Flat Bench 2, Incline 2, Squat Rack 2): the room sends you out without the pass, and faking the pass would write to an owner-count store. Phone size and the new look for these fixes. Heavy lift.

# Publish check, run 2 (v4742): NOT READY

Checker: onboarding session, 23 Dec. Studio Play on temporary data, screenshots only, nothing edited, saved or uploaded.
Two things stop the publish: a body that vanished, and a bare rod at the hips. Run 1 (v4733) is further down.

## What passed
| What | Result |
|---|---|
| The 18 risky picture ids | 0 left in 131,186 objects and scripts, Preload included |
| New player, PC, old look: loading to the end of the tutorial, Ned, shop | PASS, reps 12 of 12 on bench and squat rack |
| Trainer and Benny after a growth, also right after leaving a machine | PASS (was run 1's blocker). Trainer on PC, and at phone size with the new look; Benny on PC |
| Machine cameras | PASS: no view from the feet end on any machine tried, PC and phone size, bodies up to 6'2" |
| Windows opened, old and new look | PASS: no bare or cropped body picture, nothing over the hips |
| Returning player | PASS: 12 of 12 reps paid on the triceps cable |
| Bosses add-on | PASS 38 of 38; beaten Benny says "Say hi" |
| Arm wrestling | PASS: match against Twig played, won and paid |
| Heavier pull-up | PASS by eye: the plate stack grows to 55 lb |
| Low-end mode (`TestLowEnd`), PC size | Spawn, main hall and the Pro squat rack are readable |
| Starter Pack and Premium Pack | The texts match what the config gives |
| Server script errors | 0 |

## Faults
| Grade | Fault | Goes to | Picture |
|---|---|---|---|
| **BLOCKER** | The player's whole body vanished on ProFlatBench about 6 s after a jump to Growth Spurt 20. 1 of 4 tries. Sizes and transparency read normal, so the Doctor passes on it. Cause not proven; the log was full of "No asset content representation" | coordinator (bodies) | z7y0ax, y7kugd |
| **BLOCKER (picture risk)** | At 0 lb a bare dark rod stands at the player's hips: CrunchBench `Load`, HangingLegRaise `Bar`. Dips and PullUpBar have the same kind of part | lifting | g9ny2o, 7o604y |
| UGLY | Coach Dex's messages switch off every E prompt until they are tapped away; hit again at the bench and the arm table. On a phone the box covers SHOP, ITEMS or the head | menus | ldmxix, 5kblhf |
| UGLY | HOME opens inside pillars and racks and can't be read; Genetics opened in the arm room has the player behind a board | menus | ojqamj, xdu4x2, s4symq |
| UGLY | Top Lifters lies over open windows and hides their X; on a phone it also runs off the screen. The X still works | menus | sjv1hv, qrggl5, vrgvsm |
| UGLY | Phone: the first trainer card ran off the bottom under the ROLL AGAIN bar; the next card fitted. Seen once | menus | h5mt8a, 05oq45 |
| UGLY | Phone, old look, arm tables: GO TRAIN CHEST, the WRESTLE prompt and the shake lie on top of each other | menus | 4ancg5 |
| UGLY | Phone, on a machine: the top-right row and growth card cover the hips and arm | menus | 1yxnrr |
| UGLY | Stats: the "Core" line points at the front of the shorts, not the stomach | menus | v0yhw9 |
| UGLY | After Bench or Crunch the camera keeps looking straight down | lifting | 844mit, pchcko |
| UGLY | InclineBench post covers the face; CableWoodchop from the stack side hides the player | lifting | fzkj4w, 8tdxda |
| SMALL | Phone, new look: the Store title is covered by its tabs; an empty outlined box (`UnlockBanner.Root.Card`) stays over HUD and windows; "Dex's Shop" covers the EXP number | menus | olga9d, o5aje7, vrgvsm |
| SMALL | Old look, Bundles: the cards don't say what is in the pack. New look on a phone: the title line is missing | menus | fcokyo, gq6tde |
| SMALL | Store, 15,000 coins: a sunburst behind the picture (against the no-sunburst rule) | menus | mcrgdz |
| SMALL | Arm wrestling clock reads 0:00 during the match | coordinator | eb1xcs, iabvtp |
| SMALL | Dex's arrows: Auras tab opens while the arrow points at Items; "Tap ITEMS" points at More | menus | bty9ge, ky0pqh |
| SMALL | Doctor FILL 0.74 in the main hall (min 0.85; 0.86 in run 1). Measured in low-end mode only, looks fine by eye | lighting | an4imo |
| SMALL | `BodyVanishProbe` is on and fills the log (Studio only) | coordinator | |
| SMALL | First guide arrow points left at the bench | onboarding (mine) | 1nalar |

Pictures: `tool-results/mcp-Roblox_Studio-blob-*-<id>.jpg` of session 11575771.

## The new look
No bare picture and nothing blocking. Fix before switching it on: Top Lifters over the X, the phone Store title, the empty box.

## Not checked
- Trainer's Saturday tab; Saturday and North Star texts against the code (the two North Star signs agree with each other).
- Phone, new look: Poses, Crew, Christmas, Pass, Home, Settings. Phone, old look: only HUD, drawer, Growth Spurt list and Store Bundles. Settings with the new look.
- Machines: Pro Leg Press (could not get on), Powerlifting and Gem benches, a 6'6" body, CableWoodchop's normal side.
- Roblox's own graphics level 1, and low-end mode at phone size. The Pro side beyond the squat rack.
- A boss match, and NPCs walking over time.
- Cannot be proven in Studio: thumb stick and jump button on a real phone.

---

# Publish check: the first ten minutes (v4733)

Checker: onboarding session. Studio Play on temporary data, screenshots only, nothing edited or saved.
**Verdict so far: NOT READY.** One blocker. Only the new-player run on PC with the old look is done.

## Run 1: new player, PC, new look off

| What | Result |
|---|---|
| Loading walk-in, NPCs dressed, no tutorial before PLAY | PASS (except MoneyCoach, below) |
| Camera after PLAY, body, head, clothes, guide, screen | PASS (176 PASS, 0 FAIL) |
| Reps in the tutorial | PASS: bench 12 of 12, squat rack 10 of 10 paid |
| Head after a machine | PASS |
| First growth, by normal play | Grows, but see the BLOCKER |
| Shop: POWER BAR bought for 600 coins | PASS |
| Noodle Ned | F works and he is beaten. Only tried after a Doctor-made second growth had ended the tutorial, so the tutorial's own Ned step still needs a clean run |
| Free trainer roll (Coach Lou) | PASS |
| Paid 2X EXP, money's own test | PASS: x2.03 for 898 s; the same receipt twice adds nothing |
| Lighting group in the main hall | PASS: at least half the lamps on in all 4 parts, fill 0.86 |
| Server script errors | 0 |

## Faults

| Grade | Fault | Goes to |
|---|---|---|
| **BLOCKER** | After a Growth Spurt your trainer is invisible until you next use a machine (2 of 2). Benny, the next boss, was invisible for minutes too. Cause in `GrowthFX`: it saves "hidden" as their normal look and puts that back last. Benny's link to it is read from the code, not watched | gui-modern |
| UGLY | Growth Spurt 1 is ready while you are on the squat rack, but nothing on screen says so. The card is hidden while lifting and comes back when you get off. A child who keeps lifting is not told to stop | coordinator |
| UGLY | About 5 s after the bench the tutorial line fades: no arrow, no GO button, only the small card top right | coordinator |
| UGLY | GO TO NED puts you beside Ned, but the prompt in view is a biceps machine's TRAIN (E); Ned's F was not visible in the pictures | coordinator |
| UGLY | Coach Dex's SKIP button covers the words GROWTH SPURT 3 on the card | gui-modern |
| UGLY | Squat rack: once plates are on, the plate hides the whole player | lifting |
| UGLY | After getting off the biceps machine its weight stack stands between the camera and the player | lifting |
| UGLY | The squat pit is very dark and the right wall is a flat black slab | coordinator (lighting) |
| UGLY | "UNTRAINED" over your head overlaps the bench's "Mid Chest 53%" diamond | gui-modern |
| UGLY | Neighbouring benches' plates and bars cut through your bar | lifting |
| UGLY | First spawn: the short floor arrow points left while the bench is straight ahead | onboarding (mine) |
| SMALL | MoneyCoach has no dressed body during loading; fine after PLAY | coordinator (bodies) |
| SMALL | Round floor shadows with nobody above them in the menu shots | coordinator |
| SMALL | Squat weight jumps from 45 to 255 lb within 10 reps: meant? | lifting |
| SMALL | Tap-hand stays up while the plate picker is open; "Press SPACE to leave to keep going"; music button cut at its right edge | gui-modern |
| SMALL | Ned's card says +250 coins while the counter rose by 1,000 (other rewards may have landed at the same time) | coordinator |
| SMALL | `ServerStorage` still holds 16 old backup folders; 150,172 instances in all | coordinator |

## Not checked yet
- Phone size, graphics 1 (above all the Pro side), a returning player with an old save.
- The new look, in every changed window.
- Shop texts for the Starter Pack, North Star and Saturday.
- The bosses add-on, a heavy cable machine, an arm-wrestling match, NPCs walking.
- The tutorial's Ned step in a clean run.
- Cannot be proven in Studio: thumb stick and jump button on a real phone.
