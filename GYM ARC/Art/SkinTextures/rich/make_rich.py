"""Rich skin maps v2 (7 Dec 2026, owner correction: "smooth blue look even worse, no vascularity or anything or
gradients or texture-materials"). Tileable 1024 maps for the MuscleRig body (UV: image Y runs ALONG the limb,
~10 studs a tile; X wraps AROUND the limb), so veins are drawn mostly vertical and follow arms and legs.
Layers: (1) vein network = smooth raised tubes (height field -> normal map), branching and tapering, NOT colour
lines; (2) broad soft forms (muscle-scale undulation) in the normal map; (3) colour depth gradient: dark deep
tone in hollows, light on the highs, a faint subsurface tint along the veins; (4) material roughness (wet gloss
on the highs and veins, frost / matte in the hollows). Usage: python make_rich.py frosttitan
"""
import sys, os, json, math
import numpy as np
from PIL import Image
N = 1024
HERE = os.path.dirname(os.path.abspath(__file__))

# v3 (7 Dec, Play check): limb UVs stretch the tile ~3.7x ALONG the limb (forearm ~90 px long, ~450 px around), so
# anything drawn square in the tile shows as long straight stripes. Forms + veins are now made in STUD SPACE
# (SW x SH canvas, 1 px = 1/60 stud, square on the body) and squashed into the 1024 tile with a wrapping zoom.
# v4 (7 Dec, MEASURED from the mesh UVs in Studio with EditableMesh): a forearm/calf segment uses U 0.04-0.48 (around)
# and V ~0.09 (along), i.e. ~450 tile px around and ~92 px along a ~1-unit-long, ~3.3-around segment. So the tile is
# stretched only ~1.5x along the limb (not 3.7x). Canvas = 136 px per limb unit in both directions.
SW, SH = 1024, 1514
def to_tile(a):
    from scipy.ndimage import zoom
    return zoom(a, (N / a.shape[0], N / a.shape[1]), order=3, mode="grid-wrap", grid_mode=True)

def soft_noise(seed, size_px, n=N, shape=None):
    rng = np.random.default_rng(seed)
    hh, ww = shape if shape else (n, n)
    w = rng.standard_normal((hh, ww))
    fy = np.fft.fftfreq(hh)[:, None]; fx = np.fft.fftfreq(ww)[None, :]
    s = size_px / 2.5
    g = np.exp(-2 * np.pi ** 2 * s ** 2 * (fx ** 2 + fy ** 2))
    r = np.real(np.fft.ifft2(np.fft.fft2(w) * g)); r -= r.mean(); r /= np.abs(r).max() + 1e-9
    return r

