"""How much of the player's own view does an aura cover? python cover.py without.png with.png
Counts pixels that got clearly brighter (more than 24 of 255), in the whole picture and in the free view:
the middle half of the width, above the head line (y < 0.42). Take both pictures from the normal game camera, standing still."""
import sys, numpy as np
from PIL import Image
def load(p): return np.asarray(Image.open(p).convert("RGB").resize((780, 373)), float)
def cover(a, b):
    m = (load(b) - load(a)).max(2) > 24
    h, w = m.shape
    return 100 * m.mean(), 100 * m[:int(h * .42), w // 4:3 * w // 4].mean()
if __name__ == "__main__": print("whole %.1f%%  free view %.1f%%" % cover(*sys.argv[1:3]))
