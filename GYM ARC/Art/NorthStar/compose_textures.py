# Packs the Blender renders (tex_raw/, render_flipbooks.py) into the game textures with a soft bloom (blurred glow under
# the crisp shapes), the starburst's spec opacity per frame, and phone sizes (<= 512 px, build_spec.json).
#   textures/ns_burst_4x4.png 512   textures/ns_twinkle_4x4.png 512   textures/ns_dust_2x2.png 256
#   textures/ns_trail.png 512x64    textures/ns_constellation.png 512x256
import json, os
import numpy as np
from PIL import Image, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
RAW, OUT = os.path.join(HERE, "tex_raw"), os.path.join(HERE, "textures")
os.makedirs(OUT, exist_ok=True)

def bloom(im, radius, gain=0.9, tint=(255, 236, 170)):
    a = np.asarray(im).astype(float) / 255
    glow = np.asarray(im.filter(ImageFilter.GaussianBlur(radius))).astype(float) / 255
    ga = glow[..., 3:4] * gain
    gcol = np.array(tint) / 255 * 0.5 + glow[..., :3] * 0.5
    # crisp over glow ("over" compositing)
    A = a[..., 3:4]
    out_a = A + ga * (1 - A)
    out_rgb = (a[..., :3] * A + gcol * ga * (1 - A)) / np.maximum(out_a, 1e-6)
    return Image.fromarray((np.concatenate([out_rgb, np.clip(out_a, 0, 1)], -1) * 255).astype(np.uint8), "RGBA")

def sheet(frames, n, cell):
    S = Image.new("RGBA", (n * cell, n * cell), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        S.paste(f.resize((cell, cell), Image.LANCZOS), ((i % n) * cell, (i // n) * cell))
    return S

op = json.load(open(os.path.join(RAW, "timing.json")))["burst_opacity"]
frames = []
for i in range(16):
    f = bloom(Image.open(os.path.join(RAW, "burst", "f%02d.png" % i)).convert("RGBA"), 6)
    arr = np.asarray(f).copy(); arr[..., 3] = (arr[..., 3] * op[i]).astype(np.uint8)
    frames.append(Image.fromarray(arr, "RGBA"))
sheet(frames, 4, 128).save(os.path.join(OUT, "ns_burst_4x4.png"))
sheet([bloom(Image.open(os.path.join(RAW, "twinkle", "f%02d.png" % i)).convert("RGBA"), 4) for i in range(16)], 4, 128).save(os.path.join(OUT, "ns_twinkle_4x4.png"))
sheet([bloom(Image.open(os.path.join(RAW, "dust", "c%d.png" % i)).convert("RGBA"), 5) for i in range(4)], 2, 128).save(os.path.join(OUT, "ns_dust_2x2.png"))
bloom(Image.open(os.path.join(RAW, "trail.png")).convert("RGBA"), 3, 0.7, (200, 230, 255)).save(os.path.join(OUT, "ns_trail.png"))
bloom(Image.open(os.path.join(RAW, "constellation.png")).convert("RGBA"), 5, 1.0, (190, 225, 255)).save(os.path.join(OUT, "ns_constellation.png"))

# a dark preview contact sheet (how they read on a dark gym / night sky)
prev = Image.new("RGBA", (1280, 640), (24, 22, 40, 255))
for i, (name, pos, size) in enumerate([("ns_burst_4x4.png", (0, 0), 512), ("ns_twinkle_4x4.png", (520, 0), 256),
                                       ("ns_dust_2x2.png", (520, 270), 256), ("ns_trail.png", (0, 530), None),
                                       ("ns_constellation.png", (780, 0), None)]):
    im = Image.open(os.path.join(OUT, name))
    if size: im = im.resize((size, size))
    prev.alpha_composite(im, pos)
os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
prev.save(os.path.join(HERE, "gate", "textures_preview.png"))
print("composed")
