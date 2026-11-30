"""Trainer cutscene voices: raw Fish Audio takes -> trimmed, even, slot-sized OGG files.

    python process_voices.py            raw/*.mp3|wav -> out/*.ogg + out/table.md
    python process_voices.py --selftest

Raw file names: <TrainerId>_<slot>_<take>.mp3  (e.g. MoneyCoach_a_1.mp3). Slot a = hero shot, b = close-up.
A take that is longer than its slot is NOT cut (that would clip the last word): it is marked RETAKE.
Per trainer and slot the longest take that fits is kept as out/<TrainerId>_<slot>.ogg.
"""
import sys
from pathlib import Path

import numpy as np
import soundfile as sf
from scipy.signal import butter, resample_poly, sosfiltfilt

HERE = Path(__file__).parent
SR = 44100
SLOT_MAX = {"a": 1.2, "b": 1.0}   # seconds (RollCinematic: a at 1.65 s, cut at 3.00; b at 3.00, flash at 4.15)
TARGET_RMS_DB = -18.0             # loudness of the spoken part (all lines the same)
PEAK_DB = -1.0
SILENCE_DB = -40.0                # below the take's peak = silence


def process(x: np.ndarray, sr: int) -> np.ndarray:
    if x.ndim > 1:
        x = x.mean(axis=1)
    if sr != SR:
        x = resample_poly(x, SR, sr)
    # a high-pass, not `x - mean`: a take with a DC offset in the speech put that offset into the silence and nothing got trimmed
    x = sosfiltfilt(butter(2, 60, "hp", fs=SR, output="sos"), x)
    # trim: first and last 10 ms window above the silence line, keep 5 ms before and 40 ms after
    win = int(0.010 * SR)
    n = len(x) // win
    level = np.sqrt((x[: n * win].reshape(n, win) ** 2).mean(axis=1))
    loud = np.nonzero(level > np.abs(x).max() * 10 ** (SILENCE_DB / 20))[0]
    start = max(0, loud[0] * win - int(0.005 * SR))
    end = min(len(x), (loud[-1] + 1) * win + int(0.040 * SR))
    x = x[start:end].copy()
    # even loudness. shortcut: plain RMS, not LUFS (pyloudnorm needs 0.4 s; many lines are shorter). Upgrade if lines get long.
    x *= 10 ** (TARGET_RMS_DB / 20) / np.sqrt((x ** 2).mean())
    peak = np.abs(x).max()
    if peak > 10 ** (PEAK_DB / 20):
        x = np.tanh(x / peak * 1.5) / np.tanh(1.5) * 10 ** (PEAK_DB / 20)  # soft limit, never a hard clip
    fi, fo = int(0.005 * SR), int(0.030 * SR)
    x[:fi] *= np.linspace(0, 1, fi)
    x[-fo:] *= np.linspace(1, 0, fo)
    return x


def main():
    out = HERE / "out"
    out.mkdir(exist_ok=True)
    best, rows = {}, []
    for f in sorted((HERE / "raw").glob("*.*")):
        trainer, slot, take = f.stem.rsplit("_", 2)
        x, sr = sf.read(f)
        y = process(x, sr)
        length = len(y) / SR
        fits = length <= SLOT_MAX[slot]
        rows.append(f"| {trainer} | {slot} | {take} | {length:.2f} | {'ok' if fits else 'RETAKE (too long)'} |")
        key = (trainer, slot)
        if fits and (key not in best or length > best[key][0]):
            best[key] = (length, y, take)
    for (trainer, slot), (length, y, take) in best.items():
        sf.write(out / f"{trainer}_{slot}.ogg", y, SR, format="OGG", subtype="VORBIS")
    table = ["| Trainer | Slot | Take | Length s | Fits |", "|---|---|---|---|---|", *rows, "",
             "Kept: " + ", ".join(f"{t}_{s} (take {v[2]}, {v[0]:.2f} s)" for (t, s), v in sorted(best.items()))]
    (out / "table.md").write_text("\n".join(table), encoding="utf-8")
    print("\n".join(table))


def selftest():
    t = np.arange(int(0.9 * SR)) / SR
    word = 0.05 * np.sin(2 * np.pi * 220 * t) * (0.6 + 0.4 * np.sin(2 * np.pi * 3 * t)) + 0.02  # (+ a DC offset, as real takes have)
    x = np.concatenate([np.zeros(int(0.3 * SR)), word, np.zeros(int(0.5 * SR))])
    y = process(np.stack([x, x], axis=1), SR)
    assert abs(len(y) / SR - 0.945) < 0.03, len(y) / SR            # silence gone, the word whole
    assert np.abs(y).max() <= 10 ** (PEAK_DB / 20) + 1e-6
    assert abs(20 * np.log10(np.sqrt((y ** 2).mean())) - TARGET_RMS_DB) < 1.0
    loud = process(np.sign(word) * 0.9, 48000)                      # a square wave: the limiter holds the peak
    assert np.abs(loud).max() <= 10 ** (PEAK_DB / 20) + 1e-6
    print("selftest ok")


if __name__ == "__main__":
    selftest() if "--selftest" in sys.argv else main()
