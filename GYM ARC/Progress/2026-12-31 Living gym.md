# Living gym (31 Dec 2026), saved v5494, not published

Owner: "Research how the best Roblox games make their maps feel alive ... apply those same techniques to my game without hurting performance."

## Built
- **People look at you** (`StarterPlayerScripts.LivingClient`, new): walk within 12 studs of a gym character who is not lifting, posing or walking and he turns his head to you and nods once; rests 18 s; at most 2 at a time, 1 on phones. After your heavy set one looks over, at your record up to 3 (player attribute `GymSaw`, set by `LiftIron.Settle` / `Record`).
- **Gym sounds in every room**: `Config.HallAmbience` still had the old map's box, so the lobby, Members gym, arm room and half the VIP gym were outside it. New box, new bed spots, Members + VIP machines added. Same sounds as before.
- **The wall clock shows the player's real time.**
- **Repair:** `Pose` stays "" after a pose and "" counted as posing, so a boss stopped breathing and looking around for good after his first pose (`BossIdleClient.busy`).
- Tried and removed: dust in the lamp light (nobody could see it).
- Off switch: ReplicatedStorage attribute `LivingOff = true`. Way back v5490.

## Measured in Studio on the PC (not a phone)
Low setting off/on: 54.1/54.1 and 54.3/54.3 fps. Normal setting (with the dust, since removed): 50.1/51.4 and 50.9/50.0. No difference bigger than the noise. This was before the big characters could look too; that part was not timed again.
Looks: Sam Sulky's head on the player to within 1 degree, Hank 16 on average including the turn. Record test (switch set by hand): one looked. A real heavy set sets the switch.
Checks: start, reps, roam, errors PASS; hud PASS before the last repair. `people` PASS first, FAIL in the last run on elbows (Coral, Coach Dex), the same known elbow message as on v5490, not repaired.
Not checked: real phone, FULL, how loud the sounds are by ear.

`Goal: the gym reacts to you | Check: bosses never looked before, now they do | Verified by: GymArcCheck (no second person) | Buffer: yes | 3D gate: no new shapes`
