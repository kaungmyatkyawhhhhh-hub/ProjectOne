"""One file for the owner's ear (27 Dec 2026): a voice says the moment, then the new sound, as loud as in the game.
  python tools/sound/listen_file.py <out.mp3> <recording folder>[:Event,Event] ...      (folders of blind.py, after `cut`)"""
import atexit, shutil, tempfile
def own_tmp(**k): # (27 Dec: the tests' folders had filled drive C with 30 GB) gone when the script ends
    d = tempfile.mkdtemp(**k); atexit.register(shutil.rmtree, d, True); return d
import json, os, subprocess, sys, tempfile
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from blind import load, save
import imageio_ffmpeg
out, rows, rate = sys.argv[1], [], None
for a in sys.argv[2:]:
    d, _, only = a.rpartition(":") if ":" in a[2:] else (a, "", "") # (the first colon is the drive's)
    says = json.load(open(d + "/clips/says.json"))
    for n in only.split(",") if only else says: rows.append((says[n], "%s/clips/%s_new.wav" % (d, n)))
tmp = own_tmp()
json.dump([s for s, _ in rows], open(tmp + "/t.json", "w"))
subprocess.run(["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-Command", """
Add-Type -AssemblyName System.Speech
$s = New-Object System.Speech.Synthesis.SpeechSynthesizer
$f = New-Object System.Speech.AudioFormat.SpeechAudioFormatInfo(44100, [System.Speech.AudioFormat.AudioBitsPerSample]::Sixteen, [System.Speech.AudioFormat.AudioChannel]::Mono)
$i = 0
foreach ($t in (Get-Content '%s/t.json' -Raw | ConvertFrom-Json)) { $s.SetOutputToWaveFile("%s/$i.wav", $f); $s.Speak($t); $i++ }
$s.Dispose()""" % (tmp, tmp)], check=True)
track = []
for i, (_, f) in enumerate(rows):
    x, rate = load(f); v, q = load("%s/%d.wav" % (tmp, i)); k = np.nonzero(np.abs(v) > .005)[0]; v = v[k[0]:k[-1]]
    v = np.interp(np.arange(int(len(v) * rate / q)) * q / rate, np.arange(len(v)), v) * .25
    k = np.nonzero(np.abs(x) > max(.002, np.abs(x).max() * .01))[0]
    if not len(k): print("SILENT", f); continue
    track += [v, np.zeros(int(.25 * rate)), x[max(0, k[0] - 500):k[-1] + 2000], np.zeros(int(.7 * rate))]
y = np.concatenate(track); y *= .9 / np.abs(y).max(); save(tmp + "/all.wav", y, rate)
subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(), "-y", "-loglevel", "error", "-i", tmp + "/all.wav", "-b:a", "160k", out], check=True)
print(out, "%.0f s," % (len(y) / rate), len(rows), "sounds")