def veins(seed, trunks=34, width=6.5):
    """height field of raised veins (0..1) in stud space (SH x SW), wraps. Trunks run along Y (the limb), meander
    side to side like real forearm veins, branch off at 25-45 deg."""
    rng = np.random.default_rng(seed)
    H = np.zeros((SH, SW))
    yy, xx = np.mgrid[0:N, 0:N]
    def stamp(x, y, r, h):
        # draw a soft round dab (tube cross-section) with wrap
        R = int(r * 1.6) + 2
        xs = np.arange(int(x) - R, int(x) + R + 1); ys = np.arange(int(y) - R, int(y) + R + 1)
        dx = xs[None, :] - x; dy = ys[:, None] - y
        d2 = (dx ** 2 + dy ** 2) / (r * r)
        prof = np.clip(1 - d2, 0, 1) ** 0.5 * h
        sub = H[np.ix_(ys % SH, xs % SW)]
        H[np.ix_(ys % SH, xs % SW)] = np.maximum(sub, prof)
    def walk(x, y, ang, length, r, depth):
        steps = int(length); stop_at = None
        for i in range(steps):
            t = i / steps
            env = math.sin(math.pi * min(max(t, 0.0), 1.0)) ** 0.7  # fades in and out: no blunt ends
            rr = max(r * (0.45 + 0.55 * env), 3.0)
            if i > rr * 4:  # a vein that runs into another one joins it and stops (no parallel ropes)
                ax = x + math.cos(ang) * rr * 2.4; ay = y + math.sin(ang) * rr * 2.4
                if stop_at is None and H[int(ay) % SH, int(ax) % SW] > 0.3: stop_at = i + int(rr * 2.6)  # end inside it
            if stop_at is not None and i >= stop_at: break
            stamp(x, y, rr, env)
            ang += rng.normal(0, 0.06)
            pull = 0.04 if depth <= 1 else 0.012
            ang = ang * (1 - pull) + (math.pi / 2 if math.sin(ang) >= 0 else -math.pi / 2) * pull  # keep along the limb
            x += math.cos(ang); y += math.sin(ang)
            if depth < 2 and i > steps * 0.25 and i < steps * 0.75 and rng.random() < 0.010:
                side = rng.choice([-1, 1])
                walk(x, y, ang + side * rng.uniform(0.45, 0.8), length * rng.uniform(0.35, 0.6), max(rr * 0.7, 4.0), depth + 1)
    # body scale: a forearm shows ~90 px of the tile along its length and ~450 px around it, so a vein that runs
    # the length of a forearm is ~100-250 px long here. Scatter short smooth segments, mostly along Y, 1 branch max.
    for k in range(trunks):
        walk((k + rng.uniform(0.25, 0.75)) * SW / trunks, rng.uniform(0, SH),  # spread evenly around the limb: no rope bundles
             math.pi / 2 * rng.choice([-1, 1]) + rng.normal(0, 0.3),
             rng.uniform(140, 320), width * rng.uniform(0.75, 1.2), 1)
    # soften the tube edges
    from scipy.ndimage import gaussian_filter
    return gaussian_filter(H, 2.2, mode="wrap")

def normal_from_height(h, strength):
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 0.5 * strength
    gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 0.5 * strength
    n = np.stack([-gx, gy, np.ones_like(h)], -1)  # OpenGL (Y+ up in the image = green up)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    return (n * 0.5 + 0.5) * 255

def hexrgb(h): return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)

SPECS = {
 # Frost Titan: glacier ice body. Deep blue in the hollows, pale frosted highs, cyan subsurface along the veins.
 # SA tint #B8D8FF stays (Config.Alters tint), so colours are divided by it.
 "frosttitan": dict(deep="1A58A8", high="D8F2FF", vein="0E3280", vein_col=0.85, tint="B8D8FF",
                    rough_high=0.08, rough_low=0.45, rough_vein=0.05, vein_strength=80, form_strength=60,
                    trunks=95, vwidth=6.5, form_size=70, grad=0.55, vein_shadow=0.35, frost=True, seed=71),
}
def _skin(deep, high, vein, trunks, vs, rh, rl, grain=1.2, seed=0, vc=0.18, **k):
    # v3 stud-space units (7 Dec): vein width in 1/60-stud px, stronger relief (v2 Play check: too subtle), forms ~2 studs
    d = dict(deep=deep, high=high, vein=vein, vein_col=vc, rough_high=rh, rough_low=rl, rough_vein=max(rh - 0.08, 0.05),
             vein_strength=vs * 2.4, form_strength=70, trunks=max(int(trunks * 2.8), 8), grain=grain, seed=seed,
             vwidth=4.5, form_size=70, grad=0.6, vein_shadow=0.3); d.update(k); return d
# tinted skins (natural stages + Human tier): near-white maps, the player's skin colour tints them. Hollows a little
# warmer and deeper (subsurface), highs light; veins a touch cooler. More veins as the body grows.
for i, (tr, vs, rh) in enumerate([(6, 10, 0.62), (12, 14, 0.55), (22, 18, 0.46), (28, 20, 0.48), (34, 22, 0.5)]):
    SPECS["stage%d" % (i + 1)] = _skin("D8BFB0", "FFF8F0", "C8C4D8", tr, vs, rh, rh + 0.12, seed=200 + i)
