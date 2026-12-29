--!strict
-- Every instrument of the car you drive, once a frame (27 Dec 2026; this was a block in Driving/Render.lua and
-- setClusterPower in Driving/init.lua). It runs the engine model (EngineSim), says when the dash is on (DashGauges.switch),
-- and moves: the drawn dashboards (DashGauges), the needles on the model's own dials
-- (CarSkin.DIAL_NEEDLES), the Veyrons' needle parts (CarSkin.OWN_NEEDLES) and the small instruments (OwnDials).
--   DialNeedles.frame(d, dt, mph, units)   from Driving/Render, d = Driving's own state of the car
--   DialNeedles.power(d, on, units)        from Driving/init: the engine went on or off, or the speed units changed
-- Needles are weights on springs, every frame. Numbers, lamps and bars 20 times a second, only what changed. Nothing runs
-- when nobody drives, and never for somebody else's car.

local Audio = require(script.Parent:WaitForChild("Audio"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay"))
local DashGauges = require(script.Parent:WaitForChild("DashGauges")) :: any
local EngineSim = require(script.Parent:WaitForChild("EngineSim"))
local Live = require(script.Parent.DashGauges:WaitForChild("Live"))
local LiveCluster = require(script.Parent.DashGauges:WaitForChild("LiveCluster")) :: any
local OwnDials = require(script.Parent:WaitForChild("OwnDials"))
local CabinShade = require(script.Parent:WaitForChild("CabinShade"))

local DialNeedles = {}

local HZ, SLOW = 1 / 20, 0.5
local FAR, FAR_HZ = 14, 1 / 5 -- studs from the eye to the car's middle: the usual view from behind needs no fine needles
local LOW_FUEL, FUEL_AGAIN = 0.12, 0.2 -- (the same share as EngineSim's lamp; the chime is ready again above the second)
local CHIME = { fuel = 0.35, hand = 0.4 } -- volumes

-- what is built for the car driven now
type Work = {
	model: Model,
	units: string,
	on: boolean?,
	hands: { any }, -- needles that turn a picture
	parts: { any }, -- the model's own needle parts
	texts: { any },
	lights: { any },
	own: any,
	wait: number, -- seconds since the small instruments were moved
	quick: number,
	slow: number,
	fuelSaid: boolean,
	handSaid: boolean,
	handT: number,
}
local work: Work? = nil

local function flat(scale: { { number } }): { number }
	local out = {}
	for _, p in scale do
		table.insert(out, p[1])
		table.insert(out, p[2])
	end
	return out
end

-- a sound of its own, once; while the bank doesn't have it yet nothing happens
local function chime(key: string, volume: number)
	if SoundPlay.has(key) then
		Audio.play(key, volume)
	end
end

local EVEN = { 0, 0, 1, 240 } -- (a needle without a scale of its own: 240 degrees from end to end)
local PART_BIND: { [string]: string } = { rpm = "rpm", power = "power", oil = "oilF" }

local function clear()
	local w = work
	work = nil
	CabinShade.leave()
	if w and w.own then
		w.own.stop()
	end
end

local function start(d: any, units: string): Work
	clear()
	local w: Work = { model = d.model, units = units, on = nil, hands = {}, parts = {}, texts = {}, lights = {}, own = nil, wait = 0, quick = 1, slow = 10, fuelSaid = false, handSaid = false, handT = 0 }
	work = w
	EngineSim.use(d.spec.Id)
	CabinShade.sit(d.model)
	if not d.dashPanel then
		Live.switch(true) -- (DashGauges.build does it for the drawn ones: you just sat down)
	end
	local ok, own = pcall(OwnDials.build, d.model, d.root, d.spec.Id, DashGauges)
	if ok then
		w.own = own
	else
		warn("[CityLegends] small instruments failed:", own)
	end
	local hidden = if w.own then w.own.hidden else {}
	for _, n in d.dialNeedles do
		local gui = n.gui:FindFirstAncestorWhichIsA("SurfaceGui")
		if not (gui and hidden[gui]) then
			local needle = n.gui
			local bind = if n.kind == "speed" then (if n.unit == "kmh" then "kmh" else "mph") else "rpm"
			table.insert(w.hands, OwnDials.hand(function(a)
				needle.Rotation = a
			end, bind, flat(n.scale)))
			if gui then
				-- painted dials (a picture or a drawn face under the needle) or a needle alone over the model's lit screen
				local face = gui:FindFirstChildOfClass("ImageLabel") ~= nil
				local pale = string.sub(d.spec.Id, 1, 12) == "lambrini_lp5"
				table.insert(w.lights, LiveCluster.light(gui, if pale then "gallardo" elseif face then "own" else "", false))
			end
		end
	end
	for _, n in d.partNeedles do
		local pts = if n.scale then flat(n.scale) else EVEN
		local bind = if n.kind == "speed" then (if n.unit == "kmh" then "kmh" else "mph") else PART_BIND[n.kind] or n.kind
		local p = { n = n, turn = 0, share = n.scale == nil, h = nil :: any }
		p.h = OwnDials.hand(function(a)
			p.turn = a
		end, bind, if n.kind == "fuel" then { 0, pts[2], 1, pts[#pts] } else pts, pts[#pts - 1])
		local sweep = Live.SWEEP_PARTS[d.spec.Id]
		p.h.sweeps = sweep == "all" or (sweep == "rpm" and bind == "rpm")
		if p.share then
			p.h.pts = if n.kind == "speed" then { 0, 0, if n.unit == "kmh" then 257 else 160, 240 } else { 0, 0, 8000, 240 }
		end
		table.insert(w.parts, p)
	end
	for _, n in d.guiNeedles do
		local g, base = n.gui, n.base
		table.insert(w.hands, OwnDials.hand(function(a)
			g.Rotation = base + a
		end, if n.kind == "speed" then "mph" else "rpm", if n.kind == "speed" then { 0, 0, 160, 240 } else { 0, 0, 8000, 240 }))
	end
	for _, tl in d.guiTexts do
		local gui = tl.label:FindFirstAncestorWhichIsA("SurfaceGui")
		if not (gui and hidden[gui]) then
			table.insert(w.texts, { l = tl.label, kind = tl.kind, unit = tl.unit, last = tl.label.Text })
			if gui and gui.LightInfluence == 0 then
				table.insert(w.lights, LiveCluster.light(gui, "", true))
			end
		end
	end
	-- (Driving lets go of these when you get out)
	table.insert(d.connections, {
		Disconnect = function()
			if work == w then
				clear()
			end
		end,
	})
	return w
end

-- the dashboards the game drew before the live ones: they go out by being taken away, and start again with their sweep
local function old(panel: BasePart): boolean
	local style = panel:GetAttribute("Style")
	return not (type(style) == "string" and (string.sub(style, 1, 4) == "Live" or style == "AventadorSVJ"))
end

local function rebuild(d: any, on: boolean, quiet: boolean)
	local panel = d.dashPanel
	local gui = panel:FindFirstChild("Gauges")
	if gui then
		gui:Destroy()
	end
	d.dashUpdate = nil
	if on then
		local ok, upd = pcall(DashGauges.build, panel, quiet)
		d.dashUpdate = if ok then upd else nil
	end
end

function DialNeedles.power(d: any, on: boolean, units: string)
	DashGauges.setUnits(units)
	local w = work
	local changed = w ~= nil and w.model == d.model and w.units ~= units
	if w and changed then
		w.units = units
		w.slow = 10
	end
	if d.dashPanel then
		if old(d.dashPanel) then
			rebuild(d, on, false)
		elseif changed or not d.dashUpdate then
			rebuild(d, true, true) -- (same car, other units: without the start-up show)
		end
	end
end

local function chimes(w: Work, d: any, mph: number, dt: number)
	local sim = EngineSim.now
	if sim.fuel > FUEL_AGAIN then
		w.fuelSaid = false
	elseif sim.fuel < LOW_FUEL and not w.fuelSaid and Live.since() > 3.5 then -- (after the bulb check)
		w.fuelSaid = true
		chime("LowFuel", CHIME.fuel)
	end
	-- driving off with the handbrake still on
	if d.parkBrake and mph > 4 then
		w.handT += dt
		if w.handT > 0.6 and not w.handSaid then
			w.handSaid = true
			chime("HandbrakeChime", CHIME.hand)
		end
	elseif not d.parkBrake then
		w.handT, w.handSaid = 0, false
	end
end

local function step(d: any, dt: number, mph: number, units: string)
	local w = work
	if not w or w.model ~= d.model then
		w = start(d, units)
	end
	local W = w :: Work
	EngineSim.frame(d, dt, mph, DashGauges.fuelShare or 0.8, DashGauges.checkEngine or 0, DashGauges.cruiseMph ~= nil)
	local on = d.engineOn == true or (d.cranking or 0) > 0
	if on ~= W.on then
		if W.on ~= nil or not on then
			Live.switch(on)
		end
		W.on = on
	end
	if d.dashUpdate then
		-- (the clusters read 0..1 as idle to the limiter; the engine idles at 0.12)
		pcall(d.dashUpdate, mph, d.gear, math.clamp((d.rpm - 0.12) / 0.88, 0, 1))
	end
	local sim = EngineSim.now
	if #W.parts > 0 then -- (loose parts: they have to go along with the car every frame)
		local at = d.root.CFrame
		for _, p in W.parts do
			OwnDials.move(p.h, sim, mph, on, dt)
			local n = p.n
			-- the pivot's +Z looks at the driver: a negative turn is clockwise as the driver sees it
			n.part.CFrame = at * n.pivot * CFrame.Angles(0, 0, -math.rad(p.turn - (if p.share then 0 else n.rest))) * n.offset
		end
	end
	W.wait += dt
	local cam = workspace.CurrentCamera
	if W.wait < FAR_HZ and cam and (cam.CFrame.Position - d.root.Position).Magnitude > FAR then
		return
	end
	dt = W.wait
	W.wait = 0
	for _, h in W.hands do
		OwnDials.move(h, sim, mph, on, dt)
	end
	for _, l in W.lights do
		l(on, dt)
	end
	W.quick += dt
	W.slow += dt
	local since = W.quick
	local tick, slow = since >= HZ, false
	if tick then
		W.quick = 0
		slow = W.slow >= SLOW
		if slow then
			W.slow = 0
		end
	end
	if W.own then
		W.own.update(dt, mph, d.gear, units == "kmh", on, Live.since(), tick, slow)
	end
	if tick then
		for _, o in W.texts do
			local s = if not on then "" elseif o.kind == "Speed" then tostring(math.floor((if (o.unit or units) == "kmh" then mph * 1.609 else mph) + 0.5)) elseif o.kind == "RPM" then tostring(math.floor(sim.rpm / 100) * 100) else d.gear
			if s ~= o.last then
				o.last = s
				o.l.Text = s
			end
		end
		chimes(W, d, mph, since)
	end
end

local said = false
function DialNeedles.frame(d: any, dt: number, mph: number, units: string)
	local ok, err = pcall(step, d, dt, mph, units) -- (a fault in a dial must never stop the camera or the car)
	if not ok and not said then
		said = true
		warn("[CityLegends] dials failed:", err)
	end
end

return DialNeedles
