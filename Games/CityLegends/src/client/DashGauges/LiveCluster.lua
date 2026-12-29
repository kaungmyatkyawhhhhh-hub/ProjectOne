--!strict
-- The redrawn dashboards at work (moved out of Clusters.lua and grown, 27 Dec 2026). LamboClusterArt holds the pictures and
-- the pieces over them (tools/lambo/cluster_live.py), LiveArt the second picture (tools/moves/dash_live.py), Live the tables.
-- The readings come from EngineSim; needles are weights on springs; a lamp or a number is only touched when it changes.
--   every frame  the needles and the rev band (the needle of a digital dash)
--   20 a second  numbers, lamps, bars
--   5 a second   everything, while the camera is far from the dash (the usual view from behind the car)

local Lighting = game:GetService("Lighting")
local EngineSim = require(script.Parent.Parent:WaitForChild("EngineSim"))
local Live = require(script.Parent:WaitForChild("Live"))

type Update = (mph: number, gear: string, rpm: number) -> ()

local HZ = 1 / 20
local FAR, FAR_HZ = 14, 1 / 5 -- studs from the eye to the dash
local ORDER = { "R", "N", "1", "2", "3", "4", "5", "6", "7" }

-- how each kind of needle moves: how quick (Hz) and how damped (1 = no overshoot)
local SWING: { [string]: { number } } = {
	rpm = { 4.5, 0.72 },
	kmh = { 2.4, 0.85 },
	mph = { 2.4, 0.85 },
	dial = { 2.4, 0.85 },
	fuel = { 0.55, 1 },
	water = { 0.6, 1 },
	waterCH = { 0.6, 1 },
	waterC = { 0.6, 1 },
	oilC = { 0.6, 1 },
	oilBar = { 1.8, 0.85 },
	boostBar = { 5, 0.7 },
	volt = { 1.4, 0.95 },
	charge = { 0.8, 1 },
}

-- the bits both kinds of dashboards use: the warning lamps of one dash
local LiveCluster = {}

LiveCluster.SWING = SWING

