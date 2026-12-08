"""GYM ARC clean skin maps (7 Dec 2026, owner: "those type of muscle skin textures are always ugly").
Recipe (Research/2026-12-07 Muscle skin textures study.md): no drawn detail. Each look = one clean colour with
big soft tone patches (light and dark, never lines), a roughness value that says the material (matte clay,
satin skin, oiled skin, polished stone, glass, gem, metal) and metalness only on metals. NO normal map:
the muscle shape comes from the mesh. Tileable, 512 px (detail is low-frequency, so 512 is plenty).
Colour maps keep each look's old average (Config.Alters mean), so the tint maths and the head/joint
colours stay right. Usage: python make_skin_maps.py  -> maps/*.png + sheet_maps.png + looks.json
"""
import json, os
import numpy as np
from PIL import Image

N = 512
OUT = os.path.join(os.path.dirname(__file__), "maps")
os.makedirs(OUT, exist_ok=True)

def soft_noise(seed, size_px):
    """tileable smooth noise in [-1, 1], features about size_px wide (FFT gaussian filter, wraps)."""
    rng = np.random.default_rng(seed)
    w = rng.standard_normal((N, N))
    fx = np.fft.fftfreq(N)[:, None]; fy = np.fft.fftfreq(N)[None, :]
    sigma = size_px / 2.5
    g = np.exp(-2 * (np.pi ** 2) * (sigma ** 2) * (fx ** 2 + fy ** 2))
    n = np.real(np.fft.ifft2(np.fft.fft2(w) * g))
    n -= n.mean(); n /= (np.abs(n).max() + 1e-9)
    return n

def hexrgb(h):
    h = h.lstrip("#"); return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)

# id -> spec. mean = target average (Config.Alters mean / NaturalMean); vary = tone patch strength (0..1 of value);
# alt = optional second colour blended in soft patches (amount alt_amt); rough = roughness; metal = metalness (None = none)
LOOKS = {
 # natural stages (tinted by the player's skin colour: near-white maps)
 "Stage1": dict(mean="F3ECE2", vary=0.015, rough=0.72),
 "Stage2": dict(mean="F3ECE2", vary=0.015, rough=0.62),
 "Stage3": dict(mean="F3ECE2", vary=0.015, rough=0.52),
 "Stage4": dict(mean="F3ECE2", vary=0.02, rough=0.55),
 "Stage5": dict(mean="F3ECE2", vary=0.025, rough=0.6),
 # Tier 1 Human (tinted)
 "Pumped": dict(mean="F3D3C5", vary=0.02, rough=0.5),
 "Shredded": dict(mean="EFE8DD", vary=0.015, rough=0.38),
 "Tanned": dict(mean="C78C5F", vary=0.025, rough=0.48),
 "Vascular": dict(mean="EAD7CB", vary=0.025, rough=0.42),
 "Peak": dict(mean="CD9554", vary=0.025, rough=0.3),
 # Tier 2 Stone (raw colours)
 "Clay": dict(mean="B05F3F", vary=0.07, rough=0.88),
 "Sandstone": dict(mean="F3A05A", vary=0.06, alt="D9B080", alt_amt=0.4, rough=0.82),
 "Granite": dict(mean="C4A4A5", vary=0.08, alt="B0A0A4", alt_amt=0.3, rough=0.42),
 "Marble": dict(mean="EEE9E4", vary=0.04, alt="D8DCE4", alt_amt=0.35, rough=0.22, metal=0.0),
 "Obsidian": dict(mean="381317", vary=0.18, alt="2A1240", alt_amt=0.5, rough=0.08),
 # Tier 3 Metal
 "Bronze": dict(mean="B77A37", vary=0.05, rough=0.34, metal=1.0),
 "Iron": dict(mean="474547", vary=0.08, rough=0.58, metal=1.0),
 "Steel": dict(mean="AEAFB3", vary=0.03, rough=0.28, metal=1.0),
 "Chrome": dict(mean="9FABBF", vary=0.02, rough=0.07, metal=1.0),
 "Gold": dict(mean="ECAD09", vary=0.04, rough=0.18, metal=1.0),
 # Tier 4 Gem: glossy, soft depth (darker deep patches, lighter surface patches)
 "Jade": dict(mean="47A06F", vary=0.14, alt="7CC79A", alt_amt=0.35, rough=0.14),
 "Ruby": dict(mean="A70612", vary=0.2, alt="D0203A", alt_amt=0.35, rough=0.07),
 "Sapphire": dict(mean="0534BF", vary=0.2, alt="2A6AE0", alt_amt=0.35, rough=0.07),
 "Amethyst": dict(mean="982ED5", vary=0.18, alt="C070F0", alt_amt=0.35, rough=0.08),
 "Diamond": dict(mean="C7D4F0", vary=0.06, alt="E8F4FF", alt_amt=0.4, rough=0.05),
 # Tier 5 Elements
 "FrostSkin": dict(mean="A5DBF9", vary=0.07, alt="E0F4FF", alt_amt=0.4, rough=0.1),
 "StormSkin": dict(mean="3D6093", vary=0.14, alt="7C93C8", alt_amt=0.35, rough=0.35),
 "Lava": dict(mean="59261D", vary=0.12, alt="E0501A", alt_amt=0.28, rough=0.55),
 "ToxicSkin": dict(mean="3C6A10", vary=0.14, alt="7FE030", alt_amt=0.3, rough=0.18),
 "Plasma": dict(mean="730CAB", vary=0.15, alt="E040FF", alt_amt=0.3, rough=0.12),
 # Robux variants + earned skins
 "Inferno": dict(mean="991209", vary=0.15, alt="F05A10", alt_amt=0.3, rough=0.3),
 "Frostbite": dict(mean="A5D2F4", vary=0.06, alt="E4F4FF", alt_amt=0.4, rough=0.12),
 "Zombie": dict(mean="79976C", vary=0.1, alt="8A8F6A", alt_amt=0.4, rough=0.8),
 "BlackMarble": dict(mean="131210", vary=0.25, alt="3A3226", alt_amt=0.45, rough=0.06),
 "Patina": dict(mean="777F4B", vary=0.08, alt="4FA88C", alt_amt=0.45, rough=0.5, metal_alt=True),
 "RoseGold": dict(mean="E4A0A1", vary=0.03, rough=0.2, metal=1.0),
 "Olympian": dict(mean="DCE0E5", vary=0.05, alt="B9D6F0", alt_amt=0.35, rough=0.24),
 "Gingerbread": dict(mean="BE743A", vary=0.08, alt="8E4E22", alt_amt=0.35, rough=0.72),
 # Frost Titan: SA tint #B8D8FF, so the map is the target ice blue / tint
 # (8 Dec founder) Saturday wave 3 (26 Dec, free): AURORA, northern-lights teal with soft violet patches, glossy.
 # Replaces the planned "Frost Giant": FrostSkin, Frostbite and FrostTitan are already ice blue, a 4th would read as a copy.
 "Aurora": dict(mean="2F9C9A", vary=0.12, alt="7A5BD6", alt_amt=0.45, rough=0.14),
 "FrostTitan": dict(mean="7FB4EC", vary=0.1, alt="D2ECFF", alt_amt=0.4, rough=0.1, tint="B8D8FF"),
}

