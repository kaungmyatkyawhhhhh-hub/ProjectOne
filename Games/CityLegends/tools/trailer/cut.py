"""cut.py: the fourteen clips (build/trailer/s<n>.mp4, filmed one by one with Studio's recorder in slow motion) -> one silent film of
30.000 s. cuts.json says which part of each clip plays (seconds in the clip); the lengths come from trailer.json.
python tools/trailer/cut.py            -> build/trailer/film.mp4 (1280x720, 60 pictures a second)"""
import json, subprocess, imageio_ffmpeg
FF, B = imageio_ffmpeg.get_ffmpeg_exe(), 'build/trailer/'
cuts = json.load(open(B + 'cuts.json'))
shots = json.load(open('tools/trailer/trailer.json', encoding='utf-8'))['shots']
FPS, jobs = 60, []
marks = [round(s['from'] * FPS) for s in shots] + [30 * FPS]
for s, f0, f1 in zip(shots, marks, marks[1:]):
    n, (a, b) = s['n'], cuts[str(s['n'])]
    a, b = a + .03, b - .12 # (the recorder's first and last pictures of a shot can be the black between the shots)
    want = (f1 - f0) / FPS
    vf = f"setpts=(PTS-STARTPTS)*{want / (b - a):.6f},fps={FPS},crop=iw:iw*9/16,scale=1280:720:flags=lanczos,tpad=stop_mode=clone:stop_duration=1"
    jobs.append((n, subprocess.Popen([FF, '-y', '-loglevel', 'error', '-ss', f'{a:.3f}', '-t', f'{b - a:.3f}', '-i', f'{B}s{n}.mp4', '-an', '-vf', vf,
        '-frames:v', str(f1 - f0), '-c:v', 'libx264', '-preset', 'fast', '-crf', '15', '-pix_fmt', 'yuv420p', '-threads', '3', f'{B}c{n}.mp4'])))
    if len(jobs) % 4 == 0:
        [p.wait() for _, p in jobs]
bad = [n for n, p in jobs if p.wait() != 0]
open(B + 'list.txt', 'w').write(''.join(f"file 'c{n}.mp4'\n" for n, _ in jobs))
subprocess.run([FF, '-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', B + 'list.txt', '-c', 'copy', B + 'film.mp4'], check=True)
r = subprocess.run([FF, '-hide_banner', '-i', B + 'film.mp4', '-f', 'null', '-'], capture_output=True, text=True).stderr
print('bad', bad, '|', [l.strip() for l in r.splitlines() if 'Duration' in l or 'frame=' in l][-2:])
