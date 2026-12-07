"""In-game Store art (the Store's steel card draws its own frame and light): the full render with a soft
rounded vignette that fades the energy field into the card (aura-portrait method, no hard square edge),
plus the wordmark. Transparent 512. usage: python cutout.py [keys...]"""
import sys, os
import numpy as np
from PIL import Image
from badge import wordmark, S
from icons import SPEC
os.makedirs("art", exist_ok=True)
keys = sys.argv[1:] or [k for k in SPEC if os.path.exists(f"raw/{k}.png")]
y, x = np.mgrid[0:S, 0:S].astype(np.float32)
# superellipse distance: squarer than a circle so the shoulders keep their width
d = ((np.abs(x - 255.5) / 256) ** 4 + (np.abs(y - 262) / 262) ** 4) ** 0.25
fade = np.clip((1.0 - d) / 0.16, 0, 1) ** 1.4
for k in keys:
    tier, lines, wy, ww = SPEC[k]
    im = Image.open(f"raw/{k}.png").convert("RGB").resize((S, S), Image.LANCZOS)
    a = np.dstack([np.asarray(im), (fade * 255).astype(np.uint8)])
    out = Image.fromarray(a, "RGBA")
    if lines:
        w = wordmark(lines, tier, ww)
        if w.size[0] > S * 0.96:
            w = w.resize((int(S * 0.96), int(w.size[1] * S * 0.96 / w.size[0])), Image.LANCZOS)
        out.alpha_composite(w, ((S - w.size[0]) // 2, min(S - w.size[1], int(S * wy - w.size[1] / 2))))
    out.save(f"art/{k}.png"); print(k)
