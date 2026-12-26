"""world_check.py (26 Dec 2026): finds map faults before the owner does. The scanners were all there, but nobody ran them after a map job.
  python tools/world_check.py call            -> build/world_check.luau. Studio, Edit: send that text once (execute_luau), it works by itself
                                                 for about 5 minutes. Then send ASK (printed here) until it says DONE. It only reads.
  python tools/world_check.py judge [file]    one line a fault kind: PASS / FAIL (more than last time, with the first places) / BETTER / FIRST.
                                                 file = the answer; without one it is read from Studio's own log on this PC.
Last good numbers: tools/world_check.txt (BETTER and FIRST write there, commit it with the map job).
Houses are counted from the files on this PC, not from Studio: a house moved by hand in Studio is not seen."""
import glob, json, os, re, sys, time

HERE = os.path.dirname(os.path.abspath(__file__))
OUT, LAST = os.path.join(HERE, "..", "build", "world_check.luau"), os.path.join(HERE, "world_check.txt")
MARK = "[WorldCheck] "
ASK = 'return _G.WorldCheck and _G.WorldCheck.say() or "nothing is going: send build/world_check.luau first"'
KINDS = {
    "trees": "trees through or on a road",
    "dips": "squares of road a car sinks into",
    "pavement": "squares of ground through pavements and kerbs",
    "road": "squares of ground through roads",
    "houses": "house boxes inside another house",
}
# only these functions of the scanners go along, never the ones that clean, cut or stretch
PARTS = {"sinkScan": ("RoadSink26", ["start"]), "treeScan": ("RoadTrees26", ["find"]), "pokeScan": ("RoadPoke26", ["start"])}
WRITES = r"FillBlock|FillBall|FillRegion|WriteVoxels|SetAttribute|LoadAsset|\.(?:Size|CFrame|Position|Value|Parent)\s*=(?!=)|\b[bqvp]:Destroy|\.undo\["

# where the trees stand: RoadTrees26 keeps only the record, so this reads the place the way its find() does
PLACES = """
function G.places()
	local l = {}
	for _, w in G.near do
		local v, tile = w[1], KD.meta(w[1].Parent).tile
		local i, j = v.Name:match("^(%-?%d+)_(%-?%d+)$")
		for _, c in w[2] do
			local s, p = v.Value, c[1]
			table.insert(l, { num(s, p + 3, 4) / 500 - 16384 + tonumber(i) * tile, num(s, p + 7, 3) / 200 - 200, num(s, p + 10, 4) / 500 - 16384 + tonumber(j) * tile, 1 })
		end
	end
	for _, q in G.far do table.insert(l, { q.Position.X, q.Position.Y - q.Size.Y / 2, q.Position.Z, 1 }) end
	return l
end
"""

MAIN = """
local function busy()
	if game:GetService("RunService"):IsRunning() then return "a Play is running" end
	if game:GetService("ServerStorage"):FindFirstChild("_CityKeep") then return "a one-button check is going (or was cut off)" end
	return nil
end
if busy() then return "NOT started: " .. busy() end
if _G.WorldCheck and not _G.WorldCheck.fin then return "NOT started: the last one is still going" end
local W = { fin = false, step = "", short = {}, t0 = os.clock() }
_G.WorldCheck = W
-- into Studio's log too: judge reads it there, so nobody has to copy hundreds of places
local function say(s) print("[WorldCheck] " .. s) if string.sub(s, 1, 3) ~= "AT " then table.insert(W.short, s) end end
local function at(kind, l)
	table.sort(l, function(a, b) return a[4] > b[4] end)
	for i = 1, #l, 30 do
		local o = {}
		for j = i, math.min(i + 29, #l) do table.insert(o, string.format("%.0f,%.0f,%.0f:%d", l[j][1], l[j][2], l[j][3], l[j][4])) end
		say("AT " .. kind .. " " .. table.concat(o, " "))
		if i == 1 then table.insert(W.short, "AT " .. kind .. " " .. table.concat(o, " ", 1, math.min(5, #o))) end
	end
end
-- bad squares, joined into blocks of 100 studs; the place = the worst square of the block
local function squares(kind, Q, go)
	go()
	local t = os.clock()
	repeat task.wait(0.5) until Q.fin or os.clock() - t > 400
	if not Q.fin then return say("FAILED " .. kind .. " not ready after 400 s") end
	local by, l, c = {}, {}, 0
	for k, q in Q.col do
		local x, z = (k // 100000) * 4 + 2, (k % 100000) * 4 + 2
		local g = (x // 100) * 100000 + z // 100
		local b = by[g]
		if not b then b = { x, q[1], z, 0, q[2] } by[g] = b table.insert(l, b) end
		b[4] += 1
		if q[2] > b[5] then b[1], b[2], b[3], b[5] = x, q[1], z, q[2] end
		c += 1
	end
	say(string.format("COUNT %s %d %d %d", kind, c, Q.n, Q.err))
	at(kind, l)
end
local STEPS = {
	{ "trees", function()
		local G = treeScan()
		local all, near = string.match(G.find(), "^(%d+) near trees, (%d+) in")
		say(string.format("COUNT trees %d %d 0", tonumber(near) + #G.far, tonumber(all)))
		at("trees", G.places())
	end },
	{ "dips", function() local Q = sinkScan() squares("dips", Q, Q.start) end },
	{ "pavement", function() local Q = pokeScan() squares("pavement", Q, function() Q.start({ RMeshP = true, RMeshK = true, RMeshMC = true }, 2) end) end },
	{ "road", function() local Q = pokeScan() squares("road", Q, function() Q.start({ RMeshR = true, RMeshRC = true, RMeshRA = true, RMeshRU = true }, 3) end) end },
}
function W.say()
	local t = os.clock()
	repeat task.wait(0.5) until W.fin or os.clock() - t > 80
	if not W.fin then return string.format("GOING: %s, %.0f s so far. Send the same line again", W.step, os.clock() - W.t0) end
	_G.WorldCheck = nil          -- an old answer must never pass for a new one
	return table.concat(W.short, "\\n") .. "\\nDONE. Now: python tools/world_check.py judge"
end
task.spawn(function()
	say("BEGIN " .. os.time())
	-- one after another: all at once froze Studio on 26 Dec
	for _, s in STEPS do
		if busy() then say("FAILED " .. s[1] .. " " .. busy()) continue end
		W.step = s[1]
		local ok, err = pcall(s[2])
		if not ok then say("FAILED " .. s[1] .. " " .. string.gsub(tostring(err), "\\n", " ")) end
	end
	say("END " .. os.time())
	W.fin = true
end)
return "started, about 5 minutes. Ask with: " .. ASK
"""


