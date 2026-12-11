# Lift VFX sound sets (10 Dec 2026, worker lift-fx). Our own synthesis (no samples, no AI tool: Fish Audio is on the Free,
# non-commercial plan). Every pitched note is in C major pentatonic (C D E G A), like the game's UI family.
# Per kit: rep_1..3 (soft hit layered UNDER today's clank, < 0.4 s), crit (the CRITICAL / set sting), equip (aura put on).
# Out: out/<kit>_<sound>.wav + .ogg, out/preview_<kit>.wav (10 reps, CRITICAL on rep 6, set sting on rep 10, then the
# same heard from another player: quieter, duller), listen.html with the loudness table.
# Run: python make_liftfx_sfx.py   (numpy, scipy, soundfile, pyloudnorm, ffmpeg on PATH)
import os, subprocess, json
import numpy as np, soundfile as sf, pyloudnorm as pyln
from scipy.signal import butter, sosfilt

SR = 44100
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "out")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(10)
NOTE = {"C5": 523.25, "D5": 587.33, "E5": 659.26, "G5": 783.99, "A5": 880.0, "C6": 1046.5, "D6": 1174.66, "E6": 1318.51,
        "G6": 1567.98, "A6": 1760.0, "C7": 2093.0, "G4": 392.0, "C4": 261.63}

def T(d): return np.arange(int(SR * d)) / SR
def filt(x, kind, f, order=4):
    return sosfilt(butter(order, f, btype=kind, fs=SR, output="sos"), x)
def place(buf, x, at):
    i = int(SR * at)
    n = min(len(x), len(buf) - i)
    if n > 0: buf[i:i + n] += x[:n]
    return buf

def bell(f, d, decay=9.0, parts=((1, 1, 1), (2, .35, 1.6), (3, .12, 2.4)), bright=1.0):
    t = T(d); s = np.zeros_like(t)
    for r, a, k in parts:
        s += a * (bright if r > 1 else 1) * np.sin(2 * np.pi * f * r * (1 + rng.normal(0, .001)) * t + rng.random() * 6.28) * np.exp(-t * decay * k)
    return s * np.minimum(1, t / .002)

def glass(f, d, decay=8.0):  # inharmonic free-bar chime (ice), upper partials soft
    return bell(f, d, decay, parts=((1, 1, 1), (2.76, .3, 1.7), (5.4, .1, 2.6)))

def noise(d): return rng.normal(0, 1, int(SR * d))

def thump(d=.35, f0=110, f1=48, amp=1.0):  # soft low body (phones lose < 250 Hz, so a 2nd harmonic carries it)
    t = T(d); f = f1 + (f0 - f1) * np.exp(-t * 18)
    ph = 2 * np.pi * np.cumsum(f) / SR
    return amp * (np.sin(ph) + .35 * np.sin(2 * ph)) * np.exp(-t * 9) * np.minimum(1, t / .003)

def whoosh(d, f0, f1, amp=1.0, q=.35):  # band sweep, swells in then out
    t = T(d); x = noise(d); out = np.zeros_like(x); step = 512
    for i in range(0, len(x), step):
        fc = f0 * (f1 / f0) ** (i / len(x))
        lo, hi = max(40, fc * (1 - q)), min(SR / 2 - 100, fc * (1 + q))
        seg = x[max(0, i - 2048):i + step]
        out[i:i + step] = sosfilt(butter(2, [lo, hi], btype="band", fs=SR, output="sos"), seg)[-len(x[i:i + step]):]
    env = np.sin(np.pi * np.clip(t / d, 0, 1)) ** 1.5
    return amp * out * env

def jingle(d, n, amp=1.0, f=(3100, 3900)):  # sleigh-bell grains, kept soft and under 4 kHz-ish
    out = np.zeros(int(SR * d))
    for _ in range(n):
        g = bell(rng.uniform(*f), .09, decay=40, parts=((1, 1, 1), (1.47, .6, 1.2), (2.1, .25, 1.8)))
        place(out, g * rng.uniform(.4, 1), rng.uniform(0, d * .7))
    return filt(out, "low", 5200) * amp

