"""Script changes from the repo into Studio's Edit without the shared sync asset (26 Dec 2026): several sessions at once can't
get in each other's way. python tools/patch_studio.py <out.luau> src/client/UI.lua ...  -> run the file's text with
execute_luau (Edit). It changes a script only when Studio still has the old text, and checks the result. The old text: the commit
that fits the newest checksum in Studio's log, or --from <commit>. (Not git's HEAD: the backup commits every 2 minutes.)"""
import difflib, glob, os, re, subprocess, sys
args = sys.argv[1:]
base = None
if '--from' in args:
    i = args.index('--from'); base = args[i + 1]; del args[i:i + 2]
def ck(b):
    h = 0
    for c in b: h = (h * 31 + c) % 2147483647
    return h
def where(p):
    q = p.replace('\\', '/').split('src/', 1)[1].rsplit('.lua', 1)[0]
    for e in ('.client', '.server'): q = q.removesuffix(e)
    q = q.removesuffix('/init').split('/')
    root = {'client': 'game.StarterPlayer.StarterPlayerScripts.Client', 'server': 'game.ServerScriptService.Server', 'shared': 'game.ReplicatedStorage.Shared'}[q[0]]
    return '/'.join(q), root + ''.join('["%s"]' % x for x in q[1:-1]), q[-1]
def studio_sums(): # what Studio's log says the scripts are: the check's list, and what go() below wrote after it
    best, at = {}, ''
    for f in sorted(glob.glob(os.path.expandvars(r'%LOCALAPPDATA%\Roblox\logs\*_Studio_*_last.log')), key=os.path.getmtime, reverse=True):
        mine, full = {}, False
        with open(f, 'rb') as h:
            h.seek(max(0, os.path.getsize(f) - 100_000_000)) # (the end is enough, a log can get huge)
            for l in h:
                m = re.search(rb'\[(CityCheck\] SUMS|Patch\]) (.*)', l) if b'] SUMS ' in l or b'[Patch] ' in l else None
                if m:
                    full = full or m[1] != b'Patch]'
                    mine.update((k, (int(n), int(c))) for k, n, c in re.findall(r'([\w/]+) (\d+) (\d+)', m[2].decode('utf-8', 'replace')))
                    last = l[:19].decode()
        if mine: best, at = {**mine, **best}, at or last
        if full: return best, True, at
    return best, False, at
def commit_of(p, was): # the newest commit whose text Studio still has (length and checksum, like base() in sync_auto.py)
    hs = subprocess.run(['git', 'log', '-60', '--format=%h', '--', p], capture_output=True, text=True).stdout.split()
    b = subprocess.run(['git', 'cat-file', '--batch'], input='\n'.join('%s:./%s' % (c, p) for c in hs).encode(), capture_output=True).stdout
    for c in hs:
        head, _, b = b.partition(b'\n')
        if head.endswith(b' missing'): continue
        n = int(head.split()[2])
        t, b = b[:n].replace(b'\r\n', b'\n'), b[n + 1:]
        if len(t) == was[0] and ck(t) == was[1]: return c, t.decode('utf-8')
    return None, None
def text(s):
    eq = '=='
    while ']' + eq + ']' in s: eq += '='
    return '[' + eq + '[\n' + s + ']' + eq + ']'
