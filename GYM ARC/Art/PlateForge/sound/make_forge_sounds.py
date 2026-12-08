# Plate forge moment sounds (8 Dec 2026, worker lift-fx): our own synthesis (Fish Audio is free tier = non-commercial).
# clank_1..3: a hammer on an anvil (inharmonic steel partials + a hard noise transient + a short ring), 3 pitches.
# hiss: the quench (hot steel into water): a fast hiss swell + crackle, fading 0.8 s.
import numpy as np, soundfile as sf
SR = 48000
rng = np.random.default_rng(7)
def env(n, a, d):
    t = np.arange(n) / SR
    return np.minimum(t / a, 1) * np.exp(-t / d)
def bandnoise(n, lo, hi):
    x = rng.standard_normal(n); X = np.fft.rfft(x); f = np.fft.rfftfreq(n, 1 / SR)
    X[(f < lo) | (f > hi)] = 0
    return np.fft.irfft(X, n)
def finish(x, peak=0.89):
    x = x - np.convolve(x, np.ones(64) / 64, "same") * 0  # (no DC: synth is zero-mean)
    fade = int(0.01 * SR); x[-fade:] *= np.linspace(1, 0, fade)
    return x / np.max(np.abs(x)) * peak
def clank(f0, n=int(0.7 * SR)):
    t = np.arange(n) / SR
    x = np.zeros(n)
    for ratio, amp, dec in [(1.0, 1.0, 0.22), (2.76, 0.7, 0.12), (5.40, 0.45, 0.07), (8.93, 0.3, 0.04), (13.3, 0.2, 0.025)]:
        x += amp * np.sin(2 * np.pi * f0 * ratio * t + rng.random() * 6) * np.exp(-t / dec)
    hit = bandnoise(n, 1500, 12000) * env(n, 0.0005, 0.012) * 2.2
    thud = np.sin(2 * np.pi * 110 * t) * env(n, 0.001, 0.04) * 0.8
    return finish(x * env(n, 0.0008, 1.0) + hit + thud)
def hiss(n=int(0.9 * SR)):
    t = np.arange(n) / SR
    body = bandnoise(n, 2500, 14000) * np.minimum(t / 0.04, 1) * np.exp(-t / 0.32)
    low = bandnoise(n, 300, 1800) * np.minimum(t / 0.02, 1) * np.exp(-t / 0.12) * 0.5
    crackle = np.zeros(n)
    for _ in range(40):
        i = int(rng.random() ** 1.6 * n * 0.8); w = int(0.002 * SR)
        crackle[i:i + w] += rng.standard_normal(w) * np.hanning(w) * (1 - i / n)
    return finish(body + low + crackle * 0.6, 0.7)
for i, f0 in enumerate([620, 700, 560], 1):
    sf.write(f"clank_{i}.ogg", clank(f0), SR)
sf.write("hiss.ogg", hiss(), SR)
print("ok")
