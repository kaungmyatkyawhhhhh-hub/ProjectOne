"""python tools/jobs/test_client.py    runs test_client.lua and test_places.lua on the stand-in Roblox of tools/ui_pack. Seconds."""
import glob, os, subprocess, sys, tempfile
H = os.path.dirname(os.path.abspath(__file__)); UP = os.path.join(H, '..', 'ui_pack'); SRC = os.path.join(H, '..', '..', 'src'); sys.path.insert(0, UP)
import luau
sys.stdout.reconfigure(encoding='utf-8'); bad = 0
HEAD = '''
io.stdout:setvbuf('no') local DIR = arg[1] R = dofile(arg[2]) bad = 0 warn = function(...) print("warn", ...) bad = bad + 1 end
local quiet = setmetatable({}, { __index = function(t, k) return function() return nil end end })
stubs = { Audio = setmetatable({ stationName = function() return "City FM" end, play = function() return Instance.new("Sound") end }, getmetatable(quiet)), Minimap = quiet, MapSigns = quiet, LowEnd = { on = false }, Sprint = { shoulder = false }, WorkPeople = (arg[4] ~= "test_client" and quiet) or nil,
	Driving = setmetatable({ isDriving = function() return false end, getSpeed = function() return 0 end, camFx = {}, keys = {} }, getmetatable(quiet)), HousingClient = quiet, Activities = quiet, CarSkin = quiet, CarBuilder = quiet }
function require(name)
	if stubs[name] ~= nil then return stubs[name] end
	local f = io.open(DIR .. "/" .. name .. ".lua") if not f then stubs[name] = quiet return quiet end
	local text = f:read("a") f:close()
	local keep = script script = { Parent = keep.Parent, Name = name, WaitForChild = keep.WaitForChild, FindFirstChild = keep.FindFirstChild }
	stubs[name] = assert(load(text, "@" .. name .. ".lua"))() script = keep return stubs[name]
end
R.width, R.height, R.inset = 812, 375, 58 R.cam.p.ViewportSize = Vector2.new(812, 375) workspace.p._loose = true
require("PackKit").flat = true require("Config").activeMap = function() return "Yangon" end
dofile((arg[3]:gsub("[^/\\\\]*$", "")) .. "cframe.lua")
getmetatable(Vector3.new()).Lerp = function(a, b, k) return a + (b - a) * k end
local mt = getmetatable(Instance.new("Part")) local set = mt.__newindex
mt.__newindex = function(o, k, v) set(o, k, v) if rawget(o, "p").ClassName == "Part" then if k == "CFrame" then set(o, "Position", v.Position) elseif k == "Position" then rawget(o, "p").CFrame = CFrame.new(v) end end end
local make = Instance.new Instance.new = function(c, ...) local o = make(c, ...) if c == "Sound" or c == "HumanoidDescription" or c == "ParticleEmitter" or c == "BillboardGui" or c == "PointLight" or c == "Attachment" or c == "ProximityPrompt" or c == "Weld" or c == "Motor6D" or c == "Model" or c == "Camera" then o.p._loose = true if c == "Sound" then o.p.Stop = function(s) s.p.stopped = true end end end return o end
R.services.Players.CreateHumanoidModelFromDescription = function() local m = Instance.new("Model") for _, n in ipairs({ "HumanoidRootPart", "Head" }) do local p = Instance.new("Part") p.Name = n p.Size = Vector3.new(2, 2, 1) p.Parent = m end local h = Instance.new("Humanoid") h.p._loose = true h.HipHeight = 2 h.Parent = m return m end
local kit = Instance.new("Folder") kit.Name = "WorkKit" do local S = R.services.ReplicatedStorage local f = S.FindFirstChild S.FindFirstChild = function(s, n) if n == "WorkKit" then return kit end return f(s, n) end end
for _, n in ipairs({ "Glass", "Tea", "Coffee", "Milk", "Ice", "Lime", "Cake", "Fuse", "Wire", "Lever", "Cabinet", "Meter", "Nozzle", "Powder", "Mop", "Bin", "Litter1", "Litter2", "Litter3", "Gum", "Spill", "Trolley", "KeyTag", "Suitcase", "IceBag", "Bottle", "Scraper" }) do local p = Instance.new("Part") p.Name = n p.Size = Vector3.new(1, 1, 1) p.Parent = kit end
do local mt2 = getmetatable(kit) local was = mt2.__index mt2.__index = function(o, k) if k == 'IsA' and rawget(o, 'p').ClassName == 'Part' then return function(_, c) return c == 'Part' or c == 'BasePart' end end if type(was) == 'function' then return was(o, k) end return was[k] end end
dofile(arg[3]) print(bad == 0 and "ALL GOOD" or bad .. " FAILED") os.exit(bad == 0 and 0 or 1, true)
'''
with tempfile.TemporaryDirectory() as d:
    for f in glob.glob(SRC + '/shared/*.lua') + glob.glob(SRC + '/client/*.lua') + [SRC + '/server/Places.lua', SRC + '/server/WorkJanitor.lua', SRC + '/server/Crew.lua']:
        n = os.path.basename(f)[:-4]
        if '.' not in n and os.path.getsize(f) < 260000: open(os.path.join(d, n + '.lua'), 'w', encoding='utf-8').write(luau.convert(open(f, encoding='utf-8').read(), n)[0])
    open(os.path.join(d, '_head.lua'), 'w').write(HEAD)
    for t in ('test_places', 'test_client', 'test_crew'): print('==', t, flush=True); bad |= subprocess.call(['lua', os.path.join(d, '_head.lua'), d, os.path.join(UP, 'roblox.lua'), os.path.join(H, t + '.lua'), t])
sys.exit(bad)