def call():
    out = ["-- made by tools/world_check.py call from RoadTrees26, RoadSink26 and RoadPoke26: change those, not this. Only counts."]
    for name, (file, keep) in PARTS.items():
        s = open(os.path.join(HERE, "yangon", file + ".luau"), encoding="utf-8").read().replace("\r", "")
        s = re.sub(r"\A--\[\[.*?\]\]\n", "", s, flags=re.S)
        found = re.findall(r"^function \w\.(\w+)\(", s, flags=re.M)
        s = re.sub(r"^function \w\.(\w+)\(.*?^end\n", lambda m: m[0] if m[1] in keep else "", s, flags=re.S | re.M)
        if name == "treeScan":
            s = s.replace("\nreturn G", PLACES + "return G")
        bad = re.search(WRITES, s)
        if bad or not set(keep) <= set(re.findall(r"^function \w\.(\w+)\(", s, flags=re.M)):
            sys.exit("%s.luau changed: %s. Nothing written." % (file, "'%s' would change the map" % bad[0] if bad else "no %s in it any more" % keep))
        out.append("local function %s() -- %s, without %s\n%send" % (name, file, ", ".join(f for f in found if f not in keep), s))
    text = "\n".join(out) + MAIN.replace(".. ASK", ".. [[" + ASK + "]]")
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    open(OUT, "w", encoding="utf-8", newline="\n").write(text)
    print("%s, %d characters\n1. execute_luau, Edit: that text\n2. execute_luau, Edit, timeout 100, until it says DONE:\n   %s\n3. python tools/world_check.py judge" % (os.path.normpath(OUT), len(text), ASK))


def answer(path):
    """-> (when, {kind: (count, looked at, not read)}, {kind: places}, {kind: why it failed})"""
    if path:
        text = open(path, encoding="utf-8").read().replace("\\n", "\n")
    else:
        text, new = "", 0
        for f in glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\logs\*_Studio_*_last.log")):
            with open(f, "rb") as h:
                h.seek(max(0, os.path.getsize(f) - 8_000_000))
                t = "\n".join(l.split(MARK, 1)[1] for l in h.read().decode("utf-8", "replace").splitlines() if MARK in l)
            b = [int(x) for x in re.findall(r"^BEGIN (\d+)", t, flags=re.M)]
            if b and b[-1] > new:
                text, new = t, b[-1]
    text = "\n".join(l.split(MARK, 1)[-1].strip() for l in text.splitlines())
    runs = re.split(r"^BEGIN ", text, flags=re.M)
    if len(runs) < 2:
        sys.exit("no answer found: python tools/world_check.py call")
    run = runs[-1]
    when = int(run.split()[0])
    if not re.search(r"^END \d+", run, flags=re.M):
        sys.exit("the scan of %s is not finished (or was cut off)" % time.strftime("%d %b %H:%M", time.localtime(when)))
    if not path and time.time() - when > 7200:
        sys.exit("the last scan is from %s: scan again" % time.strftime("%d %b %H:%M", time.localtime(when)))
    count = {k: (int(a), int(b), int(c)) for k, a, b, c in re.findall(r"^COUNT (\w+) (\d+) (\d+) (\d+)", run, flags=re.M)}
    at = {}
    for k, l in re.findall(r"^AT (\w+) (.+)", run, flags=re.M):
        at.setdefault(k, []).extend(l.split())
    return when, count, at, dict(re.findall(r"^FAILED (\w+) (.+)", run, flags=re.M))