out = ['''local SES = game:GetService("ScriptEditorService")
assert(not game.ServerStorage:FindFirstChild("_CityKeep"), "a one-button check is going")
local function ck(s) local h = 0 for i = 1, #s do h = (h * 31 + string.byte(s, i)) % 2147483647 end return h end
local res = {}
local DRY = false -- (true = only look whether it fits and compiles)
local function change(s, wasLen, wasCk, nowLen, nowCk, list)
	local t = string.gsub(s.Source, "\\r\\n", "\\n")
	if #t == nowLen and ck(t) == nowCk then table.insert(res, s.Name .. " already new") return end
	if #t ~= wasLen or ck(t) ~= wasCk then table.insert(res, s.Name .. " NOT the old text, left alone") return end
	for _, e in list do -- (from the end: { first byte, bytes to take out, new text })
		t = string.sub(t, 1, e[1] - 1) .. e[3] .. string.sub(t, e[1] + e[2])
	end
	assert(#t == nowLen and ck(t) == nowCk, s.Name .. " wrong result")
	local fn, err = loadstring(t)
	if not fn then table.insert(res, s.Name .. " DOES NOT COMPILE, left alone: " .. tostring(err)) return end
	if DRY then table.insert(res, s.Name .. " would be ok") return end
	SES:UpdateSourceAsync(s, function() return t end)
	local n = string.gsub(s.Source, "\\r\\n", "\\n")
	table.insert(res, s.Name .. (if ck(n) == nowCk then " ok " else " BAD ") .. #n)
end
local function go(s, name, ...)
	if s then change(s, ...) else table.insert(res, name .. " is not in Studio") end
	local t = if s then string.gsub(s.Source, "\\r\\n", "\\n") else ""
	print("[Patch] " .. name .. " " .. #t .. " " .. ck(t)) -- (into Studio's log, for the next run of patch_studio.py)
end''']
again = False
if not base:
    sums, full, at = studio_sums()
    print("Studio's log: " + ('checksums up to %s UTC' % at if sums else 'no checksums'))
for p in args[1:]:
    p = p.replace('\\', '/')
    name, home, leaf = where(p)
    new = open(p, encoding='utf-8', newline='').read().replace('\r\n', '\n')
    n = new.encode('utf-8')
    if base:
        got = subprocess.run(['git', 'show', base + ':./' + p], capture_output=True)
        old, note = got.stdout.decode('utf-8').replace('\r\n', '\n'), 'from ' + base
        fresh = got.returncode != 0
    else:
        was = sums.get(name, (0, 0) if full else None) # (not in the full list = Studio hasn't got it)
        old, note, fresh = None, '', was == (0, 0)
        if was is None: note = 'not in the log'
        elif fresh: old = ''
        elif was == (len(n), ck(n)): old, note = new, 'Studio has it already'
        else:
            c, old = commit_of(p, was)
            note = 'Studio has ' + c if c else 'changed by hand in Studio, look first (%d letters, in none of its last 60 commits)' % was[0]
    if fresh: # (a new module)
        note = 'new script'
        out.append('if not DRY and not %s:FindFirstChild("%s") then local m = Instance.new("ModuleScript") m.Name = "%s" m.Source = "" m.Parent = %s end' % (home, leaf, leaf, home))
    s = '%s:FindFirstChild("%s"), "%s"' % (home, leaf, name)
    if old is None: # (a length no text has: go() only writes the checksum into the log)
        print('%s: %s, left alone' % (name, note))
        again = again or was is None
        out.append('go(%s, -1, 0, %d, %d, {})' % (s, len(n), ck(n)))
        continue
    a, b, edits = old.splitlines(True), new.splitlines(True), []
    at = [1]
    for l in a: at.append(at[-1] + len(l.encode('utf-8')))
    for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if tag != 'equal': edits.insert(0, (at[i1], at[i2] - at[i1], ''.join(b[j1:j2])))
    o = old.encode('utf-8')
    print('%s: %s, %d -> %d' % (name, note, len(o), len(n)))
    out.append('go(%s, %d, %d, %d, %d, { %s })' % (s, len(o), ck(o), len(n), ck(n), ', '.join('{ %d, %d, %s }' % (x, l, text(y)) for x, l, y in edits)))
out.append('return table.concat(res, " | ")')
open(args[0], 'w', encoding='utf-8', newline='\n').write('\n'.join(out))
print(args[0], sum(map(len, out)), 'characters')
if again: print('NOT READY: run that file once (execute_luau, Edit), it writes the missing checksums into Studio\'s log. Then run this command again')
