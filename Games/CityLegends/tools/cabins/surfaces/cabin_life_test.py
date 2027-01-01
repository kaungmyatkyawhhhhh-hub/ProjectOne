"""Offline test of the passenger's view, the rear screens, the bounce (key, server, the driver's suspension). No Studio. Under a minute.
  python tools/cabins/surfaces/cabin_life_test.py"""
import json, os, re, subprocess, sys
R = os.path.abspath(os.path.dirname(os.path.abspath(__file__))+'/../../..'); sys.path.insert(0, R+'/tools/ui_pack')
import glob, luau
OUT = os.environ.get('TEMP', '.')+'/cabinlife'; os.makedirs(OUT, exist_ok=True); LUA = next(iter(glob.glob(os.path.expanduser('~/OneDrive/Documents/lua-5.4*/lua.exe'))), 'lua')
rd = lambda f: open(R+'/'+f, encoding='utf-8').read()
src = 'ROBLOX=dofile(%s)\nSRC={}\n' % json.dumps(R+'/tools/ui_pack/roblox.lua')
for n, f in dict(CarScreens='src/client', CarScreensData='src/client', YangonMapArt='src/client', HopData='src/shared', CabinSeats='src/shared', HopServer='src/server/Hop.lua', HopKey='src/client', RearScreens='src/client', SeatView='src/client').items(): src += 'SRC.%s=[=====[\n%s]=====]\n' % (n, luau.convert(rd(f if f.endswith('.lua') else f+'/'+n+'.lua'), n)[0])
src += 'local R=assert(load([=====[\n%s]=====],"@mock"))()\n' % luau.convert(rd('tools/moves/screens_mock.lua'), 'mock')[0]
PICS = len(sys.argv) > 1 and sys.argv[1] == 'pics'   # pics <folder>: the three pages drawn
src += luau.convert(r'''
R.services.Lighting.p.ClockTime = 21.5
local bad, n = 0, 0
R.services.TweenService.Create = function() return { Play = function() end } end
local new = Instance.new
Instance.new = function(c, p) local o = new(c, p) if c == "Weld" or c == "Attachment" then o.p._loose = true end return o end
local function check(ok, what) n += 1 if not ok then bad += 1 print("FAIL " .. what) end end
local shared = R.repl:FindFirstChild("Shared")
local now, serverNow = 100, 5000
os.clock = function() return now end
workspace.p.GetServerTimeNow = function() return serverNow end
local function put(name, parent, value)
	local m = R.module(name, value or {})
	m.Parent = parent
	if not value then
		R.module(name, nil)
		local v = assert(load(SRC[name], "@" .. name, "t", setmetatable({ script = m }, { __index = _G })))()
		local m2 = R.module(name, v)
		m.Name = name .. "Self"
		m2.Parent = parent
		return v
	end
	return value
end
put("Cars", shared, { modelOf = function(id) return id == "trim" and "bentz_s680" or id end })
put("Strings", shared, { get = function(k) return k end })
local H, CSe = put("HopData", shared), put("CabinSeats", shared)
local toasts = {}
put("UI", R.client, { isTouch = false, toast = function(t) table.insert(toasts, t) end, speedText = function(x) return string.format("%d KM/H", math.floor(x * 1.609 + 0.5)) end, distText = function(x) return string.format("%d m", math.floor(x * 0.35)) end })
require(shared:FindFirstChild("Config")).STUDS_TO_MPH = 0.783

-- 1. the movement: height, rhythm, no jump, never up in the air
local top, low, up, last = -9, 9, 0, 0
for i = 0, 600 do local y = H.wave(i / 100) top, low = math.max(top, y), math.min(low, y) if last <= 0 and y > 0 then up += 1 end last = y end
check(top < 0.13 and top > 0.09 and low > -0.13, "height " .. top .. " " .. low)
check(up == 10, "ten lifts in six seconds: " .. up)
for i = 0, 50 do local t = i / 37 local a, v = H.wave(t) local b = H.wave(t + 0.0001) check(math.abs((b - a) / 0.0001 - v) < 0.02, "its speed is its slope") end
local attr = nil
local s = { model = { GetAttribute = function() return attr end }, vel = Vector3.new(0, 0, 0) }
local y, was, most = 0, 0, 0
local function run(t) for _ = 1, t * 60 do y = H.step(s, 1 / 60) most = math.max(most, math.abs(y - was)) was = y end end
run(1) check(y == 0, "still without the key")
attr = 1 run(4) check(math.abs(s.hopK - 1) < 0.01, "full after a moment")
attr = nil run(3) check(y == 0 and s.hopT == nil, "back to rest")
check(most < 0.03, "never a jump between two frames: " .. most)
attr = 1 s.vel = Vector3.new(20, 0, 0) run(2) check(y == 0, "nothing while it drives")

-- 2. the spring of Step.lua with it: the body follows, the wheels (Render: -gap + rideDrop) stay on the ground
do
	attr, s.vel, s.hopK, s.hopT = 1, Vector3.new(0, 0, 0), nil, nil
	local body, drop, hopY, high, tyre = 0, 0, 0, 0, 0
	for i = 1, 600 do
		local dt = 1 / 60
		drop += (0 - drop) * math.min(1, dt * 1.5)
		local a, v = H.step(s, dt)
		drop -= a - hopY hopY = a
		local off = -drop - body
		body += (math.clamp(off * math.sqrt(330) * 1, -9, 9) + v) * dt
		local gap = body + drop
		high = math.max(high, math.abs(body))
		tyre = math.max(tyre, math.abs((-gap + drop) + body))
	end
	check(high > 0.09 and high < 0.15, "the body moves " .. high)
	check(tyre < 1e-9, "the wheels stay down")
end

-- 3. the eyes: every seat behind or beside the driver, on its own side
local rows = 0
for id, r in CSe.Rows do
	rows += 1
	local mount = Vector3.new(-1.1, 0.5, -1.9)
	local d = mount + r.eye
	local f, a, b = CSe.eyeAt(id, 1, d, mount), CSe.eyeAt(id, 2, d, mount), CSe.eyeAt(id, 3, d, mount)
	check(f.X > 0 == (d.X < 0) and math.abs(f.Z - d.Z) < 0.01, id .. " front")
	check(a.X * d.X > 0 and b.X * d.X < 0, id .. " rear sides")
	check(a.Z - d.Z >= 1.99 and a.Z - d.Z <= 3.71 and a.Y <= d.Y + 0.01 and a.Y > d.Y - 0.9, id .. " rear place " .. a.Z - d.Z .. " " .. a.Y - d.Y)
end
check(rows == 62, "62 cars measured: " .. rows)
check(CSe.eyeAt("kio_ev6", 3, Vector3.new(-1, 1.5, 0)).Z == 2.8, "a car without a row")

-- 4. the server: who, where, how often
local cars = Instance.new("Folder")
cars.Name = "PlayerCars"
cars.Parent = workspace
local PS = R.services.Players
local sv = assert(load(SRC.HopServer, "@HopServer", "t", setmetatable({ script = Instance.new("ModuleScript") }, { __index = _G })))()
local remote = { OnServerEvent = { Connect = function() end } }
sv.init({ playerCars = cars, remote = function() return remote end })
local function car(id, owner) local c = R.car(id, { -1.173, 0.553, -1.93 }, Vector3.new(-1.17, 1.54, -0.41)) c.Name = owner.Name c:SetAttribute("Owner", owner.UserId) c.PrimaryPart.p.AssemblyLinearVelocity = Vector3.zero c.PrimaryPart.p.Anchored = false c.Parent = cars return c end
local a, b = { Name = "a", UserId = 1 }, { Name = "b", UserId = 2 }
local C1, C2 = car("trim", a), car("toyoka_belta", b)
check(sv.ask(a) and C1:GetAttribute("Hop") == serverNow, "the driver starts it (a trim counts as its model)")
check(not sv.ask(a), "not twice at once")
check(not sv.ask(b) and C2:GetAttribute("Hop") == nil, "a car without the key")
now += 1 check(sv.ask(a) and C1:GetAttribute("Hop") == nil, "the second press ends it")
now += 1 C1.PrimaryPart.p.AssemblyLinearVelocity = Vector3.new(10, 0, 0) check(not sv.ask(a), "not while driving")
C1.PrimaryPart.p.AssemblyLinearVelocity = Vector3.zero
now += 1 C1:SetAttribute("Parked", true) check(not sv.ask(a), "not a parked car") C1:SetAttribute("Parked", nil)
local seat = Instance.new("Part") seat.Name = "RideSeat2" seat.Parent = C1
local hum = { SeatPart = seat }
b.Character = { FindFirstChildOfClass = function() return hum end }
now += 1 check(sv.ask(b) and C1:GetAttribute("Hop") ~= nil, "a passenger may press it")
for _ = 1, 60 do now += 0.25 R.run(0.25) end
check(C1:GetAttribute("Hop") == nil, "it ends by itself")
hum.SeatPart = nil now += 1 check(not sv.ask(b), "nobody on foot")
C1.PrimaryPart.p.AssemblyLinearVelocity = Vector3.zero

-- 5. the key: hit from the driver's and the passengers' eyes, missed beside it
local K = put("HopKey", R.client)
K.show(C1)
local root = C1.PrimaryPart
local part = C1:FindFirstChild("HopKey")
check(part ~= nil and part:FindFirstChild("Face") ~= nil, "the key is there")
local mount = Vector3.new(-1.173, 0.553, -1.93)
local key = mount + H.Cars.bentz_s680.at
for i, eye in { mount + CSe.Rows.bentz_s680.eye, CSe.eyeAt("bentz_s680", 1, mount, mount), CSe.eyeAt("bentz_s680", 2, mount, mount) } do
	local o = root.CFrame:PointToWorldSpace(eye)
	check(K.hit(o, root.CFrame:PointToWorldSpace(key) - o), "seat " .. i .. " hits it")
	check(not K.hit(o, root.CFrame:PointToWorldSpace(key + Vector3.new(0.3, 0, 0)) - o), "seat " .. i .. " misses beside it")
end
local fired = 0
local remotes = Instance.new("Folder") remotes.Name = "Remotes" remotes.Parent = R.repl
local ev = Instance.new("RemoteEvent") ev.Name = "CarHop" ev.p.FireServer = function() fired += 1 end ev.p.IsA = function(_, c) return c == "RemoteEvent" end ev.Parent = remotes
part:FindFirstChildOfClass("Weld").p.C0 = CFrame.new()
now += 1 check(K.press() and fired == 1, "a press asks the server") check(not K.press() and fired == 1, "not twice at once")
now += 1 root.p.AssemblyLinearVelocity = Vector3.new(30, 0, 0) check(not K.press() and fired == 1 and toasts[#toasts] == "hop.stop", "says stop first") root.p.AssemblyLinearVelocity = Vector3.zero
-- another player's wheels
check(K.others(C1, root) == nil, "no bounce, no hang")
C1:SetAttribute("Hop", 1)
K.others(C1, root)
local was = root.CFrame
root.p.CFrame = was + Vector3.new(0, 0.1, 0)
check(math.abs(K.others(C1, root)(Vector3.new(2, -1, 4)) + 0.1) < 1e-6, "the wheel hangs as far as the body rose")
root.p.CFrame = was C1:SetAttribute("Hop", nil) K.others(C1, root) now += 2 check(K.others(C1, root) == nil, "over") 

-- 6. the rear screens
R.mod("Audio").nextStation = function() R.world.station = "CLUB RUSH" return "CLUB RUSH" end
local gui = R.player:WaitForChild("PlayerGui") for _, g in gui:GetChildren() do g:Destroy() end
local RS2 = put("RearScreens", R.client)
RS2.show(C1, 2)
local list = gui:GetChildren()
check(#list == 2, "two screens: " .. #list)
local function texts(g) local o = {} for _, d in g:GetDescendants() do if d:IsA("TextLabel") then o[d.Text] = true end end return o end
root.p.AssemblyLinearVelocity = Vector3.new(50, 0, 0) RS2.show(C1, 2)
check(texts(list[1])["63"] and texts(list[1])["KM/H"], "the speed of the car")
for i, g in list do local p = g.Adornee check(p ~= nil and math.abs(p.Size.X / p.Size.Y - g.CanvasSize.X / g.CanvasSize.Y) < 0.01, "not stretched " .. i) end
local buttons = {} for _, d in list[1]:GetDescendants() do if d:IsA("ImageButton") then table.insert(buttons, d) end end
check(#buttons == 4, "four keys")
buttons[3].Activated:Fire() RS2.show(C1, 2) check(texts(list[1])["LO-FI CITY"], "the radio page")
for _, d in list[1]:GetDescendants() do if d:IsA("TextButton") then d.Activated:Fire() end end
RS2.show(C1, 2) check(texts(list[1])["CLUB RUSH"], "the next station")
RS2.show(nil, 0) check(#gui:GetChildren() == 0 and C1:FindFirstChild("RearGlass") == nil, "gone when you look out of no car")
RS2.show(C2, 1) check(#gui:GetChildren() == 0, "no screens in other cars")
if os.getenv("PICS") then
	root.p.CFrame = CFrame.new(34400, 5, 33800) * CFrame.Angles(0, 0.7, 0) root.p.Position = root.p.CFrame.Position
	RS2.show(nil, 0) RS2.show(C1, 2) now += 754 C1:SetAttribute("Hop", 1) root.p.AssemblyLinearVelocity = Vector3.new(50, 0, 0) RS2.show(C1, 2)
	for i, b in { 1, 2, 3 } do
		local g = gui:GetChildren()[1] local k = {} for _, d in g:GetDescendants() do if d:IsA("ImageButton") then table.insert(k, d) end end
		k[b].Activated:Fire() RS2.show(C1, 2) print("PIC" .. R.json(g:GetChildren()[1]))
	end
end
print(bad == 0 and ("PASS " .. n .. " checks") or (bad .. " of " .. n .. " FAIL"))
''', 'test')[0]
f = OUT+'/run.lua'; open(f, 'w', encoding='utf-8').write(src); p = subprocess.run([LUA, f], capture_output=True, cwd=R, timeout=100, env=dict(os.environ, **({'PICS': '1'} if PICS else {})))
if PICS:
    sys.path.insert(0, R+'/tools/moves'); import screens_pics as S, re as _r
    t = [json.loads(l[3:], strict=False) for l in p.stdout.decode('utf8').splitlines() if l.startswith('PIC')]; art = dict(_r.findall(r'col = (\d+, row = \d+), image = "([^"]+)"', rd('src/client/YangonMapArt.lua'))); pics = {'icons': S.SY+'moves/screens_icons.png', 'rbxassetid://131742511189447': S.SY+'moves/screens_icons.png'}; pics.update({i: S.SY+'minimap_1to1/d_%s_%s.png' % (c, r) for c, r, i in _r.findall(r'col = (\d+), row = (\d+), image = "([^"]+)"', rd('src/client/YangonMapArt.lua'))}); pics = {k: v for k, v in pics.items() if os.path.exists(v)}
    fix = lambda n: (n.update(c={'ImageButton': 'ImageLabel', 'TextButton': 'TextLabel'}.get(n['c'], n['c'])), [fix(k) for k in n['kids']])
    for i, q in enumerate(t): fix(q); print(S.shoot(os.path.abspath(sys.argv[2])+'/rear%d' % (i+1), S.node(q, pics, 800, 455), 800, 455))
print(p.stdout.decode('utf8', 'replace')[-5000:] if not PICS else '', p.stderr.decode('utf8', 'replace')[-2500:]); sys.exit(p.returncode or 'PASS' not in p.stdout.decode('utf8', 'replace'))
