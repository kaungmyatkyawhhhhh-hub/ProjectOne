"""Runs one script in Blender, two threads, low priority (the PC is shared). Always through the queue, from Games/CityLegends:
  sh tools/swarm/slot.sh python tools/cabins/blender.py <script.py> [args after --]     (build.py --look the same way: sh tools/swarm/slot.sh python tools/cabins/build.py ...)"""
import subprocess, sys, os
EXE = 'C:/Program Files/Blender Foundation/Blender 3.6/blender.exe'
def run(script, args=(), env=None):
    r = subprocess.run([EXE, '-b', '-t', '2', '--factory-startup', '--python-exit-code', '3', '--python', script, '--', *map(str, args)], env={**os.environ, **(env or {})}, capture_output=True, text=True, errors='replace', creationflags=subprocess.BELOW_NORMAL_PRIORITY_CLASS)
    out = [l for l in (r.stdout+r.stderr).splitlines() if l.startswith(('WROTE', 'ok')) or 'Error' in l or 'error' in l or 'Traceback' in l]; print('\n'.join(out))
    if r.returncode: print(r.stdout[-1500:], r.stderr[-1500:]); raise SystemExit(r.returncode)
    return r.stdout
if __name__ == '__main__': run(sys.argv[1], sys.argv[2:])
