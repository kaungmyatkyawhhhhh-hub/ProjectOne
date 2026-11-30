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
out = os.path.join(here, "drawn_lit")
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
    # (30 Nov, owner: "those icons like benny dont have good lighting thats why it look placeholder"; ChatGPT's lighting
    # recipe) a warm key from the upper left, a cool rim on the right, a lit teal backdrop with a vignette
    yy, xx = np.mgrid[0:big, 0:big].astype(np.float32) / (big - 1)
    r = np.clip(np.hypot(xx - 0.5, yy - 0.40) / 0.72, 0, 1)[..., None]
    back = np.array([55, 88, 108], np.float32) * (1 - r) + np.array([16, 28, 41], np.float32) * r
    back *= (1 - 0.22 * np.clip((np.hypot(xx - 0.5, yy - 0.5) - 0.35) / 0.36, 0, 1))[..., None]
    grad = Image.fromarray(np.dstack([back, np.full((big, big), 255)]).astype(np.uint8), "RGBA")
    arr = np.asarray(bust).astype(np.float32)
    rgbf, al = arr[..., :3], arr[..., 3] / 255
    key = np.clip(1.36 - 0.85 * (0.6 * xx + 0.4 * yy), 0.58, 1.3)[..., None]  # bright upper left, falling off down-right
    warm = np.array([1.0, 0.93, 0.80], np.float32)
    lit = rgbf * key * (warm * np.clip(key - 0.9, 0, 1) * 1.6 + (1 - np.clip(key - 0.9, 0, 1) * 1.6))
    lit *= (1 - 0.30 * np.clip((yy - 0.72) / 0.28, 0, 1))[..., None]  # the body sinks into shadow at the bottom
    solid = al > 0.5
    rim = solid & ~np.roll(np.roll(solid, -14, axis=1), 3, axis=0)  # the 14 px next to the right-hand silhouette edge
    rim[:, -16:] = False
    rimf = ndimage.gaussian_filter(rim.astype(np.float32), 3.0)[..., None] * 1.0
    lit = lit + (np.array([184, 232, 255], np.float32) - lit) * np.clip(rimf, 0, 1)
    hot = solid & ~np.roll(np.roll(solid, 5, axis=1), 5, axis=0)  # a thin warm edge where the key hits, upper left
    hotf = ndimage.gaussian_filter(hot.astype(np.float32), 1.6)[..., None] * 0.45
    lit = lit + (np.array([255, 236, 196], np.float32) - lit) * np.clip(hotf, 0, 1)
    bust = Image.fromarray(np.dstack([np.clip(lit, 0, 255), arr[..., 3]]).astype(np.uint8), "RGBA")
    # a soft cool glow behind the head, so the bust lifts off the backdrop
    halo = bust.getchannel("A").filter(ImageFilter.MaxFilter(21)).filter(ImageFilter.GaussianBlur(14))
    glow = Image.new("RGBA", (big, big), (120, 200, 255, 0))
    glow.putalpha(halo.point(lambda v: int(v * 0.30)))
    grown = bust.getchannel("A").filter(ImageFilter.MaxFilter(11)).filter(ImageFilter.GaussianBlur(1.2)).point(lambda v: 255 if v > 110 else 0)
    line = Image.new("RGBA", (big, big), (6, 12, 20, 0))
    line.putalpha(grown)
    body = Image.alpha_composite(Image.alpha_composite(Image.alpha_composite(grad, glow), line), bust)
    mask = Image.new("L", (big, big), 0)
    ImageDraw.Draw(mask).rounded_rectangle([6, 6, big - 7, big - 7], 88, fill=255)
    tile = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    tile.paste(body, (0, 0), mask)
    ImageDraw.Draw(tile).rounded_rectangle([6, 6, big - 7, big - 7], 88, outline=(150, 222, 255, 255), width=6)
    final = tile.resize((SIZE, SIZE), Image.LANCZOS)
    final.save(os.path.join(out, name + ".png"))
    done.append(final)

check = Image.new("RGB", (9 * 180, 190), (24, 26, 32))
for i, im in enumerate(done):
    s = im.resize((170, 170), Image.LANCZOS)
    check.paste(s, (i * 180 + 5, 10), s)
check.save(os.path.join(out, "check_sheet.jpg"), quality=92)
print("ok", len(done))
