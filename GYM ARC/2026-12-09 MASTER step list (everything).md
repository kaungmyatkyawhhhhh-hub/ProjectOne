---
tags: [gymarc, founder, plan]
created: 2026-12-09
---
# GYM ARC master step list: everything from the 9 Dec study + owner conversation
Owner rule: **one step at a time; the owner says when to continue.** Every item below came from the 9 Dec play study (5 top gym games + live GYM ARC v3291) or the owner's questions. Sources: `Research/2026-12-09 Gym games played - HUD, reps, bodies, store, rebirth.md`, `Research/2026-12-09 Why their games work and what we lack.md`, `Research/2026-12-09 Everything left from live play.md`, sheets `Research/gym_games_play_2026-12-09/vs_1…vs_7`.
UI rule for every item: our kit only, never code-drawn pills/tags/thin-ring circles; copy their structure, never their look. Map rule: never move the owner's hand-placed pieces.

---

## STEP 0: fix the live bugs, publish, verify
**Bugs (from live play)**
- [x] Crunch Bench camera inside the wall/ceiling, player invisible (v3412: cover test + frame boxes; v3427: crunch focus never under the floor, no 20-stud offset)
- [x] Camera goes through the roof near walls (pull-up, crunch) (v3412: RoofCameraClient also stops at big walls / glass; ceiling had no holes)
- [x] Squat Rack: camera behind the posts; the bar points at the camera instead of across the shoulders (v3412: front view from the open room, bar across)
- [x] Flat Bench camera straight top-down (rep can't be read) (v3424: 3/4 at chest height, 30° down, body-fit zoom; 4'0" checked, 7'0" not)
- [x] Pull-up seen through a window/wall, player tiny (v3412: camera stops at the Pro Gym glass; sweep: pull-up 14-15/15 body parts seen, no blocker; size = hold-3 body-fit zoom. Re-check live after the publish)
- [x] Title screen camera half facing a brick wall (v3412: Shot1_XmasTree moved out to the yard; PLAY push-in patch = step 1)
- [x] Stuck against a window after leaving a machine (v3412: MachineService freeExit = nearest free floor spot; live case not reproduced exactly)
- [ ] Walking past a machine seats you (it put me on the Pull-Up Bar on the way to the Winter Yard) (10 Dec: v3537 machines no longer leave on walking; re-check seating-on-walk-past live)
- [x] "What will you train next?" auto-picks in 5 s with no way out → add "Walk around", no auto-pick (v3421: picker closes with no pick; PICK A MUSCLE button + glowing machines)
- [x] Store › Skins: TRY ON covers the Buy price (✅ live replay v3433)
- [x] Name tags cover the CHRISTMAS STRONGMAN banner at spawn (v3421: tags hide over BigBoard banners)
- [x] Plate picker shows on body-weight machines (Crunch, Pull-Up) (v3421: BW machines keep - / +, no plate strip)
- [x] Mega Gift Lift: no prompt/timer/meter on walk-up → walk-up panel + a ProximityPrompt at 8-10 studs (v3421 panel within 45 studs; v3429 kit JOIN GIFT LIFT prompt, 9 studs, 22 studs out on the path, E puts you on the pad, off while on the pad)
- [x] STOP button stuck on screen after the tutorial set (founder found) (re-checked v3463, fresh save: set ends, auto-leave, STOP hides, ABS pick seats you, STOP back on the Crunch)
- [x] GUI flash on join (worst after SKIP): HUD/windows show for ~1 s before/between the loading screen and the title, or images pop in blank (owner, 9 Dec live). Fix: every game ScreenGui hidden until the loading screen hands off; the cover stays until the HUD is built + kit images preloaded, then one fade (v3453: cover holds until the HUD is built + icons in, HUD switched on under the picture after a SKIP, ONE fade; Roblox list/toolbar/chat off under the cover; strip Research/join_flash_2026-12-09/)
- [x] Loading screen's own first second: the night gradient + snow (reads as a starfield) and the typed wordmark, then the picture + 3D logo pop in at ~1 s → solid picture-blue frame, logo + art preloaded side by side, each fades in once loaded (0.25 s), no typed wordmark ever (v3465; shots Research/join_flash_2026-12-09/start_frame_v3465_*.jpg)
- [x] Thin Christmas decor pushing the camera (v3424: 120 thin StarterGym.Xmas parts CanQuery off)
**Small live details**
- [x] A floating black diamond-plate slab in the air near the crunch/pull-up corner (v3429: it was a ceiling duct seen from a camera at ceiling height, hanging 0.6 below the ceiling; all 6 ducts now flush, straps re-banded, MapAudit Structure/Showroom clean)
- [x] Ornaments / pendant lights clip into the camera near walls (v3424: DecorLensFade hides decor within 2.2 studs of the lens; pendants: PendantCameraFade)
- [x] Other players' name tags float inside the squat rack, over the bar (v3431: another player's plate hides while they're on a machine, player attribute OnMachine; code-checked, needs a 2-player live look)
- [x] Two players overlapping on one bench (v3431 check: not a bug. MachineService already refuses a taken machine (prompt off + occupant check); the shot was a 2nd player posing on the floor beside the bench)
- [x] "GO TO SQUAT RACK" button still showing while you stand at the rack (v3431: hidden within 12 studs of the target's standing spot, back when you walk away; tested in Play at the Flat Bench)
- [x] "Get back on the X and finish your reps!" banner nags while you walk away (v3431: shows once, 20 s after leaving; arrow/marker/GO TO still lead back meanwhile; code-checked)
- [x] First-rep card says "+100 coins" while the pops show +3.5K/+3.7K (v3431: "Bonus: +100 coins! Every rep gives EXP." The pops are EXP, the card's coins a separate gift)
- [x] Physique 38% vs Growth Spurt 37% for the same goal (v3431: StatsClient uses the strip's sum, Muscles.Shown, so both show one value)
- [x] 3rd plate (yellow, "x1") cut off at the bottom of the plate picker (v3431 check at 667x375: the v3 bottom strip shows 5/10/25/45/100 whole; the next plate's edge is the scroll hint. Fixed by the strip, no change)
- [x] Night in the Winter Yard very dark on screen (great-xmas-event, v3433: YardNightClient night grade inside the yard + 6 lamps 1.6/24 + gift-lift NightFill + 19 fence StringGlows; shots Art/WinterLegend/yard_night/)
**Money bug**
- [x] Plate Shop: 72 buy taps → 1 plate bought in a week. Buy one by hand: bug or price wall? (v3429: PRICE/EXP WALL, not a bug. Bought 100 LB by hand in Play; the next tier shows a grey "NEED 237M MORE EXP" button. Pump Shop strip BUY also now says "Needs X EXP" instead of a green button)
**Release + verify**
- [x] Owner OKs the publish → the founder publishes (owner publishes himself; v3506, v3532 published 10 Dec)
- [x] Replay live (game-study session): tick every bug above with screenshots (9 Dec, server PlaceVersion 3433 checked in console; shots `Research/gym_games_play_2026-12-09/replay_v3433/`)
  **Live replay v3433 results**
  - ✅ Title screen: avatar in the gym, no wall (01)
  - ✅ Walking past the squat racks / deadlift did NOT seat me
  - ✅ STOP: button goes away, no "What will you train next?" auto-pick (09)
  - ✅ Store › Skins: TRY ON no longer covers the price; skin shown on a body (10). Store opens on PASSES (11)
  - ✅ Gift Lift walk-up panel: "Lift the giant present! Stand on the pad · starts in 4:36" (12). Yard bright in daytime
  - ✅ Gym Menu now 8 items (17); BLIZZARD server event live with timer (18)
  - ✅ (v3443 hotfix, rom-scale: LiftFramingClient counted its own camera offset again on near-identical writes, 3.6 → 38 studs; now fixed + a wall/floor guard every frame; 5 machines × 10 reps clean) ~~NEW #1 BUG: set camera leaves the player on every machine~~ (Squat, Deadlift, Incline). Idle on a machine = stable; after a rep the weight auto-jumps (275→315, 365→405→455) and the camera swings ~90° and keeps moving: through the brick wall into the yard (Incline) or under the gym floor (Squat/Deadlift, screen shows sand/brick terrain). Happens with slow and fast reps, by rep 2-4 of every set (05-08). Reported to founder.
  - ⚠️ Name tag still drawn over "CHRISTMAS STRONGMAN" from some angles (faded, not hidden) (03)
  - ❌ Physique still shows bars 62% vs "Next: Alter 1 61%" on the same screen (04)
  - ❌ Gift Lift pad hard to find: the panel says "Stand on the pad" but no arrow/beam points to it; couldn't find the pad or the JOIN billboard in ~3 min of walking
  - ❌ Yard: camera goes inside the big candy cane / a Christmas tree when turning (whole screen green) (13)
  - ✅ (ui-polish v3457) Coach Lou follower walks inside/against the player all the time (overlap)
  - ✅ (ui-polish v3457: only after a PR/Growth Spurt, never within 8 s of a teleport) Roblox "Favorite GYM ARC?" prompt fires right after the Store's COACH DEX teleport (14)
  - ✅ (ui-polish v3457: button opens his shop, 1st E opens it, tip avoids buttons, SKIP inside the tip) Store COACH DEX button teleports to the counter instead of opening the screen; 1st E = a quest line, 2nd E opens Dex; coach tip box covers the Dex bottom row (15)
  - Not re-checked this run: Crunch/Pull-Up/Flat Bench cameras (the set-camera bug blocks reading them anyway), plate picker on body-weight machines, decor fade, ducts, STOP after the tutorial set (account is past the tutorial)
  **Live replay v3465 results (9 Dec, game-study; shots `Research/gym_games_play_2026-12-09/replay_v3465/` 01-18)**
  - ✅ (v3479 hotfix, rom-scale: cause = Roblox FOLLOW camera mode (phones' default) chasing the character while lift framing shifts the focus; camera modes now Classic; reproduced + fixed in Studio) ~~Set camera STILL leaves the player on all 3 machines, 12 reps each~~ (Bicep Curl 85→100 LB weight-up at rep 4; Flat Bench NO weight-up, stays 95 LB; Incline 315 LB, no weight-up). The swing starts at the CRITICAL / PUMPED moment (rep 4-6), then the camera keeps moving: around the room to the North Star pack (curl), out through the window into the snow (flat bench, reps 6-12), out through the wall (incline, reps 7-12). It does not come back until STOP. So the trigger is the pump/critical camera move, not only the weight-up (04-06)
  - ❌ Name tag still over the banner: a nearby player's full tag (★5 LEGEND / WORLD BREAKER / ALTER 21) drawn opaque over "STRONGMAN" from the spawn (07)
  - ❌ Physique: three different "ready" numbers on one screen: big 89%, "NEXT: ALTER 1 95%", and "Needs 100%: Core 74%" (08)
  - ✅ Loading: starts on our loading screen (height bar 4'0"→7'0", "LOADING THE GYM…"), SKIP appears at ~38%; SKIP at 92% = clean cut to the title, no flash; loading→title without SKIP = crossfade, no flash (01-03). Before it: ~2 s of Roblox's own join card (not ours)
  - ⚠️ PLAY → gameplay is a cut, not a glide (step 1 item)
  - ❌ NEW: the Coach Dex objective card shows a flat blue square where the coach portrait should be (image missing) (09)
  - ✅ FIXED v3484 (ui-polish): the photo sat inside the portrait's ViewportFrame, where Roblox no longer draws 2D images; it now sits on top of the frame (3D Dex copy as fallback). Shots `Art/UIPolish/hotfix_v3465_9dec/` 00-01
  - ✅ COACH DEX: one E opens the screen now; no favorite prompt after the teleport this time. ⚠️ the coach tip box still covers the bottom row / buy area (10)
  - ❌ Trainers: SKIP still sits on EVOLUTIONS, tip covers UNEQUIP/EVOLVE; Coach Lou LV6 shows the same +12% EXP / +8% stamina as LV2 (leveling shows no gain) (11)
  - ✅ FIXED v3484 (ui-polish, PC 1354x801 fresh save): SKIP inside Dex's box, box clear of every button (placer now runs for every step); boost lines show one decimal (LV6 = +12.3% EXP / +8.2% stamina; a level adds only MaxLevelBonus 10% at LV20). Shot 04
  - ✅ Coach Lou fades (see-through) when he's inside the player (12)
  - ✅ (v3479: black block = Titan sign's SurfaceGui left drawn when its plate faded, now hidden with it; pines fade checked in Play) ~~Yard camera still goes inside trees; a black block fills a corner when turning near them (13)~~
  - ⚠️ Gift Lift: booth visible from the door, "Stand on the pad" panel works, "You're on the pad!" works; NO beam/path and no JOIN prompt seen on the walk in (14)
  - ❌ NEW: during the Gift Lift the LIFT! button sits UNDER the GO TO BENNY button and the hotbar (only its top edge shows); tapping the screen counts nothing (0/90). The event then ended with no result screen, no payout, no sound; coins unchanged; panel just reset to "starts in 9:53". No fly-over intro (15-16)
  - ⚠️ Walking camera zoomed out rides into the ceiling ducts / lights (18)
  - Sound (clip `Audio/competitor_clips_2026-12-09/gymarc_v3465_join_to_play.mp3`): ✅ music ~9 dB lower (p90 -26 vs -17.6 dB); ✅ title/loading now has music (-36 dB); ❌ after PLAY ~17 s of total silence then ~30 s near-silent (-52…-60 dB) before gym music; ⚠️ one ~25 s quiet stretch (-46…-49) in the track; ❌ no volume slider (player = prev / pause / next / genre "PHONK") (17); ❌ Gift Lift event has no music/sound of its own
  - ⚠️ Not done: fresh-player first minute. This account is 6'0" (past the tutorial) and I can't make a new account; needs a fresh account from the owner, or a Studio test with a reset save
- [x] In the same replay: open our Trainers + Coach Dex screens live and compare them with Gym League's trainers (16): ours = "OWNED 1/400", one card in an empty grid, no locked trainers shown, so nothing to chase (Gym League: "Collection x/27" with every locked trainer as a big render + its boost). SKIP button sits on top of EVOLUTIONS; coach tip covers UNEQUIP/EVOLVE; tutorial tips still show to a 6'0" veteran. → step 3 "Trainers as a collection"
- [x] In the same replay: record ~3 min of sound per game (ours + the 5), loopback (`Brain/Skills/play-roblox/rec_loop.py`), compare with `Audio/sound_table_2026-12-08.md`: music (any? style, volume, per area), rep sounds (clank, grunt, pitch climbing in a set), reward sounds (PR, level, rebirth, coins), UI clicks, store, event countdowns
  **Done 9 Dec** (60 s clips: `Audio/competitor_clips_2026-12-09/`). Loudness = mostly the music:
  | game | music | loudness (p90) | tone | notes |
  |---|---|---|---|---|
  | GYM ARC | phonk player in top bar (NIGHT DRIFT, AURA/LOST/SHADOW/67 KID PHONK) | -17.6 dB (loud) | bright/trebly (57% highs) | ~70 s cycle with ~10 s near-silent dips (-47…-60 dB) = dead air; ~45 s silent on title/loading |
  | Power Lifters | music player top-right (LABUBU HARDSTYLE), skip/pause/volume | -18.0 | mid-heavy | steady, no gaps |
  | Gym League | loud, steady | -14.9 (loudest) | even | server event (School Competition: letterbox, ROUND 1/3, GO!) adds its own sounds |
  | Winter Arc | phonk player top-left (PHONK SOMBRIO) with skip/pause + volume slider | -32.4 (quiet) | bright | music sits under the game sounds |
  | Gym Star | background beach music + EVENT RADIO boombox in the world | -25.5 | mid-heavy, warm | reward claim popup sound |
  | Muscle Legends | quiet background | -30.3 (quietest) | mid | lift clicks + "+9 Strength" pop |
  → Takeaways: (1) we are as loud as the loudest two; Winter Arc / Gym Star / Muscle Legends keep music ~10 dB lower so rep/reward sounds stand out → drop our music ~6-8 dB under SFX. (2) Our track loop has ~10 s silent gaps; theirs don\'t → crossfade or pick loops without dead air. (3) Ours is the most trebly → softer/warmer mix. (4) Add a volume slider to our player (Winter Arc, Power Lifters have one). (5) Title/loading screen is silent ~45 s → title music. Limits: the meter can't separate rep clanks from music; listen to the clips for rep/grunt/pitch.
  **Sound fixes done 9 Dec (v3460, winter-gyms):** [x] music -7 dB under SFX (Music group 0.22→0.10; title stays 0.22) · [x] dead air: no silent stretch inside any radio track (scanned at 4x); cause = the next track only downloading when the last ended → next track preloaded + a dead-air guard (2.5 s near-silent → next track) · [x] warm EQ (Music group High -6, Low +1) · [x] volume slider (Settings Music row, kit bar + gold kit handle, PC + phone; skip already existed) · [x] title music: the menu track is now the first download (was queued behind the logo/art/icons); plays at t 1.4 s in Studio. Not checked on a live server.
  **Live v3465 follow-up (v3487):** [x] gym music within ~1 s of PLAY (title track holds until the gym track plays, then crossfade; first tracks preloaded on the title; NIGHT DRIFT starts at its drop, 12.5 s) · [x] volume slider inside the top-bar music player (kit card under the pill)

---

## STEP 1: the first 5 minutes (5-min stay 37.5% → 45%)
**Start of the game**
- [x] After PLAY: the camera glides into the gym (now it cuts straight to a busy HUD) (v3437: from the live menu view the camera pulls back under the fade and pushes in to behind you over 1.3 s, HUD fades in at 70%; sampled every 0.1 s, nothing between camera and head, lens never inside a part)
- [ ] Optional: a short "why" intro like Gym League's story (bullied kid → gym), skippable
- [ ] Coach NPC with a step bar + green chevrons on the floor for the first steps (Power Lifters' Garry Wheels), skippable (STILL OPEN; now teach: tap anywhere to rep, Space/STOP to leave)
- [x] Worst tutorial steps: 03 walk to the bench (9% lost), 09 2nd muscle (10.4%), 12 GS1 step (9%) (v3441: 03 new players start 7 studs in front of the Flat Bench, facing it (old spot faced an empty corner after the 8 Dec layout); 09/12 the three picked muscles are 3 reps each, were 5. Full removal of the 3rd muscle left as a follow-up: it touches the pick-order logic. Fresh-save start spot not seen in Play (test save stayed existing))
**Numbers (owner: "in other games the number changes slowly at start. for us its opposite")**
- [x] Small real units per rep: "+1 STR" / "+0.2 cm chest", rising off the worked muscle (Winter Arc "+0.69 cm LATS", Gym League "+1") (v3441: one small number per rep (main muscle only; first rep = +1), every EXP display in small units (Muscles.FormatSmall), set end says "+N CHEST · +X cm taller")
- [x] Display-first, so saves don't break (v3441: saves keep big EXP; only shown numbers are divided; quest goals left in big units on purpose)
- [x] Soften the diminish factor in the gain formula (v3441: FADE from Growth Spurt 6 until Alter 2 only, blends 1/(1+L/100) back to live by L346; GS1-6 unchanged so no goal retune; sim GS6->A1 25->15 min, A1->A2 82->57)
- [x] Each Growth Spurt / plate tier / aura shows its multiplier ("gains x3!") so numbers speed up (v3441: plain outlined line under STOP: GROWTH / GYM / ALTER / BOOST / PLATE xN; a part that grows flashes gold + bounces)
- [x] Height in the top pill must move (it stayed 4'0" for 9 min) (v3441: GrowthSpurts.LiveHeight creeps 40% of the next spurt's gap with your progress, 0.4" steps; avatar follows)
- [x] Economy check first (Calc pace, plate prices) (Calc/number_curve_sim, number_curve_kidsim, plate_wall_check, fixb_gate. v3441 plate wall: Fix A buy = one main muscle at the tier's first step (old total rule still counts), shop shows "Chest a / b EXP" + "NN% THERE"; Fix B plates on the alter ladder 346..880 at x1.07 a tier, a step still pays the old x1.9 once a muscle meets its old gate. Gate: no level pays less, Alter 15 -12.4%)
**Body**
- [ ] Your body grows a little after every set (muscles scale with their %); the height jump stays for the Growth Spurt (10 Dec: slower look v3535 grows with every set by proportions; check live)
- [x] Starter body looks clearly weak (theirs: stick figure, chubby belly), so growth reads (v3535: starts at 10% of the full look, owner check)
**Animations + cameras (all lifts)**
- [x] One side 3/4 camera per machine; the player fills ~40% of the screen; never inside geometry (v3474 rom-scale step 1B: standing lifts pick the clear angle closest to 30° off the face, back views and bars pointing at the lens cost points; Incline now framed as lying; sweeps: starter gym 4'0" + Pro/PL gyms 6'0", every bar ≥61° across the view, 12-15/15 body parts seen) ⛔ DROPPED 10 Dec: owner removed machine cameras (dizzy); plain Classic camera, roll 0
- [x] Full range of motion on every lift (4 of 5 games do it): bench chest → lockout, squat full depth, deadlift crouch → stand (body drops ~40%), pull-up hanging → chin over bar, curl hanging → shoulder (v3474: squat ~parallel, deadlift bar 29% of height, pull-up chin to the bar (30% body travel at 4'0"), leg press feet 25%)
- [x] Rep time ~0.6-0.8 s (v3474: 0.75 s; XP/rep, stamina/rep, AUTO REP gap and quest counts scaled so pay a minute is unchanged; EXP display unit follows so a first rep still shows 1)
- [x] Squat bar across the shoulders, not pointing at the camera (v3474: bar 67° across the view at 4'0")
- [x] One clear per-rep body signal: the worked muscle flashes/glows for a beat (Gym Star white flash) or a "+cm" chip (v3474: warm-white Highlight flash on the pumped parts at lockout, 0.15 s, pooled, no number)
- [x] Heavy lifts: a grind phase ("BRACE… GRIND IT UP!… LOCKED OUT!", Winter Arc) so heavy feels heavy (v3474: first rep of a heavy-tier or non-green weight: +1.5 s press, BRACE → GRIND IT UP! → LOCKED OUT!)
- [x] Clank pitch climbs a little per rep in a set (check it's live) (v3437: it was tutorial-only. Now your clank and rep tick climb +1.5% a rep through every set (reset each set), with a smaller random spread; Play: clank 0.97 → 1.055, tick 1.00 → 1.10 over 8 reps)
**On-machine HUD (ours is already strong, keep it)**
- [ ] Keep the centre ~40% clear for the body (PL layout v3514-3524: plate list right, card bottom-left; check centre on phone)
- [-] ~~Hide the left menu stack while lifting~~ ⛔ owner 10 Dec: side buttons and the WHOLE top bar stay while seated (v3531)
- [x] One big "REPS · KG" readout in a corner (Power Lifters) (✅ '8 Reps' + 'xxx LB' bottom-right, v3514)
- [ ] The 2-3 worked muscles with % under the player, a "+" lifting off each rep (open; not built)
- [x] Weight picker in one strip, the selected weight lit (kit art) (✅ PL-style plate list, v3514; premium 100 LB+ plates = same design, better finish, building)
- [x] Stop = Space + a small kit Leave button (✅ v3537: only Space/jump leaves; phones get a red kit STOP; no REP button, tap anywhere)
**Map (within the owner's layout)**
- [ ] Fewer ceiling decorations / more camera room
- [ ] A calmer palette around machines (now everything glows: string lights, garlands, rainbow plates, red brick)
- [ ] Only the next machine glows + floor chevrons (instead of the big GO TO button)
- [ ] One clear aisle kept free of objects
- [ ] Machines read as rows with an aisle, not scattered
- [ ] 1-2 big landmarks visible from spawn
- [ ] Short, open walks; you see where to go from spawn

---

## STEP 2: the middle game (where players who stay leave)
- [ ] Benny wall: 65% never beat Benny after GS1. Check the logging first (two funnels disagree), then fix
- [ ] GS2 → GS3 loses 71% with no single wall → re-check after the number curve
**PR moment**
- [ ] A 2-s camera swing to the side, "NEW PR: 95 LB" card + sound (Winter Arc: viewfinder + REC, camera push, "LOCK IT OUT!" mash bar, "NEW PR! 170 KG")
- [ ] "NEW PR REACHED! Incline Bench • 20KG" toast style (Power Lifters)
- [ ] Set summary on leaving a machine ("+3 lb · 4 reps · Chest 81% → 86%")
**Growth Spurt (rebirth)**
- [ ] Shows the prize: your body now vs after, height gain, Beach Gym card
- [ ] KEEP vs RESET columns + 4 "what's new" cards (Winter Arc) → 10 Dec: NOTHING resets now (EXP bank v3534, LEGEND): show what you GAIN instead of KEEP vs RESET
- [ ] Requirements as real lifts (+ a boss, like Winter Arc's Shades Gary)
- [ ] A 3-s cutscene (Muscle Legends: orbit camera, gold burst, "REBIRTH!", new multiplier, gems fly in)
- [ ] Something new to do right away (a new area, plate or skin)
- [ ] One percentage, not 38% vs 37%
- [ ] Rows: replace the plain red "CORE" text tag with kit art
**Physique / stats**
- [ ] Physique shows your own avatar, not grey mannequins
- [ ] STATS view: bigger labels that don't sit on world objects
- [ ] GYM MENU with only 1 item (MUSCLES) → fold it or fill it

---

## STEP 3: longer sessions (session 7 min → what makes CCU)
- [x] AUTO TRAIN / idle training so kids can leave it running (✅ AUTO TRAIN exists; v3536 sits above the stamina card)
- [ ] A server event every 10-15 min that everyone sees: ring timer + JOIN + "x/20 lanes" (Power Lifters Sled Push)
- [ ] Gift Lift full event: a letterboxed fly-over intro with 4 captions, a HUD meter + timer, a payout popup, a brighter night yard
- [ ] Free gift payout popup + sound (now silent: a few coins, timer reset)
- [ ] A long goal always on screen: a pedestal at spawn with a title + belt and your own % bar (Power Lifters' Celestial Titan + Titan Belt), a top player training next to it → with endless stars: show your next star + the ★ ladder (LEGEND/ICON/IMMORTAL) at spawn
- [ ] Rank title ladder over every head, readable by others (Power Lifters: 13 titles, Untrained → Celestial Titan; ours shows only TINY/ROOKIE) (partly: ★ tier colours + LEGEND/ICON/IMMORTAL from ★5/10/20, v3389)
- [ ] Status on the machine: more plates loaded = visible flex others see (Power Lifters: ~25 plates a side, sparks at the collars)
- [ ] Upgradeable bars (owner 9 Dec, his design: the bar is a LOAD LIMIT that bends near its limit). Barbell lifts only. Steel (free, ≤45 LB, 8 a side) → Iron 15K (≤140 LB, at the 100 LB plate ~124 min) → Titanium 30K (≤180, ~196 min) → Ember 45K (≤220, ~243 min) → Frost Prism 60K (240 LB, 10 a side, ~259 min) → existing LEGEND BAR at ★1. Bend = load ÷ cap from 60%, with a spring whip on each rep (sleeves rotated by CFrame; no new mesh). At the cap the plate chip locks with "needs Iron Bar"; never a break; separate from TOO HEAVY. BARS tab in Coach Dex's Plate Shop; a look + BIG REP mesh VFX per tier. Iron Bar in the Starter Pack = owner option. Check plate + bar coin prices first. Waits for the set-camera fix. See [[2026-12-09 Upgradeable bars - study + proposal]] → re-check Iron/Steel bar prices against the NEW plate prices (x1.5 a tier, 10 Dec)
- [ ] Top-tier bodies: shoulders ≈ 2.2-2.5× head width, waist ≤ 60% of shoulders, traps to the jaw, a V/X shape from the front (slower look keeps Alter 25 = today's look; waist ~66% still open)
- [ ] Per-rep muscle glow (if not done in step 1)
**Collection / trainers (Gym League)**
- [ ] Trainers as a collection: "Collection x/27 (0%)", locked ones visible as big muscular renders on coloured tiles, a clear boost number on each (Diamond 5x)
- [ ] Our own original characters in a meme/anime spirit kids recognise (no copied IP)
**Coming back the next day**
- [ ] A 7-day daily reward popup (Muscle Legends; Gym Star 9 Dec: on join, Online / Daily / Weekly tabs, day 7 = a big trainer)
- [ ] A pity / guaranteed-rare bar that saves progress (Power Lifters: Legendary 1/75, Mythic 1/150)
- [ ] Limited-time timers (Gym Star LIMITED, Advent); our Advent works (431 opened / 410 claimed)
**Small good details to copy (in our style)**
- [ ] A loading screen silhouette that fills up as it loads (Gym Star)
- [x] An in-game music player (Power Lifters) — ours already has one (top bar); volume slider added in Settings 9 Dec (v3460), skip already in the pill + Settings
- [ ] A guide path to the goal (Gym Star purple path)
- [ ] A Top 100 rebirth board (Gym League) → our Star board is the real version now (endless stars, ~10 min a star)
- [-] ~~An upgrade tree from rebirth tokens~~ ⛔ no rebirth/reset in GYM ARC any more (10 Dec); if wanted later, base it on stars

---

## STEP 4: money, likes, social
**Store (91 opens → 1 buy tap a week; payer rate 0.21%, median 0.35%)**
- [ ] Each item shown once (now the left panel + big centre card repeat it on every tab)
- [ ] No code-drawn pills: "1ST BUY +2 ROLLS", "0/6 SET", "DAILY DEAL · 16h 27m" → kit art
- [ ] "Separately 347/498" with a strikethrough / the saving shown
- [ ] Remove the stray green arrow under VIP
- [x] Skins shown on a body, not a texture in a thin-ring circle (✅ replay v3433)
- [x] Open on PASSES, not BOOSTS (✅ replay v3433)
- [ ] Top 2 passes as hero cards with a lit character render on a sunburst (Winter Arc VIP 249 / 2X Strength 199, BEST VALUE / POPULAR), the rest as one row of medallion cards
- [ ] Gift on every pass (we have it, keep it)
- [ ] One pass also buyable with in-game cash (Power Lifters' Auto Lift: 450 R$ OR $450,000)
- [ ] Offers at the moment of need as tap cards (Gym Star shows Auto Train after a few reps). Never auto-open a Robux prompt (Strongman did)
- [ ] Fair pressure tags in kit art: LIMITED timers, "x LEFT", BEST DEAL
- [ ] More rolls for sale once free rolls are used (when a roll layer exists)
**HUD: reasons to tap (they have many, we have Shop/Stats/Menu)**
- [ ] Daily Reward, Quests, Codes, Rewards/Spin, Friends buttons, each with a red "!" dot when something's new
- [ ] Coach Dex / Pump Shop reachable from the HUD, not only inside the store (10 Dec: Store footer links removed by owner; both shops still open from their world counters + the Coach Dex objective card; a HUD/MENU entry is still open)
- [ ] A "what's new" popup on join (Muscle Legends' Updates)
- [ ] Your key muscle stats always visible (Gym Star top bar)
- [ ] Keep the screen centre clear: the objective banner (top-centre) and GO TO (bottom-centre) sit where they keep it empty
**Likes and social (likes 68% vs their 83-97%)**
- [ ] A like prompt right after a PR or Growth Spurt, never at the start
- [ ] A better invite card (0.9% taps)
- [ ] Friend boost (Gym Star "Friend boost +0%") / Clubs (Power Lifters)
- [ ] Group-join reward: Gym Star (9 Dec) = a world board "Join Gym Simulator Club and like the game to earn rewards!" next to a chest at spawn; Winter Arc = "JOIN GROUP · FREE" button top-centre of the HUD. Copy the idea (chest + board in our style)
- [ ] Rewarded ads: Gym Star shows a world screen "Watch and earn: get this item after an ad" (Roblox rewarded video). Weigh it for us

---


## Added 10 Dec (owner session): new systems + what to check
- [x] Endless stars: a star every ~10 min of training at any count (v3532, published)
- [x] EXP never drops at a Growth Spurt/Alter: EXP bank (v3534, not published)
- [x] Slower muscle look by proportions, 100% at Alter 25, a spurt never thins the body (v3535)
- [x] One GUI scale on every PC screen (laptop = PC look); AUTO TRAIN above the stamina card (v3536)
- [x] Shift Lock never turns a seated lifter; only Space/jump leaves; phone STOP (v3537)
- [ ] Premium 100 LB+ plates: same design as 5-45 LB, better colours + reflection (plates session, building)
- [ ] Plate gates = total strength EXP (top-bar number); prices x1.5 a tier from 120 LB (plates-too-heavy, building)
- [ ] Test place "GYM ARC [TEST]" for the new Tester (owner sets it up; optional Tester-only test tools)
- [ ] Owner tests the next version on PC + laptop + phone (workers no longer Play-test)
- [ ] Tutorial/guide text: still mentions REP / STOP / Record Lift anywhere? (check after the publish)

## STEP 5: ads (only after D1 ≥ 10% and 5-min stay ≥ 45%)
- [ ] Data read 10-11 Dec: D1 of the 7-9 Dec cohorts, 5-min stay per day, funnels for new players only (due now)
- [ ] The $20 run: peak 31 CCU for ~3 min; only $6 delivered in 7 h, CTR 4.6% (good) → fix bid/targeting
- [ ] Read the thumbnail home test after ~7 days
- [ ] Only then spend again

## STEP 6: later
- [ ] A random-reward prestige layer (our GENES tab is locked): a rarity table, a 2.5-s spin through rare names, a pity bar, a BODY effect, the name shown under your title (Power Lifters)
- [ ] A big server event everyone joins with JOIN
- [ ] Muscle Legends-style gyms gated by rebirths / pets or eggs (weigh it)

---

## Why (for the record): our CCU
CCU ≈ players per day × minutes each ÷ 1440 → ~1,300 × 7 ÷ 1440 ≈ 6-9. Roblox gives free traffic to games that keep players (D1 7-9% vs top 15%, 5-min stay 37.5%, likes 68%). The ads pointed at the old build v3291. Their games are years old and have long idle sessions.

- [x] (v3463, rom-scale) Winter Yard walking camera inside the candy cane / pines: trees, pines and canes (big ones too) fade on your screen when the lens is in them, and go see-through (0.7) while between the camera and you (DecorLensFade)
- [x] (v3484: clear spot at 100/85/72% size, else least covered; PC checked, shots 02-03; phone not yet re-shot) (found v3463 final sweep) Coach Dex shop GEAR tour tip at 844x390 / 667x375 covers 3 locked plate cards + the requirements panel ("least covered" spot; no clear spot on phone) -> ui-polish / TourClient
- [x] (v3484: the guide box measures the right column's real left edge and stays 16 units clear; PC measured, phone not re-shot) (found v3463) Coach Dex's "Beat BENNY" line at 844x390 overlaps the TODAY'S QUEST card's left edge (top right)

## Added 10 Dec late: boredom + 1k CCU study (founder routed)
Study: [[2026-12-10 Boredom + 1k CCU study]]. Long grind stays. Next batch (after the current fixes are published):
- [-] ~~#1 Server Lift-Off~~ DROPPED 10 Dec (owner: Blizzard already; old LIFT-OFF removed in v3511)
- [ ] #2 Trainer roll heartbeat (free roll every quarter bar, coin rolls, Coach Dex %) → coachdex-prompt
- [ ] #3 First 3 minutes (bench start live? beach lessons cut, one hint at a time) → gym-arc-funnels (current batch)
- [ ] #4 Gym buddy x1.5 + invite card fix → playtime
- [ ] #5 3 daily quests + swap + 7-day streak (trainer day 7) → progress-bars
- Food: only a simple meal buff if ever; full calorie system rejected (owner: too complex). Filming: later.

## 10 Dec late: STEP 2-4 routing (founder)
Covered by batches: Benny wall = logging artifact (no fix needed); PR moment = batch 3 PR ATTEMPT; Growth Spurt prize/cutscene = batch 3 FLEX MOMENT; server event = batch 2 Lift-Off (Blizzard); trainer collection x/23 + more rolls = batch 2 roll heartbeat; 7-day daily = batch 2 daily quests streak; friend boost + invite card = batch 2 gym buddy; group join = batch 1 JOIN GROUP; per-set body growth = batch 1 muscle curve + pump.
Routed to batch 2 (polish/fixes): Store items (once, kit pills, saving shown, stray arrow, fair tags) → store-pass-hero; Physique own avatar, STATS labels, GYM MENU, CORE tag, HUD entry for Coach Dex/Pump Shop → ui-polish; like prompt after PR/GS → gym-arc-funnels.
Still open (held, owner's no-overstimulation rule): set summary card, pedestal/star ladder at spawn, rank titles over heads, upgradeable bars, Gift Lift full intro, loading silhouette, guide path, what's-new popup, rewarded ads, cash-buyable pass, hero pass cards.

## 10 Dec late: full pass, STEP 0, 1, 5, 6 routing (founder)
- STEP 0 'walking past a machine seats you' → machines session, end-of-chain hold (seat only via prompt).
- STEP 1 'body grows each set' → batch 1 muscle curve + pump. 'Keep centre ~40% clear on phone' → owner test list. Held (no-overstimulation rule / owner's map): 'why' intro, coach + floor chevrons, worked-muscle % under the player, all Map items (owner hand layout is truth; owner decides).
- STEP 5 data read 10-11 Dec → gym-arc-funnels (baseline for batch 2). Ads/thumbnail test/spend: owner, after targets.
- STEP 6: server event = Lift-Off (batch 2). Held: random-reward prestige layer, gyms gated by rebirths.

## Added 10 Dec late (owner live test)
- [ ] North Star VFX v2: the 2 spinning stars "look so bad", needs WAY better VFX → study + Blender mesh VFX, next update (north-star)
- [ ] Serpent: aura while lifting + no snap to rest on rep spam (north-star, this publish)
- [ ] Leaderboards: REPS + POSING boards draw rows twice (gym-arc-leaderboards, this publish)
- [ ] Coach Dex boost stacking limit removed (Meals.MaxStack, this publish)
- [ ] Arm wrestle red bar stays after a match (armwrestle-ui, this publish)
- [ ] Music player missing on phone top bar (ui-polish, this publish)
- [ ] Custom lifting VFX get their own sound sets (rep hit, crit/set sting, equip), Valorant-skin style; Store preview plays them; others' sounds quiet (lift-vfx, next update)