-- lamps over a dashboard: `area` = its frame (W x H of its own pixels), `name` = its row in Live.LAMPS (or the row itself)
function LiveCluster.lamps(area: GuiObject | SurfaceGui, name: string, z: number, row: { [string]: { number } }?): ((t: number, on: boolean) -> ())?
	local places, picture = row or Live.LAMPS[name], Live.id("dash_lamps")
	if not places or not picture then
		return nil
	end
	local lamps: { { l: ImageLabel, name: string, lit: boolean } } = {}
	for key, at in places do
		local spec = Live.LAMP[key]
		local l = Instance.new("ImageLabel")
		l.Name = "Lamp_" .. key
		l.BackgroundTransparency = 1
		l.AnchorPoint = Vector2.new(0.5, 0.5)
		l.Position = UDim2.fromScale(at[1] / 1000, at[2] / 1000)
		l.Size = UDim2.fromScale(at[3] / 1000, at[3] / 1000)
		l.SizeConstraint = Enum.SizeConstraint.RelativeYY
		l.Image = picture
		l.ImageRectSize = Vector2.new(64, 64)
		l.ImageRectOffset = Vector2.new(spec[1] % 8 * 64, spec[1] // 8 * 64)
		l.ImageColor3 = spec[2]
		l.Visible = false
		l.ZIndex = z
		l.Parent = area
		table.insert(lamps, { l = l, name = key, lit = false })
	end
	return function(t: number, on: boolean)
		local now = EngineSim.lamps :: any
		for _, o in lamps do
			local lit = false
			if on then
				lit = Live.burns(o.name, now, t, EngineSim.now.on)
			end
			if lit ~= o.lit then
				o.lit = lit
				o.l.Visible = lit
			end
		end
	end
end

-- a digital dash waking up: a black cover in the dash's own shape, its lines drawing themselves, then the light comes up.
-- Returns a function that is called with the seconds since the start until it answers true (finished)
function LiveCluster.wake(area: GuiObject, name: string, covers: { ImageLabel }, line: ImageLabel?): (t: number) -> boolean
	local how = Live.SCREENS[name]
	local dark: { ImageLabel } = {}
	for _, c in covers do
		local d = c:Clone()
		d.Name = "Wake"
		d.ImageColor3 = Color3.new(0, 0, 0)
		d.ZIndex = 8
		d.Visible = false
		d.Parent = area
		table.insert(dark, d)
	end
	local grad: UIGradient? = nil
	local streaks: { ImageLabel } = {}
	if line and how then
		line.ImageColor3 = how.color
		line.ZIndex = 9
		line.Visible = false
		local g = Instance.new("UIGradient")
		g.Rotation = if how.way == "up" then -90 else 0
		g.Parent = line
		grad = g
		local picture = Live.id("dash_lamps")
		if picture then
			for _ = 1, if how.way == "up" then 1 else 2 do
				local s = Instance.new("ImageLabel")
				s.Name = "Wake"
				s.BackgroundTransparency = 1
				s.AnchorPoint = Vector2.new(0.5, 0.5)
				s.Image = picture
				s.ImageRectSize = Vector2.new(64, 64)
				s.ImageRectOffset = Vector2.new(128, 128)
				s.ImageColor3 = how.color
				s.Rotation = if how.way == "up" then 0 else 90
				s.ZIndex = 10
				s.Visible = false
				s.Parent = area
				table.insert(streaks, s)
			end
		end
	end
	local shown = false
	return function(t: number): boolean
		local over = t >= Live.WAKE
		if over and not shown then
			return true
		end
		shown = not over
		for _, d in dark do
			d.Visible = not over
			d.ImageTransparency = math.clamp((t - 0.7) / 0.45, 0, 1)
		end
		for _, s in streaks do
			s.Visible = not over and t > 0.1 and t < 0.85
		end
		if line and grad and how then
			line.Visible = not over and t > 0.1
			line.ImageTransparency = math.clamp((t - 0.95) / 0.4, 0, 1)
			local p = math.clamp((t - 0.1) / 0.7, 0, 1)
			p = p * p * (3 - 2 * p)
			local e = 0.06 -- (how soft the drawing edge is)
			local keys: { NumberSequenceKeypoint }
			if p >= 0.999 then
				keys = { NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) }
			elseif how.way == "up" then
				local a = math.clamp(p, 0.001, 0.93)
				keys = { NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(a, 0), NumberSequenceKeypoint.new(a + e, 1), NumberSequenceKeypoint.new(1, 1) }
			elseif how.way == "in" then
				local a = math.clamp(p / 2, 0.001, 0.43)
				keys = { NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(a, 0), NumberSequenceKeypoint.new(a + e, 1), NumberSequenceKeypoint.new(1 - a - e, 1), NumberSequenceKeypoint.new(1 - a, 0), NumberSequenceKeypoint.new(1, 0) }
			else
				local a = math.clamp(0.5 - p / 2, 0.001, 0.499 - e)
				keys = { NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(a, 1), NumberSequenceKeypoint.new(a + e, 0), NumberSequenceKeypoint.new(1 - a - e, 0), NumberSequenceKeypoint.new(1 - a, 1), NumberSequenceKeypoint.new(1, 1) }
			end
			grad.Transparency = NumberSequence.new(keys)
			-- the light at the edge that draws
			for i, s in streaks do
				if how.way == "up" then
					s.Position, s.Size = UDim2.fromScale(0.5, 1 - p), UDim2.fromScale(1.1, 0.5)
				else
					local x = if how.way == "in" then p / 2 else 0.5 - p / 2
					s.Position, s.Size = UDim2.fromScale(if i == 1 then x else 1 - x, 0.5), UDim2.fromScale(0.42, 0.8)
				end
				s.ImageTransparency = math.clamp((t - 0.65) / 0.2, 0, 1) * 0.9 + 0.1
			end
		end
		return over
	end
end

-- the light of the whole dash: lit, or off. A digital screen goes black; printed dials stay in the light of the cabin.
-- `name` = its row in Live (Live.glow says how bright at this hour)
function LiveCluster.light(gui: SurfaceGui, name: string, screen: boolean): (on: boolean, dt: number) -> ()
	local k, shine = -1, -1
	local shownB, shownI = -1, -1
	return function(on: boolean, dt: number)
		local want = if on then 1 else 0
		if k ~= want then
			k = if k < 0 then want elseif k < want then math.min(want, k + dt / (if screen then 0.05 else 0.25)) else math.max(want, k - dt / (if screen then 0.35 else 0.6))
		end
		local bright, cabin = Live.glow(name, on and Live.since() < Live.SWEEP_TIME)
		shine = if shine < 0 then bright else shine + (bright - shine) * math.min(1, dt * 5)
		local b = if screen then shine * k else shine
		-- (29 Dec) by day nearly their own light, on or off: the noon sun burnt the white dials out
		local i = if screen then 0 else 0.15 * cabin + (1 - k) * (1 - cabin)
		if math.abs(b - shownB) > 0.004 or (b == 0 and shownB ~= 0) then
			shownB = b
			gui.Brightness = b
		end
		if math.abs(i - shownI) > 0.01 or (i % 1 == 0 and shownI ~= i) then
			shownI = i
			gui.LightInfluence = i
		end
	end
