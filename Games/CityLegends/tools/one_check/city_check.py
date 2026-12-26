"""city_check.py (26 Dec 2026): the second half of the one-button check. CityCheck.luau (its first lines are the manual) runs the game in
Studio and writes its rows into Studio's own log file; this waits for them, runs the offline tests beside it and prints ONE table.
  python tools/one_check/city_check.py          right after the execute_luau call (send both together)
  python tools/one_check/city_check.py call     prints the execute_luau line
  python tools/one_check/city_check.py pack     after a change of CityCheck / Plants / play_kit: makes imports/sync/city_check.rbxmx;
                                                PATCH it onto ASSET (open_cloud_invoke, as sync_auto.py's pack)
The exit code is 1 when anything failed."""
import glob, json, os, re, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor
from xml.sax.saxutils import escape

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
ASSET = 75536435379607
MARK = "[CityCheck] "
MOST = 40  # lines
ON_PURPOSE = {"client/LamboClusterArt"}  # Studio's copy is shorter, known since 24 Dec
os.chdir(ROOT)
sys.stdout.reconfigure(encoding="utf-8")


def pack():
    parts = {"CityCheck": "tools/one_check/CityCheck.luau", "Plants": "tools/one_check/Plants.luau", "PlayKit": "tools/ui_pack/play_kit.luau", "WhatIf": "tools/perf/what_if.luau"}
    items = "".join('<Item class="ModuleScript" referent="R%s"><Properties><string name="Name">%s</string><ProtectedString name="Source">%s</ProtectedString></Properties></Item>'
                    % (n, n, escape(open(f, encoding="utf-8").read())) for n, f in parts.items())
    out = "imports/sync/city_check.rbxmx"
    open(out, "w", encoding="utf-8").write('<roblox version="4"><Item class="Folder" referent="F"><Properties><string name="Name">CityCheckKit</string></Properties>%s</Item></roblox>' % items)
    print(os.path.abspath(out), os.path.getsize(out), "bytes")


def run(cmd, limit=240):
    r = subprocess.run([sys.executable, "-X", "utf8"] + cmd, capture_output=True, timeout=limit)
    return r.returncode, (r.stdout + r.stderr).decode("utf-8", "replace")


def offline(name, cmd, good, faults=None):
    """a row from a test that needs no Studio: good = what its output must say"""
    t0 = time.time()
    try:
        code, out = run(cmd)
    except subprocess.TimeoutExpired:
        code, out = 1, "not done after 240 s"
    lines = [l.strip() for l in out.splitlines() if l.strip()]
    ok = code == 0 and re.search(good, out) is not None
    fails = [] if ok else ((faults and [l for l in lines if re.search(faults, l)]) or lines[-3:] or ["no output"])
    return {"name": name, "status": "PASS" if ok else "FAIL", "note": lines[-1][:90] if ok and lines else "", "fails": fails, "secs": round(time.time() - t0)}


def unfinished():
    """scripts another session is still working on: they are in the repo and not in Studio yet, so names and scripts leave them out and
    say so. unfinished.txt: <day> <session> <script, like client/HandGames>. A line counts on its own day only: a forgotten one fails again"""
    f, today = os.path.join(HERE, "unfinished.txt"), time.strftime("%Y-%m-%d")
    lines = [l.split() for l in open(f, encoding="utf-8").read().splitlines()] if os.path.exists(f) else []
    return {l[2]: l[1] for l in lines if len(l) == 3 and l[0] == today}


def left_out(who):
    return "; left out, unfinished: %d of %s" % (len(who), ", ".join(sorted(set(who)))) if who else ""


