"""Cells of the one 2048 normal atlas per stage (u0, v0, size in UV units) + compose <stage>/normal_atlas.png from <Part>_n.png."""
import json, sys, os
from PIL import Image
q = .25
CELLS = {'UpperTorso': (0, 0, .5)}
rest = ['LowerTorso', 'RightUpperArm', 'LeftUpperArm', 'RightLowerArm', 'LeftLowerArm', 'RightUpperLeg', 'LeftUpperLeg', 'RightLowerLeg', 'LeftLowerLeg']
free = [(c, r) for r in range(4) for c in range(4) if not (c < 2 and r < 2)]
for p, (c, r) in zip(rest, free): CELLS[p] = (c * q, r * q, q)
c, r = free[len(rest)]
for i, p in enumerate(['RightHand', 'LeftHand', 'RightFoot', 'LeftFoot']): CELLS[p] = (c * q + (i % 2) * q / 2, r * q + (i // 2) * q / 2, q / 2)
if __name__ == '__main__':
    if sys.argv[1] == 'cells': json.dump(CELLS, open('atlas_cells.json', 'w'), indent=1); print(len(CELLS))
    else:
        D = sys.argv[1]; A = Image.new('RGB', (2048, 2048), (128, 128, 255))
        for p, (u0, v0, s) in CELLS.items():
            im = Image.open(os.path.join(D, p + '_n.png')).convert('RGB').resize((int(s * 2048),) * 2, Image.LANCZOS)
            A.paste(im, (int(u0 * 2048), int((1 - v0 - s) * 2048)))      # UV v up, image rows down
        A.save(os.path.join(D, 'normal_atlas.png')); print('atlas', D)