def finish(x, lufs, tail=.02, lp=None, hp=70):
    x = filt(x, "high", hp, 2)
    if lp: x = filt(x, "low", lp, 2)
    nz = np.flatnonzero(np.abs(x) > 1e-4 * np.max(np.abs(x)))
    x = x[nz[0]:] if len(nz) else x
    fade = np.minimum(1, (len(x) - np.arange(len(x))) / (SR * tail))
    x = x * fade * np.minimum(1, np.arange(len(x)) / (SR * .004))
    meter = pyln.Meter(SR, block_size=0.1)
    pad = np.concatenate([x, np.zeros(int(SR * .5))])
    cur = meter.integrated_loudness(pad)
    x = x * 10 ** ((lufs - cur) / 20)
    pk = np.max(np.abs(x)); lim = 10 ** (-1 / 20)
    for _ in range(4):  # (a transient spike capped the loudness: soft-limit it, then reach the target)
        if np.max(np.abs(x)) <= lim: break
        x = lim * np.tanh(x / lim)
        x = x * 10 ** ((lufs - meter.integrated_loudness(np.concatenate([x, np.zeros(int(SR * .5))]))) / 20)
    pk = np.max(np.abs(x))
    if pk > lim: x = x * lim / pk
    return x

SOUNDS = {}
def add(kit, name, x, lufs, **kw):
    SOUNDS[f"{kit}_{name}"] = finish(x, lufs, **kw)

# ---------------------------------------------------------------- NORTH STAR (Christmas star: warm gold bells + sleigh)
# rep: a warm gold "ting" (G5 / A5 / C6) with two tiny sleigh grains, 0.3 s, soft (sits under the clank)
for i, n in enumerate(["G5", "A5", "C6"], 1):
    x = bell(NOTE[n], .3, decay=11, bright=.8) + .5 * bell(NOTE[n] * 2, .3, decay=16) * .3
    x = x + jingle(.3, 2, amp=.12)
    add("NorthStar", f"rep_{i}", x, -26, tail=.06, lp=6000)
# crit: soft thump + star whoosh up + C6 E6 G6 C7 arpeggio + sleigh shimmer tail (1.2 s)
x = np.zeros(int(SR * 1.25))
place(x, thump(.4, 120, 50, 1.4), 0)
place(x, whoosh(.22, 900, 4200, .5), 0)
for k, n in enumerate(["C6", "E6", "G6", "C7"]):
    place(x, bell(NOTE[n], .9, decay=4.5, bright=.7) * (1 - .12 * k), .05 + .055 * k)
place(x, jingle(.9, 16, .35), .12)
add("NorthStar", "crit", x, -16, tail=.3, lp=7000)
# equip: rising whoosh + C major chord bloom (C5 E5 G5 + C6 sparkle), 1.1 s
x = np.zeros(int(SR * 1.15))
place(x, whoosh(.55, 300, 2400, .6), 0)
for k, n in enumerate(["C5", "E5", "G5", "C6"]):
    place(x, bell(NOTE[n], .75, decay=3.2, bright=.6) * .8, .32 + .03 * k)
place(x, jingle(.6, 8, .25), .4)
add("NorthStar", "equip", x, -18, tail=.3, lp=7000)

# ---------------------------------------------------------------- ABSOLUTE ZERO (ice: glass chimes, frost crackle, shatter)
# rep: a soft glass tink, LOWER than the 8 Dec tink (that one was 2.35 kHz: too high for every rep), 0.3 s
for i, n in enumerate(["E6", "D6", "G5"], 1):
    f = NOTE[n] * (1.0 if n != "G5" else 2.0) * .9
    x = glass(f, .3, decay=12) + .25 * glass(f * 1.5, .3, decay=16)
    x = x + noise(.3) * np.exp(-T(.3) * 200) * .05
    add("AbsoluteZero", f"rep_{i}", x, -26, tail=.06, lp=5500)
