-- test_roofs.lua: the real paintCar on every car, see test_roofs.py. arg: 1 = folder of converted files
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
local loaded, REAL = {}, { Config = true, Cars = true, CarMeta = true, CarFinish = true, CustomsClient = true }
function require(n)
	if not REAL[n] then return any end
	if loaded[n] == nil then loaded[n] = assert(loadfile(DIR .. "/" .. n .. ".lua"))() end
	return loaded[n]
end
local Customs, Finish = require("CustomsClient"), require("CarFinish")

------------------------------------------------ a car as CarSkin builds it
local function build(id, list, change)
	local model, skin = Instance.new("Model"), Instance.new("Model")
	model:SetAttribute("CarId", id)
	skin.Name = "Skin"
	skin.Parent = model
	local by = {}
	for i, p in ipairs(list) do
		local d = Instance.new(p.mesh ~= "" and "MeshPart" or "Part")
		d.Name = p.door and "SkinDoorL_" .. i or "Skin" .. p.name
		d:SetAttribute("SrcName", p.name)
		d.Color = Color3.fromRGB(p.colour[1], p.colour[2], p.colour[3])
		d.Material, d.MaterialVariant, d.Reflectance, d.Transparency = Enum.Material[p.material], p.variant, 0, 0
		d.TextureID = p.texture ~= "" and "rbxassetid://" .. p.texture or ""
		d.MeshId = "rbxassetid://" .. p.mesh
		if p.sa then Instance.new("SurfaceAppearance").Parent = d end
		if change then change(d, p) end
		d.Parent = skin
		by[p.mesh] = d
	end
	return model, skin, by
end
local function look(d)
	return { Color = d.Color, Material = d.Material, MaterialVariant = d.MaterialVariant, Reflectance = d.Reflectance, Transparency = d.Transparency, TextureID = d.TextureID, SA = d:FindFirstChildOfClass("SurfaceAppearance") }
end
local function same(a, b) for k, v in pairs(a) do if v ~= b[k] then return false end end for k in pairs(b) do if a[k] == nil then return false end end return true end
local BLUE, GOLD = { 30, 90, 200 }, { 235, 190, 20 }
-- (a part keeps its colour in whole 255ths, as Roblox does: CarFinish.tone may move a bright colour by less than half of one)
local function near(a, b) return math.abs(a.R - b.R) < 0.5 / 255 and math.abs(a.G - b.G) < 0.5 / 255 and math.abs(a.B - b.B) < 0.5 / 255 end
local function wears(d, c) return near(d.Color, Color3.fromRGB(c[1], c[2], c[3])) and d.TextureID == "" and not d:FindFirstChildOfClass("SurfaceAppearance") end

-- (31 Dec) gloss paint: black is lifted to a dark grey, anything bright stays what the player picked
do
	local black = Finish.tone(Color3.new(0, 0, 0))
	check(black.R > 0.05 and black.R < 0.15 and black.R == black.G and black.G == black.B, "black gloss paint is not a dark even grey: " .. black.R)
	for _, c in ipairs({ BLUE, GOLD, { 255, 255, 255 }, { 200, 20, 20 } }) do local x = Color3.fromRGB(c[1], c[2], c[3]) check(near(Finish.tone(x), x), "the tone changes a bright colour") end