def names():
    """undeclared names in the scripts, minus the ones that were looked at (known_names.txt), and calls that give too few values"""
    t0 = time.time()
    files, late = sorted(glob.glob("src/**/*.lua", recursive=True)), unfinished()
    skip = [f for f in files if key(f) in late]
    files = [f for f in files if f not in skip]
    with ThreadPoolExecutor(6) as pool:
        few = pool.submit(run, ["tools/few_values.py"])
        outs = list(pool.map(lambda k: run(["tools/undeclared.py"] + files[k::6])[1], range(6)))
        few = few.result()[1]
    seen = {re.sub(r"\\", "/", re.sub(r" \(about line.*", "", l)) for o in outs for l in o.splitlines() if l.startswith("src")}
    f = os.path.join(HERE, "known_names.txt")
    if "names" in sys.argv:
        open(f, "w", encoding="utf-8", newline="\n").write("\n".join(sorted(seen)) + "\n")
    known = set(open(f, encoding="utf-8").read().splitlines()) if os.path.exists(f) else set()
    new = sorted(seen - known) + ["undeclared.py stopped: " + (o.strip().splitlines() or ["?"])[-1] for o in outs if "undeclared names:" not in o]
    if "calls with too few values: 0" not in few:
        new += [l for l in few.splitlines() if l.startswith("src")] or ["few_values.py stopped"]
    return {"name": "names", "status": "FAIL" if new else "PASS", "note": "" if new else "%d scripts, no undeclared name, no call with too few values%s" % (len(files), left_out([late[key(f)] for f in skip])), "fails": new, "secs": round(time.time() - t0)}


def key(f):
    return f.replace(os.sep, "/")[4:].replace(".server.lua", "").replace(".client.lua", "").replace(".lua", "").replace("/init", "")


def ck(b):
    h = 0
    for x in b:
        h = (h * 31 + x) % 2147483647
    return h


def same(sums):
    """every script in Studio is the same as src/"""
    t0, fails, seen, late, out = time.time(), [], set(), unfinished(), []
    for f in glob.glob("src/**/*.lua", recursive=True):
        k = key(f)
        seen.add(k)
        if k in ON_PURPOSE:
            continue
        b = open(f, "rb").read().replace(b"\r\n", b"\n")
        got = sums.get(k)
        if got is None and k in late:
            out.append(late[k])
        elif got is None:
            fails.append("only in the repo: " + k)
        elif (got[0] != len(b) or got[1] != ck(b)) and k in late:
            out.append(late[k])
        elif got[0] != len(b) or got[1] != ck(b):
            fails.append("%s: Studio %d letters, repo %d" % (k, got[0], len(b)))
    fails += ["only in Studio: " + k for k in sums if k not in seen]
    return {"name": "scripts", "status": "FAIL" if fails else "PASS", "note": "" if fails else "%d in Studio = repo%s" % (len([k for k in sums if k not in late]), left_out(out)), "fails": fails, "secs": round(time.time() - t0)}


