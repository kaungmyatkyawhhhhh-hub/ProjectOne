---
date: 2026-11-11
tags: [megabite, build, quests, onboarding, sound]
status: built in Studio, compile-checked + quest logic unit-tested WITHOUT Play. Not published. Owner tests.
---
# MEGA BITE: watch-study changes built (11 Nov, ~04:10-04:40)

Back to [[00 MEGA BITE Home]]. Research: [[Roblox Playbook/Research notes/2026-11-11 Watch study - Titan Simulator clips + Venom sound measured (YouTube in the browser)]].

Owner (11 Nov, 03:55): "with that research, do we have to change some stuff in Mega Bite too". Most of it was already in the build; six small changes, no new models, no redesign.

> **The bank was removed later on 11 Nov**, so the vent and bank20 quests below are gone. Current quest chain: [[2026-11-11 MEGA BITE - Bank removed (EXP straight in, quests updated)]].

## The six
1. **First quest = "Eat 5 fish to GROW"** (reward 3). The vent quest moved to just before the Open Sea: "Find the BANK VENT" (reward 6). New order: eat5, eat10, index3, piranha, vent, open, bank20, escape, barra.
   - **Saved BY ID now**, not by position: new saved fields `QuestId` (current id; `r<n>` = the n-th repeatable) and `QuestsDone` (finished ids). `QuestIndex` is only a cache.
   - Old saves are converted with `C.QuestsLegacyOrder`: everything before their old position counts as done, the old current quest is kept wherever it moved, and anyone past the start gets "Eat 5" marked done.
   - Unknown or already-done id → the first unfinished quest. After every quest, the next one is the first unfinished quest from the TOP, so a moved quest never makes anyone skip another (found while testing: an old player on the vent would have skipped eat10 / index3 / piranha forever).
   - Unit test (mock saves, the shipped code): 10 cases all right (brand new → eat5; old on vent → vent, then eat10; old on index3 → index3; old repeat 2 → r2; unknown → first unfinished …).
2. **Welcome school** (`MB_FishServer`): a NEW player's shark (Minnow, 0 EXP) gets the nearest Minnow-sized reef school (Shrimp / Sardine / Damsel / Puffer) moved `C.Fish.WelcomeAhead = 25` studs in front of the spawn at spawn height, held `C.Fish.WelcomeHold = 8` s (or until eaten). Never for a player with EXP.
3. **Evolve sting only for evolve + Fossilize.** Golden fish caught → BankDing (`MB_FishClient`); store purchase → BuySuccess (`MB_StoreUI`); taking the crown → BankDing (`MB_SharkTags`); also the crown bounty from step 6 → BankDing (`MB_PvPClient`). Kept: the evolve handler (`MB_FishClient`) and Fossilize (`MB_HUD`).
4. **Second hit on EVERY evolve** (`MB_HUD`): the celebration got an optional second beat; `C.EvolveAbilityDelay = 1.0` s after the celebration really starts, "NEW ABILITY: FRENZY!" (etc.) punches in with SizeUp + a glint + a buzz. Timed from the celebration's own start, so the queue (crown bounty + evolve) still shows both. Celebrations with a second hit stay up 2.6 s instead of 1.9. (Before: Piranha only, a late toast that the celebration hid.)
5. **Size = pitch** (`MB_Sounds`): `C.SoundPitch = {1,1,1,1,0.92,0.85,0.78}` × the random jitter, for `C.SoundPitchFamilies` = Bite, Gulp, EatPop, DartWhoosh, Swish, HurtBonk only. `S.Play(name, parent, evo)`: the evolution passed in, else the shark the sound sits on (its model's `Evo` attribute: players, PvP bots, and now predators: `MB_PredatorClient` sets it from the model key), else the local player's Evo for 2D sounds. UI / bank / evolve / ability sounds never pitched.
6. **"Big Jaws" → "Big Chomper"** (`C.Predators.Types.GreatWhite.name`); every pop reads the name from config, no other copy.

## Checked
- All 12 touched scripts compile (`loadstring`), config values read back right. No Play, no publish.
- Two mistakes of mine caught and fixed during the edit: a comment typed inside the golden-fish toast string, and a comment that commented out the rest of the predator's config line.

## Why (from the study)
- First quest was a walk to the BANK VENT, but reef food is not carried (nothing to bank yet); both reference games make the core action the first goal.
- Schools spawn at random (about 38 reef groups ~80 studs apart, 3-6 s of swimming for a Minnow), so no first bite was guaranteed.
- The evolve sting played for five things (evolve, golden fish, purchase, crown, Fossilize). Venom's big burst is rare (5 in 500 s), which is why it lands. `BuySuccess` existed and was never used.
- Only the Piranha evolve had a second hit; Venom's boss kill is a double hit ~1 s apart, and every evolve unlocks an ability.
- Size = pitch was in the sound plan (Reef Shark set: Hammerhead 0.92, Great White 0.85, Megalodon 0.78) but not wired.
- "Jaws" is the famous shark film (same lesson as "Rampage" in Stomp Evolution). "Big Chomper" not yet checked against other games.

## Already right (no change)
| Finding | MEGA BITE now |
|---|---|
| Every action pays, no waiting | no bite cooldown, a whole school in one pass, a "+N" for every fish |
| Your body is the score | the body grows, size tags, the crown (built 11 Nov) |
| All sizes in one place | one bank vent, 60 studs from the spawn: every big shark swims past the new players, and cannot hurt them there |
| Rebirth among the giants | Fossilize: back to a Minnow in the same server, EXP x2 |
| No pay to win | x2 EXP is the strongest pass; nothing bought works in the Trench |
| The goal on screen | NEXT shows on every bite and stays up for the last 20%. It fades when nothing changes, which is the owner's free-ocean HUD choice. Keep. |
| Sound weight and density | a modelled 20 s of reef eating (ambience + tail swish + chomp + gulp + pops, at the game's volumes): 37% of the energy at 60-250 Hz and 3.0 sound starts a second, against Venom's 45% and 4.0. Close enough. Measure a real recording at the phone test. |

## Our sound files, measured (same bands as the Venom table)
| Sound | Length | 60-250 Hz | 250-2,000 Hz | above 2,000 Hz |
|---|---|---|---|---|
| Eat pop 1 / 2 / 3 | 0.26 / 0.25 / 0.34 s | 3 / 3 / 1% | 66 / 61 / 97% | 31 / 35 / 1% |
| Bite chomp 1 / 2 | 0.32 / 0.52 s | 52 / 43% | 31 / 39% | 16 / 16% |
| Gulp | 0.57 s | 49% | 44% | 2% |
| Swim swish | 0.25 s | 2% | 59% | 39% |
| Evolve sting | 2.08 s | 11% | 60% | 22% |
| Size up | 0.80 s | 0% | 60% | 40% |
| Bank ding | 1.42 s | 0% | 83% | 17% |
| Hammer Ram | 0.91 s | 46% (+42% under 60 Hz) | 10% | 2% |
| Safe Reef ambience | 20 s loop | 62% | 22% | 0% |
The chomp and gulp carry the weight; the pops are light on purpose (cute). Fine as a set.

## Still open
- Our sim (exptune T4, 9 Nov) keeps 89% of kids at 5 min but 21% at 15 min and only knew 3 evolutions: re-run both kid sims on the live numbers (7 evolutions, Trench, Fossilize) before launch (done 13 Nov, see the rounds in `MEGA BITE/Calc`).
- Music: only a quiet ambience loop. Venom shows a steady low bed that looks like music (not confirmed). Decide at the phone test.
- The sound density match is from a modelled 20 s: measure a real recording at the phone test.
