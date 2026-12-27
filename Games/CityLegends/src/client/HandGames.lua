--[[
	HandGames (26 Dec 2026): what your hands do in a robbery, another thing in every place (rules and numbers:
	shared/HandData.lua; server/Rob.lua decides). It happens in the world, on the real thing (owner: "i dont think all
	robberies should be in 2d"): the camera goes close, your own arms reach for it, everything you do has a sound, a movement
	and, on phones and pads that can, a tick in the hand.
	  catch  ATM: notes fly out of its slot towards you: tap them, not the red pack
	  dial   vault: turn the wheel on the door with your thumb (mouse, mouse wheel, right stick), let go while its lamp is green
	  grab   cash cart, broken case: tap fast (E, X), stop while the camera looks
	  cut    glass case: along the line on its glass with your finger (mouse, right stick), the pane falls, the stone is yours
	Red X, B or walking away = leave, what is in the bag stays in it. Pieces: ReplicatedStorage.HandKit (tools/guns/hand_kit).
	How it stays easy to touch: HandData counts in px of a field. Here the field is a flat sheet in the world (`g.plane`, on
	the glass, on the wheel), and your finger is where the camera's ray through it meets that sheet.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local H = require(Shared:WaitForChild("HandData"))
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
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
-- pictures (on the glass and the door), sounds, the tick in the hand
---------------------------------------------------------------------
local MID = Vector2.new(0.5, 0.5)
local function glow(w: number, h: number, color: Color3, props: any): any
	local img = new("ImageLabel", { Name = "Glow", BackgroundTransparency = 1, Image = Pack.IDS.soft, ImageColor3 = color, AnchorPoint = MID, Size = UDim2.fromOffset(w, h) })
	for k, v in props do
		img[k] = v
	end
	return img
end

-- (one name for every moment: which sound that is stands in Config.Sounds)
local hit = Audio.play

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

-- his lamp flares up in this colour for a moment
local function flash(color: Color3)
	g.flare, g.flareColor = 1, color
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

---------------------------------------------------------------------
-- pieces in the world
---------------------------------------------------------------------
type Piece = { p: MeshPart, size: Vector3, pivot: CFrame, k: number }
local function grow(o: Piece, k: number)
	o.k = k
	o.p.Size = o.size * k
	o.p.PivotOffset = CFrame.new(o.pivot.Position * k) * o.pivot.Rotation
end
local function own(p: MeshPart, k: number): Piece
	local o: Piece = { p = p, size = p.Size, pivot = p.PivotOffset, k = 1 }
	grow(o, k)
	p.Parent = g.things
	return o
end
local function make(name: string, k: number): Piece
	return own((ReplicatedStorage :: any).HandKit[name]:Clone(), k)
end

-- px of the field (y down) -> the world. near = that share of the way to the camera: the same spot on the screen, but closer
local function at(x: number, y: number, near: number?): Vector3
	local p = g.plane * Vector3.new(x * g.px, -y * g.px, 0)
	return if near then p:Lerp(g.eye.Position, near) else p
end

-- a sheet on the thing itself, for lines and light (what lies on it is drawn in px of the field)
local function sheet(over: number)
	local K = 2
	local part = Instance.new("Part")
	part.Name = "Sheet"
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.Transparency = 1
	part.Size = Vector3.new(g.w * g.px, g.h * g.px, 0.01)
	part.CFrame = g.plane * CFrame.new(0, 0, over)
	local sg = new("SurfaceGui", { Name = "Sheet", Face = Enum.NormalId.Back, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(g.w, g.h) * K, LightInfluence = 0, Brightness = 1.6, ClipsDescendants = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = part })
	g.stage = new("Frame", { Name = "Stage", BackgroundTransparency = 1, Size = UDim2.fromOffset(g.w, g.h), Parent = sg })
	new("UIScale", { Scale = K, Parent = g.stage })
	part.Parent = g.things
end

-- something goes into the bag, his hand carries it there
local function fly(o: Piece, spin: number, side: number?)
	local a = { o = o, from = o.p:GetPivot(), k = o.k, t = 0, spin = math.rad(spin) }
	table.insert(g.air, a)
	local arm = if side then g.arms[side] else nil
	if arm then
		arm.follow, arm.quick = a, 60
	end
end
-- something falls and is gone
local function drop(o: Piece, push: Vector3, turn: Vector3, long: number)
	table.insert(g.loose, { o = o, cf = o.p:GetPivot(), v = push, w = turn, t = 0, long = long, see = o.p.Transparency })
end
local function puff(where: Vector3, color: Color3, n: number, size: number)
	local e = g.puff
	e.Parent.WorldPosition = where
	e.Color = ColorSequence.new(color)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size * 0.4), NumberSequenceKeypoint.new(1, size) })
	e.Speed = NumberRange.new(size, size * 3)
	e:Emit(n)
end

-- the bag at the lower edge, open: `x` = how far right (px)
local function putBag(x: number?)
	local bag = (ReplicatedStorage :: any).GunKitClient.Bag:Clone()
	bag.Anchored, bag.CanCollide, bag.CanQuery, bag.CastShadow = true, false, false, false
	local far = 0.6 -- of the way to the thing
	local tall = 0.36 * g.tall * far
	g.bag = own(bag, tall / bag.Size.Y)
	g.bagTurn = bag.CFrame.Rotation
	g.bagAt = CFrame.new((x or 0) * g.px * far, -0.5 * g.tall * far + tall * 0.22, -g.far * far)
	g.bagTall, g.bagHop = tall, 0
end

