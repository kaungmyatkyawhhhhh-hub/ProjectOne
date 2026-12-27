"""One picture per shot out of car_tour.luau's clips.
  python tools/cars/tour_frames.py <clip.mp4> <log.txt> <out folder>
log lines: "<number> <car id> <shot>"; the number stands as 12 squares in the frame's bottom left corner."""
import subprocess, sys, os
import numpy as np
from PIL import Image
import imageio_ffmpeg
clip, log, out = sys.argv[1:4]
os.makedirs(out, exist_ok=True)
names = {int(l.split()[0]): l.split()[1:] for l in open(log, encoding="utf-8") if l[:1].isdigit()}
ff = imageio_ffmpeg.get_ffmpeg_exe()
import re
info = subprocess.run([ff, "-i", clip], capture_output=True, text=True).stderr
w, h = map(int, re.search(r" (\d{3,4})x(\d{3,4})", info).groups())
p = subprocess.Popen([ff, "-v", "error", "-i", clip, "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE)
runs = {}
while True:
    b = p.stdout.read(w * h * 3)
    if len(b) < w * h * 3:
        break
    f = np.frombuffer(b, np.uint8).reshape(h, w, 3)
    k = float(os.environ.get("TOUR_SCALE", "1"))
    v = [f[int(h - 8 * k), int((i * 16 + 8) * k)].mean() for i in range(12)]
    if v[0] < 180 or v[11] > 90 or any(90 < x < 165 for x in v):
        continue
    n = sum(1 << i for i in range(10) if v[i + 1] > 128)
    runs.setdefault(n, []).append(f.copy())
done = 0
for n, fs in runs.items():
    if n in names:
        car, shot = names[n]
        im = Image.fromarray(fs[len(fs) // 2])
        im.save(os.path.join(out, f"{car}__{shot}.jpg"), quality=92)
        done += 1
print(clip[-60:], w, h, "codes", len(runs), "saved", done)
