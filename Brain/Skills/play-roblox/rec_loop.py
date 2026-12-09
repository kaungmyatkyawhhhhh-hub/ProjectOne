import sys, wave, pyaudiowpatch as pa
out, secs = sys.argv[1], float(sys.argv[2])
p = pa.PyAudio()
d = p.get_default_wasapi_loopback()
ch = d["maxInputChannels"]; sr = int(d["defaultSampleRate"])
st = p.open(format=pa.paInt16, channels=ch, rate=sr, input=True, input_device_index=d["index"], frames_per_buffer=1024)
frames = [st.read(1024, exception_on_overflow=False) for _ in range(int(sr/1024*secs))]
st.close(); p.terminate()
w = wave.open(out, "wb"); w.setnchannels(ch); w.setsampwidth(2); w.setframerate(sr); w.writeframes(b"".join(frames)); w.close()
print(d["name"], ch, sr, len(frames))
