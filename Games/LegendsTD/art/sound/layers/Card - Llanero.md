# Reference card: the sound of Llanero (27 Dec 2026, workflow `reach-the-reference`)
**Reference:** the real things themselves: a slingshot let go, a stone hitting packed dirt, pebbles scattering, a ricochet. **Owner's words:** snap + body + sub thump; impact + texture + spray + one signature sound; "short when it fires fast"; pitch 0.92 to 1.08; a real sound = its real recording.
**Moments:** shot (every 0.6 s at level 1, 0.42 s at level 4) · hit (0.17 to 0.36 s later) · many of him at once.

| # | Must be true | Old version (read from the code) |
|---|---|---|
| 1 | A shot is 3 recordings, a hit is 4 | FAILS: one each |
| 2 | Pitch 0.92 to 1.08, the same for all layers of one shot | FAILS: 0.94 to 1.06 shot, 0.9 to 1.1 hit |
| 3 | 3 to 5 versions of the first layer, never the same twice in a row | Shot: 3 cuts of 2 recordings, passes. Hit: 4 cuts, but of a finger popping out of a mouth, no stone: FAILS |
| 4 | Every layer is over within 0.3 s, so it never runs into his next shot | Passes: must stay true |
| 5 | At most 14 fight sounds at once | FAILS: no limit in total |
| 6 | A calm fight (5 units) loses no shot | Passes: must stay true |
| 7 | As loud as the old one, within 2 dB, at the same volume | To measure in Studio |
| 8 | Heard on a phone speaker: the first layer has its strength above 1 kHz | To measure in Studio; if there is no way to read it, the owner's phone decides |

**Must NOT change:** music, voices, whistles, jingles, menu sounds, the upgrade notes that are in tune, anything the owner picked by ear.
**Speed:** frame time with 20 units firing, not worse than before.
**Rounds:** 3 at most. A row for every miss: round / line / reference shows / ours shows / guessed cause / one change to try / result.
**Judge:** fresh agent, sees only measurements, order swapped, one secret equal pair. It cannot hear. **The owner's ear decides,** with an old / new switch.

| Round | Line | Reference | Ours | Cause (guess) | Change | Result |
|---|---|---|---|---|---|---|
