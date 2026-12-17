"""Run a Lune test script for CL-005 with OS-enforced limits (written by CL-004, INFRA-001).

usage: python C:/ARC-COMMAND-tools/lune_guard.py <script.luau> [args...]
       e.g. python C:/ARC-COMMAND-tools/lune_guard.py C:/ARC-COMMAND-tools/staff/CL-005/work/CFX/tests/run.luau logs/m3
       (runs in the script's project folder, here work/CFX)

- Only scripts inside C:/ARC-COMMAND-tools/staff/CL-005/work run, with the work folder as the current folder.
- Refused if any Luau file in the work folder uses @lune/net or launches programs (process.exec/spawn).
- Lune runs at Windows LOW integrity: it can write only to folders labelled low (the work folder), never to the
  rest of the PC (tools, mailbox, vault, settings). Killed after 10 minutes.
"""
import ctypes, ctypes.wintypes as W, os, re, subprocess, sys, time

# Sandboxed work folders (labelled low integrity): CL-005's working copy, CL-004's review copies.
WORKS = [os.path.realpath(f"C:/ARC-COMMAND-tools/staff/{e}/work") for e in ("CL-005", "CL-004")]
WORK = WORKS[0]
LUNE = os.path.expanduser("~/.rokit/tool-storage/lune-org/lune/0.10.4/lune.exe")
# Static rules (the OS low-integrity level is what really stops writes outside the work folder):
# no network module, no dynamic require/loadstring, and the process module only as `process`, using only its
# safe parts (args, exit, env, os, arch, cwd) -- never exec/spawn/create, never aliased or passed around.
RULES = [
    (re.compile(r"@lune/net"), "network module"),
    (re.compile(r"\b(getfenv|setfenv|loadstring|load)\s*\("), "dynamic code loading"),
    (re.compile(r"\brequire\s*\(\s*[^\"'\s)]"), "require with a computed name"),
    (re.compile(r"\bprocess\s*\.\s*(?!(?:args|exit|env|os|arch|cwd|endianness)\b)\w"), "process.exec/spawn/create"),
    (re.compile(r"\bprocess\s*\["), "indexing process"),
    (re.compile(r"[=,({]\s*process\s*(?:[,)};]|$)", re.M), "passing or aliasing process"),
]
PROC_REQ = re.compile(r"""^\s*local\s+process\s*=\s*require\s*\(\s*["']@lune/process["']\s*\)\s*;?\s*(--.*)?$""")


def violation(text):
    for line in text.splitlines():
        if "@lune/process" in line and not PROC_REQ.match(line):
            return "the process module loaded under another name"
    for rx, why in RULES:
        if rx.search(text):
            return why
    return None


LIMIT_S = 600


def inside(p, root=None):
    p, root = os.path.realpath(p), root or WORK
    return p == root or p.startswith(root + os.sep)


