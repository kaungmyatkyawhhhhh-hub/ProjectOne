"""The robbery's big moments, made in code: python tools/guns/sounds/rob_sounds.py  -> imports/gun_kit/Rob*.ogg
(owner, 26 Dec: "Also remember that sound is a crucial part of games too"): start, alarm, bag full, away, caught."""
import os, sys
sys.argv = ['x']; D = os.path.dirname(os.path.abspath(__file__)); src = open(os.path.join(D, 'hand_sounds.py'), encoding='utf8').read(); exec(compile(src[:src.index('for name, f, peak in')].replace('__file__', repr(os.path.join(D, 'hand_sounds.py'))), 'hand_sounds', 'exec'))
rng = np.random.default_rng(31)
def zipper(long, f0, f1):        # little teeth, faster and faster, under a cloth hiss
    t = T(long); x = .16 * band(noise(t), 2500, 8000) * np.sin(np.pi * t / long) ** .7; s = 0.
    while s < long - .03:
        k = s / long; f = f0 + (f1 - f0) * k; u = T(.018); at(x, (.5 + .5 * rng.random()) * (.6 * ring(u, ((f, 1, 1), (f * 1.9, .5, .7)), .0035) + .5 * band(noise(u), 2000, 9000) * dec(u, .0025)), s); s += .013 - .006 * k
    return x
def beat(f=62): t = T(.4); return 1.1 * sweep(t, f * 2.4, f, .1, .02) + .18 * band(noise(t), 120, 900) * dec(t, .03)
def start():     # the bag opens, one heartbeat, one more
    x = np.zeros(int(1.05 * SR)); at(x, .75 * zipper(.42, 1500, 2700), 0); at(x, .95 * beat(), .4); at(x, .7 * beat(56), .62); return np.tanh(1.3 * x)
def full():      # it closes and lands on the shoulder
    x = np.zeros(int(.95 * SR)); at(x, .8 * zipper(.34, 2600, 1300), 0); u = T(.5); at(x, 1.2 * sweep(u, 190, 70, .08, .02) + .45 * band(noise(u), 300, 2600) * dec(u, .05, .004), .36); at(x, .3 * ring(T(.4), ((880, 1, 1), (1320, .8, .9)), .12), .42); return np.tanh(1.3 * x)
def alarm():     # a cash machine cries: two harsh tones, a loop of a second
    t = T(1.0); f = np.where((t * 4) % 1 < .5, 2090, 1640); p = 2 * np.pi * np.cumsum(f) / SR; g = np.convolve(((t * 4) % .5 < .46) * 1., np.ones(200) / 200, 'same'); return np.tanh(2.2 * (np.sin(p) + .35 * np.sin(2 * p) + .25 * np.sin(3 * p))) * g
def pluck(f, tau=.3): t = T(1.1); return ring(t, ((f, 1, 1), (2 * f, .5, .7), (3 * f, .28, .5), (4.02 * f, .12, .4)), tau) + .1 * band(noise(t), 1500, 6000) * dec(t, .01)
def away():      # out: a low hit, then three steps up on a bright string (the notes of a Burmese harp's scale: 1 3 5 8)
    x = np.zeros(int(1.6 * SR)); at(x, beat(55), 0); [at(x, a * pluck(f, .34), s) for f, a, s in ((392, .5, .05), (493.9, .5, .16), (587.3, .55, .27), (784, .7, .38), (1174.7, .25, .4))]; return np.tanh(1.2 * x)
def caught():    # the cuffs' ratchet, twice, and a door falls shut
    x = np.zeros(int(1.5 * SR))
    for s0 in (0, .3):
        for i in range(7): u = T(.03); f = 2600 + 160 * i; at(x, .55 * ring(u, ((f, 1, 1), (f * 1.47, .7, .8), (f * 2.2, .4, .6)), .005) + .3 * band(noise(u), 2500, 9000) * dec(u, .003), s0 + i * .017)
        at(x, .7 * tick(), s0 + .13)
    u = T(.85); at(x, 1.2 * sweep(u, 120, 44, .2, .03) + .35 * ring(u, ((174, 1, 1), (233, .8, 1), (311, .6, .8)), .22) + .4 * band(noise(u), 200, 1800) * dec(u, .03), .62); return np.tanh(1.4 * x)
for name, f, peak in (('Start', start, .8), ('Full', full, .8), ('Alarm', alarm, .5), ('Away', away, .8), ('Caught', caught, .85)):
    x = f(); x = x - x.mean()
    if name != 'Alarm': n = int(.02 * SR); x[-n:] *= np.linspace(1, 0, n)
    x = x / np.abs(x).max() * peak; w = os.path.join(OUT, 'Rob' + name + '.wav'); wavfile.write(w, SR, (x * 32767).astype(np.int16)); subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', w, '-c:a', 'libvorbis', '-q:a', '5', w[:-3] + 'ogg'], check=True); os.remove(w)
    S = np.abs(np.fft.rfft(x)); q = np.fft.rfftfreq(len(x), 1 / SR); print('%-6s %.2f s  rms %.3f  peak %.2f  middle of the spectrum %4.0f Hz' % (name, len(x) / SR, np.sqrt((x ** 2).mean()), np.abs(x).max(), (S * q).sum() / S.sum()))
