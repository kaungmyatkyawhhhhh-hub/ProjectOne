---
tags: [gymarc, handoff]
updated: 2026-12-06
---
# GYM ARC: current state (read first, update last)

Every session: read this first; at the end, rewrite it (short). Why things are the way they are: [[Decisions]].

## Goal right now
Christmas update is LIVE. **Founder mode (owner away from 5 Dec):** Claude runs the game from [[Founder queue]].
**Saved v2790 (worker studio-queue, 6 Dec ~15:30 UTC, NOT published; needs the founder's publish):** other players see your own plates with no split flash; kid / 7'0" deadlift bar stays in front of the legs; roll hero shot shows big trainers' heads; held playtime gifts = 1 toast; no band flash on reps steps; machine sign hides when its name would sit under the HUD; new code SNOWDAY (Snowed In title + 25 canes + 1 shake, ends 18 Dec). Open: StoryCard buttons dead after a Dante loss (Studio touch only?), GO TO DANTE view, 3 prompts at ~6.5 min on a fresh save ([[Decisions]] 6 Dec ~13:00-15:30).
**Founder shift 6 Dec ~12:05-12:20 UTC:** floor bars (deadlift / row / block pull) sit as high as their biggest plate (PlateLift), live in v2769, rep checked; squat stance clear on all 21 squat stations with a 7'0" lifter ([[Decisions]] 6 Dec ~12:05).
**Live: v2780** (6 Dec ~19:45 UTC): plates are only your own (no old split flash, 1 redraw a tap), load freely, TOO HEAVY shake + toast past 130%, heavier reps cost more stamina, RECORD LIFT capped at +25% of your max with effort stamina ([[Decisions]] 6 Dec ~19:30); leaderboards always fill + HUD icons load first (worker, v2776); Santa hat smaller (worker, 0.66 tall / 0.87 wide).
**Before: v2769** (6 Dec ~18:45 UTC): no PLATES button; the plate rack is always open on plate machines (tutorial too) and re-fits when the screen size changes ([[Decisions]] 6 Dec ~18:45).
**Before: v2766** (6 Dec ~18:30 UTC): every incline checked seated (all 10 incl. Members + VIP); the second Powerlifting Heavy Incline got its foot plate too ([[Decisions]] 6 Dec ~18:30).
**Before: v2764** (6 Dec ~18:20 UTC): foot plates on the three tall inclines (Powerlifting Heavy Incline, Golden Era, Gem Mine); the feet stand on the tread, no more float ([[Decisions]] 6 Dec ~18:20).
**Before: v2761** (6 Dec ~18:05 UTC): every incline's feet reach the floor (knee opens on tall seats; PL-height inclines 0.14 short), machine card's last row is one full-width LOAD BEST on phones ([[Decisions]] 6 Dec ~18:05).
**Before: v2758** (6 Dec ~17:55 UTC): incline toes touch the floor, phone top tiles bigger (EXP word dropped on narrow screens), plate menu opens at the top ([[Decisions]] 6 Dec ~17:55).
**Before: v2756** (6 Dec ~17:15 UTC): phone lighting grade (warmer, more contrast, darker fill; phones only) + bench legs with a natural knee bend (v2755, animations session) ([[Decisions]] 6 Dec ~17:15).
**Before: v2751** (6 Dec ~16:55 UTC): v2743 + the v2748 squat stance + phone HUD pass (top tiles squeeze not vanish, SHOW tile for the posing timer, cane count on XMAS, stamina bar avoids the machine card, no "<" tab) ([[Decisions]] 6 Dec ~16:55). Phone check tool: Tools/hud_overlap_audit.lua.
**In v2751 (was saved only): v2748** (7 Dec ~00:10 UTC founder shift): squat stance 0.35 forward so a kid's max plates clear every rack's back storage horn at the bottom (21 racks); VIP rack 2 and Gem Squat2 storage pegs back on their posts; Members squat rack off the brick wall, Members bench off the window glass ([[Decisions]] 6 Dec ~23:30). Not yet played: a big avatar with the new stance (queue). Error report read 7 Dec ~00:00: nothing new since v2703 (Creator Hub shows reporting delays).
**Before that, saved: v2741** (6 Dec ~10:30 UTC): realistic barbell lifts (bar over the mid-foot, planted feet, bench J-curve, brace + sticking point) and trainer pictures never 3D again (big tiles breathe as pictures). [[Decisions]] 6 Dec ~10:30.

## In v2722-v2731 (6 Dec 07:57-08:40 UTC scheduled shift; [[Decisions]] 6 Dec 08:10 / 08:20 / 08:27 / 08:33)
- Bench lift camera from your FEET end (straight first, then 25° / 50°), steeper look, zoom pushed to 11 once if you were zoomed in close. Was over your head on the Pro Flat Bench.
- Plate rack opens with your best plate at the top (no sliver of the plate above).
- After every GROW the view turns back behind you (was stuck facing you: desk edge + plates at the lens).
- Preloads that did nothing (bare id strings): TrainerClient + 6 more (Genetics locks, run cards, plate digits, rank emblems, HUD tiles, Dex's portrait) now load ImageLabels. Roll card icons show.
- Spotlight (tours): arrow + word avoid panel edges and pills, not only words (Agency tour: under ROLL / MY TRAINERS).
- Coral lesson's GO TO TRAINER AGENCY button waits while you're on a machine.
- Next: publish v2731; the roll hero shot (head cut on big trainers, video check); Pro Gym GS4 -> GS5 -> Dante.

## In v2718 (6 Dec 05:58-06:45 UTC scheduled shift; [[Decisions]] 6 Dec 06:00-06:40)
- Live error fixed: `UIBus:88 attempt to index boolean with 'IsA'` (the only new error after v2703).
- Your coach no longer floats over / stands on the Pull-Up Bar frame (spot floor must match the lifter's floor; no cached fallback floor).
- Benny's tutorial challenge card is solid (kit "card" surface). The Agency quick-sell bin sits clear of the rarity word. No "CLOSE ▶ CLOSE" tour word. The hidden coach's speech bubble hides with him. Stamina clamps when the max drops (no "108 / 100"). The Agency window can't stay hidden under its blur.
- Spawn turned 15° left: Benny in view at join, not under the HUD column.
- Launch gate passed on v2718: fresh player intro -> tutorial -> Benny -> Beach, funnel 01-20, 0 errors.
- Next: publish v2718; Pro Flat Bench lift view (big trainer fills the top-left); post-GROW view at the Agency desk; Pro Gym GS5 -> Dante match.

## In v2693 (6 Dec, owner session + forks; [[Decisions]] 6 Dec)
- Plate prints drawn at 4096 and sharpened to 1024 (one print per weight, 45 = 77781784742192); 8 plate tiers (220, 240 added).
- Plate rack: free plate loading (your own plates stay), steady place (no moving with the camera), phone fits above the boost row; GROWTH SPURT strip dark and readable.
- Santa hat rebuilt from a design sheet, sits on the head (v2698: smooth plush, the droop wiggles on walk / jump). Leaderboards scroll, no tree in front (fork). Funnels: 8 + onboarding (fork).
- Not checked: touch scrolling of boards on a real phone; grip prints on a high-tier save.

## In v2690 (6 Dec, worker: exercise animations + lift VFX; [[Decisions]] 6 Dec "animations = the exercise")
- Players keep their OWN walk / idle / run / jump (AnimSwapService removed). NPCs keep Shared.AnimIds.
- Every lift family (Press / Squat / Hinge / Pull / Curl / Core) has a setup on sit-down, an idle on the machine, a rep with a strain hold near the top, and a CRITICAL rep (deeper coil, faster drive, a shaking hold, then the pop): `Shared.LiftMotion`.
- Lift VFX modelled + animated in Blender (`Art/VFX/lift_vfx.py`): CRITICAL = ring + lava crack + shards + gold aura + speed lines; heavy reps = faint aura + sweat drops; set done = steam. `Shared.VFX.LiftFX`. Test switch: workspace `TestCritical` (Studio only).
- VFX v2 built from a Gemini design sheet + build spec (roblox-3d-model-from-sheet): 3-layer crack, crest ring, slab shards, flame auras; Model 105420957548395.
- Bench / incline (owner): idle no longer dips the bar; feet go on the floor outside the pad, knees out; short avatars go up on their toes.
- Trainers (owner: "rework all trainers animation"): one motion module `Shared.TrainerMotion` (layered idle + own fidgets, a spotter that sinks with your rep, Clap / Pump / Cheer / Point / Wave gestures with anticipation), Bold walk / run, and a live trainer on the Trainers screen. Study: `Research/2026-12-06 Trainer animation study/`. Play-tested 6 Dec: the spot sinks with your rep (press / squat / hinge only), no errors. Published in v2698; trainer walk paces re-tuned for the new walk/run clips (no foot slide) in v2700. Lift VFX ring and crack resized to the key-pose sheet (`Art/VFX/sheet/liftvfx_keypose_sheet_gemini.jpg`).
- Not yet seen in Play by eye: squat / pull-up / curl setups (curves checked). Others don't see your CRITICAL yet (no server flag for them).

## In v2671-v2679 (6 Dec 02:00-02:55 UTC scheduled shift 2; [[Decisions]] 6 Dec 02:00 / 02:25 / 02:45 / 02:50)
- Coral -> Pro Gym played on a GS3 save at 844x390: story lines hide under the roll; NPC tags hide in story shots; boss / result / READY TO GROW cards solid (4% see-through); NEXT BOSS card says ARM WRESTLE at the boss; view turns behind you after a boss match; MY TRAINERS picture off the EQUIPPED line; spawn pad moved off Benny (8x12 at x 6).
- Lift view hides parts in the way whole (no 75% ghosts). MEGA GIFT LIFT: GO puts you between the canes facing the present, view turned, own tag hidden, LIFT bar holds the top lane.
- Spotlight arrow goes under a target when above would cover a word. Dex's come-back line waits 12 s of calm.
- Next on the top item: Pro Gym training -> GS4 GROW -> Dante.

## In v2665 (6 Dec 00:00-00:57 UTC scheduled shift; [[Decisions]] 6 Dec 00:25 / 00:45 / 00:54)
- GS6 GROW -> body alter played: NPCs right at the lens hide whole (big NPCs counted by their whole body; the fade rewrites 4x/s); the legend visit spot moved off the join camera to (-8, -44); READY TO GROW and boss challenge cards on the darker kit "card" surface; BODY ALTER READY no longer comes back over CHOOSE A CARD (only Show turns it on; it steps aside for other moments).
- GS2 -> Benny -> GS3 -> Coral played: no GO BEAT button when you're at the boss; the GO button waits for Dex's guide; NPC tags hide behind centre cards; the boss card is a moment (right column steps aside); the trainer's WORKOUT sheet hides with him; GO TO turns the view so the target stands right of you.
- Coral's "See you, rookie" and GS3 call-out shots seen clean.

## In v2650 (saved 5 Dec night; [[Decisions]] 5 Dec 22:10-23:45)
- Crunch Bench camera fix, window tours 19 -> 8 steps, GO TO AGENCY opens the Agency, match tags, story shot clear view.
- Next after publishing: 2-3 days later re-read Onboarding funnel step 09 and the like ratio.

## In v2630 (published 6 Dec)
- Real UV'd plate meshes in (owner approved the upload folder): flat faces, square edge, steel insert, GYM-ARC print as a SurfaceAppearance (PBR). All bar plates + 475 static plates swapped; hub cylinders gone. PLATE SHOP goal card shows the plate, not a coin. [[Decisions]] 6 Dec v2630.

## In v2627 (published 6 Dec, founder polish)
- Real plates and bars (study first), PBR gloss, GYM-ARC print, one PLATE SHOP (forge removed), drawn glyph icons, machine HUD controls (STOP, AUTO REP, GROWTH SPURT bar), Titan card art, plate shop locked look. [[Decisions]] 6 Dec v2627.
- Open for the owner: check the game-wide reflections (EnvironmentSpecularScale 1); test the joystick after STOP on a phone.
- Next: close-up polish pass of every screen, Christmas limited-grind items, like prompt timing.

## In v2598 to v2617 (5 Dec ~16:16 to ~17:30 UTC)
- v2617: the top live error (1,676x, MEGA GIFT LIFT "Pad is not a valid member", streaming) fixed. [[Decisions]] part 19.
- The "Out of stamina!" offer is logged now (StaminaOut); TRAINERS shows "!" while a free roll waits; Studio switch TestPlaytimeMinutes. [[Decisions]] part 18.
- The Trainer Agency desk's E prompt shows again: the Deadlift next to it reached the desk's standing spot; machines can set a shorter reach (PromptDistance attribute, Deadlift 6.5). [[Decisions]] part 17.
- GS6 GROW says what it unlocks (NEW: BODY ALTERS · UNIVERSE CHAMPIONSHIP); the right column hides for result, READY TO GROW and alter cards. [[Decisions]] part 16.
- One offer card at a time, none in the first 3 minutes; RECORD LIFT wording everywhere (was MAX OUT).
- Coral trainer lesson: Agency window always shows, Dex's box never on another card or window, spotlight words off other buttons, MY TRAINERS -> BEST EQUIP; result cards are moments; intro camera FOV fix. [[Decisions]] part 14-15.

## In v2595 (published 5 Dec ~15:52 UTC, after a batch test + re-test)
- Owner live notes: boost row wraps above the hotbar; overhead rank = RANKS wordmark; leaderboard comes back after Ranks/Profile and has a PROFILE button per row; MENU drawer no longer blocks camera / closes on outside taps; no free auto reps without AUTO REP; SPRINT button only on touch (PC: double-tap W hint).
- Weight card rework: fixed 5-row card, one goal line ("Train CHEST to lift 135 LB"), RECORD LIFT (was MAX OUT); machine prompts say just "Flat Bench · CHEST".
- Old animations reworked (lift curve, head, breathing, emotes, spotters, arm wrestling, poses); stock avatars get Roblox's Bold pack (head stays up when running).
- Plates glossier (no variant, Reflectance 0.25); whole-gym material pass (metal glossy, pads matte, 6,552 parts, rollback in ServerStorage).
- Hall of Fame card wording kid-clear; forever boosts say PASS / TALENT / PLUS / ON; own name tag stays hidden on a machine.
- Workers + batch testing: [[Progress/2026-12-05 Worker log]].

## In v2553 (published 5 Dec 11:33 UTC)
- 4 Dec:
  - the 3-video study (clippable MAX OUT fail, analytics events, console controls);
  - icons v3;
  - trainer body types and animations;
  - the early-game / tutorial TOP 15;
  - FPS pass 3;
  - POWER RING;
  - gym gains zones;
  - 145 flicker spots fixed.
  - See [[Decisions]] (4 Dec).
- 5 Dec plates:
  - one weight picker = the plate rack, everywhere (the tutorial too);
  - plates v6, glossy; the bar = the rack's plates;
  - plates named by weight (75 LB free; 100-200 LB forged grip plates);
  - PLATE SHOP at Coach Dex's desk (F);
  - the rack loads freely, with REMOVE;
  - phone layout fixed.
- 5 Dec playtest, fresh player to top-5 ([[Playtests/2026-12-05 GYM ARC - Fresh player to top-5 playtest]]):
  - one thing on screen at a time (windows and Dex's tour line count as moments);
  - a soft window shade;
  - fixed: windows could open as an invisible dot after the loading screen;
  - the broken "Strongest lifters" muscle wall is retired;
  - the card says "WEIGHT 2/12";
  - no LIFT-OFF in the tutorial;
  - intro / Benny / roll camera fixes.
- 5 Dec top-player pass 2 (same note, [[Decisions]] "last+3"):
  - STAR TRACK button in the Hall window (it was unreachable);
  - the Hall card beats the launch countdown card when you can enter;
  - alter question, ceremonies, story scenes and arm wrestling are moments: nothing opens over them;
  - news windows 2 minutes apart; Dex's line and story captions never sit on a window;
  - Kit fix: shrunk-to-fit text no longer 1.6x too small on phones;
  - Star Track stars in true tier colours;
  - arm wrestling: camera framed for big bodies, own name tag hidden, honest result line, readable opponent lines;
  - TITAN card clears the height bar; hotbar off on the runway; judges' tags apart.
- 5 Dec founder shift 1, GS2 -> GS3 at 844x390 ([[Decisions]] "founder shift 1" + "part 2"):
  - no ghost trainer at spawn; record banner / runway invite / toasts use the top lane;
  - recovery hint is a kit pill above the stamina bar; prompts say TRAIN;
  - Dex's come-back line names the reward;
  - after GROW: own tag hidden, Dex's box is a moment, SKIP below the box;
  - GROW camera shows the whole body; READY TO GROW waits for the join roll;
  - a loose-plate spot moved off the whiteboard's foot.
- 5 Dec founder shift 2: the launch countdown no longer hides the goal card (leads only in its last hour); phones preload Starter trainer portraits; UI icons preload. Runway NOT NOW checked.
- 5 Dec founder shift 3 (launch gate PASSED: fresh flow to the Beach, 0 errors, analytics firing; [[Decisions]] "founder shift 3"):
  - 10 taps = 10 reps (a stuck queued tap); Benny's challenge / match framing; opponents' tags hide at the table;
  - machine parts fade out of the lift view (LiftViewClear); rank-up hides the task card;
  - the 10 lift-rank emblems are in (RANKS window, leaderboard);
  - PLATE SHOP says "PLATE 4 OF 7" like its header;
  - GO TO seats you on the machine you picked; the roll cutscene fades a pillar at the lens; no standing on Benny's table;
  - GS3 run on a realistic test save: no dead stretch.
- 5 Dec founder shift 4 ([[Decisions]] "founder shift 4"): the strip says "LEGS FULL · TRAIN CHEST" when your machine can't fill the spurt; LiftViewClear works on every machine (plates, NPCs in the lens line); your trainer stands beside you in the lift camera.
- 5 Dec founder shift 5: WRESTLE prompt; Dex's line never over the opponent picker; no machine sign over GROW; racks and plates fade in the normal camera; boss tags lower; MEMBERS ENTRANCE sign fits.
- **Owner's real save:** a test (TestExisting without FreshPlayer) wrote test values into it on 5 Dec 08:59 UTC; restored the same hour from the 4 Dec 20:15 UTC DataStore version and checked. TestExisting alone is temporary data now.
- 5 Dec part 5-6: launch end to end (lens clear, HUD waits for the join window, toast order); after-launch NEW popup ("NEW: CHRISTMAS", GO TO the Winter Yard); [[Decisions]] "part 5", "part 6".
- Test attributes are cleared (FreshPlayer, Test*). RecordingMode / ReplayTutorial are false.

## Open
- **Needs the owner:** a real phone (ring, rack, jump button), a real controller, 2 real players, the F prompt for the PLATE SHOP by hand, v6 plates' FPS on a phone.
- **Owner, Creator Hub:**
  - the Christmas products (Holiday Pass 399, cane packs, restore-a-present);
  - the config keys, including Xmas_CaneMult;
  - the notify_key secret;
  - a bigger pack than 549 needs a new product.
- **Data (28 days to 4 Dec):** D1 7.1%, D7 1.4%, payer 0.29%. Re-read the funnels from 8 Dec (3 days of v2553 cohorts). Analytics account in Chrome: HEINHEIN1922.
- **After launch:**
  - more plate steps (a ladder rebuild);
  - Duels (owner: later);
  - ads: a video on the game page first.
