-- The offline stage for CarScreens: tools/ui_pack/roblox.lua plus real CFrames and a car. Used by screens_test.py
local R = ROBLOX -- (loaded by screens_test.py)
bit32.btest = function(a, b) return bit32.band(math.tointeger(a), math.tointeger(b)) ~= 0 end
local F = { kind = "CFrame" }
local function mk(x, y, z, m) return setmetatable({ x = x, y = y, z = z, m = m }, F) end
local ID = { 1, 0, 0, 0, 1, 0, 0, 0, 1 }
local function rot(m, a) return Vector3.new(m[1] * a.X + m[2] * a.Y + m[3] * a.Z, m[4] * a.X + m[5] * a.Y + m[6] * a.Z, m[7] * a.X + m[8] * a.Y + m[9] * a.Z) end
local function tr(m) return { m[1], m[4], m[7], m[2], m[5], m[8], m[3], m[6], m[9] } end
F.__index = function(c, k)
	if k == "Position" then return Vector3.new(c.x, c.y, c.z) end
	if k == "X" or k == "Y" or k == "Z" then return rawget(c, k:lower()) end
	local m = rawget(c, "m")
	if k == "LookVector" then return Vector3.new(-m[3], -m[6], -m[9]) end
	if k == "RightVector" then return Vector3.new(m[1], m[4], m[7]) end
	if k == "UpVector" then return Vector3.new(m[2], m[5], m[8]) end
	if k == "Inverse" then return function(a) local t = tr(a.m) local p = rot(t, Vector3.new(-a.x, -a.y, -a.z)) return mk(p.X, p.Y, p.Z, t) end end
	if k == "PointToObjectSpace" then return function(a, p) return rot(tr(a.m), p - a.Position) end end
	if k == "VectorToObjectSpace" then return function(a, p) return rot(tr(a.m), p) end end
	if k == "PointToWorldSpace" then return function(a, p) return rot(a.m, p) + a.Position end end
	return F[k]
end
F.__mul = function(a, b)
	if getmetatable(b) ~= F then return rot(a.m, b) + a.Position end
	local p, m, n, o = rot(a.m, b.Position) + a.Position, a.m, b.m, {}
	for i = 0, 2 do for j = 1, 3 do o[i * 3 + j] = m[i * 3 + 1] * n[j] + m[i * 3 + 2] * n[3 + j] + m[i * 3 + 3] * n[6 + j] end end
	return mk(p.X, p.Y, p.Z, o)
end
F.__add = function(a, b) return mk(a.x + b.X, a.y + b.Y, a.z + b.Z, a.m) end
CFrame = {
	new = function(x, y, z) if type(x) == "table" then return mk(x.X, x.Y, x.Z, ID) end return mk(x or 0, y or 0, z or 0, ID) end,
	Angles = function(a, b, c)
		local ca, sa, cb, sb, cc, sc = math.cos(a), math.sin(a), math.cos(b), math.sin(b), math.cos(c), math.sin(c)
		return mk(0, 0, 0, { cb * cc, -cb * sc, sb, sa * sb * cc + ca * sc, ca * cc - sa * sb * sc, -sa * cb, sa * sc - ca * sb * cc, sa * cc + ca * sb * sc, ca * cb })
	end,
	lookAt = function(p, at, up)
		local z = (p - at).Unit
		local x = up:Cross(z).Unit
		local y = z:Cross(x)
		return mk(p.X, p.Y, p.Z, { x.X, y.X, z.X, x.Y, y.Y, z.Y, x.Z, y.Z, z.Z })
	end,
}
CFrame.identity = CFrame.new()
local wasType = typeof
typeof = function(v) if getmetatable(v) == F then return "CFrame" end return wasType(v) end

local new = Instance.new
Instance.new = function(c, parent) local o = new(c, parent) if c == "WeldConstraint" or c == "Motor6D" or c == "SurfaceGui" then o.p._loose = true end if c == "Part" then o.p.HasTag = function(p, tag) return p.p._tag == tag end end return o end

