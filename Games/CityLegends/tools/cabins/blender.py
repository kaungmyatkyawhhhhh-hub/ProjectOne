"""One Blender at a time, two threads, low priority (the PC is shared).  python blender.py <script.py> [args after --]
Waits for build/swarm/heavy.lock (mkdir), takes it, gives back only its own."""
import subprocess, sys, os, time
ROOT = os.path.abspath(os.path.dirname(os.path.abspath(__file__))+'/../..'); LOCK = ROOT+'/build/swarm/heavy.lock'; EXE = 'C:/Program Files/Blender Foundation/Blender 3.6/blender.exe'
def run(script, args=(), env=None, wait=900):
    t = time.time()
    while True:
        try: os.mkdir(LOCK); break
        except FileExistsError:
            if time.time()-t > wait: raise SystemExit('heavy.lock is still taken by somebody else')
            time.sleep(3)
    try:
        r = subprocess.run([EXE, '-b', '-t', '2', '--factory-startup', '--python-exit-code', '3', '--python', script, '--', *map(str, args)], env={**os.environ, **(env or {})}, capture_output=True, text=True, errors='replace', creationflags=subprocess.BELOW_NORMAL_PRIORITY_CLASS)
    finally: os.rmdir(LOCK)
    out = [l for l in (r.stdout+r.stderr).splitlines() if l.startswith(('WROTE', 'ok')) or 'Error' in l or 'error' in l or 'Traceback' in l]; print('\n'.join(out))
    if r.returncode: print(r.stdout[-1500:], r.stderr[-1500:]); raise SystemExit(r.returncode)
    return r.stdout
if __name__ == '__main__': run(sys.argv[1], sys.argv[2:])
