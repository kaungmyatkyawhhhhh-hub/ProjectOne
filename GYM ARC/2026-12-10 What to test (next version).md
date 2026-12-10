# What to test in v3617 (READY TO PUBLISH: batch 1 + 2 + 3 + live fixes)
Publish v3617 (NOT any older version), then shut down all servers. Test on PC + phone. Everything below was compile-checked only (no Play tests).

## Live-test fixes (v3595-v3617)
- [ ] Loading screen (v3612, phone): your avatar silhouette fills with colour, clear of SKIP and the %
- [ ] Set summary (v3613): small card after a set (reps, gains, NEW PR only if one), fades; not in the tutorial
- [ ] Gift Lift (v3614): 6 s fly-over intro once per session, tap skips; camera frames the yard
- [ ] Bars (v3617): Plate Shop BARS row (GYM / POWER / BLACK IRON / TITAN / JUGGERNAUT); on a squat rack with the GYM BAR add plates past 513 LB → creak + red line + toast opens BARS; bar droops near max, whips on heavy reps; LOAD BEST stops at max; Power Bar knurl reads up close; old save with 160s gets Black Iron free
- [ ] North Star sounds (v3611, phone): equip sound when the aura goes on; soft kit sound under each rep; sting on a CRITICAL and set end; a 2nd player's sting quiet; Store pick plays the set once. Silent = sounds still in moderation (wait, not a bug)
- [ ] North Star gauntlets (v3609): knuckle core + wrist wisps at idle; fist trails + sparkles while lifting; small hit flash per rep, bigger crit burst in time with the aura; meshes show in Play
- [ ] North Star aura (v3607): Polaris Compass on the back (no 2 spinning stars); glow + trails + sparkles while lifting; unleash every ~2.5 s (flash, ring, shards, floor sigil); crit = bigger flash + halo, head still visible; meshes show in Play (not boxes)
- [ ] Christmas (v3604-3605): Saturday 12 Dec item = FAIRY LIGHTS aura, Climb step 1 = BLIZZARD BOARD (back slot, crown stays on); both meshes show in Play (not boxes); Santa Hat / Frost Scarf / Candy Cane Aura say 'Christmas Pass'
- [ ] Serpent mesh (v3602): FIRST check in Play that the serpent shows at all (new mesh uploaded via Open Cloud; once before such meshes showed as boxes in Play). Then orbit the camera at rest and while lifting: no see-through neck, spikes or whiskers
- [ ] Christmas (v3601): Advent day 14 = 250 canes, day 21 = 2 DNA + 60 canes; Shop shows only Frost Titan, centred; owners still have Santa Hat / Gingerbread
- [ ] Serpent (v3599-3600): overhead lift + crit spam → stays level at the neck line, body swims, head never flips; rear-up short and only a little above the head
- [ ] Serpent: spam reps → stays up circling, no drop to the shoulders; glow + soft unleash every ~2.5 s while lifting; settles ~3 s after the last rep
- [ ] Leaderboards: walk away from REPS / POSING and back → one list, no doubled rows
- [ ] Coach Dex: buy the same boost 4+ times → keeps stacking
- [ ] Arm wrestling: red bar gone after every match end (win, lose, walk away, opponent leaves)
- [ ] Phone: speaker pill on the top bar opens the music player + volume

## FIRST: purchases (Studio Play, test purchases are free)
- [ ] Buy one Store pass, one coin pack, the Starter Pack: each gives the item (0 sales since 9 Dec; this proves buying works)
- [ ] Christmas Pass: PREMIUM button now shows and buys (new product)
- [ ] Genetics at 0 rolls: GET ROLLS shows 8,000 coins + 1 / 3 / 10 rolls (10 = new 699 product)

