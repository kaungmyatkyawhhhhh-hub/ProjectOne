# GYM ARC Gem Mine ambience (30 Nov 2026): our own synthesis, no samples (roblox-game-sounds, route 2).
# Run: python make_mine_ambience.py  -> out/*.ogg + a loudness table. Loops are cut to loop cleanly (crossfaded ends).
#   mine_bed      loop 24 s  low cave air + a soft far drone (the room tone, 2D, very quiet)
#   mine_drip1-3  one-shots  a water drop in a cave (random, 3D)
#   mine_hum      loop 16 s  crystal shimmer pad (C major pentatonic, 3D at the geode)
#   mine_water    loop 10 s  small trickle into a pool (3D at the spring)
#   mine_cart     loop 4 s   iron wheels on rails, slow (3D on the moving cart)
#   mine_clink1-2 one-shots  a far pickaxe on rock (random, 3D, far)
#   mine_fire     loop 8 s   forge fire crackle (3D at the furnace)
import os, subprocess, numpy as np, soundfile as sf
from scipy import signal

SR = 44100
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "out"); os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(7)

def t(n): return np.arange(int(n * SR)) / SR
def noise(sec): return rng.standard_normal(int(sec * SR))
def bp(x, lo, hi, order=2):
    return signal.sosfilt(signal.butter(order, [lo, hi], btype="band", fs=SR, output="sos"), x)
def lp(x, f, order=2): return signal.sosfilt(signal.butter(order, f, btype="low", fs=SR, output="sos"), x)
def hp(x, f, order=2): return signal.sosfilt(signal.butter(order, f, btype="high", fs=SR, output="sos"), x)
def norm(x, peak=0.89): return x / (np.max(np.abs(x)) + 1e-9) * peak
def fade(x, a=0.008, r=0.05):
    na, nr = int(a * SR), int(r * SR); y = x.copy()
    y[:na] *= np.linspace(0, 1, na); y[-nr:] *= np.linspace(1, 0, nr); return y
def loopable(x, xf=1.0):
    # crossfade the tail into the head so the loop point is silent of clicks
    n = int(xf * SR); head, tail = x[:n], x[-n:]; w = np.linspace(0, 1, n)
    y = x[:-n].copy(); y[:n] = head * np.sqrt(w) + tail * np.sqrt(1 - w); return y
def reverb(x, sec=1.2, mix=0.35, seed=3):
    r = np.random.default_rng(seed); n = int(sec * SR)
    ir = r.standard_normal(n) * np.exp(-np.linspace(0, 6.5, n)); ir = lp(ir, 5000)
    wet = signal.fftconvolve(x, ir); dry = np.pad(x, (0, len(wet) - len(x)))
    return dry + mix * wet / (np.max(np.abs(wet)) + 1e-9) * np.max(np.abs(x))
def lfo(sec, rate, depth, phase=0.0): return 1 + depth * np.sin(2 * np.pi * rate * t(sec) + phase)

def mine_bed():
    sec = 25.0
    air = bp(noise(sec), 90, 420) * lfo(sec, 0.07, 0.35) + 0.35 * bp(noise(sec), 500, 1400) * lfo(sec, 0.11, 0.5, 1.3)
    tt = t(sec); drone = sum(a * np.sin(2 * np.pi * f * tt + p) * lfo(sec, r, 0.4, p)
                             for f, a, r, p in [(65.4, 0.5, 0.05, 0), (98.0, 0.3, 0.08, 1), (130.8, 0.18, 0.06, 2)])
    return norm(loopable(norm(air) * 0.8 + norm(drone) * 0.35), 0.5)

def drip(f0, seed):
    r = np.random.default_rng(seed); sec = 0.22; tt = t(sec)
    f = f0 * (1 + 0.55 * np.exp(-tt * 38))            # the pitch falls fast: "plip"
    body = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-tt * 26)
    tick = hp(r.standard_normal(len(tt)), 3500) * np.exp(-tt * 420) * 0.25
    return norm(fade(reverb(body + tick, 1.4, 0.55, seed), 0.002, 0.3), 0.8)

def mine_hum():
    sec = 17.0; tt = t(sec); notes = [261.63, 392.0, 523.25, 659.25, 783.99, 1046.5]  # C major pentatonic
    x = np.zeros(len(tt))
    for i, f in enumerate(notes):
        x += (0.5 / (1 + i * 0.5)) * np.sin(2 * np.pi * f * tt + i) * lfo(sec, 0.05 + 0.03 * i, 0.6, i * 1.7)
        x += (0.12 / (1 + i)) * np.sin(2 * np.pi * f * 2.003 * tt) * lfo(sec, 0.09 + 0.02 * i, 0.9, i)
    glints = np.zeros(len(tt))                          # tiny bell glints over the pad
    for k in range(14):
        at = rng.uniform(0.5, sec - 2.5); f = rng.choice(notes[2:]) * 2; n = int(1.6 * SR); s = int(at * SR)
        g = np.sin(2 * np.pi * f * t(1.6)) * np.exp(-t(1.6) * 4.5) * rng.uniform(0.05, 0.12)
        glints[s:s + n] += g[: len(glints[s:s + n])]
    return norm(loopable(lp(x, 4000) + glints, 1.0), 0.55)

