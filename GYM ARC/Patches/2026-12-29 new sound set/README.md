# New gym sound set, installed OFF (29 Dec 2026, saved v5403)
- `Config.SoundStacks` + layered player in `Shared.Audio`, `FootstepClient`; 18 edits in 5 scripts. Before: `ServerStorage.Sound_Before27Dec`.
- Switch: ReplicatedStorage attribute `NewSounds` = true (unset = today's sounds).
- Owner listens to the old/new file first. Not tested beyond one recording Play (owner: stop the tests); the full check comes before a publish.
- Lesson: `execute_luau` cannot fetch from 127.0.0.1, so files have to be pasted; strip comments first.
