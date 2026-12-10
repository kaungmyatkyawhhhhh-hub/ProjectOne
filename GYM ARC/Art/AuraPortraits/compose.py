# Aura portrait: difference matte (black/white captures + empty plates), tight crop,
# soft glow in the aura's own colour behind the body (Gym League "more light on dark").
import sys, numpy as np
from PIL import Image, ImageFilter
COL = {"FairyLightsAura":(255,176,60),"Ember":(255,138,43),"Frost":(143,216,255),"Storm":(156,200,255),"Golden":(255,201,60),
"Titan":(232,52,60),"AlterHuman":(255,179,107),"AlterStone":(150,140,128),"AlterMetal":(120,170,255),
"AlterGem":(150,80,255),"AlterElements":(255,100,30),"AlterLegend":(255,211,107),"StarSilver":(150,210,255),
"StarGold":(255,180,50),"StarDiamond":(170,120,255),"Inferno":(255,59,31),"BloodMoon":(220,20,40),
"Void":(150,60,255),"Neon":(255,63,210),"Galaxy":(120,80,255),"Royal":(170,70,255),"Toxic":(95,232,58),
"Shadow":(110,110,140),"BlizzardAura":(127,212,255),"NorthStar":(255,225,140),"CandyCaneAura":(232,52,60)}
ld = lambda p: np.asarray(Image.open(p).convert("RGB")).astype(np.float32)
import os  # (7 Dec: PLATE=candy picks raw/plate_candy_*.jpg, plates taken with that render)
_P = "raw/plate_" + (os.environ["PLATE"] + "_" if os.environ.get("PLATE") else "")
PB, PW = ld(_P + "b.jpg"), ld(_P + "w.jpg")
span = np.maximum((PW - PB).mean(axis=2), 30)
def portrait(name):
    B, W = ld(f"raw/{name}_b.jpg"), ld(f"raw/{name}_w.jpg")
    a = np.clip(1 - (W - B).mean(axis=2) / span, 0, 1)
    a = np.clip((a - 0.06) / 0.94, 0, 1)
    rgb = np.clip((B - (1 - a)[..., None] * PB) / np.maximum(a, 0.02)[..., None], 0, 255)
    im = Image.fromarray(np.dstack([rgb, a * 255]).astype(np.uint8), "RGBA")
    cx, top, size = 677, 130, 620
    return im.crop((cx - size//2, top, cx + size//2, top + size)).resize((512, 512), Image.LANCZOS)
def glow(c):
    y, x = np.mgrid[0:512, 0:512].astype(np.float32)
    d = np.sqrt(((x - 256) / 300) ** 2 + ((y - 230) / 300) ** 2)
    al = np.clip(1 - d, 0, 1) ** 0.9 * 1.0
    al = al * np.clip((250 - np.hypot(x - 256, y - 256)) / 90, 0, 1)  # round: never a square edge
    core = np.clip(1 - d / 0.55, 0, 1) ** 2
    rgb = np.array(c, np.float32)[None, None] * (1 - core[..., None] * 0.35) + 255 * core[..., None] * 0.35
    return Image.fromarray(np.dstack([rgb, al * 255]).astype(np.uint8), "RGBA")
if __name__ == "__main__":
    for name in (sys.argv[1:] or COL):
        g = glow(COL[name]); p = portrait(name)
        out = Image.alpha_composite(g, p)
        a = np.asarray(out).astype(np.float32)
        yy = np.arange(512, dtype=np.float32)[:, None]
        a[..., 3] *= np.clip((500 - yy) / 90, 0, 1)  # legs fade out (no hard bottom cut)
        xx = np.arange(512, dtype=np.float32)[None, :]
        a[..., 3] *= np.clip((262 - np.hypot(xx - 256, yy - 250)) / 70, 0, 1)  # round vignette: wide flames never end in a straight crop line
        out = Image.fromarray(a.astype(np.uint8), 'RGBA')
        out.save(f"out/{name}.png")
    print("ok")
