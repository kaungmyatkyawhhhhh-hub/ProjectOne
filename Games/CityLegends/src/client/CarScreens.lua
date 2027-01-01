--!nonstrict
--[[
	CarScreens (client; owner, 27 Dec 2026: "all the things that are able to move in real life should move in game too
	like speedometer, gauges, dashboard screens"): everything lit in the middle of the dashboard of YOUR OWN car, plus
	its mirrors. One row per car in CarScreensData (measured on the model's own glass), this file only draws.

	screen   the middle display: wakes up, clock, outside temperature, the station that really plays with a moving
	         level, a map that moves under the car (YangonMapArt), engine pages, a parking page in reverse
	needle / seg   dash clocks (hands or digits) on the game's clock
	line     the thin radio displays, dial the extra round gauges, knob / round / climate / trio / pass the small ones
	mirrors  the photo of our own street (DayCycle's three pictures) cut to the shape of each mirror glass, darker at the
	         rim, swinging a little in bends; the lamps of up to three cars behind move in the inside mirror

	The driver's module calls CarScreens.update once a frame (Driving/Render). Nothing else runs: 0.6 s after the last
	call everything is taken away and the car looks as parked. Cheap on phones: drawn only from the driver's seat or
	within NEAR studs, values looked at 20 times a second (8 in low-end mode) and written only when they changed; a page
	is built the first time it is needed.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Data = require(script.Parent:WaitForChild("CarScreensData"))
local LivePush = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("LivePush"))

local CarScreens = {}

-- every picture, in one place. The first three are drawn by tools/moves/screens_art.py (imports/sync/moves/); the street
-- photos are the ones DayCycle puts on the mirrors of the SV
local NONE = "rbxassetid://0" -- (not uploaded yet)
local PIC = {
	icons = "rbxassetid://131742511189447", -- screens_icons.png
	dials = "rbxassetid://112382182254629", -- screens_dials.png
	cars = "rbxassetid://110549986624995", -- screens_cars.png
	streetDay = "rbxassetid://128016283553022",
	streetEvening = "rbxassetid://88147812289212",
	streetNight = "rbxassetid://126257679177826",
}
CarScreens.PIC = PIC
-- cars whose model still has its old round displays floating beside the knobs: ours stay away until those four discs
-- are out of the part Body_ChironMI_Dashboard1, then take the car's line out
-- (28 Dec: both Chirons are out: their rows in tools/cars/carfix take the discs away. Put the rows in the models first)
CarScreens.WAIT = {} :: { [string]: boolean? }

local HZ, HZ_LOW, NEAR = 20, 8, 14
local STUDS = 3 -- studs per metre (CarBuilder.STUDS_PER_METRE)
local v2, v3, off, col = Vector2.new, Vector3.new, UDim2.fromOffset, Color3.fromRGB
local floor, clamp, abs, sin, cos, rad = math.floor, math.clamp, math.abs, math.sin, math.cos, math.rad

local ICON = { note = 0, phone = 1, nav = 2, pin = 3, cog = 4, seat = 5, fan = 6, tower = 7, speaker = 8, thermo = 9, star = 10, sun = 11, moon = 12, drop = 13, rows = 14, back = 15, more = 16, home = 17, bars = 18, wave = 19, hexfill = 20, hexline = 21, glow = 22, needle = 23, hour = 24, minute = 25, ring = 26, corner = 27, ticks = 28, arc = 29, park = 30, defrost = 31, snow = 32, rose = 33, person = 34, oil = 35, pump = 36, turbo = 37, play = 38, nextup = 39, fade = 41, front = 43 }
local DIAL = { contgt = 0, bentayga = 1, gt3 = 2, veyron = 3, veyronS = 4, lpOilP = 5, lpOilT = 6, lpVolt = 7, foOilT = 8, foBoost = 9, foOilP = 10, zOil = 11, zVolt = 12, scale = 13, glass = 14 }
local CAR = { rev = { 0, 0, 320, 200 }, urus = { 320, 0, 320, 200 }, hura = { 640, 0, 320, 200 }, topS = { 0, 208, 128, 304 }, topH = { 128, 208, 128, 304 }, sideS = { 256, 208, 384, 150 }, sideB = { 256, 360, 384, 150 }, sideG = { 640, 208, 384, 150 }, sideD = { 640, 360, 384, 150 } }

local WHITE, BLACK, RED, GREEN, YELLOW = col(235, 237, 240), col(8, 9, 10), col(226, 44, 40), col(66, 196, 96), col(240, 196, 44)

-- ------------------------------------------------------------------ what the screens show (one table for the car)
local C: any = { clock = "0:00", hh = 0, mm = 0, sec = 0, hour = 12, temp = 32, station = "OFF", idx = 0, count = 4, freq = "--", loud = 0, lv = {}, rev = false, gear = "N", steer = 0, kmh = 0, rpm = 0, thr = 0, head = 0, dir = "N", x = 0, z = 0, night = 0, gx = 0, gz = 0, date = "", hello = "WELCOME", rain = false, near = { 9, 9, 9 }, water = 32, oil = 32, oilp = 0, boost = -0.6, volt = 12.4, fuel = 0.8, load = 0, power = 0, stop = 0, stopRun = false, fan = 3 }
CarScreens.C = C
local FREQ = { "89.8", "94.6", "97.1", "103.3", "106.7", "91.5" }
for i = 1, 16 do
	C.lv[i] = 0
end

-- ------------------------------------------------------------------ drawing helpers. A page is { f = Frame, b = binds, fast = binds }
local FAM = "rbxasset://fonts/families/%s.json"
local WEIGHT = { [300] = Enum.FontWeight.Light, [400] = Enum.FontWeight.Regular, [500] = Enum.FontWeight.Medium, [600] = Enum.FontWeight.SemiBold, [700] = Enum.FontWeight.Bold }
local fonts: { [string]: Font } = {}
local function face(name: string, weight: number?): Font
	local key = name .. (weight or 400)
	local f = fonts[key]
	if not f then
		f = Font.new(FAM:format(name), WEIGHT[weight or 400], Enum.FontStyle.Normal)
		fonts[key] = f
	end
	return f
end

local function box(P: any, x: number, y: number, w: number, h: number, c: Color3, a: number?, r: number?): Frame
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.Position = off(x, y)
	f.Size = off(w, h)
	f.BackgroundColor3 = c
	f.BackgroundTransparency = a or 0
	if r then
		local k = Instance.new("UICorner")
		k.CornerRadius = UDim.new(0, r)
		k.Parent = f
	end
	f.Parent = P.f
	return f
end

-- a smaller page inside a page (what lies outside its frame is cut off)
local function sub(P: any, x: number, y: number, w: number, h: number, c: Color3?, r: number?): any
	local f = box(P, x, y, w, h, c or BLACK, if c then 0 else 1, r)
	f.ClipsDescendants = true
	return { f = f, b = P.b, fast = P.fast, font = P.font }
end

local function shade(o: Instance, rot: number, a: Color3, b: Color3, ta: number?, tb: number?): UIGradient
	local g = Instance.new("UIGradient")
	g.Rotation = rot
	g.Color = ColorSequence.new(a, b)
	if ta then
		g.Transparency = NumberSequence.new(ta, tb or ta)
	end
	g.Parent = o
	return g
end

local function edge(o: Instance, c: Color3, t: number, a: number?)
	local s = Instance.new("UIStroke")
	s.Color = c
	s.Thickness = t
	s.Transparency = a or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = o
end

local function pic(P: any, image: string, x: number, y: number, w: number, h: number, c: Color3?, a: number?): ImageLabel
	local i = Instance.new("ImageLabel")
	i.BackgroundTransparency = 1
	i.BorderSizePixel = 0
	i.Position = off(x, y)
	i.Size = off(w, h)
	i.Image = image
	i.ImageColor3 = c or WHITE
	i.ImageTransparency = a or 0
	i.Parent = P.f
	return i
end

-- an icon with its middle at x, y
local function icon(P: any, name: string, x: number, y: number, s: number, c: Color3?, a: number?): ImageLabel
	local n = ICON[name]
	local i = pic(P, PIC.icons, x - s / 2, y - s / 2, s, s, c, a)
	i.ImageRectOffset = v2(n % 8 * 128, n // 8 * 128)
	i.ImageRectSize = v2(128, 128)
	return i
end

local function dialFace(P: any, name: string, x: number, y: number, s: number, c: Color3?, a: number?): ImageLabel
	local n = DIAL[name]
	local i = pic(P, PIC.dials, x - s / 2, y - s / 2, s, s, c, a)
	i.ImageRectOffset = v2(n % 4 * 256 + 2, n // 4 * 256 + 2)
	i.ImageRectSize = v2(252, 252)
	return i
end

local function carPic(P: any, name: string, x: number, y: number, w: number, h: number, c: Color3?): ImageLabel
	local r = CAR[name]
	local i = pic(P, PIC.cars, x, y, w, h, c)
	i.ImageRectOffset = v2(r[1], r[2])
	i.ImageRectSize = v2(r[3], r[4])
	i.ScaleType = Enum.ScaleType.Fit
	return i
end

local LEFT, MID, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local ALIGN = { l = LEFT, c = MID, r = RIGHT }
local function txt(P: any, s: string, x: number, y: number, w: number, h: number, size: number, c: Color3?, al: string?, weight: number?, font: string?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = off(x, y)
	t.Size = off(w, h)
	t.FontFace = face(font or P.font, weight)
	t.TextSize = size
	t.Text = s
	t.TextColor3 = c or WHITE
	t.TextXAlignment = ALIGN[al or "l"]
	t.Parent = P.f
	return t
end

local function bind(P: any, get: () -> any, set: (any) -> ())
	table.insert(P.b, { get = get, set = set })
end
local function quick(P: any, get: () -> any, set: (any) -> ())
	table.insert(P.fast, { get = get, set = set })
end

-- a text that follows a value
local function say(P: any, get: () -> string, x: number, y: number, w: number, h: number, size: number, c: Color3?, al: string?, weight: number?, font: string?): TextLabel
	local t = txt(P, "", x, y, w, h, size, c, al, weight, font)
	bind(P, get, function(s)
		t.Text = s
	end)
	return t
end

local function title(s: string): string
	return (s:lower():gsub("(%a)(%a*)", function(a, b)
		return a:upper() .. b
	end):gsub("Fm", "FM"))
end

local G = {} -- the values, as texts
function G.clock()
	return C.clock
end
function G.temp()
	return C.temp .. "\u{B0}C"
end
function G.deg()
	return (if C.temp > 0 then "+" else "") .. C.temp .. ".0\u{B0}C"
end
function G.station()
	return C.station
end
function G.name()
	return title(C.station)
end
function G.freq()
	return C.freq
end
function G.fm()
	return "FM " .. C.freq
end
function G.date()
	return C.date
end
function G.dir()
	return C.dir
end
function G.kmh()
	return tostring(floor(C.kmh + 0.5))
end
function G.gear()
	return C.gear
end

-- the moving level of the song: n bars standing on a line
local function level(P: any, x: number, y: number, w: number, h: number, n: number, c: Color3, share: number?, top: Color3?, mirror: boolean?)
	local step = w / n
	local bw = math.max(1, step * (share or 0.6))
	for i = 1, n do
		local f = box(P, x + (i - 1) * step, y + h - 1, bw, 1, c)
		if top then
			shade(f, 90, top, c)
		end
		local slot = (i - 1) % 16 + 1
		bind(P, function()
			return math.max(1, floor(C.lv[slot] * h + 0.5))
		end, function(q)
			f.Size = off(bw, q)
			f.Position = off(x + (i - 1) * step, if mirror then y + (h - q) / 2 else y + h - q)
		end)
	end
end

-- a bar that fills with a value 0..1
local function fill(P: any, x: number, y: number, w: number, h: number, get: () -> number, c: Color3, bg: Color3?, up: boolean?, r: number?): Frame
	if bg then
		box(P, x, y, w, h, bg, 0, r)
	end
	local f = box(P, x, y, 1, h, c, 0, r)
	bind(P, function()
		return floor(clamp(get(), 0, 1) * (if up then h else w) + 0.5)
	end, function(q)
		if up then
			f.Position, f.Size = off(x, y + h - q), off(w, q)
		else
			f.Size = off(q, h)
		end
		f.Visible = q > 0
	end)
	return f
end

-- a needle that turns round x, y; s = the size of its picture (the tip reaches 0.44 s)
local function needle(P: any, x: number, y: number, s: number, c: Color3, get: () -> number, kind: string?): ImageLabel
	local i = icon(P, kind or "needle", x, y, s, c)
	quick(P, function()
		return floor(get() * 2 + 0.5) / 2
	end, function(a)
		i.Rotation = a
	end)
	return i
end

local eased: { [string]: number } = {} -- (needles swing, they don't jump)
local function ease(key: string, to: number, dt: number, rate: number): number
	local now = eased[key] or to
	now += (to - now) * (1 - math.exp(-dt * rate))
	eased[key] = now
	return now
end

-- the engine pages' readings: name, unit, low, high, red from, text
local READ = {
	boost = { "BOOST", "bar", -1, 2, 1.6, "%.1f" },
	water = { "WATER", "\u{B0}C", 40, 140, 115, "%d" },
	oil = { "OIL", "\u{B0}C", 40, 160, 135, "%d" },
	oilp = { "OIL PRESS", "bar", 0, 8, 9, "%.1f" },
	volt = { "BATTERY", "V", 8, 16, 15.5, "%.1f" },
	power = { "POWER", "%", 0, 100, 101, "%d" },
	thr = { "THROTTLE", "%", 0, 100, 101, "%d" },
	stop = { "BRAKE", "%", 0, 100, 101, "%d" },
	rpm = { "REVS", "x1000", 0, 9, 8, "%.1f" },
	fuel = { "FUEL", "%", 0, 100, 101, "%d" },
}
local function value(k: string): number
	if k == "thr" then
		return C.thr * 100
	elseif k == "fuel" or k == "power" then
		return C[k] * 100
	elseif k == "stop" then
		return clamp(C.gz, 0, 1) * 100
	elseif k == "rpm" then
		return C.rpm * 8.5
	end
	return C[k]
end
local function show(k: string): () -> string
	local f = READ[k][6]
	return function()
		local x = value(k)
		return f:format(if f == "%d" then floor(x + 0.5) else x)
	end
end
local function share(k: string): () -> number
	local r = READ[k]
	return function()
		return clamp((value(k) - r[3]) / (r[4] - r[3]), 0, 1)
	end
end

local KEYS = { "boost", "water", "oil", "oilp", "volt", "power", "thr", "fuel" }
local SHARE: { [string]: () -> number } = {}
for k in READ do
	SHARE[k] = share(k)
end

-- a round gauge of a gauge page
local function gauge(P: any, x: number, y: number, s: number, k: string, c: Color3, hand: Color3, small: boolean?)
	dialFace(P, "scale", x, y, s, c)
	needle(P, x, y, s * 0.98, hand, function()
		return -120 + 240 * (eased[k] or SHARE[k]())
	end)
	say(P, show(k), x - s / 2, y + s * 0.16, s, s * 0.2, s * 0.2, c, "c", 700)
	txt(P, READ[k][1], x - s / 2, y + s * (if small then 0.36 else 0.34), s, s * 0.13, s * 0.105, c, "c")
end

-- ------------------------------------------------------------------ the map: our own pictures, only moved
local Art: any = nil
local function mapArt(): any
	if Art == nil then
		local m = script.Parent:FindFirstChild("YangonMapArt")
		local ok, a = pcall(function()
			return require(m)
		end)
		Art = if ok and type(a) == "table" and a.detail then a else false
		if Art then
			Art.at = {}
			for _, t in Art.detail.tiles do
				Art.at[t.col * 100 + t.row] = t.image
			end
		end
	end
	return Art
end

-- span = studs across the picture's width; ox, oy = where the car stands in it (0..1)
local function map(P: any, x: number, y: number, w: number, h: number, span: number, tint: Color3, mark: Color3, ox: number?, oy: number?, r: number?)
	local art = mapArt()
	local M = sub(P, x, y, w, h, col(27, 34, 34), r)
	ox, oy = (ox or 0.5) * w, (oy or 0.55) * h
	if art then
		local d = art.detail
		local k = w / span
		local tw, th = d.tileStuds.X * k, d.tileStuds.Y * k
		local tiles = {}
		for i = 1, 4 do
			tiles[i] = pic(M, "", 0, 0, math.ceil(tw) + 1, math.ceil(th) + 1, tint)
			tiles[i].Visible = false
		end
		local was = { "", "", "", "" }
		bind(P, function()
			return floor(C.x * k) * 100003 + floor(C.z * k)
		end, function()
			local cx, cz = floor((C.x - d.x0) * k), floor((C.z - d.z0) * k) -- the car in map pixels
			local c0, r0 = (cx - ox) // tw, (cz - oy) // th
			for i = 1, 4 do
				local c, q = c0 + (i - 1) % 2, r0 + (i - 1) // 2
				local px, py = floor(c * tw - cx + ox), floor(q * th - cz + oy)
				local image = if px < w and py < h and c >= 0 and q >= 0 then art.at[c * 100 + q] else nil
				local t = tiles[i]
				t.Visible = image ~= nil
				if image then
					if was[i] ~= image then
						was[i] = image
						t.Image = image
					end
					t.Position = off(px, py)
				end
			end
		end)
	end
	local s = clamp(h * 0.16, 22, 44)
	icon(M, "glow", ox, oy, s * 2.2, mark, 0.45)
	local a = icon(M, "nav", ox, oy, s, WHITE)
	local a2 = icon(M, "nav", ox, oy, s * 0.72, mark)
	bind(P, function()
		return floor(C.head / 3 + 0.5) * 3
	end, function(g)
		a.Rotation, a2.Rotation = g, g
	end)
	return M
end

-- a hexagon tile (three crossed bars make a full hexagon, so it is there without a picture too)
local function hex(P: any, x: number, y: number, s: number, c: Color3, line: Color3?, a: number?): Frame
	local f = box(P, x - s / 2, y - s / 2, s, s, c, 1)
	local function bars(q: number, k: Color3, t: number)
		for i = 0, 2 do
			local b = Instance.new("Frame")
			b.BorderSizePixel = 0
			b.AnchorPoint = v2(0.5, 0.5)
			b.Position = UDim2.fromScale(0.5, 0.5)
			b.Size = off(q * 0.5, q * 0.866)
			b.Rotation = i * 60
			b.BackgroundColor3 = k
			b.BackgroundTransparency = t
			b.Parent = f
		end
	end
	if line then
		bars(s, line, 0)
	end
	bars(if line then s - 5 else s, c, a or 0)
	return f
end

-- the four corner tabs of the bull cars' screens: quarter rings with a word
local function corners(P: any, W: number, H: number, L: any, words: { string }, s: number?)
	local q = s or H * 0.36
	for i = 0, 3 do
		local right, low = i % 2 == 1, i >= 2
		local t = sub(P, if right then W - q * 1.28 else 0, if low then H - q else 0, q * 1.28, q)
		local cx, cy = if right then q * 1.28 else 0, if low then q else 0
		for j, ring in { { 1, L.tab2 }, { 0.93, L.tab }, { 0.66, L.tab2 }, { 0.6, L.bg } } do
			local d = box(t, 0, 0, q * 2.56 * ring[1], q * 2 * ring[1], ring[2], 0)
			d.AnchorPoint = v2(0.5, 0.5)
			d.Position = off(cx, cy)
			local u = Instance.new("UICorner")
			u.CornerRadius = UDim.new(0.5, 0)
			u.Parent = d
			if j == 1 then
				d.BackgroundTransparency = 0.2
			end
		end
		txt(P, words[i + 1], if right then W - q * 1.28 - 8 else 9, if low then H - 25 else 5, q * 1.28, 20, H * 0.055, L.dim, if right then "r" else "l", 600)
	end
end

local function clockRow(P: any, W: number, y: number, h: number, size: number, c: Color3, line: Color3?)
	say(P, G.clock, W / 2 - 150, y, 135, h, size, c, "r", 600)
	say(P, G.temp, W / 2 + 15, y, 135, h, size, c, "l", 600)
	if line then
		box(P, W / 2 - 1, y + h * 0.18, 2, h * 0.64, line)
	end
end

-- ------------------------------------------------------------------ pages every screen shares, in its own colours
local PAGE: { [string]: (any, number, number, any, any) -> () } = {}

function PAGE.boot(P, W, H, L, S)
	P.f.BackgroundColor3 = L.boot or col(10, 11, 12)
	local g = icon(P, "glow", W / 2, H / 2, H * 1.1, L.acc, 1)
	local line = box(P, W / 2, H / 2 + H * 0.09, 1, 3, L.acc, 0, 1)
	local hello = txt(P, C.hello, 0, H / 2 - H * 0.13, W, H * 0.2, math.min(H * 0.1, W * 0.075), L.fg, "c", 500)
	hello.TextTransparency = 1
	quick(P, function()
		return floor(clamp((os.clock() - S.t0) / S.boot, 0, 1) * 60)
	end, function(q)
		local t = q / 60
		local open = 1 - (1 - clamp((t - 0.12) / 0.5, 0, 1)) ^ 3
		local gone = clamp((t - 0.86) / 0.14, 0, 1)
		line.Size = off(math.max(1, W * 0.52 * open), 3)
		line.Position = off(W / 2 - W * 0.26 * open, H / 2 + H * 0.09)
		line.BackgroundTransparency = gone
		hello.TextTransparency = math.max(1 - clamp((t - 0.3) / 0.3, 0, 1), gone)
		g.ImageTransparency = 1 - 0.3 * open * (1 - gone)
	end)
end

function PAGE.list(P, W, H, L)
	local Audio = P.audio
	local names = Audio.names
	local n = math.min(#names, 5)
	local top, row = H * 0.2, H * 0.62 / math.max(n, 4)
	local x = if L.listX then W * L.listX else W * 0.16
	local wide = W * (L.listW or 0.68)
	if W < H then
		x, wide, row = W * 0.07, W * 0.86, H * 0.125
	end
	txt(P, L.radio or "FM RADIO", x, H * 0.045, wide, H * 0.12, math.min(H * 0.085, W * 0.09), L.acc, L.listAl or "c", 600)
	box(P, x, H * 0.165, wide, 2, L.acc, 0.35)
	local size = math.min(row * 0.62, wide * 0.085)
	local mark
	if L.pick == "line" then
		mark = box(P, x, 0, wide, 3, L.acc)
	else
		mark = box(P, x - 4, 0, wide + 8, row * 0.94, L.sel, 0, L.round or 4)
		if L.selLine then
			edge(mark, L.selLine, 1.5)
		end
		if L.selTo then
			shade(mark, 90, WHITE, L.selTo)
		end
	end
	for i = 1, n do
		local y = top + (i - 1) * row
		local a = txt(P, FREQ[i], x, y, wide * 0.24, row, size, L.item or L.acc, "r", 600)
		local b = txt(P, if L.upper then names[i] else title(names[i]), x + wide * 0.31, y, wide * 0.68, row, size, L.item or L.acc, "l", 600)
		bind(P, function()
			return C.idx == i
		end, function(on)
			a.TextColor3 = if on then L.selText or WHITE else L.item or L.acc
			b.TextColor3 = a.TextColor3
		end)
	end
	bind(P, function()
		return C.idx
	end, function(i)
		mark.Visible = i > 0
		mark.Position = off(mark.Position.X.Offset, top + (math.max(i, 1) - 1) * row + (if L.pick == "line" then row - 4 else row * 0.03))
	end)
	box(P, x, H * 0.85, wide, 2, L.acc, 0.35)
	clockRow(P, W, H * 0.87, H * 0.11, math.min(H * 0.075, W * 0.075), L.fg, L.acc)
end

function PAGE.map(P, W, H, L)
	local tall = W < H
	local strip = L.strip or "right"
	local s = if tall then H * 0.2 elseif strip == "right" or strip == "left" then W * 0.27 else H * 0.17
	local mx, my, mw, mh = 0, 0, W, H
	if tall or strip == "bottom" then
		mh = H - s
	elseif strip == "right" then
		mw = W - s
	elseif strip == "left" then
		mx, mw = s, W - s
	elseif strip == "top" then
		my, mh = s, H - s
	end
	map(P, mx, my, mw, mh, L.span or 1500, L.map or WHITE, L.mark or L.acc, 0.5, 0.6)
	local card = L.card or col(24, 26, 30)
	if tall or strip == "bottom" then
		local b = box(P, 0, H - s, W, s, card)
		shade(b, 90, WHITE, col(180, 182, 188))
		box(P, 0, H - s, W, 2, L.acc)
		say(P, G.clock, W * 0.04, H - s, W * 0.3, s, math.min(s * 0.5, W * 0.12), L.fg, "l", 600)
		say(P, G.name, W * 0.3, H - s, W * 0.4, s, math.min(s * 0.4, W * 0.075), L.item or L.fg, "c", 500)
		say(P, G.temp, W * 0.66, H - s, W * 0.3, s, math.min(s * 0.5, W * 0.12), L.fg, "r", 600)
	elseif strip == "top" then
		box(P, 0, 0, W, s, card)
		box(P, 0, s - 2, W, 2, L.acc)
		say(P, G.clock, W * 0.03, 0, W * 0.25, s, s * 0.52, L.fg, "l", 600)
		say(P, G.station, W * 0.25, 0, W * 0.5, s, s * 0.44, L.item or L.fg, "c", 500)
		say(P, G.temp, W * 0.72, 0, W * 0.25, s, s * 0.52, L.fg, "r", 600)
	else
		local x = if strip == "right" then W - s else 0
		local b = box(P, x, 0, s, H, card)
		shade(b, 90, WHITE, col(176, 180, 188))
		box(P, if strip == "right" then x else s - 2, 0, 2, H, L.acc, 0.2)
		say(P, G.clock, x, H * 0.04, s, H * 0.16, H * 0.11, L.fg, "c", 600)
		say(P, G.temp, x, H * 0.19, s, H * 0.11, H * 0.075, L.dim, "c", 500)
		box(P, x + s * 0.14, H * 0.33, s * 0.72, 1.5, L.dim, 0.5)
		local rose = icon(P, "nav", x + s * 0.3, H * 0.445, H * 0.11, L.acc)
		bind(P, function()
			return floor(-C.head / 5 + 0.5) * 5
		end, function(a)
			rose.Rotation = a
		end)
		say(P, G.dir, x + s * 0.48, H * 0.37, s * 0.45, H * 0.15, H * 0.1, L.fg, "l", 600)
		box(P, x + s * 0.14, H * 0.56, s * 0.72, 1.5, L.dim, 0.5)
		icon(P, "note", x + s / 2, H * 0.655, H * 0.11, L.item or L.acc)
		say(P, G.name, x + 3, H * 0.725, s - 6, H * 0.11, math.min(H * 0.07, s * 0.135), L.fg, "c", 500)
		level(P, x + s * 0.2, H * 0.85, s * 0.6, H * 0.09, 8, L.item or L.acc, 0.6)
	end
	-- the scale of the map
	local bar = mw * 300 / (L.span or 1500)
	box(P, mx + 14, my + mh - 14, bar, 2.5, WHITE, 0.15)
	txt(P, "100 m", mx + 14, my + mh - 34, 80, 18, 15, WHITE, "l", 500)
end

function PAGE.gauges(P, W, H, L)
	local set = L.gauge or { "oil", "water", "oilp", "volt" }
	local hand = L.hand or RED
	local tall = W < H
	local n = #set
	local style = L.gaugeStyle or "round"
	if style == "bars" then
		-- upright bars, the reading on top
		local cw = W / n
		for i, k in set do
			local x = (i - 1) * cw
			txt(P, READ[k][1], x, H * 0.06, cw, H * 0.09, math.min(H * 0.062, cw * 0.15), L.dim, "c", 600)
			local bx, by, bw, bh = x + cw * 0.36, H * 0.2, cw * 0.28, H * 0.56
			box(P, bx - 3, by - 3, bw + 6, bh + 6, L.dim, 0.55, 3)
			box(P, bx, by, bw, bh, L.bg, 0, 2)
			local f = fill(P, bx, by, bw, bh, share(k), L.acc, nil, true, 2)
			bind(P, function()
				return value(k) >= READ[k][5]
			end, function(hot)
				f.BackgroundColor3 = if hot then RED else L.acc
			end)
			for j = 1, 3 do
				box(P, bx + bw + 6, by + bh * j / 4, cw * 0.09, 2, L.dim, 0.2)
			end
			say(P, show(k), x, H * 0.79, cw, H * 0.12, math.min(H * 0.1, cw * 0.27), L.fg, "c", 700)
			txt(P, READ[k][2], x, H * 0.905, cw, H * 0.07, math.min(H * 0.055, cw * 0.15), L.dim, "c")
		end
		return
	end
	if style == "arc" then
		-- one big reading and a table beside it
		local s = math.min(H * 0.86, W * 0.5)
		gauge(P, if tall then W / 2 else s * 0.56, if tall then s * 0.62 else H / 2, s, set[1], L.fg, hand)
		for i = 2, n do
			local k = set[i]
			local x, y, w, h = s * 1.16, H * 0.1 + (i - 2) * H * 0.8 / (n - 1), W - s * 1.22, H * 0.8 / (n - 1)
			if tall then
				x, w, h = W * 0.08, W * 0.84, H * 0.12
				y = s * 1.25 + (i - 2) * h
			end
			txt(P, READ[k][1], x, y, w * 0.6, h * 0.5, math.min(h * 0.34, w * 0.1), L.dim, "l", 600)
			say(P, show(k), x + w * 0.4, y, w * 0.6, h * 0.55, math.min(h * 0.5, w * 0.16), L.fg, "r", 700)
			fill(P, x, y + h * 0.62, w, 5, share(k), L.acc, L.card or col(40, 42, 46))
		end
		return
	end
	local cols = if tall then 2 elseif n > 4 then math.ceil(n / 2) else n
	local lines = math.ceil(n / cols)
	local head = if n > 4 or tall then H * 0.05 else H * 0.13
	if n <= 4 and not tall then
		txt(P, L.gaugeName or "VEHICLE", 0, H * 0.03, W, H * 0.12, H * 0.075, L.acc, "c", 600)
	end
	local cw, ch = W / cols, (H - head) / lines
	local s = math.min(cw * 0.86, ch * 0.88)
	for i, k in set do
		gauge(P, ((i - 1) % cols + 0.5) * cw, head + ((i - 1) // cols + 0.5) * ch, s, k, L.fg, hand)
	end
end

-- reverse gear. Cars with a camera show the street behind (our own photo) with guide lines that bend with the wheel, the
-- older ones a drawing of the car with bars that fill as something comes near
local function bars3(P: any, x: number, y: number, w: number, h: number)
	-- five steps in three fields across the tail
	for i = 1, 3 do
		for j = 1, 5 do
			local far = 0.35 + (j - 1) * 0.55
			local f = box(P, x + (i - 1) * w / 3 + 2, y + (j - 1) * h / 5 + 1, w / 3 - 4, h / 5 - 3, col(70, 74, 80), 0.45, 2)
			local lit = if j <= 1 then RED elseif j <= 3 then YELLOW else GREEN
			bind(P, function()
				return C.near[i] <= far + 0.275
			end, function(on)
				f.BackgroundColor3 = if on then lit else col(70, 74, 80)
				f.BackgroundTransparency = if on then 0 else 0.45
			end)
		end
	end
end

local function guides(P: any, x: number, y: number, w: number, h: number, c: Color3)
	local f, tilt, up = math.min(w * 0.36, h * 0.52), rad(24), 0.92
	local sp, cp = sin(tilt), cos(tilt)
	local function at(lat: number, far: number, bend: number): (number, number)
		local side = lat + bend * far * far / 2
		local z = far * cp + up * sp
		return x + w / 2 + f * side / z, y + h * 0.5 + f * (up * cp - far * sp) / z
	end
	local all = {}
	local function piece(k: Color3, t: number): Frame
		local l = box(P, 0, 0, 1, t, k, 0.08, 1)
		l.AnchorPoint = v2(0.5, 0.5)
		return l
	end
	for side = -1, 1, 2 do
		for i = 1, 6 do
			table.insert(all, { piece(c, 4), side * 0.95, 0.35 + (i - 1) * 0.62, side * 0.95, 0.35 + i * 0.62 })
		end
	end
	for _, q in { { 0.45, RED }, { 1.5, YELLOW }, { 3.2, GREEN } } do
		table.insert(all, { piece(q[2], 4), -0.95, q[1], 0.95, q[1] })
	end
	bind(P, function()
		return floor(C.steer * 30 + 0.5)
	end, function(q)
		local bend = q / 30 * 0.24
		for _, l in all do
			local ax, ay = at(l[2], l[3], bend)
			local bx, by = at(l[4], l[5], bend)
			local dx, dy = bx - ax, by - ay
			local p: Frame = l[1]
			p.Position = off((ax + bx) / 2, (ay + by) / 2)
			p.Size = off(math.sqrt(dx * dx + dy * dy) + 3, p.Size.Y.Offset)
			p.Rotation = math.deg(math.atan2(dy, dx))
			p.Visible = math.min(ax, bx) > x + 4 and math.max(ax, bx) < x + w - 4 and math.max(ay, by) < y + h - 3
		end
	end)
end

local function street(): string
	local h = C.hour
	return if h >= 19.2 or h < 5 then PIC.streetNight elseif h >= 16.9 or h < 6.8 then PIC.streetEvening else PIC.streetDay
end

function PAGE.park(P, W, H, L)
	local tall = W < H
	if L.park == "plan" then
		local s = if tall then W * 0.5 else H * 0.36
		local x = if tall then W * 0.25 elseif L.planX then W * L.planX else W * 0.32
		local top = if tall then H * 0.12 else H * 0.04
		carPic(P, L.top or "topH", x, top, s, s * 2.375 * 0.86, L.fg)
		bars3(P, x - s * 0.14, top + s * 2.375 * 0.86 + 4, s * 1.28, H * (if tall then 0.14 else 0.19))
		local tx, ty, tw = x + s * 1.5, H * 0.16, W - x - s * 1.6
		if tall then
			tx, ty, tw = W * 0.06, H * 0.76, W * 0.88
		end
		txt(P, "PARKING", tx, ty, tw, H * 0.1, math.min(H * 0.075, tw * 0.15), L.acc, if tall then "c" else "l", 600)
		say(P, function()
			local d = math.min(C.near[1], C.near[2], C.near[3])
			return if d > 3 then "FREE" elseif d < 0.4 then "STOP" else ("%.1f m"):format(d)
		end, tx, ty + H * 0.1, tw, H * 0.17, math.min(H * 0.15, tw * 0.3), L.fg, if tall then "c" else "l", 700)
		if not tall then
			-- the way the wheels point
			txt(P, "WHEELS", tx, H * 0.5, tw, H * 0.08, H * 0.05, L.dim, "l")
			local w1 = box(P, tx + H * 0.06, H * 0.62, H * 0.07, H * 0.2, L.fg, 0, 4)
			local w2 = box(P, tx + H * 0.26, H * 0.62, H * 0.07, H * 0.2, L.fg, 0, 4)
			bind(P, function()
				return floor(C.steer * 14 + 0.5) * 2
			end, function(a)
				w1.Rotation, w2.Rotation = a, a
			end)
		end
		return
	end
	local side = if tall then 0 else W * 0.24
	local cw, ch = W - side, if tall then H * 0.62 else H
	local V = sub(P, 0, 0, cw, ch, col(30, 32, 34))
	local ph = pic(V, "", 0, 0, cw, ch, col(214, 218, 220))
	-- the lower part of the photo, mirrored as every reversing camera is, the sky mostly cut off
	local rh = math.min(156, 512 * ch / cw)
	local rw = math.min(512, rh * cw / ch)
	ph.ImageRectOffset = v2(246 + rw / 2, 100)
	ph.ImageRectSize = v2(-rw, rh)
	bind(P, street, function(i)
		ph.Image = i
	end)
	-- the bumper's edge
	local bump = box(V, -cw * 0.1, ch * 0.93, cw * 1.2, ch * 0.3, col(12, 13, 14), 0, ch * 0.15)
	shade(bump, 90, col(150, 152, 156), BLACK)
	guides(V, 0, 0, cw, ch, L.guide or YELLOW)
	local bx = if tall then 0 else cw
	box(P, bx, if tall then ch else 0, if tall then W else side, H, L.card or col(20, 22, 25))
	if tall then
		carPic(P, L.top or "topH", W * 0.08, ch + 8, W * 0.24, H * 0.26, L.fg)
		bars3(P, W * 0.05, ch + H * 0.275, W * 0.3, H * 0.09)
		txt(P, "REAR VIEW", W * 0.42, ch + H * 0.05, W * 0.54, H * 0.06, W * 0.08, L.acc, "l", 600)
		txt(P, "Check around the car", W * 0.42, ch + H * 0.12, W * 0.56, H * 0.05, W * 0.052, L.dim, "l")
	else
		carPic(P, L.top or "topH", cw + side * 0.24, H * 0.08, side * 0.52, H * 0.5, L.fg)
		bars3(P, cw + side * 0.14, H * 0.6, side * 0.72, H * 0.2)
		txt(P, "REAR", cw, H * 0.84, side, H * 0.1, H * 0.065, L.acc, "c", 600)
	end
end

-- ------------------------------------------------------------------ the home page of each kind of screen
local HOME: { [string]: (any, number, number, any) -> () } = {}

-- a head line with clock and temperature
local function status(P: any, W: number, h: number, L: any, left: (() -> string)?, bg: Color3?)
	if bg then
		box(P, 0, 0, W, h, bg)
	end
	say(P, left or G.date, 12, 0, W * 0.4, h, h * 0.58, L.dim, "l", 500)
	say(P, G.clock, W * 0.3, 0, W * 0.4, h, h * 0.68, L.fg, "c", 600)
	say(P, G.temp, W * 0.6, 0, W * 0.4 - 12, h, h * 0.58, L.dim, "r", 500)
end

function HOME.bullList(P, W, H, L) -- the station list between the four tabs, as in the SV
	corners(P, W, H, L, { "PRESET", "BAND", "TUNE", "SOUND" }, H * 0.3)
	PAGE.list(P, W, H, L)
end

function HOME.bullTuner(P, W, H, L) -- a dial scale with a red pointer
	corners(P, W, H, L, { "PRESET", "BAND", "SCAN", "SOUND" })
	say(P, G.freq, 0, H * 0.13, W, H * 0.24, H * 0.24, L.fg, "c", 600)
	txt(P, "MHz", W * 0.62, H * 0.24, 80, H * 0.1, H * 0.06, L.dim, "l")
	say(P, G.name, 0, H * 0.36, W, H * 0.12, H * 0.09, L.acc, "c", 600)
	local x0, x1, y = W * 0.12, W * 0.88, H * 0.66
	for i = 0, 40 do
		local big = i % 10 == 0
		box(P, x0 + (x1 - x0) * i / 40, y - (if big then 26 else 15), 2, if big then 26 else 15, if big then L.fg else L.dim)
		if big then
			txt(P, tostring(88 + i // 2), x0 + (x1 - x0) * i / 40 - 30, y + 2, 60, 22, 19, L.acc, "c", 600)
		end
	end
	local hand = box(P, x0, y - 38, 3, 46, RED)
	bind(P, function()
		return tonumber(C.freq) or 88
	end, function(f)
		hand.Position = off(x0 + (x1 - x0) * clamp((f - 88) / 20, 0, 1) - 1, y - 38)
	end)
	level(P, W * 0.4, H * 0.5, W * 0.2, H * 0.06, 14, L.acc, 0.5)
	box(P, W * 0.24, H * 0.83, W * 0.52, 2, L.acc, 0.35)
	clockRow(P, W, H * 0.86, H * 0.11, H * 0.08, L.fg, L.acc)
end

function HOME.bullCar(P, W, H, L) -- the car itself, tyres and temperatures
	corners(P, W, H, L, { "CAR", "NAV", "MEDIA", "SETUP" })
	carPic(P, L.car or "sideB", W * 0.19, H * 0.2, W * 0.62, H * 0.38, L.carTint or WHITE)
	txt(P, "VEHICLE", 0, H * 0.04, W, H * 0.11, H * 0.08, L.acc, "c", 600)
	for i, k in { "oil", "water", "volt" } do
		local x = W * (0.21 + (i - 1) * 0.2)
		txt(P, READ[k][1], x, H * 0.62, W * 0.18, H * 0.06, H * 0.048, L.dim, "c", 600)
		say(P, function()
			return show(k)() .. " " .. READ[k][2]
		end, x, H * 0.68, W * 0.18, H * 0.1, H * 0.075, L.fg, "c", 600)
	end
	box(P, W * 0.24, H * 0.82, W * 0.52, 2, L.acc, 0.35)
	clockRow(P, W, H * 0.85, H * 0.11, H * 0.08, L.fg, L.acc)
end

function HOME.bullClock(P, W, H, L) -- big digits, the song below
	corners(P, W, H, L, { "MEDIA", "TEL", "NAV", "CAR" }, H * 0.3)
	say(P, G.clock, 0, H * 0.14, W, H * 0.34, H * 0.36, L.fg, "c", 400, "Michroma")
	say(P, G.date, 0, H * 0.46, W, H * 0.1, H * 0.065, L.dim, "c", 600)
	say(P, G.station, 0, H * 0.58, W, H * 0.11, H * 0.08, L.acc, "c", 600)
	level(P, W * 0.32, H * 0.71, W * 0.36, H * 0.12, 24, L.acc, 0.55, nil, true)
	say(P, G.temp, 0, H * 0.86, W, H * 0.1, H * 0.075, L.fg, "c", 600)
end

function HOME.mmi(P, W, H, L) -- four words in the corners, a red bar on the chosen line
	for i, s in { "Name", "Band", "Sound", "Setup" } do
		local r, low = i % 2 == 0, i > 2
		txt(P, s, if r then W - 150 else 10, if low then H - 34 else 6, 140, 28, H * 0.075, L.dim, if r then "r" else "l", 500)
	end
	txt(P, "FM", W * 0.3, 4, W * 0.4, 32, H * 0.085, L.acc, "c", 700)
	box(P, 0, H * 0.14, W, 1.5, L.dim, 0.5)
	box(P, 0, H * 0.86, W, 1.5, L.dim, 0.5)
	local names = P.audio.names
	local n = math.min(#names, 5)
	local row = H * 0.66 / math.max(n, 4)
	local bar = box(P, W * 0.06, H * 0.17, W * 0.88, row * 0.92, L.acc, 0, 2)
	shade(bar, 90, WHITE, col(150, 150, 150))
	for i = 1, n do
		local y = H * 0.17 + (i - 1) * row
		txt(P, FREQ[i], W * 0.09, y, W * 0.16, row * 0.92, row * 0.56, L.fg, "r", 500)
		txt(P, names[i], W * 0.31, y, W * 0.6, row * 0.92, row * 0.56, L.fg, "l", 500)
	end
	bind(P, function()
		return C.idx
	end, function(i)
		bar.Visible = i > 0
		bar.Position = off(W * 0.06, H * 0.17 + (math.max(i, 1) - 1) * row)
	end)
	say(P, function()
		return C.clock .. "   " .. C.temp .. "\u{B0}C"
	end, W * 0.25, H * 0.87, W * 0.5, H * 0.12, H * 0.08, L.fg, "c", 600)
end

function HOME.mmiMedia(P, W, H, L) -- the same maker, the player page: big title, level, two soft words below
	txt(P, "MEDIA", 12, 4, 200, 34, H * 0.08, L.acc, "l", 700)
	say(P, G.clock, W - 170, 4, 158, 34, H * 0.09, L.fg, "r", 600)
	box(P, 0, H * 0.15, W, 2, L.acc)
	local c = box(P, 16, H * 0.23, H * 0.42, H * 0.42, col(44, 46, 50), 0, 3)
	shade(c, 60, col(255, 255, 255), col(90, 40, 40))
	icon(P, "wave", 16 + H * 0.21, H * 0.44, H * 0.32, L.fg)
	say(P, G.station, H * 0.55, H * 0.24, W - H * 0.58, H * 0.15, H * 0.115, L.fg, "l", 600)
	say(P, G.fm, H * 0.55, H * 0.39, W - H * 0.58, H * 0.1, H * 0.08, L.dim, "l")
	level(P, H * 0.55, H * 0.52, W - H * 0.62, H * 0.13, 22, L.acc, 0.6)
	box(P, 0, H * 0.76, W, 1.5, L.dim, 0.5)
	txt(P, "Source", 12, H * 0.8, 160, H * 0.15, H * 0.08, L.dim, "l")
	say(P, G.temp, W * 0.3, H * 0.8, W * 0.4, H * 0.15, H * 0.09, L.fg, "c", 600)
	txt(P, "Tone", W - 172, H * 0.8, 160, H * 0.15, H * 0.08, L.dim, "r")
end

function HOME.violet(P, W, H, L) -- a dark violet radio page with six preset keys
	local b = box(P, 0, 0, W, H, WHITE)
	shade(b, 90, L.hi, L.lo)
	box(P, 0, 0, W, H * 0.15, BLACK, 0.45)
	txt(P, "RADIO", 14, 0, 160, H * 0.15, H * 0.08, L.acc, "l", 700)
	say(P, G.clock, W - 164, 0, 150, H * 0.15, H * 0.09, L.fg, "r", 600)
	say(P, G.freq, W * 0.06, H * 0.2, W * 0.5, H * 0.24, H * 0.26, L.fg, "l", 600)
	txt(P, "FM  MHz", W * 0.44, H * 0.23, W * 0.3, H * 0.1, H * 0.065, L.acc, "l", 600)
	say(P, G.name, W * 0.44, H * 0.31, W * 0.54, H * 0.12, H * 0.085, L.fg, "l", 500)
	level(P, W * 0.06, H * 0.48, W * 0.88, H * 0.1, 32, L.acc, 0.6)
	local names = P.audio.names
	for i = 1, 6 do
		local x, y = W * 0.05 + (i - 1) % 3 * W * 0.305, H * 0.63 + (i - 1) // 3 * H * 0.175
		local k = box(P, x, y, W * 0.29, H * 0.155, L.key, 0, 4)
		shade(k, 90, WHITE, col(120, 120, 130))
		txt(P, if names[i] then FREQ[i] else "--", x, y, W * 0.29, H * 0.155, H * 0.08, L.fg, "c", 600)
		bind(P, function()
			return C.idx == i
		end, function(on)
			k.BackgroundColor3 = if on then L.sel:Lerp(L.acc, 0.45) else L.key
		end)
	end
end

function HOME.deck(P, W, H, L) -- the moving map of a small navigation set with a bar of keys below
	local h = H * 0.8
	map(P, 0, 0, W, h, 1200, L.map or WHITE, L.acc, 0.42, 0.6)
	local r = box(P, W * 0.76, 10, W * 0.22, H * 0.36, BLACK, 0.3, 6)
	edge(r, L.acc, 1.5, 0.3)
	say(P, G.kmh, W * 0.76, 14, W * 0.22, H * 0.2, H * 0.19, L.fg, "c", 700)
	txt(P, "km/h", W * 0.76, H * 0.25, W * 0.22, H * 0.09, H * 0.065, L.dim, "c")
	local n = box(P, 10, 10, W * 0.24, H * 0.14, BLACK, 0.3, 6)
	n.Name = "Way"
	say(P, G.dir, 10, 10, W * 0.24, H * 0.14, H * 0.09, L.acc, "c", 700)
	local b = box(P, 0, h, W, H - h, col(52, 56, 62))
	shade(b, 90, WHITE, col(96, 100, 108))
	for i, k in { "MENU", "AUDIO", "MAP" } do
		if i > 1 then
			box(P, W * 0.21 * (i - 1), h, 1.5, H - h, BLACK, 0.3)
		end
		txt(P, k, W * 0.21 * (i - 1), h, W * 0.21, H - h, H * 0.07, if k == "MAP" then L.acc else L.fg, "c", 700)
	end
	say(P, G.name, W * 0.63, h, W * 0.2, H - h, H * 0.06, L.fg, "c", 500)
	say(P, G.clock, W * 0.82, h, W * 0.16, H - h, H * 0.085, L.fg, "r", 700)
end

function HOME.spectrum(P, W, H, L) -- the player of the same set: a wide coloured level
	say(P, G.station, 14, 6, W * 0.7, H * 0.16, H * 0.11, L.fg, "l", 700)
	say(P, G.clock, W - 160, 6, 146, H * 0.16, H * 0.11, L.fg, "r", 700)
	local s = sub(P, 12, H * 0.22, W - 24, H * 0.5, col(8, 12, 18), 4)
	level(s, 8, 6, W - 40, H * 0.5 - 12, 16, L.acc, 0.72, RED)
	for i = 1, 9 do
		box(s, 0, H * 0.05 * i, W, 2, col(8, 12, 18))
	end
	say(P, G.fm, 14, H * 0.75, W * 0.3, H * 0.1, H * 0.075, L.acc, "l", 600)
	say(P, G.temp, W * 0.36, H * 0.75, W * 0.28, H * 0.1, H * 0.075, L.fg, "c", 600)
	say(P, G.dir, W * 0.7, H * 0.75, W * 0.3 - 14, H * 0.1, H * 0.075, L.dim, "r", 600)
	for i, k in { "back", "play", "nextup", "speaker", "cog" } do
		icon(P, k, W * (0.1 + 0.2 * (i - 1)), H * 0.925, H * 0.1, if i == 2 then L.acc else L.dim)
	end
end

function HOME.hexes(P, W, H, L) -- upright screen: the car in a big hexagon, small ones round it
	say(P, G.clock, 14, 6, 120, 30, 26, L.fg, "l", 500)
	say(P, G.temp, W - 134, 6, 120, 30, 24, L.fg, "r", 500)
	box(P, 0, 42, W, 1.5, L.acc, 0.4)
	local cx, s = W * 0.41, W * 0.74
	hex(P, cx, H * 0.36, s, col(14, 17, 26), L.acc)
	carPic(P, L.car or "hura", cx - s * 0.42, H * 0.36 - s * 0.29, s * 0.84, s * 0.52, L.carTint or WHITE)
	if L.extra == "slope" then
		say(P, function()
			return ("%d\u{B0}  %s"):format(abs(floor(C.head)) % 360, C.dir)
		end, cx - s / 2, H * 0.36 + s * 0.22, s, 26, 24, L.fg, "c", 600)
	elseif L.extra == "g" then
		say(P, function()
			return ("%.1f g"):format(math.sqrt(C.gx * C.gx + C.gz * C.gz))
		end, cx - s / 2, H * 0.36 + s * 0.22, s, 26, 24, L.fg, "c", 600)
	else
		say(P, function()
			return "OIL " .. floor(C.oil + 0.5) .. "\u{B0}"
		end, cx - s / 2, H * 0.36 + s * 0.22, s, 26, 24, L.fg, "c", 600)
	end
	local q = W * 0.27
	for i, k in { { "phone", 0.86, 0.19 }, { "nav", 0.86, 0.36 }, { "seat", 0.86, 0.53 } } do
		hex(P, W * k[2], H * k[3], q, col(20, 24, 36), L.acc)
		icon(P, k[1], W * k[2], H * k[3], q * 0.44, if i == 2 then L.acc else L.fg)
	end
	local y = H * 0.64
	box(P, W * 0.05, y, W * 0.9, H * 0.18, col(18, 22, 33), 0, 8)
	icon(P, "note", W * 0.15, y + H * 0.09, W * 0.13, L.acc)
	say(P, G.name, W * 0.26, y + 6, W * 0.66, H * 0.08, W * 0.085, L.fg, "l", 600)
	level(P, W * 0.27, y + H * 0.1, W * 0.62, H * 0.055, 18, L.acc, 0.55)
	box(P, 0, H * 0.86, W, 1.5, L.acc, 0.4)
	for i, k in { "defrost", "fan", "home", "seat", "cog" } do
		icon(P, k, W * (0.1 + 0.2 * (i - 1)), H * 0.93, W * 0.115, if i == 3 then L.acc else L.dim)
	end
end

function HOME.hexWide(P, W, H, L) -- three hexagons side by side, the car in the middle one
	say(P, G.clock, 16, 4, 160, 34, 27, L.fg, "l", 600)
	say(P, G.date, W * 0.3, 4, W * 0.4, 34, 21, L.dim, "c", 500)
	say(P, G.temp, W - 176, 4, 160, 34, 25, L.fg, "r", 600)
	local y, s = H * 0.55, H * 0.86
	for i = -1, 1 do
		hex(P, W / 2 + i * s * 0.83, y, if i == 0 then s else s * 0.82, col(16, 18, 24), if i == 0 then L.acc else L.dim)
	end
	carPic(P, "urus", W / 2 - s * 0.41, y - s * 0.3, s * 0.82, s * 0.52, L.carTint or WHITE)
	say(P, function()
		return "OIL " .. floor(C.oil + 0.5) .. "\u{B0}C"
	end, W / 2 - s / 2, y + s * 0.2, s, 28, 22, L.fg, "c", 600)
	local lx, rx = W / 2 - s * 0.83, W / 2 + s * 0.83
	icon(P, "tower", lx, y - s * 0.17, s * 0.22, L.acc)
	say(P, G.name, lx - s * 0.36, y - s * 0.03, s * 0.72, 28, 23, L.fg, "c", 600)
	level(P, lx - s * 0.22, y + s * 0.1, s * 0.44, s * 0.12, 12, L.acc, 0.55)
	local r = icon(P, "nav", rx, y - s * 0.12, s * 0.28, L.acc)
	bind(P, function()
		return floor(-C.head / 5 + 0.5) * 5
	end, function(a)
		r.Rotation = a
	end)
	say(P, function()
		return C.dir .. "   " .. floor(C.kmh + 0.5) .. " km/h"
	end, rx - s * 0.36, y + s * 0.09, s * 0.72, 28, 23, L.fg, "c", 600)
end

function HOME.portraitRev(P, W, H, L) -- upright: the car on top, two tiles, readings, a row of keys
	say(P, G.clock, 14, 5, 120, 30, 25, L.fg, "l", 600)
	say(P, G.temp, W - 134, 5, 120, 30, 23, L.fg, "r", 600)
	carPic(P, "rev", W * 0.08, H * 0.1, W * 0.84, H * 0.36, L.carTint or WHITE)
	local k = box(P, W * 0.04, H * 0.47, W * 0.92, 2, L.acc)
	shade(k, 0, L.acc, L.acc, 0, 0.9)
	for i, r in { "volt", "oil", "water" } do
		local x = W * 0.05 + (i - 1) * W * 0.31
		txt(P, READ[r][1], x, H * 0.485, W * 0.29, 20, 15, L.dim, "l", 600)
		say(P, show(r), x, H * 0.53, W * 0.29, 32, 30, L.fg, "l", 600)
	end
	local a = box(P, W * 0.04, H * 0.64, W * 0.52, H * 0.22, col(22, 26, 32), 0, 6)
	local b = box(P, W * 0.6, H * 0.64, W * 0.36, H * 0.22, col(22, 26, 32), 0, 6)
	shade(a, 45, WHITE, col(150, 156, 168))
	shade(b, 45, WHITE, col(150, 156, 168))
	say(P, G.name, W * 0.08, H * 0.655, W * 0.46, 28, 22, L.fg, "l", 600)
	level(P, W * 0.08, H * 0.755, W * 0.44, H * 0.08, 14, L.acc, 0.55)
	icon(P, "nav", W * 0.78, H * 0.715, 40, L.acc)
	say(P, G.dir, W * 0.6, H * 0.785, W * 0.36, 28, 22, L.fg, "c", 600)
	box(P, 0, H * 0.89, W, 1.5, L.dim, 0.6)
	for i, q in { "home", "nav", "note", "phone", "cog" } do
		icon(P, q, W * (0.1 + 0.2 * (i - 1)), H * 0.945, 28, if i == 1 then L.acc else L.dim)
	end
end

function HOME.split(P, W, H, L) -- a wheel of words on the left, the car and the song on the right
	local items = { "Navigation", "Radio", "Media", "Phone", "Vehicle" }
	local pane = box(P, 0, 0, W * 0.36, H, col(20, 27, 28))
	shade(pane, 0, WHITE, col(120, 128, 130))
	for i, s in items do
		local on = i == 2
		local d = abs(i - 2)
		if on then
			local b = box(P, 0, H * (0.05 + 0.18 * (i - 1)), W * 0.36, H * 0.18, L.acc, 0)
			shade(b, 0, L.acc, L.acc, 0.1, 0.85)
		end
		txt(P, s, W * 0.03 + d * 8, H * (0.05 + 0.18 * (i - 1)), W * 0.32, H * 0.18, if on then 33 else 27, if on then WHITE else L.dim, "l", if on then 600 else 400)
	end
	say(P, G.clock, W * 0.7, 6, W * 0.28, 40, 33, L.fg, "r", 600)
	say(P, G.temp, W * 0.4, 6, W * 0.28, 40, 27, L.dim, "l", 500)
	carPic(P, L.car or "sideD", W * 0.42, H * 0.17, W * 0.52, H * 0.42, WHITE)
	say(P, G.name, W * 0.4, H * 0.62, W * 0.4, H * 0.13, 31, L.fg, "l", 600)
	say(P, G.fm, W * 0.7, H * 0.62, W * 0.27, H * 0.13, 25, L.dim, "r")
	level(P, W * 0.4, H * 0.77, W * 0.57, H * 0.17, 28, L.acc, 0.55)
end

function HOME.six(P, W, H, L) -- six round keys in chrome rings
	status(P, W, H * 0.13, L, nil, col(14, 15, 14))
	local names = { { "nav", "Navigation" }, { "note", "Media" }, { "tower", "Radio" }, { "phone", "Phone" }, { "seat", "Comfort" }, { "cog", "Settings" } }
	for i, k in names do
		local x, y, s = W * (0.19 + (i - 1) % 3 * 0.31), H * (0.3 + (i - 1) // 3 * 0.35), H * 0.2
		local o = box(P, x - s / 2, y - s / 2, s, s, col(196, 190, 176), 0, s)
		shade(o, 60, WHITE, col(80, 76, 66))
		local q = box(P, x - s * 0.45, y - s * 0.45, s * 0.9, s * 0.9, col(26, 28, 27), 0, s)
		shade(q, 90, WHITE, col(130, 130, 130))
		icon(P, k[1], x, y, s * 0.52, if i == 3 then L.acc else L.fg)
		txt(P, k[2], x - W * 0.16, y + s * 0.55, W * 0.32, H * 0.08, H * 0.062, L.fg, "c", 500)
	end
	local b = box(P, 0, H * 0.85, W, H * 0.15, col(30, 32, 30))
	shade(b, 90, WHITE, col(120, 120, 116))
	say(P, function()
		return title(C.station) .. "   FM " .. C.freq
	end, W * 0.05, H * 0.85, W * 0.6, H * 0.15, H * 0.075, L.acc, "l", 500)
	level(P, W * 0.72, H * 0.885, W * 0.23, H * 0.08, 14, L.acc, 0.55)
end

function HOME.cream(P, W, H, L) -- a map half, a cream page half
	map(P, 0, 0, W * 0.5, H, 1100, L.map or WHITE, L.acc, 0.5, 0.58)
	local b = box(P, W * 0.5, 0, W * 0.5, H, col(48, 40, 32))
	shade(b, 90, WHITE, col(140, 130, 118))
	box(P, W * 0.5, 0, 2, H, L.acc, 0.2)
	say(P, G.clock, W * 0.54, H * 0.05, W * 0.42, H * 0.22, H * 0.2, L.fg, "l", 500)
	say(P, G.temp, W * 0.54, H * 0.09, W * 0.42, H * 0.14, H * 0.09, L.dim, "r", 500)
	say(P, G.date, W * 0.54, H * 0.26, W * 0.42, H * 0.1, H * 0.065, L.dim, "l", 500)
	box(P, W * 0.54, H * 0.4, W * 0.42, 1.5, L.acc, 0.4)
	txt(P, "Radio", W * 0.54, H * 0.43, W * 0.42, H * 0.1, H * 0.065, L.acc, "l", 600)
	say(P, G.name, W * 0.54, H * 0.52, W * 0.42, H * 0.14, H * 0.1, L.fg, "l", 600)
	say(P, G.fm, W * 0.54, H * 0.65, W * 0.42, H * 0.09, H * 0.065, L.dim, "l", 500)
	level(P, W * 0.54, H * 0.78, W * 0.42, H * 0.13, 20, L.acc, 0.5)
end

function HOME.wide(P, W, H, L) -- a long glass: song, big clock, map, the climate line below
	local h = H * 0.8
	local T = math.min(H, W / 2.6) -- letters: a squarer glass has less room beside the map (28 Dec: "15:0")
	local a = box(P, 10, 12, W * 0.3, h - 20, col(38, 34, 54), 0, 12)
	shade(a, 70, WHITE, col(100, 96, 116))
	icon(P, "tower", 10 + W * 0.05, 12 + h * 0.2, H * 0.17, L.acc)
	say(P, G.fm, W * 0.11, 12 + h * 0.1, W * 0.2, h * 0.2, T * 0.075, L.dim, "l", 500)
	say(P, G.name, 10 + W * 0.02, h * 0.42, W * 0.28, h * 0.18, T * 0.11, L.fg, "l", 600)
	level(P, 10 + W * 0.02, h * 0.66, W * 0.26, h * 0.2, 22, L.acc, 0.55, nil, true)
	map(P, W * 0.33, 12, W * 0.4, h - 20, 1600, L.map or WHITE, L.mark or L.acc, 0.5, 0.58, 12)
	say(P, G.clock, W * 0.74, 10, W * 0.24, h * 0.34, T * 0.26, L.fg, "c", 300)
	say(P, G.date, W * 0.74, h * 0.36, W * 0.24, h * 0.14, T * 0.075, L.dim, "c", 500)
	say(P, G.temp, W * 0.74, h * 0.52, W * 0.24, h * 0.18, T * 0.12, L.fg, "c", 500)
	carPic(P, L.car or "sideG", W * 0.76, h * 0.7, W * 0.2, h * 0.27, WHITE)
	box(P, 0, h, W, 1.5, L.dim, 0.6)
	for i, k in { "seat", "defrost", "fan", "snow", "seat" } do
		local x = W * (0.24 + 0.13 * (i - 1))
		icon(P, k, x, h + (H - h) / 2, H * 0.1, if k == "fan" then L.acc else L.dim)
	end
	txt(P, "22\u{B0}", W * 0.05, h, W * 0.1, H - h, H * 0.11, L.fg, "l", 500)
	txt(P, "22\u{B0}", W * 0.85, h, W * 0.1, H - h, H * 0.11, L.fg, "r", 500)
end

function HOME.lounge(P, W, H, L) -- a big square glass: the map fills it, cards float on it
	map(P, 0, 0, W, H * 0.86, 1700, L.map or WHITE, L.mark or L.acc, 0.5, 0.42)
	local top = box(P, 0, 0, W, H * 0.09, BLACK, 0.25)
	top.Name = "Top"
	say(P, G.clock, W * 0.3, 0, W * 0.4, H * 0.09, H * 0.06, L.fg, "c", 600)
	say(P, G.temp, W * 0.64, 0, W * 0.33, H * 0.09, H * 0.045, L.fg, "r", 500)
	say(P, G.date, W * 0.03, 0, W * 0.33, H * 0.09, H * 0.042, L.dim, "l", 500)
	local function card(x: number, w: number)
		local c = box(P, x, H * 0.58, w, H * 0.24, col(26, 24, 30), 0.08, 14)
		shade(c, 60, WHITE, col(130, 126, 136))
	end
	card(W * 0.03, W * 0.54)
	card(W * 0.6, W * 0.37)
	icon(P, "tower", W * 0.1, H * 0.645, H * 0.075, L.acc)
	say(P, G.name, W * 0.17, H * 0.6, W * 0.39, H * 0.07, H * 0.048, L.fg, "l", 600)
	say(P, G.fm, W * 0.17, H * 0.655, W * 0.38, H * 0.05, H * 0.034, L.dim, "l")
	level(P, W * 0.07, H * 0.72, W * 0.46, H * 0.08, 26, L.acc, 0.5, nil, true)
	carPic(P, "sideS", W * 0.62, H * 0.6, W * 0.33, H * 0.13, WHITE)
	say(P, function()
		return "Tank  " .. floor(C.fuel * 100 + 0.5) .. " %"
	end, W * 0.6, H * 0.74, W * 0.37, H * 0.06, H * 0.04, L.fg, "c", 500)
	box(P, 0, H * 0.86, W, H * 0.14, col(12, 12, 14))
	for i, k in { "seat", "defrost", "home", "fan", "seat" } do
		icon(P, k, W * (0.26 + 0.12 * (i - 1)), H * 0.93, H * 0.062, if k == "home" then L.acc else L.dim)
	end
	txt(P, "21\u{B0}", W * 0.04, H * 0.86, W * 0.16, H * 0.14, H * 0.066, L.fg, "l", 500)
	txt(P, "21\u{B0}", W * 0.8, H * 0.86, W * 0.16, H * 0.14, H * 0.066, L.fg, "r", 500)
end

function HOME.command(P, W, H, L) -- the older grey-blue menu: tabs on top, a list, soft keys below
	local tabs = { "Radio", "Disc", "Tel", "Navi" }
	for i, s in tabs do
		local b = box(P, 4 + (i - 1) * (W - 8) / 4, 4, (W - 8) / 4 - 4, H * 0.14, if i == 1 then L.sel else L.card, 0, 3)
		shade(b, 90, WHITE, col(150, 154, 164))
		txt(P, s, 4 + (i - 1) * (W - 8) / 4, 4, (W - 8) / 4 - 4, H * 0.14, H * 0.08, if i == 1 then L.selText or WHITE else L.fg, "c", 600)
	end
	say(P, G.freq, W * 0.05, H * 0.21, W * 0.4, H * 0.24, H * 0.25, L.fg, "l", 600)
	txt(P, "FM", W * 0.45, H * 0.29, W * 0.1, H * 0.12, H * 0.08, L.dim, "l", 600)
	say(P, G.clock, W * 0.62, H * 0.21, W * 0.33, H * 0.13, H * 0.11, L.fg, "r", 600)
	say(P, G.temp, W * 0.62, H * 0.33, W * 0.33, H * 0.1, H * 0.08, L.dim, "r", 500)
	box(P, W * 0.05, H * 0.48, W * 0.9, 1.5, L.dim, 0.4)
	say(P, G.name, W * 0.05, H * 0.5, W * 0.9, H * 0.13, H * 0.1, L.acc, "l", 600)
	level(P, W * 0.05, H * 0.65, W * 0.9, H * 0.12, 30, L.acc, 0.55)
	for i, s in { "Presets", "Seek", "Sound", "Menu" } do
		txt(P, s, (i - 1) * W / 4, H * 0.84, W / 4, H * 0.14, H * 0.068, L.dim, "c", 500)
		if i > 1 then
			box(P, (i - 1) * W / 4, H * 0.86, 1.5, H * 0.1, L.dim, 0.4)
		end
	end
end

function HOME.redLine(P, W, H, L) -- the same maker's sports car: black, one red line, a scale
	say(P, G.clock, 14, 4, 150, H * 0.15, H * 0.1, L.fg, "l", 600)
	txt(P, "FM RADIO", W * 0.25, 4, W * 0.5, H * 0.15, H * 0.08, L.dim, "c", 600)
	say(P, G.temp, W - 164, 4, 150, H * 0.15, H * 0.09, L.fg, "r", 600)
	box(P, 0, H * 0.18, W, 2, L.acc)
	local names = P.audio.names
	for i = -1, 1 do
		say(P, function()
			local k = math.max(C.idx, 1) + i
			return if names[k] then title(names[k]) else ""
		end, W * 0.1, H * (0.4 + i * 0.16) - H * 0.09, W * 0.8, H * 0.18, if i == 0 then H * 0.15 else H * 0.085, if i == 0 then L.fg else L.dim, "c", if i == 0 then 600 else 400)
	end
	local y = H * 0.72
	for i = 0, 50 do
		box(P, W * 0.06 + W * 0.88 * i / 50, y, 1.5, if i % 5 == 0 then 18 else 10, L.dim)
	end
	local m = box(P, 0, y - 8, 4, 32, L.acc)
	bind(P, function()
		return tonumber(C.freq) or 88
	end, function(f)
		m.Position = off(W * 0.06 + W * 0.88 * clamp((f - 88) / 20, 0, 1), y - 8)
	end)
	level(P, W * 0.06, H * 0.84, W * 0.88, H * 0.12, 36, L.acc, 0.5)
end

function HOME.live(P, W, H, L) -- three live tiles, the chosen one with an orange line
	say(P, G.clock, 16, 2, 160, H * 0.14, H * 0.1, L.fg, "l", 500)
	say(P, G.temp, W - 176, 2, 160, H * 0.14, H * 0.09, L.fg, "r", 500)
	local tw = W * 0.31
	for i = 0, 2 do
		local x = W * 0.02 + i * W * 0.3266
		local b = box(P, x, H * 0.17, tw, H * 0.72, col(34, 37, 42), 0, 3)
		shade(b, 90, WHITE, col(110, 114, 122))
		box(P, x, H * 0.89, tw, 4, if i == 0 then L.acc else col(70, 74, 80))
	end
	local x1, x2, x3 = W * 0.02, W * 0.3466, W * 0.6733
	icon(P, "tower", x1 + tw / 2, H * 0.36, H * 0.22, L.fg)
	say(P, G.name, x1, H * 0.52, tw, H * 0.12, H * 0.082, L.fg, "c", 600)
	level(P, x1 + tw * 0.14, H * 0.68, tw * 0.72, H * 0.14, 16, L.acc, 0.55)
	map(P, x2 + 3, H * 0.18, tw - 6, H * 0.56, 1000, L.map or WHITE, L.acc, 0.5, 0.55)
	txt(P, "Navigation", x2, H * 0.75, tw, H * 0.13, H * 0.075, L.fg, "c", 500)
	icon(P, "rows", x3 + tw / 2, H * 0.36, H * 0.2, L.fg)
	txt(P, "My vehicle", x3, H * 0.52, tw, H * 0.12, H * 0.075, L.fg, "c", 600)
	say(P, function()
		return "Oil " .. floor(C.oil + 0.5) .. " \u{B0}C"
	end, x3, H * 0.65, tw, H * 0.1, H * 0.07, L.dim, "c", 500)
	fill(P, x3 + tw * 0.14, H * 0.79, tw * 0.72, 6, share("oil"), L.acc, col(70, 74, 80))
end

function HOME.cross(P, W, H, L) -- a round menu in the middle, four words round it
	local cx, cy, s = W / 2, H * 0.445, H * 0.32
	for i, q in { { "NAVIGATION", 1, 0, col(104, 150, 92) }, { "ENTERTAINMENT", 0, 1, col(176, 92, 74) }, { "CLIMATE", -1, 0, col(92, 122, 176) }, { "TELEPHONE", 0, -1, col(170, 150, 84) } } do
		local dx, dy = q[2], q[3]
		local w, h = if dx ~= 0 then W * 0.3 else W * 0.44, H * 0.16
		local x, y = cx + dx * W * 0.34, cy + dy * H * 0.335
		local b = box(P, x - w / 2, y - h / 2, w, h, q[4], 0.1, 5)
		shade(b, 90, WHITE, col(96, 98, 104))
		txt(P, q[1], x - w / 2, y - h / 2, w, h, H * 0.075, WHITE, "c", 600)
		if i <= 4 then
			icon(P, "more", cx + dx * s * 0.72, cy + dy * s * 0.72, H * 0.07, L.fg).Rotation = if dx == 1 then 0 elseif dx == -1 then 180 elseif dy == 1 then 90 else -90
		end
	end
	local o = box(P, cx - s / 2, cy - s / 2, s, s, col(200, 204, 210), 0, s)
	shade(o, 60, WHITE, col(84, 88, 96))
	local m = box(P, cx - s * 0.44, cy - s * 0.44, s * 0.88, s * 0.88, col(30, 33, 40), 0, s)
	shade(m, 90, WHITE, col(120, 124, 130))
	say(P, G.clock, cx - s / 2, cy - s / 2, s, s, H * 0.11, L.fg, "c", 600)
	box(P, 0, H * 0.9, W, H * 0.1, col(24, 26, 32))
	box(P, 0, H * 0.9, W, 2, L.acc)
	say(P, function()
		return "FM  " .. title(C.station)
	end, 12, H * 0.9, W * 0.6, H * 0.1, H * 0.068, L.acc, "l", 500)
	say(P, G.temp, W * 0.6, H * 0.9, W * 0.4 - 12, H * 0.1, H * 0.068, L.acc, "r", 500)
end

function HOME.icons7(P, W, H, L) -- keys down the left side, the map, song and date tiles on the right
	box(P, 0, 0, W * 0.075, H, col(16, 18, 22))
	for i, k in { "home", "note", "phone", "nav", "cog" } do
		icon(P, k, W * 0.0375, H * (0.12 + 0.19 * (i - 1)), H * 0.1, if i == 1 then L.acc else L.dim)
	end
	map(P, W * 0.085, H * 0.04, W * 0.52, H * 0.92, 1700, L.map or WHITE, L.mark or L.acc, 0.5, 0.6, 5)
	for i = 0, 1 do
		local b = box(P, W * 0.62, H * (0.04 + 0.47 * i), W * 0.365, H * 0.45, col(26, 30, 40), 0, 5)
		shade(b, 60, WHITE, col(120, 126, 140))
		local l = box(P, W * 0.62, H * (0.04 + 0.47 * i), W * 0.365, 2.5, if i == 0 then L.acc else L.acc2)
		shade(l, 0, WHITE, WHITE, 0, 0.9)
	end
	say(P, G.name, W * 0.64, H * 0.08, W * 0.33, H * 0.13, H * 0.095, L.fg, "l", 600)
	say(P, G.fm, W * 0.64, H * 0.2, W * 0.33, H * 0.09, H * 0.065, L.dim, "l")
	level(P, W * 0.64, H * 0.32, W * 0.32, H * 0.13, 20, L.acc, 0.55)
	say(P, G.clock, W * 0.64, H * 0.54, W * 0.33, H * 0.2, H * 0.18, L.fg, "l", 500)
	say(P, G.date, W * 0.64, H * 0.76, W * 0.33, H * 0.12, H * 0.07, L.dim, "l", 500)
	say(P, G.temp, W * 0.64, H * 0.76, W * 0.32, H * 0.12, H * 0.08, L.fg, "r", 500)
end

function HOME.tiles6(P, W, H, L) -- one long row of tall tiles, a red one on top of the song
	status(P, W, H * 0.13, L)
	local tw, th, y = W * 0.235, H * 0.74, H * 0.17
	for i = 0, 3 do
		local b = box(P, W * 0.012 + i * W * 0.2465, y, tw, th, col(28, 30, 34), 0, 4)
		shade(b, 90, WHITE, col(104, 108, 116))
		box(P, W * 0.012 + i * W * 0.2465, y, tw, 3, if i == 0 then L.acc else col(80, 84, 92))
	end
	local function x(i: number): number
		return W * 0.012 + i * W * 0.2465
	end
	txt(P, "MEDIA", x(0) + 8, y + 8, tw, 22, 18, L.dim, "l", 600)
	say(P, G.name, x(0) + 8, y + th * 0.2, tw - 12, th * 0.2, H * 0.085, L.fg, "l", 600)
	level(P, x(0) + 10, y + th * 0.52, tw - 22, th * 0.32, 14, L.acc, 0.55)
	map(P, x(1) + 3, y + 3, tw - 6, th - 6, 900, L.map or WHITE, L.acc, 0.5, 0.55)
	txt(P, "DRIVE", x(2) + 8, y + 8, tw, 22, 18, L.dim, "l", 600)
	gauge(P, x(2) + tw / 2, y + th * 0.56, th * 0.74, "power", L.fg, L.acc)
	txt(P, "ENGINE", x(3) + 8, y + 8, tw, 22, 18, L.dim, "l", 600)
	for i, k in { "oil", "water", "boost" } do
		txt(P, READ[k][1], x(3) + 10, y + th * (0.2 + 0.25 * (i - 1)), tw - 20, 24, 19, L.dim, "l", 500)
		say(P, show(k), x(3) + 10, y + th * (0.2 + 0.25 * (i - 1)), tw - 20, 24, 25, L.fg, "r", 600)
		fill(P, x(3) + 10, y + th * (0.33 + 0.25 * (i - 1)), tw - 20, 5, share(k), L.acc, col(66, 70, 78))
	end
end

function HOME.quad(P, W, H, L) -- four coloured corners
	local q = { { "Phone", "phone", col(196, 158, 44) }, { "Navigation", "nav", col(64, 140, 78) }, { "Radio", "note", col(178, 52, 44) }, { "Climate", "fan", col(52, 100, 178) } }
	local top = H * 0.14
	status(P, W, top, L, G.fm, col(14, 16, 20))
	for i, k in q do
		local x, y = if i % 2 == 0 then W / 2 + 2 else 0, top + (if i > 2 then (H - top) / 2 + 2 else 0)
		local w, h = W / 2 - 2, (H - top) / 2 - 2
		local b = box(P, x, y, w, h, col(24, 28, 36))
		shade(b, if i % 2 == 0 then 0 else 180, col(90, 96, 110), WHITE)
		local c = box(P, if i % 2 == 0 then W - 8 else 0, y, 8, h, k[3])
		c.Name = "Corner"
		icon(P, k[2], x + (if i % 2 == 0 then w - 42 else 42), y + h * 0.3, H * 0.13, k[3])
		txt(P, k[1], x + 16, y + 4, w - 32 - 48 * 0, h * 0.4, H * 0.07, L.dim, if i % 2 == 0 then "l" else "r", 600)
	end
	local h = (H - top) / 2
	txt(P, "No device", 18, top + h * 0.55, W / 2 - 30, h * 0.35, H * 0.085, L.fg, "l", 500)
	say(P, function()
		return C.dir .. "  " .. floor(C.kmh + 0.5) .. " km/h"
	end, W / 2 + 14, top + h * 0.55, W / 2 - 30, h * 0.35, H * 0.085, L.fg, "r", 500)
	say(P, G.name, 18, top + h * 1.42, W / 2 - 30, h * 0.3, H * 0.085, L.fg, "l", 600)
	level(P, 18, top + h * 1.74, W / 2 - 40, h * 0.18, 20, col(224, 84, 70), 0.55)
	txt(P, "22\u{B0}   Auto   22\u{B0}", W / 2 + 14, top + h * 1.55, W / 2 - 30, h * 0.35, H * 0.085, L.fg, "r", 500)
end

function HOME.redBlack(P, W, H, L) -- black and red, a round clock drawn on the left
	local b = box(P, 0, 0, W, H, WHITE)
	shade(b, 90, col(44, 10, 12), col(12, 8, 9))
	local s = H * 0.74
	dialFace(P, "scale", W * 0.27, H * 0.5, s, col(200, 196, 190), 0.25)
	say(P, G.clock, W * 0.27 - s / 2, H * 0.36, s, H * 0.24, H * 0.17, L.fg, "c", 600)
	say(P, G.temp, W * 0.27 - s / 2, H * 0.58, s, H * 0.12, H * 0.08, L.dim, "c", 500)
	box(P, W * 0.54, H * 0.08, 2, H * 0.84, L.acc)
	txt(P, "RADIO", W * 0.58, H * 0.08, W * 0.38, H * 0.12, H * 0.08, L.acc, "l", 700)
	say(P, G.freq, W * 0.58, H * 0.2, W * 0.38, H * 0.2, H * 0.19, L.fg, "l", 600)
	say(P, G.name, W * 0.58, H * 0.42, W * 0.4, H * 0.12, H * 0.08, L.fg, "l", 500)
	level(P, W * 0.58, H * 0.6, W * 0.37, H * 0.28, 10, L.acc, 0.6)
end

function HOME.lilac(P, W, H, L) -- light lilac-blue panes with round corners
	local b = box(P, 0, 0, W, H, WHITE)
	shade(b, 90, col(62, 68, 108), col(20, 22, 44))
	local head = box(P, 8, 8, W - 16, H * 0.17, col(150, 156, 206), 0, 10)
	shade(head, 90, WHITE, col(112, 112, 132))
	txt(P, "Radio", 24, 8, 200, H * 0.17, H * 0.1, col(18, 20, 40), "l", 700)
	say(P, G.clock, W - 200, 8, 176, H * 0.17, H * 0.11, col(18, 20, 40), "r", 700)
	local p = box(P, 8, H * 0.24, W * 0.6, H * 0.72, col(30, 32, 58), 0.1, 10)
	edge(p, L.dim, 1.5, 0.4)
	say(P, G.freq, 24, H * 0.27, W * 0.4, H * 0.24, H * 0.25, L.fg, "l", 600)
	txt(P, "MHz", W * 0.42, H * 0.37, W * 0.14, H * 0.12, H * 0.075, L.dim, "l", 500)
	say(P, G.name, 24, H * 0.51, W * 0.55, H * 0.13, H * 0.1, L.acc, "l", 600)
	level(P, 26, H * 0.7, W * 0.6 - 44, H * 0.2, 24, L.acc, 0.55)
	local names = P.audio.names
	for i = 1, 5 do
		local y = H * 0.24 + (i - 1) * H * 0.147
		local k = box(P, W * 0.6 + 16, y, W * 0.4 - 24, H * 0.13, col(88, 94, 146), 0, 8)
		shade(k, 90, WHITE, col(116, 116, 130))
		txt(P, if names[i] then i .. "   " .. FREQ[i] else i .. "   ----", W * 0.6 + 30, y, W * 0.36, H * 0.13, H * 0.08, L.fg, "l", 600)
		bind(P, function()
			return C.idx == i
		end, function(on)
			k.BackgroundColor3 = if on then col(196, 140, 74) else col(88, 94, 146)
		end)
	end
end

function HOME.slim(P, W, H, L) -- upright and plain: thin lines, simple signs, a list
	say(P, G.clock, 0, H * 0.02, W, H * 0.13, W * 0.24, L.fg, "c", 300)
	say(P, G.temp, 0, H * 0.13, W, H * 0.06, W * 0.1, L.dim, "c", 400)
	for i, k in { { "note", "Audio" }, { "tower", "Radio" }, { "nav", "Navigation" }, { "phone", "Telephone" }, { "bars", "Telemetry" } } do
		local y = H * (0.22 + 0.108 * (i - 1))
		if i == 2 then
			local b = box(P, 0, y, W, H * 0.1, L.acc, 0.1)
			shade(b, 0, WHITE, WHITE, 0, 0.75)
		end
		icon(P, k[1], W * 0.15, y + H * 0.05, W * 0.13, if i == 2 then WHITE else L.dim)
		txt(P, k[2], W * 0.3, y, W * 0.66, H * 0.1, W * 0.105, if i == 2 then WHITE else L.fg, "l", if i == 2 then 600 else 400)
		box(P, W * 0.06, y + H * 0.104, W * 0.88, 1, L.dim, 0.7)
	end
	say(P, G.name, 0, H * 0.79, W, H * 0.07, W * 0.095, L.fg, "c", 600)
	level(P, W * 0.14, H * 0.87, W * 0.72, H * 0.09, 20, L.acc, 0.5, nil, true)
end

function HOME.meters(P, W, H, L) -- the gauge screen: six round ones, a column of words on the side
	local x = W * 0.8
	local cw, ch = x / 3, H / 2
	for i, k in { "boost", "water", "oil", "oilp", "power", "thr" } do
		gauge(P, ((i - 1) % 3 + 0.5) * cw, ((i - 1) // 3 + 0.5) * ch, math.min(cw, ch) * 0.9, k, L.fg, L.hand or RED)
	end
	local b = box(P, x, 0, W - x, H, col(24, 27, 33))
	shade(b, 0, WHITE, col(140, 146, 156))
	box(P, x, 0, 2, H, L.acc, 0.2)
	say(P, G.clock, x, H * 0.04, W - x, H * 0.14, H * 0.1, L.fg, "c", 600)
	say(P, G.temp, x, H * 0.16, W - x, H * 0.1, H * 0.07, L.dim, "c", 500)
	for i, s in { "A", "B", "C" } do
		local k = box(P, x + 14, H * (0.32 + 0.15 * (i - 1)), W - x - 28, H * 0.12, if i == 1 then L.acc else col(54, 58, 66), 0, 3)
		shade(k, 90, WHITE, col(130, 134, 140))
		txt(P, "VIEW " .. s, x + 14, H * (0.32 + 0.15 * (i - 1)), W - x - 28, H * 0.12, H * 0.06, WHITE, "c", 600)
	end
	say(P, G.name, x + 4, H * 0.79, W - x - 6, H * 0.08, H * 0.052, L.fg, "c", 500)
	level(P, x + 18, H * 0.88, W - x - 36, H * 0.08, 8, L.acc, 0.6)
end

function HOME.stage(P, W, H, L) -- tiles for the radio, the status line at the bottom
	local names = P.audio.names
	txt(P, "FM", 14, 4, 100, H * 0.13, H * 0.085, L.fg, "l", 700)
	say(P, G.name, W * 0.2, 4, W * 0.6, H * 0.13, H * 0.085, L.fg, "c", 600)
	for i = 1, 6 do
		local x, y = W * 0.02 + (i - 1) % 3 * W * 0.325, H * 0.165 + (i - 1) // 3 * H * 0.31
		local b = box(P, x, y, W * 0.31, H * 0.29, col(40, 43, 48), 0, 3)
		shade(b, 90, WHITE, col(120, 122, 128))
		txt(P, if names[i] then FREQ[i] else "--", x, y + 4, W * 0.31, H * 0.16, H * 0.12, L.fg, "c", 600)
		txt(P, if names[i] then title(names[i]) else "", x, y + H * 0.17, W * 0.31, H * 0.09, H * 0.06, L.dim, "c", 500)
		local u = box(P, x, y + H * 0.29 - 4, W * 0.31, 4, L.acc)
		bind(P, function()
			return C.idx == i
		end, function(on)
			u.Visible = on
			b.BackgroundColor3 = if on then col(66, 70, 78) else col(40, 43, 48)
		end)
	end
	local y = H * 0.83
	box(P, 0, y, W, H - y, col(20, 22, 25))
	box(P, 0, y, W, 1.5, L.dim, 0.5)
	say(P, G.clock, 14, y, 150, H - y, H * 0.095, L.fg, "l", 600)
	level(P, W * 0.4, y + 9, W * 0.2, H - y - 16, 14, L.acc, 0.55)
	say(P, G.temp, W - 164, y, 150, H - y, H * 0.085, L.fg, "r", 600)
end

function HOME.stage2din(P, W, H, L) -- the set of a dealer: glossy keys down both sides, blue
	local b = box(P, 0, 0, W, H, WHITE)
	shade(b, 90, col(24, 44, 78), col(8, 12, 22))
	for i, k in { "nav", "note", "play", "phone", "bars", "cog" } do
		local r = i > 3
		local x, y = if r then W * 0.845 else W * 0.015, H * (0.04 + 0.32 * ((i - 1) % 3))
		local q = box(P, x, y, W * 0.14, H * 0.28, col(60, 78, 110), 0, 8)
		shade(q, 90, WHITE, col(86, 92, 108))
		icon(P, k, x + W * 0.07, y + H * 0.14, H * 0.15, if k == "note" then L.acc else L.fg)
	end
	say(P, G.freq, W * 0.18, H * 0.07, W * 0.42, H * 0.26, H * 0.27, L.fg, "l", 600)
	txt(P, "MHz FM", W * 0.6, H * 0.19, W * 0.22, H * 0.1, H * 0.065, L.dim, "l", 500)
	say(P, G.station, W * 0.18, H * 0.35, W * 0.64, H * 0.13, H * 0.095, L.acc, "l", 600)
	level(P, W * 0.18, H * 0.52, W * 0.64, H * 0.24, 24, L.acc, 0.6, col(190, 230, 255))
	box(P, W * 0.18, H * 0.8, W * 0.64, 1.5, L.dim, 0.4)
	say(P, G.clock, W * 0.18, H * 0.82, W * 0.32, H * 0.14, H * 0.1, L.fg, "l", 600)
	say(P, G.temp, W * 0.5, H * 0.82, W * 0.32, H * 0.14, H * 0.09, L.fg, "r", 500)
end

function HOME.amberTabs(P, W, H, L) -- tabs along the top, orange on dark blue
	local b = box(P, 0, 0, W, H, WHITE)
	shade(b, 90, col(20, 24, 38), col(10, 11, 18))
	for i, s in { "MAP", "AUDIO", "INFO", "SET" } do
		local on = i == 2
		local t = box(P, 6 + (i - 1) * (W - 12) / 4, 6, (W - 12) / 4 - 5, H * 0.15, if on then L.acc else col(44, 50, 70), 0, 5)
		shade(t, 90, WHITE, col(140, 140, 146))
		txt(P, s, 6 + (i - 1) * (W - 12) / 4, 6, (W - 12) / 4 - 5, H * 0.15, H * 0.075, if on then BLACK else L.fg, "c", 700)
	end
	say(P, G.fm, W * 0.05, H * 0.24, W * 0.4, H * 0.15, H * 0.12, L.fg, "l", 600)
	say(P, G.name, W * 0.05, H * 0.38, W * 0.6, H * 0.13, H * 0.095, L.acc, "l", 600)
	level(P, W * 0.05, H * 0.55, W * 0.52, H * 0.25, 16, L.acc, 0.6)
	local s = box(P, W * 0.63, H * 0.24, W * 0.32, H * 0.56, col(30, 35, 52), 0, 6)
	edge(s, L.dim, 1.5, 0.5)
	say(P, G.clock, W * 0.63, H * 0.27, W * 0.32, H * 0.2, H * 0.15, L.fg, "c", 600)
	say(P, G.temp, W * 0.63, H * 0.45, W * 0.32, H * 0.13, H * 0.09, L.fg, "c", 500)
	say(P, G.dir, W * 0.63, H * 0.6, W * 0.32, H * 0.15, H * 0.11, L.acc, "c", 700)
	box(P, 0, H * 0.87, W, H * 0.13, col(26, 30, 44))
	say(P, G.date, W * 0.05, H * 0.87, W * 0.5, H * 0.13, H * 0.065, L.dim, "l", 500)
	txt(P, "SOUND: FRONT", W * 0.5, H * 0.87, W * 0.45, H * 0.13, H * 0.065, L.dim, "r", 500)
end

function HOME.tube(P, W, H, L) -- the nineties: a map in few colours, grey keys with a black edge
	map(P, 0, 0, W, H, 1300, L.map or WHITE, L.acc, 0.5, 0.52)
	local function key(s: any, x: number, y: number, w: number, h: number, size: number)
		local b = box(P, x, y, w, h, col(150, 158, 160))
		edge(b, BLACK, 2)
		box(P, x, y, w, 3, col(214, 220, 222))
		box(P, x, y, 3, h, col(214, 220, 222))
		if type(s) == "string" then
			txt(P, s, x, y, w, h, size, col(16, 20, 40), "c", 700)
		else
			say(P, s, x, y, w, h, size, col(16, 20, 40), "c", 700)
		end
	end
	key("MENU", 10, H * 0.83, W * 0.22, H * 0.14, H * 0.08)
	key("AREA", W * 0.76, H * 0.83, W * 0.22, H * 0.14, H * 0.08)
	key(G.clock, W * 0.74, H * 0.03, W * 0.24, H * 0.14, H * 0.1)
	key(G.dir, 10, H * 0.03, W * 0.15, H * 0.14, H * 0.09)
	key(G.name, W * 0.27, H * 0.83, W * 0.45, H * 0.14, H * 0.072)
	for i = 1, 24 do -- the lines of a picture tube
		box(P, 0, i * H / 25, W, 1.5, BLACK, 0.72)
	end
end

-- ------------------------------------------------------------------ the small ones
-- seven bars make a digit; ghost = the unlit bars of a liquid crystal
local SEG = { ["0"] = 119, ["1"] = 36, ["2"] = 93, ["3"] = 109, ["4"] = 46, ["5"] = 107, ["6"] = 123, ["7"] = 37, ["8"] = 127, ["9"] = 111, ["-"] = 8, [" "] = 0, C = 83, E = 91, H = 62, L = 82, O = 119, F = 27, P = 31 }
local function digit(P: any, x: number, y: number, w: number, h: number, t: number, c: Color3, ghost: number): (string) -> ()
	local m = (h - t) / 2
	local parts = {
		box(P, x + t * 0.6, y, w - t * 1.2, t, c), -- 1 top
		box(P, x, y + t * 0.6, t, m - t * 0.2, c), -- 2 upper left
		box(P, x + w - t, y + t * 0.6, t, m - t * 0.2, c), -- 4 upper right
		box(P, x + t * 0.6, y + m, w - t * 1.2, t, c), -- 8 middle
		box(P, x, y + m + t * 0.6, t, m - t * 0.2, c), -- 16 lower left
		box(P, x + w - t, y + m + t * 0.6, t, m - t * 0.2, c), -- 32 lower right
		box(P, x + t * 0.6, y + h - t, w - t * 1.2, t, c), -- 64 bottom
	}
	return function(s: string)
		local bits = SEG[s] or 0
		for i, f in parts do
			f.BackgroundTransparency = if bit32.btest(bits, 2 ^ (i - 1)) then 0 else ghost
		end
	end
end
local function digits(P: any, get: () -> string, x: number, y: number, h: number, n: number, c: Color3, ghost: number?, colon: boolean?, dot: boolean?): number
	local w, t = h * 0.52, h * 0.135
	local at = x
	local set = {}
	for i = 1, n do
		set[i] = digit(P, at, y, w, h, t, c, ghost or 1)
		at += w + h * 0.17
		if colon and i == n - 2 then
			local a = box(P, at - h * 0.01, y + h * 0.26, t, t, c)
			local b = box(P, at - h * 0.01, y + h * 0.62, t, t, c)
			bind(P, function()
				return C.sec % 1 < 0.5
			end, function(on)
				a.Visible, b.Visible = on, on
			end)
			at += h * 0.24
		elseif dot and i == n - 1 then
			box(P, at - h * 0.03, y + h - t, t, t, c)
			at += h * 0.16
		end
	end
	bind(P, get, function(s)
		s = s:gsub(":", "")
		s = (" "):rep(n - #s) .. s
		for i = 1, n do
			set[i](s:sub(i, i))
		end
	end)
	return at - x
end

local SMALL: { [string]: (any, number, number, any, any) -> () } = {}

-- a clock with hands on a drawn face
function SMALL.needle(P, W, H, L)
	if L.dial then -- (none: the new inside has the face in its own picture)
		dialFace(P, L.dial, W / 2, H / 2, W, WHITE)
	end
	if L.dial == "gt3" then
		-- the stopwatch: the red hand runs from the moment you drive off, the small dial below is the clock
		local cx, cy = W / 2, H * 0.715
		needle(P, cx, cy, W * 0.36, L.fg, function()
			return (C.hh % 12 + C.mm / 60) * 30
		end, "hour")
		needle(P, cx, cy, W * 0.27, L.fg, function()
			return C.mm * 6
		end, "minute")
		needle(P, W / 2, H / 2, W * 0.98, RED, function()
			return C.stop % 60 * 6
		end)
		box(P, W / 2 - W * 0.035, H / 2 - H * 0.035, W * 0.07, H * 0.07, col(30, 30, 32), 0, W)
		return
	end
	needle(P, W / 2, H / 2, W * 1.04, L.fg, function()
		return (C.hh % 12 + C.mm / 60) * 30
	end, "hour")
	needle(P, W / 2, H / 2, W * 0.98, L.fg, function()
		return C.mm * 6
	end, "minute")
	box(P, W / 2 - W * 0.04, H / 2 - H * 0.04, W * 0.08, H * 0.08, L.cap or col(170, 166, 158), 0, W)
end

function SMALL.seg(P, W, H, L)
	P.f.BackgroundColor3 = L.bg
	local h = H * (L.tall or 0.62)
	local wide = h * (0.69 * 4 + 0.24) - h * 0.17
	if wide > W * 0.9 then
		h *= W * 0.9 / wide
		wide = W * 0.9
	end
	digits(P, function()
		return C.clock
	end, (W - wide) / 2, (H - h) / 2, h, 4, L.fg, L.ghost or 0.93, true)
end

-- the thin displays of older radios
function SMALL.line(P, W, H, L)
	P.f.BackgroundColor3 = L.bg
	local style = L.style or "text"
	if style == "deck" then
		local n = digits(P, function()
			return C.freq:gsub("%.", "")
		end, H * 0.25, H * 0.2, H * 0.6, 4, L.fg, 0.92, nil, true)
		level(P, n + H * 0.5, H * 0.15, W - n - H * 0.8, H * 0.7, 12, L.acc, 0.7, RED)
	elseif style == "two" then
		say(P, G.fm, W * 0.05, H * 0.06, W * 0.5, H * 0.44, H * 0.4, L.fg, "l", 700)
		say(P, G.clock, W * 0.5, H * 0.06, W * 0.45, H * 0.44, H * 0.4, L.fg, "r", 700)
		say(P, G.station, W * 0.05, H * 0.5, W * 0.6, H * 0.44, H * 0.34, L.fg, "l", 700)
		level(P, W * 0.7, H * 0.56, W * 0.25, H * 0.32, 10, L.fg, 0.6)
	else
		-- the station, and the temperature every few seconds
		say(P, function()
			return if C.sec % 12 < 8 then C.station else "OUT " .. C.temp .. "\u{B0}C"
		end, W * 0.03, 0, W * 0.66, H, math.min(H * 0.6, W * 0.1), L.fg, "l", 700)
		say(P, G.clock, W * 0.66, 0, W * 0.31, H, math.min(H * 0.66, W * 0.125), L.fg, "r", 700)
	end
	for i = 1, floor(H / 7) do -- fine lines, as a dot display has
		box(P, 0, i * 7, W, 1, L.bg, 0.35)
	end
end

local DIALS = {
	lpOilP = { "oilp", 0, 8, 62, 0.60, 0.84 },
	lpOilT = { "oil", 50, 150, 62, 0.60, 0.84 },
	lpVolt = { "volt", 8, 16, 62, 0.60, 0.84 },
	foOilT = { "oil", 50, 150, 78, 0.5, 0.86 },
	foBoost = { "boost", 0, 2, 78, 0.5, 0.86 },
	foOilP = { "oilp", 0, 8, 78, 0.5, 0.86 },
	zOil = { "oilp", 0, 8, 60, 0.56, 0.84 },
	zVolt = { "volt", 8, 16, 60, 0.56, 0.84 },
}
function SMALL.dial(P, W, H, L)
	if L.dial == "zTrip" then -- the little digital window of the three on the dash
		dialFace(P, "glass", W / 2, W / 2, W)
		local b = box(P, W * 0.17, W * 0.3, W * 0.66, W * 0.38, L.bg, 0, 3)
		edge(b, L.dim, 1.5, 0.3)
		txt(P, "TRIP  km", W * 0.17, W * 0.31, W * 0.66, W * 0.13, W * 0.1, L.fg, "c", 600)
		say(P, function()
			return ("%05.1f"):format((C.km or 0) % 1000)
		end, W * 0.17, W * 0.42, W * 0.66, W * 0.24, W * 0.2, L.fg, "c", 700)
		return
	end
	local d = DIALS[L.dial]
	local V = P
	if L.cut then
		V = sub(P, 0, 0, W, W * L.cut)
	end
	dialFace(V, L.dial, W / 2, W / 2, W)
	local key = d[1]
	needle(V, W / 2, W * d[5], W * d[6], L.hand or RED, function()
		return -d[4] + 2 * d[4] * clamp((ease("d" .. key, C[key], C.dt, 3) - d[2]) / (d[3] - d[2]), -0.04, 1.04)
	end)
	local q = W * 0.13
	box(V, W / 2 - q / 2, W * d[5] - q / 2, q, q, L.cap or col(26, 26, 28), 0, W)
end

-- the displays in the ends of the four knobs: a blue dome over a dark foot
function SMALL.dome(P, W, H, L)
	P.f.BackgroundTransparency = 1
	local lid = sub(P, 0, 0, W, H * 0.72)
	local r = box(lid, 0, 0, W, H, L.acc, 0, W)
	shade(r, 90, WHITE, col(96, 96, 130))
	local foot = sub(P, 0, H * 0.72, W, H * 0.28)
	box(foot, 0, -H * 0.72, W, H, L.bg, 0, W)
	local n = L.n
	if n == 1 then
		say(P, function()
			return tostring(C.temp) .. "\u{B0}"
		end, 0, H * 0.2, W, H * 0.4, H * 0.36, L.fg, "c", 600)
	elseif n == 2 then
		icon(P, "fan", W * 0.5, H * 0.29, H * 0.32, L.fg)
		for i = 1, 5 do
			local b = box(P, W * (0.24 + 0.11 * (i - 1)), H * 0.55, W * 0.08, H * 0.07, L.fg, 0, 2)
			bind(P, function()
				return i <= C.fan
			end, function(on)
				b.BackgroundTransparency = if on then 0 else 0.7
			end)
		end
	elseif n == 3 then
		say(P, G.clock, 0, H * 0.2, W, H * 0.4, H * 0.3, L.fg, "c", 600)
	else
		icon(P, "oil", W * 0.5, H * 0.24, H * 0.3, L.fg)
		say(P, function()
			return floor(C.oil + 0.5) .. "\u{B0}"
		end, 0, H * 0.36, W, H * 0.34, H * 0.27, L.fg, "c", 600)
	end
end

-- a round knob with a dark glass: temperature, fan
function SMALL.knob(P, W, H, L)
	P.f.BackgroundTransparency = 1
	dialFace(P, "glass", W / 2, H / 2, W)
	if L.n == 2 then
		icon(P, "fan", W / 2, H * 0.38, H * 0.34, L.fg)
		say(P, function()
			return "AUTO " .. C.fan
		end, 0, H * 0.56, W, H * 0.2, H * 0.17, L.fg, "c", 600)
	else
		txt(P, "21.5\u{B0}", 0, H * 0.28, W, H * 0.32, H * 0.27, L.fg, "c", 600)
		icon(P, "person", W / 2, H * 0.7, H * 0.18, L.dim)
	end
end

-- two round displays below the clock of the sixteen-cylinder cars: radio and climate, red digits
function SMALL.round(P, W, H, L)
	P.f.BackgroundTransparency = 1
	dialFace(P, "glass", W / 2, H / 2, W)
	box(P, W * 0.14, H * 0.3, W * 0.72, 2, L.dim, 0.3)
	box(P, W * 0.14, H * 0.69, W * 0.72, 2, L.dim, 0.3)
	if L.n == 1 then
		txt(P, "FM", W * 0.2, H * 0.12, W * 0.6, H * 0.16, H * 0.12, L.dim, "c", 600)
		digits(P, function()
			return C.freq:gsub("%.", "")
		end, W * 0.16, H * 0.37, H * 0.24, 4, L.acc, 0.93, nil, true)
		level(P, W * 0.3, H * 0.73, W * 0.4, H * 0.12, 9, L.acc, 0.6)
	else
		txt(P, "INSIDE", W * 0.2, H * 0.14, W * 0.6, H * 0.14, H * 0.1, L.dim, "c", 600)
		digits(P, function()
			return "215"
		end, W * 0.18, H * 0.37, H * 0.25, 3, L.acc, 0.93, nil, true)
		txt(P, "\u{B0}C", W * 0.7, H * 0.35, W * 0.2, H * 0.15, H * 0.12, L.acc, "l", 600)
		icon(P, "fan", W * 0.38, H * 0.8, H * 0.13, L.dim)
		say(P, function()
			return tostring(C.fan)
		end, W * 0.5, H * 0.73, W * 0.2, H * 0.14, H * 0.13, L.dim, "l", 600)
	end
end

function SMALL.climate(P, W, H, L)
	P.f.BackgroundColor3 = L.bg
	if L.style == "hexes" then -- the lower glass: two temperatures, seats and the fan between
		for i = -1, 1, 2 do
			local x = W / 2 + i * W * 0.34
			hex(P, x, H * 0.47, H * 0.8, col(16, 18, 24), L.dim)
			txt(P, "22", x - 70, H * 0.3, 140, H * 0.28, H * 0.26, L.fg, "c", 500)
			txt(P, "\u{2212}      +", x - 70, H * 0.6, 140, H * 0.16, H * 0.14, L.acc, "c", 600)
		end
		icon(P, "fan", W / 2, H * 0.3, H * 0.24, L.fg)
		for i = 1, 7 do
			local b = box(P, W / 2 - W * 0.1 + (i - 1) * W * 0.03, H * 0.5, W * 0.022, H * 0.07, L.acc, 0, 2)
			bind(P, function()
				return i <= C.fan
			end, function(on)
				b.BackgroundTransparency = if on then 0 else 0.75
			end)
		end
		txt(P, "AUTO", W / 2 - 80, H * 0.62, 160, H * 0.14, H * 0.1, L.fg, "c", 600)
		for i, k in { "seat", "defrost", "snow", "seat" } do
			icon(P, k, W * (0.2 + 0.2 * (i - 1)), H * 0.92, H * 0.11, L.dim)
		end
		return
	end
	-- a small liquid crystal: temperature, fan bars
	local n = digits(P, function()
		return "24"
	end, W * 0.07, H * 0.16, H * (if W / H > 2.5 then 0.66 else 0.42), 2, L.fg, 0.93)
	txt(P, "\u{B0}C", W * 0.07 + n, H * 0.12, W * 0.2, H * 0.25, H * 0.2, L.fg, "l", 600)
	local x, y, w, h = W * 0.55, H * 0.2, W * 0.38, H * 0.6
	if W / H < 2.5 then
		x, y, w, h = W * 0.07, H * 0.7, W * 0.6, H * 0.2
		icon(P, "fan", W * 0.82, H * 0.78, H * 0.26, L.fg)
	end
	for i = 1, 7 do
		local q = h * (0.35 + 0.65 * i / 7)
		local b = box(P, x + (i - 1) * w / 7, y + h - q, w / 10, q, L.fg)
		bind(P, function()
			return i <= C.fan
		end, function(on)
			b.BackgroundTransparency = if on then 0 else 0.9
		end)
	end
end

-- three small gauges side by side in one oval glass
function SMALL.trio(P, W, H, L)
	P.f.BackgroundColor3 = L.bg
	for i, k in { "oilp", "oil", "volt" } do
		local x = W * (i - 1) / 3
		icon(P, if i == 1 then "oil" elseif i == 2 then "thermo" else "bars", x + W * 0.05, H * 0.27, H * 0.3, L.dim)
		say(P, show(k), x + W * 0.09, H * 0.05, W * 0.2, H * 0.44, H * 0.4, L.fg, "l", 600)
		local bx, bw = x + W * 0.035, W * 0.27
		for j = 0, 9 do
			local f = box(P, bx + j * bw / 10, H * 0.6, bw / 10 - 3, H * 0.2, L.acc)
			bind(P, function()
				return SHARE[k]() * 10 > j
			end, function(on)
				f.BackgroundTransparency = if on then 0 else 0.8
			end)
		end
		if i > 1 then
			box(P, x + W * 0.008, H * 0.16, 1.5, H * 0.68, L.dim, 0.5)
		end
	end
end

-- the strip in front of the passenger: gear, speed, g, revs
function SMALL.pass(P, W, H, L)
	P.f.BackgroundColor3 = L.bg
	fill(P, W * 0.02, H * 0.82, W * 0.96, H * 0.07, function()
		return C.rpm
	end, L.acc, col(40, 44, 52))
	say(P, G.gear, W * 0.03, 0, W * 0.08, H * 0.8, H * 0.62, L.acc, "c", 700)
	say(P, G.kmh, W * 0.13, 0, W * 0.16, H * 0.8, H * 0.66, L.fg, "r", 700)
	txt(P, "km/h", W * 0.3, H * 0.2, W * 0.1, H * 0.5, H * 0.28, L.dim, "l", 500)
	say(P, G.name, W * 0.42, H * 0.04, W * 0.25, H * 0.4, H * 0.32, L.fg, "l", 600)
	level(P, W * 0.42, H * 0.46, W * 0.22, H * 0.26, 20, L.acc, 0.55)
	local s = H * 0.72
	local r = box(P, W * 0.72, H * 0.05, s, s, L.bg, 0, s)
	edge(r, L.dim, 2, 0.2)
	local d = box(P, 0, 0, H * 0.16, H * 0.16, L.acc, 0, H)
	d.AnchorPoint = v2(0.5, 0.5)
	bind(P, function()
		return floor(clamp(C.gx, -1.4, 1.4) * 12) * 100 + floor(clamp(C.gz, -1.4, 1.4) * 12)
	end, function()
		d.Position = off(W * 0.72 + s / 2 + clamp(C.gx, -1.4, 1.4) / 1.4 * s * 0.38, H * 0.05 + s / 2 + clamp(C.gz, -1.4, 1.4) / 1.4 * s * 0.38)
	end)
	say(P, G.clock, W * 0.83, 0, W * 0.15, H * 0.8, H * 0.42, L.fg, "r", 600)
end

-- ------------------------------------------------------------------ one panel: a thin part in front of the glass
local function plate(car: any, name: string, at: Vector3, normal: Vector3, w: number, h: number, roll: number?, push: number, holder: BasePart?, rest: CFrame?): Part
	local m = STUDS
	local n = normal.Unit
	local up = Vector3.yAxis - n * n.Y
	local pos = car.mount + at * m + n * push * m
	local p = Instance.new("Part")
	p.Name = name
	p.Size = v3(w * m, h * m, 0.004)
	p.Transparency = 1
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = false, false, false, false, true
	local cf = CFrame.lookAt(pos, pos - n, up.Unit) -- the back face looks at the driver
	if roll and roll ~= 0 then
		cf = cf * CFrame.Angles(0, 0, rad(roll))
	end
	local on = holder or car.root
	p.CFrame = if holder and rest then holder.CFrame * rest:Inverse() * cf else car.root.CFrame * cf
	p.Parent = car.folder
	local j = Instance.new("WeldConstraint")
	j.Part0, j.Part1 = on, p
	j.Parent = p
	return p
end

local function surface(p: Part, W: number, H: number, far: number): SurfaceGui
	local g = Instance.new("SurfaceGui")
	g.Name = "Glass"
	g.Face = Enum.NormalId.Back
	g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	g.CanvasSize = v2(W, H)
	g.LightInfluence = 0
	g.Brightness = 1
	g.MaxDistance = far
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.ClipsDescendants = true
	g.Active = false
	g.Parent = p
	return g
end

local function newPage(S: any, name: string): any
	local f = Instance.new("Frame")
	f.Name = name
	f.BorderSizePixel = 0
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundColor3 = S.look.bg or col(17, 18, 20)
	f.ClipsDescendants = true
	f.Visible = false
	f.Parent = S.root
	return { f = f, b = {}, fast = {}, font = S.look.font or "BuilderSans", audio = S.audio }
end

local function page(S: any, name: string): any
	local P = S.pages[name]
	if not P then
		P = newPage(S, name)
		S.pages[name] = P
		local L = S.look
		if S.kind == "screen" then
			if name == "home" then
				shade(P.f, 65, WHITE, col(196, 198, 204))
				HOME[L.home](P, S.W, S.H, L)
			else
				PAGE[name](P, S.W, S.H, L, S)
			end
		else
			SMALL[S.kind](P, S.W, S.H, L, S)
		end
	end
	return P
end

local function turn(S: any, name: string)
	if S.cur == name then
		return
	end
	local new = page(S, name)
	local old = S.pages[S.cur]
	for _, b in new.b do -- (right from its first moment)
		local v = b.get()
		if v ~= b.last then
			b.last = v
			b.set(v)
		end
	end
	if old then
		old.f.Visible = false
	end
	new.f.Visible = true
	S.cur, S.turned = name, os.clock()
end

local KINDS = { needle = "clock", seg = "clock" }
local function panel(car: any, row: any)
	local kind = row.kind
	local L = table.clone(Data.LOOKS[row.look])
	for k, x in row do
		if k ~= "at" and k ~= "face" and k ~= "w" and k ~= "h" then
			L[k] = x
		end
	end
	local aspect = row.w / row.h
	local W, H
	if kind == "screen" then
		local short = L.px or 300
		if aspect >= 1 then
			W, H = floor(short * aspect + 0.5), short
		else
			W, H = short, floor(short / aspect + 0.5)
		end
	else
		H = if aspect > 2.4 then 84 else 168
		W = floor(H * aspect + 0.5)
	end
	local push = (row.push or 0.003) + LivePush(car.id, "Screen " .. kind)
	local p = plate(car, "ScreenGlass", row.at, row.face, row.w, row.h, row.roll, push)
	local gui = surface(p, W, H, 26)
	local round = kind == "needle" or kind == "dial" or kind == "dome" or kind == "knob" or kind == "round"
	local root = Instance.new("Frame")
	root.Name = "Screen"
	root.BorderSizePixel = 0
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundColor3 = L.bg or col(17, 18, 20)
	root.BackgroundTransparency = if round then 1 else 0
	root.ClipsDescendants = true
	root.Parent = gui
	local S: any = { kind = kind, look = L, W = W, H = H, root = root, gui = gui, part = p, pages = {}, cur = "", t0 = os.clock(), boot = if kind == "screen" then 1.9 else 0.45, turned = 0, audio = car.audio, revAt = -9, round = round }
	if round then
		local P = page(S, "main")
		P.f.BackgroundTransparency = 1
	else
		local veil = Instance.new("Frame") -- (sleeping glass, and the short dip between two pages)
		veil.Name = "Veil"
		veil.BorderSizePixel = 0
		veil.Size = UDim2.fromScale(1, 1)
		veil.BackgroundColor3 = col(9, 10, 11)
		veil.ZIndex = 8
		veil.Parent = root
		S.veil = veil
		if not L.lcd then
			-- what makes it glass: the bright windscreen side mirrored faintly across it, a darker lower edge
			local shine = Instance.new("Frame")
			shine.Name = "Shine"
			shine.BorderSizePixel = 0
			shine.Size = UDim2.fromScale(1, 1)
			shine.BackgroundColor3 = col(206, 222, 236)
			shine.ZIndex = 9
			shine.Parent = root
			local g = Instance.new("UIGradient")
			g.Rotation = 62
			g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.86), NumberSequenceKeypoint.new(0.3, 0.93), NumberSequenceKeypoint.new(0.42, 0.95), NumberSequenceKeypoint.new(0.46, 0.99), NumberSequenceKeypoint.new(1, 0.975) })
			g.Parent = shine
			S.shine = shine
			local low = Instance.new("Frame")
			low.Name = "Fall"
			low.BorderSizePixel = 0
			low.Size = UDim2.fromScale(1, 1)
			low.BackgroundColor3 = BLACK
			low.ZIndex = 7
			low.Parent = root
			local q = Instance.new("UIGradient")
			q.Rotation = 90
			q.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.94), NumberSequenceKeypoint.new(0.25, 1), NumberSequenceKeypoint.new(0.7, 1), NumberSequenceKeypoint.new(1, 0.78) })
			q.Parent = low
		end
		if kind == "screen" and not row.noglow then
			-- at night the screen lights the dash below it: one soft unlit gradient, no light
			local n = row.face.Unit
			local up = (Vector3.yAxis - n * n.Y).Unit
			local gh = math.min(row.h * 0.42, 0.05)
			local gp = plate(car, "ScreenGlow", row.at - up * (row.h / 2 + gh / 2 + 0.001), row.face, row.w * 1.04, gh, row.roll, push + 0.0006)
			local gg = surface(gp, 128, 40, 14)
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.Size = UDim2.fromScale(1, 1)
			f.BackgroundColor3 = (L.glow or L.acc):Lerp(col(150, 168, 190), 0.55)
			f.Parent = gg
			local h = Instance.new("UIGradient")
			h.Rotation = 90
			h.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.86), NumberSequenceKeypoint.new(0.35, 0.95), NumberSequenceKeypoint.new(1, 1) })
			h.Parent = f
			gg.Enabled = false
			S.glow, S.glowFrame = gg, f
		end
		page(S, if kind == "screen" then "boot" else "main")
	end
	turn(S, if kind == "screen" then "boot" else "main")
	table.insert(car.panels, S)
end
CarScreens.KINDS = KINDS

-- ------------------------------------------------------------------ mirrors
local LowEnd: any = nil -- (loaded with the others, below)
local ROWS = 12 -- measured rows of a mirror's outline
local PHOTO = { W = 512, H = 256, X = 246, Y = 146 } -- the street photo: its size and where the road ends in it
-- how much of the photo each mirror sees (px across, middle x and y); the left one looks along the left of the car, which
-- is the right half of a photo taken backwards
local VIEW = { I = { 420, 246, 134 }, L = { 196, 356, 150 }, R = { 196, 136, 150 } }

local function mirror(car: any, side: string, row: any)
	local holder, rest
	if side ~= "I" then
		for _, m in car.root:GetChildren() do -- (a mirror on a door swings with it)
			if m:IsA("Motor6D") and (m.Name == "SkinDoorL" or m.Name == "SkinDoorR") and m.Part1 and (m.C0.Position.X < 0) == (side == "L") then
				holder, rest = m.Part1, m.C0
			end
		end
	end
	local H = if side == "I" then 120 else 160
	local W = floor(H * row.w / row.h + 0.5)
	local p = plate(car, "MirrorView", row.at, row.face, row.w + 0.0015, row.h + 0.0015, row.roll, row.push + (if side == "I" then 0.0016 else 0.0066) + LivePush(car.id, "MirrorView " .. side), holder, rest)
	local gui = surface(p, W, H, 30)
	local M: any = { side = side, W = W, H = H, gui = gui, part = p, strips = {}, o = {} }
	local v = VIEW[side]
	local rw = v[1]
	local rh = floor(rw * H / W + 0.5) -- (whole photo pixels everywhere: Roblox rounds a cut, and strips rounded apart look torn)
	M.rw, M.rh, M.x0, M.y0 = rw, rh, v[2] + rw / 2, clamp(floor(v[3] - rh / 2), 0, PHOTO.H - rh)
	-- the outline between its twelve measured rows
	local at, l12, r12 = {}, {}, {}
	for i = 1, ROWS do
		at[i] = 0.5 - 0.5 * cos(math.pi * (i - 0.5) / ROWS)
		l12[i], r12[i] = tonumber(row.o:sub(i * 4 - 3, i * 4 - 2)) / 99, tonumber(row.o:sub(i * 4 - 1, i * 4)) / 99
	end
	local function width(y: number): (number, number)
		local i = 1
		while i < ROWS - 1 and y > at[i + 1] do
			i += 1
		end
		local k = (y - at[i]) / (at[i + 1] - at[i])
		local l, r = l12[i] + (l12[i + 1] - l12[i]) * k, r12[i] + (r12[i + 1] - r12[i]) * k
		return clamp(l, 0, 1), clamp(r, 0, 1)
	end
	-- (28 Dec: 20 and 30 showed stairs along the slanted edge of a door mirror)
	local n = if side == "I" then (if LowEnd and LowEnd.on then 20 else 30) else (if LowEnd and LowEnd.on then 40 else 64)
	local last, vlast = 0, 0
	for i = 1, n do
		local v1 = math.min(rh, math.max(vlast + 1, floor(rh / 2 - rh / 2 * cos(math.pi * i / n) + 0.5)))
		if i == n then
			v1 = rh
		end
		local y1 = floor(v1 * H / rh + 0.5)
		local mid = (last + y1) / 2 / H
		local l, r = width(mid)
		table.insert(M.o, { last / H, y1 / H, l, r })
		if y1 > last and r - l > 0.02 and not car.photos then
			local u0, u1 = floor(l * rw + 0.5), floor(r * rw + 0.5)
			local x0, x1 = floor(u0 * W / rw + 0.5), floor(u1 * W / rw + 0.5)
			local s = Instance.new("ImageLabel")
			s.BorderSizePixel = 0
			s.BackgroundColor3 = col(20, 23, 26)
			s.BackgroundTransparency = 0
			s.Position = off(x0, last)
			s.Size = off(x1 - x0, y1 - last)
			s.ImageRectSize = v2(u0 - u1, v1 - vlast)
			-- the glass is a touch darker than the world, and darker still where it goes under the frame
			local rim = 0.34 + 0.66 * clamp(math.min(mid, 1 - mid) / 0.085, 0, 1)
			s.ImageColor3 = col(floor(236 * rim), floor(246 * rim), floor(250 * rim))
			local g = Instance.new("UIGradient")
			local e = clamp(H * 0.085 / math.max(x1 - x0, 1), 0.01, 0.3)
			local dark, full = col(74, 78, 82), col(255, 255, 255)
			g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, dark), ColorSequenceKeypoint.new(e, full), ColorSequenceKeypoint.new(1 - e, full), ColorSequenceKeypoint.new(1, dark) })
			g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(e * 0.28, 0), NumberSequenceKeypoint.new(1 - e * 0.28, 0), NumberSequenceKeypoint.new(1, 0.8) })
			g.Parent = s
			s.Parent = gui
			-- the side of your own car along the inner edge of a door mirror
			if side ~= "I" and mid > 0.06 and mid < 0.94 then
				local w = floor(W * (0.045 + 0.10 * mid))
				local f = Instance.new("Frame")
				f.BorderSizePixel = 0
				f.Position = if side == "L" then off(x1 - x0 - w, 0) else off(0, 0)
				f.Size = off(w, y1 - last)
				f.BackgroundColor3 = car.paint
				f.Parent = s
				local q = Instance.new("UIGradient")
				q.Rotation = if side == "L" then 0 else 180
				q.Color = ColorSequence.new(col(186, 192, 198), col(52, 56, 60))
				q.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.8, 0), NumberSequenceKeypoint.new(1, 0.8) })
				q.Parent = f
				table.insert(car.flanks, f)
			end
			table.insert(M.strips, { s, u0, vlast, u1 })
		end
		last, vlast = y1, v1
	end
	if side == "I" then
		M.lamps, M.cars = {}, {}
		for i = 1, 3 do -- the car round each pair of lamps
			local b = Instance.new("ImageLabel")
			b.BackgroundTransparency = 1
			b.AnchorPoint = v2(0.5, 0)
			b.Image = PIC.icons
			b.ImageRectOffset = v2(ICON.front % 8 * 128, ICON.front // 8 * 128)
			b.ImageRectSize = v2(128, 128)
			b.ZIndex = 2
			b.Visible = false
			b.Parent = gui
			M.cars[i] = b
		end
		for i = 1, 6 do
			local g = Instance.new("ImageLabel")
			g.BackgroundTransparency = 1
			g.AnchorPoint = v2(0.5, 0.5)
			g.Image = PIC.icons
			g.ImageRectOffset = v2(ICON.glow % 8 * 128, ICON.glow // 8 * 128)
			g.ImageRectSize = v2(128, 128)
			g.ImageColor3 = col(255, 240, 214)
			g.ZIndex = 3
			g.Visible = false
			g.Parent = gui
			local c = Instance.new("Frame")
			c.BorderSizePixel = 0
			c.AnchorPoint = v2(0.5, 0.5)
			c.BackgroundColor3 = col(255, 252, 244)
			c.ZIndex = 4
			c.Visible = false
			local k = Instance.new("UICorner")
			k.CornerRadius = UDim.new(0.5, 0)
			k.Parent = c
			c.Parent = gui
			M.lamps[i] = { g, c, on = false }
		end
	end
	table.insert(car.mirrors, M)
end

local function setPhoto(car: any, image: string, shift: number)
	-- by day the street in the glass is as bright as the street outside
	local bright = 1 + floor((1 - C.night) * 5 + 0.5) * 0.05
	for _, M in car.mirrors do
		if M.bright ~= bright then
			M.bright = bright
			M.gui.Brightness = bright
		end
		if #M.strips > 0 and (M.image ~= image or M.shift ~= shift) then
			local new = M.image ~= image
			M.image, M.shift = image, shift
			for _, s in M.strips do
				if new then
					s[1].Image = image
				end
				local x = M.x0 - s[2] + floor(shift + 0.5)
				s[1].ImageRectOffset = v2(clamp(x, s[4] - s[2], PHOTO.W), M.y0 + s[3])
			end
		end
	end
end

-- where the middle of the inside mirror shows a lamp: x to the right and z behind the car in studs -> px on the glass
local CAR_DAY, CAR_NIGHT = col(168, 172, 178), col(26, 28, 32)
local function lampAt(M: any, x: number, z: number): (number, number, number)
	local f = 430
	local px = M.x0 - (PHOTO.X - f * x / z) -- (mirrored: a car on your right shines on the right)
	local py = PHOTO.Y + f * 1.7 / z - M.y0
	return px / M.rw * M.W, py / M.rh * M.H, f * 1.1 / z / M.rw * M.W
end
CarScreens.lampAt = lampAt
-- how much of a car's picture (from its top) fits on the glass: it ends where the round glass gets narrower than the car
local function bodyCut(M: any, mid: number, high: number, wide: number, lampY: number): number
	local cut = high + wide
	for _, r in M.o do
		local y0, y1 = r[1] * M.H, r[2] * M.H
		local half = wide * (if y1 <= lampY then 0.27 else 0.46)
		if y1 > high + wide * 0.2 and (mid - half < r[3] * M.W or mid + half > r[4] * M.W) then
			if y1 <= lampY then
				return 0 -- (its roof is past the rim: only the lamps)
			end
			cut = math.min(cut, y0)
		end
	end
	return clamp(floor(cut - high), 0, wide)
end
CarScreens.bodyCut = bodyCut

local Traffic: any = nil
local others = {}
local function lamps(car: any, M: any)
	local cf = car.root.CFrame
	table.clear(others)
	local function add(pos: Vector3, fwd: Vector3)
		local d = cf:PointToObjectSpace(pos)
		if d.Z > 10 and d.Z < 190 and abs(d.X) < 16 and abs(d.Y) < 8 and fwd:Dot(cf.LookVector) > 0.55 then
			table.insert(others, d)
		end
	end
	if Traffic and Traffic.near then
		for _, npc in Traffic.near(cf.Position, 190) do
			add(npc.pos, npc.fwd)
		end
	end
	local cars = workspace:FindFirstChild("PlayerCars")
	if cars then
		for _, m in cars:GetChildren() do
			local r = m ~= car.model and m:IsA("Model") and m.PrimaryPart
			if r then
				add(r.Position, r.CFrame.LookVector)
			end
		end
	end
	table.sort(others, function(a, b)
		return a.Z < b.Z
	end)
	for i = 1, 6 do
		local l = M.lamps[i]
		local d = others[(i + 1) // 2]
		local seen = false
		if d then
			local x, y, s = lampAt(M, d.X + (if i % 2 == 1 then -2.1 else 2.1), d.Z)
			local u, w = x / M.W, y / M.H
			for _, r in M.o do
				if w >= r[1] and w < r[2] then
					seen = u > r[3] + 0.03 and u < r[4] - 0.03
				end
			end
			if seen then
				local dark = 0.4 + 0.6 * C.night
				if i % 2 == 1 then
					local b = M.cars[(i + 1) // 2]
					local wide = floor(s * 5.93 + 0.5)
					local mid, high = floor(x + s * 1.91 + 0.5), floor(y - s * 0.3 - wide / 2 + 0.5)
					local tall = bodyCut(M, mid, high, wide, y)
					b.Size = off(wide, tall)
					b.ImageRectSize = v2(128, 128 * tall / wide)
					b.Position = off(mid, high)
					b.ImageColor3 = CAR_DAY:Lerp(CAR_NIGHT, C.night)
				end
				local big = clamp(s * (3 + 13 * C.night), 4, M.H * 0.9)
				l[1].Position, l[2].Position = off(floor(x + 0.5), floor(y + 0.5)), off(floor(x + 0.5), floor(y + 0.5))
				l[1].Size = off(floor(big), floor(big))
				l[1].ImageTransparency = 1 - dark * 0.95
				local c = clamp(floor(s * (0.65 + 0.45 * C.night) + 0.5), 1, 9)
				l[2].Size = off(c, c)
				l[2].BackgroundTransparency = 0.7 - 0.7 * dark
			end
		end
		if i % 2 == 1 then
			M.cars[(i + 1) // 2].Visible = seen
		end
		if l.on ~= seen then
			l.on = seen
			l[1].Visible, l[2].Visible = seen, seen
		end
	end
end

-- ------------------------------------------------------------------ the car
local cur: any = nil
local Audio: any, Config: any, DayCycle: any, Weather: any, EngineSim: any, SoundBank: any, Cars: any = nil, nil, nil, nil, nil, nil, nil
local Radio: any = nil -- (shared/RadioData)
local loaded = false
-- (on first use: some of these modules load Driving, which loads this one)
local function load()
	loaded = true
	local function get(from: any, name: string): any
		local m = from and from:FindFirstChild(name)
		local ok, r = pcall(function()
			return require(m)
		end)
		return if ok then r else nil
	end
	local shared = ReplicatedStorage:FindFirstChild("Shared")
	Radio = get(shared, "RadioData")
	Config, SoundBank, Cars = get(shared, "Config"), get(shared, "SoundBank"), get(shared, "Cars")
	Audio, DayCycle, Weather, EngineSim, LowEnd, Traffic = get(script.Parent, "Audio"), get(script.Parent, "DayCycle"), get(script.Parent, "Weather"), get(script.Parent, "EngineSim"), get(script.Parent, "LowEnd"), get(script.Parent, "Traffic")
end

-- a sound that isn't in the game yet does nothing
local function sound(key: string, volume: number, speed: number, parent: Instance)
	if Audio and ((SoundBank and SoundBank.get and SoundBank.get(key)) or (Config and Config.Sounds and Config.Sounds[key])) then
		pcall(Audio.play, key, volume, speed, parent)
	end
end

local function clean()
	local car = cur
	cur = nil
	if not car then
		return
	end
	if car.folder then
		car.folder:Destroy()
	end
	for _, p in car.old or {} do
		if p.Parent then
			p.LocalTransparencyModifier = 0
		end
	end
end
CarScreens.clean = clean

-- does client/OwnDials draw an instrument at this place of this car?
local function taken(id: string, at: Vector3): boolean
	local ok, yes = pcall(function()
		local art = (require(script.Parent:FindFirstChild("OwnDialsArt")) :: any)[id]
		local live = require(script.Parent:FindFirstChild("DashGauges"):FindFirstChild("Live")) :: any
		if not art or (art.pic and not live.id(art.pic)) then
			return false
		end
		for _, p in art.panels do
			if (v3(p.at[1], p.at[2], p.at[3]) - at).Magnitude < 0.03 then
				return true
			end
		end
		return false
	end)
	return ok and yes
end

local function build(model: Model): any
	local id = model:GetAttribute("CarId")
	if id and not Data.CARS[id] and Cars then
		id = Cars.modelOf(id) -- (a trim on another car's body: the Zenith shows the R35's screens)
	end
	local row = id and Data.CARS[id]
	local car: any = { model = model, id = id, panels = {}, mirrors = {}, old = {}, flanks = {}, last = os.clock(), t = 0, slow = 0, lampT = 0 }
	if not row then
		return car
	end
	local mount = model:GetAttribute("SteerMount")
	car.root, car.mount = model.PrimaryPart, mount.Position
	car.skin = model:FindFirstChild("Skin")
	local names = {}
	if Radio then
		for i, s in Radio.Stations do
			names[i] = s.name
		end
	end
	car.audio = { names = names }
	car.paint = col(120, 124, 130)
	local body = model:FindFirstChild("Body") or model:FindFirstChild("Paint")
	if body and body:IsA("BasePart") then
		car.paint = body.Color
	end
	for _, p in (car.skin or model):GetDescendants() do
		if p:IsA("BasePart") then
			if p:HasTag("MirrorFace") then
				car.photos = true -- (glasses that carry the street photo themselves, DayCycle: only the lamps are added)
			end
			if row.hide and p.Name:find(row.hide, 1, true) then
				table.insert(car.old, p) -- (the printed screen, for the parked look)
			elseif p.Name:find("Body_Paint", 1, true) and p.Size.Magnitude > 8 then
				car.paint = p.Color
			end
		end
	end
	local folder = Instance.new("Folder")
	folder.Name = "CarScreens"
	folder.Parent = car.skin or model -- (inside the skin: CarSkin switches off every picture outside it, the mirrors stayed blank)
	car.folder = folder
	for _, r in row.panels or {} do
		-- (a painted dial of the model stays until its picture is uploaded, or while client/OwnDials draws it)
		local face = r.kind == "needle" or r.kind == "dial" or r.kind == "knob" or r.kind == "round"
		local wait = (face and (PIC.dials == NONE or PIC.icons == NONE)) or (r.kind == "dome" and CarScreens.WAIT[id])
		if not wait and not (r.kind == "dial" and taken(id, r.at)) then
			panel(car, r)
		end
	end
	for side, r in row.mirrors or {} do
		mirror(car, side, r)
	end
	return car
end

local function readWorld()
	local h = if DayCycle and DayCycle.hour then DayCycle.hour() else 12
	C.hour = h
	C.hh, C.mm = floor(h) % 24, floor(h % 1 * 60)
	C.clock = ("%d:%02d"):format(C.hh, C.mm)
	C.night = if DayCycle and DayCycle.night then DayCycle.night(h) else 0
	C.rain = Weather and Weather.isRaining and Weather.isRaining() or false
	-- Yangon: warmest about two, coolest before the sun; rain takes a few degrees
	C.temp = floor(28.5 + 4.6 * cos((h - 14) / 12 * math.pi) - (if C.rain then 3 else 0) + 0.5)
	C.hello = if h >= 4 and h < 11 then "GOOD MORNING" elseif h >= 11 and h < 17 then "GOOD AFTERNOON" elseif h >= 17 and h < 21 then "GOOD EVENING" else "GOOD NIGHT DRIVE"
	C.date = os.date("%a %d %b"):upper()
	local station = if Audio and Audio.stationName then Audio.stationName() else "OFF"
	if station ~= C.station then
		C.station, C.idx, C.freq = station, 0, "--"
		if Radio then
			for i, s in Radio.Stations do
				if s.name == station then
					C.idx, C.freq = i, FREQ[i] or "--"
				end
			end
		end
		C.stationAt = os.clock()
	end
end

local WAYS = { "N", "NE", "E", "SE", "S", "SW", "W", "NW" }
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local function readCar(s: any, mph: number, dt: number)
	local cf = s.root.CFrame
	local look, p = cf.LookVector, cf.Position
	C.x, C.z = p.X, p.Z
	C.head = math.deg(math.atan2(look.X, -look.Z)) % 360
	C.dir = WAYS[floor(C.head / 45 + 0.5) % 8 + 1]
	C.kmh = mph * 1.609
	C.rpm, C.thr, C.steer = clamp(((s.rpm or 0) - 0.12) / 0.88, 0, 1), clamp(s.throttle or 0, 0, 1), clamp(s.steer or 0, -1, 1)
	C.gear = tostring(s.gear or "N")
	C.rev = C.gear:sub(1, 1) == "R"
	local now = os.clock()
	if s.vel then
		local v = s.vel
		if C.vel and dt > 0 then
			local a = cf:VectorToObjectSpace((v - C.vel) / dt) / (9.81 * STUDS)
			C.gx += (clamp(a.X, -2, 2) - C.gx) * math.min(1, dt * 6)
			C.gz += (clamp(a.Z, -2, 2) - C.gz) * math.min(1, dt * 6)
		end
		C.vel = v
	end
	local e = EngineSim and EngineSim.now
	if e and e.water then
		C.water, C.oil, C.oilp, C.boost, C.volt, C.fuel, C.load = e.water, e.oil, e.oilp, e.boost, e.volt, e.fuel, e.load
	else -- (without the engine module: plain, believable numbers)
		local on = s.engineOn == true
		C.water += ((if on then 90 else 34) - C.water) * dt * 0.02
		C.oil += ((if on then 96 + 14 * C.thr else 34) - C.oil) * dt * 0.012
		C.oilp += ((if on then 1.6 + 4.2 * C.rpm else 0) - C.oilp) * math.min(1, dt * 4)
		C.boost += ((if on then -0.65 + 1.6 * C.thr * clamp(C.rpm * 2, 0, 1) else 0) - C.boost) * math.min(1, dt * 4)
		C.volt += ((if on then 14.1 else 12.4) - C.volt) * math.min(1, dt)
	end
	C.power += (C.thr * C.rpm - C.power) * math.min(1, dt * 5)
	C.fan = if C.water > 60 then 3 else 2
	if C.temp > 30 then
		C.fan += 1
	end
	C.km = (C.km or 128.4) + C.kmh * dt / 3600
	-- how you drive decides the page
	if mph > 6 then
		C.moveT = (C.moveT or 0) + dt
		C.stillT = 0
	else
		C.stillT = (C.stillT or 0) + dt
		if C.stillT > 1 then
			C.moveT = 0
		end
	end
	if C.thr > 0.9 and C.rpm > 0.55 and mph > 25 then
		C.hardT = (C.hardT or 0) + dt
		if C.hardT > 1.6 then
			C.hardAt = now
		end
	else
		C.hardT = 0
	end
	-- the stopwatch on the dash runs from standing still
	if mph > 1 then
		if not C.stopRun then
			C.stopRun, C.stop = true, 0
		end
		C.stop += dt
	elseif C.stillT > 3 then
		C.stopRun, C.stop = false, 0
	end
end

local function screened(car: any): boolean -- (an old car's clock neither wakes up nor beeps)
	for _, S in car.panels do
		if S.kind == "screen" then
			return true
		end
	end
	return false
end

-- how near something stands behind the car: three rays at bumper height, only in reverse
local function readBehind(car: any, dt: number)
	C.nearT = (C.nearT or 0) - dt
	if C.nearT > 0 then
		return
	end
	C.nearT = 0.12
	rayParams.FilterDescendantsInstances = { car.model, game:GetService("Players").LocalPlayer.Character }
	local cf = car.root.CFrame
	local half = car.model:GetExtentsSize().Z / 2
	for i = 1, 3 do
		local from = cf * CFrame.new((i - 2) * 2.2, 0.2, half - 1.5)
		local hit = workspace:Raycast(from.Position, cf.LookVector * -(1.5 + 3 * STUDS), rayParams)
		C.near[i] = if hit then math.max(0, (hit.Distance - 1.5) / STUDS) else 9
	end
	local d = math.min(C.near[1], C.near[2], C.near[3])
	C.beepT = (C.beepT or 0) - 0.12
	if d < 1.8 and C.beepT <= 0 and screened(car) then
		C.beepT = 0.1 + d * 0.42
		sound("ParkBeep", 0.35, 1, car.root)
	end
end

local function levels(now: number)
	local m = if Audio and Audio.radioSound then Audio.radioSound() else nil
	local l = if m and m:IsA("Sound") and m.IsPlaying and C.idx > 0 then clamp(m.PlaybackLoudness / 420, 0, 1) else 0
	C.loud += (l - C.loud) * 0.5
	for i = 1, 16 do
		local w = 0.42 + 0.58 * abs(sin(now * (2.3 + i * 0.83) + i * 2.1))
		C.lv[i] = C.loud * w * (1 - 0.35 * abs(i - 6) / 10)
	end
end

local function choose(S: any, now: number): string
	if now - S.t0 < S.boot then
		return "boot"
	end
	local L = S.look
	if C.rev then
		S.revAt = now
	end
	if now - S.revAt < 1.3 then
		return "park"
	end
	if C.stationAt and now - C.stationAt < 4.5 and C.stationAt > S.t0 + 2.2 then
		return "list"
	end
	if L.gauge and C.hardAt and now - C.hardAt < 7 then
		return "gauges"
	end
	if L.home == "deck" or L.home == "tube" or L.home == "lounge" then
		return "home" -- (their first page is the map)
	end
	if (C.moveT or 0) > 5 and not L.nomap then
		return if L.drive == "gauges" then "gauges" else "map"
	end
	if (C.stillT or 0) > 10 or S.cur == "boot" or S.cur == "park" or S.cur == "list" then
		return "home"
	end
	return S.cur
end

local function run(list: any)
	for _, b in list do
		local v = b.get()
		if v ~= b.last then
			b.last = v
			b.set(v)
		end
	end
end

local function visible(car: any, on: boolean)
	if car.shown == on then
		return
	end
	car.shown = on
	for _, S in car.panels do
		S.gui.Enabled = on
		if S.glow and not on then
			S.glow.Enabled = false
		end
	end
	for _, p in car.old do
		p.LocalTransparencyModifier = if on then 1 else 0
	end
end

local function refresh(car: any, s: any, mph: number, dt: number, inside: boolean)
	local now = os.clock()
	readCar(s, mph, dt)
	C.sec = now
	levels(now)
	if C.rev and inside then
		readBehind(car, dt)
	end
	local day = 1 - C.night
	local bright = floor((0.84 + 0.2 * day) * 50) / 50
	for _, S in car.panels do
		if S.kind == "screen" then
			turn(S, choose(S, now))
		end
		if S.veil then
			local a = clamp((now - S.t0) / 0.35, 0, 1)
			if S.kind == "screen" and S.cur ~= "boot" then
				a = clamp((now - S.turned) / 0.22, 0, 1)
			end
			a = floor(a * 10 + 0.5) / 10
			if S.veilA ~= a then
				S.veilA = a
				S.veil.BackgroundTransparency = a
				S.veil.Visible = a < 1
			end
		end
		if S.bright ~= bright then
			S.bright = bright
			S.gui.Brightness = if S.look.lcd or S.look.painted then 0.55 + 0.45 * day else bright
			if S.shine then
				S.shine.BackgroundTransparency = 0.72 * C.night
			end
		end
		if S.glow then
			local lit = inside and C.night > 0.4 and S.cur ~= "boot"
			if S.glow.Enabled ~= lit then
				S.glow.Enabled = lit
			end
		end
		run(S.pages[S.cur].b)
	end
end

local function step(dt: number, s: any, mph: number, inside: boolean)
	local now = os.clock()
	local model = s.model
	if cur and (cur.model ~= model or (cur.skin and cur.skin.Parent ~= model) or (cur.folder and not cur.folder.Parent)) then
		clean()
	end
	if not cur then
		if not (model:GetAttribute("SteerMount") and model:FindFirstChild("Skin") and model.PrimaryPart) then
			return -- (the body is still being put on)
		end
		if not loaded then
			load()
		end
		readWorld()
		C.stationAt, C.vel, C.hardAt = nil, nil, nil
		local ok, car = pcall(build, model)
		if not ok then
			warn("CarScreens", car)
			local half = model:FindFirstChild("CarScreens", true)
			if half then
				half:Destroy()
			end
			car = { model = model, panels = {}, mirrors = {}, old = {}, flanks = {} }
		end
		cur = car
		if screened(car) then
			sound("ScreenWake", 0.25, 1, car.root)
		end
		-- the watch that takes everything away when the driver gets out
		task.spawn(function()
			while cur == car do
				task.wait(0.3)
				if cur == car and os.clock() - car.last > 0.6 then
					clean()
				end
			end
		end)
	end
	local car = cur
	car.last = now
	if #car.panels == 0 and #car.mirrors == 0 then
		return
	end
	local low = LowEnd and LowEnd.on == true
	car.slow += dt
	if car.slow > 1 or not car.first then
		car.first = true
		car.slow = 0
		readWorld()
	end
	local near = inside
	if not near then
		local cam = workspace.CurrentCamera
		near = cam ~= nil and (cam.CFrame.Position - car.root.Position).Magnitude < NEAR
	end
	visible(car, near)
	-- mirrors: the right photo, a little to the side in a bend
	local bend = if near and not low then floor(clamp(C.steer * math.min(mph / 40, 1), -1, 1) * 9 + 0.5) * 2 else 0
	setPhoto(car, street(), bend)
	if not near then
		return
	end
	car.t += dt
	car.lampT += dt
	if car.t >= 1 / (if low then HZ_LOW else HZ) then
		refresh(car, s, mph, car.t, inside)
		car.t = 0
	end
	C.dt = dt
	for _, k in KEYS do
		ease(k, SHARE[k](), dt, 6)
	end
	for _, S in car.panels do -- needles and the wake-up: every frame
		local P = S.pages[S.cur]
		if P and #P.fast > 0 then
			run(P.fast)
		end
	end
	if inside and car.lampT >= (if low then 0.2 else 0.1) then
		car.lampT = 0
		for _, M in car.mirrors do
			if M.lamps then
				lamps(car, M)
			end
		end
	end
end

--[[ Once a frame from Driving/Render. s = Driving's state of the car (model, root, gear, steer, throttle, rpm, vel,
	engineOn), inside = the camera sits in the driver's seat. An error is said once and never stops the frame ]]
local said = false
function CarScreens.update(dt: number, s: any, mph: number, inside: boolean)
	local ok, err = pcall(step, dt, s, mph, inside)
	if not ok and not said then
		said = true
		warn("CarScreens", err)
	end
end

-- for the offline test and pictures (tools/moves/screens_test.py)
CarScreens.test = { panel = panel, mirror = mirror, page = page, turn = turn, run = run, HOME = HOME, SMALL = SMALL, PAGE = PAGE, build = build, setPhoto = setPhoto, lamps = lamps, current = function()
	return cur
end }

return CarScreens
