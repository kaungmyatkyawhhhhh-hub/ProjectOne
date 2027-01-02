"""python tools/jobs/test_calls.py    the fires and power cuts of the city (test_calls.lua) on the stand-in Roblox. Seconds."""
import os, subprocess, sys, tempfile
H = os.path.dirname(os.path.abspath(__file__)); UP = os.path.join(H, '..', 'ui_pack'); SRC = os.path.join(H, '..', '..', 'src'); sys.path.insert(0, UP)
import luau
HEAD = '''
local DIR = arg[1] R = dofile(arg[2]) local mods = {} warn = print
local make = Instance.new Instance.new = function(c, ...) local o = make(c, ...) o.p._loose = true return o end
function require(n) if mods[n] == nil then local f = assert(io.open(DIR .. "/" .. n .. ".lua"), "no " .. n) local t = f:read("a") f:close()
	script = { Parent = { WaitForChild = function(_, x) return x end } } mods[n] = assert(load(t, "@" .. n))() end return mods[n] end
local store = Instance.new("Folder") rawset(store, "WaitForChild", function() return { WaitForChild = function(_, x) return x end } end) R.services.ReplicatedStorage = store
dofile(arg[3])
'''
with tempfile.TemporaryDirectory() as d:
    for f in ('shared/WorkData', 'shared/WorkSpots', 'shared/WorkRules', 'server/WorkCalls', 'server/WorkFire', 'server/WorkEpc', 'shared/CrewData'):
        n = f.split('/')[1]; open(os.path.join(d, n + '.lua'), 'w', encoding='utf-8').write(luau.convert(open(f'{SRC}/{f}.lua', encoding='utf-8').read(), n)[0])
    open(os.path.join(d, '_h.lua'), 'w').write(HEAD)
    sys.exit(subprocess.call(['lua', os.path.join(d, '_h.lua'), d, os.path.join(UP, 'roblox.lua'), os.path.join(H, 'test_calls.lua')], timeout=50))
