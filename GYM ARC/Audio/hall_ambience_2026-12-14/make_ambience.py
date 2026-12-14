"""GYM ARC hall ambience (14 Dec 2026): our own sounds, no third-party audio.

    <kokoro venv>/python make_ambience.py <folder with kokoro-v1.0.onnx and voices-v1.0.bin>

Owner: Silver's Gym "sounds make the gym feel alive", but NO screaming. So: a murmur bed made from many calm
Kokoro-82M voices (Apache 2.0) blurred into one room, quiet spotter chatter, and synthesised gym foley
(plate clanks, dumbbell racking, barbell drops on rubber, cable-stack clinks). Writes out/*.ogg + listen.html.
"""
import sys
from pathlib import Path

import numpy as np
import pyloudnorm as pyln
import soundfile as sf
from scipy.signal import butter, sosfilt, fftconvolve

SR = 44100
HERE = Path(__file__).parent
OUT = HERE / "out"
OUT.mkdir(exist_ok=True)
rng = np.random.default_rng(1214)


def filt(x, kind, f, o=4):
    return sosfilt(butter(o, f, kind, fs=SR, output="sos"), x)


def ir(rt, pre=0.012, bright=3500):
    """Small synthetic room: early taps + exponentially decaying noise tail."""
    n = int(SR * rt * 1.2)
    t = np.arange(n) / SR
    tail = filt(rng.standard_normal(n), "low", bright) * np.exp(-6.9 * t / rt)
    tail[: int(SR * pre)] = 0
    for d, g in [(0.007, 0.5), (0.013, 0.35), (0.021, 0.25), (0.029, 0.2)]:
        tail[int(SR * d)] += g * 40
    tail[0] = 60
    return tail / np.max(np.abs(tail))


def room(x, rt, wet, bright=3500):
    y = fftconvolve(x, ir(rt, bright=bright))[: len(x) + int(SR * rt)]
    dry = np.pad(x, (0, len(y) - len(x)))
    y = y / (np.max(np.abs(y)) + 1e-9) * np.max(np.abs(x))
    return dry * (1 - wet) + y * wet


def finish(x, lufs, fade_out=0.05):
    x = filt(x, "high", 40, 2)
    nz = np.flatnonzero(np.abs(x) > 1e-4 * np.max(np.abs(x)))
    if len(nz):
        x = x[max(0, nz[0] - 20): nz[-1] + 1]
    fi = int(SR * 0.004)
    x[:fi] *= np.linspace(0, 1, fi)
    fo = int(SR * fade_out)
    x[-fo:] *= np.linspace(1, 0, fo)
    m = pyln.Meter(SR, block_size=min(0.4, len(x) / SR * 0.9))
    x = x * 10 ** ((lufs - m.integrated_loudness(x)) / 20)
    pk = np.max(np.abs(x))
    return x * (0.89 / pk) if pk > 0.89 else x


def metal(f0, ratios, decays, amps, length, jitter=0.01):
    n = int(SR * length)
    t = np.arange(n) / SR
    y = np.zeros(n)
    for r, d, a in zip(ratios, decays, amps):
        f = f0 * r * (1 + rng.uniform(-jitter, jitter))
        y += a * np.sin(2 * np.pi * f * t + rng.uniform(0, 6.28)) * np.exp(-t / d)
    return y


def hit_noise(length, lo, hi, tau):
    n = int(SR * length)
    t = np.arange(n) / SR
    return filt(rng.standard_normal(n), "band", [lo, hi]) * np.exp(-t / tau)


def thud(f_start, f_end, tau, length):
    n = int(SR * length)
    t = np.arange(n) / SR
    f = f_end + (f_start - f_end) * np.exp(-t / 0.03)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / tau)


def place(dst, src, at, gain=1.0):
    i = int(SR * at)
    k = min(len(src), len(dst) - i)
    if k > 0:
        dst[i: i + k] += src[:k] * gain


PLATE = ([1, 2.32, 4.25, 6.63, 9.38], [0.35, 0.22, 0.12, 0.07, 0.04], [1, 0.6, 0.45, 0.3, 0.15])
BAR = ([1, 2.76, 5.40, 8.93], [0.5, 0.25, 0.12, 0.06], [1, 0.5, 0.3, 0.15])
DULL = ([1, 1.59, 2.14, 2.65], [0.06, 0.04, 0.03, 0.02], [1, 0.6, 0.4, 0.25])


def plate_clank(v):
    """Two iron plates knocking together while being loaded: 2-3 quick metallic hits."""
    y = np.zeros(int(SR * 1.6))
    f0 = [520, 610, 450, 700, 560][v]
    hits = [(0.0, 1.0), (rng.uniform(0.05, 0.09), 0.55)] + ([(rng.uniform(0.16, 0.24), 0.3)] if v % 2 == 0 else [])
    for at, g in hits:
        s = metal(f0 * rng.uniform(0.95, 1.05), *PLATE, 1.2) + hit_noise(1.2, 1500, 7000, 0.006) * 0.8
        place(y, s, at, g)
    return finish(room(y, 0.9, 0.35), -20)


