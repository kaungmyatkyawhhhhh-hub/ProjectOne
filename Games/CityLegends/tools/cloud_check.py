"""cloud_check.py (26 Dec 2026): is a saved version of the game good to publish? Roblox's cloud opens that version, no Studio turn needed.
  python tools/cloud_check.py 2987          prints the two calls for the MCP tool open_cloud_invoke (they only read)
  python tools/cloud_check.py judge 2987 [file with the answer]     one line: 2987 GOOD: ... or 2987 NOT GOOD: ...  (exit code 1)
     Without a file it takes the newest answer for that version out of this PC's Claude session logs: nothing to copy.
Good? Then add the version to tools/releases.txt: only a version in that file may be published."""
import glob, hashlib, json, os, re, subprocess, sys, time

os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.stdout.reconfigure(encoding="utf-8")
PLACE = "universes/10769952933/places/121430381830562"
SCOPE = "universe.place.luau-execution-session:"
LOGS = os.path.expanduser("~/.claude/projects/D--ObsidianOne-Claude-Obsidian")
# what a version for players must have. Change a line here when the owner decides something new
STORE = "PlayerData.storeName = 'CityLegends_v1'"
SWITCHES = {"guns": "guns", "carjobs": "car jobs"}
MUST_BE_OFF = {"guns", "carjobs"}  # guns: until the rating form is answered
ROADS = 3646  # pieces: 3739 of 28 Dec, less the redrawn lines of 30 Dec (road29a, road29b, Dala bridge)
KNOWN = {  # texts that were looked at and are in no commit: script, length, checksum
    ("client/LamboClusterArt", 139872, 740412182),  # the game's copy is shorter on purpose, since 24 Dec
    ("shared/Config", 126869, 493858534),  # 26 Dec: commit 1db3a19db but for the comment after Locks ("taps at the right moment")
}
COMMITS = 250  # how far back a text is looked for: about 2 days (400 took 15 s to 1 minute)

# single quotes, no backslash and no comment in here: it goes out as one line of JSON
LUAU = """
local RS, SS, SSS, SP = game.ReplicatedStorage, game.ServerStorage, game.ServerScriptService, game.StarterPlayer
local function ck(s) local h = 0 for i = 1, #s do h = (h * 31 + string.byte(s, i)) % 2147483647 end return h end
local left, attrs, rob, list, roads = {}, {}, {}, {}, 0
for _, root in { workspace, RS, SS, SSS, SP.StarterPlayerScripts, SP.StarterCharacterScripts, game.StarterGui, game.ReplicatedFirst } do
for _, n in MARKS do if root:FindFirstChild(n) then table.insert(left, root.Name .. '.' .. n) end end end
for _, m in game.MaterialService:GetChildren() do if string.match(m.Name, '^Tw?_') then table.insert(left, 'material ' .. m.Name) end end
for k in workspace:GetAttributes() do table.insert(attrs, k) end
for side, r in { client = SP.StarterPlayerScripts.Client, server = SSS.Server, shared = RS.Shared } do
for _, d in r:GetDescendants() do if d:IsA('LuaSourceContainer') then
local p, x = d.Name, d.Parent while x ~= r do p = x.Name .. '/' .. p x = x.Parent end
local s = string.gsub(d.Source, string.char(13, 10), string.char(10))
table.insert(list, side .. '/' .. p .. ' ' .. #s .. ' ' .. ck(s)) end end task.wait() end
pcall(function() for _, c in workspace.Yangon1to1.Roads.Meshes:GetChildren() do roads += #c:GetChildren() end end)
local ok, C = pcall(require, RS.Shared.Config)
if not ok then return 'Config does not load: ' .. tostring(C) end
for k, v in C.Robberies or {} do table.insert(rob, k .. ':' .. tostring(v)) end
local store = string.gsub(tostring(string.match(SSS.Server.PlayerData.Source, 'PlayerData%.storeName = [^%c]*')), string.char(34), string.char(39))
return table.concat({ 'CLOUDCHECK v=' .. game.PlaceVersion, 'studio=' .. tostring(game:GetService('RunService'):IsStudio()), 'store=' .. store,
'left=' .. table.concat(left, ','), 'attrs=' .. table.concat(attrs, ','), 'http=' .. tostring(game:GetService('HttpService').HttpEnabled),
'unlock=' .. tostring(C.Testing.StudioUnlockAll), 'guns=' .. tostring((C.Guns or {}).On), 'carjobs=' .. tostring((C.CarJobs or {}).On),
'rob=' .. table.concat(rob, ','), 'roads=' .. roads, 'scripts=' .. table.concat(list, ';'), 'END' }, '|')
"""


