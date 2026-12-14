---
tags: [gymarc, sound]
date: 2026-12-14
---
# Hall ambience: the gym feels alive (14 Dec 2026)

Owner, after a Silver's Gym video: "their sounds are so great too but not the screaming sounds, i like how the gym dont feel empty cuz of the sounds making the gym feel alive". Nobody could download that video's audio, so this is designed from the owner's words, not measured.

## What plays (main hall = Starter + Pro, one room)
| Layer | Config.Sounds | Where | How often | Source |
|---|---|---|---|---|
| Murmur bed (many calm voices blurred into the room + air/light hum) | AmbHallBed (137906976748700), loop 48 s | 2 emitters, (8,9,-55) and (112,9,-50), range 55/170 | always while in the hall | our own: 40 Kokoro-82M small-talk lines over 11 streams, low-passed 1.3 kHz so no word reads (Whisper reads nothing), circular reverb so the loop has no seam |
| Plate clanks while loading | AmbPlateClank x5 | squat racks, deadlifts, rows, presses, benches, hip thrust | every 2.5-6 s | our own synth (modal plate partials + transient, 2-3 hits) |
| Dumbbell racking | AmbDumbbellRack x4 | dumbbell spots/racks | every 3-8 s | our own synth (rubber-head thud + steel cradle clack) |
| Barbell set down on rubber | AmbBarbellDrop x4 | deadlifts, squat racks, rows | every 9-20 s | our own synth (deep thud, 2 bounces, sleeve ring) |
| Cable / pin-stack clinks | AmbCableStack x4 | tricep, woodchop, raises, curls, leg press, hack squat, shrugs, calf, pull-up | every 4-9 s | our own synth (pulley whir + stack clink-clink-thunk) |
| Spotter chatter | AmbChatter x12 | any machine | every 9-20 s | Kokoro-82M (Apache 2.0), calm: "Let's go.", "One more.", "Nice set, bro.", "You got it.", "That's all you, man.", "Easy, nice and easy.", "Good rep.", "Two more, come on.", "That moved clean.", "Can I work in?", "How many sets left?", "Spot me real quick?" |

No screaming, no grunts, no yells anywhere in the set.

## Rules in the code
- `Config.HallAmbience` (area, bed spots, kinds with gap ranges and machine-name patterns) and `StarterPlayerScripts.HallAmbienceClient`.
- One-shots pick a real machine by name (Gym.Machines, ProGym.ProMachines, ProGym.Machines), so they follow any layout change; a machine within 9 studs of any player is skipped (no phantom sounds on your own machine).
- Runs only while the camera is inside the hall box (-45..160, -95..2); loops fade in/out over 2 / 1.5 s.
- Everything is in the **Ambience** SoundGroup (Audio GROUP_VOLUME 0.75, follows the effects slider). Audio.Duck and Audio.Muffle now include Ambience, so cutscenes / Body Alter quiet it with the gym sounds.
- Backup: ServerStorage.SoundBackups.HallAmbience_Before14Dec (Config.Sounds + Audio before).

## Files
`GYM ARC/Audio/hall_ambience_2026-12-14/`: make_ambience.py (run with the Kokoro venv python + models folder), out/*.ogg, listen.html (every take with LUFS/peak), ids.json, HallAmbience.luau, HallAmbienceClient.luau.
Uploads: Studio MCP open_cloud_invoke POST /assets/v1/assets as group 33151111 (no Chrome needed; the vault folder is approved).

## Levels (measured in Studio Play, each clip alone; peak x Volume x group)
| Sound | Measured peak | First volume -> level | Final volume -> level |
|---|---|---|---|
| Clank (player's own rep, reference) | 434 | 0.22 x 0.9 = 86 | - |
| AmbPlateClank | 272 | 0.45 -> 92 (too loud) | 0.2 -> 41 |
| AmbDumbbellRack | 260 | 0.5 -> 98 | 0.19 -> 37 |
| AmbBarbellDrop | 417 | 0.5 -> 157 | 0.16 -> 50 |
| AmbCableStack | 182 | 0.5 -> 68 | 0.26 -> 35 |
| AmbChatter | 160 | 0.6 -> 72 | 0.25 -> 30 |
| AmbHallBed (average, not peak) | 45 | 0.6 -> 20 | 0.7 -> 24 (hall music now ~61) |
| AmbTreadmill (average) | 98 | 0.16 -> 12 | same |

One-shots are ~6-9 dB under your own rep clank at their nearest, then fade with distance. In 40 s of Play: 30 one-shots (11 plate, 8 dumbbell, 5 cable, 3 drop, 3 chatter), 11-93 studs from the camera: a busy gym at a chill level.


## v2 (14 Dec, owner correction): sounds come from people training
Owner: the plate clanks, dumbbells, barbell drops, cable stacks and treadmill "are from npcs and players that are lifting and exercising". v1 played them at random empty machines and ran a fake treadmill: **removed**.
- **Set end** (HallAmbienceClient watches every hall machine's `Reps` attribute, which MachineService bumps for NPC regulars and players alike): a lifter with 3+ reps and no rep for 2.6 s, or who steps off, puts the weight down. The sound depends on the machine: deadlift/row = AmbBarbellDrop; squat, bench, incline, overhead press, hip thrust, shrugs, hack squat, leg press = AmbPlateClank; dumbbell spots = AmbDumbbellRack; stack/cable machines = AmbCableStack. Pull-up, dip, leg raise, crunch and treadmill = nothing new. Your own machine keeps MachineClient's sounds.
- Every rep's clank (and the treadmill belt and steps) was already played for every lifter by MachineClient; unchanged.
- **Chatter** comes from an NPC regular's head, only when he stands within 14 studs of someone lifting or within 6 of another regular (talking), every 9-20 s. Never from a player.
- **Murmur bed** volume = 0.7 x (0.3 + 0.07 x people in the hall), so an empty hall is quiet and a full one buzzes.
- Config.Sounds AmbTreadmill removed. Backup of v1: ServerStorage.SoundBackups.HallAmbience_v1.
- Studio Play (v3866), 60 s with 5 NPCs on machines: 8 set-end plate clanks at the bench, squat rack and hack squat they were using; 2 chatter lines from Onyx beside a lifter; bed at 0.65 (12 people). No errors from these scripts.
- How busy it sounds now depends on how many regulars are training. If the hall still feels empty, add NPC regulars or shorten their rests; don't add fake sounds.

## Status
- Saved v3853 (install) and v3855 (levels). Studio Play checked: all 30 ids load, the loops start in the hall, one-shots fire at machines, no errors. Not published.
- All 30 uploads Approved: 3 checked by id, first and last included (moderationResult).
- **Not heard by a person yet:** the owner should walk the hall in Studio Play with sound on (phone speaker too). Easy knobs: Config.Sounds Amb* `volume`, Config.HallAmbience `gap` (more or fewer one-shots), Audio GROUP_VOLUME.Ambience (all at once).
- Separate from this job: the place still has `ScreamClient` + "screams" in Audio's others-sounds comment. The owner disliked Silver's Gym's screaming, so check whether GYM ARC's own lift screams should go.
