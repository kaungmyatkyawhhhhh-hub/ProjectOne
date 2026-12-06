"""GYM ARC page video v2: code-made SFX + CC0 music, ducked under the big hits.
Usage: python make_audio.py MUSIC.mp3 OUT_DIR
Writes OUT_DIR/mix_music_sfx.wav (music + SFX, loudnorm -16 LUFS later) and OUT_DIR/mix_sfx_only.wav.
"""
import sys, os, json, subprocess
import numpy as np

MUSIC, OUT = sys.argv[1], sys.argv[2]
HERE = os.path.dirname(os.path.abspath(__file__))
SR = 48000
MUSIC_START = 54.34  # "110 Percent E" (GYM ARC's Strongman Yard track, Roblox catalog id 9046270168): loudest part, on a beat (133 BPM, phase 0.20)
rng = np.random.default_rng(7)
shots = json.load(open(sys.argv[3] if len(sys.argv) > 3 else os.path.join(HERE, "shots_v2.json")))
T = sum(s["len"] for s in shots)
N = int(round(T * SR))

def t_(d): return np.arange(int(d * SR)) / SR
def env(n, a, d):  # attack (s), exp decay time constant (s)
    t = np.arange(n) / SR
    return np.minimum(1, t / max(a, 1e-4)) * np.exp(-t / d)
def lp(x, fc):  # one-pole low-pass
    a = np.exp(-2 * np.pi * fc / SR); y = np.empty_like(x); s = 0.0
    for i in range(len(x)): s = (1 - a) * x[i] + a * s; y[i] = s
    return y
def bp_noise(d, f0, f1):  # noise through a moving resonant band (cheap: lp(fhi) - lp(flo))
    n = int(d * SR); x = rng.standard_normal(n)
    f = np.geomspace(f0, f1, n)
    out = np.empty(n); s1 = s2 = 0.0
    for i in range(n):
        a1 = np.exp(-2 * np.pi * f[i] * 1.6 / SR); a2 = np.exp(-2 * np.pi * f[i] / 1.6 / SR)
        s1 = (1 - a1) * x[i] + a1 * s1; s2 = (1 - a2) * x[i] + a2 * s2
        out[i] = s1 - s2
    return out / (np.abs(out).max() + 1e-9)

def sweep(d, f0, f1, shape="sin"):
    n = int(d * SR); f = np.geomspace(f0, f1, n); ph = 2 * np.pi * np.cumsum(f) / SR
    return np.sin(ph) if shape == "sin" else 2 * ((ph / (2 * np.pi)) % 1) - 1

def impact():
    body = sweep(0.7, 140, 38) * env(int(0.7 * SR), 0.002, 0.22)
    crack = lp(rng.standard_normal(int(0.25 * SR)), 5000) * env(int(0.25 * SR), 0.0005, 0.04)
    body[:len(crack)] += 0.7 * crack
    return body

def clank():
    n = int(0.6 * SR); t = np.arange(n) / SR
    parts = [(410, 1.0, 0.25), (1033, 0.6, 0.18), (1661, 0.45, 0.12), (2380, 0.3, 0.08), (3170, 0.2, 0.05)]
    x = sum(a * np.sin(2 * np.pi * f * t) * np.exp(-t / d) for f, a, d in parts)
    x += 0.5 * lp(rng.standard_normal(n), 6000) * env(n, 0.0003, 0.01)
    x += 0.6 * sweep(0.6, 90, 50) * env(n, 0.001, 0.08)
    return x * 0.6

def bell(f, d=0.9, amp=1.0):
    n = int(d * SR); t = np.arange(n) / SR
    return amp * (np.sin(2 * np.pi * f * t) + 0.35 * np.sin(2 * np.pi * f * 2.76 * t) * np.exp(-t / 0.15)) * env(n, 0.002, d / 3)

def chime(notes=(1046.5, 1318.5, 1568.0, 2093.0), gap=0.06):
    out = np.zeros(int((gap * len(notes) + 1.0) * SR))
    for i, f in enumerate(notes):
        b = bell(f, 0.9, 0.5); s = int(i * gap * SR); out[s:s + len(b)] += b
    return out

def reveal():
    c = chime((784, 1046.5, 1318.5, 1568, 2093, 2637), 0.045)
    sh = bp_noise(1.0, 6000, 9000) * env(int(1.0 * SR), 0.01, 0.35) * 0.25
    out = np.zeros(max(len(c), len(sh))); out[:len(c)] += c; out[:len(sh)] += sh
    im = impact() * 0.6; out[:len(im)] += im
    return out

