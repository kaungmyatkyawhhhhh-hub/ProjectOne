"""python tools/guns/small28/calm.py <gun> [roughness|metalness|normal] <strength 0-1> l,t,r,b [l,t,r,b ...]: softens a fine pattern in the colour picture (it stays in the bump picture) and puts the new picture into both glb files.
Why: Roblox's scan reads small fields full of fine dots as a printed code. Always starts from the picture as it was baked."""
import json, os, shutil, struct, sys, numpy as np
from PIL import Image
import cv2
n = sys.argv.pop(1); what = sys.argv.pop(1) if sys.argv[1].isalpha() else 'color'; k = float(sys.argv[1]); R = os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + '/../../..'); O = f'{R}/imports/sync/guns28/{n}'
keep = f'{R}/build/guns28/{n}/{n}_{what}_before.png'
if not os.path.exists(keep) or 'fresh' in sys.argv: shutil.copy(f'{O}_{what}.png', keep)
im = Image.open(f'{R}/build/guns28/{n}/{n}_{what}_before.png').convert('RGB'); a = np.asarray(im).astype(float)
for q in sys.argv[2:]:
    whole = q.startswith('all:'); l, t, r, b = map(int, q.replace('all:', '').split(',')); s = a[t:b, l:r]; m = ((s[..., 0] - s[..., 2]) > 12).astype(float)[..., None]      # only the wood, not the gaps round it; all: = everything in the box
    m = np.ones_like(m) if whole else m
    blur = lambda x: cv2.GaussianBlur(x, (0, 0), 3.2).reshape(x.shape)
    a[t:b, l:r] = s * (1 - m * k) + m * k * blur(s * m) / np.maximum(blur(m), 1e-3)
Image.fromarray(np.clip(a + .5, 0, 255).astype('uint8')).save(f'{O}_{what}.png', optimize=True); new = open(f'{O}_{what}.png', 'rb').read()
for f in (f'{O}.glb', f'{O}_far.glb'):
    d = open(f, 'rb').read(); z = struct.unpack_from('<I', d, 12)[0]; J = json.loads(d[20:20 + z]); B = d[28 + z:]; w = [i for i in J['images'] if what[:5] in i['name']]; assert len(w) == 1, [i['name'] for i in J['images']]; hit = w[0]['bufferView']; out = b''
    for i, v in enumerate(J['bufferViews']):
        o = v.get('byteOffset', 0); c = new if i == hit else B[o:o + v['byteLength']]; v['byteOffset'] = len(out); v['byteLength'] = len(c); out += c + b'\0' * (-len(c) % 4)
    J['buffers'][0]['byteLength'] = len(out); j = json.dumps(J, separators=(',', ':')).encode(); j += b' ' * (-len(j) % 4)
    open(f, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(j) + len(out)) + struct.pack('<II', len(j), 0x4E4F534A) + j + struct.pack('<II', len(out), 0x004E4942) + out); print(f, len(d), '->', 28 + len(j) + len(out))
