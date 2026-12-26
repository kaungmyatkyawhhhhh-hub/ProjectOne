"""listen.py (26 Dec 2026): does the big moment stand out? Numbers for a clip with sound (a recording of the game, or one sound file).
  python tools/sound/listen.py clip.mp4                        the whole clip: loudness, highest peak, silent gaps
  python tools/sound/listen.py clip.mp4 12.4:busted 31:crash   and for each named second: how many dB it stands above the second before
A named moment = the loudest 0.4 s in the second that starts there, against the average of the second before it.
"phone" = the same with everything under 250 Hz cut, a stand-in for a phone speaker, which has no bass.
Marks to aim at (our own starting values, no source): a Key moment 6 dB or more, also on the phone; a drive near -18 LUFS; peak under -1.
It can't say whether a sound is nice, right or real: somebody has to listen to that. It changes no file."""
import re, shutil, subprocess, sys

import numpy as np

RATE = 48000
FLOOR = -90.0  # digital silence, so that the sums below stay numbers


def ffmpeg():
    if shutil.which("ffmpeg"):
        return "ffmpeg"
    import imageio_ffmpeg
    return imageio_ffmpeg.get_ffmpeg_exe()


def run(path, chain, *out):
    r = subprocess.run([ffmpeg(), "-hide_banner", "-nostdin", "-nostats", "-i", path, "-vn", "-af", chain, *out], capture_output=True)
    if r.returncode:
        raise SystemExit("ffmpeg can't read the sound of %s (is there a sound track in it?): %s" % (path, r.stderr.decode("utf-8", "replace").strip().splitlines()[-1]))
    return r.stdout, r.stderr.decode("utf-8", "replace")


def level(x):
    """dB of a piece; both channels count, a sound on one side only is not halved away"""
    return max(FLOOR, 10 * np.log10(np.mean(x ** 2) + 1e-12)) if len(x) else FLOOR


def stands_out(x, t):
    a, w = int(t * RATE), int(0.4 * RATE)
    after = x[a:a + RATE]
    loud = max((level(after[k:k + w]) for k in range(0, max(1, len(after) - w + 1), RATE // 50)), default=FLOOR)
    return loud - level(x[max(0, a - RATE):a])


def main():
    if len(sys.argv) < 2 or sys.argv[1] in ("-h", "--help"):
        raise SystemExit(__doc__)
    path, passes = sys.argv[1], (("all", "anull"), ("phone", "highpass=f=250,highpass=f=250"))
    sound = {}
    for name, cut in passes:
        _, said = run(path, cut + ",ebur128=peak=true,silencedetect=noise=-50dB:d=0.3", "-f", "null", "-")
        end = said[said.rindex("Summary:"):]
        lufs, peak = float(re.search(r"I:\s+(\S+) LUFS", end)[1]), float(re.search(r"Peak:\s+(\S+) dBFS", end)[1])
        raw, _ = run(path, cut, "-f", "f32le", "-ac", "2", "-ar", str(RATE), "-")
        sound[name] = np.frombuffer(raw, "<f4").reshape(-1, 2).astype(np.float64)
        print("%-6s loudness %6.1f LUFS   highest peak %5.1f dBFS%s" % (name, lufs, peak, "   TOO HOT, it can crackle" if peak > -1 else ""))
        if name == "all":
            gaps = re.findall(r"silence_end: (\S+) \| silence_duration: (\S+)", said)
            text = ", ".join("%.1f-%.1f s" % (float(e) - float(d), float(e)) for e, d in gaps[:8])
            print("silent gaps (under -50 dB, 0.3 s or more): %s" % (("%d: " % len(gaps) + text + (" ..." if len(gaps) > 8 else "")) if gaps else "none"))
    seconds = len(sound["all"]) / RATE
    for arg in sys.argv[2:]:
        t, _, name = arg.partition(":")
        try:
            t = float(t)
        except ValueError:
            raise SystemExit("a moment is second:name, for example 12.4:busted, not " + arg)
        if not 0.2 <= t < seconds:
            print("%6.2f s  %-16s outside the clip, or no second before it (%.1f s long)" % (t, name, seconds))
            continue
        a, p = (stands_out(sound[k], t) for k in ("all", "phone"))
        word = "no sound there" if level(sound["all"][int(t * RATE):int((t + 1) * RATE)]) < -80 else "stands out" if min(a, p) >= 6 else "lost on a phone speaker" if a >= 6 else "drowns"
        print("%6.2f s  %-16s %+5.1f dB, phone %+5.1f dB   %s" % (t, name, a, p, word))


if __name__ == "__main__":
    main()