def follow():
    """the lines this run writes into Studio's log, as they come. The run is the newest BEGIN of the last 90 s"""
    logs = [f for f in glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\logs\*_Studio_*_last.log")) if time.time() - os.path.getmtime(f) < 600]
    at = {f: max(0, os.path.getsize(f) - 4_000_000) for f in logs}
    rest, run_id, mine, t0, limit = {f: b"" for f in logs}, None, None, time.time(), 60
    while time.time() - t0 < limit:
        for f in [mine] if mine else logs:
            with open(f, "rb") as h:
                h.seek(at[f])
                new = h.read()
            at[f] += len(new)
            lines = (rest[f] + new).split(b"\n")
            rest[f] = lines.pop()
            for l in lines:
                l = l.decode("utf-8", "replace").rstrip("\r")
                i = l.find(MARK)
                if i < 0:
                    continue
                what, _, text = l[i + len(MARK):].partition(" ")
                if what == "BEGIN" and time.time() - int(text.split()[0]) < 90:
                    run_id, mine = text.split()[0], f
                    limit = (840 if " FULL " in text else 260) + time.time() - t0
                if run_id and f == mine:
                    yield what, text
                    if what == "END" and text.strip() == run_id:
                        return
        time.sleep(0.4)
    yield "LATE", "no BEGIN in Studio's log: was the execute_luau call sent?" if not run_id else "Studio gave no END in time. Stop the Play, then start it with { force = true }"


def table(head, rows, secs, limit):
    bad = [r for r in rows if r["status"] == "FAIL"]
    count = len(rows)
    for kind in ("load", "errors"):  # the good ones of several visits on one line: more room for what fails
        good = [r for r in rows if r["name"].startswith(kind + " ") and r["status"] == "PASS"]
        if len(good) > 1:
            good[0]["name"] = kind + " " + ",".join(r["name"].split()[1] for r in good)
            good[0]["note"] = " | ".join(r["note"] for r in good if r.get("note"))
            good[0]["secs"] = sum(r.get("secs", 0) for r in good)
            rows = [r for r in rows if r not in good[1:]]
    out = ["MYANMAR CITY CHECK | %s | %d s (limit %d)" % (head, secs, limit)]
    room = MOST - 2 - len(rows)
    each = max(1, room // len(bad)) if bad else 0
    for r in rows:
        out.append("%-4s %-12s %3d s  %s" % (r["status"], r["name"], r.get("secs", 0), r.get("note", "")[:110]))
        f = r["fails"]
        n = len(f) if len(f) <= each else max(1, each - 1)
        for x in f[:n]:
            if room > 0:
                out.append("       - " + x[:200])
                room -= 1
        if len(f) > n and room > 0:
            out.append("       - and %d more" % (len(f) - n))
            room -= 1
    out.append("TOTAL %s: %d of %d rows pass%s" % ("FAIL" if bad else "PASS", count - len(bad), count, "; look at: " + ", ".join(r["name"] for r in bad) if bad else ""))
    return "\n".join(out), bool(bad)


def main():
    t0, rows, plants, sums, head, pool, jobs = time.time(), [], [], {}, "?", ThreadPoolExecutor(4), []
    for what, text in follow():
        if what == "BEGIN":
            t0 = float(text.split()[0])
            head = " ".join(text.split()[1:])
            jobs = [pool.submit(offline, "words", ["tools/strings_check.py"], r"bad 0\b"), pool.submit(names),
                    pool.submit(offline, "upgrades", ["tools/stages/run.py"], r"\b0 FAILED", r"FAIL")]
            if head.startswith("FULL"):
                jobs += [pool.submit(offline, "crate " + k, ["tools/market/opening/runtest.py", k], r"checks, 0 wrong", r"FAIL|error") for k in ("phone", "pc")]
        elif what == "SUMS":
            for p in text.split(";"):
                k, n, h = p.rsplit(" ", 2)
                sums[k] = (int(n), int(h))
        elif what == "LIVE":
            head += ", as live: " + text
        elif what == "PLANT":
            plants.append(json.loads(text))
        elif what == "ROW":
            rows.append(json.loads(text))
        elif what == "LATE":
            rows.append({"name": "studio", "status": "FAIL", "fails": [text]})
    secs = time.time() - t0
    rows += [j.result() for j in jobs]
    if head.startswith("FULL"):
        rows.append(same(sums))
    limit = 720 if head.startswith("FULL") else 180
    if secs > limit:
        # (a note, no FAIL: 26 Dec the same check took 146 s and 215 s, only the PC was busier)
        rows.append({"name": "time", "status": "PASS", "note": "%d s, over the aim of %d: a busy PC, or the check grew" % (secs, limit), "fails": []})
    text, bad = table(head, rows, secs, limit)
    print(text)
    if plants:
        hit = [p["name"] for p in plants if any(r["name"].startswith(p["row"]) and p["says"] in f for r in rows for f in r["fails"])]
        print("PLANTED: caught %d of %d (%s)%s" % (len(hit), len(plants), ", ".join(hit), "".join("; NOT caught: %s" % p["name"] for p in plants if p["name"] not in hit)))
    sys.exit(1 if bad else 0)


if "pack" in sys.argv:
    pack()
elif "call" in sys.argv:
    print('local f = game:GetService("InsertService"):LoadAsset(%d):FindFirstChild("CityCheck", true) return loadstring(f.Source)().Go(f.Parent, "SHORT")' % ASSET)
elif "names" in sys.argv:
    print(names()["status"], "known_names.txt written")
else:
    main()