end

-- true when this frame may be skipped: the eye is far from the dash and it was drawn a moment ago
function LiveCluster.rest(gui: SurfaceGui, dt: number): boolean
	if dt >= FAR_HZ then
		return false
	end
	local cam, panel = workspace.CurrentCamera, gui.Parent
	return cam ~= nil and panel ~= nil and panel:IsA("BasePart") and (cam.CFrame.Position - panel.Position).Magnitude > FAR
end

function LiveCluster.clock(): string
	local h = Lighting.ClockTime % 24
	return string.format("%02d:%02d", math.floor(h), math.floor(h % 1 * 60))
end

-- Yangon's air by the game's clock, in half degrees
function LiveCluster.outside(): number
	return math.floor((30 + 4 * math.cos((Lighting.ClockTime - 14.5) / 24 * 2 * math.pi)) * 2 + 0.5) / 2
end

-- the car's miles right now: the server's count, and between its updates what was driven since
function LiveCluster.miles(DashGauges: any): () -> number
	local from: number?, km = nil, 0
	return function(): number
		local real = DashGauges.odoMiles :: number?
		if real and real ~= from then
			from, km = real, EngineSim.now.km
		end
		return (from or 350) + math.max(EngineSim.now.km - km, 0) / 1.609
	end
end

-- the engine's readings by the names the picture tables use
function LiveCluster.reading(DashGauges: any, bind: string): number
	local sim = EngineSim.now
	if bind == "fuel" then
		return DashGauges.fuelShare or 0.8
	elseif bind == "water" or bind == "waterCH" then
		return EngineSim.waterShare(sim.water)
	elseif bind == "waterC" then
		return sim.water
	elseif bind == "oilC" then
		return sim.oil
	elseif bind == "oilBar" then
		return sim.oilp
	elseif bind == "boostBar" then
		return sim.boost
	elseif bind == "volt" then
		return sim.volt
	elseif bind == "charge" then
		return sim.charge
	end
	return 0
end

-- a bar over a dashboard: e = its row in LiveArt (rect, left, top, bind, grow, steps, scale), uncovered from its foot;
-- steps = whole blocks at a time. Returns its setter (0..1)
function LiveCluster.bar(l: ImageLabel, e: { any }, W: number, H: number, A: number): (share: number) -> ()
	local grow, steps, last = e[8], e[9], -1
	local tall = grow == "up" or grow == "down"
	return function(share: number)
		share = math.clamp(share, 0, 1)
		if steps > 0 then
			share = math.floor(share * steps + 0.5) / steps
		end
		if math.abs(share - last) * (if tall then e[4] else e[3]) < 0.5 then
			return
		end
		last = share
		local x, y, w, h = 0, 0, e[3], e[4]
		if tall then
			h *= share
			y = if grow == "up" then e[4] - h else 0
		else
			w *= share
			x = if grow == "left" then e[3] - w else 0
		end
		l.Visible = share > 0
		l.ImageRectOffset = Vector2.new(e[1] + x, e[2] + y)
		l.ImageRectSize = Vector2.new(w, h)
		l.Position = UDim2.fromScale((e[5] + x / A) / W, (e[6] + y / A) / H)
		l.Size = UDim2.fromScale(w / A / W, h / A / H)
	end
end

