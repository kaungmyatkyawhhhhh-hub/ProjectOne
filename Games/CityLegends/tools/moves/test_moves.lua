-- test_moves.lua: CarMoves, LampLife, MoveState and the hooked CarLamps on a fake clock, see test_moves.py.
-- arg: 1 = folder of converted files (cut.lua = tools/cars/cut_moves.json as a table)
local DIR = arg[1]
local bad, checks, once = 0, 0, {}
local function check(ok, what)
	checks = checks + 1
	if not ok and not once[what] then once[what] = true bad = bad + 1 print("FAIL  " .. what) end
	return ok
end

------------------------------------------------ numbers, vectors, frames
math.clamp = function(v, a, b) return math.max(a, math.min(b, v)) end
math.sign = function(v) return v > 0 and 1 or v < 0 and -1 or 0 end
function __iter(a, b, c) if type(a) == "table" then return next, a, nil end return a, b, c end
function __cat(a, b) return tostring(a):gsub("%.0$", "") .. tostring(b):gsub("%.0$", "") end
function __fmt(...) local o = {} for i, v in ipairs({ ... }) do o[i] = tostring(v) end return table.concat(o) end
table.clear = function(t) for k in pairs(t) do t[k] = nil end end
table.clone = function(t) local o = {} for k, v in pairs(t) do o[k] = v end return o end
table.find = function(t, x) for i, v in ipairs(t) do if v == x then return i end end end
local v3 = {}
local function V(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, v3) end
local vf = {
	Dot = function(a, b) return a.X * b.X + a.Y * b.Y + a.Z * b.Z end,
	Cross = function(a, b) return V(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X) end,
	Lerp = function(a, b, t) return a + (b - a) * t end,
	Min = function(a, b) return V(math.min(a.X, b.X), math.min(a.Y, b.Y), math.min(a.Z, b.Z)) end,
	Max = function(a, b) return V(math.max(a.X, b.X), math.max(a.Y, b.Y), math.max(a.Z, b.Z)) end,
}
v3.__index = function(a, k)
	if k == "Magnitude" then return math.sqrt(a.X ^ 2 + a.Y ^ 2 + a.Z ^ 2) elseif k == "Unit" then return a * (1 / a.Magnitude) end
	return vf[k]