def build(name, spec, seed):
    mean = hexrgb(spec["mean"])
    if spec.get("tint"):
        mean = np.clip(mean / (hexrgb(spec["tint"]) / 255.0), 0, 255)
    tone = soft_noise(seed, 170) * 0.7 + soft_noise(seed + 1, 60) * 0.3  # big soft patches
    tone /= np.abs(tone).max()
    img = mean[None, None, :] * (1 + spec["vary"] * tone[..., None])
    mask = None
    if spec.get("alt"):
        m = soft_noise(seed + 7, 140)
        x = np.clip((m + 0.35) / 1.2, 0, 1); x = x * x * (3 - 2 * x)  # wide smoothstep: soft patches, no edges
        mask = x * spec["alt_amt"]
        alt = hexrgb(spec["alt"])
        if spec.get("tint"): alt = np.clip(alt / (hexrgb(spec["tint"]) / 255.0), 0, 255)
        img = img * (1 - mask[..., None]) + alt[None, None, :] * mask[..., None] * (1 + spec["vary"] * 0.5 * tone[..., None])
    img = np.clip(img, 0, 255)
    # keep the old average exactly (tint maths / head colour)
    img = np.clip(img * (mean / img.reshape(-1, 3).mean(0))[None, None, :], 0, 255)
    rough = np.clip(spec["rough"] + 0.04 * soft_noise(seed + 3, 120), 0.02, 1)
    metal = None
    if spec.get("metal") is not None:
        metal = np.full((N, N), spec["metal"])
    if spec.get("metal_alt") and mask is not None:   # patina: the bronze shows as metal where the green isn't
        metal = np.clip(1 - mask * 1.6, 0, 1) * 0.85
        rough = np.clip(rough * (0.6 + 0.6 * mask), 0.02, 1)
    files = {}
    def save(arr, kind, mode):
        p = os.path.join(OUT, f"skin_{name.lower()}_{kind}.png")
        Image.fromarray(np.round(arr).astype(np.uint8), mode).save(p)
        files[kind] = p
    save(img, "color", "RGB")
    save(rough * 255, "rough", "L")
    if metal is not None and metal.max() > 0: save(metal * 255, "metal", "L")
    return files, img

if __name__ == "__main__":
    out, thumbs = {}, []
    for i, (name, spec) in enumerate(LOOKS.items()):
        files, img = build(name, spec, 1000 + i * 17)
        out[name] = {k: os.path.basename(v) for k, v in files.items()}
        thumbs.append((name, Image.fromarray(np.round(img).astype(np.uint8)).resize((128, 128))))
    json.dump(out, open(os.path.join(OUT, "..", "looks.json"), "w"), indent=1)
    cols = 8; rows = (len(thumbs) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * 136, rows * 150), (20, 20, 24))
    from PIL import ImageDraw
    d = ImageDraw.Draw(sheet)
    for k, (name, t) in enumerate(thumbs):
        x, y = (k % cols) * 136 + 4, (k // cols) * 150 + 4
        sheet.paste(t, (x, y)); d.text((x, y + 130), name, fill=(230, 230, 230))
    sheet.save(os.path.join(OUT, "..", "sheet_maps.png"))
    print(len(out), "looks")
