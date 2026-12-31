"""night_sky_lift.py (31 Dec 2026, rival video 3: a deep blue night with clouds you can see; ours was nearly black).
Roblox shows a night sky 5 to 10 times darker than its picture. This lifts the dark blue of the sky of 29 Dec about 2 times and leaves
the bright cloud edges; one curve for all five faces, so no seam. In: imports/sync/sky29/n_*.png   Out: imports/sync/sky31/n_*.png
    python tools/night_sky_lift.py   then tools/upload_check.py, then the ids in DayCycle (RivieraSkies.Night)"""
import os
import numpy as np
from PIL import Image

os.makedirs("imports/sync/sky31", exist_ok=True)
POWER = np.array([.74, .70, .62])  # smaller = brighter; blue most: navy, not grey
for f in ("Bk", "Ft", "Lf", "Rt", "Up"):
    a = np.asarray(Image.open(f"imports/sync/sky29/n_{f}.png").convert("RGB"), float) / 255
    b = a ** POWER
    out = (b * 255 + np.random.default_rng(3).uniform(-.5, .5, a.shape)).clip(0, 250)
    Image.fromarray(out.astype("uint8")).save(f"imports/sync/sky31/n_{f}.png")
    print(f, a.reshape(-1, 3).mean(0).round(2), "->", b.reshape(-1, 3).mean(0).round(2))
