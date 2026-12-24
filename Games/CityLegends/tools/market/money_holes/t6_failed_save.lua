-- 6: a car part bought while the save fails (server/CarLevels.lua transact, the real PlayerData): money that came in meanwhile
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
debug.info = function() return "", 0 end -- (Luau's; PlayerData's money log asks who called)
local down, store = false, {}
local function copy(v) if type(v) ~= "table" then return v end local o = {} for k, x in pairs(v) do o[k] = copy(x) end return o end
R.services.DataStoreService = { GetDataStore = function() return {
	GetAsync = function(_, k) task.wait(0.15) return copy(store[k]) end,
	UpdateAsync = function(_, k, f) task.wait(1) if down then error("502: API down", 0) end local new = f(copy(store[k])) if new ~= nil then store[k] = copy(new) end return new end,
} end }
R.services.HttpService = { GenerateGUID = function() return "g" .. R.now end }
local PD, CL, CS, Cars, Part = require("PlayerData"), require("CarLevels"), require("CarStats"), require("Cars"), require("PartData")
CL.init(ctx)
local p = newPlayer(5, "Buyer")
task.spawn(function() PD.load(p) end)
R.run(3)
local profile = assert(PD.get(p), "not loaded")
local id = Cars.StarterId
profile.Owned[id] = true
-- a part for this car that can be paid with cash and with CP
local part, price, cp
local ids = {} for k in pairs(Part.Parts) do ids[#ids + 1] = k end table.sort(ids)
for _, k in ipairs(ids) do
	local fits = CS.fits(id, k, {})
	local a, b = CS.partPrice(id, k)
	if fits and a and b and a > 0 and b > 0 then part, price, cp = k, a, b break end
end
local function buy(pay, during)
	local r
	task.spawn(function() r = remotes.CarCall.OnServerInvoke(p, "buy", { car = id, part = part, pay = pay, install = true }) end)
	R.run(0.3)
	if during then during() end
	R.run(5)
	return r
end
local function fitted() local s = CL.partsOf(p, id) return s[Part.Parts[part].slot] end

profile.Cash, profile.CarCP[id] = price + 1000, cp + 3
down = true
local r = buy("cash")
check("honest", "the save fails, nothing else happens: the cash is back, no part", r.ok == false and profile.Cash == price + 1000 and fitted() == nil, r.message)
r = buy("cash", function() PD.addCash(p, 50000) end)
check("cheat", "$50,000 arrives while the save fails (a Starter Pack): it stays", r.ok == false and profile.Cash == price + 51000 and fitted() == nil, money(profile.Cash) .. " of " .. money(price + 51000))
r = buy("cp", function() profile.CarCP[id] = profile.CarCP[id] + 2 end)
check("cheat", "the same with CP from a car level", r.ok == false and profile.CarCP[id] == cp + 5, profile.CarCP[id] .. " of " .. cp + 5)
down = false
profile.Cash = price + 1000
r = buy("cash", function() PD.addCash(p, 500) end)
check("honest", "the save works: the part is on, its price is gone", r.ok == true and profile.Cash == 1500 and fitted() == part)
finish()