## Batch 1 (your test fixes)
- [ ] Deadlift + row PULL the bar; the bar never vanishes near the camera
- [ ] Plate list: xN counts on every plate, gold glow = equipped, white = latest; auto-best plates show their counts
- [ ] AUTO TRAIN sits above stamina
- [ ] Bodyweight stations (pull-up, crunch, dips): plate list up to 3 plates (dip belt / chest stack)
- [ ] Walking past a machine never seats you (only E / tap)
- [ ] Giant present celebration is quieter
- [ ] Leaderstats (Tab) open while on a machine
- [ ] Station floor: double white glowing outline + diamond on EVERY machine
- [ ] Arm wrestling: top bar stays
- [ ] JOIN GROUP button always top-middle under the top bar; chapter 1 is shorter
- [ ] Muscles grow while lifting (fresh save visibly bigger after the first sets); worked muscle swells in a set, settles ~45 s after leaving
- [ ] Legend save: a new star gives coins on the star card; every 5th star +1 Genetics roll; ★15+ tag changes colour every 5 stars

## Batch 2
- [ ] Blizzard start bells quieter; no Rush Hour pill anywhere
- [ ] Trainer rolls come from your best agency
- [ ] Gym buddy x1.5 + invite card
- [ ] Daily quests (3) + streak; all 3 done = +1 DNA on the claim line
- [ ] Store: each item once, "0/6 SET" plain text, bundles "Worth X · SAVE Y", no arrow under VIP, DNA x3 right after Starter/Premium
- [ ] MUSCLES is a side button, STATS is in MENU; MENU has PLATE SHOP + PUMP SHOP that open in place (buy from far away works)
- [ ] Physique: camera swings to your real body
- [ ] Like/favourite ask only after a PR / Growth Spurt, never in the first 10 min
- [ ] Pump veins on worked muscles from GS3
- [ ] Gym Meal in the Pump Shop (x1.5 EXP 10 min); beach stand opens the Pump Shop
- [ ] Showdown call only with the Yard, never right next to the present / Blizzard

## Batch 3
- [ ] GENES: old save converted to a named gene + a free NEW GENES roll; roll spin 2.5 s then 1 s, white names, one colour burst at the end, tap skips; pity bars n/60 and n/200
- [ ] Your gene changes your body (shoulders from GS1, shapes by GS4); gene name under your title for others
- [ ] Fresh save: after GS1 (off a machine) a card offers 5 free rolls; first roll spins by itself, then ROLL 4 MORE / LATER
- [ ] Perfect rep: works on lifts; not during a PR attempt; no glow arrows in the tutorial
- [ ] PR attempt (after 3+ min, first PR on a new plate tier): LOCK IT OUT! ~5 taps → NEW PR, rank inside the line, no RANK UP card; never with Auto Train
- [ ] Next small win line: "BLIZZARD IN 2:10 → 3x CANES" under 3 min
- [ ] Flex moment ~2 s after a Growth Spurt / Alter, tap skips; guide arrow hidden during the GS1 cutscene
- [ ] Phone: nothing overlaps, centre stays clear

---
(older notes below)

# What to test in v3560 (READY TO PUBLISH)

**v3560 = v3557 + v3558 North Star (head x1.4, ring off, smooth serpent turns), v3559 Store red square → '!' chip, v3560 no-outline plates.**

**v3557 = v3552 + v3554 wide-body fix, Store safe exit, stand head/face; v3555 black plate rim; v3556 Frost Titan accessories; v3557 2% spurt step. Do NOT publish v3552.**

**v3552 = v3551 + hotfix: North Star stand no longer touches your character (viewer look OFF, owner got stuck as the stand body).**