# crit: deep frost whomp + freeze crackle + shard shatter cluster + cold air tail (1.3 s)
x = np.zeros(int(SR * 1.35))
place(x, thump(.5, 95, 40, 1.6), 0)
place(x, filt(noise(.45), "low", 900) * np.exp(-T(.45) * 6) * .5, 0)
crack = noise(.5) * (rng.random(int(SR * .5)) > .992) * np.exp(-T(.5) * 5)
place(x, filt(crack, "band", [900, 4000]) * 1.2, .02)
for k in range(9):
    place(x, glass(rng.choice([NOTE["E6"], NOTE["G6"], NOTE["A6"], NOTE["D6"], NOTE["C7"]]) * .95, .7,
                   decay=rng.uniform(6, 10)) * rng.uniform(.35, .7), .3 + .025 * k + rng.random() * .03)
place(x, whoosh(.8, 1800, 500, .25), .4)
add("AbsoluteZero", "crit", x, -16, tail=.3, lp=6500)
# equip: icy wind swirl + crystal chord (A5 E6 A6, glass), 1.1 s
x = np.zeros(int(SR * 1.15))
place(x, whoosh(.7, 2600, 700, .55, q=.25), 0)
for k, n in enumerate(["A5", "E6", "A6"]):
    place(x, glass(NOTE[n], .7, decay=4) * .7, .35 + .04 * k)
add("AbsoluteZero", "equip", x, -18, tail=.3, lp=6500)

# ================================================================ the other paid kits (10 Dec, after the owner's "sure good sound")
def crackle(d, rate, band=(1200, 3200), amp=1.0):  # ember pops: sparse clicks through a band
    t = T(d); x = noise(d) * (rng.random(len(t)) > 1 - rate)
    return filt(x, "band", list(band), 2) * amp

def growl(d, f=28):  # slow AM for fire / rumble
    t = T(d); return 0.6 + 0.4 * np.sin(2 * np.pi * f * t + rng.random() * 6)

def glide(f0, f1, d, amp=1.0, decay=4.0):  # a pure tone gliding f0 -> f1 (zaps, warps, bloops)
    t = T(d); f = f1 + (f0 - f1) * np.exp(-t * 14)
    ph = 2 * np.pi * np.cumsum(f) / SR
    return amp * (np.sin(ph) + .2 * np.sin(2 * ph)) * np.exp(-t * decay) * np.minimum(1, t / .003)

def metal(f, d, decay=6.0):  # coin / gong: inharmonic metal ratios
    return bell(f, d, decay, parts=((1, 1, 1), (2.32, .45, 1.4), (4.25, .2, 2.0), (6.1, .08, 2.8)))

# ---------------------------------------------------------------- INFERNO (fire: embers, roar, sizzle)
for i, n in enumerate(["G4", "C5", "D5"], 1):
    d = .3
    body = filt(noise(d), "low", 1000) * np.exp(-T(d) * 18) * 1.0         # the soft "fwump"
    x = body + crackle(d, .004, amp=.6) + bell(NOTE[n], d, decay=14, bright=.4) * .7
    add("Inferno", f"rep_{i}", x, -26, tail=.06, lp=4500)
x = np.zeros(int(SR * 1.35))
place(x, thump(.45, 110, 45, 1.3), 0)
roar = noise(1.0); env = np.minimum(1, T(1.0) / .04) * np.exp(-T(1.0) * 2.6)
place(x, whoosh(1.0, 350, 2600, 1.0, q=.6) * growl(1.0) * 1.2 + filt(roar, "low", 900) * env * growl(1.0, 22) * .6, 0)
place(x, crackle(1.1, .006, (1500, 4200), .7) * np.exp(-T(1.1) * 1.5), .15)
for k, n in enumerate(["C5", "G5"]):
    place(x, bell(NOTE[n], .8, decay=3.5, bright=.5) * .45, .04 + .03 * k)
add("Inferno", "crit", x, -16, tail=.3, lp=6000)
x = np.zeros(int(SR * 1.15))
place(x, filt(noise(.09), "band", [2000, 5000], 2) * np.exp(-T(.09) * 25) * .9, 0)         # match strike
place(x, whoosh(.8, 250, 1800, .9, q=.6) * growl(.8, 18), .06)                              # flame swell
for k, n in enumerate(["C5", "G5", "C6"]):
    place(x, bell(NOTE[n], .6, decay=3.5, bright=.5) * .5, .45 + .04 * k)
