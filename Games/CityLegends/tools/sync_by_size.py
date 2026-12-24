# sync_by_size.py: studio_pack_sync with the base found by itself. Give each file the length its script has in Studio
# (#string.gsub(Source, "\r\n", "\n")): the newest commit whose text is that long is the base (the vault's backup commits
# work in progress every few minutes, so HEAD is rarely what Studio holds).
#   python tools/sync_by_size.py src/client/UI.lua=171003 src/shared/Strings.lua=137481
import subprocess, sys
args = []
for a in sys.argv[1:]:
    f, n = a.split('=')
    log = subprocess.run(['git', 'log', '-25', '--format=%h', '--', f], capture_output=True, text=True).stdout.split()
    for c in log:
        t = subprocess.run(['git', 'show', f'{c}:./{f}'], capture_output=True).stdout.replace(b'\r', b'')
        # (a same-length edit already committed is not the base: look further back)
        if len(t) == int(n) and t != open(f, 'rb').read().replace(b'\r', b''):
            args.append(f'{f}@{c}')
            break
    else:
        sys.exit(f'no commit of {f} is {n} bytes long')
print(' '.join(args), flush=True)
sys.exit(subprocess.run([sys.executable, 'tools/studio_pack_sync.py', 'HEAD', *args]).returncode)
