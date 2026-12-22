"""look15.py: does a shot have the 15 Dec (v4024) look? Same camera, HUD hidden. usage: look15.py spot=shot.jpg ...  spots: pc_bench pc_rafts g1_bench g1_hall
floor = median of the open-floor patch; depth = bright 5% / median (one even sheet = low); warm = floor red/blue. Reference = the 15 Dec picture itself.
floor may be up to 0.07 brighter than 15 Dec (machines must read on a phone), never darker than it by 0.04; depth >= 75% of 15 Dec; floor red/blue 0.90-1.15 (no brown)"""
import sys, numpy as np
from PIL import Image
R = "C:/ObsidianOne/Claude+Obsidian/GYM ARC/Screenshots/mobile_lighting_2026-12-15/"
REF = {"pc_bench": ("pc_v7_bench.jpg", (.05,.70,.38,.97)), "pc_rafts": ("pc_v7_rafts.jpg", (.12,.70,.45,.92)), "g1_bench": ("g1_v7_bench.jpg", (.05,.72,.35,.97)), "g1_hall": ("g1_v7_hall.jpg", (.42,.55,.62,.75))}
def m(f, b):
    a = np.asarray(Image.open(f).convert("RGB")).astype(float)/255; H, W = a.shape[:2]
    p = np.median(a[int(b[1]*H):int(b[3]*H), int(b[0]*W):int(b[2]*W)].reshape(-1,3), 0); l = a.mean(2)
    return p.mean(), np.percentile(l,95)/max(np.median(l),.02), p[0]/max(p[2],.01), (l<.05).mean()
bad = 0
for a in sys.argv[1:]:
    k, f = a.split("=",1); r, b = REF[k]; F, Dp, w, bl = m(R+r, b); f1, d1, w1, b1 = m(f, b)
    c = [(F-.04 <= f1 <= F+.07, f"floor {f1:.2f} (15 Dec {F:.2f})"), (d1 >= .75*Dp, f"depth {d1:.1f} (15 Dec {Dp:.1f})"), (.90 <= w1 <= 1.15, f"red/blue {w1:.2f} (15 Dec {w:.2f})")]
    bad += sum(not x for x, _ in c); print(f"{k:9s}", " | ".join(("PASS " if x else "FAIL ")+t for x, t in c), f"| near-black {b1*100:.0f}% (15 Dec {bl*100:.0f}%)")
print("LOOK15", "FAIL" if bad else "PASS", bad); sys.exit(bool(bad))