def dumbbell_rack(v):
    """A dumbbell set back in the rack: rubber-head thud + steel cradle clack + small settle."""
    y = np.zeros(int(SR * 1.2))
    place(y, thud(150, 85, 0.05, 0.4), 0, 0.9)
    place(y, hit_noise(0.3, 300, 1800, 0.02), 0, 0.5)
    place(y, metal([1350, 1600, 1180, 1480][v], *DULL, 0.4) * 0.8 + hit_noise(0.4, 2000, 8000, 0.004) * 0.4, 0.004, 0.8)
    place(y, metal([1350, 1600, 1180, 1480][v] * 1.07, *DULL, 0.3) * 0.35, rng.uniform(0.07, 0.12), 1)
    return finish(room(y, 0.8, 0.3), -21)


def barbell_drop(v):
    """A loaded barbell set down on rubber flooring: deep thud, two small bounces, the bar sleeves ringing."""
    y = np.zeros(int(SR * 2.2))
    f = [62, 70, 56, 66][v]
    for at, g in [(0, 1.0), (0.16 + 0.02 * v, 0.28), (0.29 + 0.03 * v, 0.1)]:
        place(y, thud(f * 2.2, f, 0.12, 0.8), at, g)
        place(y, filt(hit_noise(0.5, 60, 900, 0.03), "low", 700), at, 0.6 * g)
        place(y, metal(380 + 30 * v, *BAR, 1.6) * 0.18 + np.pad(metal(980 + 40 * v, *PLATE, 1.0) * 0.1, (0, int(SR * 0.6))), at + 0.003, g)
    for k in range(4):
        place(y, metal(2400 + 300 * k, *DULL, 0.2) * 0.12, 0.05 + 0.04 * k + rng.uniform(0, 0.02))
    return finish(room(y, 1.2, 0.35, bright=2500), -19, fade_out=0.3)


def cable_stack(v):
    """A pin-loaded weight stack lowered: pulley whir, then the plates settling clink-clink-thunk."""
    y = np.zeros(int(SR * 1.5))
    n = int(SR * 0.45)
    t = np.arange(n) / SR
    whir = filt(rng.standard_normal(n), "band", [700, 2600]) * np.sin(np.pi * t / 0.45) ** 2 * 0.12
    place(y, whir, 0)
    base = [820, 900, 760, 980][v]
    for k, at in enumerate([0.42, 0.47 + 0.01 * v, 0.53 + 0.015 * v][: 2 + v % 2]):
        place(y, metal(base * (1 + 0.04 * k), *DULL, 0.3) + hit_noise(0.3, 1500, 6000, 0.003) * 0.4, at, 1 - 0.25 * k)
    place(y, thud(200, 110, 0.04, 0.3), 0.42, 0.5)
    return finish(room(y, 0.8, 0.3), -22)


def kokoro_lines(models):
    from kokoro_onnx import Kokoro
    from pedalboard import Pedalboard, PitchShift

    return Kokoro(str(models / "kokoro-v1.0.onnx"), str(models / "voices-v1.0.bin")), Pedalboard, PitchShift


# Spotter / gym-floor chatter: calm, friendly, never shouted (owner: no screaming)
CHATTER = [
    ("Let's go.", "am_adam", -2), ("One more.", "am_eric", -1), ("Nice set, bro.", "am_liam", 0),
    ("You got it.", "am_michael", -1), ("That's all you, man.", "am_puck", 0), ("Easy, nice and easy.", "bm_daniel", -2),
    ("Good rep.", "af_kore", 0), ("Two more, come on.", "am_onyx", -2), ("That moved clean.", "bm_george", -1),
    ("Can I work in?", "af_sarah", 0), ("How many sets left?", "am_echo", -1), ("Spot me real quick?", "am_fenrir", -1),
]
# Murmur bed: ordinary gym small talk, blurred into a room (words never readable)
BABBLE = [
    "So what are you hitting today, legs or back?", "I switched my split last week, feels way better.",
    "Did you see the new racks over there?", "Yeah I'm on my third set, give me two minutes.",
    "Honestly the coffee here is pretty good.", "I think I tweaked my shoulder a bit, going light today.",
    "We should train together on Friday.", "That machine by the window is always busy.",
    "How long have you been coming here?", "My cousin just started lifting, he loves it.",
    "I'm trying to eat more protein but it's hard.", "Let me grab my water and I'll be right back.",
    "Is this bench free?", "Okay, last one and then cardio.", "He's been training for like ten years.",
    "I'm so tired today but I came anyway.", "Wait, how much is on the bar?", "Nice, you're getting strong.",
    "The music is good tonight.", "Do you want to split the plates?",
]
VOICES = ["am_adam", "am_eric", "am_liam", "am_michael", "am_puck", "am_onyx", "am_echo", "bm_daniel",
          "bm_george", "bm_lewis", "af_kore", "af_sarah", "af_nicole", "bf_emma", "af_river", "am_fenrir"]


