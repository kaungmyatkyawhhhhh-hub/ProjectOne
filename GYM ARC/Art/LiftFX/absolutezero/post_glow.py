# EEVEE glow renders (glow_raw/) -> white sprites for tinting in game (textures/): alpha = brightness (max channel),
# colour white; an edge fade so nothing is cut at the border. Also a preview on navy (gate/glow_preview.png).
import numpy as np, glob, os
from PIL import Image
os.makedirs("textures", exist_ok=True)
tiles = []
for f in sorted(glob.glob("glow_raw/*.png")):
    a = np.asarray(Image.open(f).convert("RGB")).astype(np.float32) / 255
    al = a.max(axis=2)
    N = al.shape[0]; y, x = np.mgrid[0:N, 0:N] / (N - 1) * 2 - 1; r = np.sqrt(x * x + y * y)
    al *= np.clip((1 - r) / 0.08, 0, 1)
    img = np.zeros((N, N, 4), np.uint8); img[..., :3] = 255; img[..., 3] = (np.clip(al, 0, 1) * 255).astype(np.uint8)
    name = os.path.basename(f)
    Image.fromarray(img, "RGBA").save("textures/" + name)
    tint = np.array([0.44, 0.83, 0.97]); core = al[..., None] ** 2.2
    prev = np.array([0.04, 0.07, 0.16]) * (1 - al[..., None]) + (tint * (1 - core) + core) * al[..., None]
    tiles.append(Image.fromarray((np.clip(prev, 0, 1) * 255).astype(np.uint8)).resize((300, 300)))
p = Image.new("RGB", (310 * len(tiles), 300))
for i, t in enumerate(tiles): p.paste(t, (i * 310, 0))
p.save("gate/glow_preview.png"); print("ok", len(tiles))
