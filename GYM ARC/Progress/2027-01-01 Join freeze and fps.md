# 1 Jan: join freeze + higher fps -> v5561, saved, not published

Part of [[2026-12-31 Performance audit]], after the live crash check in [[2026-12-31 Goal while lifting and page video]].

## Joining (v5554)
- Likely cause of the crashes (not proven): about 164 client scripts started at once and built about 25,000 menu pieces; the screen froze for up to 4.8 s at a time.
- `Shared.StartGate`: 55 window scripts start one after another. Rest pictures load 10 at a time. `JoinDiary` writes `[Join]` lines to the log, no ids.
- Longest freeze 4.8 s -> 2.1 s, last run 1.25 s; smooth from about 9-10 s instead of 16 s (part may be caching).
- Off switch: attribute `StartGateOff` on ReplicatedStorage. Way back: `ServerStorage.JoinGate_Before1Jan`.

## Fps (v5561), same look
- While lifting, 84% of all menu writes went to things nobody sees. 1,474 menu changes a second -> 670. New pieces built in 15 s: 1,477 -> 378 (each rep restyled 18 buttons, most in shut windows).
- Script time, phone mode on this PC: lifting 4.0-4.5 ms a frame -> 2.2-2.9 (runs differ with PC speed). Before the last rounds: benches 3.40 -> 2.99, hall 3.06 -> 2.53.
- Changed: MachineClient (joints and bar moved once per frame, lists kept), StageBodyClient, BlobShadowClient, BossIdleClient, PoseController, MachineSignsClient, LiftSoul, MachineHud, StatCard, Theme, Kit, Dress, Walk.
- Tried, no gain, left alone: lights, highlights, NPC physics settings. Rendering at graphics 1 was already tuned.
- Way back: `ServerStorage.Speed_Before1Jan`.

## Checks
- FULL (PC mode, 569 s): 28 pass; `place` failed only on my own test switch, cleared afterwards; Christmas skipped (pass only).
- Phone mode: start, machines, people, hud, reps, errors pass; fist to bar 0.18 (max 0.30). ArchCheck and test flags pass.
- One boss elbow needed a second look in both runs (old leftover RESTARM), then passed.
- Not checked: a real phone or iPad. Live fps and crash rate show 1-2 days after a publish.

Goal: high fps, same look | Check: menu changes 1,474 -> 670 a second | Verified by: GymArcCheck, no second person | Buffer: Speed_Before1Jan, v5548 | 3D gate: no new shapes

## Phone overlaps -> v5563, saved, not published (v5561 is live)
- SKIP was under "Tap the gold card": now it stands below that line, and the line ends left of the growth card (`SkipPill`, `Calm`).
- TAP TO GROW / GO TRAIN on a machine lay on AUTO (about 16 px): moves left until clear (`ProgressClient.trainAside`).
- Looked at again, not there any more: the quest card over the weight, GO TRAIN on the item bar (5 items).
- Checks: both seen fixed on the simulated Galaxy A06; SHORT start, firstmin, hud, prompts, errors pass; ArchCheck + test flags pass. FULL not run since v5561. No real phone.
- Way back: `ServerStorage.PhoneOverlaps_Before1Jan`.
