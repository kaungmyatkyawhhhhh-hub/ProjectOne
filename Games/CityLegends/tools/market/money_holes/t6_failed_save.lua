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

-- (1 Jan 2027) the answer no longer waits for the save: cash and part sit in ONE save, so they can't come apart.
-- Checked here: paid once, other money stays, and what gets written later is always both or neither
local function saved() for _, v in pairs(store) do local d = v.Data or v.data or v if d.Cash then return d end end end
local before = saved()
profile.Cash, profile.CarCP[id] = price + 1000, cp + 3
down = true
local r = buy("cash", function() PD.addCash(p, 50000) end)
check("honest", "the save fails: the part is on and paid, $50,000 that came in meanwhile stays", r.ok == true and profile.Cash == 51000 and fitted() == part, money(profile.Cash))
check("cheat", "nothing half written: the old save is untouched", saved() == before)
r = buy("cash")
check("cheat", "the same part again: refused, not paid twice", r.ok == false and profile.Cash == 51000, tostring(r.message) .. " " .. money(profile.Cash))
down = false
PD.saveSoon(p)
R.run(20)
local d = assert(saved(), "nothing saved")
check("honest", "the save works again: cash and part are both in it", d.Cash == 51000 and d ~= before, money(d.Cash))
local found = false
local function look(t) for k, v in pairs(t) do if v == part or k == part then found = true elseif type(v) == "table" then look(v) end end end
look(d)
check("honest", "the part is in the save", found)
finish()