add("Inferno", "equip", x, -18, tail=.3, lp=6000)

# ---------------------------------------------------------------- THUNDER (electric: tick, crack + rumble, charge-up)
for i, n in enumerate(["E5", "G5", "A5"], 1):
    d = .26
    z = glide(NOTE[n] * 2.2, NOTE[n], d, amp=1, decay=22)
    zz = np.sign(z) * np.abs(z) ** .6 * .5                                   # a little buzz, then softened below
    x = z * .6 + filt(zz, "low", 3500) * .5 + noise(d) * np.exp(-T(d) * 300) * .08
    add("Thunder", f"rep_{i}", x, -26, tail=.05, lp=4500)
x = np.zeros(int(SR * 1.5))
place(x, filt(noise(.06), "high", 800, 2) * np.exp(-T(.06) * 60) * .45, 0)                    # the crack (soft: a loud spike caps the sting)
place(x, thump(.4, 130, 45, 1.2), 0)
rum = filt(noise(1.4), "low", 320) * growl(1.4, 7) * np.exp(-T(1.4) * 2.2) * np.minimum(1, T(1.4) / .05)
place(x, rum * 1.6, .03)
place(x, glide(3000, 600, .35, .6, decay=7), .01)                                              # the zap chirp
for k, n in enumerate(["E6", "A5"]):
    place(x, bell(NOTE[n], .6, decay=4, bright=.5) * .3, .08 + .05 * k)
add("Thunder", "crit", x, -16, tail=.35, lp=6500)
x = np.zeros(int(SR * 1.15))
t = T(.75); f = 300 + 900 * (t / .75) ** 2
place(x, np.sin(2 * np.pi * np.cumsum(f) / SR) * (t / .75) * .5 + whoosh(.75, 600, 3600, .5, q=.3), 0)   # charge-up
place(x, filt(noise(.05), "high", 1500, 2) * np.exp(-T(.05) * 70) * .9, .74)                             # spark
for k, n in enumerate(["A5", "E6"]):
    place(x, bell(NOTE[n], .4, decay=5, bright=.5) * .5, .76 + .03 * k)
add("Thunder", "equip", x, -18, tail=.25, lp=6500)

# ---------------------------------------------------------------- GALAXY (cosmic: bloop, reverse shimmer, warp)
for i, n in enumerate(["C6", "D6", "E6"], 1):
    d = .28
    x = glide(NOTE[n] * 1.25, NOTE[n], d, amp=1, decay=11) + .3 * glide(NOTE[n] * 2.5, NOTE[n] * 2, d, amp=1, decay=16)
    add("Galaxy", f"rep_{i}", x, -26, tail=.06, lp=5000)
x = np.zeros(int(SR * 1.5))
cl = np.zeros(int(SR * .6))
for k, n in enumerate(["C6", "E6", "G6", "A6"]):
    place(cl, bell(NOTE[n], .5, decay=4), .02 * k)
place(x, cl[::-1] * .6, 0)                                                   # reverse shimmer sucks IN
place(x, whoosh(.6, 400, 3000, .6, q=.4), .05)
place(x, thump(.4, 100, 45, 1.0), .58)
for k, n in enumerate(["C5", "E5", "G5", "A5", "C6"]):
    place(x, bell(NOTE[n], .85, decay=2.6, bright=.5) * .55, .6 + .025 * k)  # the chord at the hit
add("Galaxy", "crit", x, -16, tail=.35, lp=6500)
x = np.zeros(int(SR * 1.2))
place(x, whoosh(.7, 200, 3000, .6, q=.35), 0)
place(x, glide(260, 1046, .7, .35, decay=1.5), 0)                            # warp glide up
for k in range(6):
    place(x, bell(rng.choice([NOTE["G6"], NOTE["A6"], NOTE["E6"]]), .35, decay=9) * .3, .55 + .07 * k)
add("Galaxy", "equip", x, -18, tail=.3, lp=6500)

