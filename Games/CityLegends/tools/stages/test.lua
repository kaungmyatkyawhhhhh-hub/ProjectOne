-- test.lua: see run.py. arg: 1 = folder of converted modules, 2 = roblox.lua, 3 = car ids for the table
local DIR = arg[1]
local R = dofile(arg[2])
local loaded = {}
local P = { Cash = 0, Owned = {}, CarLevels = {}, CarXP = {}, CarCP = {}, CarParts = {}, PartBag = {} }
local saveOk, onSave = true, nil
loaded.PlayerData = {
	get = function() return P end,
	addCash = function(_, n) P.Cash = math.max(0, math.floor(P.Cash + n)) end,
	save = function() if onSave then local f = onSave onSave = nil f() end return saveOk end,
}
function require(name)
	if loaded[name] ~= nil then return loaded[name] end
	local f = assert(io.open(DIR .. "/" .. name .. ".lua"), "no module " .. tostring(name))
	local text = f:read("a")
	f:close()
	local keep = script
	script = { Parent = keep.Parent, Name = name, WaitForChild = keep.WaitForChild, FindFirstChild = keep.FindFirstChild }
	loaded[name] = assert(load(text, "@" .. name))()
	script = keep
	return loaded[name]
end
local Cars, PartData, CarStats, Config = require("Cars"), require("PartData"), require("CarStats"), require("Config")
local Levels = require("CarLevels")
local n, bad = 0, 0
local function check(ok, what)
	n = n + 1
	if not ok then bad = bad + 1 if bad < 25 then print("  FAIL " .. what) end end
end

