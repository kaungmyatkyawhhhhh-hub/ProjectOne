"""Cut the ChatGPT rank emblem sheets into square transparent PNGs (roblox-chatgpt-art-pipeline, section 4).
raw/sheet1_magenta.png = ranks 1-5 on #FF00FF, raw/sheet2_green.png = ranks 6-10 on #00FF00 (3 on the top row, 2 below),
raw/sheet3_gymgod_green.png = GYM GOD redrawn alone.
Key = the colour-distance region that touches the image border (flood fill), a soft 3 px edge with the key colour un-mixed.
Out: out/<n>_<id>.png (512 x 512, the emblem centred with 6% air) and out/preview_dark.png / preview_light.png.
Run: python cut_emblems.py
"""
import os, sys
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

HERE = os.path.dirname(os.path.abspath(__file__))
SHEETS = [("raw/sheet1_magenta.png", (255, 0, 255), ["Tiny", "Rookie", "GymRat", "HeavyHitter", "Powerhouse"]),
          ("raw/sheet2_green.png", (0, 255, 0), ["Juggernaut", "MassMonster", "Goliath", "WorldBreaker", "GymGodFirstTry"]),
          # (the first GYM GOD was wide and read smaller than GOLIATH: redrawn alone, tall, with horns)
          ("raw/sheet3_gymgod_green.png", (0, 255, 0), ["GymGod"])]
ORDER = ["Tiny", "Rookie", "GymRat", "HeavyHitter", "Powerhouse", "Juggernaut", "MassMonster", "Goliath", "WorldBreaker", "GymGod"]
SIZE, AIR = 512, 0.06

def key(img, colour):
    rgb = np.asarray(img.convert("RGB")).astype(np.float32)
    k = np.array(colour, np.float32)
    d = np.sqrt(((rgb - k) ** 2).sum(-1))
    near = d < 110
    lab, _ = ndi.label(near)
    border = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    bg = np.isin(lab, border[border > 0])
    # pockets of key colour enclosed by the art (between a wing and a shield): strong key colour only
    bg |= ndi.binary_opening(d < 60, iterations=2)
    alpha = np.where(bg, 0.0, 1.0)
    band = ndi.binary_dilation(bg, iterations=3) & ~bg
    soft = np.clip((d - 45) / 110, 0, 1)
    alpha[band] = np.minimum(alpha[band], soft[band])
    a = alpha[..., None]
    un = np.where((a > 0.02) & (a < 1), (rgb - (1 - a) * k) / np.maximum(a, 0.02), rgb)
    if colour == (0, 255, 0):  # green spill in glows and halos: green never above the brighter of red and blue
        un = un.copy(); un[..., 1] = np.minimum(un[..., 1], np.maximum(un[..., 0], un[..., 2]))
    out = np.dstack([np.clip(un, 0, 255), alpha * 255]).astype(np.uint8)
    return Image.fromarray(out, "RGBA")

def pieces(img):
    a = np.asarray(img)[..., 3] > 40
    lab, n = ndi.label(ndi.binary_dilation(a, iterations=6))  # (sparks and chains stay with their emblem)
    boxes = []
    for i, sl in enumerate(ndi.find_objects(lab), 1):
        area = (lab[sl] == i).sum()
        if area > 20000: boxes.append((sl, i))
    # reading order: top row (centre y in the upper half) left to right, then the bottom row
    h = a.shape[0]
    boxes.sort(key=lambda b: ((b[0][0].start + b[0][0].stop) / 2 > h / 2, b[0][1].start))
    out = []
    for sl, i in boxes:
        crop = np.asarray(img)[sl].copy()
        crop[..., 3] = np.where(lab[sl] == i, crop[..., 3], 0)
        out.append(Image.fromarray(crop, "RGBA"))
    return out

def square(piece):
    box = piece.getbbox(); piece = piece.crop(box)
    side = int(max(piece.size) * (1 + 2 * AIR))
    canvas = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    canvas.alpha_composite(piece, ((side - piece.width) // 2, (side - piece.height) // 2))
    return canvas.resize((SIZE, SIZE), Image.LANCZOS)

if __name__ == "__main__":
    os.makedirs(os.path.join(HERE, "out"), exist_ok=True)
    done = {}
    for path, colour, ids in SHEETS:
        full = os.path.join(HERE, path)
        if not os.path.exists(full): print("missing", path); continue
        cut = pieces(key(Image.open(full), colour))
        assert len(cut) == len(ids), f"{path}: found {len(cut)} pieces, wanted {len(ids)}"
        for piece, rid in zip(cut, ids):
            if rid not in ORDER: continue
            im = square(piece); name = f"{ORDER.index(rid) + 1:02d}_{rid}.png"
            im.save(os.path.join(HERE, "out", name)); done[rid] = im; print("saved", name)
    done = [done[r] for r in ORDER if r in done]
    for bg, name in (((14, 15, 19), "preview_dark.png"), ((235, 238, 244), "preview_light.png")):
        sheet = Image.new("RGB", (len(done) * 220 + 20, 330), bg)
        for i, im in enumerate(done):
            sheet.paste(im.resize((200, 200), Image.LANCZOS), (20 + i * 220, 16), im.resize((200, 200), Image.LANCZOS))
            sheet.paste(im.resize((64, 64), Image.LANCZOS), (88 + i * 220, 226), im.resize((64, 64), Image.LANCZOS))
            sheet.paste(im.resize((28, 28), Image.LANCZOS), (106 + i * 220, 296), im.resize((28, 28), Image.LANCZOS))
        sheet.save(os.path.join(HERE, "out", name))