local mods = {}
local function module(name, value) local m = Instance.new("ModuleScript") m.Name = name mods[m] = value return m end
R.module = module
local client, shared = Instance.new("Folder"), Instance.new("Folder")
shared.Name = "Shared"
R.repl.p.Name = "ReplicatedStorage"
shared.Parent = R.repl
local RS = R.services.ReplicatedStorage
R.services.ReplicatedStorage = R.repl
R.world = { hour = 12, night = 0, rain = false, station = "LO-FI CITY", low = false, near = {}, sounds = {}, ray = nil, engine = nil }
local Wd = R.world
module("Config", { Radio = { Stations = { { name = "MIDNIGHT FM" }, { name = "LO-FI CITY" }, { name = "DRIFT PHONK" }, { name = "CLUB RUSH" } } }, Sounds = {} }).Parent = shared
module("SoundBank", { get = function(k) return Wd.known and { k } or nil end }).Parent = shared
module("LivePush", function() return 0 end).Parent = shared
module("Audio", { stationName = function() return Wd.station end, play = function(k) table.insert(Wd.sounds, k) end }).Parent = client
module("DayCycle", { hour = function() return Wd.hour end, night = function() return Wd.night end }).Parent = client
module("Weather", { isRaining = function() return Wd.rain end }).Parent = client
module("LowEnd", setmetatable({}, { __index = function(_, k) return k == "on" and Wd.low or nil end })).Parent = client
module("Traffic", { near = function() return Wd.near end }).Parent = client
R.engine = { now = nil }
module("EngineSim", R.engine).Parent = client
local function file(name) local m = Instance.new("ModuleScript") m.Name = name mods[m] = { file = name } return m end
file("CarScreensData").Parent = client
file("YangonMapArt").Parent = client
file("CarScreens").Parent = client
local done = {}
require = function(m)
	local v = assert(mods[m], "not a module")
	if type(v) == "table" and v.file then
		if done[m] == nil then
			done[m] = assert(load(SRC[v.file], "@" .. v.file, "t", setmetatable({ script = m }, { __index = _G })))()
		end
		return done[m]
	end
	return v
end
R.client = client
R.mod = function(name) return require(client:FindFirstChild(name)) end

-- a car: root, the skin with a door on each side, the measured attributes
function R.car(id, mount, eye, doors)
	local m = Instance.new("Model")
	m.Name = "Car"
	m.p.GetExtentsSize = function() return Vector3.new(6, 4, 15) end
	local root = Instance.new("Part")
	root.Name = "Root"
	root.p.CFrame = CFrame.new(20000, 5, 20000) * CFrame.Angles(0, 0.7, 0)
	root.p.Position = root.p.CFrame.Position
	root.p.Size = Vector3.new(6, 1, 14)
	root.Parent = m
	m.p.PrimaryPart = root
	local skin = Instance.new("Model")
	skin.Name = "Skin"
	skin.Parent = m
	for _, n in { "Body_Paint", "Body_ScreenLit", "Body_Screen3", "Body_Cabin_Screen" } do
		local p = Instance.new("Part")
		p.Name = n
		p.p.Size = Vector3.new(6, 3, 14)
		p.p.Color = Color3.fromRGB(70, 90, 120)
		p.p.LocalTransparencyModifier = 0
		p.Parent = skin
	end
	if doors then
		for i, side in { "L", "R" } do
			local h = Instance.new("Part")
			h.Name = "SkinDoor" .. side
			local c0 = CFrame.new(if_(i == 1, -2.8, 2.8), 0, -2)
			h.p.CFrame = root.CFrame * c0
			h.Parent = skin
			local j = Instance.new("Motor6D")
			j.Name = "SkinDoor" .. side
			j.p.Part1 = h
			j.p.C0 = c0
			j.Parent = root
		end
	end
	m:SetAttribute("CarId", id)
	m:SetAttribute("SteerMount", CFrame.new(mount[1], mount[2], mount[3]))
	m:SetAttribute("Eye", eye)
	return m
end
function if_(c, a, b) if c then return a end return b end
return R
