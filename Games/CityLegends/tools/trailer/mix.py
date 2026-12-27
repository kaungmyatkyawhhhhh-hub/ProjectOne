"""mix.py: the sound of the 30 second film (build/trailer/film.mp4) -> build/trailer/trailer_draft.mp4
  music  build/trailer/music_raw.wav: the song cut to the film's marks, played in the browser and recorded (a click one second before it starts)
  game   build/trailer/snd/<a>_<b>.mp4: the shots filmed once more at normal speed with the radio off: the game's own engine, siren, doors
  single recordings of blind.py's clips (scratch folder, argument 1): the cell door, the cable, the bell, the notes, the bus horn
Levels as in trailer.json: engines 8 under the music, siren 14, small sounds 10; engines duck 4 dB on the two drops.
  second word "nomusic": the game's own sounds only -> trailer_nomusic.mp4 (the song needs the owner's paid plan before it may be published)"""
import json, subprocess, sys, wave, os
import numpy as np, imageio_ffmpeg
sys.path.insert(0, 'tools/sound')
from blind import load
FF, B, S, R = imageio_ffmpeg.get_ffmpeg_exe(), 'build/trailer/', sys.argv[1], 48000
N = 30 * R; MUSIC = 'nomusic' not in sys.argv; OUT = B + ('trailer_draft.mp4' if MUSIC else 'trailer_nomusic.mp4')
def rms(x): return float(np.sqrt(np.mean(x ** 2)) + 1e-9)
def two(x): return np.stack([x, x], 1) if x.ndim == 1 else x
m = np.zeros((N, 2))
if MUSIC:
    w = wave.open(B + 'music_raw.wav'); m = np.frombuffer(w.readframes(w.getnframes()), np.int16).reshape(-1, w.getnchannels())[:, :2].astype(float) / 32768
    assert w.getframerate() == R
    e = np.abs(m).max(1); assert e.max() > .3, 'the recording is silent (loudest %.4f): record the music again' % e.max(); i = int(np.argmax(e > .15)); m = m[i + R - 100:][:N]; m = np.pad(m, ((0, N - len(m)), (0, 0)))
    for a, b in ((6.8, 7.5), (22.266, 22.5)): assert rms(m[int((a + .03) * R):int((b - .03) * R)]) < .004, 'the music is not silent at %.1f: the start is wrong' % a
    loud = rms(m[int(7.5 * R):int(18.75 * R)]); assert loud > .02, 'no music after the first drop'
    m *= .16 / loud
out = np.zeros((N, 2)) + m
sm = lambda x, n: np.convolve(x, np.ones(n) / n, 'same')
G = {}
def game(f, start, shot_from, length, db, fade=.03, lo=0.0):
    if f not in G:
        r = subprocess.run([FF, '-loglevel', 'error', '-i', B + 'snd/' + f + '.mp4', '-vn', '-ac', '2', '-ar', str(R), '-f', 'f32le', '-'], capture_output=True).stdout
        G[f] = np.frombuffer(r, np.float32).reshape(-1, 2).astype(float)
    x = G[f][int(start * R):int((start + length) * R)].copy()
    put(x, shot_from, db, fade)
def put(x, at, db, fade=.004, level=True):
    x = two(x).copy(); n, k = len(x), max(1, int(fade * R))
    if level: # (as loud as asked against the music's 0.16, whatever the recording's own level)
        big = sm(np.abs(x).max(1), 2400); on = big > big.max() * .15
        x *= .16 * 10 ** (db / 20) / rms(x[on])
    x[:k] *= np.linspace(0, 1, k)[:, None]; x[-k:] *= np.linspace(1, 0, k)[:, None]
    a = int(at * R); n = min(n, N - a)
    if n > 0: out[a:a + n] += x[:n]
def clip(folder, name): return load(f'{S}/{folder}/clips/{name}_new.wav')[0]
# (film second, length): the shot's own sound at normal speed
game('1_2', 9.62, 0, 1.87, -3); game('1_2', 17.53, 1.875, 1.86, -5)
game('3_4', 6.62, 3.75, 1.85, -14); put(clip('prison29', 'PrisonDoor'), 4.775 - .94, -2)
game('3_4', 10.83, 5.625, 3.27, -5)
game('5_7', 15.59, 8.906, 2.29, -6); game('5_7', 24.27, 12.656, 2.30, -9)
for t in (11.25, 11.719, 12.188): put(clip('blind29', 'RobNoteOut')[:int(.9 * R)], t, -5)
game('8_9', 6.83, 15.0, 1.84, -6); game('8_9', 14.19, 16.875, 1.82, -7); put(clip('blind29', 'HornBus')[:int(1.3 * R)], 17.813, -8, .05)
game('11_13', 4.67, 20.625, 1.86, -12)
put(clip('prison29', 'CableGrab'), 22.22, -4); put(clip('prison29', 'CableZip')[:int(2.8 * R)], 22.5, -7, .15); put(clip('prison29', 'PrisonBreakout'), 23.438 - .06, -9, .1)
game('11_13', 13.27, 25.3125, 2.80, -5)
# a soft ceiling: nothing over -1 dB
pk = np.abs(out).max(); lim = .89
g = np.minimum(1, lim / np.maximum(1e-6, np.abs(out).max(1)))
k = 480; g = np.array([g[max(0, j - k):j + k].min() for j in range(0, N, k)]); g = np.interp(np.arange(N), np.arange(0, N, k), np.convolve(np.pad(g, 2, 'edge'), np.ones(5) / 5, 'valid'))
out = np.clip(out * g[:, None], -lim, lim)
with wave.open(B + 'mix.wav', 'wb') as o:
    o.setnchannels(2); o.setsampwidth(2); o.setframerate(R); o.writeframes((out * 32767).astype(np.int16).tobytes())
subprocess.run([FF, '-y', '-loglevel', 'error', '-i', B + 'film.mp4', '-i', B + 'mix.wav', '-c:v', 'copy', '-c:a', 'aac', '-b:a', '192k', '-t', '30', '-movflags', '+faststart', OUT], check=True)
q = R // 2; print('peak before the ceiling %.2f' % pk); print(' '.join('%.0f' % (20 * np.log10(rms(out[j:j + q]))) for j in range(0, N, q))); print(os.path.getsize(OUT) // 1024, 'kB')
