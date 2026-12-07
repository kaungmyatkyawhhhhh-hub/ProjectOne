# ABSOLUTE ZERO rep "tink" (8 Dec 2026, worker lift-fx): our own crystal tink, synthesised (no samples). A struck ice/glass
# chime: inharmonic partials with fast exponential decays, a tiny noise click on the attack, short stereo-safe mono.
# tink.wav (rep, ~0.45 s) and shatter.wav (CRITICAL shatter: a cluster of 7 tinks + a soft crackle, ~0.9 s).
import numpy as np, wave
SR = 44100
rng = np.random.default_rng(3)

def chime(f0, dur, amp=1.0, decay=7.0):
    t = np.arange(int(SR * dur)) / SR
    parts = [(1.0, 1.0, 1.0), (2.76, 0.5, 1.6), (5.40, 0.28, 2.3), (8.93, 0.14, 3.2)]  # free-bar ratios
    s = np.zeros_like(t)
    for r, a, dk in parts:
        f = f0 * r * (1 + rng.normal(0, 0.002))
        s += a * np.sin(2 * np.pi * f * t + rng.random() * 6.28) * np.exp(-t * decay * dk)
    click = rng.normal(0, 1, len(t)) * np.exp(-t * 900) * 0.25
    env = np.minimum(1, t / 0.0015)
    return (s + click) * env * amp

def save(x, name):
    x = x / np.max(np.abs(x)) * 0.85
    fade = np.minimum(1, (len(x) - np.arange(len(x))) / (SR * 0.02))
    x = (x * fade * 32767).astype(np.int16)
    with wave.open(name, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(x.tobytes())

tink = chime(2350, 0.45, decay=6.5) + 0.35 * np.pad(chime(3520, 0.45, decay=8), (int(SR * 0.012), 0))[: int(SR * 0.45)]
save(tink, "tink.wav")
n = int(SR * 0.9)
sh = np.zeros(n)
for i in range(7):
    off = int(SR * (0.02 * i + rng.random() * 0.03))
    c = chime(rng.uniform(1900, 4200), 0.6, amp=rng.uniform(0.5, 1), decay=rng.uniform(6, 10))
    sh[off:off + len(c)] += c[: n - off]
t = np.arange(n) / SR
crackle = rng.normal(0, 1, n) * (rng.random(n) > 0.985) * np.exp(-t * 6) * 0.6
save(sh + crackle, "shatter.wav")
print("ok")
