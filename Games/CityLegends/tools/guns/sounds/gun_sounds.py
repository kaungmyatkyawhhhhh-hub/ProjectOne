"""The guns' own sounds, made in code (nothing taken from other games): python tools/guns/sounds/gun_sounds.py
Writes GunLight / GunHeavy / GunReload .ogg to imports/gun_kit and prints their loudness. Toy-like: a short thump and a snap, no echo of war."""
import os, subprocess
import numpy as np
from scipy.signal import butter, sosfilt
from scipy.io import wavfile
SR = 44100; OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'imports', 'gun_kit'); rng = np.random.default_rng(26)
T = lambda s: np.arange(int(s * SR)) / SR
band = lambda x, lo, hi: sosfilt(butter(2, [lo, hi], 'band', fs=SR, output='sos'), x)
dec = lambda t, tau, a=.0008: np.exp(-t / tau) * np.minimum(1, t / a)
noise = lambda t: rng.standard_normal(len(t))
def thump(t, f0, f1, tau, drop): return np.sin(2 * np.pi * np.cumsum(f1 + (f0 - f1) * np.exp(-t / drop)) / SR) * dec(t, tau, .002)
def room(x, t, taps, k):      # a few soft early echoes from the street's walls
    y = x.copy()
    for d, g in taps: n = int(d * SR); y[n:] += band(x, 200, 2600)[:-n] * g * k
    return y
def light():
    t = T(.34); x = 1.0 * thump(t, 330, 95, .045, .018) + .55 * band(noise(t), 1100, 6500) * dec(t, .016) + .35 * band(noise(t), 350, 1500) * dec(t, .035)
    return room(np.tanh(1.7 * x), t, ((.031, .5), (.052, .33), (.083, .2)), .55)
def heavy():
    t = T(.75); x = 1.25 * thump(t, 210, 48, .12, .03) + .7 * band(noise(t), 250, 2400) * dec(t, .055, .0015) + .3 * band(noise(t), 2200, 7000) * dec(t, .014)
    x += .16 * sum(np.sin(2 * np.pi * f * t) * a for f, a in ((612, 1), (927, .6), (1480, .3))) * dec(t, .09, .003)      # the brass funnel rings a little
    return room(np.tanh(1.9 * x), t, ((.043, .55), (.071, .42), (.118, .3), (.171, .18)), .6)
def reload():
    t = T(.5); x = np.zeros_like(t)
    def click(at, g, F, tau):
        n = int(at * SR); u = t[:len(t) - n]; x[n:] += g * (sum(np.sin(2 * np.pi * f * u + f) * a for f, a in F) * dec(u, tau) + .5 * band(noise(u), 1500, 8000) * dec(u, .004))
    click(.02, .55, ((1750, 1), (2620, .6), (4100, .35)), .012); n = int(.11 * SR); u = t[:int(.12 * SR)]; x[n:n + len(u)] += .11 * band(noise(u), 1800, 6000) * np.sin(np.pi * u / .12) ** 2
    click(.27, .9, ((980, 1), (1530, .8), (2850, .45)), .02); click(.285, .35, ((2100, 1), (3300, .5)), .01); return np.tanh(1.2 * x)
for name, x, peak in (('GunLight', light(), .8), ('GunHeavy', heavy(), .92), ('GunReload', reload(), .6)):
    x = x - x.mean(); n = int(.03 * SR); x[-n:] *= np.linspace(1, 0, n); x = x / np.abs(x).max() * peak
    w = os.path.join(OUT, name + '.wav'); wavfile.write(w, SR, (x * 32767).astype(np.int16)); subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', w, '-c:a', 'libvorbis', '-q:a', '5', w[:-3] + 'ogg'], check=True); os.remove(w)
    S = np.abs(np.fft.rfft(x)); f = np.fft.rfftfreq(len(x), 1 / SR); print('%-10s %.2f s  rms %.3f  middle of the spectrum %4.0f Hz' % (name, len(x) / SR, np.sqrt((x ** 2).mean()), (S * f).sum() / S.sum()))