def mine_water():
    sec = 11.0
    base = bp(noise(sec), 700, 3200) * (0.55 + 0.45 * np.abs(lp(noise(sec), 9)) * 6)
    blips = np.zeros(int(sec * SR))
    for k in range(70):                                 # little bubbling plips
        at = rng.uniform(0, sec - 0.2); f0 = rng.uniform(500, 1500); tt = t(0.09)
        b = np.sin(2 * np.pi * np.cumsum(f0 * (1 + 0.8 * tt / 0.09)) / SR) * np.exp(-tt * 45) * rng.uniform(0.1, 0.35)
        s = int(at * SR); blips[s:s + len(b)] += b
    return norm(loopable(norm(base) * 0.6 + blips, 0.8), 0.6)

def mine_cart():
    sec = 4.0 + 0.5
    rumble = lp(noise(sec), 180) * lfo(sec, 2.0, 0.3)
    squeak = bp(noise(sec), 1800, 2600) * (0.5 + 0.5 * np.sin(2 * np.pi * 1.0 * t(sec))) ** 6 * 0.12
    clack = np.zeros(int(sec * SR))
    for beat in np.arange(0, 4.0, 0.5):                 # rail joints: two wheels close together
        for off, amp in ((0.0, 1.0), (0.11, 0.7)):
            tt = t(0.07); c = (bp(rng.standard_normal(len(tt)), 400, 2200) * np.exp(-tt * 70)
                               + 0.6 * np.sin(2 * np.pi * 190 * tt) * np.exp(-tt * 50)) * amp
            s = int((beat + off) * SR); clack[s:s + len(c)] += c
    return norm(loopable(norm(rumble) * 0.55 + norm(clack) * 0.75 + squeak, 0.5), 0.7)

def clink(f0, seed):
    r = np.random.default_rng(seed); sec = 0.5; tt = t(sec)
    ring = sum(a * np.sin(2 * np.pi * f0 * m * tt) * np.exp(-tt * d) for m, a, d in ((1, 1, 16), (2.76, 0.5, 24), (5.4, 0.25, 34)))
    hit = bp(r.standard_normal(len(tt)), 900, 5000) * np.exp(-tt * 160) * 0.8
    return norm(fade(lp(reverb(ring * 0.5 + hit, 1.8, 0.9, seed), 3800), 0.002, 0.4), 0.7)   # low-passed + wet = far away

def mine_fire():
    sec = 9.0
    roar = lp(noise(sec), 260) * lfo(sec, 0.6, 0.25) * 0.5 + bp(noise(sec), 300, 1200) * lfo(sec, 0.9, 0.3, 1) * 0.18
    crack = np.zeros(int(sec * SR))
    for k in range(60):
        at = rng.uniform(0, sec - 0.1); tt = t(rng.uniform(0.004, 0.02))
        c = hp(rng.standard_normal(len(tt)), 1500) * np.exp(-tt * 300) * rng.uniform(0.2, 0.9)
        s = int(at * SR); crack[s:s + len(c)] += c
    return norm(loopable(roar + crack * 0.6, 0.8), 0.6)

SOUNDS = {
    "mine_bed": mine_bed(), "mine_hum": mine_hum(), "mine_water": mine_water(), "mine_cart": mine_cart(), "mine_fire": mine_fire(),
    "mine_drip1": drip(1250, 1), "mine_drip2": drip(1680, 2), "mine_drip3": drip(980, 3),
    "mine_clink1": clink(1450, 4), "mine_clink2": clink(1210, 5),
}
for name, x in SOUNDS.items():
    assert np.isfinite(x).all() and np.max(np.abs(x)) <= 0.9, name       # self-check: no NaN, peak under -1 dBFS
    # WAV then ffmpeg: libsndfile crashes writing a long OGG in one call
    wav = os.path.join(OUT, name + ".wav"); sf.write(wav, x.astype(np.float32), SR, subtype="PCM_16")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav, "-c:a", "libvorbis", "-q:a", "5", os.path.join(OUT, name + ".ogg")], check=True)
    os.remove(wav)
    rms = 20 * np.log10(np.sqrt(np.mean(x ** 2)) + 1e-9)
    print(f"{name:12s} {len(x) / SR:5.2f} s  peak {20 * np.log10(np.max(np.abs(x))):5.1f} dBFS  rms {rms:6.1f} dB")
