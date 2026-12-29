"""The lamps' two pictures (29 Dec 2026): lamp_glow = a disc with a thin rim (a lens), glare = a bright point that dies off softly (street lamps, head lamps)."""
import numpy as np
from PIL import Image
N = 128
y, x = np.mgrid[0:N, 0:N]
r = np.hypot(x - 63.5, y - 63.5) / 64
core, halo = 1 / (1 + np.exp((r - .2) / .025)), .5 * np.exp(-(r / .26) ** 1.5)
a = np.clip(core + halo * (1 - core), 0, 1) * np.clip((1 - r) / .25, 0, 1)
Image.fromarray(np.dstack([np.full((N, N, 3), 255), a * 255]).astype('uint8'), 'RGBA').save('imports/sync/traffic_lamps/lamp_glow.png')
a = 1 / (1 + (r / .075) ** 2) ** 1.15
a = np.clip((a - a[63, 0]) / (1 - a[63, 0]) * 1.25, 0, 1) * np.clip((1 - r) / .4, 0, 1)
Image.fromarray(np.dstack([np.full((N, N, 3), 255), a * 255]).astype('uint8'), 'RGBA').save('imports/sync/traffic_lamps/glare.png')
