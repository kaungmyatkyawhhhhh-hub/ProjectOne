--!strict
-- The small instruments of the cars that keep their model's own dials (27 Dec 2026): the Gallardos' five small gauges,
-- display and clock, the Countach's five, the Focus's whole binnacle and three pods, the Chirons' two side screens, the
-- gear window in the Veyrons' rev counter. The models had painted needles that never moved. OwnDialsArt (made by
-- tools/moves/own_dials.py) says where everything sits; client/DialNeedles.lua builds this for the car you drive and
-- feeds it. Only on this device, only for this car, drawn only from close by. With a picture still missing (Live.IDS) that
-- car keeps the model's own painted instruments.
-- Needles every frame, numbers and lamps 20 times a second and only when they changed.

local Folder = script.Parent:WaitForChild("DashGauges")
local EngineSim = require(script.Parent:WaitForChild("EngineSim"))
local Live = require(Folder:WaitForChild("Live"))
local LiveCluster = require(Folder:WaitForChild("LiveCluster"))
local Art = require(script.Parent:WaitForChild("OwnDialsArt")) :: any
local LivePush = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("LivePush"))

local OwnDials = {}

local M = 3 -- studs a metre (CarBuilder.STUDS_PER_METRE)
local SEEN = 12 -- studs: from further away nothing of it is drawn
local GEARS = { "R", "N", "1", "2", "3", "4", "5", "6" }

export type Set = {
	update: (dt: number, mph: number, gear: string, kmh: boolean, on: boolean, t: number, tick: boolean, slow: boolean) -> (),
	stop: () -> (),
	hidden: { [Instance]: boolean }, -- the model's dial panels it replaces
}

local function new(className: string, props: { [string]: any }, parent: Instance): any
	local o = Instance.new(className)
	for k, v in props do
		(o :: any)[k] = v
	end
	o.Parent = parent
	return o
end

-- what a needle or a pointer shows
local function reading(bind: string, sim: any, mph: number, top: number?): number
	if bind == "rpm" then
		return sim.rpm
	elseif bind == "mph" then
		return mph
	elseif bind == "kmh" then
		return mph * 1.609
	elseif bind == "power" then
		return sim.load * (top or 1)
	elseif bind == "fuel" then
		return sim.fuel
	elseif bind == "waterC" then
		return sim.water
	elseif bind == "waterCH" then
		return EngineSim.waterShare(sim.water)
	elseif bind == "oilC" then
		return sim.oil
	elseif bind == "oilF" then
		return sim.oil * 1.8 + 32
	elseif bind == "oilBar" then
		return sim.oilp
	elseif bind == "oilPsi" then
		return sim.oilp * 14.5
	elseif bind == "boostPsi" then
		return sim.boost * 14.5
	elseif bind == "volt" then
		return sim.volt
	end
	return 0
end

-- one needle on its spring: from its stop at rest to the reading, never past the ends of its scale
export type Hand = { turn: (number) -> (), bind: string, top: number?, pts: { number }, hz: number, damp: number, s: any, last: number }
function OwnDials.hand(turn: (number) -> (), bind: string, pts: { number }, top: number?): Hand
	local kind = if bind == "oilF" then "oilC" elseif bind == "oilPsi" then "oilBar" elseif bind == "boostPsi" then "boostBar" elseif bind == "power" then "kmh" else bind
	local how = LiveCluster.SWING[kind] or LiveCluster.SWING.fuel
	turn(pts[2])
	return { turn = turn, bind = bind, top = top, pts = pts, hz = how[1], damp = how[2], s = EngineSim.needle(pts[2]), last = pts[2] }
