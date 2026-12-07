import subprocess, difflib, json, sys
def edits(path):
    old = subprocess.run(["git", "show", "HEAD:GYM ARC/Art/FrostTitanVFX/" + path], capture_output=True, text=True, encoding="utf-8", cwd="D:/ObsidianOne/Claude+Obsidian").stdout
    new = open(path, encoding="utf-8").read()
    a, b = old.splitlines(True), new.splitlines(True)
    out = []
    for tag, i1, i2, j1, j2 in reversed(difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes()):
        if tag == "equal": continue
        c = 1
        while True:
            o = "".join(a[max(0, i1 - c):min(len(a), i2 + c)])
            if old.count(o) == 1: break
            c += 1
        n = "".join(a[max(0, i1 - c):i1]) + "".join(b[j1:j2]) + "".join(a[i2:min(len(a), i2 + c)])
        out.append([o, n])
    # applied bottom-up so earlier context stays valid; check
    s = old
    for o, n in out:
        assert s.count(o) == 1; s = s.replace(o, n)
    assert s == new
    return out
json.dump({"fx": edits("FrostTitanFX.luau"), "client": edits("FrostTitanClient.client.luau")}, open("edits_v2.json", "w"))
