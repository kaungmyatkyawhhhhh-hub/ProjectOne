-- the drive for dials_test.py (Luau; ROBLOX, SRC, STAGE, MODE and IDS are set before it)
local R = assert(load(STAGE, "@stage"))()
local client = R.client
getmetatable(Vector2.new(0, 0)).__index = {
	Lerp = function(a, b, k)
		return Vector2.new(a.X + (b.X - a.X) * k, a.Y + (b.Y - a.Y) * k)
	end,
}
local look = CFrame.lookAt
CFrame.lookAt = function(p, to, up)
	return look(p, to, up or Vector3.new(0, 1, 0))
end
for _, c in client:GetChildren() do
	c.Parent = nil
end
local shared = R.repl:FindFirstChild("Shared")
for _, c in shared:GetChildren() do
	c.Parent = nil
end
local all = getmetatable(Instance.new("Part"))
local index = all.__index
all.__index = function(o, k)
	if k == "IsA" and o.p.ClassName == "Part" then
		return function(_, c)
			return c == "Part" or c == "BasePart" or c == "Instance"
		end
	end
	return index(o, k)
end
local writes, set = 0, all.__newindex
all.__newindex = function(o, k, v)
	writes += 1
	set(o, k, v)
end
local mods = {}
local function module(name, parent, file, value)
	local m = Instance.new("ModuleScript")
	m.Name = name
	m.Parent = parent
	mods[m] = { file = file, value = value }
	return m
end
local loaded = {}
require = function(m)
	local e = assert(mods[m], "require of something that is no module")
	if e.value ~= nil then
		return e.value
	end
	if loaded[m] == nil then
		loaded[m] = assert(load(SRC[e.file], "@" .. e.file, "t", setmetatable({ script = m }, { __index = _G })))()
	end
	return loaded[m]
end
local played, known = {}, false
module("Audio", client, nil, { play = function(key) table.insert(played, key) end })
module("LowEnd", client, nil, { on = false })
module("CabinShade", client, nil, { sit = function() end, leave = function() end }) -- colours of the seats and dash, no dials
module("SoundBank", shared, nil, { get = function(k) return known and (k == "LowFuel" or k == "HandbrakeChime") and { k } or nil end })
for _, n in { "CarStats", "Cars", "CarMeta", "Config", "ConfigFeel", "ConfigSounds", "Credits", "ExhaustRB26", "PartData", "LivePush" } do
	module(n, shared, n)
end
for _, n in { "DialNeedles", "OwnDials", "OwnDialsArt", "EngineSim", "R34Mfd", "SoundPlay", "LamboClusterArt", "SVJClusterArt" } do
	module(n, client, n)
end
local dash = module("DashGauges", client, "DashGauges/init")
for _, n in { "Live", "LiveArt", "LiveCluster", "Clusters" } do
	module(n, dash, "DashGauges/" .. n)
end
R.services.Lighting.ClockTime = 21.5
R.cam.p.CFrame = CFrame.new(0, 3, 2)
local warned = 0
warn = function(...)
	warned += 1
	print("WARN", ...)
end

local EngineSim = require(client:FindFirstChild("EngineSim"))
-- every needle goes through EngineSim.at (its scale) and .swing (its spring): watch both
local at, swing = EngineSim.at, EngineSim.swing
local seen, lastPts, lastV, phase = {}, nil, nil, ""
EngineSim.at = function(pts, v)
	assert(v == v and v < 1e9 and v > -1e9, "a reading that is no number")
	lastPts, lastV = pts, v
	return at(pts, v)