def tick():
    n = int(0.05 * SR); t = np.arange(n) / SR
    return 0.5 * np.sin(2 * np.pi * 2200 * t) * env(n, 0.0005, 0.012)

def fail():
    b = sweep(0.75, 260, 70, "saw"); b = lp(b, 1800) * env(len(b), 0.005, 0.35) * 0.8
    im = impact(); out = np.zeros(max(len(b), len(im))); out[:len(b)] += b; out[:len(im)] += im * 0.9
    return out

def thud():
    n = int(0.4 * SR)
    return sweep(0.4, 90, 45) * env(n, 0.002, 0.09) + 0.3 * lp(rng.standard_normal(n), 900) * env(n, 0.001, 0.05)

def whoosh(d=0.32):
    x = bp_noise(d, 600, 4500); n = len(x); t = np.arange(n) / n
    return x * np.sin(np.pi * t) ** 2 * 0.35

def riser(d):
    x = bp_noise(d, 300, 6000); n = len(x); t = np.arange(n) / n
    return x * t ** 2 * 0.3 + 0.15 * sweep(d, 200, 900) * t ** 2

SFX = dict(grow=lambda: reveal() * 1.0, impact=impact, clank=clank, unlock=chime, reveal=reveal, tick=tick, fail=fail, thud=thud)
GAIN = dict(grow=0.9, impact=0.9, clank=0.55, unlock=0.5, reveal=0.6, tick=0.5, fail=0.9, thud=0.7)
BIG = {"impact", "fail", "reveal", "grow"}

sfx = np.zeros(N + SR)
def put(x, t, g=1.0):
    s = int(t * SR)
    if s < 0: x = x[-s:]; s = 0
    e = min(len(sfx), s + len(x)); sfx[s:e] += g * x[:e - s]

big_hits = []
t0 = 0.0
for i, sh in enumerate(shots):
    if i > 0: put(whoosh(), t0 - 0.2)          # whoosh into every cut, peak on the cut
    for h in sh.get("hits", []) + sh.get("sfx_extra", []):
        k = h.get("sfx")
        if not k: continue
        put(SFX[k](), t0 + h["t"], GAIN[k])
        if k in BIG: big_hits.append(t0 + h["t"])
    if sh.get("riser"):                       # riser into this shot's first hit
        hit = t0 + sh["hits"][0]["t"]; put(riser(hit - t0 + 0.1), t0 - 0.1, 0.6)
    t0 += sh["len"]

# music: decode, cut, duck under the big hits
raw = subprocess.run(["ffmpeg", "-v", "error", "-ss", str(MUSIC_START), "-t", str(T + 0.5), "-i", MUSIC, "-ac", "2",
                      "-ar", str(SR), "-f", "f32le", "-"], capture_output=True).stdout
m = np.frombuffer(raw, np.float32).reshape(-1, 2)[:N].astype(np.float64)
if len(m) < N: m = np.vstack([m, np.zeros((N - len(m), 2))])
g = np.ones(N); tt = np.arange(N) / SR
for h in big_hits:  # stop-down to ~25% from 0.25 s before the hit, back up by 0.35 s after
    d = np.interp(tt, [h - 0.3, h - 0.22, h + 0.05, h + 0.4], [1, 0.25, 0.25, 1], left=1, right=1)
    g = np.minimum(g, d)
fade = np.interp(tt, [0, 0.03, T - 0.25, T], [0, 1, 1, 0.0])  # tiny fade-in, 0.25 s fade-out for the loop
m *= (g * fade)[:, None]

s = sfx[:N]; s2 = np.stack([s, s], 1)
mix = 0.6 * m + 0.8 * s2
only = 0.8 * s2
os.makedirs(OUT, exist_ok=True)
for name, x in (("mix_music_sfx", mix), ("mix_sfx_only", only)):
    x = x / max(1.0, np.abs(x).max() / 0.95)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f64le", "-ar", str(SR), "-ac", "2", "-i", "-",
                    os.path.join(OUT, name + ".wav")], input=x.astype(np.float64).tobytes(), check=True)
print("audio %.2f s, big hits at %s" % (T, ", ".join("%.2f" % h for h in big_hits)))
