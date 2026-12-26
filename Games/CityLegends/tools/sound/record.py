"""Record what this PC plays (26 Dec 2026): python tools/sound/record.py <out.wav> <seconds>
For the blind test of old against new sounds: Studio plays them by ID, nothing is downloaded or uploaded to Roblox.
It hears EVERYTHING the PC plays, so: only while nothing else plays (it says how loud the first half second is; that must
be silence), short, and the file stays in the scratch folder."""
import sys, wave, time
import numpy as np
import pyaudiowpatch as pa
out, sec = sys.argv[1], min(float(sys.argv[2]), 280)
p = pa.PyAudio()
dev = p.get_default_wasapi_loopback()
rate, ch = int(dev["defaultSampleRate"]), dev["maxInputChannels"]
got = []
s = p.open(format=pa.paInt16, channels=ch, rate=rate, input=True, input_device_index=dev["index"], frames_per_buffer=1024,
           stream_callback=lambda d, n, t, f: (got.append(d), (None, pa.paContinue))[1])
t0 = time.time()
print("RECORDING", dev["name"], rate, ch, flush=True)
while time.time() - t0 < sec: time.sleep(0.05)
s.stop_stream(); s.close(); p.terminate()
a = np.frombuffer(b"".join(got), np.int16)
with wave.open(out, "wb") as w:
    w.setnchannels(ch); w.setsampwidth(2); w.setframerate(rate); w.writeframes(a.tobytes())
db = lambda x: 20 * np.log10(max(1, np.sqrt(np.mean(x.astype(float) ** 2)) if len(x) else 1) / 32768)
n = rate * ch // 2
print("DONE %.1f s, first half second %.0f dB (under -70 = silence), loudest half second %.0f dB" % (len(a) / rate / ch, db(a[:n]), max([db(a[i:i + n]) for i in range(0, max(1, len(a) - n), n)] or [-99])))
