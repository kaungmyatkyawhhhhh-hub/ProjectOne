"""lua_run.py: turns the prison's scripts (src/) into plain Lua 5.4 with tools/ui_pack/luau.py and runs a test under fake.lua.
run(test.lua, {"PrisonData": "src/shared/PrisonData.lua", ...}, extra text files) -> (exit code, what it printed)"""
import atexit, shutil, tempfile
def own_tmp(**k): # (27 Dec: the tests' folders had filled drive C with 30 GB) gone when the script ends
    d = tempfile.mkdtemp(**k); atexit.register(shutil.rmtree, d, True); return d
import glob, os, shutil, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
sys.dont_write_bytecode = True
sys.path[:0] = [HERE, os.path.join(ROOT, "tools", "ui_pack")]
import luau

LUA = os.environ.get("LUA") or shutil.which("lua") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)


def lua(o):
    """A Python value as Lua text."""
    if isinstance(o, dict):
        return "{" + ",".join("[%s]=%s" % (lua(k), lua(x)) for k, x in o.items()) + "}"
    if isinstance(o, (list, tuple)):
        return "{" + ",".join(lua(x) for x in o) + "}"
    return ("true" if o else "false") if isinstance(o, bool) else '"%s"' % o if isinstance(o, str) else "nil" if o is None else repr(o)


def run(test, scripts, files=None, args=()):
    tmp = own_tmp()
    try:
        for name, path in scripts.items():
            text, p = luau.convert(open(os.path.join(ROOT, path), encoding="utf-8").read(), name)
            open(os.path.join(tmp, name + ".lua"), "w", encoding="utf-8").write(text)
        for name, text in (files or {}).items():
            open(os.path.join(tmp, name), "w", encoding="utf-8").write(text)
        r = subprocess.run([LUA, os.path.join(HERE, test), HERE.replace("\\", "/"), tmp.replace("\\", "/"), *args], capture_output=True, text=True, encoding="utf-8", errors="replace")
        return r.returncode, r.stdout.rstrip() + ("\n" + r.stderr[-3000:] if r.stderr.strip() else "")
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
