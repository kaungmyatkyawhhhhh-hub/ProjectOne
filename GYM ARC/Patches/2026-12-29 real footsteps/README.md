# Real footsteps for the walk at loading (29 Dec 2026, saved v5394)
Owner: "For the footstep sound in the intro loading scene, Rebuild the sounds in my game using real recordings from the Pro Sound Effects library on roblox".
- `UI.TitleFly footstep()`: street until the front doors (Z 17.9), gym floor inside. Clips, hit start and volume in `Config.TitleFly.Footsteps`. Treadmill (`Config.Sounds.TreadmillStep`) uses the gym clips. Before: `ServerStorage.Footsteps_Before29Dec`.
- Lesson: `Sound.PlaybackLoudness` said the new steps match the old; a recording of Studio's output said about 5 dB quieter on average (spiky real hits already at the output ceiling; more volume, a second copy or a compressor did not raise it). Judge loudness from a recording.
- Lesson: `PlaybackRegion` past the clip's end plays nothing at all.
- Tool: `Roblox Playbook/Tools/proc_rec.ps1 out.wav seconds processId` records one program only (no install, other apps may play). Studio makes sound only during Play.
- Owner heard the old/new file on 29 Dec: "Yes, use them". Approved, handpicked from now on.
