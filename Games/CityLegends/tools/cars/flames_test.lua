-- flames_test.lua: put behind the car harness of tools/perf/test_steering.lua by flames_test.py. Every car that is sold (or that an owner may
-- still have) is driven by the real Driving/Step, gearbox, tune and FlameRule, and every flame it would light is written down.
-- prints one line per car: id | key=value ...
math.randomseed(28)
rawset(Audio, "engine", function() return setmetatable({}, { __index = function() return function() end end }) end) -- (an engine swap asks for a new one)
local ExhaustTips, PartData = require("ExhaustTips"), require("PartData")
local dt = 1 / 60
local function sit(id, parts, opt)
	PARTS = parts
	car(id, opt)
	SHOTS, CLOCK = {}, 0
end
local function run(seconds, thr, each)
	for _ = 1, math.floor(seconds / dt + 0.5) do
		-- (like a finger on a key or the pedal button: on in 1/6 s, off in 1/12 s, Step's own ramp)
		local was = want.throttle
		want.throttle = want.throttle + math.clamp(thr - want.throttle, -dt * 12, dt * 6)
		want.brake = 0
		CLOCK = CLOCK + dt
		if want.pedal then want.brake = want.pedal end
		frame(dt)
		if each and each() then return true end
	end
end
local function count(kind) local n = 0 for _, x in ipairs(SHOTS) do if not kind or x.kind == kind then n = n + 1 end end return n end
local function rpm() return s.rpm * s.dialRedline end
local function gear() return s.manual and s.mgear or s.agear end

local FLAME, DECAT = { ecumap = "cat_flame" }, { catalyst = "cat_decat" }
for _, id in ipairs(IDS) do
	local spec = Cars.get(id)
	local out = {}
	local function put(k, v) out[#out + 1] = k .. "=" .. tostring(v) end
	put("sold", not (spec.Retired or spec.Pending))
	put("model", Cars.modelOf(id))
	put("electric", spec.Electric == true)
	put("class", (Config.carClass(CarStats.pi(id))))
	put("fits", ExhaustTips.allowed(id) and CarStats.fits(id, "cat_flame"))
	put("decat", (CarStats.fits(id, "cat_decat")))
	put("row", FlameRule.CARS[id] and "own" or spec.BaseId and FlameRule.CARS[spec.BaseId] and "base" or "none")
	local tips = ExhaustTips.tipsOf(id)
	put("tips", tips and #tips or 0)
	if not spec.Electric then
		sit(id, FLAME)
		local red, r = s.dialRedline, s.flameRule.row
		put("red", math.floor(red)) put("lift", math.floor(r.lift)) put("shift", r.shift and math.floor(r.shift) or 0) put("gears", r.gears[1] .. "-" .. r.gears[2]) put("top", gearsNow()) put("level", s.flameLevel)
		-- 1: one pull from a stop, flat out for 25 s: the revs it changes gear at, the flames on the way
		local ups, g0, hotAt, hold = {}, 1, nil, 0
		run(25, 1, function()
			if s.shiftT > 0 and s.nextGear > g0 then g0 = s.nextGear ups[#ups + 1] = math.floor(LASTRPM or 0) end
			if not hotAt and s.flameRule.hot >= FlameRule.WARM then hotAt = CLOCK end
			LASTRPM = rpm()
		end)
		put("ups", #ups > 0 and table.concat(ups, ",") or "-") put("hotAt", hotAt and string.format("%.1f", hotAt) or "never") put("cold", count())
		put("firstPull", SHOTS[1] and string.format("%.1f", SHOTS[1].t) or "-")
		-- (the same pull with a warm exhaust: the changes up must light)
		sit(id, FLAME) s.flameRule.hot = 1 run(25, 1) put("pullFlames", count("shift"))
		-- 2: town: flat out to 50, 60, 70, 80, 90 mph, off the gas for 3 s, brake, twice round (a street in Yangon)
		sit(id, FLAME)
		local first
		for i = 1, 10 do
			run(15, 1, function() return mph(fwdOf()) >= 50 + (i - 1) % 5 * 10 end)
			run(3, 0)
			if not first and SHOTS[1] then first = i end
			want.pedal = 0.6 run(4, 0, function() return mph(fwdOf()) < 15 end) want.pedal = nil
		end
		put("townTries", first or "never") put("town", count())
		-- 3: a warm car, lifted off in 2nd, 3rd and 4th just before the change up (what the owner tries): how many of the three light
		local n, revs = 0, {}
		for g = r.gears[1], r.gears[2] do
			sit(id, FLAME)
			s.flameRule.hot = 1
			run(40, 1, function() return s.shiftT <= 0 and s.agear == g and s.rpm >= 0.12 + 0.88 * (s.cls.upshift - 0.04) end)
			SHOTS, s.flameRule.since = {}, 99
			local a = rpm()
			run(1, 0)
			if count("lift") > 0 then n = n + 1 end
			revs[#revs + 1] = math.floor(a) .. ">" .. math.floor(LIFTRPM or 0)
			LIFTRPM = nil
		end
		put("lifts", n) put("liftRevs", table.concat(revs, ","))
		-- 4: only a decat pipe, warm, the same lift in 3rd
		sit(id, DECAT)
		put("decatLevel", s.flameLevel)
		s.flameRule.hot = 1
		run(40, 1, function() return s.shiftT <= 0 and s.agear == math.min(3, gearsNow()) and s.rpm >= 0.12 + 0.88 * (s.cls.upshift - 0.04) end)
		SHOTS, s.flameRule.since = {}, 99
		run(1, 0)
		put("decatLift", count("lift"))
			-- 5: another engine with a lower redline in it (the biggest V8): still lights in 3rd?
		local low, lowId
		for pid, def in pairs(PartData.Parts) do if def.engine and (not low or def.engine.redline < low) and CarStats.fits(id, pid) then low, lowId = def.engine.redline, pid end end
		if lowId then
			sit(id, { ecumap = "cat_flame", swap = lowId })
			s.flameRule.hot = 1
			run(40, 1, function() return s.shiftT <= 0 and s.agear == math.min(3, gearsNow()) and s.rpm >= 0.12 + 0.88 * (s.cls.upshift - 0.04) end)
			SHOTS, s.flameRule.since = {}, 99
			run(1, 0)
			put("swap", count("lift"))
		end
	-- 6: a stock car
		sit(id, nil)
		s.flameRule.hot = 1
		run(12, 1) run(1, 0)
		put("stock", count())
	end
	print(id .. " | " .. table.concat(out, " "))
end