**Publish v3551 (the Studio's current save), then shut down all servers.** Everything since the live v3532 is in it: v3534 EXP bank, v3535 slower look, v3536 one GUI scale, v3537 machines, v3541 premium plates, v3543 plate gates, v3544 NEXT card + coins→Store, v3546 EXP leaderboards, v3547 coin packs, v3548 auras + EXCLUSIVE, v3549 PL details, v3550 North Star, v3551 tutorial text.

Owner tests; workers and founder never Play-test (owner, 10 Dec). The founder fills in the version number when the last worker sets "ready to publish". Test on PC, laptop and phone.

## Join
- [ ] The HUD comes in with one fade, nothing pops in one by one, no blank icons. (live since v3532)
- [ ] Older save: the EXP number jumps up once on join (EXP bank).

## EXP and growth
- [ ] EXP never drops at a Growth Spurt or Alter; STATS rows add up to the total.
- [ ] Muscles grow slower: an early save is thin and lanky (not wide/blocky); a spurt never makes you look thinner; Alter 25 looks as huge as before.
- [ ] Plates 100 LB+: no outline ring, one colour disc + chrome hub.
- [ ] Store: no red square next to the AURAS tab.
- [ ] Frost Titan skin shows all its armour pieces.
- [ ] The top-left "NEXT: <alter> · %" card is back, seated and walking, with SHOP/STATS/MENU under it, no overlap (PC + phone); never two NEXT cards at once.

## Machines
- [ ] PC: only Space leaves; WASD/arrows/clicks don't.
- [ ] Phone: the red STOP at the right of the AUTO TRAIN row leaves; the joystick doesn't.
- [ ] Shift Lock on, turn the camera, Shift Lock off: the lifter still faces the machine.
- [ ] AUTO TRAIN sits above the stamina card.

## GUI size
- [ ] PC looks as before; on the laptop the HUD covers the same share of the screen (smaller than before).

## Plates
- [ ] 100 LB and up: same shape as the 5-45 LB plates, metal/reflective, tier colours; shop/forge icons match.
- [ ] Buying a plate needs top-bar EXP + coins ("Needs 1.3M EXP"); new prices 100K, 150K, 225K, 340K, 510K, 760K, 1.14M.
- [ ] PLATE SHOP card / GO TO PLATE SHOP shows only when both EXP and coins are met.
- [ ] Coach Dex Plate Shop: EXP line reads "Total X / Y EXP" (no "Mid Chest"); button shows "% THERE" until met. Pump Shop row: "Needs … total EXP (you have …)".
- [ ] On a bar with a plate owned: LOAD BEST and the rack go up to the step your total EXP allows.

## Store, top bar, leaderboards
- [ ] Clicking the top-bar coins opens Store > Coins.
- [ ] Coin packs: Small < Medium < Large < Huge, Huge = BEST VALUE and the best coins per Robux. On your save expect ~252K / 1.11M / 3.02M / 9.74M (packs follow coins earned per minute, not your balance).
- [ ] TOP (Tab) shows each player's top-bar EXP, highest first. STRONGEST boards say "Total EXP", show Loading... then players (new board starts empty and fills as players join). MaxOut podium + RANKS ladder still say LB on purpose.

## Items
- [ ] Auras tab uses the new card design.
- [ ] Gingerbread, Frost Titan, Zombie show EXCLUSIVE (Items, Store, Coach Dex).

## North Star
- [ ] Lift, jump and sit with the serpent: no fast up-down jerks, no lag when walking.
- [ ] Walk to the North Star stand: you stay yourself. Stand + shop preview: bigger head with the smirk face, hair sitting right.
- [ ] Store from the stand: X, Esc, gamepad B and the Roblox menu each give you back yourself and the normal camera.
- [ ] The stand's waist looks slimmer (~60% of the shoulders).

## North Star (v3558)
- [ ] Walk in circles / zigzag with the serpent: no sudden 45° swings; serpent as big as before.
- [ ] Stand + preview head normal-sized (x1.4) with the grin; no gold band around the head anywhere.

## PL GUI details (v3549)
- [ ] Seated, PC + phone: every plate picture readable on its row (5 and 10 especially); x2 clear of 'LB'; star on Best; soft shine on the stamina bar; coins and LB count up; gold NEW PR after a record. Clean, not cluttered.

## Tutorial (v3551)
- [ ] A fresh save: tap anywhere to rep; the leave line says "press Space" on PC and "tap STOP" on phone; no REP / Record Lift text; growth lines point at height / rep flash / + numbers.