def leave_studio():
    """the test leftovers' names and the workspace attributes that belong to the game: the lists of tools/leave_studio.luau"""
    t = open("tools/leave_studio.luau", encoding="utf-8").read()
    return re.findall(r'"(\w+)"', re.search(r"local MARKS = \{([^}]*)\}", t).group(1)) + ["_CityKeep"], set(re.findall(r'k ~= "(\w+)"', t))


def call(version):
    marks = "{ " + ", ".join("'%s'" % m for m in leave_studio()[0]) + " }"
    script = " ".join(LUAU.replace("MARKS", marks).split("\n")).strip()
    print("1) open_cloud_invoke, studio_id = Myanmar City's (list_roblox_studios)\nmethod: POST\nendpoint: /cloud/v2/%s/versions/%s/luau-execution-session-tasks" % (PLACE, version))
    print('scopes: ["%swrite"]\nbody: %s' % (SCOPE, json.dumps({"script": script, "timeout": "280s"})))
    print('\n2) after about 25 s, again until state is COMPLETE\nmethod: GET\nendpoint: /cloud/v2/<the "path" from answer 1>\nscopes: ["%sread"]' % SCOPE)
    print("\n3) python tools/cloud_check.py judge %s" % version)


def answer(version, file):
    """the newest answer for this version in the file, or in the session logs of the last hour"""
    files = [file] if file else [f for f in glob.glob(LOGS + "/**/*", recursive=True) if f.endswith((".jsonl", ".txt")) and time.time() - os.path.getmtime(f) < 3600]
    for f in sorted(files, key=os.path.getmtime, reverse=True):
        with open(f, "rb") as h:  # (only the end: a session log can be 4 GB)
            h.seek(max(0, os.path.getsize(f) - 20_000_000))
            got = re.findall(rb"CLOUDCHECK v=%s\|([^|]*(?:\|[^|]*){10})\|END" % version.encode(), h.read())
        if got:
            return dict(x.split("=", 1) for x in got[-1].decode("utf-8", "replace").split("|"))
    sys.exit("%s ? no answer of the cloud for this version found: make the two calls first (python tools/cloud_check.py %s)" % (version, version))


def ck(b):
    h = 0
    for x in b:
        h = (h * 31 + x) % 2147483647
    return h


def key(f):
    return f[4:].replace(".server.lua", "").replace(".client.lua", "").replace(".lua", "").replace("/init", "")


def git(*a):
    return subprocess.run(["git", *a], capture_output=True, text=True, encoding="utf-8", check=True).stdout


