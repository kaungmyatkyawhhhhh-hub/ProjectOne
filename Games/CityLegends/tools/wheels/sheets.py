"""sheets.py: several finished wheel sheets in one picture, to look at them together.   python tools/wheels/sheets.py out.jpg Rete15 Knick10 ..."""
import sys, cv2, numpy as np
out, names = sys.argv[1], sys.argv[2:]; T = []
for n in names:
    i = cv2.imread(f'build/wheels3/{n}/{n}_sheet.jpg')
    if i is None: print('no sheet:', n); continue
    i = i[:min(len(i), int(i.shape[1] * .69))] if i.shape[0] > i.shape[1] * .9 else i; s = min(1000/i.shape[1], 640/i.shape[0]); i = cv2.resize(i, None, fx=s, fy=s, interpolation=cv2.INTER_AREA)
    c = np.zeros((640, int(i.shape[1])+8, 3), np.uint8); c[:i.shape[0], :i.shape[1]] = i; cv2.putText(c, n, (8, 630), 0, .8, (0, 255, 255), 2); T.append(c)
w = max(t.shape[1] for t in T); T = [cv2.copyMakeBorder(t, 0, 0, 0, w-t.shape[1], cv2.BORDER_CONSTANT) for t in T]
if len(T) % 2: T.append(np.zeros_like(T[0]))
cv2.imwrite(out, np.vstack([np.hstack(T[k:k+2]) for k in range(0, len(T), 2)]), [1, 88])
