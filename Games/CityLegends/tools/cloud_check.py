"""cloud_check.py (26 Dec 2026): is a saved version of the game good to publish? Roblox's cloud opens that version, no Studio turn needed.
  python tools/cloud_check.py 2987          prints the two calls for the MCP tool open_cloud_invoke (they only read)
  python tools/cloud_check.py judge 2987 [file with the answer]     one line: 2987 GOOD: ... or 2987 NOT GOOD: ...  (exit code 1)
     Without a file it takes the newest answer for that version out of this PC's Claude session logs: nothing to copy.
Good? Then add the version to tools/releases.txt: only a version in that file may be published."""
import glob, json, os, re, subprocess, sys, time

os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.stdout.reconfigure(encoding="utf-8")
PLACE = "universes/10769952933/places/121430381830562"
SCOPE = "universe.place.luau-execution-session:"
LOGS = os.path.expanduser("~/.claude/projects/D--ObsidianOne-Claude-Obsidian")
# what a version for players must have. Change a line here when the owner decides something new
STORE = "PlayerData.storeName = 'CityLegends_v1'"
MUST_BE_OFF = {"guns": "guns", "carjobs": "car jobs"}  # guns: until the rating form is answered
ROADS = 3326  # pieces, since the roads were rebuilt on 26 Dec
ON_PURPOSE = {"client/LamboClusterArt"}  # the game's copy is shorter, known since 24 Dec
COMMITS = 400  # how far back a script's text is looked for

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
    """the newest answer for this version in the file, or in the session logs of the last day"""
    files = [file] if file else [f for f in glob.glob(LOGS + "/**/*", recursive=True) if f.endswith((".jsonl", ".txt")) and time.time() - os.path.getmtime(f) < 86400]
    for f in sorted(files, key=os.path.getmtime, reverse=True):
        got = re.findall(r"CLOUDCHECK v=%s\|(.*?)\|END" % version, open(f, encoding="utf-8", errors="replace").read())
        if got:
            return dict(x.split("=", 1) for x in got[-1].split("|"))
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


def fit(sums):
    """the commit whose src/ is most like the version: (commit, scripts that differ from it, those whose text is in no commit)"""
    now = {f: b for b, f in re.findall(r"blob (\w+)\t(.*\.lua)", git("ls-tree", "-r", "HEAD", "src/"))}
    steps = []  # newest first: (commit, [(file, blob before, blob after)])
    for l in git("log", "--first-parent", "-m", "--raw", "--no-abbrev", "--no-renames", "--relative", "--format=@%h", "-%d" % COMMITS, "--", "src").splitlines():
        if l.startswith("@"):
            steps.append((l[1:], []))
        elif l.startswith(":") and l.endswith(".lua"):
            head, f = l.split("\t")
            steps[-1][1].append((f, *head.split()[2:4]))
    texts = {(f, b) for f, b in now.items()} | {(f, b) for _, s in steps for f, old, new in s for b in (old, new) if int(b, 16)}
    same, order = {}, sorted(texts)  # (file, blob) -> is it the text in the version?
    out = subprocess.run(["git", "cat-file", "--batch"], input="".join(b + "\n" for _, b in order).encode(), capture_output=True, check=True).stdout
    at = 0
    for f, b in order:
        end = out.index(b"\n", at)
        size = int(out[at:end].split()[2])
        body, at = out[end + 1:end + 1 + size].replace(b"\r\n", b"\n"), end + size + 2
        want = sums.get(key(f))
        same[f, b] = want is not None and want[0] == len(body) and want[1] == ck(body)
    known = {key(f) for (f, _), ok in same.items() if ok}
    best = None
    for commit, changes in steps:
        differ = {key(f) for f, b in now.items() if not same[f, b]} | (sums.keys() - {key(f) for f in now})
        if best is None or len(differ) < len(best[1]):
            best = commit, differ
        for f, old, new in changes:  # one step back
            if int(old, 16):
                now[f] = old
            else:
                now.pop(f, None)
    return best[0], sorted(best[1] - ON_PURPOSE), sorted(sums.keys() - known - ON_PURPOSE)


def judge(version, file=None):
    a = answer(version, file)
    leftovers, ours = leave_studio()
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
    wrong += [name + " on" for k, name in MUST_BE_OFF.items() if a[k] not in ("false", "nil")]
    if int(a["roads"]) != ROADS:
        wrong.append("%s road pieces, not %d" % (a["roads"], ROADS))
    sums = {k: (int(n), int(h)) for k, n, h in (x.rsplit(" ", 2) for x in a["scripts"].split(";"))}
    commit, differ, unknown = fit(sums)
    if unknown:
        wrong.append("script text that is in no commit: " + ", ".join(unknown))
    rob = [x.split(":") for x in a["rob"].split(",") if x]
    robbed = "no robbery switches" if not rob else "robberies %d of %d on" % (sum(v == "true" for _, v in rob), len(rob)) + "".join(", %s off" % k for k, v in rob if v != "true")
    scripts = "%d of %d scripts = commit %s" % (len(sums) - len([k for k in differ if k in sums]), len(sums), commit)
    if differ:
        scripts += " (not the same: %s)" % ", ".join(k + ("" if k in sums else " missing") for k in differ)
    if wrong:
        print("%s NOT GOOD: %s | %s, %s" % (version, "; ".join(wrong), robbed, scripts))
        sys.exit(1)
    print("%s GOOD: live store, nothing left over, guns off, car jobs off, %s, %d road pieces, %s" % (version, robbed, ROADS, scripts))


if __name__ == "__main__":
    a = sys.argv[1:]
    if len(a) == 1 and a[0].isdigit():
        call(a[0])
    elif len(a) in (2, 3) and a[0] == "judge" and a[1].isdigit():
        judge(*a[1:])
    else:
        sys.exit(__doc__)
