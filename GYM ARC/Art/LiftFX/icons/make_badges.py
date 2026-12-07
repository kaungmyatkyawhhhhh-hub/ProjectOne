"""LIFT FX store icons: ChatGPT raw (own frame + wordmark baked in) -> v2 pass badge (StorePasses/v2/badge.py).
Crop drops the ChatGPT frame, zoom fits the rest into our field so only one frame shows; wordmark stays the baked chrome one."""
import os, sys
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "StorePasses", "v2"))
from badge import badge
TIER = {"frost": "ice", "inferno": "orange", "thunder": "cyan", "galaxy": "purple", "gold": "gold"}
ZOOM = float(sys.argv[1]) if len(sys.argv) > 1 else 0.89
CROP = float(sys.argv[2]) if len(sys.argv) > 2 else 0.055
os.makedirs(os.path.join(HERE, "out"), exist_ok=True)
sheet = Image.new("RGBA", (5 * 520 + 10, 530), (30, 32, 40, 255))
for i, k in enumerate(TIER):
    r = Image.open(os.path.join(HERE, "raw", f"{k}.png")); c = int(r.width * CROP)
    r = r.crop((c, c, r.width - c, r.height - c))  # drop the ChatGPT frame
    b = badge(r, TIER[k], None, art_zoom=ZOOM)
    b.save(os.path.join(HERE, "out", f"liftfx_{k}.png"))
    sheet.alpha_composite(b, (10 + i * 520, 9))
sheet.save(os.path.join(HERE, "out", "_sheet.png")); print("ok", ZOOM)
