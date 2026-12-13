# measure a 6-figure magenta lineup: per figure head width (px), height, and widths at body bands, all in head widths
import sys, numpy as np
from PIL import Image
from scipy import ndimage
a = np.asarray(Image.open(sys.argv[1]).convert('RGB')).astype(int)
d = np.sqrt(((a - [255, 0, 255]) ** 2).sum(-1)); fg = d > 90
lab, n = ndimage.label(ndimage.binary_closing(fg, iterations=3))
objs = sorted([s for s in ndimage.find_objects(lab) if (s[0].stop - s[0].start) * (s[1].stop - s[1].start) > 4000], key=lambda s: s[1].start)
print('figures', len(objs))
for i, (sy, sx) in enumerate(objs):
    m = fg[sy, sx]; H = m.shape[0]
    rows = [np.where(r)[0] for r in m]
    w = lambda y: (rows[y][-1] - rows[y][0]) if len(rows[y]) else 0
    hw = np.median([w(y) for y in range(int(H * 0.02), int(H * 0.06))])  # top of head
    prof = [round(w(int(H * f)) / hw, 2) for f in np.arange(0.05, 1.0, 0.05)]
    print(f'fig{i+1} x={sx.start}-{sx.stop} H={H}px head={hw:.0f}px H/head={H/hw:.2f}  widths@5%..95%: {prof}')