def fit(sums, known):
    """the commit whose src/ is most like the version: (commit, scripts that differ from it, {script: newest commit with its text})"""
    now = {f: b for b, f in re.findall(r"blob (\w+)\t(.*\.lua)", git("ls-tree", "-r", "HEAD", "src/"))}
    steps, texts = [], {f: [b] for f, b in now.items()}  # newest first: (commit, [(file, text before)]); every text a file had, as git's id
    for l in git("log", "--first-parent", "-m", "--raw", "--no-abbrev", "--no-renames", "--relative", "--format=@%h", "-%d" % COMMITS, "--", "src").splitlines():
        if l.startswith("@"):
            steps.append((l[1:10], []))
        elif l.startswith(":") and l.endswith(".lua"):
            head, f = l.split("\t")
            old, new = head.split()[2:4]
            steps[-1][1].append((f, old))
            texts.setdefault(f, []).extend([new, old])
    # which of them is in the version? First the file on this disk (no git needed), then its older texts
    has, cat = {}, subprocess.Popen(["git", "cat-file", "--batch"], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
    for f, ids in texts.items():
        want = sums.get(key(f))
        if want is None or key(f) in known:
            continue
        b = open(f, "rb").read().replace(b"\r\n", b"\n") if os.path.exists(f) else b""
        if (len(b), ck(b) if len(b) == want[0] else 0) == want:
            has[f] = hashlib.sha1(b"blob %d\0" % len(b) + b).hexdigest()
            continue
        for i in dict.fromkeys(i for i in ids if int(i, 16)):
            cat.stdin.write(i.encode() + b"\n")
            cat.stdin.flush()
            b = cat.stdout.read(int(cat.stdout.readline().split()[2]) + 1)[:-1].replace(b"\r\n", b"\n")
            if len(b) == want[0] and ck(b) == want[1]:
                has[f] = i
                break
    cat.stdin.close()
    cat.wait()
    best, found = None, {}
    for commit, changes in steps:
        same = {key(f) for f, b in now.items() if has.get(f) == b}
        for k in same:
            found.setdefault(k, commit)
        differ = (sums.keys() | {key(f) for f in now}) - same
        if best is None or len(differ) < len(best[1]):
            best = commit, differ
        for f, old in changes:  # one step back
            if int(old, 16):
                now[f] = old
            else:
                now.pop(f, None)
    return *best, found


def judge(version, file=None):
    a = answer(version, file)
    ours = leave_studio()[1]
    wrong = []
    if a["studio"] != "false":
        wrong.append("the cloud calls itself Studio, so the switches can't be read")
    if not a["store"].startswith(STORE):
        wrong.append("not the live store: " + a["store"][:120])
    wrong += ["left over: " + x for x in a["left"].split(",") if x]
    wrong += ["test attribute " + x for x in a["attrs"].split(",") if x and x not in ours]
    if a["http"] != "false":
        wrong.append("HttpEnabled on")
    if a["unlock"] != "true":
        wrong.append("StudioUnlockAll off")
    wrong += [SWITCHES[k] + " on" for k in sorted(MUST_BE_OFF) if a[k] not in ("false", "nil")]
    if int(a["roads"]) != ROADS:
        wrong.append("%s road pieces, not %d" % (a["roads"], ROADS))
    sums = {k: (int(n), int(h)) for k, n, h in (x.rsplit(" ", 2) for x in a["scripts"].split(";"))}
    known = {k for k, n, h in KNOWN if sums.get(k) == (n, h)}
    commit, differ, found = fit(sums, known)
    lost = sorted(sums.keys() - found.keys() - known)
    if lost:
        wrong.append("text in none of the last %d commits: " % COMMITS + ", ".join(lost))
    rob = [x.split(":") for x in a["rob"].split(",") if x]
    robbed = "robberies %d of %d switches on" % (sum(v == "true" for _, v in rob), len(rob)) if rob else "no robbery switches"
    scripts = "%d of %d scripts = commit %s" % (len(sums.keys() - differ), len(sums), commit)
    if differ:
        scripts += " (%s)" % ", ".join(k + (" missing" if k not in sums else " known" if k in known else " = " + found[k] if k in found else " in no commit") for k in sorted(differ))
    if wrong:
        print("%s NOT GOOD: %s | %s, %s" % (version, "; ".join(wrong), robbed, scripts))
        sys.exit(1)
    switches = ", ".join(name + (" on" if a[k] == "true" else " off") for k, name in SWITCHES.items())
    print("%s GOOD: live store, nothing left over, %s, %s, %d road pieces, %s" % (version, switches, robbed, ROADS, scripts))


if __name__ == "__main__":
    a = sys.argv[1:]
    if len(a) == 1 and a[0].isdigit():
        call(a[0])
    elif len(a) in (2, 3) and a[0] == "judge" and a[1].isdigit():
        judge(*a[1:])
    else:
        sys.exit(__doc__)