def houses():
    """the count of shell_overlap.py with its own functions. Not its main part: that writes the repair files again, and it knows only the boxes
    from before the repair of 26 Dec. Here fix.json (what ShellFix.luau put into the place) is laid over them."""
    sys.path.insert(0, os.path.join(HERE, "yangon", "city"))
    import shell_overlap as S
    plots, boxes = S.load()
    fix = json.load(open(os.path.join(S.OUT, "fix.json")))
    gone = {(f["t"], *b[:3]) for f in fix for b in f["old"]}
    boxes = [b for b in boxes if (b["t"], b["x"], b["y"], b["z"]) not in gone]
    tree, _ = S.owners(plots, boxes)
    ids = {(p["t"], p["id"]): i for i, p in enumerate(plots)}
    boxes += [dict(own=ids.get((f["t"], f["id"])), x=r[0], y=r[1], z=r[2], g=S.rect(r[0], r[2], r[3], r[5], r[6])) for f in fix for r in f["new"]]
    at = ["%.0f,%.0f,%.0f:1" % (b["x"], b["y"], b["z"]) for b in boxes
          if any(j != b["own"] and b["g"].intersection(plots[j]["g"]).area > S.DEEP for j in tree.query(b["g"], predicate="intersects"))]
    return (len(at), len(boxes), 0), at


def blocks(at):
    """places -> {block of 100 studs: [faults in it, 'x,y,z' of its first]}"""
    d = {}
    for p in at:
        xyz, n = p.rsplit(":", 1)
        x, _, z = map(float, xyz.split(","))
        d.setdefault((x // 100, z // 100), [0, xyz])[0] += int(n)
    return d


def judge(path):
    when, count, at, failed = answer(path)
    try:
        count["houses"], at["houses"] = houses()
    except Exception as e:
        failed["houses"] = "%s: %s" % (type(e).__name__, e)
    head, last, places = [], {}, {}
    for l in open(LAST, encoding="utf-8").read().splitlines():
        a = l.split()
        if l.startswith("#"):
            head.append(l)
        elif l.startswith("@"):
            places[a[0][1:]] = a[1:]
        elif a:
            last[a[0]] = a[1:4]
    print("World check, scanned %s" % time.strftime("%d %b %H:%M", time.localtime(when)))
    fails, write = 0, False
    for k, what in KINDS.items():
        was, looked, day = last.get(k, ["?", "0", ""])
        n, seen, unread = count.get(k, (0, 0, 0))
        here, old = blocks(at.get(k, [])), blocks(places.get(k, []))
        more = sorted(((v[0] - old.get(b, [0])[0], v[1]) for b, v in here.items() if v[0] > old.get(b, [0])[0]), reverse=True)
        first = ", ".join("%s (%d)" % (p.replace(",", ", "), c) for c, p in more[:5])
        if k not in count:
            word, text = "FAIL", "not counted: " + failed.get(k, "no answer")
        elif unread or seen < 0.9 * int(looked):   # (a moved folder or an unread mesh would look like a clean map)
            word, text = "FAIL", "can't be trusted: looked at %d, last time %s; %d meshes not read. Counted %d" % (seen, looked, unread, n)
        elif was == "?":
            word, text = "FIRST", "%d, no number to compare with yet. Most at %s" % (n, first or "-")
        elif n > int(was):
            word, text = "FAIL", "%d, was %s on %s. %s %s" % (n, was, day, "New at" if old or was == "0" else "Most at", first)
        else:
            word = "BETTER" if n < int(was) else "PASS"
            text = "%d, was %s" % (n, was) + (". But new at " + first if old and more else "")
        print("%-6s %s: %s" % (word, what, text))
        fails += word == "FAIL"
        if word in ("BETTER", "FIRST"):
            last[k] = [str(n), str(seen), time.strftime("%Y-%m-%d", time.localtime(when))]
        if word in ("BETTER", "FIRST") or word == "PASS" and here and not old:
            places[k], write = at.get(k, []), True
    if write:
        lines = head + [" ".join([k] + last[k]) for k in KINDS if k in last] + ["@%s %s" % (k, " ".join(places[k])) for k in KINDS if places.get(k)]
        open(LAST, "w", encoding="utf-8", newline="\n").write("\n".join(lines) + "\n")
        print("new numbers written: tools/world_check.txt")
    return fails


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["call"]:
        call()
    elif a[:1] == ["judge"]:
        sys.exit(1 if judge(a[1] if a[1:] else None) else 0)
    else:
        print(__doc__)
