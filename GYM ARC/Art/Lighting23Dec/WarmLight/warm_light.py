"""warm_light.py (23 Dec 2026): one painted light picture per training area: every station's soft pool blended into ONE field (no stamps, no
overlapping decals). White, alpha 0..1; the decal's colour + transparency set warmth and strength. Also the club wall wash (5 soft scallops, middle one
stronger, behind the club sign). Image top = low z (Top decal: u along +x, v along +z, checked in Studio). Rebuilds identically (seeded)."""
import numpy as np, os
from PIL import Image
here = os.path.dirname(os.path.abspath(__file__)); rng = np.random.default_rng(23)
AREAS = {  # x0 x1 z0 z1, pool reach (studs, x z), stations (x z)
 "bench": (-108,-34,-64,0, 14,14, [(x,z) for x in (-50,-59,-68,-77) for z in (-46,-24)] + [(x,-14) for x in (-57,-69,-81,-93)]),
 "dumb": (-159,-83,-61,-7, 13,14, [(x,z) for x in (-99,-108,-117,-126,-135,-144) for z in (-44,-24)] + [(-150,-44),(-150,-24)]),
 "rows": (-52,-10,-92,-22, 14,14, [(x,z) for x in (-25,-37) for z in (-39,-51,-63,-75)]),
 "pit": (18,68,-83,-46, 12,11, [(x,z) for x in (30,40,50,58) for z in (-70,-58)]),
 "legs": (78,155,-68,-14, 14,14, [(x,z) for x in (94,110,126,140) for z in (-52,-30)]),
 "pull": (-108,-44,1,19, 13,9, [(x,11) for x in (-58,-70,-82,-94)]),
 "members": (-103,-45,-125,-68, 13,12, [(-62.5,-100.3),(-86.2,-85.2),(-85.5,-115.6),(-52,-115.6),(-52,-85),(-62.5,-85),(-52,-101.5),(-85.5,-100.6),(-95,-115.6),(-62.5,-115.6),(-95,-85),(-95,-101)]),
 "vip": (-160,-104,-125,-68, 13,12, [(-149,-82.5),(-141,-82.5),(-122.5,-82.5),(-115,-92),(-149,-92),(-141,-92),(-122,-92.7),(-148.4,-101.5),(-141.6,-101.5),(-114,-101.5),(-122,-101.7),(-148.4,-111),(-141.6,-111),(-121,-111),(-114,-111),(-145,-117),(-119,-117)]),
}
def smooth(t): t = np.clip(t, 0, 1); return t*t*t*(t*(6*t-15)+10)
def save(a, n):
    a = np.clip(a*255 + rng.uniform(-1.2, 1.2, a.shape), 0, 255) * (a > .002)
    Image.fromarray(np.dstack([np.full(a.shape, 255, np.uint8)]*3 + [a.astype(np.uint8)]), "RGBA").save(f"{here}/{n}.png")
for n, (x0,x1,z0,z1,rx,rz,st) in AREAS.items():
    W = 512; H = 512; X, Z = np.meshgrid(x0 + (np.arange(W)+.5)/W*(x1-x0), z0 + (np.arange(H)+.5)/H*(z1-z0))
    g = sum(np.exp(-(((X-x)/(rx*.66))**2 + ((Z-z)/(rz*.66))**2)) for x, z in st)  # light adds up, then saturates softly: no creases, no flat discs
    f = 1 - np.exp(-.55*g)
    edge = np.minimum.reduce([X-x0, x1-X, Z-z0, z1-Z]); f *= smooth(edge/6 + .02)
    save(f/f.max(), n)
W, H = 1024, 384; U, V = np.meshgrid((np.arange(W)+.5)/W, (np.arange(H)+.5)/H); f = np.zeros_like(U)
for i in range(5):
    c = (i+.5)/5; w = .055 + .10*V; g = np.exp(-((U-c)/w)**2/1.6) * (1.0 if i == 2 else .72); f = 1-(1-f)*(1-g*.85)
f = .25 + .75*f/f.max(); f *= smooth(V/.10+.15) * (1-.82*smooth((V-.12)/.88)); f *= smooth(np.minimum(U, 1-U)/.03+.1)
save(f/f.max(), "wallwash")
import glob
s = Image.new("RGB", (1300, 660), (96, 94, 94))
for i, p in enumerate(sorted(glob.glob(here+"/*.png"))):
    if "sheet" in p: continue
    im = Image.open(p).convert("RGBA"); im = im.resize((310, 310 if im.width == im.height else 116)); t = Image.new("RGBA", im.size, (236,196,140,0)); t.putalpha(im.getchannel("A").point(lambda v: int(v*.5))); s.paste(t, ((i%4)*325+5, (i//4)*325+5 if i < 8 else 560), t)
s.save(here+"/sheet.jpg")
