# cap.py <max MB> <program> <args...>: runs a program inside a Windows job that may never commit more than <max MB>, one BLAS thread.
# Why: 22 Dec 21:50 four builds at once ran the PC out of memory next to two open Studios; the build must fail first, never Studio.
import sys, os, ctypes, subprocess
from ctypes import wintypes as w
k = ctypes.WinDLL('kernel32', use_last_error=True)
class B(ctypes.Structure): _fields_ = [('a', ctypes.c_int64), ('b', ctypes.c_int64), ('flags', w.DWORD), ('mn', ctypes.c_size_t), ('mx', ctypes.c_size_t), ('n', w.DWORD), ('af', ctypes.c_size_t), ('pc', w.DWORD), ('sc', w.DWORD)]
class E(ctypes.Structure): _fields_ = [('b', B), ('io', ctypes.c_uint64 * 6), ('pm', ctypes.c_size_t), ('jm', ctypes.c_size_t), ('pp', ctypes.c_size_t), ('pj', ctypes.c_size_t)]
class MS(ctypes.Structure): _fields_ = [('len', w.DWORD), ('load', w.DWORD)] + [(n, ctypes.c_uint64) for n in ('tp', 'ap', 'tpf', 'apf', 'tv', 'av', 'ax')]
def commit_free(): m = MS(); m.len = ctypes.sizeof(m); k.GlobalMemoryStatusEx(ctypes.byref(m)); return m.apf / 2 ** 20
mb = int(sys.argv[1]); import time; t = time.time()
while commit_free() < mb + 250:
    if time.time() - t > 90: print(f'rror: only {commit_free():.0f} MB left on the PC, job needs {mb}'); sys.exit(9)
    time.sleep(3)
k.CreateJobObjectW.restype = w.HANDLE; j = k.CreateJobObjectW(None, None); e = E(); e.b.flags = 0x200 | 0x2000; e.jm = mb << 20      # job memory, kill on close
k.SetInformationJobObject(w.HANDLE(j), 9, ctypes.byref(e), ctypes.sizeof(e)); k.AssignProcessToJobObject(w.HANDLE(j), w.HANDLE(-1))
r = subprocess.run(sys.argv[2:], env=dict(os.environ, OPENBLAS_NUM_THREADS='1', OMP_NUM_THREADS='1', MKL_NUM_THREADS='1'))
k.QueryInformationJobObject(w.HANDLE(j), 9, ctypes.byref(e), ctypes.sizeof(e), None); print(f'peak {e.pj >> 20} MB of {mb}'); sys.stdout.flush(); os._exit(r.returncode)
