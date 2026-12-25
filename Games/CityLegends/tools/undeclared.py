"""undeclared.py: names a script uses but never declares (25 Dec 2026: a page used Audio without loading it; Luau compiles
that, the player's tap then does nothing). python tools/undeclared.py [src files...]   (none given: all of src)
Rough on purpose: it only looks at names that are called, indexed or passed, and knows Roblox's own globals."""
import re, sys, glob
OK = set("""game workspace script plugin shared _G _VERSION assert error getmetatable setmetatable ipairs pairs next pcall xpcall print warn
rawequal rawget rawset rawlen require select tonumber tostring type typeof unpack newproxy loadstring getfenv setfenv delay spawn wait tick time
elapsedTime settings UserSettings math string table coroutine bit32 utf8 os debug task buffer vector Instance Vector3 Vector2 CFrame Color3
UDim UDim2 Enum Ray Rect Region3 Region3int16 Vector3int16 Vector2int16 BrickColor TweenInfo NumberRange NumberSequence NumberSequenceKeypoint
ColorSequence ColorSequenceKeypoint PhysicalProperties Random DateTime RaycastParams OverlapParams PathWaypoint Axes Faces Font Content
CatalogSearchParams DockWidgetPluginGuiInfo SharedTable self true false nil and or not if then else elseif end for while do repeat until
return break continue function local in export RemoteFunction RemoteEvent Folder TextLabel Model Motor6D LinearVelocity
VectorForce Part AlignOrientation GuiObject BasePart""".split())
def strip(s):
    s = re.sub(r"--\[(=*)\[.*?\]\1\]", " ", s, flags=re.S)
    out, i = [], 0
    while i < len(s):
        c = s[i]
        if s.startswith("--", i):
            i = s.find("\n", i)
            if i < 0: break
            continue
        m = re.match(r"\[(=*)\[", s[i:]) if c == "[" else None
        if m:
            j = s.find("]" + m[1] + "]", i)
            out.append('""' + "\n" * s.count("\n", i, j)); i = j + 2 + len(m[1]); continue
        if c in "\"'":
            j = i + 1
            while j < len(s) and s[j] != c:
                j += 2 if s[j] == "\\" else 1
            out.append('""'); i = j + 1; continue
        if c == "`":
            j = s.find("`", i + 1)
            out.append(" " + " ".join(re.findall(r"\{([^}]*)\}", s[i:j])) + " "); i = j + 1; continue
        out.append(c); i += 1
    return "".join(out)
bad = 0
for f in [a for a in sys.argv[1:] if a != "--all"] or sorted(glob.glob("src/**/*.lua", recursive=True)):
    s = strip(open(f, encoding="utf-8").read())
    have = set(OK)
    for m in re.finditer(r"\blocal\s+function\s+(\w+)|\bfunction\s+(\w+)\s*\(|\b(?:export\s+)?type\s+(\w+)", s):
        have |= {x for x in m.groups() if x}
    for m in re.finditer(r"\blocal\s+([^=\n]+)", s): have |= set(re.findall(r"\w+", m[1]))
    for m in re.finditer(r"\bfor\s+(.+?)\s+in\b|\bfor\s+(\w+)\s*(?::[^=]+)?=", s): have |= set(re.findall(r"\w+", m[1] or m[2]))
    for m in re.finditer(r"\bfunction\b[^(\n]*\(([^)]*(?:\([^)]*\)[^)]*)*)\)", s): have |= set(re.findall(r"\w+", m[1]))
    seen = {}
    for m in re.finditer(r"(?<![\w.:])([A-Za-z_]\w*)\s*(?=[.(:,)\[]|\bthen\b|\band\b|\bor\b)", s):
        n = m[1]
        if not n[0].isupper() and n[0] != "_" and "--all" not in sys.argv: continue # (modules and services start with a capital: small names here are table fields)
        if n in have or (m.end() < len(s) and re.match(r"\s*:\s*[\w{(\[?]", s[m.end():]) and not re.match(r"\s*:\w+\(", s[m.end():])): continue
        seen.setdefault(n, s.count("\n", 0, m.start()) + 1)
    # (26 Dec 2026) used above its own top-level `local`: Luau quietly makes a second, global one (the umbrella template)
    for m in re.finditer(r"^local\s+(?!function)([^=\n]+)", s, flags=re.M):
        for n in re.findall(r"(?:^|,)\s*(\w+)", re.sub(r":[^,]+", "", m[1])):
            if len(re.findall(r"\blocal\b[^=\n]*\b" + n + r"\b", s)) > 1 or re.search(r"\bfunction\b[^(\n]*\([^)]*\b" + n + r"\b", s) or re.search(r"\bfor\b[^\n]*\b" + n + r"\b[^\n]*\b(?:in|=)", s): continue
            u = re.search(r"(?<![\w.:\"])" + n + r"\b(?!\s*[:=](?!=)\s*[\w{(\[?\"-][^\n]*,\s*$)", s[:m.start()], flags=re.M)
            if u: seen.setdefault(n + " (used above its local)", s.count("\n", 0, u.start()) + 1)
    for n, line in seen.items():
        print(f"{f}: {n} (about line {line})"); bad += 1
print("undeclared names:", bad)