def low_integrity_run(argv, cwd, out_path, limit_s=None):
    limit_s = limit_s or LIMIT_S
    k32, adv = ctypes.WinDLL("kernel32", use_last_error=True), ctypes.WinDLL("advapi32", use_last_error=True)
    H, D, P = W.HANDLE, W.DWORD, ctypes.c_void_p
    k32.GetCurrentProcess.restype = H
    adv.OpenProcessToken.argtypes = [H, D, ctypes.POINTER(H)]
    adv.DuplicateTokenEx.argtypes = [H, D, P, ctypes.c_int, ctypes.c_int, ctypes.POINTER(H)]
    adv.ConvertStringSidToSidW.argtypes = [W.LPCWSTR, ctypes.POINTER(P)]
    adv.SetTokenInformation.argtypes = [H, ctypes.c_int, P, D]
    adv.GetLengthSid.argtypes = [P]
    adv.CreateProcessAsUserW.argtypes = [H, W.LPCWSTR, W.LPWSTR, P, P, W.BOOL, D, P, W.LPCWSTR, P, P]
    k32.CreateFileW.argtypes = [W.LPCWSTR, D, D, P, D, D, H]
    k32.WaitForSingleObject.argtypes = [H, D]
    k32.WaitForSingleObject.restype = D
    k32.TerminateProcess.argtypes = [H, ctypes.c_uint]
    k32.GetExitCodeProcess.argtypes = [H, ctypes.POINTER(D)]
    k32.CloseHandle.argtypes = [H]
    k32.LocalFree.argtypes = [P]
    tok, dup = W.HANDLE(), W.HANDLE()
    if not adv.OpenProcessToken(k32.GetCurrentProcess(), 0x0002 | 0x0001 | 0x0008 | 0x0080, ctypes.byref(tok)):
        raise OSError(ctypes.get_last_error(), "OpenProcessToken")
    if not adv.DuplicateTokenEx(tok, 0x02000000, None, 2, 1, ctypes.byref(dup)):   # MAXIMUM_ALLOWED, impersonation, primary
        raise OSError(ctypes.get_last_error(), "DuplicateTokenEx")
    sid = ctypes.c_void_p()
    if not adv.ConvertStringSidToSidW("S-1-16-4096", ctypes.byref(sid)):         # low mandatory level
        raise OSError(ctypes.get_last_error(), "ConvertStringSidToSid")
    class SAA(ctypes.Structure): _fields_ = [("Sid", ctypes.c_void_p), ("Attributes", W.DWORD)]
    tml = SAA(sid, 0x20)
    if not adv.SetTokenInformation(dup, 25, ctypes.byref(tml), ctypes.sizeof(tml) + adv.GetLengthSid(sid)):
        raise OSError(ctypes.get_last_error(), "SetTokenInformation")
    class SA(ctypes.Structure): _fields_ = [("n", W.DWORD), ("sd", ctypes.c_void_p), ("inherit", W.BOOL)]
    sa = SA(ctypes.sizeof(SA), None, True)
    k32.CreateFileW.restype = W.HANDLE
    fh = k32.CreateFileW(out_path, 0x40000000, 3, ctypes.byref(sa), 2, 0x80, None)  # GENERIC_WRITE, CREATE_ALWAYS
    if fh in (None, ctypes.c_void_p(-1).value):
        raise OSError(ctypes.get_last_error(), "CreateFile")
    class SI(ctypes.Structure):
        _fields_ = [("cb", W.DWORD), ("r", W.LPWSTR), ("d", W.LPWSTR), ("t", W.LPWSTR)] + \
                   [(n, W.DWORD) for n in ("x", "y", "xs", "ys", "xc", "yc", "fill", "flags")] + \
                   [("show", W.WORD), ("r2", W.WORD), ("r3", ctypes.c_void_p), ("i", W.HANDLE), ("o", W.HANDLE), ("e", W.HANDLE)]
    class PI(ctypes.Structure): _fields_ = [("hp", W.HANDLE), ("ht", W.HANDLE), ("pid", W.DWORD), ("tid", W.DWORD)]
    si, pi = SI(), PI()
    si.cb, si.flags, si.o, si.e, si.show = ctypes.sizeof(SI), 0x100 | 0x1, fh, fh, 0
    cmd = subprocess.list2cmdline(argv)
    if not adv.CreateProcessAsUserW(dup, None, ctypes.create_unicode_buffer(cmd), None, None, True,
                                    0x08000000 | 0x00000400, None, cwd, ctypes.byref(si), ctypes.byref(pi)):
        raise OSError(ctypes.get_last_error(), "CreateProcessAsUser")
    r = k32.WaitForSingleObject(pi.hp, limit_s * 1000)
    if r != 0:
        k32.TerminateProcess(pi.hp, 1); k32.WaitForSingleObject(pi.hp, 5000)
    code = W.DWORD(); k32.GetExitCodeProcess(pi.hp, ctypes.byref(code))
    for h in (pi.hp, pi.ht, fh, dup, tok):
        k32.CloseHandle(h)
    k32.LocalFree(sid)
    return (124 if r != 0 else code.value), r != 0


def main():
    if len(sys.argv) < 2:
        sys.exit("usage: python C:/ARC-COMMAND-tools/lune_guard.py <script.luau> [args...]")
    global WORK
    cwd = os.getcwd()
    script = os.path.realpath(os.path.join(cwd, sys.argv[1]))
    WORK = next((w for w in WORKS if inside(script, w)), WORK)
    if not inside(script) or not os.path.isfile(script) or script == WORK:
        sys.exit(f"REFUSED: the script must be a file inside {WORK}")
    if not inside(cwd) or cwd == WORK:     # run from the project folder the script belongs to (e.g. work/CFX)
        cwd = os.path.join(WORK, os.path.relpath(script, WORK).split(os.sep)[0])
        if not os.path.isdir(cwd):
            cwd = WORK
    for root, _, files in os.walk(WORK):
        for f in files:
            if f.endswith((".luau", ".lua")):
                p = os.path.join(root, f)
                why = violation(open(p, encoding="utf-8", errors="replace").read())
                if why:
                    sys.exit(f"REFUSED: {os.path.relpath(p, WORK)}: {why} (not allowed)")
    os.makedirs(os.path.join(WORK, ".guard"), exist_ok=True)
    out = os.path.join(WORK, ".guard", f"out-{os.getpid()}.txt")
    code, killed = low_integrity_run([LUNE, "run", script, *sys.argv[2:]], cwd, out)
    text = open(out, encoding="utf-8", errors="replace").read()
    os.remove(out)
    sys.stdout.write(text[-60000:])
    if killed:
        print(f"\nKILLED: over the {LIMIT_S // 60}-minute limit")
    sys.exit(code)


if __name__ == "__main__":
    main()
