--[[
	HandGames (26 Dec 2026): what your hands do in a robbery, another thing in every place (rules and numbers:
	shared/HandData.lua; server/Rob.lua decides). The camera goes close to the real thing, everything you do has a sound,
	a movement and, on phones and pads that can, a tick in the hand.
	  catch  ATM: tap the flying notes, not the red pack
	  dial   vault: turn the wheel with your thumb (mouse, mouse wheel, right stick), let go while its lamp is green
	  grab   cash cart, broken case: tap fast (E, X), stop while the camera looks
	  cut    glass case: along the line with your finger (mouse, right stick)
	Red X, B or walking away = leave, what is in the bag stays in it. Pictures: tools/guns/hands (our own renders, one sheet).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local H = require(Shared:WaitForChild("HandData"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local RobCards = require(script.Parent:WaitForChild("RobCards"))

local HandGames = {}

local player = Players.LocalPlayer
local touch = UI.isTouch
local new = Pack.new
local rgb = Color3.fromRGB
local AMBER, GREEN, RED, COLD = rgb(255, 178, 60), rgb(96, 255, 140), rgb(255, 62, 50), rgb(170, 232, 255)

-- phones are drawn at 390 high, PC at 900
local function q(pc: number, ph: number): number
	return if touch then ph else pc
end

---------------------------------------------------------------------
-- pictures, sounds, the tick in the hand
---------------------------------------------------------------------
local SHEET = "rbxassetid://126634726856594" -- hands_sheet.png
local CELL = {
	ring = { 0, 0, 448, 448 },
	wheel = { 448, 0, 448, 448 },
	cutter = { 896, 0, 128, 410 },
	note1 = { 0, 448, 256, 160 },
	note2 = { 256, 448, 256, 160 },
	dye = { 512, 448, 256, 160 },
	bundle = { 768, 448, 256, 160 },
	bag = { 0, 608, 288, 240 },
	cctv = { 288, 608, 288, 264 },
	gem = { 576, 608, 224, 224 },
	crack = { 800, 608, 224, 224 },
}
local MID = Vector2.new(0.5, 0.5)
local function pic(name: string, wide: number, props: any): any
	local c = CELL[name]
	local img = new("ImageLabel", { Name = name, BackgroundTransparency = 1, Image = SHEET, ImageRectOffset = Vector2.new(c[1] + 2, c[2] + 2), ImageRectSize = Vector2.new(c[3] - 4, c[4] - 4), AnchorPoint = MID, Size = UDim2.fromOffset(wide, wide * c[4] / c[3]) })
	for k, v in props do
		img[k] = v
	end
	return img
end
local function glow(w: number, h: number, color: Color3, props: any): any
	local img = new("ImageLabel", { Name = "Glow", BackgroundTransparency = 1, Image = Pack.IDS.soft, ImageColor3 = color, AnchorPoint = MID, Size = UDim2.fromOffset(w, h) })
	for k, v in props do
		img[k] = v
	end
	return img
end

-- (the same three Sounds again and again: a wheel ticks twenty times a second)
local voices: { [string]: { s: { Sound }, i: number } } = {}
local function hit(key: string, volume: number, speed: number?): Sound
	local v = voices[key]
	if not v then
		v = { s = {}, i = 0 }
		for i = 1, 3 do
			local s = Instance.new("Sound")
			s.Name, s.SoundId = key, Config.Sounds[key]
			s.Parent = SoundService
			v.s[i] = s
		end
		voices[key] = v
	end
	v.i = v.i % 3 + 1
	local s = v.s[v.i]
	s.Volume, s.PlaybackSpeed = volume, speed or 1
	s:Play()
	return s
end

local haptic: { [string]: any } = {}
local function buzz(kind: string)
	pcall(function()
		local e = haptic[kind]
		if not e then
			e = Instance.new("HapticEffect" :: any)
			e.Type = (Enum :: any).HapticEffectType[kind]
			e.Parent = workspace
			haptic[kind] = e
		end
		e:Play()
	end)
end

---------------------------------------------------------------------
type Game = {
	build: (any) -> (),
	step: (any) -> (), -- a new one in `g.p`
	frame: (any, number, number) -> (), -- g, dt, seconds since its start
	down: ((any, Vector2) -> ())?, -- a finger or the mouse: px from the middle of the field, drawing px
	up: ((any) -> ())?,
	key: ((any) -> ())?, -- E, X
	stick: ((any, number?) -> ())?, -- right stick: degrees clockwise from the top (nil: let go)
	wheel: ((any, number) -> ())?,
}
local GAMES: { [string]: Game } = {}
local g: any = nil -- the open one

local function now(): number
	return workspace:GetServerTimeNow()
end

-- to the server; answer(what it said)
local function ask(a: any, answer: ((any) -> ())?)
	local mine, k = g, g.k
	a.t = a.t or now()
	task.spawn(function()
		local ok, said = pcall(function()
			return mine.call:InvokeServer("hand", a)
		end)
		if answer and g == mine and g.k == k then
			answer(if ok then said else nil)
		end
	end)
end

local function shake(k: number)
	if g and not GuiService.ReducedMotionEnabled then
		g.shake = math.max(g.shake, k)
	end
end

local function flash(color: Color3)
	g.wash.BackgroundColor3 = color
	g.wash.BackgroundTransparency = 0.55
	TweenService:Create(g.wash, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
end

local function say(words: string, color: Color3?, stay: number?)
	local t = g.title
	if t.Text ~= words then
		t.Text = words
		Pack.hop(t)
	end
	t.TextColor3 = color or Pack.WHITE
	t.Visible = words ~= ""
	g.quiet = os.clock() + (stay or 3)
end

-- a mistake: everybody hears it
local function oops()
	flash(RED)
	shake(1)
	buzz("GameplayExplosion")
end

-- a picture goes into the bag
local function fly(img: any, spin: number)
	local bag = g.bag
	local goal = bag.Position
	TweenService:Create(img, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(goal.X.Scale, goal.X.Offset, goal.Y.Scale, goal.Y.Offset - q(70, 38)), Size = UDim2.fromOffset(img.Size.X.Offset * 0.45, img.Size.Y.Offset * 0.45), Rotation = img.Rotation + spin }):Play()
	task.delay(0.24, function()
		img:Destroy()
		if bag.Parent then
			Pack.hop(bag, 1.16)
		end
	end)
end
local function putBag(side: number?)
	g.bag = pic("bag", q(230, 118), { Position = UDim2.new(0.5, side or 0, 1, -q(80, 42)), ZIndex = 8, Parent = g.stage })
end

-- the steps of a longer one
local function putSteps(n: number)
	g.steps = {}
	local w, gap = q(76, 44), q(10, 6)
	for i = 1, n do
		local _, fill = Pack.bar({ Accent = "green", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, (i - (n + 1) / 2) * (w + gap), 0, q(64, 34)), Size = UDim2.fromOffset(w, q(12, 7)), ZIndex = 6, Parent = g.stage })
		g.steps[i] = fill
	end
end
local function showSteps(done: number)
	for i, fill in g.steps do
		fill.Size = UDim2.fromScale(if i <= done then 1 else 0, 1)
	end
end

---------------------------------------------------------------------
-- the ATM
---------------------------------------------------------------------
GAMES.catch = {
	build = function(me)
		putBag()
		me.count = Pack.text("", q(54, 28), q(9, 5), { TextColor3 = Pack.MONEY, AnchorPoint = MID, Position = UDim2.new(0.5, q(180, 92), 1, -q(80, 42)), Size = UDim2.fromOffset(q(200, 110), q(70, 40)), ZIndex = 9, Parent = me.stage })
		say("GRAB THE NOTES, NOT THE RED ONES")
	end,
	step = function(me)
		me.notes, me.gone, me.combo = {}, {}, 0
	end,
	frame = function(me, _dt, t)
		for i, n in me.p.notes do
			local age = t - n.t
			if age >= 0 and not me.gone[i] then
				local img = me.notes[i]
				if age > n.life then
					me.gone[i] = true
					if img then
						img:Destroy()
					end
					if not n.red then
						me.combo = 0
						me.count.Text = ""
					end
					continue
				end
				if not img then
					img = pic(if n.red then "dye" elseif i % 2 == 0 then "note1" else "note2", q(230, 118), { ZIndex = if n.red then 4 else 5, Parent = me.stage })
					me.notes[i] = img
					hit("HandTick", 0.25, if n.red then 0.6 else 1.4)
				end
				local x, y = H.noteAt(n, age)
				local k = math.min(1, 0.35 + age * 4)
				local w = q(230, 118) * k
				img.Size = UDim2.fromOffset(w, w * 0.625)
				img.Position = UDim2.fromScale(x, 1 - y)
				img.Rotation = math.sin(age * 4 + i) * 22 + n.vx * 90 * age
			end
		end
	end,
	take = function(me, i: number)
		local n, img = me.p.notes[i], me.notes[i]
		me.gone[i] = true
		ask({ i = i })
		if n.red then
			me.combo = 0
			me.count.Text = ""
			hit("HandCrack", 0.35, 0.6)
			oops()
			say("NOT THE RED ONES", RED)
			TweenService:Create(img, TweenInfo.new(0.35), { Size = UDim2.fromOffset(q(420, 220), q(262, 138)), ImageTransparency = 1 }):Play()
			task.delay(0.35, img.Destroy, img)
			return
		end
		me.combo += 1
		me.count.Text = "x" .. me.combo
		Pack.hop(me.count, 1.35)
		hit("HandSnap", 0.8, 0.95 + math.min(me.combo, 12) * 0.05)
		buzz("UIClick")
		shake(0.12)
		fly(img, 160)
	end,
	down = function(me, at)
		-- the nearest one under the finger (a red one only when he really is on it)
		local best, bestD = nil, 1
		for i, n in me.p.notes do
			local img = me.notes[i]
			if img and not me.gone[i] then
				local x, y = H.noteAt(n, now() - me.t0 - n.t)
				local d = (Vector2.new((x - 0.5) * me.w, (0.5 - y) * me.h) - at).Magnitude / (if n.red then q(80, 44) else q(130, 76))
				if d < bestD then
					best, bestD = i, d
				end
			end
		end
		if best then
			me.game.take(me, best)
		end
	end,
	key = function(me) -- the oldest one in the air: let a red one pass
		for i in me.p.notes do
			if me.notes[i] and not me.gone[i] then
				me.game.take(me, i)
				return
			end
		end
	end,
} :: any

---------------------------------------------------------------------
-- the vault
---------------------------------------------------------------------
local function wrap(a: number): number
	return (a + 180) % 360 - 180
end
local function around(at: Vector2): number -- degrees clockwise from the top
	return math.deg(math.atan2(at.X, -at.Y))
end

local function turn(me: any, d: number)
	if me.solved then
		return
	end
	local before = me.turned
	me.turned = math.clamp(before + d * me.p.dir, 0, 355)
	me.moved += math.abs(me.turned - before)
	local far = math.abs(me.turned - me.p.turn)
	if math.floor(before / 12) ~= math.floor(me.turned / 12) and os.clock() - me.ticked > 0.045 then
		me.ticked = os.clock()
		local near = 1 - math.clamp(far / H.Warm, 0, 1)
		hit("HandTick", 0.3 + 0.6 * near, 0.9 + 0.5 * near)
		if near > 0 then
			buzz("UIHover")
		end
	end
end
local function letGo(me: any)
	me.held = nil
	if me.solved or me.turned < 5 then
		return
	end
	if math.abs(me.turned - me.p.turn) <= me.p.half then
		me.solved = true
		hit("HandClunk", 1, 0.9 + me.k * 0.06)
		buzz("GameplayCollision")
		shake(0.7)
		flash(GREEN)
		showSteps(me.k)
		say("")
		ask({ turned = me.turned }, function(said)
			if said ~= "good" then -- (it didn't count: once more)
				me.solved = false
				showSteps(me.k - 1)
			end
		end)
	else
		me.back = true -- (it runs back until he holds it again)
		hit("HandThud", 0.6, 0.8)
		say("LET GO WHEN IT IS GREEN", AMBER)
		ask({ turned = me.turned }) -- (the server hears that he is still at it)
	end
end
local function hold(me: any, angle: number)
	if me.held and now() >= me.t0 then -- (the server's clock starts then)
		turn(me, wrap(angle - me.held))
	end
	me.held, me.back = angle, false
end

GAMES.dial = {
	build = function(me)
		local size = q(620, 316)
		local y = q(24, 12)
		me.halo = glow(size * 1.45, size * 1.45, AMBER, { ImageTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, y), ZIndex = 1, Parent = me.stage })
		me.ring = pic("ring", size, { Position = UDim2.new(0.5, 0, 0.5, y), ZIndex = 2, Parent = me.stage })
		me.wheel = pic("wheel", size * 2 / 3, { Position = UDim2.new(0.5, 0, 0.5, y), ZIndex = 3, Parent = me.stage })
		me.lamp = glow(q(120, 62), q(120, 62), AMBER, { ImageTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, y - size * 0.4), ZIndex = 5, Parent = me.stage })
		me.off = Vector2.new(0, y)
		me.arrows = {}
		for i = 1, 3 do
			me.arrows[i] = Pack.icon("right", q(54, 28), { AnchorPoint = MID, ZIndex = 5, Parent = me.stage })
		end
		me.size, me.at = size, 0
		putSteps(me.n)
	end,
	step = function(me)
		me.turned, me.moved, me.speed, me.noise, me.ticked = 0, 0, 0, 0, 0
		me.held, me.back, me.solved, me.rolled = nil, false, false, nil
		showSteps(me.k - 1)
		say(if me.k == 1 then "TURN SLOWLY, LET GO ON GREEN" elseif me.p.dir > 0 then "NOW RIGHT" else "NOW LEFT")
		for i, a in me.arrows do
			local deg = me.p.dir * (18 + i * 16)
			local r = me.size * 0.5 + q(34, 17)
			a.Position = UDim2.new(0.5, math.sin(math.rad(deg)) * r, 0.5, me.off.Y - math.cos(math.rad(deg)) * r)
			a.Rotation = deg + (if me.p.dir > 0 then 0 else 180)
		end
		me.at = me.wheel.Rotation
	end,
	frame = function(me, dt, t)
		-- how fast he turns it: too fast is heard
		me.speed += (me.moved / math.max(dt, 1 / 240) - me.speed) * (1 - math.exp(-dt * 10))
		me.moved = 0
		if me.back then
			local before = me.turned
			me.turned = math.max(0, me.turned - dt * 170)
			me.back = me.turned > 0
			if math.floor(before / 15) ~= math.floor(me.turned / 15) then
				hit("HandTick", 0.2, 0.8)
			end
			me.speed = 0
		end
		if me.rolled and os.clock() - me.rolled > 0.5 then -- (the mouse wheel stands still = he let go)
			me.rolled = nil
			letGo(me)
		end
		if me.speed > H.Fast and not me.solved then
			me.noise = math.min(1, me.noise + dt * (0.7 + (me.speed / H.Fast - 1) * 2))
			if me.noise >= 1 then
				me.noise, me.held, me.back, me.speed = 0, nil, true, 0
				hit("HandClunk", 0.9, 1.5)
				oops()
				say("TOO FAST", RED)
				ask({ loud = true })
			end
		else
			me.noise = math.max(0, me.noise - dt * 1.2)
		end
		me.wheel.Rotation = me.at + me.turned * me.p.dir
		local far = math.abs(me.turned - me.p.turn)
		local green = me.solved or far <= me.p.half
		local warm = 1 - math.clamp((far - me.p.half) / H.Warm, 0, 1)
		local color = if me.noise > 0.15 then RED elseif green then GREEN else AMBER
		local k = if me.noise > 0.15 then me.noise elseif green then 1 else warm * 0.55
		me.lamp.ImageColor3, me.halo.ImageColor3 = color, color
		me.lamp.ImageTransparency, me.halo.ImageTransparency = 1 - math.min(1, k * 1.3), 1 - k * 0.6
		if green and not me.wasGreen and me.held then
			buzz("UINotification")
			Pack.hop(me.lamp, 1.5)
		end
		me.wasGreen = green
		local jit = me.noise * q(8, 4)
		me.ring.Position = UDim2.new(0.5, math.random() * jit, 0.5, me.off.Y + math.random() * jit)
		for i, a in me.arrows do
			a.Visible = me.turned < 40 and not me.solved
			a.ImageTransparency = 0.15 + 0.7 * ((t * 1.6 - i / 3) % 1)
		end
	end,
	down = function(me, at)
		if (at - me.off).Magnitude < q(60, 30) then -- (across the hub: the angle means nothing there)
			me.held = nil
			return
		end
		hold(me, around(at - me.off))
	end,
	up = letGo,
	stick = function(me, angle)
		if angle then
			hold(me, angle)
		elseif me.held then
			letGo(me)
		end
	end,
	wheel = function(me, z)
		if now() < me.t0 then
			return
		end
		me.rolled, me.back = os.clock(), false
		turn(me, z * 8)
	end,
}

---------------------------------------------------------------------
-- the cash cart, and the stones behind broken glass
---------------------------------------------------------------------
local ROWS = { 6, 5, 4, 3 }
GAMES.grab = {
	build = function(me)
		me.calm = #me.p.looks == 0
		me.pile, me.taps, me.batch, me.fresh, me.sent, me.seen = {}, 0, {}, 0, 0, {}
		putBag()
		local w = if me.calm then q(130, 66) else q(210, 92)
		local list = {}
		for row, n in ROWS do
			for i = 1, n do
				table.insert(list, { x = (i - (n + 1) / 2) * w * 0.82 + (row % 2) * q(8, 4), y = -(row - 1) * w * (if me.calm then 0.62 else 0.36), row = row })
			end
		end
		for i = 1, math.min(me.p.taps, #list) do
			local at = list[i]
			me.pile[i] = pic(if me.calm then "gem" else "bundle", w, { Position = UDim2.new(0.5, at.x, 0.62, at.y), Rotation = math.random(-7, 7), ZIndex = 2 + at.row, Parent = me.stage })
		end
		local bar, fill = Pack.bar({ Accent = "green", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -q(150, 86)), Size = UDim2.fromOffset(q(420, 210), q(18, 10)), ZIndex = 9, Parent = me.stage })
		me.fill = fill
		bar.Visible = not me.calm
		if not me.calm then
			me.eye = pic("cctv", q(230, 112), { Position = UDim2.new(0.5, q(300, 130), 0, q(170, 84)), Rotation = -16, ZIndex = 6, Parent = me.stage })
			me.lamp = glow(q(300, 156), q(300, 156), GREEN, { ImageTransparency = 0.7, Position = me.eye.Position, ZIndex = 5, Parent = me.stage })
		end
		say(if me.calm then "CLICK FAST" else "CLICK FAST, STOP WHEN IT LOOKS") -- (a phone reads TAP: Strings, .touch)
	end,
	step = function() end,
	frame = function(me, _dt, t)
		if #me.batch > 0 and t - me.sent > 0.2 then
			me.sent = t
			local n = me.fresh
			ask({ taps = me.batch }, function(said)
				if not said then -- (lost on the way: they don't count)
					me.taps -= n
					me.fill.Size = UDim2.fromScale(me.taps / me.p.taps, 1)
				end
			end)
			me.batch, me.fresh = {}, 0
		end
		if me.calm then
			return
		end
		local state = H.camera(me.p, t)
		if state ~= me.state then
			me.state = state
			if state == "warn" then
				hit("HandBeep", 0.7)
			elseif state == "red" then
				hit("HandBeep", 0.8, 0.7)
				say("STOP", RED, 9)
				Pack.hop(me.eye, 1.3)
			else
				say("GO", GREEN, 0.6)
			end
		end
		local color = if state == "red" then RED elseif state == "warn" then AMBER else GREEN
		me.lamp.ImageColor3 = color
		me.lamp.ImageTransparency = if state == "red" then 0.1 elseif state == "warn" then (if t * 9 % 1 < 0.5 then 0.2 else 0.75) else 0.72
		me.eye.Rotation = if state == "red" then 0 else -18 + math.sin(t * 2) * 7
		me.dim.BackgroundColor3 = if state == "red" then rgb(70, 0, 0) else Pack.INK
	end,
	down = function(me, _at)
		local t = now() - me.t0
		if t < 0 or me.taps >= me.p.taps or t - (me.last or 0) < H.Quickest + 0.005 then
			return
		end
		me.last = t
		table.insert(me.batch, t)
		local look = H.seen(me.p, t)
		if look then
			if not me.seen[look] then
				me.seen[look] = true
				oops()
				hit("HandCrack", 0.3, 0.6)
				say("IT SAW YOU", RED, 9)
			end
			return
		end
		me.taps += 1
		me.fresh += 1
		me.fill.Size = UDim2.fromScale(me.taps / me.p.taps, 1)
		-- (the pile is a drawing: it gets lower only for the last eighteen)
		local top = me.pile[#me.pile]
		if top and me.p.taps - me.taps < #me.pile then
			me.pile[#me.pile] = nil
			fly(top, math.random(-200, 200))
		elseif top then
			local img = top:Clone()
			img.Parent = me.stage
			fly(img, math.random(-200, 200))
		end
		hit("HandThud", 0.75, 0.9 + me.taps % H.Taps * 0.06)
		if me.calm then
			hit("HandTick", 0.4, 1.5 + me.taps % 3 * 0.15)
		end
		buzz("UIClick")
		shake(0.16)
	end,
	key = function(me)
		me.game.down(me, Vector2.zero)
	end,
} :: any

---------------------------------------------------------------------
-- the glass
---------------------------------------------------------------------
local DASHES = 48
local function lineAt(me: any, a: number, r: number): Vector2 -- (from the middle of the field)
	local s = math.rad(me.p.from + me.p.dir * a)
	return me.off + Vector2.new(math.sin(s), -math.cos(s)) * r * me.R
end
local function put(img: any, at: Vector2)
	img.Position = UDim2.new(0.5, at.X, 0.5, at.Y)
end
local function slip(me: any)
	me.cutting, me.point = false, nil
	if os.clock() - (me.slipped or 0) < 0.7 then
		return
	end
	me.slipped = os.clock()
	local c = pic("crack", q(230, 118), { Rotation = math.random(0, 359), ZIndex = 5, Parent = me.stage })
	put(c, lineAt(me, me.a, H.radius(me.p, me.a)))
	Pack.hop(c, 0.3)
	table.insert(me.cracks, c)
	hit("HandCrack", 0.9, 0.95 + math.random() * 0.1)
	oops()
	say("STAY ON THE LINE", RED)
	ask({ loud = true })
end

GAMES.cut = {
	build = function(me)
		putBag(q(400, 178)) -- (beside the line)
		me.R, me.off = if me.n > 1 then q(262, 124) else q(290, 136), Vector2.new(0, if me.n > 1 then q(44, 22) else q(20, 10))
		me.gem = pic("gem", q(250, 122), { Position = UDim2.new(0.5, 0, 0.5, me.off.Y), ZIndex = 1, Parent = me.stage })
		me.pane = glow(me.R * 3, me.R * 3, COLD, { ImageTransparency = 0.82, Position = me.gem.Position, ZIndex = 2, Parent = me.stage })
		me.wide, me.thin = {}, {}
		for i = 1, DASHES do
			me.wide[i] = glow(1, 1, AMBER, { ZIndex = 3, Parent = me.stage })
			me.thin[i] = glow(1, 1, Pack.WHITE, { ZIndex = 4, Parent = me.stage })
		end
		me.spot = glow(q(120, 62), q(120, 62), GREEN, { ZIndex = 5, Parent = me.stage })
		me.pen = pic("cutter", q(84, 42), { Rotation = 32, ZIndex = 7, Parent = me.stage })
		me.sparks = {}
		for i = 1, 6 do
			me.sparks[i] = { img = glow(q(26, 13), q(26, 13), rgb(255, 214, 130), { ImageTransparency = 1, ZIndex = 6, Parent = me.stage }), at = Vector2.zero, v = Vector2.zero, t = 9 }
		end
		me.cracks = {}
		local s = Instance.new("Sound")
		s.SoundId, s.Looped, s.Volume = Config.Sounds.HandCut, true, 0
		s.Parent = SoundService
		me.sound = s
		if me.n > 1 then
			putSteps(me.n)
		end
	end,
	step = function(me)
		me.a, me.path, me.saved, me.cutting, me.point, me.asked = 0, {}, -9, false, nil, false
		me.vol = 0
		me.gem.Visible = true
		for _, c in me.cracks do
			c:Destroy()
		end
		table.clear(me.cracks)
		local each = 360 / DASHES
		local long = me.R * math.rad(each)
		for i = 1, DASHES do
			local a = (i - 0.5) * each
			local p0, p1 = lineAt(me, a - 1, H.radius(me.p, a - 1)), lineAt(me, a + 1, H.radius(me.p, a + 1))
			local d = p1 - p0
			for _, img in { me.wide[i], me.thin[i] } do
				img.Rotation = math.deg(math.atan2(d.Y, d.X))
				put(img, (p0 + p1) / 2)
			end
			me.wide[i].Size = UDim2.fromOffset(long * 2.6, me.p.half * me.R * 3.2)
			me.thin[i].Size = UDim2.fromOffset(long * 1.6, q(28, 14))
		end
		if me.n > 1 then
			showSteps(me.k - 1)
		end
		say(if me.k == 1 then "FOLLOW THE LINE" else "ONE MORE")
	end,
	frame = function(me, dt, t)
		local p = me.p
		local fast = 0
		if me.point and t >= 0 and not me.asked then
			local d = me.point - me.off
			local r = d.Magnitude / me.R
			local delta = wrap((around(d) - p.from) * p.dir - me.a)
			if not me.cutting then
				me.cutting = math.abs(delta) < 24 and H.onLine(p, me.a, r - H.radius(p, me.a + delta) + H.radius(p, me.a))
			elseif delta > 70 or delta < -50 then
				me.cutting = false -- (his finger jumped across)
			end
			if me.cutting then
				local off = r - H.radius(p, me.a + delta)
				if math.abs(off) > p.half then
					slip(me)
				elseif delta > 0 then
					local go = math.min(delta, 380 * dt, 20)
					me.a += go
					fast = go / dt
					if me.a - me.saved >= 4 or me.a >= 354 then
						me.saved = me.a
						for _, v in { me.a, H.radius(p, me.a) + off, now() - me.t0 } do
							table.insert(me.path, v)
						end
					end
					if me.a >= 354 then
						me.asked, me.cutting = true, false
						hit("HandPop", 0.9, 0.95 + me.k * 0.08)
						buzz("GameplayCollision")
						shake(0.5)
						flash(COLD)
						say("")
						if me.n > 1 then
							showSteps(me.k)
						end
						if me.k == me.n then
							fly(me.gem, 180)
							me.gem = pic("gem", q(250, 122), { Position = me.gem.Position, ZIndex = 1, Visible = false, Parent = me.stage })
						end
						ask({ path = me.path }, function(said)
							if said ~= "good" then -- (it didn't count: once more round)
								me.a, me.path, me.saved, me.asked = 0, {}, -9, false
								me.gem.Visible = true
							end
						end)
					end
				end
			end
		end
		local each = 360 / DASHES
		for i = 1, DASHES do
			local done = me.asked or i * each <= me.a + each * 0.5
			me.thin[i].ImageColor3 = if done then COLD else Pack.WHITE
			me.thin[i].ImageTransparency = if done then 0 else 0.25
			me.wide[i].ImageTransparency = if done then 1 else 0.62
		end
		local tip = lineAt(me, me.a, H.radius(p, me.a))
		put(me.spot, tip)
		me.spot.Visible = not me.cutting and not me.asked
		me.spot.ImageTransparency = 0.15 + 0.3 * math.sin(t * 9)
		-- the cutter's tip is where he cuts
		local half = me.pen.Size.Y.Offset * 0.47
		local lean = math.rad(me.pen.Rotation)
		put(me.pen, tip + Vector2.new(math.sin(lean), -math.cos(lean)) * half)
		me.pen.Visible = not me.asked
		me.vol += (math.min(1, fast / 120) - me.vol) * (1 - math.exp(-dt * 14))
		me.sound.Volume = me.vol * 0.55
		me.sound.PlaybackSpeed = 0.85 + 0.35 * me.vol
		if me.vol > 0.02 and not me.sound.IsPlaying then
			me.sound:Play()
		elseif me.vol <= 0.02 and me.sound.IsPlaying then
			me.sound:Stop()
		end
		if fast > 0 and os.clock() - (me.felt or 0) > 0.09 then
			me.felt = os.clock()
			buzz("UIHover")
		end
		for _, s in me.sparks do
			s.t += dt
			if s.t > 0.28 and fast > 0 and math.random() < 0.5 then
				local a = math.random() * math.pi * 2
				s.at, s.v, s.t = tip, Vector2.new(math.cos(a), math.sin(a) - 0.4) * q(520, 260), 0
			end
			s.at += s.v * dt
			put(s.img, s.at)
			s.img.ImageTransparency = math.min(1, s.t / 0.28)
		end
	end,
	down = function(me, at)
		me.point = at
	end,
	up = function(me)
		me.point, me.cutting = nil, false
		if not me.asked then
			ask({ path = {} }) -- (still at it)
		end
	end,
	stick = function(me, angle)
		if angle then
			local a = me.a + wrap((angle - me.p.from) * me.p.dir - me.a)
			-- (a stick has no distance: turned too fast it slips)
			local wild = wrap(a - (me.lastStick or a)) > 24
			me.lastStick = a
			me.point = lineAt(me, a, H.radius(me.p, a) + (if wild and me.cutting then 0.5 else 0))
		else
			me.point, me.cutting, me.lastStick = nil, false, nil
		end
	end,
}

---------------------------------------------------------------------
-- open and close
---------------------------------------------------------------------
-- how far away the camera stands, how high, and what it looks at (studs over the thing's middle)
local EYE = {
	atm = { 6.5, 1.6, 0.6 },
	vault = { 17, 0.5, 0 },
	cart = { 6.5, 5, 0.4 },
	scoop = { 4.6, 3.6, 0 },
	case = { 4.6, 3.6, 0 },
	dome = { 6, 4.2, 0 },
}
local BIND = "HandGame"

-- only the robbery is on the screen: the tiles, the map and the job's bar go, the stars and the bag's clock move to the left
local function clearScreen(me: any)
	local hud = UI.screen():FindFirstChild("HUD", true)
	if hud and (hud :: any).Visible then
		me.hud = true
		UI.showHud(false)
	end
	local pills = player.PlayerGui:FindFirstChild("Pills", true)
	if pills and pills.Visible then
		me.pills = pills
		pills.Visible = false
	end
	local pad = player.PlayerGui:FindFirstChild("TouchGui")
	if pad then
		pad.Enabled = false
	end
	for _, name in { "PoliceHUD", "BankHUD" } do
		local gui = player.PlayerGui:FindFirstChild(name)
		local top = gui and gui:FindFirstChild("Top", true)
		local s = top and top:FindFirstChildOfClass("UIScale")
		if top and s then
			local tile = top:FindFirstChild("Loot")
			table.insert(me.moved, { o = top, s = s, scale = s.Scale, pos = top.Position, anchor = top.AnchorPoint })
			s.Scale *= if touch then 0.72 else 0.78
			top.AnchorPoint = Vector2.zero
			top.Position = UDim2.fromOffset(12 - (30 + (if tile then tile.Position.X.Offset else 0)) * s.Scale, 0)
		end
	end
end
local function putBack(me: any)
	for _, m in me.moved do
		m.s.Scale, m.o.Position, m.o.AnchorPoint = m.scale, m.pos, m.anchor
	end
	-- (a menu that opened over it wants them hidden still)
	task.spawn(function()
		while RobCards.covered() do
			task.wait(0.2)
		end
		if g then -- (the next one is open already: it gives them back)
			g.hud, g.pills = g.hud or me.hud, g.pills or me.pills
			return
		end
		local pad = player.PlayerGui:FindFirstChild("TouchGui")
		if pad then
			pad.Enabled = GuiService.TouchControlsEnabled
		end
		if me.hud then
			UI.showHud(true)
		end
		if me.pills then
			me.pills.Visible = true
		end
	end)
end

local function bodyOff(on: boolean)
	local c = player.Character
	for _, d in if c then c:GetDescendants() else {} do
		if d:IsA("BasePart") or d:IsA("Decal") then
			(d :: any).LocalTransparencyModifier = if on then 1 else 0
		end
	end
end

function HandGames.isUp(): boolean
	return g ~= nil
end
function HandGames.open(): any -- (for tests: tools/guns/play_test.luau plays it with its own functions)
	return g
end

local function close()
	local me = g
	if not me then
		return
	end
	g = nil
	RobCards.hands = false
	ProximityPromptService.Enabled = true
	RunService:UnbindFromRenderStep(BIND)
	for _, c in me.conns do
		c:Disconnect()
	end
	if me.sound then
		me.sound:Destroy()
	end
	me.root:Destroy()
	bodyOff(false)
	putBack(me)
	-- (somebody else has the camera by now, the cell's film for one: leave it)
	local cam = workspace.CurrentCamera
	if cam.CameraType == Enum.CameraType.Scriptable and me.cam and (cam.CFrame.Position - me.cam.Position).Magnitude < 0.5 then
		cam.CFrame = me.from
		cam.CameraType = Enum.CameraType.Custom
	end
end

-- done: a moment to enjoy it, then the camera goes back
function HandGames.stop(done: boolean?)
	local me = g
	if not me then
		return
	end
	if not done then
		close()
		return
	end
	me.over = true
	task.delay(0.45, function()
		if g == me then
			close()
		end
	end)
end

local function leave()
	local me = g
	if me and not me.over then
		close()
		task.spawn(function()
			pcall(function()
				if me.batch and #me.batch > 0 then -- (the last taps count too)
					me.call:InvokeServer("hand", { taps = me.batch, t = now() })
				end
				me.call:InvokeServer("letgo")
			end)
		end)
	end
end

local function frame(dt: number)
	local me = g
	if not me then
		return
	end
	local cam = workspace.CurrentCamera
	-- the camera: there in a third of a second
	me.age += dt
	local k = 1 - (1 - math.min(1, me.age / 0.35)) ^ 3
	me.shake = math.max(0, me.shake - dt * 3.2)
	local s = me.shake * me.shake
	if cam.CameraType == Enum.CameraType.Scriptable then
		me.cam = me.from:Lerp(me.eye, k)
		cam.CFrame = me.cam * CFrame.Angles(math.rad((math.random() - 0.5) * 3 * s), math.rad((math.random() - 0.5) * 3 * s), 0)
	end
	me.stage.Position = UDim2.fromOffset((math.random() - 0.5) * q(50, 26) * s, (math.random() - 0.5) * q(50, 26) * s)
	if os.clock() > me.quiet then
		me.title.Visible = false
	end
	if not me.over then
		me.game.frame(me, dt, now() - me.t0)
	end
	if g ~= me then
		return
	end
	-- walking away (he stood still first), a window over it
	local c = player.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if not h or h.Health <= 0 or RobCards.covered() then
		leave()
		return
	end
	if h.MoveDirection.Magnitude > 0.1 then
		me.walk = if me.stood then me.walk + dt else 0
		if me.walk > 0.25 then
			leave()
		end
	else
		me.stood, me.walk = true, 0
	end
end

local function begin(l: any, call: RemoteFunction)
	local cam = workspace.CurrentCamera
	local w, h = q(1040, 474), q(820, 372)
	local root = new("Frame", { Name = "HandGame", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = -5, Parent = UI.screen() })
	local dim = new("TextButton", { Name = "Dim", Text = "", AutoButtonColor = false, Modal = true, BackgroundColor3 = Pack.INK, BackgroundTransparency = 0.5, BorderSizePixel = 0, Position = UDim2.fromOffset(-200, -200), Size = UDim2.new(1, 400, 1, 400), Parent = root })
	local wash = new("Frame", { Name = "Wash", BackgroundTransparency = 1, BorderSizePixel = 0, Position = dim.Position, Size = dim.Size, ZIndex = 2, Parent = root })
	local field = Pack.scaled({ Name = "Field", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -q(150, 8), 0.5, 0), Size = UDim2.fromOffset(w, h), ZIndex = 3, Parent = root }) -- (the stars and the clock stand left of it)
	local stage = new("Frame", { Name = "Stage", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = field })
	local title = Pack.text("", q(46, 21), q(8, 4.5), { Name = "Title", Size = UDim2.new(1, 0, 0, q(60, 32)), ZIndex = 20, Parent = field })
	local x = new("ImageButton", { Name = "Leave", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, q(60, 30)), Size = UDim2.fromOffset(q(72, 46), q(72, 46)), ZIndex = 21, Parent = field })
	Pack.piece("x", nil, { AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(q(46, 30), q(46, 30)), ZIndex = 22, Parent = x })
	local look = l.look or l.at
	local dir = l.dir
	local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not dir then
		local d = (if body then body.Position else cam.CFrame.Position) - look
		dir = Vector3.new(d.X, 0, d.Z)
	end
	dir = if dir.Magnitude > 0.05 then dir.Unit else -cam.CFrame.LookVector
	local e = EYE[l.what] or EYE.atm
	local eye = look + dir * e[1] + Vector3.new(0, e[2], 0)
	g = {
		call = call, game = GAMES[l.game], n = l.n, k = l.k, p = l.p, t0 = l.t0,
		root = root, dim = dim, wash = wash, field = field, stage = stage, title = title, w = w, h = h,
		shake = 0, age = 0, quiet = 0, walk = 0, conns = {}, moved = {},
		from = cam.CFrame, cam = cam.CFrame, eye = CFrame.lookAt(eye, look + Vector3.new(0, e[3], 0)),
	}
	RobCards.hands = true
	ProximityPromptService.Enabled = false -- (E is his hand now, not the next cart)
	clearScreen(g)
	bodyOff(true)
	if cam.CameraType == Enum.CameraType.Custom then
		cam.CameraType = Enum.CameraType.Scriptable
	end
	x.Activated:Connect(leave)
	local me = g
	local function there(p: Vector2): Vector2 -- px of the screen -> drawing px from the middle of the field
		local size = field.AbsoluteSize
		return (p - field.AbsolutePosition - size / 2) * (w / size.X)
	end
	-- (a finger that slides on belongs to the first two games not at all: they count touches)
	if me.game.up then
		Pack.drag(dim, function(p)
			if g == me and not me.over then
				(me.game.down :: any)(me, there(p))
			end
		end, function()
			if g == me and not me.over then
				(me.game.up :: any)(me)
			end
		end)
	else
		dim.InputBegan:Connect(function(input: InputObject)
			local t = input.UserInputType
			if (t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1) and g == me and not me.over then
				(me.game.down :: any)(me, there(Pack.at(dim, Vector2.new(input.Position.X, input.Position.Y) + GuiService:GetGuiInset())))
			end
		end)
	end
	table.insert(me.conns, UserInputService.InputBegan:Connect(function(input, processed)
		if me.over then
			return
		end
		local k = input.KeyCode
		if (k == Enum.KeyCode.E and not processed) or k == Enum.KeyCode.ButtonX then
			if me.game.key then
				(me.game.key :: any)(me)
			end
		elseif k == Enum.KeyCode.ButtonB then
			leave()
		end
	end))
	table.insert(me.conns, UserInputService.InputChanged:Connect(function(input)
		if me.over then
			return
		elseif input.UserInputType == Enum.UserInputType.MouseWheel and me.game.wheel then
			(me.game.wheel :: any)(me, input.Position.Z)
		elseif input.KeyCode == Enum.KeyCode.Thumbstick2 and me.game.stick then
			local p = Vector2.new(input.Position.X, input.Position.Y)
			if p.Magnitude > 0.7 then
				(me.game.stick :: any)(me, math.deg(math.atan2(p.X, p.Y)))
			elseif p.Magnitude < 0.45 then
				(me.game.stick :: any)(me, nil)
			end
		end
	end))
	me.game.build(me)
	me.game.step(me)
	RunService:BindToRenderStep(BIND, Enum.RenderPriority.Camera.Value + 5, frame)
end

-- the server opened one, or its next step
function HandGames.start(l: any, call: RemoteFunction)
	if g and g.game == GAMES[l.game] and l.k > 1 then
		g.k, g.p, g.t0, g.over = l.k, l.p, l.t0, false
		g.game.step(g)
		return
	end
	close()
	if GAMES[l.game] then
		begin(l, call)
	end
end

return HandGames
