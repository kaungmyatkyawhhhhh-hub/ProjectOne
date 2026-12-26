"""Listen to chosen recordings without downloading them (26 Dec 2026). Studio plays each one by its id, this PC records it, and
the numbers say where the bang starts, how long it rings and how bright it is. Needs a Studio turn (nothing else may sound).
  python tools/sound/audition.py make <out folder> <cast.json> [event or gun ...]   -> <out>/play_1.luau, play_2.luau ... (each at most 100 s) + list.json
  then for each n:  python tools/sound/record.py <out>/rec_1.wav <seconds that make printed>   (background, first)
                    execute_luau (Edit or Client) with the text of play_1.luau
  python tools/sound/audition.py cut <out folder>    -> one wav per recording in <out>/wav, measured.json, and a table"""
import json, os, sys, glob, wave, re
import numpy as np
SLOT, GAP, MARK = 2.4, 0.35, 'electronicpingshort.wav'

def make(out, cast, only):
    os.makedirs(out + '/wav', exist_ok=True)
    d = json.load(open(cast, encoding='utf-8')); d = d if isinstance(d, list) else d.get('items') or list(d.values())[0]
    seen, todo = set(), []
    for x in d:
        if x.get('id') and x['id'] not in seen and (not only or x.get('event') in only or x.get('gun') in only):
            seen.add(x['id']); todo.append((int(x['id']), round(min(SLOT, float(x.get('seconds') or SLOT)), 2)))
    parts, now, t = [], [], 0
    for i, s in todo:
        if t + s + GAP > 95: parts.append(now); now, t = [], 0
        now.append((i, s)); t += s + GAP
    parts.append(now)
    json.dump(parts, open(out + '/list.json', 'w'))
    for n, p in enumerate(parts, 1):
        open(f'{out}/play_{n}.luau', 'w', newline='\n').write('''local CP, SS, RS = game:GetService("ContentProvider"), game:GetService("SoundService"), game:GetService("RunService")
local list = { %s }
local home = if RS:IsRunning() then SS else game:GetService("CoreGui")
local function new(id, v) local s = Instance.new("Sound") s.SoundId = id s.Volume = v s.Name = "_Audition" s.Parent = home return s end
local function go(s) if RS:IsRunning() then s:Play() else SS:PlayLocalSound(s) end end
local all = { new("rbxasset://sounds/%s", 0.6) }
for _, e in list do table.insert(all, new("rbxassetid://" .. e[1], 0.8)) end
CP:PreloadAsync(all)
local dead = {}
for i, e in list do if not all[i + 1].IsLoaded then table.insert(dead, e[1]) end end
task.wait(1)
local t0 = os.clock() go(all[1]) task.wait(1)
local at = {}
for i, e in list do
	local s = all[i + 1]
	at[i] = string.format("%%.3f", os.clock() - t0) go(s) task.wait(e[2]) s:Stop() task.wait(%s)
end
for _, s in all do s:Destroy() end
print("[Audition] %d " .. table.concat(at, " "))
return #list .. " played, not loaded: " .. table.concat(dead, " ")''' % (', '.join('{ %d, %s }' % e for e in p), MARK, GAP, n))
        print(f'play_{n}.luau: {len(p)} recordings, record {int(sum(s + GAP for _, s in p) + 14)} s')

def mono(p):
    w = wave.open(p); a = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    return a.reshape(-1, w.getnchannels()).mean(1), w.getframerate()
def env(a, r): # 2 ms steps
    k = r // 500; n = len(a) // k; return np.sqrt((a[:n * k].reshape(n, k) ** 2).mean(1) + 1e-12)
def first(a, r, floor): # first moment above a tenth of the peak
    e = env(a, r); hit = np.where(e > max(floor * 4, e.max() * 0.1))[0]; return (hit[0] / 500 if len(hit) else None), e
def markdelay():
    for p in glob.glob(os.path.expandvars(r'%LOCALAPPDATA%\Roblox\Versions\*\content\sounds\\') + MARK):
        try: a, r = mono(p); return first(a, r, 0)[0]
        except Exception: pass
    return 0.0
def cut(out):
    parts = json.load(open(out + '/list.json')); logs = sorted(glob.glob(os.path.expandvars(r'%LOCALAPPDATA%\Roblox\logs\*_Studio_*')), key=os.path.getmtime)[-3:]
    text = ''.join(open(l, encoding='utf-8', errors='replace').read()[-3000000:] for l in logs); rows = {}
    for n, p in enumerate(parts, 1):
        m = re.findall(r'\[Audition\] %d ([\d. ]+)' % n, text)
        if not m or not os.path.exists(f'{out}/rec_{n}.wav'): print('part', n, 'not played or not recorded'); continue
        at = [float(x) for x in m[-1].split()]; a, r = mono(f'{out}/rec_{n}.wav'); e = env(a, r); floor = float(np.percentile(e, 5))
        loud = np.where(e > max(floor * 6, 0.003))[0]
        t0 = loud[0] / 500 - markdelay() # (the marker's own silence at the start is known from its file)
        for (i, s), t in zip(p, at):
            x = a[int((t0 + t) * r):int((t0 + t + s + 0.15) * r)]; on, en = first(x, r, floor)
            if on is None: rows[i] = {'silent': True}; continue
            pk = en.max(); ring = np.where(en > pk * 0.03)[0][-1] / 500; seg = x[int(on * r):int((on + 0.5) * r)]
            sp = np.abs(np.fft.rfft(seg * np.hanning(len(seg)))) ** 2; f = np.fft.rfftfreq(len(seg), 1 / r); tot = sp.sum() + 1e-12
            rows[i] = {'starts': round(on, 3), 'loudest': round(int(en.argmax()) / 500, 3), 'ends': round(ring, 3), 'peak_db': round(20 * np.log10(np.abs(x).max() + 1e-9), 1),
                       'low': round(float(sp[f < 150].sum() / tot), 2), 'mid': round(float(sp[(f >= 150) & (f < 2000)].sum() / tot), 2), 'high': round(float(sp[f >= 2000].sum() / tot), 2)}
            with wave.open(f'{out}/wav/{i}.wav', 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(r); w.writeframes((np.clip(x, -1, 1) * 32767).astype(np.int16).tobytes())
    json.dump(rows, open(out + '/measured.json', 'w'), indent=0); print(len(rows), 'measured,', sum('silent' in v for v in rows.values()), 'silent')
if __name__ == '__main__':
    make(sys.argv[2], sys.argv[3], sys.argv[4:]) if sys.argv[1] == 'make' else cut(sys.argv[2])
