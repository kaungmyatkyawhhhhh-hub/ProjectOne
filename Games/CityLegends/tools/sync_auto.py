"""sync_auto.py: send every changed script to Studio, bases found by checksum (24 Dec 2026).
1. In Edit run tools/repo_vs_studio.luau (execute_luau): "side/name bytes checksum;..." for every script.
2. python tools/sync_auto.py "<that list, or just the lines of the scripts you want>" [--new RewardFx] [--dry]
   or: python tools/sync_auto.py <session .jsonl or a text file with that list> [--only a,b] [--skip a,b] [--dry]
   (names as in the list without the side: UI, Driving/Step). It picks the scripts that differ from src/, finds the commit
   each Studio script came from by its checksum (a same-length text can't fool it), then runs studio_pack_sync.py.
A script Studio changed by hand has no commit: it is named and left out. A NEW script in src/ is sent as a new one."""
import concurrent.futures, glob, os, re, subprocess, sys

def ck(b):
    h = 0
    for x in b:
        h = (h * 31 + x) % 2147483647
    return h

args = sys.argv[1:]
def opt(name):
    return set(args[args.index(name) + 1].split(',')) if name in args else set()
only, skip = opt('--only'), opt('--skip')
best = {}
if ' ' in args[0]: # (the list itself, as one argument: only its scripts are looked at)
    best = {a: (int(b), int(c)) for a, b, c in re.findall(r'((?:client|server|shared)/[\w/]+) (\d+) (\d+)', args[0])}
    only = only or {k.split('/', 1)[1] for k in best} | opt('--new')
else:
    with open(args[0], 'rb') as f: # (the newest list is near the end of a long transcript; pictures make one huge)
        f.seek(0, 2)
        f.seek(max(0, f.tell() - 100_000_000))
        for line in f.read().split(b'\n'):
            rows = re.findall(r'((?:client|server|shared)/[\w/]+) (\d+) (\d+)', line.decode('utf-8', 'replace')) if b'shared/Config ' in line else []
            if len(rows) > 100:
                best = {a: (int(b), int(c)) for a, b, c in rows}
assert best, 'no list found'
send, lost, find = [], [], []
for f in sorted(glob.glob('src/**/*.lua', recursive=True)):
    f = f.replace(os.sep, '/')
    k = f[4:].replace('.server.lua', '').replace('.client.lua', '').replace('.lua', '').replace('/init', '')
    short = k.split('/', 1)[1]
    if (only and short not in only) or short in skip:
        continue
    b = open(f, 'rb').read().replace(b'\r\n', b'\n')
    if best.get(k) == (len(b), ck(b)):
        continue
    if k not in best:
        if ' ' in args[0] and short not in opt('--new'):
            continue # (a list was given and this one isn't in it: server/Guide is not client/Guide)
        send.append(f + '@4b825dc642cb6eb9a060e54bf8d69288fbee4904') # (the empty tree: a new script)
        continue
    find.append((k, f, len(b)))
def base(job): # the commit a Studio script came from: newest first, all wanted versions asked in one git call (26 Dec)
    k, f, n = job
    hs = subprocess.run(['git', 'log', '-60', '--format=%h', '--', f], capture_output=True, text=True).stdout.split()
    pr = subprocess.Popen(['git', 'cat-file', '--batch'], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
    try:
        for c in hs:
            pr.stdin.write(f'{c}:./{f}\n'.encode()); pr.stdin.flush()
            head = pr.stdout.readline().split()
            if len(head) < 3:
                continue
            t = pr.stdout.read(int(head[2])).replace(b'\r\n', b'\n'); pr.stdout.read(1)
            if len(t) == best[k][0] and ck(t) == best[k][1]:
                return f'{f}@{c}', None
    finally:
        pr.stdin.close(); pr.stdout.close(); pr.wait()
    return None, f'{k} (Studio {best[k][0]}, repo {n})'
with concurrent.futures.ThreadPoolExecutor(4) as ex:
    for ok, bad in ex.map(base, find):
        send.append(ok) if ok else lost.append(bad)
print('SEND', len(send), ' '.join(send))
if lost:
    print('LEFT OUT, changed in Studio by hand:', '; '.join(lost))
if send and '--dry' not in args:
    sys.exit(subprocess.run([sys.executable, 'tools/studio_pack_sync.py', 'HEAD', *send]).returncode)
