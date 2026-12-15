# Silver's-style polished chrome maps for the GYM BAR (T1) and every plain bar part (15 Dec 2026).
# metal = 1 everywhere; roughness low (mirror) with faint lengthwise polish streaks; colour map white (tint sets the silver).
import numpy as np
from PIL import Image
rng = np.random.default_rng(1512)
S = 256
def save(a, n): Image.fromarray(np.clip(a * 255 + 0.5, 0, 255).astype(np.uint8)).save(n)
def streaks(amp):
    # constant along U (x), varying across V (y): lathe polish lines; tileable
    row = rng.normal(0, 1, S)
    f = np.fft.rfft(row); f[40:] = 0; row = np.fft.irfft(f, S); row /= np.abs(row).max()
    return np.tile(row[:, None], (1, S)) * amp
save(np.ones((S, S)), "chrome_white.png")
save(0.20 + streaks(0.03), "chrome_rough_polish20.png")    # shaft, sleeve, collar, end cap
save(0.32 + streaks(0.04), "chrome_rough_knurl.png")     # knurl bands: duller so the grip reads
print("ok")