-- every car: each group goes up a stage at a time, never a worse part, never a part that doesn't fit, the class never drops
local dead = {}
local steps, piDown = 0, {}
for _, spec in ipairs(Cars.List) do
	local id = spec.Id
	for _, start in ipairs({ {}, { induction = "sc_twin" } }) do
		if start.induction and not (PartData.Parts[start.induction] and CarStats.fits(id, start.induction, {})) then goto next end
		local parts = {}
		for k, v in pairs(start) do parts[k] = v end
		local groups = 0
		for _, cat in ipairs(PartData.Cats) do
			local s = CarStats.stage(id, cat.key, parts, {})
			if s.max > 0 then groups = groups + 1 end
			local guard, dear = 0, 0
			while s.parts do
				guard = guard + 1
				if guard > 6 then check(false, id .. " " .. cat.key .. " never ends") break end
				check(#s.add > 0, id .. " " .. cat.key .. " an empty stage")
				check(s.cash > dear, id .. " " .. cat.key .. " a stage cheaper than the one before: " .. dear .. " -> " .. s.cash)
				dear = s.cash
				local a, b = CarStats.pi(id, parts), CarStats.pi(id, s.parts)
				if b < a then piDown[#piDown + 1] = id .. " " .. cat.key .. " " .. a .. " -> " .. b end
				for slot, p in pairs(s.parts) do
					if p ~= parts[slot] then
						check(CarStats.fits(id, p, s.parts), id .. " " .. p .. " doesn't fit")
						check(not CarStats.Extras[slot], id .. " an extra in a kit: " .. p)
						if parts[slot] then
							check(PartData.Rarity[PartData.Parts[p].rarity].order > PartData.Rarity[PartData.Parts[parts[slot]].rarity].order, id .. " a worse part " .. p)
						end
					end
				end
				if start.induction then check(CarStats.forcedOf(s.parts) == "super", id .. " lost its supercharger") end
				local was = s.stage
				parts = s.parts
				s = CarStats.stage(id, cat.key, parts, {})
				check(s.stage > was, id .. " " .. cat.key .. " stuck at stage " .. was)
				steps = steps + 1
			end
			check(s.stage == s.max, id .. " " .. cat.key .. " doesn't reach the top")
		end
		if groups < 3 then dead[#dead + 1] = id .. "=" .. groups end
		::next::
	end
end
check(#piDown == 0, "the class number drops: " .. table.concat(piDown, ", ", 1, math.min(8, #piDown)))
print(#Cars.List .. " cars, " .. steps .. " stage steps; cars with under 3 groups: " .. (#dead == 0 and "none" or table.concat(dead, " ")))

-- the server: one charge, spares, trade-in, a failed save, bad arguments
local me, h = R.player, nil
local call = { }
R.remotes = R.remotes
Levels.init({ remote = function(class, name) local r = { FireClient = function() end } if name == "CarCall" then call = r end return r end, getCar = function() end, note = function() end })
-- (a finger is slower than the server's half second between two buys: the clock runs on before each one)
local function ask(what, a) if not onSave then R.run(0.6) end return call.OnServerInvoke(me, what, a) end
local car = "toyoka_ae86"
P.Owned[car] = true
P.Cash = 1e7
local s0 = CarStats.stage(car, "grip", {}, {})
check(ask("stage", { car = car, group = "grip", stage = 1, pay = "cash" }).ok, "buying stage 1")
check(P.Cash == 1e7 - s0.cash, "stage 1 costs its price once")
check(CarStats.stage(car, "grip", P.CarParts[car], P.PartBag).stage == 1, "stage 1 is on the car")
check(not ask("stage", { car = car, group = "grip", stage = 1, pay = "cash" }).ok and P.Cash == 1e7 - s0.cash, "a late second tap buys nothing")
local s1 = CarStats.stage(car, "grip", P.CarParts[car], P.PartBag)
local second
onSave = function() second = ask("stage", { car = car, group = "grip", stage = 2, pay = "cash" }) end
local cash = P.Cash
check(ask("stage", { car = car, group = "grip", stage = 2, pay = "cash" }).ok and not second.ok and P.Cash == cash - s1.cash, "two taps at once: one charge")
check(next(P.PartBag) == nil, "nothing is left over in the bag")
cash = P.Cash
local before = CarStats.encodeParts(P.CarParts[car])
saveOk = false
check(not ask("stage", { car = car, group = "engine", stage = 1, pay = "cash" }).ok and P.Cash == cash and CarStats.encodeParts(P.CarParts[car]) == before, "a failed save gives everything back")
saveOk = true
P.Cash = 10
check(ask("stage", { car = car, group = "engine", stage = 1, pay = "cash" }).message == "Not enough cash", "no cash")
check(not ask("stage", { car = "nisun_gtr", group = "engine", stage = 1, pay = "cash" }).ok, "not your car")
check(not ask("stage", { car = car, group = "nope", stage = 1, pay = "cash" }).ok and not ask("stage", { car = car, group = "grip", stage = 9, pay = "cash" }).ok and not ask("stage", "x").ok, "bad arguments")
local e = CarStats.stage(car, "engine", P.CarParts[car], {})
P.PartBag = { [e.add[1]] = { Config.CarParts.CashMax } }
local cheaper = CarStats.stage(car, "engine", P.CarParts[car], P.PartBag)
check(cheaper.cash < e.cash, "a spare makes the stage cheaper")
P.Cash = cheaper.cash
check(ask("stage", { car = car, group = "engine", stage = 1, pay = "cash" }).ok and P.Cash == 0 and next(P.PartBag) == nil, "the spare is used")
P.CarCP[car] = 0
check(not ask("stage", { car = car, group = "chassis", stage = 1, pay = "cp" }).ok, "no CP")
local c = CarStats.stage(car, "chassis", P.CarParts[car], {})
P.CarCP[car] = c.cp + 1
check(ask("stage", { car = car, group = "chassis", stage = 1, pay = "cp" }).ok and P.CarCP[car] == 1 and P.Cash == 0, "CP pays")
P.PartBag = { ty_road = { 1, 2 }, wg_gt = { 1 } }
local worth = CarStats.bagWorth(P.PartBag)
local r = ask("sellAll")
check(r.ok and r.back == worth and P.Cash == worth and next(P.PartBag) == nil and not ask("sellAll").ok, "sell all spares once")
-- buying a stage can never pay: selling what it put on gives back less than it cost
for _, spec in ipairs(Cars.List) do
	for _, cat in ipairs(PartData.Cats) do
		local s = CarStats.stage(spec.Id, cat.key, {}, {})
		local bag, k = {}, Config.partK(spec.Price)
		for _, p in ipairs(s.add) do bag[p] = { k } end
		check(CarStats.bagWorth(bag) <= s.cash, spec.Id .. " " .. cat.key .. " pays for itself")
	end
end

print("\nwhat the stages cost (cash, and CP where it can pay) and the class number after them")
for id in string.gmatch(arg[3] ~= "" and arg[3] or "kio_ev6,toyoka_ae86,nisun_gtr,lambrini_svj", "[%w_]+") do
	local spec = Cars.get(id)
	print(string.format("%s  $%d  class %s %d", id, spec.Price, (CarStats.classOf(id, {})), CarStats.pi(id, {})))
	for _, cat in ipairs(PartData.Cats) do
		local parts, t = {}, {}
		local s = CarStats.stage(id, cat.key, parts, {})
		while s.parts do
			parts = s.parts
			t[#t + 1] = string.format("%8d%s %d parts, %s %d", s.cash, s.cp and (" / " .. s.cp .. " CP") or "", #s.add, (CarStats.classOf(id, parts)), CarStats.pi(id, parts))
			s = CarStats.stage(id, cat.key, parts, {})
		end
		print(string.format("  %-8s %s", cat.name, #t == 0 and "-" or table.concat(t, "  |  ")))
	end
end
print(string.format("\n%d checks, %d FAILED", n, bad))
os.exit(bad == 0)
