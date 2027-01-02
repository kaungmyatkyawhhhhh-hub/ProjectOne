# Rain, second report

Owner, 2 Jan 2027: "rain should look realistic, the old one was realistic, its just that the patterns keep repeating and looks like a rug instead of rainy,slippery roads"

So: keep the old wet look (the strong shine), take only the repeating away. Not a new, weaker look.

## What it was and what we did
- Version 3658 had taken the water film out of the picture: no rug, but the road was only dark, not wet.
- Three roads tried side by side in the running game, same camera. Best: **the old wet picture with `MaterialPattern.Organic`** (Roblox turns every tile at random). Trees and the fence mirror in the water, no rows. Our own new film (15 studs, `tools/road_surface/wet_film.py`) looked worse and is not used.
- At night the wet asphalt is 1.4x lighter instead of darker: stones in the headlights, long lamp streaks, red tail light on the crossing.
- **Lesson:** a picture that repeats = try `MaterialPattern.Organic` first. It costs nothing.
