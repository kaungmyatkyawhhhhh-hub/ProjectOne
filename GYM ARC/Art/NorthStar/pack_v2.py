# Packs Blender's v2 renders (on black, with bloom) into Roblox textures: alpha = brightest channel, colour un-premultiplied.
# Flipbooks -> 4x4 1024 sheets. Nothing is drawn here; all art comes from render_v2.py (Blender).
import os, numpy as np
from PIL import Image
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, "tex_raw2"); O = os.path.join(H, "textures"); os.makedirs(O, exist_ok=True)
def keyed(p):
    a = np.asarray(Image.open(p).convert("RGB")).astype(np.float32) / 255
    al = a.max(axis=2)
    rgb = np.where(al[..., None] > 1e-4, a / np.maximum(al[..., None], 1e-4), 0)
    return Image.fromarray((np.dstack([rgb, al]) * 255).clip(0, 255).astype(np.uint8), "RGBA")
for n in ("glowA", "glowB", "flareA", "flareB", "trailA", "trailB", "sigil"):
    keyed(os.path.join(R, n + ".png")).save(os.path.join(O, f"ns2_{n}.png"))
for fb in ("flame", "burst2"):
    sheet = Image.new("RGBA", (1024, 1024))
    for i in range(16):
        sheet.paste(keyed(os.path.join(R, fb, f"{i:02d}.png")), ((i % 4) * 256, (i // 4) * 256))
    sheet.save(os.path.join(O, f"ns2_{fb}.png"))
# contact sheet on dark blue for review
names = ["glowA", "glowB", "flareA", "flareB", "sigil", "flame", "burst2"]
cs = Image.new("RGBA", (7 * 300, 300 + 140), (14, 18, 40, 255))
for i, n in enumerate(names):
    im = Image.open(os.path.join(O, f"ns2_{n}.png")).resize((290, 290))
    cs.alpha_composite(im, (i * 300 + 5, 5))
for j, n in enumerate(("trailA", "trailB")):
    im = Image.open(os.path.join(O, f"ns2_{n}.png")).resize((512, 128))
    cs.alpha_composite(im, (5 + j * 540, 305))
sun = Image.open(os.path.join(H, "gate", "sunstar_front.png")).convert("RGBA").resize((128, 128))
cs.alpha_composite(sun, (1100, 305))
cs.save(os.path.join(H, "gate", "v2_contact.png")); print("ok")
