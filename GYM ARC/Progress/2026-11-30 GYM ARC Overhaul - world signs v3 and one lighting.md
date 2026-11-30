# GYM ARC overhaul: world signs v3 and one lighting (30 Nov 2026)

Follows `GYM ARC/Overhaul/00 Overhaul bible - why it looks bad and the one direction.md`. My part of the split: world texts and signs, lighting, rooms, the fun loop. Saved as place version **2290** (not published; signs and lighting were 2282, the spawn move 2288, the banner move 2290).

## Why the earlier sign pass was wrong
The morning's text pass got 10/10 from ChatGPT and Gemini, and the owner still called it ugly. The reviewers had seen our captures alone. With ours beside real frames (Gym Monster, Rivals, Pet Simulator 99, 99 Nights in the Forest; sheet `GYM ARC/Review/2026-11-30 overhaul audit/world_ours_vs_refs.jpg`) both said the opposite of what they had asked for before:
- "The signs look like shop UI mounted on walls": gold bevels, ribbons, price pills, gradients, thick outlines, depth copies.
- Lighting: indoors murky orange-brown, outdoor snow blown out; no single personality.
- No focal landmark per room, a chaotic ceiling, noisy brick and rock, machines without bays.
- Name tags stack in front of signs.

## Done
### Signs (all 148, `ServerStorage._Builders.SignKit` v3; v2 kept as `SignKit_v2_30Nov`)
- One flat navy face `#142239` with one border `#2A436E`, 6% corners. No plate art, gloss, rims, gradients or depth copies.
- Upright Montserrat: titles ExtraBold, second lines Bold, outline 3% of the text height.
- Colour by job: white names, a requirement in blue `#6AA6FF` (was gold), yellow only on the Hall of Fame title, red face only on Christmas event signs.
- Frost Titan sign (`_Builders.TitanSignFace` v3; v2 kept): navy face, FROST TITAN white, LEGENDARY SKIN and the price in yellow, candy cane + 750 with no pill, the purchase line soft white. The gold frame mesh is slate blue, matte.
- CHRISTMAS STRONGMAN banner: matte red face, navy trim, white upright words; second line cut to LIFT THE MEGA GIFT.
- Gem Mine entrance: the ALTER 15+ plate repeated the lock plate, so it is gone (in `ServerStorage.RemodelBackup.GemMine_AlterPlate_before30Nov`).

### Lighting (old values kept as `Before30Nov_*` attributes on Lighting)
| Setting | Was | Now |
|---|---|---|
| Ambient (indoor fill) | #6E6052 brown | #8794AE cool |
| ExposureCompensation (base) | -0.15 | -0.25 |
| ShadowSoftness | 0.45 | 0.65 |
| EnvironmentDiffuseScale | 0.5 | 0.65 |
| EnvironmentSpecularScale | 0.7 | 0.35 |
| Bloom intensity | 0.25 | 0.14 |
| GymGrade contrast / saturation | 0.10 / 0.12 | 0.05 / 0.10 |
| ColorShift_Top (warm key) | none | #4A3212 |

`GymMoodClient`: each gym's exposure +0.10 so interiors keep their level under the lower base (Starter 0.55, Pro 0.65, Powerlifting 0.10, Gem Mine -0.02).

### Spawn (rooms, first item)
- The spawn pad was at the origin, outside the Starter Gym's front wall under the covered entrance, so the first view was a brick corner in a dark alcove. It is now at (0, 0, -18), 14 studs inside the gym, same facing. The first view is the gym floor with the room ahead (`Review/2026-11-30 overhaul audit/spawn_first_view_after.jpg`). The old place is in the pad's `PosBefore30Nov` attribute.
- Checked as an existing player (first view, console clean) and as a new player (intro runs, then the player is put on the flat bench as before).

- CHRISTMAS STRONGMAN banner moved from mid-gym (z -33.55) to the far end (z -76), over the way to the Winter Yard door: the first clear spot there (nearer the wall the bulb strings and wall lamps hang in front of it). Old place in the model's `ZBefore30Nov` attribute. The ceiling lamp I had moved out of its way in the morning is back in its grid place.
- Returning-player flow from the new spawn (roll reveal, then Benny's shot): no wall in either, and the banner is no longer behind the name tags. HUD at spawn (objective card, five tiles, height bar) is clear of the player.
- Seen in that flow, HUD session's area: in one run Benny's first shot had the player's back filling the frame with Benny hidden behind (`benny_shot_player_blocks_boss.jpg`); the roll card's quote pill sits on top of a story line.

## Second side-by-side (no scores yet; `world_ours_vs_refs_r2.jpg`)
Both: signs and lighting moved the right way. Still wrong, in their order:
1. Noisy brick, rock and mixed prop materials (rooms pass).
2. The Starter Gym ceiling: beams, hanging lamps, bulb strings, diamond plate.
3. No focal landmark per room; machines without clear bays and aisles.
4. Frost Titan sign: snow cap and icicles still chunky (mesh), pedestal cyan glow fights the sign.
5. Gem Mine entrance: purple roof lines and wreaths are noise; the lock plate should be bigger with a padlock icon.
6. The banner belongs at the Winter Yard entrance, not mid-gym.
7. Name tags (player title, NPC names) float in front of signs.

No 10/10 has been asked for on this direction yet: the rule is fix the "amateur" list first, then score.

## Not done (my part of the split)
- Rooms: materials, ceiling, station layout, focal landmarks, gym by gym.
- Mesh changes to the Titan sign and the Gem Mine entrance.
- Boss gear: Onyx's headgear reads as a black bar across his face with a neon arrow on top (seen by the HUD session in the boss portraits).
- The fun loop for the whole game (kid sims, new goals and moments).
- The Frost Titan loading picture reshoot (now the sign changed twice; the Edit viewport must be full height first).
- Other gyms' lighting were not captured after the change (Pro, Powerlifting, Gem Mine inside, night).
