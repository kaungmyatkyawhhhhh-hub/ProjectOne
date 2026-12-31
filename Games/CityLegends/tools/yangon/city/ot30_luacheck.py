"""python ot30_luacheck.py <file.luau>: grammar check with plain Lua 5.4 (Luau's 'if a then b else c' inside an expression becomes 'a and b or c')"""
import re, subprocess, sys, tempfile, os
s = open(sys.argv[1], encoding="utf-8").read(); o = []
for l in s.split("\n"):
    l = re.sub(r"([A-Za-z_.]+) \+= ([^ ]+)", r"\1 = \1 + \2", l)
    while (m := re.search(r"([=(,] |\(|\.\. \(|, )if (.+?) then (.+?) else ([^,)]+(?:\([^)]*\))?)", l)): l = l[:m.start()] + f"{m[1]}({m[2]}) and ({m[3]}) or ({m[4]})" + l[m.end():]
    o.append(l)
f = tempfile.mktemp(".lua"); open(f, "w", encoding="utf-8").write("\n".join(o))
print(subprocess.run(["C:/Users/kaung/OneDrive/Documents/lua-5.4.2_Win64_bin/lua.exe", "-e", f"print(loadfile([[{f}]]))"], capture_output=True, text=True, timeout=20, stdin=subprocess.DEVNULL).stdout); os.remove(f)
