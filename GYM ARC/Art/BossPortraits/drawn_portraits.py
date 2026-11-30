# drawn_portraits.py: the nine boss portrait tiles from one drawn sheet (Gemini, 3 x 3 grid on flat green, 30 Nov 2026).
#   python drawn_portraits.py <sheet.jpg>
# The busts fill their cells, so the sheet is cut on the grid, not by pieces. Each cell: key the green that touches the
# cell's top and sides, then set the bust on a black glass tile with a light edge. Out: drawn/<Name>.png, 256 px.
import os
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

here = os.path.dirname(os.path.abspath(__file__))
out = os.path.join(here, "drawn")
os.makedirs(out, exist_ok=True)
NAMES = ["Benny", "Coral", "Dante", "Hank", "Magnus", "Vince", "Flint", "Ruby", "Onyx"]
KEY = np.array([0, 255, 0], dtype=np.float32)
SIZE = 256

sheet = Image.open(sys.argv[1]).convert("RGB")
W, H = sheet.size
done = []
for i, name in enumerate(NAMES):
    cx, cy = i % 3, i // 3
    cell = sheet.crop((cx * W // 3, cy * H // 3, (cx + 1) * W // 3, (cy + 1) * H // 3)).resize((512, 512), Image.LANCZOS)
    rgb = np.asarray(cell, dtype=np.float32)
    d = np.sqrt(((rgb - KEY) ** 2).sum(axis=2))
    near = d < 120
    lab, n = ndimage.label(near)
    edge = set(np.unique(np.concatenate([lab[0], lab[:, 0], lab[:, -1]])))  # top and sides; the bust runs off the bottom
    edge.discard(0)
    bg = np.isin(lab, list(edge))
    alpha = np.where(bg, 0.0, 1.0).astype(np.float32)
    band = ndimage.binary_dilation(bg, iterations=3) & ~bg
    alpha[band] = np.clip((d[band] - 60) / 110, 0, 1)
    a = np.clip(alpha, 0.02, 1)[..., None]
    un = np.clip((rgb - (1 - a) * KEY) / a, 0, 255)
    rgb = np.where(band[..., None], un, rgb)
    bust = Image.fromarray(np.dstack([rgb, alpha * 255]).astype(np.uint8), "RGBA")
    bust.putalpha(bust.getchannel("A").filter(ImageFilter.MinFilter(3)))  # defringe
    big = 512
    grad = Image.new("RGBA", (big, big))
    gd = ImageDraw.Draw(grad)
    top, bot = (60, 63, 72), (14, 15, 19)
    for y in range(big):
        k = y / (big - 1)
        gd.line([(0, y), (big, y)], fill=tuple(int(top[c] + (bot[c] - top[c]) * k) for c in range(3)) + (255,))
    grown = bust.getchannel("A").filter(ImageFilter.MaxFilter(13)).filter(ImageFilter.GaussianBlur(1.2)).point(lambda v: 255 if v > 110 else 0)
    line = Image.new("RGBA", (big, big), (2, 3, 4, 0))
    line.putalpha(grown)
    body = Image.alpha_composite(Image.alpha_composite(grad, line), bust)
    mask = Image.new("L", (big, big), 0)
    ImageDraw.Draw(mask).rounded_rectangle([6, 6, big - 7, big - 7], 92, fill=255)
    tile = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    tile.paste(body, (0, 0), mask)
    ImageDraw.Draw(tile).rounded_rectangle([6, 6, big - 7, big - 7], 92, outline=(190, 196, 208, 255), width=5)
    final = tile.resize((SIZE, SIZE), Image.LANCZOS)
    final.save(os.path.join(out, name + ".png"))
    done.append(final)

check = Image.new("RGB", (9 * 180, 190), (24, 26, 32))
for i, im in enumerate(done):
    s = im.resize((170, 170), Image.LANCZOS)
    check.paste(s, (i * 180 + 5, 10), s)
check.save(os.path.join(out, "check_sheet.jpg"), quality=92)
print("ok", len(done))
