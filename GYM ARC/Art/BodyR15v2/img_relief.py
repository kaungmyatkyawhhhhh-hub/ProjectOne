"""Owner 16 Dec: ChatGPT bodies (refs_chatgpt_16dec) are the target. Shape-from-shading: grey clay lit from the front,
so band-passed brightness ~ muscle height. Torso front crop -> AF_<stage>.npy (200x200, x -1..1, y 36.35..34.35)."""
import numpy as np, sys
from PIL import Image
from scipy import ndimage
D = 'refs_chatgpt_16dec/'
# torso box per ref (orig px): cx, top (collar), bottom (crotch/belt bottom), half width
BOX = {1: (656, 275, 595, 175), 2: (655, 240, 640, 215), 4: (561, 300, 672, 195), 5: (656, 190, 600, 260)}
def relief(n):
    cx, t, b, hw = BOX[n]
    L = np.asarray(Image.open(D + f'ref_{n}.webp').convert('L'), np.float32) / 255
    c = L[t:b, cx - hw:cx + hw]
    c = (c + c[:, ::-1]) / 2                                  # symmetric
    s = c.shape[0] / 200
    hp = ndimage.gaussian_filter(c, 3.0 * s) - ndimage.gaussian_filter(c, 16 * s)   # band-pass: muscle bellies bright, grooves dark
    hp = np.array(Image.fromarray(hp).resize((200, 200), Image.BILINEAR))
    hp = hp / np.percentile(np.abs(hp), 98)
    return np.clip(hp, -1.2, 1.2), c
if __name__ == '__main__':
    tiles = []
    for n in BOX:
        h, c = relief(n)
        np.save(f'out/AF_ref{n}.npy', (np.where(h > 0, h * .085, np.maximum(h, -.6) * .02)).astype(np.float32))
        tiles += [np.array(Image.fromarray((c * 255).astype(np.uint8)).resize((200, 200))), ((h + 1.2) / 2.4 * 255).astype(np.uint8)]
    Image.fromarray(np.hstack(tiles)).save('renders/img_relief.png')
