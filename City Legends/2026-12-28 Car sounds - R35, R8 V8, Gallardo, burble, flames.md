# Car sounds and flames: what the owner asked and what was done (28 Dec 2026)

In Studio, saved (version 3176 and later), driven in a Play. Not live, **nobody has listened yet**.

| Owner said | Done |
|---|---|
| "fix the burble sound" | It was one short pop played slowly, again and again. Now a real recording of a burbling exhaust (two takes by xVlbez: 101402971694881, 95465698621487), played once each time you lift off |
| R35: 106611475215254 ("the usual one"), idle 17816049630, start 17808874091 | All three in, for the GT-R and its Zenith. Low and Mid are the two loops that played with "the usual one" before 21 Nov |
| R35: 991102089, "this one has an acceleration sound" | It is one full-throttle pull from 1,300 to 6,900 rpm in 7.6 s. The game now plays it **only while the car really accelerates**, from the place and at the speed that fit the car's own revs. Cruising uses the steady loops |
| Tyre screech 5574755868 | In. It is one skid with silence round it, so only its loud part (0.35 to 1.2 s) goes round |
| Crackle 1618282056 | In. It is a whole lift-off (1.4 s), so it plays once, not 12 times over itself |
| Type 42 V10 becomes a V8 | "Precision Type 42 V8": 414 hp, 430 Nm, limiter 8,250, 187 mph, 0-60 in 4.4 s. Start, idle and low revs are real R8 V8 recordings. **Above 2,100 rpm the store has none**, so the older RS 6's 4.2 V8 (same engine family, same recordist) plays there. The body is still the model of the V10 car |
| Gallardo = R8 Lightweight | Both Gallardos: same sounds, loudness and tone |
| Flames too quick, one big pop | `shared/FlameRule.lua`, below |

## How flames work now
- (28 Dec, later: quick cars never got hot in town, so they never lit. Now hot after 2.2 x the car's own 0-60 time, 16 s at most. Why and what: `Games/CityLegends/build/flames28/NOTES.md`; test: `python tools/cars/flames_test.py`.)
- A flame needs: the part, a hot exhaust (5 to 16 s of hard driving), high revs, a gear from 2 to about 4 (one more for each gear over 6), half a second or more of full throttle before it, and 5 to 8 s since the last one.
- Most cars: **one** big flame and one deep bang ("Exhaust Backfire", Zephyred, 224565223). The new turbo BMWs, AMGs, the Focus, the 22B and the Brava: 2 or 3. Anti-lag: a chain.
- The Flame Tune alone gives no more pops and bangs. Those are the Pop, Crackle and Anti-Lag maps.
- A catless pipe without the Flame Tune: a small one, 700 rpm later, half as often.
- 59 of 65 cars can have the Flame Tune, all Japanese ones too. Not: Maybach GLS and S 680, Bentayga, the Veyrons (no real one found).
- The numbers per car are estimates, see [[2026-12-28 Flame tunes - what real cars do]].
- The pipes of every car are measured on its own model (`tools/exhaust/tips_offline.py`, 44 rows new or corrected in `ExhaustTips.lua`), one flame per opening.
- The look: our own film of 16 pictures of a real backfire, once from the side and once from behind, a white one for blue nitro (`tools/exhaust/flame_picture.py`). One particle is one flame. A picture that lies along its way needs `Rotation = -90`.
- Seen in a Play: GT-R and SVJ, one bang and one flame at a hot launch, none in the five seconds after. Not seen: nitro, the G 63's side pipes.

## How it was measured
Studio's `AudioPlayer:GetWaveformAsync` gives the sound wave of a store sound that can't be downloaded. Strongest line in Hz x 120 / number of cylinders = rpm (V6: x 20). Names lie: "r8_v8_4k_exh" is 2,136 rpm.

Loudness was measured too: the screech recording is four times louder than the old one, so it plays at 0.36.

**Lesson:** a flash of 0.2 s can't be tested by looking at a light when the PC runs at 10 fps. Listen for its sound (`DescendantAdded`), then hold the car still for the photo.

## Tests
`python tools/sound/test_soundplay.py` (57 other cars sound exactly as before, R35's pull stays within 4% of the revs) and `python tools/exhaust/flame_test.py`.
