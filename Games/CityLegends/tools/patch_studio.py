"""Script changes from the repo into Studio's Edit without the shared sync asset (26 Dec 2026): several sessions at once can't
get in each other's way. python tools/patch_studio.py <out.luau> src/client/UI.lua ...  -> run the file's text with
execute_luau (Edit). It changes a script only when Studio still has the text of git's HEAD (or --from <commit>), and checks the result."""
import difflib, subprocess, sys
args = sys.argv[1:]
base = 'HEAD'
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
    return root + ''.join('["%s"]' % x for x in q[1:])
def text(s):
    eq = '=='
    while ']' + eq + ']' in s: eq += '='
    return '[' + eq + '[\n' + s + ']' + eq + ']'
out = ['''local SES = game:GetService("ScriptEditorService")
assert(not game.ServerStorage:FindFirstChild("_CityKeep"), "a one-button check is going")
local function ck(s) local h = 0 for i = 1, #s do h = (h * 31 + string.byte(s, i)) % 2147483647 end return h end
local res = {}
local DRY = false -- (true = only look whether it fits and compiles)
local function go(s, wasLen, wasCk, nowLen, nowCk, list)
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
end''']
for p in args[1:]:
    top = subprocess.run(['git', 'rev-parse', '--show-prefix'], capture_output=True, text=True).stdout.strip()
    got = subprocess.run(['git', 'show', base + ':' + top + p], capture_output=True)
    old = got.stdout.decode('utf-8').replace('\r\n', '\n')
    new = open(p, encoding='utf-8', newline='').read().replace('\r\n', '\n')
    if got.returncode: # (a new module)
        w = where(p); home, name = w[:w.rindex('[')], w[w.rindex('[') + 2:-2]
        out.append('if not %s:FindFirstChild("%s") then local m = Instance.new("ModuleScript") m.Name = "%s" m.Source = "" m.Parent = %s end' % (home, name, name, home))
    a, b, edits = old.splitlines(True), new.splitlines(True), []
    at = [1]
    for l in a: at.append(at[-1] + len(l.encode('utf-8')))
    for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if tag != 'equal': edits.insert(0, (at[i1], at[i2] - at[i1], ''.join(b[j1:j2])))
    o, n = old.encode('utf-8'), new.encode('utf-8')
    out.append('go(%s, %d, %d, %d, %d, { %s })' % (where(p), len(o), ck(o), len(n), ck(n), ', '.join('{ %d, %d, %s }' % (x, l, text(y)) for x, l, y in edits)))
out.append('return table.concat(res, " | ")')
open(args[0], 'w', encoding='utf-8', newline='\n').write('\n'.join(out))
print(args[0], sum(map(len, out)), 'characters')
