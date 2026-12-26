"""The hand games' own sounds, made in code: python tools/guns/sounds/hand_sounds.py  -> imports/gun_kit/Hand*.ogg"""
import os, subprocess
import numpy as np
from scipy.signal import butter, sosfilt
from scipy.io import wavfile
SR = 44100; OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'imports', 'gun_kit'); rng = np.random.default_rng(27)
T = lambda s: np.arange(int(s * SR)) / SR
band = lambda x, lo, hi: sosfilt(butter(2, [lo, hi], 'band', fs=SR, output='sos'), x)
dec = lambda t, tau, a=.0006: np.exp(-t / tau) * np.minimum(1, t / a)
noise = lambda t: rng.standard_normal(len(t))
ring = lambda t, F, tau: sum(np.sin(2 * np.pi * f * t + f) * a * np.exp(-t / (tau * b)) for f, a, b in F) * np.minimum(1, t / .0006)
sweep = lambda t, f0, f1, tau, drop: np.sin(2 * np.pi * np.cumsum(f1 + (f0 - f1) * np.exp(-t / drop)) / SR) * dec(t, tau, .0015)
def at(x, y, s): n = int(s * SR); m = min(len(y), len(x) - n); x[n:n + m] += y[:m]; return x
def snap():      # a note pulled out of the air: a swish that ends in a snap
    t = T(.16); u = T(.05); x = .5 * band(noise(t), 1800, 7500) * np.sin(np.pi * np.minimum(1, t / .05)) ** 2; at(x, 1.3 * band(noise(u), 1200, 9000) * dec(u, .006) + .7 * sweep(u, 900, 300, .012, .006), .045); return np.tanh(1.6 * x)
def tick(): t = T(.06); return .6 * ring(t, ((2350, 1, 1), (3870, .7, .7), (6100, .4, .4)), .006) + .35 * band(noise(t), 1500, 6000) * dec(t, .003) + .5 * sweep(t, 420, 210, .008, .004)
def clunk():     # a thick bolt slides home
    t = T(.55); x = .22 * band(noise(t), 300, 2200) * np.sin(np.pi * np.minimum(1, t / .07)) ** 2; u = T(.45); at(x, 1.2 * sweep(u, 170, 62, .09, .02) + .5 * ring(u, ((311, 1, 1), (497, .8, .8), (842, .5, .6), (1390, .35, .4)), .08) + .5 * band(noise(u), 400, 3500) * dec(u, .012), .07); return np.tanh(1.5 * x)
def thud(): t = T(.2); return np.tanh(1.5 * (1.0 * sweep(t, 230, 85, .035, .012) + .5 * band(noise(t), 500, 3200) * dec(t, .022, .002) + .25 * band(noise(t), 3000, 8000) * dec(t, .01)))
def cut():       # the wheel on the glass, a loop
    t = T(1.0); n = np.fft.rfft(noise(t)); f = np.fft.rfftfreq(len(t), 1 / SR); shape = np.exp(-((f - 4300) / 1500) ** 2) + .5 * np.exp(-((f - 2350) / 130) ** 2) + .16 * np.exp(-((f - 7600) / 1800) ** 2); x = np.fft.irfft(n * shape, len(t)); x /= np.abs(x).max()
    return x * (.72 + .28 * np.sin(2 * np.pi * 23 * t) * np.sin(2 * np.pi * 3 * t)) + .1 * np.sin(2 * np.pi * 2350 * t + 1.2 * np.sin(2 * np.pi * 7 * t))
def crack():
    t = T(.6); x = 1.0 * band(noise(t), 1500, 9000) * dec(t, .02) + .5 * sweep(t, 500, 160, .03, .01)
    for i in range(16): s = .015 + .32 * rng.random() ** 1.7; u = T(.12); f = rng.uniform(2200, 7800); at(x, rng.uniform(.12, .5) * (1 - s) * (ring(u, ((f, 1, 1), (f * 1.52, .6, .7)), rng.uniform(.012, .04)) + .5 * band(noise(u), 3000, 10000) * dec(u, .003)), s)
    return np.tanh(1.3 * x)
def pop(): t = T(.6); x = 1.1 * sweep(t, 260, 720, .03, .02); u = T(.52); at(x, .42 * ring(u, ((1568, 1, 1), (2349, .8, .9), (3136, .55, .7), (4699, .25, .5)), .16), .05); return np.tanh(1.2 * x)
def beep(): t = T(.24); g = ((t < .07) | ((t > .12) & (t < .19))) * 1.0; g = np.convolve(g, np.ones(180) / 180, 'same'); return (np.sin(2 * np.pi * 1480 * t) + .3 * np.sin(2 * np.pi * 2960 * t)) * g
for name, f, peak in (('Snap', snap, .8), ('Tick', tick, .5), ('Clunk', clunk, .9), ('Thud', thud, .8), ('Cut', cut, .5), ('Crack', crack, .85), ('Pop', pop, .75), ('Beep', beep, .5)):
    x = f(); x = x - x.mean()
    if name != 'Cut': n = int(.012 * SR); x[-n:] *= np.linspace(1, 0, n)
    x = x / np.abs(x).max() * peak; w = os.path.join(OUT, 'Hand' + name + '.wav'); wavfile.write(w, SR, (x * 32767).astype(np.int16)); subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', w, '-c:a', 'libvorbis', '-q:a', '5', w[:-3] + 'ogg'], check=True); os.remove(w)
    S = np.abs(np.fft.rfft(x)); q = np.fft.rfftfreq(len(x), 1 / SR); print('%-6s %.2f s  rms %.3f  middle of the spectrum %4.0f Hz' % (name, len(x) / SR, np.sqrt((x ** 2).mean()), (S * q).sum() / S.sum()))
