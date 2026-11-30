# Gem Mine ambience: sound table (30 Nov 2026)

Our own synthesis, no samples: `make_mine_ambience.py` (numpy / scipy, then ffmpeg to OGG). Files in `out/`. Uploaded to the game's group, all Approved. Played by `StarterPlayerScripts.GemMineLifeClient` only while you are in the mine; SoundGroup Gameplay. Not listened to by Claude: loudness was measured only.

| Sound | Asset id | Length | Where | Volume | Plays |
|---|---|---|---|---|---|
| mine_bed (cave tone) | 140114823578125 | 24 s loop | everywhere in the room | 0.16 | always |
| mine_hum (crystal hum, C major pentatonic) | 97301997504364 | 16 s loop | at the geode, heard to 55 studs | 0.22 | always |
| mine_water (trickle) | 111764548849942 | 10 s loop | at the pool, 32 studs | 0.30 | always |
| mine_fire (forge fire) | 78012027088438 | 8 s loop | at the furnace, 36 studs | 0.35 | always |
| mine_cart (wheels on rails) | 101123804122798 | 4 s loop | on two of the four carts, 38 studs | 0.22 | pitch follows the cart's speed |
| mine_drip1 / 2 / 3 | 103690617245061 / 98490766757133 / 79253307756127 | 1.6 s | pool and two stalactites | 0.40 | one every 3 to 8 s, pitch ±8% |
| mine_clink1 / 2 (far pickaxe) | 104298530537899 / 106862889646591 | 2.3 s | two far corners, 140 studs | 0.22 | one every 14 to 30 s |
