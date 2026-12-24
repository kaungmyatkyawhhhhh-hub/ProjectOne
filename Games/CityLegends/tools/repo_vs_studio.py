"""Release check: is every script in Studio the same as src/? (24 Dec 2026)
1. In Edit run the Luau in tools/repo_vs_studio.luau (it returns "side/name bytes checksum;..." for every script).
2. python tools/repo_vs_studio.py <file with that text>   (a session transcript .jsonl works too: the newest list in it is used)
Prints only what differs."""
import glob, os, re, sys

def ck(b):
    h = 0
    for x in b:
        h = (h * 31 + x) % 2147483647
    return h

best = {}
for line in open(sys.argv[1], encoding='utf-8'):
    rows = re.findall(r'((?:client|server|shared)/[\w/]+) (\d+) (\d+)', line)
    if len(rows) > 100:
        best = {a: (int(b), int(c)) for a, b, c in rows}
assert best, 'no list found'
bad, seen = 0, set()
for f in glob.glob('src/**/*.lua', recursive=True):
    f = f.replace(os.sep, '/')
    k = f[4:].replace('.server.lua', '').replace('.client.lua', '').replace('.lua', '').replace('/init', '')
    b = open(f, 'rb').read().replace(b'\r\n', b'\n')
    seen.add(k)
    if best.get(k) != (len(b), ck(b)):
        bad += 1
        print('DIFFERS' if k in best else 'ONLY IN REPO', k, 'studio', best.get(k, ('-',))[0], 'repo', len(b))
for k in best:
    if k not in seen:
        bad += 1
        print('ONLY IN STUDIO', k, best[k][0])
print(len(best), 'scripts in Studio,', len(seen), 'in the repo,', bad, 'different')