end
function OwnDials.move(h: Hand, sim: any, mph: number, on: boolean, dt: number)
	local pts = h.pts
	local first, last = pts[2], pts[#pts]
	local target, hz = if on then EngineSim.at(pts, reading(h.bind, sim, mph, h.top)) else first, h.hz
	if on and h.sweeps then -- (just switched on: to the end and back, like the drawn dials)
		local t = Live.since()
		if t < Live.SWEEP_TIME then
			local there = first + (last - first) * math.sin(math.clamp(t / Live.SWEEP_TIME, 0, 1) * math.pi)
			target = if last > first then math.max(target, there) else math.min(target, there)
			hz = math.max(hz, 4)
		end
	end
	local a = EngineSim.swing(h.s, target, dt, hz, h.damp)
	local lo, hi = math.min(first, last), math.max(first, last)
	if a < lo or a > hi then -- (the stop at the end of the scale: it bounces a little)
		a = math.clamp(a, lo, hi)
		h.s.x = a
		h.s.v *= -0.2
	end
	if math.abs(a - h.last) > 0.04 then
		h.last = a
		h.turn(a)
	end
end

local ALIGN = { l = Enum.TextXAlignment.Left, r = Enum.TextXAlignment.Right, m = Enum.TextXAlignment.Center }

-- the instruments of this car, or nil when it has none (or their pictures aren't uploaded yet)
function OwnDials.build(model: Model, root: BasePart, id: string, DashGauges: any): Set?
	local car = Art[id]
	local mount = model:GetAttribute("SteerMount")
	if not car or typeof(mount) ~= "CFrame" then
		return nil
	end
	local picture = if car.pic then Live.id(car.pic) else nil
	local pale = car.pale == true and not (car.was and picture) -- (was: the light set this car wore before its own dark one)
	if not picture and car.was then
		picture = Live.id(car.was)
	end
	if car.pic and not picture then
		return nil
	end
	local made: { Instance } = {}
	local hands: { Hand } = {}
	local slides: { any } = {}
	local texts: { { l: TextLabel, bind: string, last: string } } = {}
	local lamps: { (number, boolean) -> () } = {}
	local lights: { (boolean, number) -> () } = {}
	local wakes: { { g: UIGradient, from: Vector2, to: Vector2, done: boolean } } = {}
	local hidden: { [Instance]: boolean } = {}
	local tone = if pale then "gallardo" else "own" -- (Live.glow: how bright, by the hour)

	local function piece(src: { number }, parent: Instance, z: number): ImageLabel
		return new("ImageLabel", { BackgroundTransparency = 1, Image = picture, ImageRectOffset = Vector2.new(src[1], src[2]), ImageRectSize = Vector2.new(src[3], src[4]), ZIndex = z }, parent)
	end
	local function write(parent: Instance, x: number, y: number, w: number, h: number, bind: string, color: { number }, font: string, align: string, z: number): TextLabel
		local l = new("TextLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(x, y),
			Size = UDim2.fromScale(w, h),
			Font = (Enum.Font :: any)[font],
			TextScaled = true,
			TextColor3 = Color3.fromRGB(color[1], color[2], color[3]),
			TextXAlignment = (ALIGN :: any)[align],
			RichText = bind == "gears",
			Text = "",
			ZIndex = z,
		}, parent)
		table.insert(texts, { l = l, bind = bind, last = "" })
		return l
	end

	for n, p in car.panels do
		local face = Vector3.new(p.face[1], p.face[2], p.face[3]).Unit
		local pos = mount.Position + Vector3.new(p.at[1], p.at[2], p.at[3]) * M + face * (((p.gap + 9) / 1000 + LivePush(id, "OwnDial" .. n, "OwnDial" .. n .. " lamps")) * M) -- (+9 mm, 29 Dec: see FLOAT in CarSkin)
		local up = (Vector3.yAxis - face * face.Y).Unit
		local part = new("Part", {
			Name = "OwnDial",
			Size = Vector3.new(p.w * M, p.h * M, 0.01),
			Transparency = 1,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			CastShadow = false,
			Massless = true,
			CFrame = root.CFrame * CFrame.lookAt(pos, pos - face, up) * CFrame.Angles(0, 0, math.rad(p.roll)),
		}, model)
		new("WeldConstraint", { Part0 = root, Part1 = part }, part)
		table.insert(made, part)
		local W, H = if p.src then p.src[3] else p.size[1], if p.src then p.src[4] else p.size[2]
		local gui = new("SurfaceGui", { Name = "OwnDial", Face = Enum.NormalId.Back, CanvasSize = Vector2.new(W, H), LightInfluence = 0, Brightness = 0, MaxDistance = SEEN }, part)
		table.insert(lights, LiveCluster.light(gui, if p.screen then "" else tone, p.screen == true))
		if p.src then
			local img = piece(p.src, gui, 1)
			img.Size = UDim2.fromScale(1, 1)
			if p.wake then
				-- a screen wakes up: its picture runs in from the big dial's side (or from below)
				local g = new("UIGradient", {
					Rotation = if p.wake == "up" then -90 elseif p.wake == "left" then 180 else 0,
					Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.45, 0), NumberSequenceKeypoint.new(0.55, 1), NumberSequenceKeypoint.new(1, 1) }),
				}, img)
				local way = if p.wake == "up" then Vector2.new(0, 1) elseif p.wake == "left" then Vector2.new(1, 0) else Vector2.new(-1, 0)
				table.insert(wakes, { g = g, from = way * 0.6, to = way * -0.6, done = false })
			end
		end
		for _, n in p.needles or {} do
			local w, h = n.src[3], n.src[4]
			local holder: GuiObject
			if n.outer then
				-- (only its outer half is in the picture: it turns with an empty square round the pivot)
				holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(2 * h / W, 2 * h / H), ZIndex = 4 }, gui)
				local img = piece(n.src, holder, 4)
				img.AnchorPoint = Vector2.new(0.5, 0)
				img.Position = UDim2.fromScale(0.5, 0)
				img.Size = UDim2.fromScale(w / (2 * h), 0.5)
			else
				holder = piece(n.src, gui, 4)
				holder.Size = UDim2.fromScale(w / W, h / H)
			end
			holder.AnchorPoint = Vector2.new(0.5, 0.5)
			holder.Position = UDim2.fromScale(n.x / W, n.y / H)
			if n.cap then
				local cap = piece(n.cap, gui, 5)
				cap.AnchorPoint = Vector2.new(0.5, 0.5)
				cap.Position = holder.Position
				cap.Size = UDim2.fromScale(n.cap[3] / W, n.cap[4] / H)
			end
			table.insert(hands, OwnDials.hand(function(a)
				holder.Rotation = a
			end, n.bind, n.pts, n.top))
		end
		for _, sl in p.slides or {} do
			local l = piece(sl.src, gui, 4)
			l.AnchorPoint = Vector2.new(0, 0.5)
			l.Size = UDim2.fromScale(sl.src[3] / W, sl.src[4] / H)
			local xs, ys = {}, {}
			for i = 1, #sl.pts, 3 do
				table.insert(xs, sl.pts[i])
				table.insert(xs, sl.pts[i + 1] / W)
				table.insert(ys, sl.pts[i])
				table.insert(ys, sl.pts[i + 2] / H)
			end
			table.insert(slides, { l = l, bind = sl.bind, xs = xs, ys = ys, last = -1e9 })
		end
		for _, tx in p.texts or {} do
			write(gui, tx[1] / W, tx[2] / H, tx[3] / W, tx[4] / H, tx[5], tx[6], tx[7], tx[8], 6)
		end
		if p.lamps then
			local set = LiveCluster.lamps(gui, id, 3, p.lamps)
			if set then
				table.insert(lamps, set)
			end
		end
	end
	-- the model's dial panels (CarSkin's DialPanel1, 2 ...): those this replaces, and the little red displays on the others
	for _, n in car.hide or {} do
		local panel = model:FindFirstChild("DialPanel" .. n, true)
		local gui = if panel then panel:FindFirstChildOfClass("SurfaceGui") else nil
		if gui then
			gui.Enabled = false
			hidden[gui] = true
		end
	end
	for _, d in car.dials or {} do
		local panel = model:FindFirstChild("DialPanel" .. d.n, true)
		local gui = if panel then panel:FindFirstChildOfClass("SurfaceGui") else nil
		if gui then
			local plate = piece(d.src, gui, 3)
			plate.AnchorPoint = Vector2.new(0.5, 0.5)
			plate.Position = UDim2.fromScale(d.x, d.y)
			plate.Size = UDim2.fromScale(d.w, d.h)
			table.insert(made, plate)
			table.insert(lights, LiveCluster.light(gui, tone, false)) -- (28 Dec: as bright as the small ones beside it; it burned white by day)
			write(plate, 0.05, 0.31, 0.9, 0.52, d.top, d.color, "Sarpanch", "r", 4)
			write(plate, 0.05, 0.76, 0.9, 0.4, d.low, d.color, "Sarpanch", "r", 4)
		end
	end

	local miles = LiveCluster.miles(DashGauges)
	local vals: { [string]: string } = {}
	return {
		hidden = hidden,
		update = function(dt: number, mph: number, gear: string, kmh: boolean, on: boolean, t: number, tick: boolean, slow: boolean)
			local sim = EngineSim.now
			for _, h in hands do
				OwnDials.move(h, sim, mph, on, dt)
			end
			for _, l in lights do
				l(on, dt)
			end
			for _, w in wakes do
				if on and t < 1.2 then
					w.done = false
					w.g.Enabled = true
					local k = math.clamp((t - 0.15) / 0.8, 0, 1)
					w.g.Offset = w.from:Lerp(w.to, k * k * (3 - 2 * k))
				elseif not w.done then
					w.done = true
					w.g.Enabled = false
				end
			end
			if not tick then
				return
			end
			for _, l in lamps do
				l(t, on)
			end
			for _, s in slides do
				local v = reading(s.bind, sim, mph)
				if math.abs(v - s.last) > 0.002 then
					s.last = v
					s.l.Position = UDim2.fromScale(EngineSim.at(s.xs, v), EngineSim.at(s.ys, v))
				end
			end
			vals.speed = tostring(math.floor((if kmh then mph * 1.609 else mph) + 0.5))
			vals.gear = gear
			if slow or vals.odo == nil then
				local far = if kmh then miles() * 1.609 else miles()
				local unit = if kmh then "km" else "mi"
				local air = LiveCluster.outside()
				vals.unit = if kmh then "km/h" else "MPH"
				vals.odo = string.format("%06d %s", math.floor(far), unit)
				vals.trip = string.format("%.1f %s", if kmh then sim.km else sim.km / 1.609, unit)
				vals.range = string.format("%d %s", math.floor((if kmh then 500 else 310) * sim.fuel), unit)
				vals.outside = if kmh then string.format("%.1f °C", air) else string.format("%.0f °F", air * 1.8 + 32)
				vals.clock = LiveCluster.clock()
				vals.date = os.date("%d.%m.%Y") :: string
			end
			local row = {}
			for i, g in GEARS do
				row[i] = if g == gear then '<font color="#FF6A3C">' .. g .. "</font>" else g
			end
			vals.gears = table.concat(row, " ")
			local dark = not on or t < 0.75 -- (the numbers come when the screen is there)
			for _, o in texts do
				local s = if dark then "" else vals[o.bind] or ""
				if s ~= o.last then
					o.last = s
					o.l.Text = s
				end
			end
		end,
		stop = function()
			for _, o in made do
				o:Destroy()
			end
			for gui: any in hidden do
				gui.Enabled = true
			end
		end,
	}
end

return OwnDials
