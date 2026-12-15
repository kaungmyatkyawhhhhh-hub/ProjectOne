# 15 Dec owner note (Silver's Gym plates): dark-dark grey satin rubber, ~RGB 42 base, grainy roughness, lighter worn rim/letters, deeper codes. Derived from free_tex.py.
# GYM ARC free plates, step 3: PBR maps (colour opaque, normal, roughness, metalness; 2048 -> 1024) painted by radius on
# free_mesh.py's planar UVs. Bumper: matte black rubber (moulded pebble), stainless insert (turning marks, 6 hex bolts),
# light-grey raised "GYM ARC", the weight label + a thin step ring in the muted ID colour. Steel 5: machined steel.
#   python free_tex.py
from PIL import Image, ImageFilter
import numpy as np, os, math, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from free_spec import KIND, CODE
OUT = os.path.join(HERE, "tex_satin"); os.makedirs(OUT, exist_ok=True)
S, FINAL = 1536, 1024
y, x = np.mgrid[0:S, 0:S].astype(np.float32)
u, v = (x + 0.5) / S - 0.5, 0.5 - (y + 0.5) / S
r = np.hypot(u, v); th = np.arctan2(v, u)
rng = np.random.default_rng(15)
def noise(n, blur): return np.asarray(Image.fromarray((rng.random((n, n)) * 255).astype(np.uint8)).resize((S, S), Image.BICUBIC).filter(ImageFilter.GaussianBlur(blur)), np.float32) / 255 - 0.5
grain, pebble, blot, crumb = noise(S, 1.0), noise(S // 2, 0.9), noise(48, 24), noise(S, 0.6)
def hexc(h): return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], np.float32) / 255
def band(a, b, soft=0.0015): return np.clip((r - a) / soft + 0.5, 0, 1) * np.clip((b - r) / soft + 0.5, 0, 1)
lathe = np.sin(r * 2 * math.pi * 300).astype(np.float32)
def bolts(rr, rad, n=6):   # hex bolt heads: mask + dome height
    m = np.zeros((S, S), np.float32); hgt = np.zeros((S, S), np.float32)
    for k in range(n):
        a = 2 * math.pi * k / n + math.pi / 6
        cu, cv = rr * math.cos(a), rr * math.sin(a)
        du, dv = u - cu, v - cv
        ang = np.arctan2(dv, du); d = np.hypot(du, dv); del du, dv
        hexr = rad * math.cos(math.pi / 6) / np.cos(((ang + math.pi / 6) % (math.pi / 3)) - math.pi / 6)
        inside = np.clip((hexr - d) / 0.0015 + 0.5, 0, 1)
        m = np.maximum(m, inside); hgt = np.maximum(hgt, inside * (1 - (d / rad) ** 2 * 0.5))
        ring = np.exp(-((d - rad * 1.08) / 0.002) ** 2); hgt -= 0.4 * ring
    return m, hgt
def save(a, name, mode=None):
    Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8), mode).resize((FINAL, FINAL), Image.LANCZOS).save(os.path.join(OUT, name))
def normal_from(h, k):
    h = np.asarray(Image.fromarray(((h - h.min()) / (np.ptp(h) + 1e-6) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.8)), np.float32) / 255
    gy, gx = np.gradient(h)
    n = np.dstack((-gx * k, gy * k, np.ones_like(h))); n /= np.linalg.norm(n, axis=2, keepdims=True)
    return n * 0.5 + 0.5

