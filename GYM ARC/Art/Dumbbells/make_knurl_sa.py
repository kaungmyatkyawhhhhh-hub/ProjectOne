# SurfaceAppearance maps for the knurled grip: diamond pyramids (24 per tile), steel colour with dark cut valleys, full metal.
import numpy as np
from PIL import Image
N = 512; k = 24
y, x = np.mgrid[0:N, 0:N] / N
a = np.abs(((x + y) * k) % 1 - 0.5); b = np.abs(((x - y) * k) % 1 - 0.5)
h = np.minimum(a, b) / 0.5            # 0 in the grooves, 1 at pyramid tips
col = 0.30 + 0.42 * np.clip(h * 1.6, 0, 1) ** 0.7
rgb = np.stack([col * 0.93, col * 0.95, col], -1)
Image.fromarray((rgb * 255).astype(np.uint8)).save("maps/knurl_color.png")
Image.fromarray(np.full((N, N), 255, np.uint8)).save("maps/knurl_metal.png")
print("ok", col.mean())
