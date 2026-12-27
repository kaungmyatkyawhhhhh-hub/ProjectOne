"""How much of the player's own view does an aura cover?
python cover.py none.png none_again.png look.png [more looks...]   (normal game camera, standing still, same place)
Counts pixels that clearly changed (more than 24 of 255 in any colour), in the whole picture and in the free view:
the middle half of the width, above the head line (y < 0.42). The second empty picture is the noise (people walking past)."""
import sys, numpy as np
from PIL import Image
def load(p): return np.asarray(Image.open(p).convert("RGB").resize((780, 373)), float)
def cover(a, b):
    m = np.abs(load(b) - load(a)).max(2) > 24
    h, w = m.shape
    return 100 * m.mean(), 100 * m[:int(h * .42), w // 4:3 * w // 4].mean()
if __name__ == "__main__":
    for p in sys.argv[2:]: print("%-40s whole %5.1f%%  free view %5.1f%%" % ((p[-40:],) + cover(sys.argv[1], p)))