end
local ids = {}
local CARS = assert(loadfile(DIR .. "/list.lua"))()
for id in pairs(CARS) do ids[#ids + 1] = id end
table.sort(ids)
local count = 0
for _, id in ipairs(ids) do
	local car = CARS[id]
	local model, skin, by = build(id, car.parts)
	local stock, roof = {}, {}
	for _, d in ipairs(skin:GetChildren()) do stock[d] = look(d) end
	for _, r in ipairs(car.roof.parts) do if by[r.mesh] then roof[#roof + 1] = { d = by[r.mesh], second = r.follows ~= "paint", waits = r.follows:find("after the cut") ~= nil, name = r.part } end end
	local soft = car.roof.roof == "soft top"
	Customs.paintCar(model, { paint = BLUE })
	for _, r in ipairs(roof) do
		if r.second then check(same(look(r.d), stock[r.d]), id .. ": the roof " .. r.name .. " changed with the paint, before a second colour was picked")
		else check(wears(r.d, BLUE), id .. ": the paint does not reach the roof " .. r.name) end
	end
	Customs.paintCar(model, { accent = GOLD })
	for _, r in ipairs(roof) do
		if r.waits then check(same(look(r.d), stock[r.d]), id .. ": the second colour takes seats, wing or diffuser along in " .. r.name)
		elseif r.second then check(wears(r.d, GOLD), id .. ": the second colour does not reach the roof " .. r.name)
		else check(same(look(r.d), stock[r.d]), id .. ": the second colour changed the body part " .. r.name) end
	end
	Customs.paintCar(model, { paint = BLUE, accent = GOLD, finish = "matte" })
	for _, r in ipairs(roof) do if not r.waits then
		check(wears(r.d, r.second and GOLD or BLUE), id .. ": both colours: the roof " .. r.name .. " has the wrong one")
		if soft then check(r.d.Material == stock[r.d].Material and r.d.MaterialVariant == stock[r.d].MaterialVariant, id .. ": the fabric top got paint shine") end
		check(not r.d.MaterialVariant:find("Carbon"), id .. ": carbon weave under the colour")
	end end
	Customs.paintCar(model, {})
	for d, was in pairs(stock) do if not check(same(look(d), was), id .. ": STOCK does not bring back " .. d:GetAttribute("SrcName")) then break end end
	count = count + 1
end

------------------------------------------------ after the cut: CarFix27 leaves the roof (RoofSkin) and the rest (a new mesh, the old id in MeshFix27)
local cuts = 0
for _, id in ipairs(ids) do
	local car, old = CARS[id], nil
	for _, r in ipairs(car.roof.parts) do if r.follows ~= "paint" then old = r end end
	if not car.roof.cut then goto next end
	cuts = cuts + 1
	local list, top, rest = {}, nil, nil
	for _, p in ipairs(car.parts) do
		if p.mesh ~= old.mesh then list[#list + 1] = p
		else for _, m in ipairs({ "1", "2" }) do local q = table.clone(p) q.mesh = m list[#list + 1] = q end end
	end
	local model, skin, by = build(id, list, function(d, p)
		if p.mesh == "1" then d:SetAttribute("RoofSkin", true) d:SetAttribute("PieceFix27", true) d.MaterialVariant = "CL_CabinCarbon" elseif p.mesh == "2" then d:SetAttribute("MeshFix27", "rbxassetid://" .. old.mesh .. "|Box|Precise") end
	end)
	top, rest = by["1"], by["2"]
	local stock = {}
	for _, d in ipairs(skin:GetChildren()) do stock[d] = look(d) end
	Customs.paintCar(model, { accent = GOLD })
	check(wears(top, GOLD), id .. ": the cut-out roof does not take the second colour")
	check(same(look(rest), stock[rest]), id .. ": seats, wing, diffuser or sills still take the second colour after the cut")
	for d in pairs(stock) do if (d:GetAttribute("SrcName") or ""):find("Stripe_Red") then check(same(look(d), stock[d]), id .. ": the red lines change with the roof") end end
	local soft = car.roof.roof == "soft top"
	check(top.MaterialVariant == (soft and "CL_CabinCarbon" or Finish.VARIANT[Finish.FACTORY[id] or "gloss"]), id .. ": the painted roof has the wrong shine")
	Customs.paintCar(model, { accent = GOLD, finish = "matte" })
	check(soft or top.MaterialVariant == Finish.VARIANT.matte, id .. ": the painted roof does not take the matt finish")
	Customs.paintCar(model, { paint = BLUE })
	check(same(look(top), stock[top]), id .. ": the roof's own look does not come back")
	::next::
end
check(cuts == 9, cuts .. " cars with a roof cut, not 9")
------------------------------------------------ a mesh cut or a picture taken off for something else, a cut-out wing
local model, by, rest
for _, a in ipairs({ "MeshBeforeMove", "MeshFix27" }) do
	model = build("lambrini_sto", { { name = "Body_Trim2", colour = { 32, 36, 39 }, material = "SmoothPlastic", variant = "", texture = "", mesh = "3" } }, function(d) rest = d d:SetAttribute(a, "rbxassetid://101693589371272|Box|Precise") end)
	Customs.paintCar(model, { accent = GOLD })
	check(wears(rest, GOLD), "a roof whose mesh was cut for something else is lost (" .. a .. ")")
end
model = build("bugotti_veyron_sport", { { name = "Body_Bugatti_VeyronSuperSport", colour = { 235, 90, 25 }, material = "SmoothPlastic", variant = "", texture = "", mesh = "4" } }, function(d) rest = d d:SetAttribute("TexFix27", "rbxassetid://77836550115118") end)
Customs.paintCar(model, { paint = BLUE })
check(wears(rest, BLUE), "Veyron Sport: the repaired orange part does not take the paint")
local body = { name = "Body_body", colour = { 163, 162, 165 }, material = "Plastic", variant = "", texture = "73526342982230" }
local P = {} for i, m in ipairs({ "", "Wing", "Wiper1" }) do P[i] = table.clone(body) P[i].mesh = tostring(i) P[i].move = m ~= "" and m or nil end
model, rest, by = build("bugotti_veyron", P, function(d, p) d:SetAttribute("Move", p.move) end)
Customs.paintCar(model, { paint = BLUE })
check(wears(by["1"], BLUE) and wears(by["2"], BLUE), "Veyron: body and moving wing are not one colour")
check(not wears(by["3"], BLUE), "Veyron: the cut-out wiper takes the body colour")
print(("%d cars painted, %d of them cut, %d checks, %d wrong"):format(count, cuts, checks, bad))
os.exit(bad == 0 and 0 or 1)