end
EngineSim.swing = function(n, target, dt, hz, damp)
	local x = swing(n, target, dt, hz, damp)
	assert(x == x, "a needle at nan")
	local s = seen[n]
	if not s then
		s = { n = n, pts = nil, min = 1e9, max = -1e9, sweep = 0, off = nil }
		seen[n] = s
		table.insert(seen, s)
	end
	if lastPts then
		s.pts = lastPts
		s.v, s.target = lastV, target
		if lastV < lastPts[1] - 1e-6 then
			s.under = math.min(s.under or 1e9, lastV)
		elseif lastV > lastPts[#lastPts - 1] * 1.0001 + 1e-6 then
			s.over = math.max(s.over or -1e9, lastV)
		end
		lastPts = nil
	end
	return x
end
local Live = require(dash:FindFirstChild("Live"))
if MODE == "none" then
	for k in Live.IDS do
		Live.IDS[k] = "rbxassetid://0"
	end
elseif MODE ~= "real" then
	for k in Live.IDS do
		Live.IDS[k] = "rbxassetid://1"
	end
end
local DashGauges = require(dash)
local DialNeedles = require(client:FindFirstChild("DialNeedles"))
local R34Mfd = require(client:FindFirstChild("R34Mfd"))
local T = assert(load(SRC.tables, "@tables"))()

local bad = 0
local id = ""
local function check(ok, what, ...)
	if not ok then
		bad += 1
		print("FAIL", id, phase, string.format(what, ...))
	end
end
local function part(name, parent)
	local p = Instance.new("Part")
	p.Name = name
	p.p.Position = Vector3.new(0, 3, -1)
	p.p.CFrame = CFrame.new(0, 3, -1)
	p.Parent = parent
	return p
end
local function scale(s)
	local pts = {}
	for v, a in string.gmatch(s, "(%-?[%d%.]+):(%-?[%d%.]+)") do
		table.insert(pts, { tonumber(v), tonumber(a) })
	end
	return pts
end

-- the car as CarSkin and Driving leave it
local function sit(car)
	local model = Instance.new("Model")
	model.Name = "Car"
	local root = part("Root", model)
	model:SetAttribute("SteerMount", CFrame.new(-1.1, 0.4, -1) * CFrame.Angles(-0.3, 0, 0))
	local d = { model = model, root = root, spec = { Id = car }, rpm = 0, throttle = 0, gear = "N", engineOn = false, cranking = 0.9, blinker = "", blinkT = 0, beam = "low", lightsOn = true, parkBrake = false, tc = true, tcFlashT = 0,
		dialNeedles = {}, partNeedles = {}, guiNeedles = {}, guiTexts = {}, connections = {} }
	local own, dials = T.OWN_NEEDLES[car], T.DIAL_NEEDLES[car]
	local style = T.CLUSTER_STYLE[car]
	if own then
		for _, o in own do
			table.insert(d.partNeedles, { part = part("Needle", model), kind = o.kind, pivot = CFrame.new(), offset = CFrame.new(), scale = scale(o.scale), rest = o.rest or 0, unit = o.unit })
		end
	elseif dials and not (style and T.CLUSTER_RECT[car]) then
		for i, dl in dials do
			local p = part("DialPanel" .. i, model)
			local sg = Instance.new("SurfaceGui")
			local digits = dl.kind == "digits" or dl.kind == "gear"
			sg.LightInfluence = if digits and dl.bg then 0 else 1
			sg.Brightness = 1
			sg.Parent = p
			if digits then
				for _, n in if dl.withGear then { "Gear", "Speed" } else { if dl.kind == "gear" then "Gear" else "Speed" } do
					local l = Instance.new("TextLabel")
					l.Name = n
					l.Parent = sg
					table.insert(d.guiTexts, { label = l, kind = n, unit = if n == "Speed" then dl.unit else nil })
				end
			else
				local f = (T.FACELESS_DIALS[car] or {})[i] or (T.FACELESS_DIALS[car] or {})[1]
				if not f or f.image then
					Instance.new("ImageLabel").Parent = sg
				end
				local n = Instance.new("Frame")
				n.Name = "DialNeedle"
				n.Rotation = -125
				n.Parent = sg
				table.insert(d.dialNeedles, { gui = n, kind = dl.kind, unit = dl.unit, scale = scale(dl.scale) })
			end
		end
	else
		check(style ~= nil, "no dashboard: the black strip")
		check(T.CLUSTER_RECT[car] ~= nil or T.CLUSTER_RECT[(T.INTERIOR_DONOR[car] or {}).from or ""] ~= nil or car == "bentz_s680" or car == "bentz_gls", "its dashboard has no place")
		local p = part("DashCluster", model)
		p.Size = Vector3.new(0.93, 0.36, 0.02)
		p:SetAttribute("Style", style)
		d.dashPanel = p
		DashGauges.setUnits("kmh")
		DashGauges.build(p) -- (the last drive's drawing, frozen: 2 Jan 2027, owner saw it under the new one)
		d.dashUpdate = DashGauges.build(p)
		local n = 0
		for _, o in p:GetChildren() do
			n += if o:IsA("SurfaceGui") then 1 else 0
		end
		check(n == 1, "%d dashboards on one panel after getting in twice", n)
	end
	if car == "nisun_r34" then
		local p = part("DashMfd", model)
		p.Size = Vector3.new(0.5, 0.3, 0.02)
		d.mfdUpdate = assert(R34Mfd.build(model), "the R34's upper screen isn't built")
	end
	return d
end

local top = { bugotti_chiron = 260, bugotti_chiron_pursport = 230, bugotti_chiron_supersport = 270, bugotti_veyron = 250, bugotti_veyron_sport = 265, bugotti_veyron_top = 265 }
local units = "kmh"
local function drive(d, seconds, f)
	local dt = 1 / 30
	for i = 1, math.floor(seconds / dt + 0.5) do
		R.now += dt
		local k = i * dt
		local mph = f(k) or 0
		lastPts = nil
		if d.dashUpdate then
			-- (Driving hides faults in a pcall; here they must show)
			d.dashUpdate(mph, d.gear, math.clamp((d.rpm - 0.12) / 0.88, 0, 1))
		end
		local keep = d.dashUpdate
		d.dashUpdate = nil
		DialNeedles.frame(d, dt, mph, units)
		d.dashUpdate = keep
		if d.mfdUpdate then
			d.mfdUpdate(dt, mph, d.rpm, d.throttle, d.engineOn)
		end
	end
end
local function words(d, what)
	local n = 0
	for _, o in d.model:GetDescendants() do
		if o:IsA("TextLabel") then
			local t = o.Text:lower()
			n += if t ~= "" and o.Visible then 1 else 0
			check(not (t:find("nil") or t:find("nan") or t:find("inf")), "%s: the text %q", what, o.Text)
		end
	end
	return n
end
local function lamps(d)
	local n, lit = 0, {}
	for _, o in d.model:GetDescendants() do
		if o.Name:sub(1, 5) == "Lamp_" then
			n += 1
			if o.Visible then
				table.insert(lit, o.Name)
			end
		end
	end
	return n, lit
end
local function guis(d)
	local out = {}
	for _, o in d.model:GetDescendants() do
		if o.p.ClassName == "SurfaceGui" and o.Enabled then
			table.insert(out, o)
		end
	end
	return out
end
-- everything drawn, as one text a thing: what is different later has moved
local function snap(d)
	local out = {}
	for _, o in d.model:GetDescendants() do
		if o:IsA("GuiObject") and o.Name:sub(1, 5) ~= "Lamp_" then
			local p, s, a, b = o.Position, o.Size, o.p.ImageRectOffset, o.p.ImageRectSize
			out[o] = string.format("%s %.4f %.4f %.4f %.4f %s %s %.1f %s", tostring(o.Visible), p.X.Scale, p.Y.Scale, s.X.Scale, s.Y.Scale, if a then math.floor(a.X) .. "," .. math.floor(a.Y) else "", if b then math.floor(b.X) .. "," .. math.floor(b.Y) else "", o.Rotation, o.p.Text or "")
		end
	end
	return out
end
local function moved(a, b)
	local n = 0
	for o, s in a do
		n += if b[o] ~= s then 1 else 0
	end
	return n
end
local function gone(d)
	for _, c in d.connections do
		c:Disconnect()
	end
	d.model:Destroy()
	assert(#d.model:GetDescendants() == 0)
end

local SWEEPS = { pleiad_gdb = "all", pleiad_zc6 = "rpm", ferrara_458spider = "rpm", ferrara_458speciale = "rpm", ferrara_california = "rpm" }
local pegged = 0
local costly = { n = 0, car = "" }
local totals = { needles = 0, lamps = 0 }
if MODE == "real" then
	-- the pictures as they are in the files now: is every car's own drawing really there?
	local function known(picture)
		return type(picture) == "string" and tonumber(picture:match("^rbxassetid://(%d+)$") or "0") > 0
	end
	local small = require(client:FindFirstChild("OwnDialsArt"))
	for _, car in IDS do
		id, phase = car, "its drawing"
		seen, warned = {}, 0
		local d = sit(car)
		d.engineOn, d.cranking = true, 0
		drive(d, 3, function()
			return 20
		end)
		check(warned == 0, "%d warnings", warned)
		local backs = 0
		for _, o in d.model:GetDescendants() do
			if o:IsA("ImageLabel") and o.p.Image then
				check(known(o.Image), "a picture without an id: %s", tostring(o.Image))
				backs += if o.ZIndex == 1 and o.Visible then 1 else 0
			end
		end
		if d.dashPanel then
			local style, gui = tostring(d.dashPanel:GetAttribute("Style")), d.dashPanel:FindFirstChild("Gauges")
			check(gui ~= nil and gui.Enabled, "%s is not shown", style)
			check(backs >= 2, "%s has %d background pictures", style, backs)
		else
			local own = small[car]
			check(own ~= nil, "no dashboard and no small instruments")
			check(own == nil or own.pic == nil or known(Live.IDS[own.pic]) or (own.was ~= nil and known(Live.IDS[own.was])), "its small instruments have no picture")
		end
		totals.needles += #seen
		gone(d)
	end
	for name, picture in Live.IDS do
		id = name
		check(known(picture), "no id")
	end
elseif MODE == "change" then
	-- changing the units and the car while driving
	for round = 1, 2 do
		for _, car in IDS do
			id = car
			units = "kmh"
			phase = "changing"
			local d = sit(car)
			drive(d, 1, function() end)
			d.engineOn, d.cranking = true, 0
			drive(d, 4, function(k) d.rpm, d.throttle, d.gear = 0.5, 0.5, "2" return k * 10 end)
			units = "mph"
			DialNeedles.power(d, true, "mph")
			local since = Live.since()
			drive(d, 2, function() return 40 end)
			check(Live.since() > since, "the start-up show ran again when the units changed")
			d.engineOn = false
			DialNeedles.power(d, false, "mph")
			drive(d, 2, function() return 0 end)
			d.engineOn = true
			DialNeedles.power(d, true, "mph")
			drive(d, 1, function() return 0 end)
			check(Live.since() < 1.2, "no start-up show when the engine starts again")
			known = true
			played = {}
			DashGauges.fuelShare = 0.05
			d.parkBrake = true
			drive(d, 6, function() return 12 end)
			check(#played == 2, "%d chimes instead of 2 (low fuel, handbrake)", #played)
			known, d.parkBrake = false, false
			DashGauges.fuelShare = nil
			local left = 0
			gone(d)
			for _, o in d.model:GetDescendants() do
				left += 1
			end
			check(left == 0, "left behind: %d", left)
			seen = {}
		end
	end
else
	for _, car in IDS do
		id = car
		seen, warned = {}, 0
		DashGauges.fuelShare, DashGauges.odoMiles = 0.62, 18204.4
		phase = "sitting down"
		local d = sit(car)
		local sim
		local most = 0
		phase = "starter"
		drive(d, 0.9, function()
			d.rpm = 0.03
			local n, lit = lamps(d)
			most = math.max(most, #lit)
		end)
		sim = EngineSim.now
		check(sim.id == car, "the engine model runs for %s", sim.id)
		check(sim.volt < 11.5, "the volts don't dip while cranking: %.1f", sim.volt)
		phase = "idle"
		d.engineOn, d.cranking = true, 0
		local peak = {}
		drive(d, 10, function(k)
			d.rpm = 0.12
			if k < 1.7 then
				local _, lit = lamps(d)
				most = math.max(most, #lit)
				for _, s in seen do
					if s.pts and s.target then
						local a, b = s.pts[2], s.pts[#s.pts]
						peak[s] = math.max(peak[s] or 0, (s.n.x - a) / (b - a))
					end
				end
			end
		end)
		local count, lit = lamps(d)
		totals.lamps += count
		if count > 0 then
			check(most >= 3 or car == "nisun_r34", "bulb check: only %d of %d lamps came on", most, count) -- (the R34's are part of its drawing)
			for _, l in lit do
				check(l == "Lamp_low", "%s still burns at idle", l) -- (the lights are on: it is night)
			end
		end
		check(MODE == "none" or count > 0, "no warning lamps")
		check(sim.rpm > 800 and sim.rpm < 1450, "idles at %.0f", sim.rpm)
		check(sim.turbo or sim.boost == 0, "boost without a turbo")
		check(words(d, "idle") >= 0, "")
		-- the needle sweep: only where the real car does it
		for s, share in peak do
			local isRev = s.pts[#s.pts - 1] > 5 and s.pts[#s.pts - 1] < 11 or s.pts[#s.pts - 1] >= 6000
			if SWEEPS[car] == "all" or (SWEEPS[car] == "rpm" and isRev) then
				check(share > 0.8, "a needle that should sweep only reached %.2f", share)
			end
		end
		local swept = 0
		for s, share in peak do
			swept += if share > 0.93 then 1 else 0
		end
		check(swept == 0 or SWEEPS[car] ~= nil, "%d needles swept: the real car's don't", swept)
		local still = snap(d)
		drive(d, 1, function() end)
		check(MODE == "none" or moved(still, snap(d)) <= 8, "the dash flickers at idle: %d things", moved(still, snap(d)))
		phase = "flat out"
		local vmax = top[car] or 190
		local boost = 0
		for _, s in seen do
			s.min, s.max = s.n.x, s.n.x
		end
		local function watch()
			for _, s in seen do
				s.min, s.max = math.min(s.min, s.n.x), math.max(s.max, s.n.x)
				if s.pts then
					local a, b = s.pts[2], s.pts[#s.pts]
					check(s.n.x >= math.min(a, b) - 1e-6 and s.n.x <= math.max(a, b) + 1e-6, "a needle left its scale: %.1f (%.1f to %.1f)", s.n.x, a, b)
				end
			end
		end
		d.throttle, d.gear = 1, "4"
		writes = 0
		drive(d, 20, function(k)
			d.rpm = 0.3 + 0.7 * ((k * 0.45) % 1)
			d.blinker, d.blinkT = "L", d.blinkT + 1 / 30
			boost = math.max(boost, sim.boost)
			watch()
			return vmax * (1 - math.exp(-k / 6))
		end)
		local each = writes / 600 -- (what a frame costs: properties set, with everything moving; 30 frames a second here)
		if each > costly.n then
			costly.n, costly.car = each, car
		end
		check(each < 60, "%.0f properties set a frame", each)
		check(not sim.turbo or boost > 0.6 * sim.boostMax, "the boost only reached %.2f of %.2f", boost, sim.boostMax)
		check(sim.turbo or boost == 0, "boost without a turbo")
		check(sim.water > 60 and sim.water < 112, "water %.0f", sim.water)
		check(sim.oil > 50 and sim.oil < 130, "oil %.0f", sim.oil)
		words(d, "flat out")
		local fast = snap(d)
		local bare = MODE == "none" and (car == "ronin_cz4a" or car == "pleiad_zc6") -- (all new: nothing before the upload)
		check(#d.partNeedles > 0 or bare or moved(still, fast) >= 2, "only %d things moved between idle and flat out", moved(still, fast))
		phase = "cruise"
		d.blinker, d.throttle, d.gear = "", 0.3, "6"
		local fuel = 0.62
		drive(d, 15, function(k)
			d.rpm = 0.45
			fuel -= 0.02 / 30
			DashGauges.fuelShare = fuel
			watch()
			return 62
		end)
		words(d, "cruise")
		check(#d.partNeedles > 0 or bare or moved(fast, snap(d)) >= 2, "only %d things moved between flat out and cruising", moved(fast, snap(d)))
		totals.moves = (totals.moves or 0) + moved(fast, snap(d))
		for _, s in seen do
			if s.target and s.pts then
				local wide = math.abs(s.pts[#s.pts] - s.pts[2])
				check(math.abs(s.n.x - s.target) < wide * 0.02, "a needle stands %.1f off its reading", s.n.x - s.target)
				-- (a real speedometer stops at its last number, whatever the car does; cold oil presses harder)
				local last = s.pts[#s.pts - 1]
				if s.over and s.over > 100 and last >= 120 then
					pegged += 1
				else
					check(s.over == nil or s.over <= last * 1.25, "a reading ran over its scale: %.2f of %.2f", s.over or 0, last)
				end
				check(s.under == nil or s.pts[1] >= 10 or s.pts[1] == 0, "a reading ran under its scale: %.2f of %.2f", s.under or 0, s.pts[1])
			end
			totals.needles += 1
		end
		for _, g in guis(d) do
			check(g.Brightness > 0.2 and g.Brightness < 1.2, "a dash shines with %.2f", g.Brightness)
		end
		phase = "off"
		d.engineOn, d.throttle, d.rpm = false, 0, 0
		drive(d, 9, function()
			watch()
			return 0
		end)
		local gauges = d.dashPanel and d.dashPanel:FindFirstChild("Gauges")
		local dark = gauges and gauges.Brightness == 0 -- (a digital dash: black, nothing is drawn any more)
		for _, s in seen do
			local wide = if s.pts then math.abs(s.pts[#s.pts] - s.pts[2]) else 0
			check(s.pts ~= nil, "a needle that never reads anything")
			if s.pts then
				check(dark or math.abs(s.n.x - s.pts[2]) < wide * 0.02, "a needle still stands at %.1f (rest %.1f)", s.n.x, s.pts[2])
				check(s.max - s.min > wide * (if s.pts[1] >= 150 then 0.02 else 0.08), --[[ (an oil dial that starts at 160 F stands still until the oil is warm, as in the real one) ]] "a needle hardly moved: %.1f of %.1f", s.max - s.min, wide)
			end
		end
		local _, burning = lamps(d)
		check(#burning == 0, "%d lamps still burn", #burning)
		check(warned == 0 or bare, "%d warnings", warned)
		gone(d)
	end
end
print(string.format("%s: %d cars, %d needles, %d lamps, %d speedometers at their last number, most work %.0f properties a frame (%s), %d faults", MODE, #IDS, totals.needles, totals.lamps, pegged, costly.n, costly.car, bad))
os.exit(if bad > 0 then 1 else 0)