# ---------------------------------------------------------------- GOLD (treasure: coin ting, gong + coin shower, chime)
for i, n in enumerate(["D5", "E5", "G5"], 1):
    d = .3
    x = metal(NOTE[n] * 2, d, decay=10) * np.minimum(1, T(d) / .004)          # soft attack (no click)
    add("Gold", f"rep_{i}", x, -26, tail=.06, lp=3600)  # (nothing bright on every rep)
x = np.zeros(int(SR * 1.6))
place(x, thump(.4, 110, 45, 1.0), 0)
place(x, metal(261.6, 1.5, decay=1.6) * 1.0, 0)                               # the gong (C4: phones lose < 250 Hz)
place(x, metal(523.3, 1.2, decay=2.2) * .45, .005)
for k in range(14):
    place(x, metal(rng.choice([NOTE["C6"], NOTE["D6"], NOTE["E6"], NOTE["G6"]]), .3, decay=12) * rng.uniform(.25, .5),
          .15 + rng.random() * .8)                                            # coin shower
add("Gold", "crit", x, -16, tail=.35, lp=6500)
x = np.zeros(int(SR * 1.15))
for k, n in enumerate(["C6", "E6", "G6", "C7"]):
    place(x, metal(NOTE[n], .7, decay=4) * (.6 - .08 * k), .04 + .08 * k)
place(x, whoosh(.5, 1500, 4000, .25, q=.3), .3)
add("Gold", "equip", x, -18, tail=.3, lp=6500)

KITS = ["NorthStar", "AbsoluteZero", "Inferno", "Thunder", "Galaxy", "Gold"]

# ---------------------------------------------------------------- write + previews
def write(name, x):
    w = os.path.join(OUT, name + ".wav")
    sf.write(w, x.astype(np.float32), SR, subtype="PCM_16")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", w, "-c:a", "libvorbis", "-q:a", "6",
                    os.path.join(OUT, name + ".ogg")], check=True)

meter = pyln.Meter(SR, block_size=0.1)
table = []
for name, x in SOUNDS.items():
    write(name, x)
    pad = np.concatenate([x, np.zeros(int(SR * .5))])
    table.append((name, round(len(x) / SR, 2), round(meter.integrated_loudness(pad), 1), round(20 * np.log10(np.max(np.abs(x))), 1)))

# preview: 10 reps every 0.7 s (rep hit), CRITICAL on rep 6, set sting on rep 10; then the same as ANOTHER player
# (x0.25 volume = -12 dB, duller: low-pass 2.5 kHz, like a 3D sound 25 studs away)
for kit in KITS:
    seq = np.zeros(int(SR * 8.5))
    place(seq, SOUNDS[f"{kit}_equip"], 0)
    for r in range(10):
        at = 1.4 + .7 * r
        if r == 5: place(seq, SOUNDS[f"{kit}_crit"], at)
        else: place(seq, SOUNDS[f"{kit}_rep_{r % 3 + 1}"], at)
        if r == 9: place(seq, SOUNDS[f"{kit}_crit"] * .8, at + .05)
    other = filt(seq, "low", 2500, 2) * .25
    full = np.concatenate([seq, np.zeros(int(SR * .6)), other])
    full = full * min(1, 10 ** (-1 / 20) / np.max(np.abs(full)))
    write(f"preview_{kit}", full)

rows = "".join(f"<tr><td>{n}</td><td>{d}</td><td>{l}</td><td>{p}</td><td><audio controls src='{n}.ogg'></audio></td></tr>" for n, d, l, p in table)
prev = "".join(f"<p><b>{k}</b>: equip, 10 reps (CRITICAL on rep 6, set sting on rep 10), then the same from another player<br><audio controls src='preview_{k}.ogg'></audio></p>" for k in KITS)
open(os.path.join(OUT, "listen.html"), "w", encoding="utf-8").write(
    f"<html><body style='font-family:sans-serif'><h2>GYM ARC lift VFX sounds (10 Dec)</h2>{prev}<table border=1 cellpadding=4>"
    f"<tr><th>sound</th><th>s</th><th>LUFS</th><th>peak dB</th><th></th></tr>{rows}</table></body></html>")
json.dump(table, open(os.path.join(OUT, "table.json"), "w"), indent=1)
for r in table: print(*r)
