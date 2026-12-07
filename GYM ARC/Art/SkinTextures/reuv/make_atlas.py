"""GYM ARC re-UV skins: merge a look's region maps into its 3 atlases (8 Dec 2026).
A = upper arm (V 0.01-0.49) + forearm (0.51-0.99); L = thigh (0.01-0.56) + calf (0.58-0.99); T = torso (0.01-0.80) + waist (0.82-0.99).
Each region map is a full 1024 image with only its island filled; an atlas takes each region's rows, split at the gap
midway between the islands. Output maps/<look>/<A|L|T>_{color,normal,rough}.png"""
import os, sys
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); N = 1024
ATLAS = {"A": [("upperarm", 0.0, 0.50), ("forearm", 0.50, 1.0)],
         "L": [("thigh", 0.0, 0.57), ("calf", 0.57, 1.0)],
         "T": [("torso", 0.0, 0.81), ("waist", 0.81, 1.0)]}
def main(look):
    d = os.path.join(HERE, "maps", look)
    for at, parts in ATLAS.items():
        for ch in ("color", "normal", "rough"):
            out = None
            for reg, a, b in parts:
                im = np.array(Image.open(os.path.join(d, f"{reg}_{ch}.png")))
                if out is None: out = im.copy()
                out[int(a * N):int(b * N)] = im[int(a * N):int(b * N)]
            Image.fromarray(out).save(os.path.join(d, f"{at}_{ch}.png"))
        print(look, at, "ok")
if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "frosttitan")
