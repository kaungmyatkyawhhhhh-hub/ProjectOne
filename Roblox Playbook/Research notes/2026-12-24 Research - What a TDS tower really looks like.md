# What a TDS tower really looks like (24 Dec 2026)

Why: the owner on our sculpted Llanero: "it look too realistic now, it has to be like TDS. go lookup TDS towers".
Seen: 20 current towers (default icons, Aug 2026) and all six levels of the Cowboy on tds.wiki, plus skins in picture search. Pictures were only looked at, not saved.

## The rules
1. **The body is a Roblox R6 body.** Torso 2 x 2 x 1, arms and legs 1 x 2 x 1, crisp boxes with a SMALL bevel (about 0.05 to 0.08). Not pillows, not sculpted. No fingers, no elbows, no knees, no neck.
2. **The head is the Roblox head** (a short upright cylinder with soft edges). The face is flat and printed: plain oval black eyes (a dot of light at most tiny; two judges who looked at five of them saw none), thick slanted brows, a white grin. No nose, no ears, no 3D eyes. Sunglasses, goggles or a scarf replace the face at higher levels.
3. **The pose sells it.** Both arms are up at the shoulder and hold the weapon in front of the chest, or aim it. The arms cross the body and hide part of it. Nobody stands with hanging arms. One leg a little forward.
4. **The weapon is the most detailed thing** and close to real proportions: drum, hammer, sights, wood and steel. It sits against the square fist.
5. **Detail sits on the gear, the body stays plain:** belt with a modelled buckle and rounds, a cross strap of ammo, holster, rolled cuff as its own thick band, collar flaps, boots as a shell with a rim and a sole line.
6. **Everything worn is a shell about 0.05 bigger than the limb,** with a clear step at its edge. That step is what makes it look made.
7. **Colour:** three calm colours (khaki, brown, near black), bright skin, one metal, one small accent. No saturated cloth, no printed patterns.
8. **Hats and hair are the only round, sculpted shapes.**

## How a tower grows (Cowboy)
0 plain hat, one gun. 1 black gloves with finger straps. 2 sunglasses. 3 a second gun, rounds round the hat. 4 a scarf. 5 armour under the shirt, a headset, glowing red guns.
The body and colours stay; each level adds ONE thing you can see from above, and the last one adds light.

## For us
- Human units (Llanero, Abuela) follow all of this. Animal and creature units can be sculpted (TDS does that for pets and enemies), but keep the same crispness and calm colours.
- Our own story: straw hat, ruana, slingshot, lasso. Never copy a TDS costume.
- First unit built this way: the Llanero (`Games/LegendsTD/art/llanero/r6`). What still separated him from the real ones: too many small parts (fringe, lasso, buttons, boot straps), a round soft weapon, bright colours. Big plain blocks with one or two accents win.

## How big a tower is next to the player (24 Dec 2026)
- **Measure against a normal player only.** Many YouTubers wear a mini avatar, then towers look as tall as they are. My first number was wrong for that reason (the owner saw it: "This guy is using mini player size").
- Normal player on tiled floor, video LnAVdFehXIY (Spring Frenzy skins showcase) at 25 s, 466 s and 530 s: a tower is about 0.87, 0.93 and 0.77 of the player, corrected for distance. Estimates, not exact.
- They stand straight on the floor. No stand, no podium. The level shows in the gear, hardly in the size.
- Pointing at a tower shows a small sign with whose it is, its name and its level; an enemy shows name and health / full health (the owner's description, the tower sign is also in the video at 530 s).
- Ours: people 0.75 at level 1 and 0.8 at level 4, legends at most 0.9.

## Dark and tall ones (tds.wiki pictures, looked at 24 Dec 2026 for El Silbon)
Harvester, Grave Digger, Hallow Punk, Executioner, Necromancer, Slasher, Fallen King, Fallen Reaper, Templar, Slow King.
- **Dark comes from big plain dark blocks and ONE burning colour** (eyes, one seam, one gem). Not from horror details.
- Eyes are large, slanted and flat. They are the first thing you see from above.
- Ragged cloth = a few big zigzag teeth on a thick shell, not many thin strips.
- Tall ones keep R6 boxes and stretch only the legs or the coat.
- **Dark in the render is not dark in the game.** A map's blue ambient and a dusk grade lifted our near-black purple to a bright toy purple. Judge colours in the match, then pull the blue channel down (`Models.Boss` tint .85 .8 .55).

## Not every tower is a Roblox figure (25 Dec 2026, the owner)
- "We dont need to do all, tds also has some towers that arent in the roblox character style."
- So: people get the R6 body (Llanero, Abuela, El Silbon). Animals, creatures and houses keep their own body (Capybara, Gallo, Chupacabra, Baba Yaga's hut, Kappa). They only have to show their level: `Games/LegendsTD/art/level_check.py`.
