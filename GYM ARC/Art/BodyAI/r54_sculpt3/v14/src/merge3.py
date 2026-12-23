# merge3.py <base folder> <out folder> <folder:file,file | folder> ... : three-way merge of the sculptors' edits, number by number (the lines are far too long for a line merge). Prints every clash; a clash keeps the EARLIER folder's version.
import sys, os, re, subprocess, tempfile, shutil
B, O = sys.argv[1:3]; FS = ('chart.py', 'blocks.py', 'curve.py', 'sculpt54.py', 'build54.py', 'micro54.py', 'finish54.py', 'dec54.py', 'blocks54.py'); os.makedirs(O, exist_ok=True); rd = lambda p: open(p, encoding='utf-8').read().replace('\r\n', '\n')
def tok(s): return [t for t in re.findall(r'\d*\.\d+|\d+|\w+|\n|[^\w\n]', s)]
enc = lambda T: '\n'.join('<NL>' if t == '\n' else t for t in T) + '\n'; dec = lambda s: ''.join('\n' if t == '<NL>' else t for t in s.split('\n')[:-1])
cur = {f: rd(f'{B}/{f}') for f in FS if os.path.exists(f'{B}/{f}')}; base = dict(cur); bad = 0
for a in sys.argv[3:]:
    d, _, only = a.partition(':')
    if not os.path.isdir(d): sys.exit(f'no such folder: {d}')
    if all(rd(f'{d}/{f}') == base[f] for f in cur if os.path.exists(f'{d}/{f}')): sys.exit(f'{d} changes nothing')
    for f in cur:
        if only and f not in only.split(',') or not os.path.exists(f'{d}/{f}'): continue
        new = rd(f'{d}/{f}')
        if new == base[f]: continue
        t = tempfile.mkdtemp(); P = [f'{t}/{x}' for x in 'abc']; [open(p, 'w', encoding='utf-8', newline='\n').write(enc(tok(s))) for p, s in zip(P, (cur[f], base[f], new))]; r = subprocess.run(['git', 'merge-file', '-p', '--diff3', P[0], P[1], P[2]], capture_output=True).stdout.decode('utf-8'); shutil.rmtree(t); out = []; n = 0
        for part in re.split(r'(<<<<<<< .*?\n>>>>>>> [^\n]*\n)', r, flags=re.S):
            if part.startswith('<<<<<<< '):
                n += 1; m = re.match(r'<<<<<<< [^\n]*\n(.*?)\|\|\|\|\|\|\| [^\n]*\n(.*?)=======\n(.*?)>>>>>>> ', part, re.S); x, y, z = (dec(q) if q else '' for q in m.groups()); ctx = dec(''.join(out)[-160:].split('\n', 1)[-1]) if out else ''; print(f'  CLASH {d}/{f}: ...{ctx[-60:]!r}\n     kept {x[:150]!r}\n     base {y[:150]!r}\n     not  {z[:150]!r}'); out.append(m.group(1))
            else: out.append(part)
        cur[f] = dec(''.join(out)); bad += n; compile(cur[f], f, 'exec'); print(f'{d}/{f}: merged, {n} clashes')
for f, s in cur.items(): open(f'{O}/{f}', 'w', encoding='utf-8', newline='\n').write(s)
print('total clashes', bad)
