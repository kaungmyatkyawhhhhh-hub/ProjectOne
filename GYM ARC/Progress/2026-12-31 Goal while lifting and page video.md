# Goal while lifting + new game page video (31 Dec 2026)

## Goal stays while you lift (v5525, saved, not published)
- Owner: "the goal disappears when u start training, so it feels like there is no point to train".
- Cause: the 18 and 23 Dec changes hid the right column, growth card included, during a lift.
- Now: a small growth card stays in the empty top right corner (236 px PC, 176 px phone): next growth, tenths of a percent, the height you grow to. Full size players see the next rank and the pounds left. It makes room when a menu opens.
- Code: IconMenus.Calm (Lifting, Shown), ProgressClient (attribute Share), RightColumn. Old sources: ServerStorage.GoalWhileLifting_Before31Dec.
- Checked: pictures on PC and phone A06; start, hud, windows, reps, errors PASS; ArchCheck PASS. Not checked: real phone, tapping TAP TO GROW during a lift, the tutorial.

## Game page video (22 s, waits for the owner's yes)
- Downloads/GYM ARC trailer/GYM ARC game page video.mp4 + a copy under 10 MB (Chrome's upload limit).
- Real play only, our own cameras, song 110 Percent E from Roblox's library, 133 bpm, cuts on the beat, growth burst on the loud part.
- Upload facts: one video per game, remove the old one first, 1 upload left until 6 Jan 2027, rejected ones count.

## Lessons
- Aim the film camera from the thing's own place, not from the player: at the boss table the player stands to one side.
- The Poses window stays open and blurs the picture: close it before filming.
- People walk into the lens: let a script pick the spot with nobody near the line.
- A boss match needs about 5 taps a second even when you are 40 times stronger; 3.5 a second lost a rematch.

## Boss fall + video sound (same evening, v5529)
- Owner: "the falling animation is so bad" and "the sound sounds so choppy".
- Fall: the old code tilted the whole body like a board. New Shared/VFX/BossFall moves every joint: arms up, off the stool, lands on the seat, rolls back with the legs up, sits up, stands. The stool tips over. The floor is found with a ray, never read from a sitting body. Same for all 6 bosses; watched on Sam and Zazz in real matches. Backup: ServerStorage.BossFall_Before31Dec.
- Also fixed: a boss who only misses the TOTAL now says that, not "Hit Growth Spurt 5".
- Sound: the song was cut from a 22 kHz mono copy, nearly all bass, with an auto volume step. Now the full stereo song, bass -6 dB, one fixed gain, soft limiter (-14 LUFS, peak -1.3 dB).

## Page video: other song (31 Dec, night)
- Owner on "110 Percent E": "the seismic was way better". Seismic (Shane Ivers) is not in Roblox's library (18 songs with "seismic" in the name; none of the 12 I loaded has its length), so it can't go on the game page. It stays in the 30 s trailer.
- 100+ Roblox-library songs measured against Seismic (tone, movement, hits, speed). "110 Percent E" was far away (13.9; best 7.2, 8.3).
- Two cuts for the owner to pick from, same shots: **1 = 102520218856474 "Electronic, Drift Phonk, Agressive"** (136.02 bpm, first beat 0.053, start beat 157, drop on beat 12) and **2 = 118959016267248 "BASS BOOSTED DRIVE"**, the menu song (130.96 bpm, first beat 0.021, start beat 20, drop on beat 12). Second drop lands on the logo (beat 44) in both. Both public, by DistrokidOfficial; no words found by speech recognition.
- Not uploaded. 1 upload left until 6 Jan 2027.
- Owner picked **song 1** and "no need cover" (small "Jay Cutter" tag stays). Old page video (112700578509025) removed; copy in `Marketing/2026-12-06 Game page video/v2/`. "PRO GYM" picture deleted from the page with the owner's yes. New video sent 31 Dec, 23:2x (UTC+6:30).
- **Trap:** the game page holds 10 media in total, pictures + video. With 10 pictures the Upload Video button is grey after the old video is gone. Check the picture count BEFORE removing a video. Never refresh while it uploads: the upload is lost and still counts.

## 1 Jan: full check + the start played by hand -> v5537
- FULL on v5529: 28 pass, 0 real fails, 0 script errors (firstmin passes again).
- Played as a brand-new player (PC to the pull-up bar, then phone A06). Two real finds the checks missed: SKIP sat on the goal card's corner while lifting; before the first growth the card said "GROW TO 5'4"" at a still 66.5% while the growth needed chest/legs. Fixed: SKIP stands beside the card; the card says "66.5% • TRAIN CHEST".
- After the fix: SHORT start/firstmin/hud/errors 4 pass, 0 errors; GO from the "Train" window puts you on the bench. ArchCheck and test flags pass. Buffer `ServerStorage.NewPlayerCard_Before1Jan`.
- Open: on a phone, walking at that step, the "Tap the gold card" line covers SKIP until the card is tapped. Real phone not checked.
- Test trap: on the A06 simulator the mouse lands 47 px left of the x given: add 47 before calling a button broken.

## 1 Jan: the bar fits wide bodies -> v5540 (saved, not published)
- Owner: "my shoulders are wide and it seems like the bar doesnt fit". True on every bar lift: at Growth Spurt 25 the arms reach 3.5 to 3.95 studs along the bar, the plates began at 3.2 (hands through the plates from about Growth Spurt 8).
- Fix in `PlateClient` (`startOf`, `ARM_REACH`): while somebody lifts, the shaft is as long as (torso / 2 + forearm width) x a share per lift, never under 3.0, max 4.2; the sleeve gets shorter so the bar's outer end stays put (5.7) and never reaches the neighbour. Every player sees it; the bar goes back when the lifter leaves.
- Measured in one Play, biggest body: Deadlift arm 3.90 / plate 4.03, BarbellRow 3.79 / 3.90, SquatRack 3.61 / 3.69, OverheadPress 3.50 / 3.69. Both benches came out 3.69 / 3.69 (touching), so their share went 0.85 -> 0.87 afterwards (about 0.08 more room; that last number was not measured again). Smallest body: plate still 3.00 from the middle, arm 2.03. 0 script errors. ArchCheck + test flags pass.
- Not checked: hip thrust (arms cross the bar, not hands), LogPress, a real phone, the SHORT check (due before the publish).
- Way back: `ServerStorage.WideBar_Before1Jan`, or v5537.

## 1 Jan: new rank titles + two bar follow-ups -> saved, not published
- Owner picked look 2 (flat block letters). All 20 ranks, low and secret too, are drawn in it; colours in the lists match. Letters shown while a picture loads are now one modern font, no small stars.
- Found and fixed: the drawn titles could stay hidden (PreloadAsync with id text says Failure; ImageLabels work). `BodyStages` / `LoadedAura` also read that answer for meshes: not checked, follow-up.
- Found and fixed: the hot rim behind the plates was a big orange disc (up to 1.4x too wide since the plates hang at random turns): `LiftIron` radius.
- Bench bar measured again on the biggest body: arm 3.69, plate 3.77 on both benches.
- Checks: SHORT start, reps (18 reps, 5 machines), hud, errors pass; ArchCheck and test flags pass. After the last picture the title over the head was made 30% smaller and less see-through; both looked at again in Play afterwards: title reads well, rim 2.31 for a 2.2 plate, 0 errors. Saved as v5544. Real phone not checked. FULL not run since v5529.
- `HUD` failed once when 25 growths were given to a tutorial-step player (a tutorial spotlight was open); passes on a clean player.

## 1 Jan: fun rank names -> v5548, saved, not published
13 of 20 names changed (list: Art/RankWordmarks/v2_block/README.md). SHORT start, reps, hud, bag, windows, errors pass; ArchCheck + test flags pass. FULL ran on v5544, just before the names; not repeated.

## 1 Jan, 4:40 PM: live crash check (v5548, first ~10 h)
- Crash rate 10.6% (31 Dec 13.5%; goal under 3%). Tablet 21%, phone 4%, computer 0%. iOS 18%, Android 5%. Small numbers: 14 crashes.
- **They crash while joining.** Session browser (Creator Hub `observability/client-sessions`, exit reason Crashed, remove the "Has session logs" filter): 38 crashes in the last day, 33 lasted under 1 minute, 4 longer, 1 not read. All 14 on v5548 lasted 0.2-0.9 minutes.
- 9 of them came 6:21-6:33 AM from iPads with 5.8 GB: probably one player trying again and again. It started on v5537, so v5548 did not cause it.
- Memory at the crash 0.7-1.9 GB, also on devices with 5-11 GB: not simply full memory. No server crashes. iPads already get the light version.
- Cause not found. Next: list what the client does 10-40 s after joining (preloads, ApplyMesh, portraits, first spawn), spread it out or remove it.