-- E = DashGauges' own helpers (new, spd, alt, unit, altUnit, get_KMH, DashGauges)
function LiveCluster.make(E: any): (gui: SurfaceGui, name: string, flag: string?) -> Update
	local DashGauges, new, spd, alt, unit, altUnit = E.DashGauges, E.new, E.spd, E.alt, E.unit, E.altUnit
	local pointOn = EngineSim.at

	return function(gui: SurfaceGui, name: string, flag: string?): Update
		local Extra = require(script.Parent:WaitForChild("LiveArt")) :: any
		-- the pictures there are: this dash's own, or while they aren't uploaded the shared drawing's
		local own = Extra[name]
		local second = own ~= nil and (own.only == true or Live.id("dash_" .. name) ~= nil)
		local whole = Live.WHOLE[name] and second and Live.id("dash_" .. name .. "_bg_1") ~= nil and Live.id("dash_" .. name .. "_bg_2") ~= nil
		local base = Live.SAME[name] or name
		if Live.SAME[name] and not whole then
			name = base -- (its own colours aren't there yet: the shared drawing, live as that one is)
			own = Extra[name]
			second = own ~= nil and Live.id("dash_" .. name) ~= nil
		end
		local X = if second and (whole or not Live.WHOLE[name]) then own else nil
		local Art = (require(script.Parent.Parent:WaitForChild("LamboClusterArt")) :: any)[base]
		if not Art then
			-- a dashboard that is all new: nothing at all until its pictures are there (the model's own dials show)
			local sheet = Live.id("dash_" .. name .. "_sheet_1")
			if not X or not sheet then
				-- (27 Dec 2026: the GDB's was empty in Studio, whose LamboClusterArt was an older copy without it)
				warn("[CityLegends] no drawing for the dashboard " .. name .. ": LamboClusterArt has no such entry, and LiveArt / Live.IDS have no pictures of it")
				gui.Enabled = false
				return function() end
			end
			Art = table.clone(X.art)
			Art.sheets = { sheet }
		end
		local bgIds = if whole then { Live.id("dash_" .. name .. "_bg_1"), Live.id("dash_" .. name .. "_bg_2") } else Art.bg
		local sheets: { any } = table.clone(Art.sheets)
		sheets[0] = if X then Live.id("dash_" .. name) else nil -- (sheet 0 = the second picture)
		local drop: { [string]: { [number]: boolean } } = {}
		for what, list in if X and X.drop then X.drop else {} do
			drop[what] = {}
			for _, i in list do
				drop[what][i] = true
			end
		end
		local function kept(what: string, i: number): boolean
			return not (drop[what] and drop[what][i])
		end

		gui.CanvasSize = Vector2.new(gui.CanvasSize.X * 2, 600) -- twice the usual: the pictures are sharp
		local W, H, A = Art.W, Art.H, Art.A
		local screen = Live.SCREENS[name] ~= nil
		-- (fills the panel, which is fitted to the car's screen; clear = the cut-away corners stay see-through)
		local area = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = if Art.clear then 1 else 0, BorderSizePixel = 0 }, gui)
		local split = Art.split / W
		local bg1 = new("ImageLabel", { BackgroundTransparency = 1, Image = bgIds[1], Size = UDim2.fromScale(split, 1), ZIndex = 1 }, area)
		local bg2 = new("ImageLabel", { BackgroundTransparency = 1, Image = bgIds[2], Position = UDim2.fromScale(split, 0), Size = UDim2.fromScale(1 - split, 1), ZIndex = 1 }, area)
		local function piece(sheet: number, x: number, y: number, w: number, h: number, left: number, top: number, z: number): ImageLabel
			return new("ImageLabel", {
				BackgroundTransparency = 1,
				Image = sheets[sheet],
				ImageRectOffset = Vector2.new(x, y),
				ImageRectSize = Vector2.new(w, h),
				Position = UDim2.fromScale(left / W, top / H),
				Size = UDim2.fromScale(w / A / W, h / A / H),
				Visible = false,
				ZIndex = z,
			}, area)
		end
		local function sprite(e: { any }, left: number, top: number, z: number): ImageLabel
			return piece(e[1], e[2], e[3], e[4], e[5], left, top, z)
		end
		-- clean pieces over what was painted still
		for _, e in if X then X.patches or {} else {} do
			new("ImageLabel", {
				BackgroundTransparency = 1,
				Image = sheets[0],
				ImageRectOffset = Vector2.new(e[1], e[2]),
				ImageRectSize = Vector2.new(e[3], e[4]),
				Position = UDim2.fromScale(e[5] / W, e[6] / H),
				Size = UDim2.fromScale(e[7] / W, e[8] / H),
				ZIndex = 1,
			}, area)
		end
		local blocks: { { l: ImageLabel, v: number, mph: boolean, lit: boolean } } = {}
		for i, e in Art.blocks do
			if kept("blocks", i) then
				table.insert(blocks, { l = sprite(e, e[6], e[7], 2), v = e[8], mph = e[9] == "mph", lit = false }) -- (e[9] "mph": lit by the speed)
			end
		end
		-- a picture that is uncovered from the left as its value grows
		local function reveal(e: { any }): (share: number) -> ()
			local l = sprite(e, e[6], e[7], 2)
			l.Visible = true
			local last = -1
			return function(share: number)
				share = math.clamp(share, 0, 1)
				if math.abs(share - last) * e[4] >= 0.5 then
					last = share
					l.ImageRectSize = Vector2.new(e[4] * share, e[5])
					l.Size = UDim2.fromScale(e[4] * share / A / W, e[5] / A / H)
				end
			end
		end
		local fills: { { set: (number) -> (), e: any } } = {}
		for i, e in Art.fills do
			if kept("fills", i) then
				table.insert(fills, { set = reveal(e), e = e })
			end
		end
		local fuels: { (number) -> () } = {}
		for i, e in Art.fuels or {} do
			if kept("fuels", i) then
				table.insert(fuels, reveal(e))
			end
		end
		local shows: { { l: ImageLabel, when: string, also: string?, lit: boolean } } = {}
		local also: { [number]: string } = Live.ALSO[name] or {}
		for i, e in Art.shows do
			if kept("shows", i) then
				table.insert(shows, { l = sprite(e, e[6], e[7], 3), when = if also[i] and e[8] == "start" then "" else e[8], also = also[i], lit = false })
			end
		end
		for _, e in if X then X.shows or {} else {} do
			table.insert(shows, { l = piece(0, e[1], e[2], e[3], e[4], e[5], e[6], 3), when = e[7], lit = false })
		end
		local bars: { any } = {}
		for _, e in if X then X.bars or {} else {} do
			table.insert(bars, { set = LiveCluster.bar(piece(0, e[1], e[2], e[3], e[4], e[5], e[6], 2), e, W, H, A), bind = e[7], pts = e[10] })
		end
		-- marker lines that slide along a scale: value -> middle and turn
		local slides: { any } = {}
		for _, e in if X then X.slides or {} else {} do
			local l = piece(0, e[1], e[2], e[3], e[4], 0, 0, 3)
			l.AnchorPoint = Vector2.new(0.5, 0.5)
			l.Visible = true
			local xs: { { number } } = { {}, {}, {} }
			for i = 1, #e[6], 4 do
				for k = 1, 3 do
					table.insert(xs[k], e[6][i])
					table.insert(xs[k], e[6][i + k])
				end
			end
			table.insert(slides, { l = l, bind = e[5], xs = xs, last = -1e9 })
		end
		-- needles: a picture drawn pointing up, its pivot in its middle, turned by a table of value, angle
		local needles: { any } = {}
		local sweep = Live.SWEEP[name]
		local function addNeedle(l: ImageLabel, bind: string, pts: { number }, other: { number }?)
			l.Visible = true
			local how = SWING[bind] or SWING.fuel
			local n = { l = l, bind = bind, pts = pts, alt = other, hz = how[1], damp = how[2], s = EngineSim.needle(pts[2]), last = pts[2], sweeps = sweep == "all" or (sweep == "rpm" and bind == "rpm") }
			l.Rotation = pts[2]
			table.insert(needles, n)
		end
		for i, e in Art.needles or {} do
			if kept("needles", i) then
				addNeedle(sprite(e, e[6] - e[4] / A / 2, e[7] - e[5] / A / 2, 4), e[8], e[9], e[10])
			end
		end
		for _, e in if X then X.needles or {} else {} do
			addNeedle(piece(0, e[1], e[2], e[3], e[4], e[5] - e[3] / A / 2, e[6] - e[4] / A / 2, 4), e[7], e[8])
		end
		-- the line that rides on the rev band
		local marker = Art.marker
		local mark: Frame?, halo: Frame? = nil, nil
		local markAt: { { number } } = { {}, {}, {}, {} }
		if marker then
			local color = Color3.fromRGB(marker.color[1], marker.color[2], marker.color[3])
			local function strip(see: number): Frame
				return new("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = color, BackgroundTransparency = see, ZIndex = 4 }, area)
			end
			mark = strip(0)
			halo = if marker.glow > 0 then strip(0.6) else nil
			for i = 1, #marker.pts, 5 do
				for k = 1, 4 do
					table.insert(markAt[k], marker.pts[i])
					table.insert(markAt[k], marker.pts[i + k])
				end
			end
		end
		local gears: { [string]: ImageLabel } = {}
		for ch, e in Art.gear.sprites do
			gears[ch] = sprite(e, Art.gear.x - e[4] / A / 2, Art.gear.y - e[5] / A / 2, 5)
		end
		-- a line of glyphs, its middle at y; align "l" / "r" / "m" at x
		local readouts: { any } = {}
		local function addReadout(r: any, f: any, second: boolean)
			local pool: { ImageLabel } = {}
			for i = 1, r.len do
				pool[i] = new("ImageLabel", { BackgroundTransparency = 1, ImageColor3 = Color3.fromRGB(r.color[1], r.color[2], r.color[3]), Visible = false, ZIndex = 6 }, area)
			end
			table.insert(readouts, { r = r, pool = pool, f = f, second = second, last = false })
		end
		for _, r in Art.readouts do
			addReadout(r, Art.fonts[r.font], false)
		end
		for _, r in if X then X.readouts or {} else {} do
			addReadout(r, X.fonts[r.font], true)
		end
		local function setText(o: any, s: string?)
			if s == o.last then
				return
			end
			o.last = s
			local r, f = o.r, o.f
			local text = s or ""
			local k = if o.second then 0 else 1 -- (glyphs of the second picture have no sheet number in front)
			local width = 0
			for i = 1, math.min(#text, r.len) do
				local g = f[text:sub(i, i)]
				width += if g then g[7 + k] else 0
			end
			local pen = if r.align == "r" then r.x - width elseif r.align == "m" then r.x - width / 2 else r.x
			for i = 1, r.len do
				local g = if i <= #text then f[text:sub(i, i)] else nil
				local l = o.pool[i]
				if g then
					l.Image = sheets[if o.second then 0 else g[1]]
					l.ImageRectOffset = Vector2.new(g[1 + k], g[2 + k])
					l.ImageRectSize = Vector2.new(g[3 + k], g[4 + k])
					l.Position = UDim2.fromScale((pen + g[5 + k]) / W, (r.y + g[6 + k]) / H)
					l.Size = UDim2.fromScale(g[3 + k] / A / W, g[4 + k] / A / H)
					pen += g[7 + k]
				end
				l.Visible = g ~= nil
			end
		end
		local labels: { { t: TextLabel, l: any } } = {}
		for _, l in Art.labels do
			local t = new("TextLabel", {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(l.x / W, l.y / H),
				Size = UDim2.fromScale(l.w / W, l.h / H),
				Font = Enum.Font.Roboto,
				TextColor3 = Color3.fromRGB(l.color[1], l.color[2], l.color[3]),
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				Text = "",
				ZIndex = 6,
			}, area)
			table.insert(labels, { t = t, l = l })
		end
		-- lamps: behind the needles; on a digital dash they burn over the black while it wakes up
		local setLamps = LiveCluster.lamps(area, name, if screen then 11 else 3)
		if setLamps then
			gui:SetAttribute("Lamps", true) -- (DashGauges: no words "CHECK ENGINE" on top)
		end
		local wake: ((number) -> boolean)? = nil
		if screen then
			local line: ImageLabel? = nil
			if X and X.outline then
				local o = X.outline
				line = new("ImageLabel", { BackgroundTransparency = 1, Image = sheets[0], ImageRectOffset = Vector2.new(o[1], o[2]), ImageRectSize = Vector2.new(o[3], o[4]), Size = UDim2.fromScale(1, 1) }, area)
			end
			wake = LiveCluster.wake(area, name, { bg1, bg2 }, line)
		end
		local light = LiveCluster.light(gui, name, screen)
		local miles = LiveCluster.miles(DashGauges)

		local vals: { [string]: string } = { bandFM = "FM", temp = "", tempUnit = "°F", gAccel = "0.0", gBrake = "0.0" }
		local state: { [string]: boolean } = { always = true }
		if flag then
			state[flag] = true -- (a car's own touch on a shared screen: the SV's mark)
		end
		local shown, revs = 0, -1
		local lastMph, lastT, accel = 0, os.clock(), 0
		local quick, slow = 1, 10
		local lastGear = ""
		local audio: any = nil
		local tinted: boolean? = nil

		local function reading(bind: string, mph: number, v: number): number
			if bind == "rpm" then
				return v
			elseif bind == "kmh" or (bind == "dial" and E.get_KMH()) then
				return mph * 1.609
			elseif bind == "mph" or bind == "dial" then
				return mph
			end
			return LiveCluster.reading(DashGauges, bind)
		end

		return function(mph: number, g: string, rpm: number)
			local now = os.clock()
			local dt = now - lastT
			if LiveCluster.rest(gui, dt) then
				return
			end
			lastT = now
			dt = math.min(dt, 0.25)
			local on = Live.power.on
			local t = Live.since()
			light(on, dt)
			local waking = false
			if wake then
				waking = on and not wake(t)
				if not on and gui.Brightness == 0 then
					return -- (a dark screen: nothing to draw)
				end
			end
			-- the revs in thousands: the engine model's when it runs (Render feeds it), else idle..redline of this dash
			local sim = EngineSim.now
			local v: number
			if sim.id ~= "" then
				v = sim.rpm / 1000
				shown = if screen then shown + (v - shown) * (1 - math.exp(-dt * 16)) else v
				v = shown
			else
				shown += (math.clamp(rpm, 0, 1) - shown) * 0.35
				v = Art.idle + shown * (Art.redline - Art.idle)
			end

			-- every frame: needles and the rev band
			local tour = if on and t < Live.SWEEP_TIME then math.sin(math.clamp(t / Live.SWEEP_TIME, 0, 1) * math.pi) else 0
			for _, n in needles do
				local pts = if n.bind == "dial" and not E.get_KMH() then n.alt or n.pts else n.pts
				local first, last = pts[2], pts[#pts]
				local target = if on then pointOn(pts, reading(n.bind, mph, v)) else first
				local hz = n.hz
				if n.sweeps and tour > 0 then
					local there = first + (last - first) * tour
					target = if last > first then math.max(target, there) else math.min(target, there)
					hz = math.max(hz, 4)
				end
				local a = EngineSim.swing(n.s, target, dt, hz, n.damp)
				-- the stops at both ends of the scale: a needle that hits one bounces a little
				local lo, hi = math.min(first, last), math.max(first, last)
				if a < lo or a > hi then
					a = math.clamp(a, lo, hi)
					n.s.x = a
					n.s.v *= -0.2
				end
				if math.abs(a - n.last) > 0.04 then
					n.last = a
					n.l.Rotation = a
				end
			end
			if math.abs(v - revs) > 0.004 then
				revs = v
				local band = if on then v else 0
				for _, f in fills do
					f.set(pointOn(f.e[9], band + f.e[8]))
				end
				if mark and marker then
					local x0, y0, x1, y1 = pointOn(markAt[1], band), pointOn(markAt[2], band), pointOn(markAt[3], band), pointOn(markAt[4], band)
					local dx, dy = x1 - x0, y1 - y0
					local pos = UDim2.fromScale((x0 + x1) / 2 / W, (y0 + y1) / 2 / H)
					local size = math.sqrt(dx * dx + dy * dy) / H
					local rot = math.deg(math.atan2(dx, -dy))
					mark.Position, mark.Size, mark.Rotation = pos, UDim2.fromScale(marker.w / W, size), rot
					if halo then
						halo.Position, halo.Size, halo.Rotation = pos, UDim2.fromScale(marker.w * marker.glow / W, size), rot
					end
				end
			end
			-- the lit blocks; at the limiter the whole band flashes where the real one does
			local flash = Live.FLASH[name] == true and on and v > (sim.redline / 1000) * 0.985 and now * 9 % 1 < 0.45
			for _, b in blocks do
				local at = if b.mph then mph else v
				local lit = on and not flash and at > (if b.lit then b.v - 0.06 else b.v)
				if lit ~= b.lit then
					b.lit = lit
					b.l.Visible = lit
				end
			end

			-- 20 times a second: lamps, bars, numbers
			quick += dt
			if quick < HZ then
				return
			end
			accel += ((mph - lastMph) * 0.447 / quick / 9.8 - accel) * 0.25
			lastMph = mph
			slow += quick
			quick = 0
			local kmh = E.get_KMH()
			local corsa = DashGauges.gearbox == "Manual"
			state.parked = mph < 1
			state.moving = mph >= 1
			state.corsa = corsa
			state.sport = not corsa
			state.lights = DashGauges.lightsOn == true
			state.tcoff = DashGauges.tcOff == true
			state.accel = accel > 0.1
			state.kmh = kmh
			state.mph = not kmh
			state.gearN = g == "N"
			state.gearR = g == "R"
			state.gearD = tonumber(g) ~= nil
			state.start = t < 2.6
			for _, s in shows do
				local lit = (state[s.when] == true and (on or s.when == "always")) or (on and s.also ~= nil and Live.burns(s.also, EngineSim.lamps, t, sim.on))
				if lit ~= s.lit then
					s.lit = lit
					s.l.Visible = lit
				end
			end
			if setLamps then
				setLamps(t, on)
			end
			for _, b in bars do
				b.set(if on then pointOn(b.pts, reading(b.bind, mph, v)) else 0)
			end
			for _, s in slides do
				local r = reading(s.bind, mph, v)
				if math.abs(r - s.last) > 1e-3 then
					s.last = r
					s.l.Position = UDim2.fromScale(pointOn(s.xs[1], r) / W, pointOn(s.xs[2], r) / H)
					s.l.Rotation = pointOn(s.xs[3], r)
				end
			end
			for _, f in fuels do
				f(DashGauges.fuelShare or 0.8)
			end
			local gearNow = if on then g else ""
			if gearNow ~= lastGear then
				if gears[lastGear] then
					gears[lastGear].Visible = false
				end
				if gears[gearNow] then
					gears[gearNow].Visible = true
				end
				lastGear = gearNow
			end
			local i = table.find(ORDER, g) or 2
			vals.speed = spd(mph)
			vals.alt = alt(mph)
			vals.rpm = tostring(math.floor(v * 100) * 10)
			vals.unit, vals.altUnit, vals.distUnit = unit(), altUnit(), if kmh then "km" else "mi"
			vals.mode = if corsa then "CORSA" else "SPORT"
			vals.driveMode = if corsa then "SPORT" else "NORMAL"
			vals.gearLeft = table.concat(ORDER, "", 1, i - 1)
			vals.gearRight = table.concat(ORDER, "", i + 1, #ORDER) .. (if corsa then "" else "A")
			vals.gearLeft4 = table.concat(ORDER, "", math.max(i - 4, 1), i - 1)
			vals.gearRight4 = table.concat(ORDER, "", i + 1, math.min(i + 4, #ORDER))
			vals.gearPrev = if i >= 4 then ORDER[i - 1] else ""
			vals.gearNext = if i >= 3 and i < #ORDER then ORDER[i + 1] else ""
			vals.gAccel = string.format("%.1f", math.max(accel, 0))
			vals.gBrake = string.format("%.1f", math.max(-accel, 0))
			vals.oilC = tostring(math.floor(sim.oil + 0.5))
			local air = LiveCluster.outside() -- (the air outside: 26 before sunrise, 34 after noon)
			vals.temp, vals.tempUnit = string.format("%.1f", if kmh then air else air * 1.8 + 32), if kmh then "°C" else "°F"
			local far = if kmh then miles() * 1.609 else miles()
			vals.odo = string.format("%06d", math.floor(far))
			vals.odoTrim = tostring(math.floor(far))
			vals.trip = string.format("%.1f", if kmh then sim.km else sim.km / 1.609) -- (this drive)
			vals.clock = LiveCluster.clock()
			vals.range = tostring(math.floor((if kmh then 500 else 310) * (DashGauges.fuelShare or 0.8)))
			if slow > 5 then
				slow = 0
				vals.date = os.date("%d.%m.%Y") :: string
				if not audio then
					local ok, m = pcall(function()
						return require(script.Parent.Parent:WaitForChild("Audio")) :: any
					end)
					audio = if ok then m else false
				end
				if audio then
					local ok, st = pcall(audio.stationName)
					vals.station = if ok then st else ""
					vals.stationShort = vals.station
				end
				for _, l in labels do
					l.t.Text = vals[l.l.bind] or ""
				end
			end
			for _, o in readouts do
				local r = o.r
				setText(o, if on and (not r.when or state[r.when]) then vals[r.bind] else nil)
			end
			for _, l in labels do
				l.t.Visible = on and (not l.l.when or state[l.l.when] == true)
			end
			local tint = Art.tint
			if tint and not waking then
				local is = state[tint[1]] == true
				if is ~= tinted then
					tinted = is
					local c = if is then Color3.fromRGB(tint[2], tint[3], tint[4]) else Color3.new(1, 1, 1)
					bg1.ImageColor3, bg2.ImageColor3 = c, c
				end
			end
		end
	end
end

return LiveCluster