BM, BH = bolts(0.097, 0.0115)
for lb, kind in [(k, v) for k, v in KIND.items() if v == "bumper"]:
    ink = np.asarray(Image.open(os.path.join(HERE, "ink", f"free_{lb}_ink.png")).convert("L").resize((S, S), Image.LANCZOS).filter(ImageFilter.MaxFilter(5)), np.float32) / 255
    lab = np.asarray(Image.open(os.path.join(HERE, "ink", f"free_{lb}_label.png")).convert("L").resize((S, S), Image.LANCZOS).filter(ImageFilter.MaxFilter(5)), np.float32) / 255
    code = hexc(CODE[lb])
    if kind == "bumper":
        RUB, GREY, STEELC = hexc("#2A2B2F"), hexc("#BFC3C8"), hexc("#B8BDC3")
        insert = band(0.0, 0.135); bore = band(0.0, 0.064)
        face = band(0.200, 0.398); ring = band(0.400, 0.428)
        bm, bh = BM, BH
        rubber = 1 - insert
        col = RUB[None, None] * np.ones((S, S, 1), np.float32)
        col *= (1 + 0.10 * pebble + 0.05 * blot)[..., None]
        col *= (1 - 0.12 * face)[..., None]                                   # recessed face a touch darker
        col = col * (1 - ring[..., None]) + code[None, None] * ring[..., None] * 0.72
        letters_grey = ink * (1 - lab) * face; letters_code = lab * face
        col = col * (1 - letters_grey[..., None]) + GREY[None, None] * (0.86 + 0.5 * crumb)[..., None] * letters_grey[..., None]
        col = col * (1 - letters_code[..., None]) + code[None, None] * 0.8 * letters_code[..., None]
        steel = STEELC[None, None] * (1 + 0.04 * lathe + 0.03 * grain)[..., None]
        steel *= (1 - 0.25 * bm * 0)[..., None]
        col = col * (1 - insert[..., None]) + steel * insert[..., None]
        col *= (1 - 0.65 * bore)[..., None]
        col *= (1 - 0.30 * np.exp(-((r - 0.204) / 0.006) ** 2) - 0.25 * np.exp(-((r - 0.398) / 0.005) ** 2) - 0.35 * np.exp(-((r - 0.136) / 0.004) ** 2))[..., None]   # AO in the steps
        rough = 0.74 * rubber + 0.34 * insert
        rough = rough * (1 - letters_grey - letters_code) + 0.55 * (letters_grey + letters_code)
        rough = rough * (1 - ring) + 0.7 * ring
        rough = np.clip(rough + 0.12 * blot * rubber + 0.30 * crumb * rubber + 0.16 * grain * rubber + 0.03 * lathe * insert - 0.08 * bm * insert, 0, 1)
        edge = band(0.486, 0.6) + band(0.450, 0.468)
        rough = np.clip(rough - 0.22 * edge, 0, 1)
        wear = np.clip(0.5 + 2.5 * blot + 1.2 * crumb, 0, 1) * edge
        col *= (1 + 0.10 * edge + 0.18 * wear)[..., None]
        col *= (1 + 0.06 * crumb * rubber)[..., None]
        col *= (1 - 0.35 * np.exp(-((np.hypot(u, v) * 0) + 0)) * 0)[..., None]
        col = col * (1 - 0.45 * np.clip(-BH, 0, 1)[..., None] * insert[..., None])
        metal = insert
        h = (0.35 * pebble + 0.35 * crumb) * rubber * (1 - ink * face) + 0.10 * lathe * insert + 1.6 * bh * insert
    else:
        STEELC, POL = hexc("#757B82"), hexc("#B9BEC5")
        hub = band(0.0, 0.285); bore = band(0.0, 0.17); field = band(0.285, 0.41); rim = band(0.41, 0.6)
        letters = ink * field
        col = STEELC[None, None] * (1 + 0.05 * lathe + 0.05 * grain)[..., None]
        col = col * (1 - (hub + rim)[..., None]) + (POL[None, None] * (1 + 0.03 * lathe)[..., None]) * (hub + rim)[..., None]
        col = col * (1 - letters[..., None]) + POL[None, None] * letters[..., None]
        col *= (1 - 0.6 * bore)[..., None]
        col *= (1 - 0.3 * np.exp(-((r - 0.283) / 0.006) ** 2) - 0.25 * np.exp(-((r - 0.41) / 0.005) ** 2))[..., None]
        rough = np.clip(0.42 * field * (1 - letters) + 0.20 * (hub + rim) + 0.18 * letters + 0.04 * lathe + 0.05 * blot, 0, 1)
        metal = np.ones((S, S), np.float32)
        h = 0.06 * lathe + 0.1 * grain * field
    save(col, f"free_{lb}_color.png"); save(rough, f"free_{lb}_rough.png"); save(metal, f"free_{lb}_metal.png")
    save(normal_from(h, 3.0), f"free_{lb}_normal.png")
    print("TEX", lb)