---------------------------------------------------------------------
-- his own arms: copies of the two he has, with his shirt on. Everything is as many times smaller or bigger as the thing is
-- closer or further away than an arm's length
---------------------------------------------------------------------
local REST = Vector3.new(1.05, -1.12, -2.1)
local function putArms()
	g.arms = {}
	local c = player.Character
	if not c then
		return
	end
	local u = g.far / 3.5
	g.u = u
	local model = Instance.new("Model")
	model.Name = "Arms"
	local hum = Instance.new("Humanoid")
	hum.RequiresNeck, hum.BreakJointsOnDeath, hum.EvaluateStateMachine = false, false, false
	hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.RigType = Enum.HumanoidRigType.R15 -- (or his shirt doesn't show)
	hum.Parent = model
	local shirt = c:FindFirstChildOfClass("Shirt")
	if shirt then
		shirt:Clone().Parent = model
	end
	for side, name in { [1] = "Right", [-1] = "Left" } do
		local arm: any = { side = side, quick = 12 }
		for _, n in { "Hand", "LowerArm", "UpperArm" } do
			local from = c:FindFirstChild(name .. n)
			if not from or not from:IsA("BasePart") then
				arm = nil
				break
			end
			local p = from:Clone()
			for _, x in p:GetChildren() do
				if not x:IsA("SurfaceAppearance") and not x:IsA("SpecialMesh") then
					x:Destroy()
				end
			end
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Transparency = 0
			p.Material = Enum.Material.SmoothPlastic -- (plastic's grain is as big as a coin this close)
			p.Size *= if n == "Hand" then Vector3.new(0.72, 0.78, 0.72) * u else Vector3.new(0.64, 1.12, 0.64) * u -- (slim: he must see what he does)
			p.Parent = model
			arm[n] = p
		end
		if arm then
			g.arms[side] = arm
		end
	end
	model.Parent = g.things
end
-- where his hand should be now (nil: back to rest)
local function reach(side: number, where: Vector3?, quick: number?)
	local arm = g.arms[side]
	if arm then
		arm.goal, arm.quick = where, quick or 14
	end
end
local function limb(p: BasePart, where: Vector3, up: Vector3, back: Vector3, side: number)
	local x = (back - up * back:Dot(up)).Unit * side
	p.CFrame = CFrame.fromMatrix(where, x, up, x:Cross(up))
end
local function moveArms(cam: CFrame, dt: number)
	local u = g.u
	local back = -cam.LookVector
	for side, arm in g.arms do
		local goal = arm.goal
		if arm.follow then
			local a = arm.follow
			goal = if a.t < 1 then a.o.p:GetPivot().Position else nil
			if a.t >= 1 then
				arm.follow = nil
			end
		end
		local hand, low, high = arm.Hand, arm.LowerArm, arm.UpperArm
		local rest = cam * (REST * Vector3.new(side, 1, 1) * u)
		local want = goal or rest
		arm.at = if arm.at then arm.at:Lerp(want, 1 - math.exp(-dt * (if goal then arm.quick else 9))) else rest
		-- the shoulder: beside and under the camera. Too far away: it comes along
		local shoulder = cam * (Vector3.new(side * 0.95, -1.35, 0) * u)
		local a, b = high.Size.Y * 0.86, (low.Size.Y + hand.Size.Y * 0.5) * 0.92
		local way = arm.at - shoulder
		local d = way.Magnitude
		if d > (a + b) * 0.985 then
			shoulder = arm.at - way.Unit * (a + b) * 0.985
			d = (a + b) * 0.985
		end
		local dir = (arm.at - shoulder).Unit
		-- the elbow: down and out
		local along = (a * a - b * b + d * d) / (2 * d)
		local out = math.sqrt(math.max(0, a * a - along * along))
		local pole = cam:VectorToWorldSpace(Vector3.new(side * 0.8, -1, 0.2))
		pole = (pole - dir * pole:Dot(dir)).Unit
		local elbow = shoulder + dir * along + pole * out
		local up1, up2 = (elbow - arm.at).Unit, (shoulder - elbow).Unit
		-- (his fingers touch it, not the middle of his hand)
		local palm = arm.at + up1 * hand.Size.Y * 0.3 + back * hand.Size.Z * 0.32
		limb(hand, palm, up1, back, side)
		limb(low, palm + up1 * (hand.Size.Y * 0.42 + low.Size.Y * 0.42), up1, back, side)
		limb(high, elbow + up2 * high.Size.Y * 0.4, up2, back, side)
	end
end

-- everything that moves by itself
local function moveThings(dt: number)
	local cam = g.cam
	-- the bag
	local mouth
	if g.bag then
		g.bagHop = math.max(0, g.bagHop - dt * 5)
		local s = math.sin(g.bagHop * math.pi)
		local cf = cam * g.bagAt * CFrame.Angles(math.rad(16), 0, 0)
		grow(g.bag, g.bag.k)
		g.bag.p.Size *= Vector3.new(1 + 0.12 * s, 1 - 0.1 * s, 1 + 0.12 * s)
		g.bag.p.CFrame = cf * CFrame.new(0, -0.05 * g.bagTall * s, 0) * g.bagTurn
		mouth = (cf * CFrame.new(0, g.bagTall * 0.5, 0)).Position
	end
	for i = #g.air, 1, -1 do
		local a = g.air[i]
		a.t = math.min(1, a.t + dt / 0.26)
		if a.t >= 1 or not mouth then
			a.o.p:Destroy()
			table.remove(g.air, i)
			g.bagHop = 1
		else
			local k = a.t * a.t
			grow(a.o, a.k * (1 - 0.45 * k))
			local p = a.from.Position:Lerp(mouth, k) + cam.UpVector * math.sin(a.t * math.pi) * g.tall * 0.05
			a.o.p:PivotTo(CFrame.new(p) * a.from.Rotation * CFrame.Angles(a.spin * k * 0.4, 0, a.spin * k))
		end
	end
	for i = #g.loose, 1, -1 do
		local l = g.loose[i]
		l.t += dt
		if l.t > l.long then
			l.o.p:Destroy()
			table.remove(g.loose, i)
		else
			l.v += Vector3.new(0, -9 * g.u, 0) * dt
			l.cf = CFrame.new(l.v * dt) * l.cf * CFrame.Angles(l.w.X * dt, l.w.Y * dt, l.w.Z * dt)
			l.o.p:PivotTo(l.cf)
			l.o.p.Transparency = l.see + (1 - l.see) * (l.t / l.long) ^ 3
		end
	end
	-- his lamp
	g.flare = math.max(0, g.flare - dt / 0.45)
	local tint = if g.flare > 0 then Color3.new(1, 0.95, 0.88):Lerp(g.flareColor, math.min(1, g.flare * 1.6)) else g.tint or Color3.new(1, 0.95, 0.88)
	g.light.Color = tint
	g.light.Brightness = g.bright * (1 + 2.2 * g.flare)
	moveArms(cam, dt)
end

---------------------------------------------------------------------
-- the ATM
---------------------------------------------------------------------
local NOTE = 1 / 2.28 -- (the kit's note is 2.28 wide)
local function near(age: number): number -- how much of the way to him a note has flown
	return math.min(0.36, age * 0.42)
end
GAMES.catch = {
	build = function(me)
		putBag()
		me.count = Pack.text("", q(54, 28), q(9, 5), { TextColor3 = Pack.MONEY, AnchorPoint = MID, Position = UDim2.new(0.5, q(190, 96), 1, -q(80, 40)), Size = UDim2.fromOffset(q(200, 110), q(70, 40)), ZIndex = 9, Parent = me.field })
		say("GRAB THE NOTES, NOT THE RED ONES")
	end,
	step = function(me)
		me.notes, me.gone, me.combo = {}, {}, 0
	end,
	frame = function(me, _dt, t)
		for i, n in me.p.notes do
			local age = t - n.t
			if age >= 0 and not me.gone[i] then
				local o = me.notes[i]
				if age > n.life then
					me.gone[i] = true
					if o then
						o.p:Destroy()
					end
					if not n.red then
						if me.combo > 0 then
							hit("RobMiss", 0.35, 0.7)
						end
						me.combo = 0
						me.count.Text = ""
					end
					continue
				end
				if not o then
					o = make(if n.red then "Dye" elseif i % 2 == 0 then "Note1" else "Note2", 0.1)
					me.notes[i] = o
					hit(if n.red then "RobRedOut" else "RobNoteOut", 0.25, if n.red then 0.6 else 1.4)
				end
				local x, y = H.noteAt(n, age)
				grow(o, (if n.red then q(200, 100) else q(214, 108)) * me.px * NOTE * math.min(1, 0.25 + age * 5))
				-- out of the slot and towards him, fluttering
				local turn = if n.red then CFrame.Angles(math.rad(58) + math.sin(age * 3) * 0.3, 0, math.sin(age * 2.4 + i) * 0.5)
					else CFrame.Angles(math.sin(age * 5.2 + i) * 0.65 - 0.2, math.sin(age * 3.7 + i * 2) * 0.6, math.sin(age * 4 + i) * 0.4 - n.vx * 1.6 * age)
				o.p:PivotTo(CFrame.new(at((x - 0.5) * me.w, (0.5 - y) * me.h, near(age))) * me.plane.Rotation * turn)
			end
		end
	end,
	take = function(me, i: number)
		local n, o = me.p.notes[i], me.notes[i]
		me.gone[i] = true
		ask({ i = i })
		local where = o.p:GetPivot().Position
		local side = if me.plane:PointToObjectSpace(where).X < 0 then -1 else 1
		if n.red then
			me.combo = 0
			me.count.Text = ""
			hit("RobRed", 0.35, 0.6)
			oops()
			say("NOT THE RED ONES", RED)
			puff(where, rgb(214, 16, 20), 26, 1.5 * me.u)
			drop(o, me.plane.LookVector * -2 * me.u + Vector3.new(0, 3 * me.u, 0), Vector3.new(7, 3, 9), 0.7)
			reach(side, where, 60)
			task.delay(0.12, function()
				if g == me then
					reach(side, nil)
				end
			end)
			return
		end
		me.combo += 1
		me.count.Text = "x" .. me.combo
		Pack.hop(me.count, 1.35)
		hit("RobNote", 0.8, 0.95 + math.min(me.combo, 12) * 0.05)
		buzz("UIClick")
		shake(0.12)
		fly(o, 120 * side, side)
	end,
	down = function(me, where)
		-- the nearest one under the finger (a red one only when he really is on it)
		local best, bestD = nil, 1
		for i, n in me.p.notes do
			if me.notes[i] and not me.gone[i] then
				local x, y = H.noteAt(n, now() - me.t0 - n.t)
				local d = (Vector2.new((x - 0.5) * me.w, (0.5 - y) * me.h) - where).Magnitude / (if n.red then q(80, 44) else q(130, 76) / (1 - near(now() - me.t0 - n.t)))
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
local function around(p: Vector2): number -- degrees clockwise from the top
	return math.deg(math.atan2(p.X, -p.Y))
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
		hit("RobTick", 0.3 + 0.6 * near, 0.9 + 0.5 * near)
		if near > 0 then
			buzz("UIHover")
		end
	end
end
local function showLamps(me: any, done: number)
	for i, o in me.lamps do
		o.p.Material = if i <= done then Enum.Material.Neon else Enum.Material.SmoothPlastic
		o.p.Color = if i <= done then GREEN else rgb(120, 128, 126)
	end
end
local function letGo(me: any)
	me.held = nil
	if me.solved or me.turned < 5 then
		return
	end
	if math.abs(me.turned - me.p.turn) <= me.p.half then
		me.solved = true
		hit("RobBolt", 1, 0.9 + me.k * 0.06)
		buzz("GameplayCollision")
		shake(0.7)
		flash(GREEN)
		showLamps(me, me.k)
		say("")
		ask({ turned = me.turned }, function(said)
			if said ~= "good" then -- (it didn't count: once more)
				me.solved = false
				showLamps(me, me.k - 1)
			end
		end)
	else
		me.back = true -- (it runs back until he holds it again)
		hit("RobSlip", 0.6, 0.8)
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

local UNIT = 105.33 -- px of the phone's field for 1 of the kit's lock (its ring is 2.9 across)
GAMES.dial = {
	build = function(me)
		local door = me.part and me.part.Parent
		local function real(name: string): any -- the door's own piece, or one of ours on it
			local p = door and door:FindFirstChild(name)
			if not p then
				p = make(name, UNIT / 390 * me.tall).p
				p:PivotTo(me.plane * CFrame.new(0, 0, -0.33 * UNIT / 390 * me.tall))
			end
			return p
		end
		me.wheel, me.lampPart = real("Wheel"), real("Lamp")
		local lamp, material, color = me.lampPart, me.lampPart.Material, me.lampPart.Color
		lamp.Material = Enum.Material.Neon
		me.lampLight = new("PointLight", { Range = me.tall * 0.9, Brightness = 0, Shadows = false, Parent = lamp })
		me.home = me.wheel:GetPivot()
		local wheel, home, light = me.wheel, me.home, me.lampLight
		table.insert(me.undo, function()
			light:Destroy()
			lamp.Material, lamp.Color = material, color
			if (wheel:GetPivot().Position - home.Position).Magnitude < 0.05 then -- (the door has not opened yet)
				wheel:PivotTo(home)
			end
		end)
		sheet(0.12 * me.u)
		me.off = Vector2.new(0, q(16, 8))
		me.lampGlow = glow(q(150, 78), q(150, 78), AMBER, { ImageTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, me.off.Y - q(325, 141)), ZIndex = 5, Parent = me.stage })
		me.arrows = {}
		for i = 1, 3 do
			me.arrows[i] = Pack.icon("right", q(60, 30), { AnchorPoint = MID, ScaleType = Enum.ScaleType.Stretch, Size = UDim2.fromOffset(q(92, 46), q(50, 25)), ZIndex = 5, Parent = me.stage })
		end
		me.lamps, me.at = {}, 0
		for i = 1, me.n do
			local o = make("Lamp", me.tall * 0.3)
			o.p:PivotTo(CFrame.new(at(-q(470, 204), (me.n / 2 + 0.5 - i) * q(96, 44))) * me.plane.Rotation * CFrame.new(0, 0, -0.15 * UNIT / 390 * me.tall)) -- (on the door's front plate)
			me.lamps[i] = o
		end
	end,
	step = function(me)
		me.turned, me.moved, me.speed, me.noise, me.ticked = 0, 0, 0, 0, 0
		me.held, me.back, me.solved, me.rolled = nil, false, false, nil
		showLamps(me, me.k - 1)
		say(if me.k == 1 then "TURN SLOWLY, LET GO ON GREEN" elseif me.p.dir > 0 then "NOW RIGHT" else "NOW LEFT")
		for i, a in me.arrows do
			local deg = me.p.dir * (20 + i * 15)
			local r = q(406, 176)
			a.Position = UDim2.new(0.5, math.sin(math.rad(deg)) * r, 0.5, me.off.Y - math.cos(math.rad(deg)) * r)
			a.Rotation = deg + (if me.p.dir > 0 then 0 else 180)
		end
		me.at = me.shown or 0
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
				hit("RobTick", 0.2, 0.8)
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
				hit("RobTooFast", 0.9, 1.5)
				oops()
				say("TOO FAST", RED)
				ask({ loud = true })
			end
		else
			me.noise = math.max(0, me.noise - dt * 1.2)
		end
		me.shown = me.at + me.turned * me.p.dir
		local jit = me.noise * 0.05 * me.u
		me.wheel:PivotTo(me.home * CFrame.new((math.random() - 0.5) * jit, (math.random() - 0.5) * jit, 0) * CFrame.Angles(0, 0, -math.rad(me.shown)))
		local far = math.abs(me.turned - me.p.turn)
		local green = me.solved or far <= me.p.half
		local warm = 1 - math.clamp((far - me.p.half) / H.Warm, 0, 1)
		local color = if me.noise > 0.15 then RED elseif green then GREEN else AMBER
		local k = if me.noise > 0.15 then me.noise elseif green then 1 else warm * 0.55
		me.lampPart.Color = rgb(70, 46, 24):Lerp(color, math.min(1, k * 1.5))
		me.lampLight.Color, me.lampLight.Brightness = color, k * 5
		me.lampGlow.ImageColor3, me.lampGlow.ImageTransparency = color, 1 - math.min(0.85, k * 1.1)
		if green and not me.wasGreen and me.held then
			buzz("UINotification")
			hit("RobGreen", 0.45, 1.3)
			Pack.hop(me.lampGlow, 1.6)
		end
		me.wasGreen = green
		for i, a in me.arrows do
			a.Visible = me.turned < 40 and not me.solved
			a.ImageTransparency = 0.15 + 0.7 * ((t * 1.6 - i / 3) % 1)
		end
		-- his hand lies on the rim and goes round with it
		if me.held and not me.solved then
			local s = math.rad(me.held)
			local r = q(198, 86)
			if math.abs(math.sin(s)) > 0.5 then -- (the other hand takes over on the other side)
				me.side = math.sign(math.sin(s))
			end
			local side = me.side or 1
			reach(side, at(me.off.X + math.sin(s) * r, me.off.Y - math.cos(s) * r), 30)
			reach(-side, nil)
		else
			reach(1, nil)
			reach(-1, nil)
		end
	end,
	down = function(me, where)
		if (where - me.off).Magnitude < q(60, 30) then -- (across the hub: the angle means nothing there)
			me.held = nil
			return
		end
		hold(me, around(where - me.off))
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
-- where the 18 bundles of the cart's heap lie: x, height, z, turn (tools/guns/hand_kit/HandKit.info.json)
local HEAP = {
	{ -1.573, 0.165, 0.79, 0.053 }, { 0.027, 0.165, 0.79, 0.076 }, { 1.552, 0.165, 0.779, 0.08 }, { -1.571, 0.165, 0.016, -0.07 }, { -0.002, 0.165, -0.01, 0.008 }, { 1.584, 0.165, -0.02, -0.051 },
	{ -1.593, 0.165, -0.763, 0.048 }, { -0.02, 0.165, -0.768, -0.065 }, { 1.587, 0.165, -0.795, -0.09 }, { -1.558, 0.517, 0.388, -0.051 }, { 0.029, 0.517, 0.415, -0.038 }, { 1.608, 0.517, 0.402, 0.032 },
	{ -1.598, 0.517, -0.362, 0.034 }, { 0.028, 0.517, -0.364, -0.036 }, { 1.572, 0.517, -0.393, -0.064 }, { -1.606, 0.869, 0.012, 0.019 }, { -0.03, 0.869, 0.027, -0.029 }, { 1.569, 0.869, 0.033, -0.004 },
}
local STONES = { rgb(226, 24, 62), rgb(52, 200, 120), rgb(64, 120, 240), rgb(255, 184, 64), rgb(236, 246, 255) }
local function stone(k: number, i: number): Piece
	local o = make("Gem", k)
	o.p.Color = STONES[(i - 1) % #STONES + 1]
	return o
end

GAMES.grab = {
	build = function(me)
		me.calm = #me.p.looks == 0
		me.pile, me.taps, me.batch, me.fresh, me.sent, me.seen = {}, 0, {}, 0, 0, {}
		putBag()
		if me.calm then
			local floor = me.base
			for i = 1, 15 do
				local row = (i - 1) // 5
				local o = stone(me.tall * 0.07, i)
				o.p:PivotTo(floor * CFrame.new(((i - 1) % 5 - 2 + (row % 2) * 0.5) * me.tall * 0.17, me.tall * 0.05, (row - 1) * me.tall * 0.15) * CFrame.Angles(math.random() - 0.5, math.random() * 6, math.random() - 0.5))
				me.pile[i] = o
			end
		else
			local heap = me.part and me.part:FindFirstChild("Heap")
			if heap then
				heap.LocalTransparencyModifier = 1
				table.insert(me.undo, function()
					heap.LocalTransparencyModifier = 0
				end)
			end
			for i, h in HEAP do
				local o = make("Bundle", 0.66)
				o.p:PivotTo(me.base * CFrame.new(h[1], h[2], h[3]) * CFrame.Angles(0, h[4], 0))
				me.pile[i] = o
			end
			-- the camera on its pole, behind the cart
			local where = at(q(330, 142), -q(300, 120), -0.35)
			me.eyeAt = CFrame.lookAt(where, me.eye.Position) * CFrame.Angles(0, math.pi, 0)
			me.cctv, me.lens = make("Cctv", 1.25), make("CctvEye", 1.25)
			make("CctvArm", 1.25).p:PivotTo(CFrame.new(where))
			local bb = new("BillboardGui", { Name = "Glow", Size = UDim2.fromScale(3.4, 3.4), LightInfluence = 0, Brightness = 2, Parent = me.lens.p })
			me.glow = glow(0, 0, GREEN, { Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), Parent = bb })
			me.yaw = 0.9
		end
		me.full = #me.pile
		say(if me.calm then "CLICK FAST" else "CLICK FAST, STOP WHEN IT LOOKS") -- (a phone reads TAP: Strings, .touch)
	end,
	step = function() end,
	frame = function(me, dt, t)
		if #me.batch > 0 and t - me.sent > 0.2 then
			me.sent = t
			local n = me.fresh
			ask({ taps = me.batch }, function(said)
				if not said then -- (lost on the way: they don't count)
					me.taps -= n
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
				hit("RobWatch", 0.7)
			elseif state == "red" then
				hit("RobStare", 0.8, 0.7)
				say("STOP", RED, 9)
			else
				say("GO", GREEN, 0.6)
			end
		end
		-- it looks round the room, turns to him, and stares
		local color = if state == "red" then RED elseif state == "warn" then AMBER else GREEN
		local goal = if state == "red" then 0 elseif state == "warn" then 0.3 else 0.95 + math.sin(t * 1.7) * 0.4
		me.yaw += (goal - me.yaw) * (1 - math.exp(-dt * (if state then 9 else 5)))
		local cf = me.eyeAt * CFrame.Angles(0, me.yaw, 0)
		me.cctv.p:PivotTo(cf)
		me.lens.p:PivotTo(cf)
		me.lens.p.Color, me.glow.ImageColor3 = color, color
		me.glow.ImageTransparency = if state == "red" then 0 elseif state == "warn" then (if t * 9 % 1 < 0.5 then 0.1 else 0.8) else 0.6
		me.tint = if state == "red" then rgb(255, 70, 60) else nil -- (its light falls on everything)
	end,
	down = function(me, _where)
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
				hit("RobSeen", 0.3, 0.6)
				say("IT SAW YOU", RED, 9)
			end
			return
		end
		me.taps += 1
		me.fresh += 1
		-- the heap shrinks as he works: every tap takes one, the ones that are no step lower come from under it
		local top = me.pile[#me.pile]
		local side = if me.taps % 2 == 0 then 1 else -1
		if top and #me.pile > math.ceil(me.full * (1 - me.taps / me.p.taps)) then
			me.pile[#me.pile] = nil
			fly(top, math.random(-120, 120), side)
			while #me.pile > math.ceil(me.full * (1 - me.taps / me.p.taps)) do -- (a small rest: more than one goes at once)
				table.remove(me.pile).p:Destroy()
			end
		elseif top then
			local o: Piece = { p = top.p:Clone(), size = top.size, pivot = top.pivot, k = top.k }
			o.p.Parent = me.things
			fly(o, math.random(-120, 120), side)
		end
		if me.calm then
			hit("RobStone", 0.55, 1.4 + me.taps % 3 * 0.15)
		else
			hit("RobCash", 0.75, 0.9 + me.taps % H.Taps * 0.06)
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
local function put(img: any, p: Vector2)
	img.Position = UDim2.new(0.5, p.X, 0.5, p.Y)
end
local function slip(me: any)
	me.cutting, me.point = false, nil
	if os.clock() - (me.slipped or 0) < 0.7 then
		return
	end
	me.slipped = os.clock()
	local c = new("ImageLabel", { Name = "Crack", BackgroundTransparency = 1, Image = "rbxassetid://126634726856594", ImageRectOffset = Vector2.new(802, 610), ImageRectSize = Vector2.new(220, 220), AnchorPoint = MID, Size = UDim2.fromOffset(q(270, 138), q(270, 138)), Rotation = math.random(0, 359), ZIndex = 5, Parent = me.stage })
	put(c, lineAt(me, me.a, H.radius(me.p, me.a)))
	Pack.hop(c, 0.3)
	table.insert(me.cracks, c)
	hit("RobCrack", 0.9)
	oops()
	say("STAY ON THE LINE", RED)
	ask({ loud = true })
end

GAMES.cut = {
	build = function(me)
		putBag(q(400, 178)) -- (beside the line)
		sheet(0.012)
		me.dome = me.n > 1
		for _, e in if me.part then (me.part.Parent :: any):GetDescendants() else {} do -- (the showpiece's sparkle is as big as his hand this close)
			if (e:IsA("ParticleEmitter") or e:IsA("Sparkles")) and e.Enabled then
				e.Enabled = false
				table.insert(me.undo, function()
					e.Enabled = true
				end)
			end
		end
		me.R, me.off = if me.dome then q(262, 124) else q(290, 136), Vector2.new(0, if me.dome then q(30, 14) else q(20, 10))
		me.wide, me.thin = {}, {}
		for i = 1, DASHES do
			me.wide[i] = glow(1, 1, rgb(12, 26, 44), { ZIndex = 3, Parent = me.stage })
			me.thin[i] = glow(1, 1, Pack.WHITE, { ZIndex = 4, Parent = me.stage })
		end
		me.spot = glow(q(120, 62), q(120, 62), GREEN, { ZIndex = 5, Parent = me.stage })
		me.pen = make("Cutter", me.tall * 0.17)
		me.sparks = {}
		for i = 1, 6 do
			me.sparks[i] = { img = glow(q(26, 13), q(26, 13), rgb(255, 214, 130), { ImageTransparency = 1, ZIndex = 6, Parent = me.stage }), at = Vector2.zero, v = Vector2.zero, t = 9 }
		end
		me.cracks = {}
		local s = Instance.new("Sound")
		s.SoundId, s.Looped, s.Volume = Config.Sounds.RobCut, true, 0
		s.Parent = SoundService
		me.sound = s
	end,
	step = function(me)
		me.a, me.path, me.saved, me.cutting, me.point, me.asked = 0, {}, -9, false, nil, false
		me.vol = 0
		-- (held with the hand that comes over what is cut already, not over what comes next)
		local up = Vector3.new(-0.62 * me.p.dir, -0.5, 1).Unit -- (the cutter's upper end: to his hand)
		me.lean = CFrame.fromMatrix(Vector3.zero, (Vector3.xAxis - up * up.X).Unit, up)
		if not me.gem and not me.dome then -- (the dome's own stone stands in it)
			me.gem = stone(me.tall * 0.11, math.random(1, 4))
			me.gem.p:PivotTo(CFrame.new(at(me.off.X, me.off.Y)) * me.plane.Rotation * CFrame.new(0, 0, -me.tall * 0.2) * CFrame.Angles(math.rad(70), 0, 0))
		end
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
					local go = math.min(delta, 360 * dt, 20)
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
						hit("RobGlassOut", 0.9, 0.95 + me.k * 0.08)
						buzz("GameplayCollision")
						shake(0.5)
						flash(COLD)
						say("")
						-- the piece he cut out tips in and falls
						local pane = make("Pane", me.R * me.px * 0.96)
						pane.p:PivotTo(CFrame.new(at(me.off.X, me.off.Y)) * me.plane.Rotation)
						drop(pane, me.plane.LookVector * 0.6 * me.u, Vector3.new(-3.4, 0.8, 0.5), 0.7)
						if me.k == me.n then
							local gem = me.gem
							if not gem then
								gem = stone(me.tall * 0.16, 1)
								gem.p:PivotTo(CFrame.new(me.look))
							end
							me.gem = nil
							fly(gem, 160, 1)
						end
						ask({ path = me.path }, function(said)
							if said ~= "good" then -- (it didn't count: once more round)
								me.game.step(me)
							end
						end)
					end
				end
			end
		end
		local each = 360 / DASHES
		for i = 1, DASHES do
			local done = me.asked or i * each <= me.a + each * 0.5
			me.thin[i].ImageColor3 = if done then COLD else AMBER
			me.thin[i].ImageTransparency = if done then 0 else 0.1
			me.wide[i].ImageTransparency = if done then 0.55 else 0.2
		end
		local tip = lineAt(me, me.a, H.radius(p, me.a))
		put(me.spot, tip)
		me.spot.Visible = not me.cutting and not me.asked
		me.spot.ImageTransparency = 0.15 + 0.3 * math.sin(t * 9)
		-- the cutter's tip is where he cuts, his hand is round it
		local where = CFrame.new(at(tip.X, tip.Y)) * me.plane.Rotation * me.lean
		me.pen.p:PivotTo(where)
		me.pen.p.Transparency = if me.asked then 1 else 0
		reach(-p.dir, if me.asked then nil else (where * CFrame.new(0, 1.45 * me.pen.k, 0)).Position, 40)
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
	down = function(me, where)
		me.point = where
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
-- where it stands: the sheet his finger moves on, and the camera
---------------------------------------------------------------------
-- tall = studs from the upper to the lower edge of the screen there, over = degrees the camera looks down
local PLACE = {
	atm = { tall = 6.4, over = 9 },
	vault = { tall = 10, over = 0 },
	cart = { tall = 6.6, over = 36 },
	scoop = { tall = 2.6, over = 50 },
	case = { tall = 1.61, over = 60 },
	dome = { tall = 3.4, over = 26 },
}
-- (client/PrisonBits.lua puts the prison's own two in here: the drain's lid, the fuse box. Their `call` is a table with
-- InvokeServer, their place in the world is l.at and l.dir, l.quiet = no bag is opened)
HandGames.kit = {
	games = GAMES, places = PLACE, q = q, glow = glow, at = at, make = make, reach = reach, say = say, shake = shake, flash = flash, buzz = buzz, puff = puff,
}
local FOV = 50
local ATM_SLOT = Vector3.new(0, -0.4, 1.35) -- (from the box's middle: right, up, out of its face)

local function stand(me: any, l: any)
	local part: BasePart? = l.part
	local look: Vector3 = if part then part.Position else l.at
	local cam = workspace.CurrentCamera
	local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: any
	local from = if body then body.Position else cam.CFrame.Position
	local dir = l.dir or (from - look)
	dir = Vector3.new(dir.X, 0, dir.Z)
	dir = if dir.Magnitude > 0.05 then dir.Unit else -cam.CFrame.LookVector
	local place, what = PLACE[l.what] or PLACE.atm, l.what
	local tall, over = place.tall, math.rad(place.over)
	local round = part and part.Size.Y > 3 and what ~= "cart"
	if part and not l.dir and not round then -- a cart, a long case: straight before it, on his side, where he stands
		local z = part.CFrame.LookVector
		dir = if z:Dot(dir) < 0 then -z else z
		if what ~= "cart" then
			local x = part.CFrame.RightVector
			look += x * math.clamp((from - look):Dot(x), -part.Size.X / 2 + 1.2, part.Size.X / 2 - 1.2)
		end
	end
	local view = dir * math.cos(over) + Vector3.new(0, math.sin(over), 0) -- from the thing to the camera
	local middle, normal = look, view
	if what == "atm" then
		local right = Vector3.yAxis:Cross(dir)
		me.slot = look + right * ATM_SLOT.X + Vector3.new(0, ATM_SLOT.Y, 0) + dir * ATM_SLOT.Z
		middle = me.slot + Vector3.new(0, (H.Slot.Y - 0.5) * -me.h * tall / q(900, 390), 0)
		normal = dir
	elseif what == "vault" then
		local ring = part and part.Parent and part.Parent:FindFirstChild("Ring")
		middle = if ring then (ring :: any):GetPivot().Position + dir * 0.33 * 2.7 else look + dir * 2.6
		middle += Vector3.new(0, q(16, 8) * tall / q(900, 390), 0)
	elseif what == "cart" then
		me.base = CFrame.lookAt(look, look - dir) + Vector3.new(0, 1.6, 0)
		if part then
			me.base = part.CFrame * CFrame.new(0, 1.6, 0)
		end
		middle = me.base.Position + Vector3.new(0, 0.55, 0)
	elseif what == "scoop" then
		if round then
			tall = 3.4
		end
		me.base = CFrame.lookAt(look, look - dir) - Vector3.new(0, if part and not round then part.Size.Y / 2 - 0.02 else 0.8, 0)
		middle = me.base.Position + Vector3.new(0, tall * 0.06, 0)
	elseif what == "case" then
		middle = look + Vector3.new(0, (if part then part.Size.Y / 2 else 0.5) + 0.01, 0)
		normal = Vector3.yAxis
	elseif what == "dome" then
		middle = look + view * ((if part then part.Size.Y / 2 else 2.8) + 0.02)
	end
	local up = if math.abs(normal.Y) > 0.99 then -dir else Vector3.yAxis
	local right = up:Cross(normal).Unit
	me.look, me.tall, me.px = look, tall, tall / q(900, 390)
	me.plane = CFrame.fromMatrix(middle, right, normal:Cross(right), normal)
	me.far = tall / 2 / math.tan(math.rad(FOV / 2))
	me.u = me.far / 3.5
	me.eye = CFrame.lookAt(middle + view * me.far, middle)
end

---------------------------------------------------------------------
-- open and close
---------------------------------------------------------------------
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
			table.insert(me.shifted, { o = top, s = s, scale = s.Scale, pos = top.Position, anchor = top.AnchorPoint })
			s.Scale *= if touch then 0.72 else 0.78
			top.AnchorPoint = Vector2.zero
			top.Position = UDim2.fromOffset(12 - (30 + (if tile then tile.Position.X.Offset else 0)) * s.Scale, 0)
		end
	end
end
local function putBack(me: any)
	for _, m in me.shifted do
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

-- (Roblox's own camera shows it again every time the camera moves: so it is hidden in every frame)
local function bodyOff(me: any)
	if not me.body then
		me.body = {}
		local c = player.Character
		for _, d in if c then c:GetDescendants() else {} do
			if d:IsA("BasePart") or d:IsA("Decal") then
				me.body[d] = (d :: any).LocalTransparencyModifier
			end
		end
	end
	for d in me.body do
		d.LocalTransparencyModifier = 1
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
	for _, back in me.undo do
		back()
	end
	me.root:Destroy()
	me.things:Destroy()
	for d, was in me.body or {} do
		d.LocalTransparencyModifier = was
	end
	putBack(me)
	-- (somebody else has the camera by now, the cell's film for one: leave it)
	local cam = workspace.CurrentCamera
	if cam.CameraType == Enum.CameraType.Scriptable and (not (player:GetAttribute("Lockup") or RobCards.covered()) or (cam.CFrame.Position - me.cam.Position).Magnitude < 0.6) then
		cam.CFrame = me.from
		cam.FieldOfView = me.fov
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
	if me.sound then
		me.sound:Stop()
	end
	task.delay(0.65, function()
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
	if cam.CameraType == Enum.CameraType.Custom then -- (getting out of a car, a respawn: they give it back a moment late)
		cam.CameraType = Enum.CameraType.Scriptable
	end
	me.cam = me.from:Lerp(me.eye, k)
	cam.CFrame = me.cam * CFrame.Angles(math.rad((math.random() - 0.5) * 3 * s), math.rad((math.random() - 0.5) * 3 * s), 0)
	cam.FieldOfView = me.fov + (FOV - me.fov) * k
	me.light.Parent.CFrame = me.cam * CFrame.new(0, me.far * 0.25, 0)
	if os.clock() > me.quiet then
		me.title.Visible = false
	end
	if not me.over then
		me.game.frame(me, dt, now() - me.t0)
	end
	if g ~= me then
		return
	end
	bodyOff(me)
	moveThings(dt)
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
	-- (nothing lies over the picture: this only catches the finger)
	local dim = new("TextButton", { Name = "Dim", Text = "", AutoButtonColor = false, Modal = true, BackgroundTransparency = 1, Position = UDim2.fromOffset(-200, -200), Size = UDim2.new(1, 400, 1, 400), Parent = root })
	local field = Pack.scaled({ Name = "Field", AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(w, h), ZIndex = 3, Parent = root })
	local head = Pack.scaled({ Name = "Head", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.022), Size = UDim2.fromOffset(w, q(60, 32)), ZIndex = 3, Parent = root }) -- (at the screen's edge: tablets draw it smaller than the world behind it)
	local title = Pack.text("", q(46, 21), q(8, 4.5), { Name = "Title", Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = head })
	local corner = Pack.scaled({ Name = "Corner", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(40, 10), 0, q(90, 40)), Size = UDim2.fromOffset(q(72, 46), q(72, 46)), ZIndex = 3, Parent = root })
	local x = new("ImageButton", { Name = "Leave", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 21, Parent = corner })
	Pack.piece("x", nil, { AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(q(46, 30), q(46, 30)), ZIndex = 22, Parent = x })
	local things = Instance.new("Folder")
	things.Name = "HandGame"
	things.Parent = cam
	g = {
		call = call, game = GAMES[l.game], n = l.n, k = l.k, p = l.p, t0 = l.t0, part = l.part,
		root = root, dim = dim, field = field, title = title, w = w, h = h, things = things,
		shake = 0, age = 0, quiet = 0, walk = 0, conns = {}, shifted = {}, undo = {}, air = {}, loose = {},
		from = cam.CFrame, cam = cam.CFrame, fov = math.min(cam.FieldOfView, 70), flare = 0, flareColor = Pack.WHITE,
	}
	local me = g
	x.Activated:Connect(leave)
	stand(g, l)
	local lamp = Instance.new("Part")
	lamp.Name = "Lamp"
	lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.CanTouch, lamp.CastShadow, lamp.Transparency = true, false, false, false, false, 1
	lamp.Size = Vector3.one * 0.05
	local clock = game:GetService("Lighting").ClockTime
	g.bright = if l.what == "vault" then 0.9 elseif l.what == "atm" and (clock < 6.4 or clock > 17.8) then 0.6 elseif l.what == "cart" then 0.4 else 0.15
	g.light = new("PointLight", { Range = math.clamp(g.far * 2.4, 6, 40), Brightness = g.bright, Shadows = false, Parent = lamp })
	local spot = new("Attachment", { Parent = lamp })
	g.puff = new("ParticleEmitter", { Enabled = false, Texture = Pack.IDS.soft, Lifetime = NumberRange.new(0.35, 0.7), Rate = 0, SpreadAngle = Vector2.new(180, 180), Drag = 5, LightInfluence = 0.4, Transparency = NumberSequence.new(0.15, 1), Parent = spot })
	lamp.Parent = things
	putArms()
	RobCards.hands = true
	ProximityPromptService.Enabled = false -- (E is his hand now, not the next cart)
	clearScreen(g)
	if not l.quiet then
		hit("RobStart", 0.7)
	end
	bodyOff(g)
	if cam.CameraType == Enum.CameraType.Custom then
		cam.CameraType = Enum.CameraType.Scriptable
	end
	local function there(p: Vector2): Vector2 -- a finger on the screen -> where it touches the sheet, px from the middle of the field
		local s = Pack.seen(dim, p)
		local ray = workspace.CurrentCamera:ViewportPointToRay(s.X, s.Y)
		local a, d = me.plane:PointToObjectSpace(ray.Origin), me.plane:VectorToObjectSpace(ray.Direction)
		local t = -a.Z / math.min(d.Z, -0.05)
		return Vector2.new(a.X + d.X * t, -(a.Y + d.Y * t)) / me.px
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
	elseif l.k > 1 then -- (he left just now, the server didn't know it yet)
		return
	end
	close()
	if GAMES[l.game] then
		local ok, why = pcall(begin, l, call)
		if not ok then -- (never leave him behind a dead screen)
			warn("[CityLegends] HandGames: " .. tostring(why))
			leave()
		end
	end
end

-- its pictures, before the first robbery needs them (he comes near something to use: soon enough, and nobody else pays for it)
ProximityPromptService.PromptShown:Once(function()
	local kit = ReplicatedStorage:FindFirstChild("HandKit")
	if kit then
		game:GetService("ContentProvider"):PreloadAsync(kit:GetChildren())
	end
end)

return HandGames
