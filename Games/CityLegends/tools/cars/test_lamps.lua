-- test_lamps.lua: the game's own lamp scripts on every car, see test_lamps.py. arg: 1 = folder of converted files
local DIR = arg[1]
local bad, checks = 0, 0
local function check(ok, what)
	checks = checks + 1
	if not ok then bad = bad + 1 print("FAIL  " .. what) end
	return ok
end

------------------------------------------------ Roblox stand-ins
math.clamp = function(v, a, b) return math.max(a, math.min(b, v)) end
math.round = function(v) return math.floor(v + 0.5) end
function __iter(a, b, c) if type(a) == "table" then return next, a, nil end return a, b, c end
function __cat(a, b) return tostring(a):gsub("%.0$", "") .. tostring(b):gsub("%.0$", "") end
function __fmt(...) local o = {} for i, v in ipairs({ ... }) do o[i] = tostring(v) end return table.concat(o) end
table.clear = function(t) for k in pairs(t) do t[k] = nil end end
table.clone = function(t) local o = {} for k, v in pairs(t) do o[k] = v end return o end
table.find = function(t, x) for i, v in ipairs(t) do if v == x then return i end end end
table.freeze = function(t) return t end
-- anything the painting doesn't need: takes every call and gives itself
local any = setmetatable({}, {})
local am = getmetatable(any)
am.__index = function() return any end
am.__newindex = function() end
am.__call = function() return any end
for _, k in ipairs({ "add", "sub", "mul", "div", "unm" }) do am["__" .. k] = function() return any end end
am.__lt, am.__le = function() return false end, function() return false end
Vector3, Vector2, UDim2, UDim, CFrame, TweenInfo, ColorSequence, NumberSequence, NumberSequenceKeypoint, ColorSequenceKeypoint, Rect, Font, NumberRange, workspace, task, Random, DateTime =
	any, any, any, any, any, any, any, any, any, any, any, any, any, any, any, any, any
local c3 = { __eq = function(a, b) return a.R == b.R and a.G == b.G and a.B == b.B end }
c3.__index = { Lerp = function(a, b, t) return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t) end }
Color3 = { new = function(r, g, b) return setmetatable({ R = r or 0, G = g or 0, B = b or 0 }, c3) end, fromHex = function() return Color3.new() end, fromHSV = function() return Color3.new() end }
Color3.fromRGB = function(r, g, b) return Color3.new((r or 0) / 255, (g or 0) / 255, (b or 0) / 255) end
Enum = setmetatable({}, { __index = function(t, k) local e = setmetatable({}, { __index = function(q, n) local v = { Name = n } rawset(q, n, v) return v end }) rawset(t, k, e) return e end })
typeof = function(v) return type(v) == "table" and getmetatable(v) == c3 and "Color3" or type(v) end

local I = {}
I.__index = function(o, k) if k == "Parent" then return rawget(o, "P") end return I[k] end
I.__newindex = function(o, k, v)
	if k ~= "Parent" then rawset(o, k, v) return end
	if o.P then table.remove(o.P.kids, table.find(o.P.kids, o)) end
	rawset(o, "P", v)
	if v then table.insert(v.kids, o) end