def tts(k, PB, PS, text, voice, semis, speed):
    y, sr = k.create(text, voice=voice, speed=speed, lang="en-gb" if voice[0] == "b" else "en-us")
    y = y.astype(np.float32)
    if semis:
        y = PB([PS(semitones=semis)])(y, sr)
    if sr != SR:
        from scipy.signal import resample_poly
        y = resample_poly(y, SR, sr)
    return y.astype(np.float64)


def chatter(k, PB, PS):
    outs = []
    for i, (text, voice, semis) in enumerate(CHATTER):
        y = tts(k, PB, PS, text, voice, semis, 1.0)
        y = filt(filt(y, "high", 180), "low", 4200)
        outs.append(finish(room(y, 1.0, 0.4, bright=3000), -24, fade_out=0.15))
    return outs


def murmur_bed(k, PB, PS, length=48.0, streams=11):
    """Many quiet conversations overlapped, low-passed so no word reads, wrapped so the loop is seamless."""
    n = int(SR * length)
    bed = np.zeros(n)
    clips = []
    for i, text in enumerate(BABBLE * 2):
        v = VOICES[i % len(VOICES)]
        clips.append(tts(k, PB, PS, text, v, int(rng.integers(-3, 2)), float(rng.uniform(0.9, 1.08))))
    for s in range(streams):
        at = rng.uniform(0, 3)
        g = rng.uniform(0.35, 1.0)
        while at < length:
            c = clips[int(rng.integers(len(clips)))] * g * rng.uniform(0.7, 1.0)
            i = int(SR * at)
            idx = (np.arange(len(c)) + i) % n
            np.add.at(bed, idx, c)
            at += len(c) / SR + rng.uniform(0.4, 2.5)
    bed = filt(filt(bed, "low", 1300), "high", 150)
    # HVAC air + faint light hum (room tone), seamless by construction (noise is stationary; tone period divides)
    t = np.arange(n) / SR
    air = filt(rng.standard_normal(n), "low", 900) * 0.05 + filt(rng.standard_normal(n), "band", [2000, 6000]) * 0.006
    hum = (np.sin(2 * np.pi * 120 * t) * 0.004 + np.sin(2 * np.pi * 240 * t) * 0.002)
    wet = fftconvolve(np.concatenate([bed, bed]), ir(1.4, bright=1800))[n: 2 * n]  # circular reverb tail
    wet = wet / (np.max(np.abs(wet)) + 1e-9) * np.max(np.abs(bed))
    y = bed * 0.45 + wet * 0.55
    y = y / np.max(np.abs(y)) * 0.5 + air + hum
    m = pyln.Meter(SR)
    y = y * 10 ** ((-27 - m.integrated_loudness(y)) / 20)
    return y


if __name__ == "__main__":
    files = {}
    for v in range(5):
        files[f"AmbPlateClank_{v + 1}"] = plate_clank(v)
    for v in range(4):
        files[f"AmbDumbbellRack_{v + 1}"] = dumbbell_rack(v)
        files[f"AmbBarbellDrop_{v + 1}"] = barbell_drop(v)
        files[f"AmbCableStack_{v + 1}"] = cable_stack(v)
    if sys.argv[1:]:
        k, PB, PS = kokoro_lines(Path(sys.argv[1]))
        for i, y in enumerate(chatter(k, PB, PS)):
            files[f"AmbChatter_{i + 1}"] = y
        files["AmbHallBed"] = murmur_bed(k, PB, PS)
    rows = []
    for name, y in files.items():
        with sf.SoundFile(OUT / f"{name}.ogg", "w", SR, 1, format="OGG", subtype="VORBIS") as fh:
            for i in range(0, len(y), SR // 2):  # (libsndfile's Vorbis writer crashes on one long write)
                fh.write(y[i: i + SR // 2].astype(np.float32))
        m = pyln.Meter(SR, block_size=min(0.4, len(y) / SR * 0.9))
        rows.append(f"<tr><td>{name}</td><td>{len(y) / SR:.2f} s</td><td>{m.integrated_loudness(y):.1f}</td>"
                    f"<td>{20 * np.log10(np.max(np.abs(y))):.1f}</td><td><audio controls src='out/{name}.ogg'></audio></td></tr>")
        print(name, f"{len(y) / SR:.2f}s")
    (HERE / "listen.html").write_text("<meta charset=utf-8><h2>GYM ARC hall ambience 14 Dec</h2><table border=1 cellpadding=4>"
                                      "<tr><th>sound</th><th>length</th><th>LUFS</th><th>peak dBFS</th><th></th></tr>"
                                      + "".join(rows) + "</table>", encoding="utf-8")
