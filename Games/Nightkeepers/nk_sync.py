"""Apply the last --NKSYNC edit list sent to Studio to the copies in src/, so disk and Studio stay the same.
Usage: python nk_sync.py <session transcript .jsonl>"""
import json, os, re, sys

SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), "src")
code = None
for line in open(sys.argv[1], encoding="utf-8"):
    if "--NKSYNC" not in line:
        continue
    content = (json.loads(line).get("message") or {}).get("content")
    for c in content if isinstance(content, list) else []:
        if c.get("type") == "tool_use" and str(c["input"].get("code", "")).startswith("--NKSYNC"):
            code = c["input"]["code"]
if not code:
    sys.exit("no --NKSYNC call found")
edits = re.findall(r'\{"([\w/]+)", \[==\[\n?(.*?)\]==\], \[==\[\n?(.*?)\]==\]\}', code, re.S)
if len(edits) != len(re.findall(r'^\{"[\w/]+", \[==\[', code, re.M)):
    sys.exit("edit list not fully parsed")
new = {}
for name, old, to in edits:
    if old == to:
        continue
    p = os.path.join(SRC, (name.replace("NKWorld/", "NKWorld_") if name.startswith("NKWorld/") else re.sub(r"^(NKServer|NK)/", "", name)) + ".luau")
    s = new.get(p) or open(p, encoding="utf-8").read()
    if s.count(old) != 1:
        sys.exit(f"{name}: found {s.count(old)} times: {old[:60]!r}")
    new[p] = s.replace(old, to)
for p, s in new.items():
    open(p, "w", encoding="utf-8", newline="\n").write(s)
print(" ".join(sorted(f"{os.path.basename(p)[:-5]}={len(s.encode())}" for p, s in new.items())))
