# python make_shapes.py : the three plain white shapes of the bright menu look (Config/IconArt Shape). Shapes only, no picture of anything.
import numpy as np, os
from PIL import Image, ImageDraw
H = os.path.dirname(os.path.abspath(__file__))
def white(a, name): im = np.full(a.shape + (4,), 255, np.uint8); im[..., 3] = np.clip(a * 255 + .5, 0, 255); Image.fromarray(im).save(os.path.join(H, name))
# plate: 256 px, a white square with corner 64 and 16 px of nothing round it (so a tilted edge stays smooth)
S = 4; im = Image.new('L', (256 * S,) * 2); ImageDraw.Draw(im).rounded_rectangle([16 * S, 16 * S, 240 * S - 1, 240 * S - 1], 64 * S, fill=255)
white(np.asarray(im.resize((256, 256), Image.LANCZOS)) / 255, 'shape_plate.png')
# rays: 15 of them, 11 degrees on, 13 off, fading out to the edge
y, x = np.mgrid[0:1024, 0:1024] - 511.5; r = np.hypot(x, y); a = np.degrees(np.arctan2(y, x)) % 24
edge = np.minimum(a, 11 - a) * np.pi / 180 * r  # px from the ray's side
white(np.clip(edge + .5, 0, 1) * np.clip(1.08 - r / 560, 0, 1) * np.clip(r / 20, 0, 1), 'shape_rays.png')
# dots: one 60 px tile, one dot
y, x = np.mgrid[0:60, 0:60] - 29.5; white(np.clip(10.4 - np.hypot(x, y) + .5, 0, 1), 'shape_dots.png')
