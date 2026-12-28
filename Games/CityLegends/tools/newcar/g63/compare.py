"""real photo left, ours right -> build/new4/bentz_g63/compare.jpg (stays in build: the photos show badges and plates)"""
import cv2, os, numpy as np; O = os.path.abspath(os.path.dirname(os.path.abspath(__file__))+'/../../../build/new4/bentz_g63')+'/'; R = []
for ref, ours in (('front34', 'front34'), ('front34', 'far'), ('rear34', 'rear34'), ('side', 'side'), ('rear_close', 'rear'), ('front34r', 'front34r')):
    a, b = cv2.imread(O+'ref/'+ref+'.jpg'), cv2.imread(O+'c_'+ours+'.png')
    if a is None or b is None: continue
    m = a.max((0, 2)) > 60; x = np.where(m)[0]; a = a[:, x[0]:x[-1]]; m = np.where((a.mean(2) > 25).mean(1) > .3)[0]; a = a[m[0]:m[-1]]; H = 600; f = lambda i: cv2.resize(i, (int(i.shape[1]*H/i.shape[0]), H), interpolation=cv2.INTER_AREA); r = [cv2.resize(f(q), (890, H)) if abs(f(q).shape[1]-890) < 40 else f(q) for q in (a, b)]
    c = [np.zeros((H, 900, 3), np.uint8) for _ in r]
    for k, q in zip(c, r): w = min(900, q.shape[1]); s = (q.shape[1]-w)//2; k[:, (900-w)//2:(900-w)//2+w] = q[:, s:s+w]
    R.append(np.hstack(c))
cv2.imwrite(O+'compare.jpg', np.vstack(R), [cv2.IMWRITE_JPEG_QUALITY, 88])