end
Instance = { new = function(class) return setmetatable({ ClassName = class, Name = class, kids = {}, at = {} }, I) end }
function I:IsA(c) return self.ClassName == c or (c == "BasePart" and (self.ClassName == "MeshPart" or self.ClassName == "Part")) end
function I:GetChildren() return table.clone(self.kids) end
function I:GetDescendants() local out = {} local function go(o) for _, k in ipairs(o.kids) do out[#out + 1] = k go(k) end end go(self) return out end
function I:FindFirstChild(n) for _, k in ipairs(self.kids) do if k.Name == n then return k end end end
function I:FindFirstChildOfClass(n) for _, k in ipairs(self.kids) do if k.ClassName == n then return k end end end
function I:GetAttribute(k) return self.at[k] end
function I:SetAttribute(k, v) self.at[k] = v end

local folder = { WaitForChild = function(_, n) return n end }
folder.Parent = folder
script = folder
game = { GetService = function(_, n) return n == "ReplicatedStorage" and { WaitForChild = function() return folder end } or any end }

------------------------------------------------ the world: PlayerCars, a clock that can be put to noon or midnight, a heartbeat
Instance.new = (function(make) return function(c, p) local o = make(c) if p then o.Parent = p end return o end end)(Instance.new)
I.Destroy = function(o) o.Parent = nil end
I.Clone = function(o)
	local c = Instance.new(o.ClassName)
	for k, v in pairs(o) do if k ~= "P" and k ~= "kids" and k ~= "at" then rawset(c, k, v) end end
	c.at = table.clone(o.at)
	for _, k in ipairs(o.kids) do k:Clone().Parent = c end
	return c
end
I.__index = function(o, k) -- (a child by its name, as in Studio)
	if k == "Parent" then return rawget(o, "P") end
	if I[k] ~= nil then return I[k] end
	for _, c in ipairs(rawget(o, "kids") or {}) do if rawget(c, "Name") == k then return c end end
end
I.IsDescendantOf = function() return true end
I.FindFirstChildWhichIsA = function(o, c) for _, k in ipairs(o.kids) do if k:IsA(c) then return k end end end
local cars, lighting, beats = Instance.new("Folder"), { ClockTime = 12 }, {}
workspace = { GetAttribute = function() return nil end, FindFirstChild = function(_, n) return n == "PlayerCars" and cars or nil end, GetServerTimeNow = function() return 0 end }
local signal = { Connect = function(_, f) beats[#beats + 1] = f end }
game = { GetService = function(_, n)
	if n == "ReplicatedStorage" then return { WaitForChild = function() return folder end } end
	if n == "Lighting" then return lighting end
	if n == "RunService" then return { Heartbeat = signal, RenderStepped = signal, PreRender = signal, IsStudio = function() return false end, IsClient = function() return true end, IsServer = function() return false end } end
	return any
end }
local loaded, REAL = {}, { Config = true, Cars = true, CarMeta = true, CarFinish = true, CarLamps = true, LampLife = true }
function require(n)
	if not REAL[n] then return any end
	if loaded[n] == nil then loaded[n] = assert(loadfile(DIR .. "/" .. n .. ".lua"))() end
	return loaded[n]
end
local Lamps, Life, Finish = require("CarLamps"), require("LampLife"), require("CarFinish")
Life.show, Life.step = function() return false end, function() end -- (the unlock show and the extra lights have their own test: tools/moves/test_moves.py)

local STRIP = {} -- looked at against real photos: here the inner lamp is only the day strip. A new name needs a look first
for id in ("lambrini_huracan lambrini_performante lambrini_sto lambrini_sterrato lambrini_lp700 lambrini_lp750 lambrini_svj lambrini_svj63 lambrini_revuelto bentz_s680 bentz_gls bentz_cls63s bentz_cla45 bentz_g63"):gmatch("%S+") do STRIP[id] = true end

------------------------------------------------ a car as CarSkin builds it: the names, RED_PART and the shells
local function build(id, list)
	local model, skin = Instance.new("Model"), Instance.new("Model")
	model:SetAttribute("CarId", id)
	skin.Parent = model
	for _, p in ipairs(list) do
		local d = Instance.new("MeshPart")
		local red = Finish.RED_PART[id] == p.name
		d:SetAttribute("SrcName", red and "SeeThrough_Lens_Red" or p.name)
		d.Color, d.Transparency = Color3.fromRGB(p.colour[1], p.colour[2], p.colour[3]), p.alpha
		d.Material, d.MaterialVariant, d.TextureID, d.Reflectance, d.Size = Enum.Material.Plastic, "", "", 0, any
		if p.name:sub(1, 7) == "LampFx_" then
			d.Material, d.Transparency = Enum.Material.Neon, 1
			if p.name:sub(8, 11) == "Tail" then d:SetAttribute("RedOff", Finish.RED_SHELL[id]) d.back = true end
		elseif red or p.name:sub(1, 19) == "SeeThrough_Lens_Red" then
			d:SetAttribute("OwnLens", 0) d:SetAttribute("LensColour", d.Color) d:SetAttribute("LensMaterial", "Plastic")
		end
		d.Parent = skin
	end
	Finish.apply(id, skin) -- (before the car has its root: shadow and cabin light are not looked at here)
	model.PrimaryPart, model.Parent = Instance.new("Part"), cars
	return model, skin
end
local clock = 0
os.clock = function() return clock end
local function wait(seconds) for _ = 1, seconds * 12 do clock = clock + 0.1 for _, f in ipairs(beats) do f(0.1) end end end
local function isRed(c) return c.R > 0.3 and c.R > 4 * c.G and c.R > 4 * c.B end

local n, glow, red = 0, 0, 0
local CARS, ids = assert(loadfile(DIR .. "/list.lua"))(), {}
for id in pairs(CARS) do ids[#ids + 1] = id end
table.sort(ids)
for _, id in ipairs(ids) do
	local car = CARS[id]
	local model, skin = build(id, car.parts)
	local cores, shells = {}, {}
	for _, d in ipairs(skin:GetChildren()) do
		local s = d:GetAttribute("SrcName")
		if s:find("^LampFx_HeadCore") then cores[#cores + 1] = d end
		if s:find("^LampFx_HeadGlass") then shells[#shells + 1] = d end
	end
	local function lit(list) for _, d in ipairs(list) do if d.Transparency < 1 then return true end end return false end
	-- head, by day and by night, with the beam that Auto picks
	check(#cores >= 2, id .. ": no inner lamps in the parts file")
	lighting.ClockTime = 12
	check(Lamps.beamFor(false, false) == "off", id .. ": engine off, lamps not off")
	model:SetAttribute("Beam", Lamps.beamFor(true, false)) wait(1)
	local on = lit(cores) or lit(shells)
	check(on == (STRIP[id] == true), id .. (on and ": the whole headlamp glows white by day" or ": the day strip stays dark"))
	if on then glow = glow + 1 end
	for _, beam in ipairs({ "low", "high", "off" }) do
		model:SetAttribute("Beam", beam) wait(1)
		check(lit(cores) == (beam ~= "off"), id .. ": wrong on beam " .. beam)
	end
	lighting.ClockTime = 23
	model:SetAttribute("Beam", Lamps.beamFor(true, false)) wait(1)
	check(lit(cores), id .. ": dark at night on Auto")
	lighting.ClockTime = 12
	Lamps.beamFor(true, false)
	-- what lies over the lamp, and the tail lamps, all lamps off
	local back = false
	for _, d in ipairs(skin:GetChildren()) do
		local s = d:GetAttribute("SrcName")
		if s:find("^SeeThrough_Lens_Clear") then check(d.Transparency >= 0.9, id .. ": " .. s .. " is a dark film, the lamp behind it becomes a black hole") end
		if d.back then Finish.shellOff(d) end
		if (d.back or s:find("^SeeThrough_Lens_Red")) and d.Transparency < 0.6 and isRed(d.Color) then back = true end
		if s:find("^SeeThrough_Lens_Red") then check(d:GetAttribute("LensColour") == d.Color and d:GetAttribute("OwnLens") == d.Transparency or not Finish.NEW[id], id .. ": after braking the lens gets another look than before") end
	end
	if back then red = red + 1 end
	check(back == (car.why == ""), id .. (back and ": red by day, but the real one is not (" .. car.why .. ")" or ": no red at the back by day"))
	local rule = Finish.RED_PART[id]
	if rule then
		local there = false
		for _, p in ipairs(car.parts) do there = there or p.name == rule end
		check(there, id .. ": RED_PART names a part the car does not have: " .. rule)
	end
	model.Parent = nil
	n = n + 1
end
for id in pairs(Lamps.DAY_STRIP or {}) do check(CARS[id], id .. " in DAY_STRIP is no car") end
print(string.format("%d cars, %d glow by day, %d red at the back, %d checks, %d wrong", n, glow, red, checks, bad))
print(bad == 0 and "ALL PASS" or "FAILED: " .. bad)
os.exit(bad == 0 and 0 or 1)