end
v3.__add = function(a, b) return V(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
v3.__sub = function(a, b) return V(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
v3.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
v3.__unm = function(a) return V(-a.X, -a.Y, -a.Z) end
v3.__mul = function(a, b)
	if type(b) == "number" then return V(a.X * b, a.Y * b, a.Z * b) elseif type(a) == "number" then return b * a end
	return V(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
v3.__div = function(a, b) return a * (1 / b) end
Vector3 = { new = V, zero = V(), one = V(1, 1, 1), xAxis = V(1), yAxis = V(0, 1), zAxis = V(0, 0, 1) }
Vector2 = { new = function(x, y) return { X = x or 0, Y = y or 0 } end }
local function udim2(a, b, c, d) return { a, b, c, d, X = { Scale = a, Offset = b }, Y = { Scale = c, Offset = d } } end
UDim2 = { new = udim2, fromScale = function(a, b) return udim2(a, 0, b, 0) end, fromOffset = function(a, b) return udim2(0, a, 0, b) end }
local C = {}
local function frame(p, x, y, z) return setmetatable({ Position = p, XVector = x, YVector = y, ZVector = z, X = p.X, Y = p.Y, Z = p.Z }, C) end
local function turned(c, v) return c.XVector * v.X + c.YVector * v.Y + c.ZVector * v.Z end
C.__index = function(c, k)
	if k == "RightVector" then return c.XVector elseif k == "UpVector" then return c.YVector elseif k == "LookVector" then return -c.ZVector end
	if k == "Rotation" then return frame(V(), c.XVector, c.YVector, c.ZVector) end
	return C[k]
end
C.__add = function(a, v) return frame(a.Position + v, a.XVector, a.YVector, a.ZVector) end
C.__mul = function(a, b)
	if getmetatable(b) == C then return frame(a.Position + turned(a, b.Position), turned(a, b.XVector), turned(a, b.YVector), turned(a, b.ZVector)) end
	return a.Position + turned(a, b)
end
function C:PointToObjectSpace(p) local d = p - self.Position return V(d:Dot(self.XVector), d:Dot(self.YVector), d:Dot(self.ZVector)) end
function C:PointToWorldSpace(p) return self * p end
function C:Inverse()
	local x, y, z = self.XVector, self.YVector, self.ZVector
	local o = frame(V(), V(x.X, y.X, z.X), V(x.Y, y.Y, z.Y), V(x.Z, y.Z, z.Z))
	o = frame(-turned(o, self.Position), o.XVector, o.YVector, o.ZVector)
	return o
end
function C:ToObjectSpace(b) return self:Inverse() * b end
local X, Y, Z = V(1), V(0, 1), V(0, 0, 1)
CFrame = { identity = frame(V(), X, Y, Z) }
CFrame.new = function(a, b, c) return frame(type(a) == "table" and a or V(a, b, c), X, Y, Z) end
CFrame.fromAxisAngle = function(k, a)
	k = k.Unit
	local c, s = math.cos(a), math.sin(a)
	local function r(v) return v * c + k:Cross(v) * s + k * (k:Dot(v) * (1 - c)) end
	return frame(V(), r(X), r(Y), r(Z))
end
CFrame.Angles = function(x, y, z) return CFrame.fromAxisAngle(X, x) * CFrame.fromAxisAngle(Y, y) * CFrame.fromAxisAngle(Z, z) end
CFrame.lookAt = function(p, to) local z = (p - to).Unit local x = Y:Cross(z).Unit return frame(p, x, z:Cross(x), z) end
local c3 = {}
c3.__index = { Lerp = function(a, b, t) return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t) end }
Color3 = { new = function(r, g, b) return setmetatable({ R = r or 0, G = g or 0, B = b or 0 }, c3) end }
Color3.fromRGB = function(r, g, b) return Color3.new(r / 255, g / 255, b / 255) end
local function seq() return { new = function(...) return { ... } end } end
ColorSequence, NumberSequence, NumberSequenceKeypoint = seq(), seq(), seq()
Enum = setmetatable({}, { __index = function(t, k) local e = setmetatable({}, { __index = function(q, n) local v = { Name = n } rawset(q, n, v) return v end }) rawset(t, k, e) return e end })
typeof = function(v) local m = type(v) == "table" and getmetatable(v) return m == C and "CFrame" or m == v3 and "Vector3" or type(v) end

------------------------------------------------ objects
local I = {}
local BASE = { MeshPart = "BasePart", Part = "BasePart", SpotLight = "Light", PointLight = "Light" }
I.__index = function(o, k)
	if k == "Position" then return (o.CFrame or CFrame.identity).Position end
	if I[k] ~= nil then return I[k] end
	for _, c in ipairs(rawget(o, "kids")) do if c.Name == k then return c end end
end
I.__newindex = function(o, k, v)
	if k == "Parent" then
		if o.P then table.remove(o.P.kids, table.find(o.P.kids, o)) end
		rawset(o, "P", v)
		if v then table.insert(v.kids, o) end
		return
	end
	rawset(o, k, v)
end
setmetatable(I, { __index = function(_, k) if k == "Parent" then return nil end end })
Instance = { new = function(class) return setmetatable({ ClassName = class, Name = class, kids = {}, at = {}, tags = {} }, I) end }
local get = I.__index
I.__index = function(o, k) if k == "Parent" then return rawget(o, "P") end return get(o, k) end
function I:IsA(c) return self.ClassName == c or BASE[self.ClassName] == c or c == "Instance" end
function I:GetChildren() return table.clone(self.kids) end
function I:GetDescendants() local out = {} local function go(o) for _, k in ipairs(o.kids) do out[#out + 1] = k go(k) end end go(self) return out end
function I:GetAttribute(k) return self.at[k] end
function I:SetAttribute(k, v) self.at[k] = v end
function I:FindFirstChild(n, deep) for _, k in ipairs(deep and self:GetDescendants() or self.kids) do if k.Name == n then return k end end end
function I:FindFirstChildOfClass(n) for _, k in ipairs(self.kids) do if k.ClassName == n then return k end end end
function I:WaitForChild(n) return self:FindFirstChild(n) or n end
function I:IsDescendantOf(m) local p = self.P while p do if p == m then return true end p = p.P end return false end
function I:Destroy() for _, k in ipairs(table.clone(self.kids)) do k:Destroy() end self.Parent = nil end
function I:AddTag(t) self.tags[t] = true end
function I:Clone() local o = Instance.new(self.ClassName) for k, v in pairs(self) do if k ~= "kids" and k ~= "at" and k ~= "P" and k ~= "tags" then rawset(o, k, v) end end for k, v in pairs(self.at) do o.at[k] = v end for _, k in ipairs(self.kids) do k:Clone().Parent = o end return o end
local function make(class, name, parent, props) local o = Instance.new(class) o.Name = name for k, v in pairs(props or {}) do o[k] = v end o.Parent = parent return o end

------------------------------------------------ the game
local now = 100
os.clock = function() return now end
local beats = {}
local signal = { Connect = function(_, f) beats[#beats + 1] = f end }
local mods, services = {}, {}
workspace = make("Workspace", "Workspace")
workspace.CurrentCamera = make("Camera", "Camera", nil, { CFrame = CFrame.new(0, 5, 20) })
local cars = make("Folder", "PlayerCars", workspace)
local me = { UserId = 7 }
services.Players = { LocalPlayer = me, GetPlayerByUserId = function(_, id) return id == 7 and me or nil end }
services.RunService = { Heartbeat = signal, RenderStepped = signal }
services.Lighting = { ClockTime = 13 }
services.ReplicatedStorage = make("Folder", "ReplicatedStorage")
make("Folder", "Shared", services.ReplicatedStorage)
game = { GetService = function(_, n) return services[n] end }
script = { Parent = make("Folder", "client") }
warn = function(s) check(false, "warned: " .. tostring(s)) end
local heard = {}
mods.SoundPlay = { has = function(k) return k ~= "WiperSweep" end }
mods.Audio = { pickCustom = function() end, play = function(k) heard[k] = (heard[k] or 0) + 1 end }
mods.Cars = { modelOf = function(id) return id end }
mods.Config = { spsToMph = function(v) return v / 1.6 end, Customs = { Headlights = { white = { 255, 255, 255 } } },
	Lamps = setmetatable({ Glass = {}, DrlCoreLit = 0.7, LowCoreLit = 0.9, NearCars = 4, NearDistance = 100, HaloMin = 1, HaloMax = 3 }, { __index = function() return 0.5 end }) }
mods.LookFx = { state = {} }
mods.WorldFx = { qualityScale = function() return 1 end }
mods.CarFinish = { shellOff = function(t) t.Transparency = 1 end }
mods.Frame = { Connect = function(f) beats[#beats + 1] = f end }
require = function(m) return assert(mods[type(m) == "table" and m.Name or m], "module " .. tostring(m)) end
table.unpack = table.unpack or unpack
for _, n in ipairs({ "MoveState", "CarMovesData", "LampLife", "CarMoves", "CarLamps" }) do mods[n] = assert(loadfile(DIR .. "/" .. n .. ".lua"))() end
local MoveState, Data, LampLife, CarMoves, CarLamps = mods.MoveState, mods.CarMovesData, mods.LampLife, mods.CarMoves, mods.CarLamps
local CUT = dofile(DIR .. "/cut.lua")
local function tick(dt) now = now + dt for _, f in ipairs(beats) do f(dt) end end
local function near(a, b, e) return math.abs(a - b) <= (e or 1e-6) end

------------------------------------------------ 1. the rules
do
	local at = { up = 95, down = 60, brake = 95 }
	local was, log = "rest", {}
	local function go(kmh, brake) was = MoveState.wing(at, was, kmh, brake) return was end
	check(go(94, 0) == "rest" and go(96, 0) == "up" and go(61, 0) == "up" and go(59, 0) == "rest" and go(80, 0) == "rest", "wing: up at 95, down at 60, nothing between")
	check(go(120, 0) == "up" and go(120, 0.2) == "up" and go(120, 0.9) == "brake" and go(60, 0.9) == "brake" and go(40, 0.9) == "rest", "air brake: only on hard braking, stays till slow")
	check(go(90, 1) == "rest", "air brake: not from under 95")
	local m = { up = 80, down = 60, max = 180 }
	was = "rest"
	local flips, last = 0, "rest"
	for i = 0, 400 do -- (a speed that trembles round both limits)
		was = MoveState.wing(m, was, 80 + math.sin(i) * 6, 0)
		if was ~= last then flips = flips + 1 last = was end
	end
	check(flips == 1, "wing flutters: " .. flips)
	was = MoveState.wing(m, "up", 181, 0)
	check(was == "max" and MoveState.wing(m, was, 165, 0) == "max" and MoveState.wing(m, was, 159, 0) == "up", "third place of the wing")
	local st, tops, starts, up = { p = 0 }, 0, 0, false
	for _ = 1, 600 do local f, s = MoveState.wiper(st, 0.2, 1 / 60) if s then starts = starts + 1 end check(f >= 0 and f <= 1, "wiper leaves its stroke") end
	check(starts >= 3 and starts <= 4, "drizzle: strokes in 10 s: " .. starts)
	st, starts = { p = 0 }, 0
	for _ = 1, 600 do local _, s = MoveState.wiper(st, 0.9, 1 / 60) if s then starts = starts + 1 end end
	check(starts >= 11 and starts <= 13, "downpour: strokes in 10 s: " .. starts)
	local f = 1
	for _ = 1, 120 do f = MoveState.wiper(st, 0, 1 / 60) end
	check(f == 0 and st.p == 0, "wiper parks when the rain stops")
	check(MoveState.read({ 0, 10, 20 }, 0.75) == 15 and MoveState.read({ 0, 10 }, 1) == 10, "read")
	for _, e in ipairs({ { "1", -1, 1 }, { "2", -1, -1 }, { "3", 0, 1 }, { "4", 0, -1 }, { "5", 1, 1 }, { "6", 1, -1 }, { "7", 1, -1 }, { "N", 0, 0 }, { "D", 0, 0 } }) do
		local a, b = MoveState.gate(e[1])
		check(a == e[2] and b == e[3], "gate " .. e[1])
	end
	check(MoveState.lock(nil, 5, false) == "open" and MoveState.lock("open", 15, false) == "open" and MoveState.lock("open", 21, false) == "shut" and MoveState.lock("shut", 15, false) == "shut" and MoveState.lock("shut", 11, false) == "open" and MoveState.lock("shut", 99, true) == "open", "lock distances")
	local blinks, on, pf, pt = 0, false, 0, 0
	for i = 0, 220 do
		local turn, front, tail = MoveState.show("unlock", i / 100)
		if turn and not on then blinks = blinks + 1 end
		on = turn
		check(front >= pf and tail >= pt and front >= tail, "unlock: strips and tail only grow, front first")
		pf, pt = front, tail
	end
	check(blinks == 2 and pf == 1 and pt == 1, "unlock: two blinks, all lit at the end")
	blinks, on = 0, false
	for i = 0, 150 do local turn, a, b = MoveState.show("lock", i / 100) if turn and not on then blinks = blinks + 1 end on = turn pf, pt = a, b end
	check(blinks == 1 and pf == 0 and pt == 0, "lock: one blink, all dark at the end")
	check(MoveState.run(0, 6) == 1 and MoveState.run(0.16, 6) == 4 and MoveState.run(0.31, 6) == 6, "running indicator")
	check(near(MoveState.wake(1.1), 1) and MoveState.wake(0.6) < 0.3, "wake")
end

------------------------------------------------ 2. every car: its pieces, as CutMoves makes them, driven
local function pieceFor(row, skin, root)
	local lo, hi = V(1, 1, 1) * math.huge, V(1, 1, 1) * -math.huge
	for _, b in ipairs(row.boxes or {}) do
		lo = V(math.min(lo.X, b[1]), math.min(lo.Y, b[2]), math.min(lo.Z, b[3]))
		hi = V(math.max(hi.X, b[4]), math.max(hi.Y, b[5]), math.max(hi.Z, b[6]))
	end
	if lo.X > hi.X then lo, hi = V(1, 0, -5), V(2, 0.2, -4.6) end -- (the AE86's lamp shells: whole parts)
	local p = make("MeshPart", "piece", skin, { Size = V(1, 1, 1), Transparency = 0, Color = Color3.new() })
	-- (the part stands any way round in the pack)
	local tilt = CFrame.Angles(0.3, 1.1, -0.4)
	p.CFrame = root.CFrame * CFrame.new((lo + hi) * 0.5) * tilt
	p.Size = V(math.max(hi.X - lo.X, 0.01), math.max(hi.Y - lo.Y, 0.01), math.max(hi.Z - lo.Z, 0.01))
	local rel = p.CFrame:Inverse() * (root.CFrame * CFrame.new(V(row.piv[1], row.piv[2], row.piv[3])))
	p:SetAttribute("Move", row.what)
	p:SetAttribute("MovePivot", V(rel.X / p.Size.X, rel.Y / p.Size.Y, rel.Z / p.Size.Z))
	p:SetAttribute("MoveAxes", rel.Rotation)
	make("WeldConstraint", "W", p, { Part0 = root, Part1 = p })
	return p, V(row.piv[1], row.piv[2], row.piv[3])
end
-- where a point of the piece is now, in the car (from the joint, as Roblox works it out)
local function where(root, p, point) -- point: in the car, with the piece at rest
	local m = p:FindFirstChildOfClass("Motor6D")
	if not m then return point end
	local rest = root.CFrame:Inverse() * p.CFrame
	local new = m.C0 * (m.Transform or CFrame.identity) * m.C1:Inverse()
	return new * (rest:Inverse() * point)
end
-- (their insides are built anew: the new kit brings the pieces, with the attributes Move, MovePivot and MoveAxes)
local NEWCABIN = { bentz_cla45 = true, bentz_cls63s = true, bentz_g63 = true, lexis_lx570 = true, bnw_m3_f80 = true, lexis_lfa = true, lexis_lfa_circuit = true, toyoka_chaser = true, ronin_ct9a = true, ronin_cz4a = true, pleiad_zc6 = true, pleiad_gdb = true, pleiad_gc8 = true, nisun_350z = true, nisun_gtr = true, nisun_r34 = true, nisun_gtr_nismo = true, toyoka_ae86 = true, toyoka_supra_mk4 = true, ronin_cp9a = true, ronin_cp9a_champ = true, bnw_m4_f82 = true }
Data.nisun_gtr_nismo = {} for k, x in pairs(Data.nisun_gtr) do if not k:match("^Wiper") then Data.nisun_gtr_nismo[k] = x end end -- (a trim on the R35's body: the wipers are cut there)
local tested, moved = 0, {}
for id, d in pairs(CUT) do
	local model = make("Model", id, cars)
	model:SetAttribute("CarId", id)
	local root = make("Part", "Root", model, { CFrame = CFrame.new(300, 7, -40) * CFrame.Angles(0.1, 2, 0.05), AssemblyLinearVelocity = V() })
	model.PrimaryPart = root
	local skin = make("Model", "Skin", model)
	local by, steer = {}, {}
	local mount = CFrame.new(-1.2, 0.6, -1) * CFrame.Angles(-0.3, 0, 0)
	for _, row in ipairs(d.rows) do
		if row.what ~= "" then
			check(Data[id] and (Data[id][row.what] or row.what == "Column"), id .. " " .. row.what .. " has no row in CarMovesData")
			local p, piv = pieceFor(row, skin, root)
			local hint = row.boxes and row.boxes[1][8] or ""
			if hint:sub(1, 13) == "SteeringWheel" and not row.fix then -- (it turns with the wheel: Driving poses it)
				local e = { part = p, offset = mount:Inverse() * (root.CFrame:Inverse() * p.CFrame) }
				p:SetAttribute("SteerOffset", e.offset)
				steer[#steer + 1] = e
				by[row.what] = by[row.what] or { p = p, piv = piv, wheel = e }
			else
				by[row.what] = by[row.what] or { p = p, piv = piv }
			end
		end
	end
	for what in pairs(Data[id] or {}) do
		check(by[what] or NEWCABIN[id] and what:match("^Paddle") or NEWCABIN[id] and what:match("^Stalk") or NEWCABIN[id] and what:match("^Pedal") or NEWCABIN[id] and (what == "Lever" or what == "Handbrake"), id .. " " .. what .. " is in CarMovesData but is never cut")
	end
	local s = { model = model, localSteer = steer, throttleIn = 0, brakeIn = 0, gear = "1", manual = true, blinker = "", beam = "off", engineOn = true, tailBrake = false }
	local function run(sec, wet) for _ = 1, math.ceil(sec * 60) do tick(1 / 60) CarMoves.drive(s, 1 / 60, wet or 0, true) end end
	run(1)
	for _, k in ipairs(skin:GetChildren()) do
		if k:GetAttribute("Move") ~= "Lever" then check(not k:FindFirstChildOfClass("Motor6D"), id .. " " .. k:GetAttribute("Move") .. " moves in a standing car") end
	end
	local function now_(what, point) return where(root, by[what].p, point) end
	-- wipers: the tip climbs the glass, stays as far from its hinge, and lies down again
	for _, w in ipairs({ "Wiper1", "Wiper2" }) do
		local row = Data[id] and Data[id][w]
		if row then
			local tip = by[w].piv + V(row.tip[1], row.tip[2], row.tip[3])
			local best = -1
			for _ = 1, 80 do
				run(1 / 60, 0.9)
				local q = now_(w, tip)
				best = math.max(best, q.Y - tip.Y)
				check(near((q - by[w].piv).Magnitude, (tip - by[w].piv).Magnitude, 0.01), id .. " " .. w .. " leaves its hinge")
			end
			check(best > 0.2, id .. " " .. w .. " does not climb the glass: " .. best)
			run(3, 0)
			check(not heard.WiperSweep, "a sound that is not there yet is asked for")
			check((now_(w, tip) - tip).Magnitude < 1e-4, id .. " " .. w .. " does not park")
			moved[w] = (moved[w] or 0) + 1
		end
	end
	-- pedals: the pad goes forward
	for what, field in pairs({ PedalGas = "throttleIn", PedalBrake = "brakeIn", PedalClutch = "clutch" }) do
		if by[what] and Data[id][what] then
			local b = nil
			for _, r in ipairs(d.rows) do if r.what == what then for _, x in ipairs(r.boxes) do if not b or x[2] < b[2] then b = x end end end end
			local hung = by[what].piv.Y > (b[2] + b[5]) / 2
			local pad = V((b[1] + b[4]) / 2, hung and b[2] or b[5], (b[3] + b[6]) / 2)
			local zero = s[field]
			s[field] = what == "PedalClutch" and true or 1
			run(0.3)
			local q = now_(what, pad)
			check(q.Z < pad.Z - 0.01 and pad.Z - q.Z < 0.4, id .. " " .. what .. " goes the wrong way or too far: " .. (q.Z - pad.Z))
			s[field] = zero
			run(0.3)
			check((now_(what, pad) - pad).Magnitude < 1e-4, id .. " " .. what .. " stays down")
			moved[what] = (moved[what] or 0) + 1
		end
	end
	-- a gear up: the right paddle to the driver and back
	if by.PaddleR then
		local e = by.PaddleR.wheel
		local first = e and e.offset
		local pad = V(by.PaddleR.piv.X + 0.4, by.PaddleR.piv.Y, by.PaddleR.piv.Z)
		local most, left = 0, 0
		s.gear = "2"
		for _ = 1, 30 do
			run(1 / 60)
			local q = e and (mount * e.offset) * ((root.CFrame:Inverse() * by.PaddleR.p.CFrame):Inverse() * pad) or now_("PaddleR", pad)
			most = math.max(most, q.Z - pad.Z)
		end
		check(most > 0.01, id .. " right paddle does not come to the driver: " .. most)
		if e then check((e.offset.Position - first.Position).Magnitude < 1e-6, id .. " paddle does not go back") end
		moved.Paddle = (moved.Paddle or 0) + 1
	end
	-- the wing: up at speed, up on the brake, flat at the end
	local row = Data[id] and Data[id].Wing
	if row then
		local back = by.Wing.piv + V(0, 0, 0.8)
		local function speed(kmh) root.AssemblyLinearVelocity = V(0, 0, -kmh / 1.609 * 1.6) end
		speed(row.at.up - 5) run(3)
		check((now_("Wing", back) - back).Magnitude < 1e-4, id .. " wing is up too early")
		speed(row.at.up + 5) run(3)
		check(now_("Wing", back).Y > back.Y + 0.05, id .. " wing does not rise")
		if row.at.brake then
			s.brakeIn = 1
			speed(row.at.brake + 30) run(0.6)
			check(now_("Wing", back).Y > back.Y + 0.4, id .. " air brake")
			s.brakeIn = 0
		end
		speed(0) run(4)
		check((now_("Wing", back) - back).Magnitude < 1e-4, id .. " wing does not lie flat again")
		check(heard.WingUp and heard.WingDown, "wing sounds")
		moved.Wing = (moved.Wing or 0) + 1
	end
	if by.PopL then
		local q = V(by.PopL.piv.X, by.PopL.piv.Y, by.PopL.piv.Z + 0.9)
		s.beam = "low" run(1.2)
		check(now_("PopL", q).Y > q.Y + 0.3 or now_("PopL", V(q.X, q.Y, q.Z - 1.8)).Y > q.Y + 0.3, id .. " lamp does not pop up")
		s.beam = "off" run(1.2)
		check((now_("PopL", q) - q).Magnitude < 1e-4, id .. " lamp does not close")
		moved.Pop = (moved.Pop or 0) + 1
	end
	-- the new insides: which way each piece goes (a stalk with the wheel's turn, a grip up, the lever's knob to its gate, a paddle to you)
	local fresh = {}
	for _, r in ipairs(d.rows) do if r.fresh then fresh[r.what] = r.boxes[1] end end
	if next(fresh) then
		local function far(what) -- the corner of the piece's box farthest from its hinge
			local b, p, best = fresh[what], by[what].piv, nil
			for _, x in ipairs({ b[1], b[4] }) do for _, y in ipairs({ b[2], b[5] }) do for _, z in ipairs({ b[3], b[6] }) do
				local q = V(x, y, z) if not best or (q - p).Magnitude > (best - p).Magnitude then best = q end
			end end end
			return best
		end
		local function goes(what, dir, how, set, wet)
			if not fresh[what] then return end
			for k, v in pairs(set) do s[k] = v end
			run(0.1, wet)
			run(0.4, wet)
			local q = far(what)
			local way = now_(what, q) - q
			check(way:Dot(dir) > 0.01, id .. " " .. what .. " goes the wrong way: " .. how .. " " .. tostring(way))
			s.blinker, s.beam, s.parkBrake, s.gear = "", "off", false, "N"
			run(3)
			check((now_(what, q) - q).Magnitude < 1e-3 or what == "Lever", id .. " " .. what .. " stays there after " .. how)
			moved["new " .. what] = (moved["new " .. what] or 0) + 1
		end
		local right = fresh.StalkTurn and (fresh.StalkTurn[1] + fresh.StalkTurn[4]) / 2 > by.StalkTurn.piv.X
		goes("StalkTurn", V(0, right and -1 or 1, 0), "right indicator", { blinker = "R" })
		goes("StalkTurn", V(0, right and 1 or -1, 0), "left indicator", { blinker = "L" })
		goes("StalkTurn", V(0, 0, -1), "high beam", { beam = "high" })
		goes("StalkWipe", V(0, -1, 0), "wipers", {}, 0.9)
		goes("Handbrake", V(0, 1, 0), "parked", { parkBrake = true })
		if Data[id].Lever and Data[id].Lever.drv == "shift" then
			goes("Lever", V(0, 0, -1), "first gear", { gear = "1" })
			goes("Lever", V(0, 0, 1), "second gear", { gear = "2" })
		else
			goes("Lever", V(0, 0, 1), "R", { gear = "R" })
		end
	end
	s.blinker, s.parkBrake, s.gear = "R", true, "R"
	run(0.5)
	s.blinker, s.parkBrake, s.gear = "", false, "1"
	run(0.5)
	for _, what in ipairs({ "StalkTurn", "Handbrake" }) do
		if by[what] then
			local q = by[what].piv + V(0.3, 0.2, -0.3)
			check((now_(what, q) - q).Magnitude < 1e-4, id .. " " .. what .. " does not come back")
			moved[what] = (moved[what] or 0) + 1
		end
	end
	tested = tested + 1
	model.Parent = nil
end

------------------------------------------------ 2b. the sounds: when, how often, and from where (nil = your own car, everywhere)
do
	local has, play, log = mods.SoundPlay.has, mods.Audio.play, {}
	mods.SoundPlay.has = function() return true end
	mods.Audio.play = function(k, v, sp, at) log[#log + 1] = { k = k, v = v, sp = sp, at = at } end
	local function said(k) local n, last = 0, nil for _, e in ipairs(log) do if e.k == k then n, last = n + 1, e end end return n, last end
	local wiper = nil
	for _, rows in pairs(Data) do if type(rows) == "table" and rows.Wiper1 then wiper = rows.Wiper1 break end end
	Data.soundcar = { Lever = { drv = "select" }, Handbrake = { deg = 20 }, PopL = { deg = -50 }, PopR = { deg = -50 }, Wiper1 = wiper, Wing = { at = { up = 95, down = 60, brake = 95 }, pose = { rest = { 0, 0, 0 }, up = { 0, 0.2, 0 }, brake = { 30, 0.2, 0 } } } }
	local function sounder()
		local model = make("Model", "soundcar", cars)
		model:SetAttribute("CarId", "soundcar")
		local root = make("Part", "Root", model, { CFrame = CFrame.new(0, 2, 0), AssemblyLinearVelocity = V() })
		model.PrimaryPart = root
		local skin = make("Model", "Skin", model)
		for what in pairs(Data.soundcar) do pieceFor({ what = what, piv = { 0, 0, 0 } }, skin, root) end
		return model, root
	end
	local model, root = sounder()
	local s = { model = model, localSteer = {}, gear = "N", manual = false, blinker = "", beam = "low", engineOn = true, parkBrake = true }
	local function run(sec, wet, inside) for _ = 1, math.ceil(sec * 60) do tick(1 / 60) CarMoves.drive(s, 1 / 60, wet or 0, inside) end end
	run(2)
	check(#log == 0, "getting in makes a moving-part sound: " .. (log[1] and log[1].k or ""))
	s.beam = "off" run(1.2) s.beam = "low" run(1.2)
	check(said("LampPop") == 2 and select(2, said("LampPop")).at == nil, "pop-up lamps: once down, once up: " .. said("LampPop"))
	s.parkBrake = false run(0.5)
	check(said("HandbrakeDown") == 1 and said("HandbrakeUp") == 0 and said("LeverShift") == 1, "handbrake off, lever out of P")
	s.gear = "1" run(0.3)
	local n = said("LeverShift")
	for _, g in ipairs({ "2", "3", "4", "3" }) do s.gear = g run(0.3) end
	check(n == 2 and said("LeverShift") == n, "an automatic's lever clicks while it stays in D")
	run(3, 0.9, false)
	check(said("WiperSweep") == 0, "wipers heard from outside")
	run(3, 0.9, true)
	check(said("WiperSweep") >= 3 and said("WiperSweep") <= 4 and select(2, said("WiperSweep")).at == nil, "one sound a stroke: " .. said("WiperSweep"))
	root.AssemblyLinearVelocity = V(0, 0, -120) run(2) root.AssemblyLinearVelocity = V() run(3)
	check(said("WingUp") == 1 and said("WingDown") == 1 and select(2, said("WingUp")).at == nil, "wing: once up, once down")
	model.Parent = nil
	-- somebody else's car: its lamps are heard from the car, softer; its wing not; nothing when it is first seen with its lamps up
	log = {}
	now = now + 5
	model, root = sounder()
	model:SetAttribute("Beam", "low") model:SetAttribute("Brake", true)
	root.AssemblyLinearVelocity = V(0, 0, -120)
	for _ = 1, 120 do tick(1 / 60) end
	check(#log == 0, "a car that comes into view makes a sound: " .. (log[1] and log[1].k or ""))
	model:SetAttribute("Beam", "off")
	for _ = 1, 90 do tick(1 / 60) end
	local k, e = said("LampPop")
	check(k == 1 and #log == 1 and e.at == root and e.v < 0.4, "somebody else's lamps: once, from the car, softer")
	model.Parent = nil
	Data.soundcar = nil
	mods.SoundPlay.has, mods.Audio.play = has, play
end

------------------------------------------------ 3. the arc on the glass lies where the blade goes
do
	CarMoves.IMAGES.Film, CarMoves.IMAGES.Arc = "a", "b"
	for id, d in pairs(CUT) do
		local row1 = Data[id] and Data[id].Wiper1
		if row1 then
			local model = make("Model", id, cars)
			model:SetAttribute("CarId", id)
			local root = make("Part", "Root", model, { CFrame = CFrame.new(5, 5, 5) * CFrame.Angles(0, 1, 0), AssemblyLinearVelocity = V() })
			model.PrimaryPart = root
			local skin = make("Model", "Skin", model)
			local pivs = {}
			local had = {} -- (a wiper can be cut in two rows: one arc)
			for _, row in ipairs(d.rows) do if row.what:sub(1, 5) == "Wiper" then local _, v = pieceFor(row, skin, root) if not had[row.what] then had[row.what] = true pivs[#pivs + 1] = { what = row.what, v = v } end end end
			table.sort(pivs, function(a, b) return a.what < b.what end) -- (the arcs come Wiper1, Wiper2, whichever is cut first)
			local n = V(row1.axis[1] * 0, row1.axis[2], row1.axis[3]).Unit
			local c = pivs[1].v + V(-pivs[1].v.X, 0.9, 1.2)
			local plate = make("Part", "Glass", nil, { Size = V(5, 2.8, 0.05), CFrame = root.CFrame * CFrame.lookAt(c, c + n) })
			local gui, im = make("SurfaceGui", "Film"), make("ImageLabel", "I", nil, { ImageTransparency = 0.3 })
			CarMoves.film(model, plate, gui, im)
			check(#gui.kids == #pivs, id .. " arcs: " .. #gui.kids)
			for i, k in ipairs(gui.kids) do
				local e = pivs[i]
				local row = Data[id][e.what]
				-- the tip half way, on the plate, against the middle of the drawn arc
				local tip = V(row.tip[1], row.tip[2], row.tip[3])
				local half = CFrame.fromAxisAngle(V(row.axis[1], row.axis[2], row.axis[3]), math.rad(row.sweep / 2)) * tip
				local px = 1024 / 5
				local on = plate.CFrame:PointToObjectSpace(root.CFrame * (e.v + half))
				local x, y = 512 + on.X * px, gui.CanvasSize.Y / 2 - on.Y * px
				local dx, dy = x - k.Position[2], -(y - k.Position[4])
				local a = math.deg(math.atan(dy, dx)) + (k.Rotation or 0) -- (in the picture)
				if k.ImageRectSize then a = 180 - a end
				a = (a + 180) % 360 - 180
				check(math.abs(a - math.abs(row.sweep) / 2) < 12, id .. " " .. e.what .. " arc is turned wrong: " .. a)
				local r = math.sqrt(dx * dx + dy * dy) / px
				check(math.abs(r - k.Size[2] / 2 / px) < 0.3, id .. " " .. e.what .. " arc is not as wide as the blade: " .. r .. " / " .. k.Size[2] / 2 / px)
			end
			model.Parent = nil
		end
	end
end

------------------------------------------------ 4. lamps: a parked car, its owner, bulbs and LEDs
local function lampCar(id, extra)
	local model = make("Model", id, cars)
	model:SetAttribute("CarId", id)
	model:SetAttribute("Owner", 7)
	local root = make("Part", "Root", model, { CFrame = CFrame.new(0, 2, 0), Size = V(1, 1, 1), AssemblyLinearVelocity = V() })
	model.PrimaryPart = root
	local skin = make("Model", "Skin", model)
	local parts = {}
	local function lamp(name, at)
		local p = make("MeshPart", name, skin, { CFrame = CFrame.new(at), Size = V(0.5, 0.3, 0.2), Transparency = 1, Color = Color3.new(), Material = Enum.Material.Neon })
		p:SetAttribute("SrcName", name)
		parts[name] = parts[name] or p
		return p
	end
	for _, s in ipairs({ "L", "R" }) do
		local x = s == "L" and -2 or 2
		lamp("LampFx_HeadCore" .. s, V(x, 2, -6)) lamp("LampFx_HeadGlass" .. s, V(x, 2, -6.1)) lamp("LampFx_TurnF" .. s, V(x, 2, -6))
		lamp("LampFx_TurnR" .. s, V(x, 2, 6)) lamp("LampFx_Rev" .. s, V(x, 2, 6))
		local t = lamp("LampFx_Tail" .. s, V(x, 2, 6))
		t:SetAttribute("TailLight", true) t:SetAttribute("TailOff", 0.3) t:SetAttribute("Solid", true)
	end
	make("Part", "PlateBack", skin, { CFrame = CFrame.new(0, 1.5, 6.5), Size = V(1.5, 0.4, 0.05) })
	for _, n in ipairs(extra or {}) do lamp(n[1], n[2]) end
	return model, parts
end
local hum = make("Humanoid", "Humanoid")
local char = make("Model", "Me")
hum.Parent = char
local hrp = make("Part", "HumanoidRootPart", char, { CFrame = CFrame.new(60, 2, 0) })
me.Character = char
local seq = {}
for i = 1, 6 do seq[i] = { "LampFx_SeqRL" .. i, V(-1 - i * 0.15, 2, 6) } seq[i + 6] = { "LampFx_SeqRR" .. i, V(1 + i * 0.15, 2, 6) } end
seq[13], seq[14] = { "LampFx_Stop", V(0, 3, 5) }, { "LampFx_MirrorTurnL", V(-3, 2.6, -1) }
for _, id in ipairs({ "audy_r8_4s", "lambrini_huracan", "ronin_cp9a", "toyoka_ae86" }) do
	local model, P = lampCar(id, seq)
	local function wait(s, f) for _ = 1, math.ceil(s * 60) do tick(1 / 60) if f then f() end end end
	hrp.CFrame = CFrame.new(60, 2, 0)
	wait(2)
	check(P.LampFx_TurnFL.Transparency == 1 and P.LampFx_HeadCoreL.Transparency == 1 and P.LampFx_TailL.Transparency == 1, id .. " lamps on at a parked car")
	-- the owner comes
	heard = {}
	hrp.CFrame = CFrame.new(8, 2, 0)
	local blinks, on, strips = 0, false, 0
	wait(3, function()
		local lit = P.LampFx_TurnFR.Transparency < 1 and P.LampFx_TurnFR.Color.R > 0.6
		if lit and not on then blinks = blinks + 1 end
		on = lit
		strips = math.max(strips, P.LampFx_HeadCoreL.Transparency < 1 and P.LampFx_HeadCoreL.Color.B or 0)
	end)
	if id == "toyoka_ae86" then
		check(blinks == 0 and not heard.CarUnlock, "the AE86 has no remote key")
	else
		check(blinks == 2 and heard.CarUnlock == 1, id .. " unlock blinks: " .. blinks)
		check((strips > 0.3) == (id == "lambrini_huracan"), id .. " daytime strips in the show: " .. strips)
		check(P.LampFx_TailL.Transparency == 0, id .. " tail follows the unlock")
		wait(13)
		check(P.LampFx_TailL.Transparency == 1 and P.LampFx_HeadCoreL.Transparency == 1, id .. " lamps stay on for ever after an unlock")
		blinks = 0
		hrp.CFrame = CFrame.new(40, 2, 0)
		wait(3, function() local lit = P.LampFx_TurnFR.Transparency < 1 and P.LampFx_TurnFR.Color.R > 0.6 if lit and not on then blinks = blinks + 1 end on = lit end)
		check(blinks == 1 and heard.CarLock == 1 and P.LampFx_TurnFR.Transparency == 1 and P.LampFx_TailL.Transparency == 1, id .. " lock: " .. blinks)
	end
	-- driving it: left indicator, brake, low beam at night
	hum.SeatPart = make("Seat", "Seat", model)
	services.Lighting.ClockTime = 22
	local most, first, rear = 0, 0, {}
	local s = { model = model, localSteer = {}, gear = "1", blinker = "L", beam = "low", engineOn = true, tailBrake = true }
	local lamp, t0, last = P.LampFx_TurnRL, nil, false
	local levels = {}
	for i = 1, 60 do
		local phase = (i / 60) % 0.8 < 0.4
		CarLamps.drive(model, "low", "L", phase, false)
		CarMoves.drive(s, 1 / 60, 0)
		tick(1 / 60)
		if lamp.Transparency < 1 then levels[#levels + 1] = lamp.Color.R end
		local n = 0
		for k = 1, 6 do if P["LampFx_SeqRL" .. k].Transparency < 1 then n = n + 1 end end
		if n > 0 and #rear < 40 and (rear[#rear] or 0) ~= n then rear[#rear + 1] = n end
	end
	check(P.LampFx_HeadCoreL.Transparency == 0 and P.LampFx_Stop.Transparency == 0, id .. " low beam and third brake lamp")
	check(near(P.LampFx_Stop.Color.R, 1), id .. " third brake lamp is not full red")
	check(P.LampFx_MirrorTurnL.Transparency == 1 or P.LampFx_MirrorTurnL.Color.R > 0.19, id .. " mirror indicator")
	local pl = model.PrimaryPart:FindFirstChild("PlateLamp")
	check(pl and pl.kids[1].Enabled == true, id .. " number plate lamp at night")
	if id == "audy_r8_4s" then
		check(#levels == 0 and rear[1] and rear[1] < rear[2] and rear[2] < rear[3], "R8: the rear indicator runs, its whole lens stays dark")
	end
	s.tailBrake, s.blinker = false, ""
	for _ = 1, 40 do CarLamps.drive(model, "off", "", false, false) CarMoves.drive(s, 1 / 60, 0) tick(1 / 60) end
	check(P.LampFx_Stop.Transparency == 1 and P.LampFx_HeadCoreL.Transparency == 1 and lamp.Transparency == 1 and P.LampFx_SeqRL6.Transparency == 1 and not pl.kids[1].Enabled, id .. " a lamp stays on")
	CarLamps.drive(nil, "off", "", false, false)
	services.Lighting.ClockTime = 13
	hum.SeatPart = nil
	model.Parent = nil
end
-- pop-up lamps: the lamp and glass on the unit are the headlamps (halo and beam hang on them), the bumper's rest and everything in a
-- shut unit stay dark; whichever part comes first
for _, order in ipairs({ false, true }) do
	local extra = {}
	for _, s in ipairs({ "L", "R" }) do
		local x = s == "L" and -2 or 2
		extra[#extra + 1] = { "LampFx_PopCore" .. s, V(x, 3, -5) }
		extra[#extra + 1] = { "LampFx_PopGlass" .. s, V(x, 3, -5.1) }
	end
	local model, P = lampCar("lambrini_countach", extra)
	if order then
		local kids = model:FindFirstChild("Skin").kids
		for i = 1, #kids // 2 do kids[i], kids[#kids + 1 - i] = kids[#kids + 1 - i], kids[i] end
	end
	services.Lighting.ClockTime = 22
	hum.SeatPart = make("Seat", "Seat", model)
	local function drive(up, beam) LampLife.raised[model] = up for _ = 1, 40 do CarLamps.drive(model, beam, "", false, false) tick(1 / 60) end end
	local function lit(n) return P[n].Transparency < 1 end
	local t = "pop-ups" .. (order and " (other order)" or "") .. ": "
	drive(0, "low")
	check(not lit("LampFx_PopCoreL") and not lit("LampFx_PopGlassR") and not lit("LampFx_HeadCoreL"), t .. "lit while shut")
	drive(0.5, "high")
	check(not lit("LampFx_PopCoreL") and not lit("LampFx_PopCoreR"), t .. "lit half way")
	drive(1, "low")
	check(lit("LampFx_PopCoreL") and lit("LampFx_PopCoreR"), t .. "dark while up")
	check(not lit("LampFx_HeadCoreL") and not lit("LampFx_HeadGlassL") and not lit("LampFx_HeadCoreR"), t .. "the bumper's rest shines too")
	drive(0.3, "low")
	check(not lit("LampFx_PopCoreL"), t .. "still lit on the way down")
	CarLamps.drive(nil, "off", "", false, false)
	services.Lighting.ClockTime = 13
	hum.SeatPart = nil
	model.Parent = nil
end
-- bulbs glow up and die away, LEDs switch (Driving's painter gives the look, LampLife the way there)
for _, e in ipairs({ { "ronin_cp9a", true }, { "audy_r8_4s", false } }) do
	local _, P = lampCar(e[1])
	local t = P.LampFx_TailL
	local red = Color3.new(1, 0, 0)
	local function paint(list, on) for _, p in ipairs(list) do p.Color = red p.Transparency = on and 0 or 1 end end
	LampLife.tails(paint, { t }, true)
	check((t.Color.R < 0.5) == e[2] and t.Transparency == 0, e[1] .. " tail lamp comes on wrong")
	for _ = 1, 5 do tick(1 / 60) end
	local mid = t.Color.R
	for _ = 1, 10 do tick(1 / 60) end
	check(t.Color.R == 1 and (mid < 1) == e[2], e[1] .. " tail lamp half way: " .. mid)
	LampLife.tails(paint, { t }, false)
	check((t.Transparency < 1) == e[2], e[1] .. " tail lamp goes out wrong")
	for _ = 1, 12 do tick(1 / 60) end
	check(t.Transparency == 1, e[1] .. " tail lamp stays on")
end

-- (28 Dec) LampLife.LOOK reaches the lamps: the low beam's shape, the small glow, the white light while reversing
do
	local LOOK = LampLife.LOOK
	local model, P = lampCar("bnw_330i_g20")
	services.Lighting.ClockTime = 22
	hum.SeatPart = make("Seat", "Seat", model)
	local at = make("Attachment", "TailRoadGlow", model.PrimaryPart)
	local l = make("SpotLight", "TailRoadGlow", at, { Color = LOOK.RoadGlow.colour, Range = LOOK.RoadGlow.range })
	local function run(rev) for _ = 1, 30 do CarLamps.drive(model, "low", "", false, rev) tick(1 / 60) end end
	run(false)
	local low = {}
	for _, d in ipairs(model.PrimaryPart.kids) do
		local s = d.Name == "LampLow" and d:FindFirstChildOfClass("SpotLight")
		if s then low[#low + 1] = d check(s.Angle == LOOK.Low.angle and s.Brightness == LOOK.Low.b, "low beam not LOOK's") end
	end
	check(#low == 2, "low beams: " .. #low)
	for _, d in ipairs(low) do
		local v = d.CFrame.LookVector
		check(math.abs(math.deg(math.asin(v.Y)) - LOOK.Low.tilt) < 0.01, "low beam's tilt")
		check(v.X * d.CFrame.Position.X > 0, "low beam doesn't turn outwards")
	end
	check(l.Color == LOOK.RoadGlow.colour, "road light not red")
	run(true)
	check(l.Color == LOOK.RevLed and l.Range == LOOK.RevRange, "road light not white in reverse")
	LampLife.brake(model, true) run(true)
	check(l.Color == LOOK.RoadGlow.colour and l.Range == LOOK.RoadGlow.range, "road light not red on the brake")
	LampLife.brake(model, false) run(false)
	CarLamps.drive(nil, "off", "", false, false)
	services.Lighting.ClockTime = 13
	hum.SeatPart = nil
	model.Parent = nil
end

------------------------------------------------ 5. the cutter
dofile(arg[2])(DIR, check, make, V)

local n = {}
for k, v in pairs(moved) do n[#n + 1] = k .. " " .. v end
table.sort(n)
print(string.format("%d cars driven: %s", tested, table.concat(n, ", ")))
print(string.format("%d checks, %d bad", checks, bad))
os.exit(bad == 0)