SPECS.update({
 "pumped": _skin("E0B0A0", "FFEEE6", "D0B8C8", 26, 20, 0.44, 0.56, seed=301),
 "shredded": _skin("D2BCA8", "FFF8EE", "C4C0D4", 34, 24, 0.3, 0.44, seed=302),
 "tanned": _skin("A86A40", "E0A878", "9A7068", 24, 18, 0.4, 0.52, seed=303),
 "vascular": _skin("D8B4A6", "FFF2EA", "B8A8CC", 52, 30, 0.38, 0.5, vc=0.28, vwidth=7.5, seed=304),
 "peak": _skin("A86A30", "F0B470", "946A58", 34, 24, 0.24, 0.4, seed=305),
 # Stone: carved-statue veins, stone tooth grain, matte or polished
 "clay": _skin("8A4428", "CC7650", "7A3C24", 22, 16, 0.78, 0.92, grain=2.2, seed=401),
 "sandstone": _skin("C47838", "FFC080", "B06A34", 18, 14, 0.75, 0.9, grain=2.6, seed=402),
 "granite": _skin("8E7476", "E2C6C6", "7E6668", 20, 14, 0.32, 0.5, grain=1.6, seed=403),
 "marble": _skin("C8C6C8", "FFFFFF", "B8BCC8", 20, 12, 0.16, 0.3, grain=0.6, seed=404),
 "obsidian": _skin("140608", "4A1C2A", "3A1A48", 26, 20, 0.05, 0.18, grain=0.4, vc=0.3, seed=405),
 # Metal: forged-muscle veins, metal 1
 "bronze": _skin("7A4A1C", "E0A050", "6A4018", 22, 18, 0.26, 0.42, grain=0.8, metal=1, seed=501),
 "iron": _skin("262426", "6A666A", "1E1C1E", 22, 18, 0.48, 0.66, grain=1.4, metal=1, seed=502),
 "steel": _skin("7E8086", "D8DADE", "6E7076", 22, 16, 0.2, 0.34, grain=0.6, metal=1, seed=503),
 "chrome": _skin("707C92", "D4DEEE", "606C80", 22, 16, 0.04, 0.12, grain=0.2, metal=1, seed=504),
 "gold": _skin("B07A04", "FFD24A", "9A6A04", 22, 16, 0.12, 0.26, grain=0.3, metal=1, seed=505),
 # Gem: deep colour in the hollows, bright facets on the highs, glowing veins, glossy
 "jade": _skin("1E6A42", "8EDCB0", "B4F0D0", 26, 18, 0.1, 0.22, grain=0.4, vc=0.3, seed=601),
 "ruby": _skin("5A0008", "F0304A", "FF8090", 26, 18, 0.05, 0.14, grain=0.2, vc=0.3, seed=602),
 "sapphire": _skin("021C70", "3A7CFF", "8CC0FF", 26, 18, 0.05, 0.14, grain=0.2, vc=0.3, seed=603),
 "amethyst": _skin("4A107A", "C880FF", "E8C0FF", 26, 18, 0.06, 0.16, grain=0.2, vc=0.3, seed=604),
 "diamond": _skin("8EA2CC", "F4FAFF", "FFFFFF", 26, 18, 0.03, 0.1, grain=0.2, vc=0.3, seed=605),
 # Elements
 "frostskin": _skin("5A9CD0", "E4F6FF", "B8F0FF", 28, 20, 0.08, 0.3, frost=True, vc=0.3, seed=701),
 "stormskin": _skin("1C2C50", "6E8CC8", "A8C8FF", 30, 20, 0.28, 0.44, vc=0.4, seed=702),
 "lava": _skin("1E0C08", "5A2A1C", "FF6A1A", 34, 22, 0.5, 0.75, grain=1.6, vc=0.75, vwidth=7.5, seed=703),
 "toxicskin": _skin("1E3E06", "78C030", "C8FF50", 30, 20, 0.14, 0.3, vc=0.5, seed=704),
 "plasma": _skin("38066A", "B030E8", "FF80FF", 30, 20, 0.1, 0.24, vc=0.55, seed=705),
 # Robux variants + earned
 "inferno": _skin("4A0402", "D02A0A", "FF9A30", 32, 22, 0.26, 0.42, vc=0.55, seed=801),
 "frostbite": _skin("6AA8DA", "EAF6FF", "C8F2FF", 26, 18, 0.08, 0.28, frost=True, vc=0.3, seed=802),
 "zombie": _skin("4A6040", "A0BC8E", "5A4A6A", 30, 22, 0.66, 0.82, grain=1.6, vc=0.35, seed=803),
 "blackmarble": _skin("060606", "2C2A28", "D4A030", 22, 16, 0.05, 0.16, grain=0.3, vc=0.45, vwidth=5.0, seed=804),
 "patina": _skin("2E7A62", "8C9A50", "5AC8A0", 22, 16, 0.4, 0.62, grain=1.4, metal=0.6, seed=805),
 "rosegold": _skin("A86A6A", "FFCCC8", "C88A88", 22, 16, 0.14, 0.28, grain=0.3, metal=1, seed=806),
 "olympian": _skin("A8B8CC", "FFFFFF", "E0B040", 20, 14, 0.18, 0.3, grain=0.5, vc=0.35, vwidth=5.0, seed=807),
 "gingerbread": _skin("7A3A12", "D08848", "F4ECE0", 18, 14, 0.62, 0.78, grain=2.2, vc=0.5, seed=808),
})

