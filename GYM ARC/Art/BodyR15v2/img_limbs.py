"""Owner 16 Dec: limb relief from the ChatGPT target bodies. Front view of the image-right limbs (character's left side,
so image-right = outer). Band-passed shading -> front half (-90..90 deg) of the 120x360 limb angle maps."""
import numpy as np
from PIL import Image
from scipy import ndimage
D = 'refs_chatgpt_16dec/'
# (x0, x1, y0, y1) orig px, per ref and limb
LB = {1: {'UpperArm': (815, 965, 270, 500), 'LowerArm': (847, 991, 500, 622), 'UpperLeg': (658, 813, 633, 816), 'LowerLeg': (669, 819, 844, 1022)},
      4: {'UpperArm': (733, 947, 280, 573), 'LowerArm': (800, 987, 573, 700), 'UpperLeg': (607, 760, 727, 987), 'LowerLeg': (580, 780, 1013, 1187)},
      2: {'UpperArm': (830, 1047, 211, 467), 'LowerArm': (874, 1069, 467, 578), 'UpperLeg': (658, 847, 578, 822), 'LowerLeg': (658, 869, 844, 1070)},
      5: {'UpperArm': (913, 1224, 256, 511), 'LowerArm': (924, 1236, 500, 644), 'UpperLeg': (713, 958, 556, 978), 'LowerLeg': (669, 991, 1000, 1130)}}
def crop(n, k):
    x0, x1, y0, y1 = LB[n][k]
    L = np.asarray(Image.open(D + f'ref_{n}.webp').convert('L'), np.float32) / 255
    return L[y0:y1, x0:x1]
def front_map(n, k):
    c = crop(n, k); s = c.shape[1] / 100
    hp = ndimage.gaussian_filter(c, 2.5 * s) - ndimage.gaussian_filter(c, 12 * s)
    hp = hp / max(np.percentile(np.abs(hp), 98), 1e-6)
    hp = np.clip(hp, -1.2, 1.2)[::-1]                      # row 0 = bottom joint
    R = np.array(Image.fromarray(hp.astype(np.float32)).resize((181, 120), Image.BILINEAR))   # cols: u -1..1
    M = np.zeros((120, 360), np.float32); Wt = np.zeros(360, np.float32)
    ang = np.arange(360) - 180                               # col j -> angle j-180
    u = np.sin(np.radians(np.clip(ang, -90, 90)))
    cols = (u + 1) / 2 * 180
    for j in range(360):
        if abs(ang[j]) < 90:
            c0 = cols[j]; M[:, j] = R[:, int(round(c0))]; Wt[j] = np.cos(np.radians(ang[j])) ** .5
    return np.where(M > 0, M * .085, np.maximum(M, -.6) * .02), Wt
if __name__ == '__main__':
    tiles = []
    for n in LB:
        row = []
        for k in LB[n]:
            c = crop(n, k); row.append(np.array(Image.fromarray((c * 255).astype(np.uint8)).resize((90, 160))))
            m, w = front_map(n, k); np.save(f'out/LM_ref{n}_{k}.npy', m); np.save('out/LM_w.npy', w)
            row.append(np.array(Image.fromarray(((m[::-1, 90:270] / .1 + 1) * 127).clip(0, 255).astype(np.uint8)).resize((90, 160))))
        tiles.append(np.hstack(row))
    Image.fromarray(np.vstack(tiles)).save('renders/img_limbs.png')
