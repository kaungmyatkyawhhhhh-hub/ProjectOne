"""29 Dec 2026: the night sky was pitch black on screen (Roblox shows a night sky picture far darker than it is); a real night photo
over Yangon reads 17,24,45. The same curve on every face, so the seams stay closed. In: imports/sync/sky/night_*.png, out: sky29/."""
import numpy as np
from PIL import Image
for f in ('Bk', 'Ft', 'Lf', 'Rt', 'Up'):
    a = np.asarray(Image.open(f'imports/sync/sky/night_{f if f != "Up" else "up"}.png').convert('RGB')).astype(np.float32) / 255
    g = 1 - np.exp(-a * np.array([1.95, 2.25, 3.2], np.float32))
    Image.fromarray((np.clip(g, 0, 1) * 255).round().astype(np.uint8)).save(f'imports/sync/sky29/n_{f}.png')
    print(f, (g[50:80].mean((0, 1)) * 255).round(), (g[480:500].mean((0, 1)) * 255).round())
