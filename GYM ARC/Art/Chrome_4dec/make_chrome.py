# Fake-reflection chrome texture (owner 4 Dec: "metal reflection makes the game look premium").
# A studio-chrome band profile baked into the colour map, so it reads as chrome even on low graphics (phones).
import numpy as np
from PIL import Image
N = 512
x = np.linspace(0, 1, N)
# key points (position, brightness): dark floor, soft bounce, hot highlight, mid, deep dark, second highlight
pts = [(0.0, 0.18), (0.12, 0.30), (0.22, 0.62), (0.30, 0.97), (0.36, 0.78), (0.48, 0.40),
       (0.60, 0.14), (0.72, 0.26), (0.82, 0.70), (0.88, 0.88), (0.94, 0.45), (1.0, 0.18)]
px, py = zip(*pts)
prof = np.interp(x, px, py)
# slight cool tint like polished steel
rgb = np.stack([prof * 0.96, prof * 0.98, prof * 1.03], -1).clip(0, 1)
tex = np.repeat(rgb[:, None, :], N, axis=1)  # rows vary = horizontal bands
noise = np.random.default_rng(1).normal(0, 0.006, (N, N, 1))
tex = (tex + noise).clip(0, 1)
Image.fromarray((tex * 255).astype(np.uint8)).save("chrome_bands_h.png")
Image.fromarray((np.transpose(tex, (1, 0, 2)) * 255).astype(np.uint8)).save("chrome_bands_v.png")
# metalness (white) and roughness (low) maps
Image.new("L", (64, 64), 255).save("chrome_metal.png")
Image.new("L", (64, 64), 40).save("chrome_rough.png")
print("ok")
