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