def build(name):
    s = SPECS[name]
    V = to_tile(veins(s["seed"], trunks=s.get("trunks", 34), width=s.get("vwidth", 6.5))) if s.get("trunks", 34) > 0 else np.zeros((N, N))
    from scipy.ndimage import gaussian_filter as _gf
    V = np.clip(_gf(V, 0.9, mode="wrap"), 0, 1)   # soften the ridge after the squash (no sparkly dotted highlight)
    fs = s.get("form_size", 220)
    form = to_tile(soft_noise(s["seed"] + 1, fs, shape=(SH, SW)) * 0.65 + soft_noise(s["seed"] + 2, fs * 0.4, shape=(SH, SW)) * 0.35)   # broad soft forms (-1..1)
    form /= np.abs(form).max()
    # height for the normal map: forms + veins
    hgt = form * 0.5 * s["form_strength"] / 40 + V * 1.0
    nrm = normal_from_height(hgt, 1.0) if False else None
    nf = normal_from_height(form * 0.5, s["form_strength"] / 40 * 0.5)
    nv = normal_from_height(V, s["vein_strength"] / 10)
    # combine (whiteout-style blend of two normal maps)
    if s.get("grain", 0) > 0:  # material micro-surface (pores / stone tooth / frost), faint
        g = soft_noise(s["seed"] + 9, 6) * 0.5 + soft_noise(s["seed"] + 10, 14) * 0.5
        ng = normal_from_height(g, s["grain"] * 0.3)
        a0 = nf / 127.5 - 1; b0 = ng / 127.5 - 1
        c0 = np.stack([a0[..., 0] + b0[..., 0], a0[..., 1] + b0[..., 1], a0[..., 2] * b0[..., 2]], -1)
        c0 /= np.linalg.norm(c0, axis=-1, keepdims=True); nf = (c0 * 0.5 + 0.5) * 255
    a = nf / 127.5 - 1; b = nv / 127.5 - 1
    c = np.stack([a[..., 0] + b[..., 0], a[..., 1] + b[..., 1], a[..., 2] * b[..., 2]], -1)
    c /= np.linalg.norm(c, axis=-1, keepdims=True)
    normal = (c * 0.5 + 0.5) * 255
    # colour: gradient by the form (hollow = deep, high = light), slight extra depth noise, veins subsurface tint
    t = np.clip(form * 0.5 * s.get("grad", 1.0) + 0.5, 0, 1)
    t = t * t * (3 - 2 * t)
    tint = hexrgb(s["tint"]) / 255 if s.get("tint") else np.ones(3)
    deep, high, vcol = hexrgb(s["deep"]) / tint, hexrgb(s["high"]) / tint, hexrgb(s["vein"]) / tint
    col = deep[None, None] * (1 - t[..., None]) + high[None, None] * t[..., None]
    if s.get("frost"):
        # frost bloom: soft milky patches in the hollows' edges (not lines)
        fr = np.clip((to_tile(soft_noise(s["seed"] + 5, 90, shape=(SH, SW))) - 0.2) * 1.6, 0, 1) * (1 - t) * 0.35
        col = col * (1 - fr[..., None]) + np.array([235, 246, 255])[None, None] / tint * fr[..., None]
    else:
        fr = np.zeros_like(t)
    from scipy.ndimage import gaussian_filter
    halo = np.clip(gaussian_filter(V, (2.0, 7.0), mode="wrap") * 1.6 - V, 0, 1)   # tile px: wide around, short along
    col = col * (1 - halo[..., None] * s.get("vein_shadow", 0.35))
    vm = np.clip(V, 0, 1) * s["vein_col"]
    col = col * (1 - vm[..., None]) + vcol[None, None] * vm[..., None]
    col = np.clip(col, 0, 255)
    rough = s["rough_low"] * (1 - t) + s["rough_high"] * t
    rough = rough * (1 - np.clip(V, 0, 1)) + s["rough_vein"] * np.clip(V, 0, 1)
    rough = np.clip(rough + fr * 0.4, 0.02, 1)
    if s.get("metal") is not None:
        metal = np.full((N, N), float(s["metal"]))
    else:
        metal = None
    out = os.path.join(HERE, name)
    os.makedirs(out, exist_ok=True)
    Image.fromarray(col.round().astype(np.uint8)).save(os.path.join(out, f"{name}_color.png"))
    Image.fromarray(normal.round().astype(np.uint8)).save(os.path.join(out, f"{name}_normal.png"))
    Image.fromarray((rough * 255).round().astype(np.uint8), "L").save(os.path.join(out, f"{name}_rough.png"))
    if metal is not None:
        Image.fromarray((metal * 255).round().astype(np.uint8), "L").save(os.path.join(out, f"{name}_metal.png"))
    # torso copy: the torso's UVs spread one tile over ~2x the studs, so it gets the maps repeated 2x2 (same sizes)
    for kind in ["color", "normal", "rough"] + (["metal"] if metal is not None else []):
        im = Image.open(os.path.join(out, f"{name}_{kind}.png"))
        half = im.resize((N // 2, N // 2), Image.LANCZOS)
        t2 = Image.new(im.mode, (N, N))
        for ox in (0, N // 2):
            for oy in (0, N // 2): t2.paste(half, (ox, oy))
        t2.save(os.path.join(out, f"{name}_T_{kind}.png"))
    # preview: colour lit by the normal (fake light from top-left) for a quick look
    L = np.array([-0.4, 0.5, 0.77]); L /= np.linalg.norm(L)
    nn = normal / 127.5 - 1
    lam = np.clip((nn * L).sum(-1), 0, 1)
    spec = np.clip((nn * np.array([0, 0, 1])).sum(-1), 0, 1) ** 40 * (1 - rough) * 255
    lit = np.clip(col * tint * (0.25 + 0.6 * lam[..., None]) + 0.5 * spec[..., None], 0, 255)
    Image.fromarray(lit.round().astype(np.uint8)).save(os.path.join(out, f"{name}_preview_lit.png"))
    print("mean colour (on screen, x tint):", (col * tint).reshape(-1, 3).mean(0).round())

if __name__ == "__main__":
    for n in (sys.argv[1:] if sys.argv[1:] != ["all"] else list(SPECS)): build(n)
