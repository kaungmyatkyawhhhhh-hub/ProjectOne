--[[
	PrisonBits (27 Dec 2026): what you do and what happens in the big prison, beside its doors, gates and lamps
	(client/JailClient, which builds the rig and calls this every frame). Numbers and clocks: shared/PrisonData.lua; the judge:
	server/Jail.lua (Jail.call).
	  * two hand games in the world (camera, arms and field: client/HandGames): the drain's lid, 3 strong pulls while the lamp
	    is green; the fuse box, three handles knocked down one after the other
	  * the cable over the wall: attribute PrisonRide = the server time somebody took the handle; from then on the clock carries
	    him (JD.cableAt). You move your own body and camera, everybody near sees the arms up and the handle
	  * the blackout (workspace attribute PrisonDark): for everybody near, lights with the tag PrisonLight go out, windows and
	    tubes stop glowing, red lamps turn, the siren. All of it goes back to what it was
	  * the sounds of the place you are in: cell house, yard, kitchen, laundry, drain
]]

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local JD = require(Shared:WaitForChild("PrisonData")) :: any
local SoundBank = require(Shared:WaitForChild("SoundBank")) :: any
local Audio = require(script.Parent:WaitForChild("Audio"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local HandGames = require(script.Parent:WaitForChild("HandGames")) :: any

local PrisonBits = {}

local K = HandGames.kit
local q = K.q
local player = Players.LocalPlayer
local v, rgb = Vector3.new, Color3.fromRGB
local F: CFrame = JD.Frame
local G, U, C = JD.Grate, JD.Fuse, JD.Cable
local AMBER, GREEN, RED, OFF = rgb(255, 178, 60), rgb(96, 255, 140), rgb(255, 62, 50), rgb(70, 46, 24)

-- the rig's own tools, from JailClient: { folder, bit, put, wall, call }
local R: any = nil
local lid: any, lidWall: any, handles: { any }, idle: any = nil, nil, {}, nil
local beacons: { any } = {}
local prompts: { [string]: ProximityPrompt } = {}
local voice: any = {} -- (small unseen parts that sounds come from)

local function now(): number
	return workspace:GetServerTimeNow()
end
local function ask(what: string, a: any): any
	local ok, said = pcall(function()
		return R.call:InvokeServer(what, a)
	end)
	return if ok and type(said) == "table" then said else nil
end

---------------------------------------------------------------------
-- The drain's lid: it hangs on its far edge, the near one comes up
---------------------------------------------------------------------
local pulled, jerk = 0, 0 -- your own pulls so far, how hard it shakes (1 .. 0)
local lidShown = -1

-- (the piece: the middle of its hinge at 0, it lies toward its own -Z)
local HINGE = CFrame.new(G.At + v(G.Size / 2, 0, 0)) * CFrame.Angles(0, math.rad(90), 0)
local function lidAt(open: number): CFrame
	return HINGE * CFrame.Angles(math.rad(104 * open + (2.5 * pulled + 8 * jerk * jerk) * (1 - open)), 0, 0)
end
local function moveLid(t: number, dt: number)
	local open = JD.lidOpen(t)
	jerk = math.max(0, jerk - dt * 3.4)
	if pulled > 0 and not HandGames.isUp() then -- (he left it, or it is open)
		pulled = 0
	end
	local shown = open + pulled * 10 + jerk * 100
	if shown ~= lidShown then
		lidShown = shown
		R.put(lid, lidAt(open))
		lidWall.CanCollide = open < 0.5
	end
end

K.places.lid = { tall = 10, over = 50 }
K.places.fuse = { tall = 6, over = 6 }

local SAY = { "PULL ON GREEN", "AGAIN", "ONE MORE" }
local function pull(me: any)
	local t = now()
	if me.over or t - me.last < G.Quickest then
		return
	end
	me.last = t
	if not JD.pullGood(t, 0) then
		K.say("WAIT FOR GREEN", RED)
		K.flash(RED)
		K.shake(0.25)
		Audio.play("RobMiss", 0.5, 0.7)
		me.soon = 0.12
		return
	end
	pulled += 1
	jerk = 1
	me.soon = 0.3
	Audio.play("GratePull", 1, 0.94 + 0.06 * pulled)
	K.shake(0.8)
	K.flash(GREEN)
	K.buzz("GameplayCollision")
	K.puff(F:PointToWorldSpace(G.At + v(-G.Size / 2, 0.3, 0)), rgb(150, 138, 120), 10, 0.9)
	task.spawn(function()
		local said = ask("pull", t)
		if HandGames.open() ~= me then
			return
		elseif said and said.open then
			me.done = true
			K.say("IT'S OPEN", GREEN)
			HandGames.stop(true)
			return
		elseif said then
			pulled = said.n
		else -- (lost on the way: it doesn't count)
			pulled = math.max(0, pulled - 1)
		end
		K.say(SAY[math.min(pulled + 1, 3)])
	end)
end
K.games.lid = {
	build = function(me: any)
		pulled = 0
		me.last, me.soon = 0, 0
		me.lamp = K.make("Lamp", me.tall * 0.28)
		me.lamp.p.Material = Enum.Material.Neon
		me.halo = K.glow(q(300, 150), q(300, 150), AMBER, { Position = UDim2.new(0.5, 0, 0.5, -q(262, 112)), ZIndex = 4, Parent = me.field })
		K.say(SAY[1], nil, 60)
	end,
	step = function() end,
	frame = function(me: any, dt: number, _t: number)
		local t = now()
		local green = JD.pullGood(t, 0)
		me.lamp.p:PivotTo(CFrame.new(K.at(0, -q(262, 112), 0.1)) * me.plane.Rotation)
		me.lamp.p.Color = if green then GREEN else OFF:Lerp(AMBER, 0.5 * JD.beat(t) / (1 - G.Green))
		me.halo.ImageColor3 = if green then GREEN else AMBER
		me.halo.ImageTransparency = if green then 0.15 else 0.95 - 0.4 * JD.beat(t) / (1 - G.Green)
		if green and not me.wasGreen then
			Pack.hop(me.halo, 1.5)
			Audio.play("RobGreen", 0.25, 1.1)
			K.buzz("UIHover")
		end
		me.wasGreen = green
		-- both hands under its edge; he lets go for a moment after every pull
		me.soon = math.max(0, me.soon - dt)
		local edge = F * lidAt(JD.lidOpen(t))
		for _, side in { 1, -1 } do
			local back = if me.soon > 0 then me.plane.LookVector * -0.7 * me.soon else Vector3.zero
			K.reach(side, if me.done then nil else edge * v(side * -1.1, 0.5, 0.2 - G.Size) + back, 26)
		end
	end,
	down = pull,
	key = pull,
}

---------------------------------------------------------------------
-- The fuse box: three handles, up = the power is on
---------------------------------------------------------------------
local knocked, fallen, drawn = 0, { 0, 0, 0 }, { -1, -1, -1 } -- how many you knocked down; how far each is down, as drawn

local BOX = CFrame.lookAt(U.At, U.At + U.Face)
local function handleAt(i: number, down: number): CFrame
	return BOX * CFrame.new(-(i - (U.Handles + 1) / 2) * U.Apart, 0, 0) * CFrame.Angles(-math.rad(150 * down), 0, 0)
end
local function moveFuses(t: number, dt: number)
	local out = JD.fuseLeft(t) > 0
	if not HandGames.isUp() then
		knocked = 0
	end
	for i = 1, U.Handles do
		local to = if out or i <= knocked then 1 else 0
		fallen[i] += math.clamp(to - fallen[i], -dt * 2.5, dt * 11)
		if fallen[i] ~= drawn[i] then
			drawn[i] = fallen[i]
			R.put(handles[i], handleAt(i, fallen[i]))
		end
	end
end

local function knock(me: any)
	local t = now()
	if me.over or knocked >= U.Handles or t - me.last < U.Quickest + 0.03 then
		return
	end
	me.last = t
	knocked += 1
	local i = knocked
	local where = F:PointToWorldSpace((handleAt(i, 1) * CFrame.new(0, 1.52, 0)).Position)
	me.hand, me.soon = i, 0.22
	Audio.play("FusePull", 1, 0.94 + 0.05 * i)
	K.shake(0.45 + 0.2 * i)
	K.flash(AMBER)
	K.buzz("GameplayCollision")
	K.puff(where, rgb(255, 214, 120), 8 + 6 * i, 0.5)
	-- (one after the other: the server counts them)
	me.line = me.line or {}
	table.insert(me.line, i)
	if #me.line > 1 then
		return
	end
	task.spawn(function()
		while me.line[1] do
			local said = ask("fuse", me.line[1])
			table.remove(me.line, 1)
			if HandGames.open() ~= me then
				return
			elseif said and said.dark then
				HandGames.stop(false) -- (every second in the dark counts: his legs are his again at once)
				return
			elseif not (said and said.ok) then -- (it didn't count: up again)
				knocked = if said then said.n else 0
				table.clear(me.line)
				K.say("ONCE MORE", AMBER)
			else
				task.wait(U.Quickest)
			end
		end
	end)
end
K.games.fuse = {
	build = function(me: any)
		knocked = 0
		me.last, me.soon = 0, 0
		K.say("KNOCK ALL 3 DOWN", nil, 60)
	end,
	step = function() end,
	frame = function(me: any, dt: number, _t: number)
		me.soon = math.max(0, me.soon - dt)
		local i = if me.soon > 0 then me.hand else math.min(knocked + 1, U.Handles)
		local tip = F * handleAt(i, fallen[i]) * v(0, 1.52, 0)
		K.reach(1, if knocked >= U.Handles and me.soon <= 0 then nil else tip - (F * BOX).LookVector * (if me.soon > 0 then 0 else -0.55), 30)
	end,
	down = knock,
	key = knock,
}

---------------------------------------------------------------------
-- The cable: whoever rides hangs from his handle, both arms up
---------------------------------------------------------------------
type Rider = { at: number, handle: any, joints: { [any]: CFrame }?, body: { BasePart }?, zip: boolean }
local riders: { [Player]: Rider } = {}
local mine: any = nil -- your own ride: { at, from, cam, fov, landed }
local posing: RBXScriptConnection? = nil

local ALONG = (C.To - C.From).Unit
local FLAT = v(ALONG.X, 0, ALONG.Z).Unit
local WALL_X = -429 -- (his feet come over the wall's wire here: he pulls his legs up)

local JOINT = { LeftShoulder = "arm", RightShoulder = "arm", ["Left Shoulder"] = "arm", ["Right Shoulder"] = "arm", LeftElbow = "elbow", RightElbow = "elbow", LeftHip = "hip", RightHip = "hip", ["Left Hip"] = "hip", ["Right Hip"] = "hip", LeftKnee = "knee", RightKnee = "knee" }
local function look(p: Player, r: Rider)
	local character = p.Character
	if not character then
		return
	end
	local joints: { [any]: CFrame }, body: { BasePart } = {}, {}
	for _, d in character:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(body, d)
		elseif JOINT[d.Name] and d:IsA("Motor6D") then
			joints[d] = d.C0.Rotation
		elseif JOINT[d.Name] and d:IsA("AnimationConstraint") and d.Attachment0 then
			joints[d] = d.Attachment0.CFrame.Rotation
		end
	end
	r.joints, r.body = joints, body
end

-- (after the walk animation has written its pose, before the physics)
local function pose()
	local t = now()
	for p, r in riders do
		local s = t - r.at
		if not r.joints or s < 0 then
			continue
		end
		local k = JD.ease(s / 0.3)
		local x = JD.cableAt(s).X
		local tuck = JD.ease(1 - math.abs(x - WALL_X) / 13)
		local sway = math.sin(s * 5) * 5
		for j, turn in r.joints do
			local what = JOINT[j.Name]
			local a = if what == "arm" then 172 elseif what == "hip" then 14 + sway + 76 * tuck elseif what == "knee" then -18 - 82 * tuck else 0
			j.Transform = j.Transform:Lerp(turn:Inverse() * CFrame.Angles(math.rad(a), 0, 0) * turn, k)
		end
		if p == player then
			for _, b in r.body :: any do
				b.CanCollide = false
			end
		end
	end
end

local function letGo()
	local m = mine
	if not m then
		return
	end
	mine = nil
	local cam = workspace.CurrentCamera
	if cam.CameraType == Enum.CameraType.Scriptable then
		cam.CameraType = Enum.CameraType.Custom
	end
	cam.FieldOfView = m.fov
	local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if h then
		h.PlatformStand = false
	end
end

local function grab(at: number)
	local c = player.Character
	local root = c and c:FindFirstChild("HumanoidRootPart") :: any
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if not (root and h) then
		return
	end
	local cam = workspace.CurrentCamera
	h.PlatformStand = true
	mine = { at = at, from = root.CFrame, cam = cam.CFrame, fov = cam.FieldOfView, landed = false }
	Audio.play("CableGrab", 1)
end

local function ride(t: number)
	local m = mine
	local c = player.Character
	local root = c and c:FindFirstChild("HumanoidRootPart") :: any
	if not root then
		letGo()
		return
	end
	local s = t - m.at
	if s > C.Seconds + 3 then -- (the server let him go and nobody said so)
		letGo()
		return
	end
	local h = JD.cableAt(s)
	local k = JD.ease(s / 0.4)
	local speed = (JD.cableAt(s + 0.05) - JD.cableAt(s - 0.05)).Magnitude * 10
	-- he hangs a little behind his hands while it gets faster, in front of them while it slows down
	local lean = math.rad(math.clamp((JD.cableAt(s + 0.1) - h * 2 + JD.cableAt(s - 0.1)).Magnitude * 40, 0, 16)) * (if s < C.Seconds / 2 then 1 else -1)
	local to = F * CFrame.lookAt(h, h + FLAT) * CFrame.Angles(-lean, 0, 0) * CFrame.new(0, -C.Hang, 0)
	root.CFrame = m.from:Lerp(to, k)
	root.AssemblyLinearVelocity = F:VectorToWorldSpace(ALONG) * speed
	root.AssemblyAngularVelocity = Vector3.zero
	-- the camera: behind him, a little to the side, lower at the end
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	local p = h - v(0, C.Hang, 0)
	local eye = F * CFrame.lookAt(p - FLAT * 13 + v(0, 4.5, 4), p + FLAT * 10 - v(0, 2, 0))
	cam.CFrame = m.cam:Lerp(eye, JD.ease(s / 0.55))
	cam.FieldOfView = m.fov + math.min(16, speed * 0.4)
	if not m.wind and s > C.Lift then
		m.wind = Audio.play("wind", 0.3, 1.25)
	end
	if s >= C.Seconds - 0.08 and not m.landed then
		m.landed = true
		Audio.play("CableLand", 1)
	end
end

local function moveRiders(t: number)
	for p, r in riders do
		local s = t - r.at
		local h = JD.cableAt(s)
		R.put(r.handle, CFrame.lookAt(h, h + ALONG))
		if not r.joints and p.Character then
			look(p, r)
		end
		if not r.zip and s > C.Lift - 0.1 then
			r.zip = true
			if s < 2 then
				Audio.play("CableZip", 1, 1, if p == player then nil else r.handle.part)
			end
		end
	end
end
-- who rides now (asked five times a second, your own at once)
local function whoRides(t: number)
	for _, p in Players:GetPlayers() do
		local at = p:GetAttribute("PrisonRide")
		local r = riders[p]
		if type(at) == "number" and t - at < C.Seconds + 1 then
			if not r then
				riders[p] = { at = at, handle = R.bit("CableHandle", R.folder), joints = nil, body = nil, zip = false }
			end
		elseif r then
			r.handle.part:Destroy()
			riders[p] = nil
		end
	end
	for p, r in riders do
		if not p.Parent then
			r.handle.part:Destroy()
			riders[p] = nil
		end
	end
	if next(riders) and not posing then
		posing = RunService.PreSimulation:Connect(pose)
	elseif not next(riders) and posing then
		posing:Disconnect()
		posing = nil
	end
end
player:GetAttributeChangedSignal("PrisonRide"):Connect(function()
	local at = player:GetAttribute("PrisonRide")
	if type(at) == "number" and R then
		whoRides(now())
		grab(at)
	else
		letGo()
	end
end)

function PrisonBits.riding(): boolean
	return mine ~= nil
end

---------------------------------------------------------------------
-- The blackout
---------------------------------------------------------------------
local dark = false
local lights: { [Light]: number } = {} -- what was on: its brightness
local glows: { [BasePart]: Enum.Material } = {}
local tint: ColorCorrectionEffect? = nil

local function lightsOut(on: boolean)
	if on == dark then
		return
	end
	dark = on
	if on then
		for _, l in CollectionService:GetTagged("PrisonLight") do
			if l:IsA("Light") then
				lights[l] = l.Brightness
				l.Brightness = 0
			elseif l:IsA("BasePart") then
				glows[l] = l.Material
				l.Material = Enum.Material.SmoothPlastic
			end
		end
		-- (lit windows and tubes: they have the city's tag LampGlow)
		local map = Config.mapRoot()
		local home = map and map:FindFirstChild(JD.Model)
		for _, f in if home then home:GetChildren() else {} do
			if f.Name ~= "Solid" and f.Name ~= "Clear" then
				for _, p in f:GetChildren() do
					if p:IsA("BasePart") and p:HasTag("LampGlow") and not glows[p] then
						glows[p] = p.Material
						p.Material = Enum.Material.SmoothPlastic
					end
				end
			end
		end
	else
		for l, b in lights do
			l.Brightness = b
		end
		for p, m in glows do
			p.Material = m
		end
		table.clear(lights)
		table.clear(glows)
	end
	for _, b in beacons do
		b.light.Enabled = on
		b.glass.part.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
		b.glass.part.Color = if on then rgb(255, 40, 30) else rgb(120, 22, 18)
	end
end

-- (red, never too dark to see: only for who is near)
local function redRoom(on: boolean)
	if on and not tint then
		tint = Instance.new("ColorCorrectionEffect")
		local e = tint :: ColorCorrectionEffect
		e.Name = "PrisonDark"
		e.Parent = Lighting
		TweenService:Create(e, TweenInfo.new(0.25), { TintColor = rgb(255, 214, 208), Brightness = -0.03, Contrast = 0.06 }):Play()
	elseif not on and tint then
		local e = tint :: ColorCorrectionEffect
		tint = nil
		TweenService:Create(e, TweenInfo.new(0.5), { TintColor = rgb(255, 255, 255), Brightness = 0, Contrast = 0 }):Play()
		task.delay(0.6, e.Destroy, e)
	end
end

local function blackout(t: number, near: boolean)
	local on = JD.isDark(t)
	if on ~= dark then
		lightsOut(on)
		if near then
			Audio.play(if on then "PowerDown" else "PowerUp", 1)
			if not on and SoundPlay.has("SearchLamp") then -- (the lamps on the towers come back)
				task.delay(0.5, Audio.play, "SearchLamp", 1, 1, voice.siren)
			end
		end
	end
	redRoom(on and near)
	if on then
		for i, b in beacons do
			local a = t * 7 + i
			b.light.Brightness = 3 + 2.5 * math.sin(a * 2)
			R.put(b.glass, CFrame.new(JD.Beacons[i]) * CFrame.Angles(0, a, 0))
		end
	end
end

---------------------------------------------------------------------
-- Long sounds: one take after the other as long as they are wanted
---------------------------------------------------------------------
type Loop = { s: Sound, till: number }
local loops: { [string]: Loop } = {}
local function keep(key: string, on: boolean, volume: number, where: BasePart?)
	local l = loops[key]
	if not on then
		if l then
			loops[key] = nil
			local s = l.s
			TweenService:Create(s, TweenInfo.new(0.4), { Volume = 0 }):Play()
			task.delay(0.42, s.Stop, s)
		end
	elseif not l or os.clock() >= l.till then
		local e = SoundBank.get(key)
		local take = e and e.layers[1][1]
		local s = Audio.play(key, volume, 1, where)
		-- (not from the bank: Audio stops it after 4 s)
		loops[key] = { s = s, till = os.clock() + (if take and take.to then (take.to - (take.from or 0)) / (take.speed or 1) else 3.9) }
	end
end

local BEDS = { cell = "PrisonHum", hall = "PrisonHum", gallery = "PrisonHum", passage = "PrisonHum", canteen = "PrisonHum", yard = "YardBed", kitchen = "KitchenBed", laundry = "LaundryBed", tunnel = "DrainWater" }
local BED_NAMES = { "PrisonHum", "YardBed", "KitchenBed", "LaundryBed", "DrainWater" }
local dripAt = 0
local function beds(zone: string?, p: Vector3?)
	local want = if zone and SoundPlay.has(BEDS[zone] or "") then BEDS[zone] elseif zone == "tunnel" then "DrainWater" else nil
	for _, key in BED_NAMES do
		if loops[key] or key == want then
			keep(key, key == want, 1)
		end
	end
	if zone == "tunnel" and p and os.clock() > dripAt then
		dripAt = os.clock() + 0.7 + math.random() * 1.6
		voice.drip.CFrame = F * CFrame.new(p + v(math.random(-18, 18), 4, math.random(-4, 4)))
		Audio.play("DrainDrip", 1, 1, voice.drip)
	end
end

---------------------------------------------------------------------
-- What you can put your hands on
---------------------------------------------------------------------
local LETTERS = { InvokeServer = function() return nil end } -- (HandGames tells its caller when he leaves: nobody has to know)
local function hands(game_: string, at: Vector3, dir: Vector3)
	HandGames.start({ game = game_, what = game_, at = F:PointToWorldSpace(at), dir = F:VectorToWorldSpace(dir), n = 1, k = 1, p = {}, t0 = 0, quiet = true }, LETTERS)
end

local function prompt(id: string, words: string, at: Vector3, reach: number, go: () -> ())
	local part = R.wall("Use" .. id, v(0.4, 0.4, 0.4), R.folder)
	part.CanCollide = false
	part.CFrame = F * CFrame.new(at)
	local o = Instance.new("ProximityPrompt")
	o.Name = "Prison" .. id
	o.ActionText = words
	o.KeyboardKeyCode, o.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
	o.HoldDuration, o.MaxActivationDistance, o.RequiresLineOfSight = 0, reach, false
	o.Enabled = false
	o.Triggered:Connect(go)
	o.Parent = part
	prompts[id] = o
end

-- the tunnel's water: light that drifts to the way out, two layers so that it never repeats (picture: tools/prison_kit/ripples.py)
local stream: { any } = {}
local function ripples()
	local sheet = R.wall("Ripples", v(90, 0.2, 7.6), R.folder)
	sheet.CanCollide = false
	sheet.CFrame = F * CFrame.new(-85.5, -10.82, 286) -- (its top 0.06 over the water)
	for i, tile in { 9, 6 } do
		local x = Instance.new("Texture")
		x.Name, x.Face, x.Texture = "Ripples", Enum.NormalId.Top, "rbxassetid://112749352921981"
		x.StudsPerTileU, x.StudsPerTileV = tile, tile
		x.Transparency = if i == 1 then 0.86 else 0.92 -- (0.5 and 0.72 looked like a swimming pool)
		x.Color3 = Color3.fromRGB(150, 196, 190)
		x.ZIndex = i
		x.Parent = sheet
		stream[i] = x
	end
end

function PrisonBits.build(tools: any)
	R = tools
	ripples()
	lid, lidWall = R.bit("Grate", R.folder), R.wall("Grate", v(G.Size, 0.6, G.Size), R.folder)
	lidWall.CFrame = F * CFrame.new(G.At - v(0, 0.3, 0))
	lidShown = -1
	for i = 1, U.Handles do
		handles[i], drawn[i] = R.bit("FuseHandle", R.folder), -1
		handles[i].part.Size *= v(math.min(1, (U.Apart - 0.1) / handles[i].part.Size.X), 1, 1) -- (its grip is wider than the slots stand apart)
	end
	idle = R.bit("CableHandle", R.folder)
	R.put(idle, CFrame.lookAt(C.From, C.From + ALONG))
	for i, at in JD.Beacons do
		local foot, glass = R.bit("Beacon", R.folder), R.bit("BeaconGlass", R.folder)
		R.put(foot, CFrame.new(at))
		R.put(glass, CFrame.new(at))
		glass.part.Color = rgb(120, 22, 18)
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows, l.Enabled = rgb(255, 50, 36), 34, 4, false, dark
		l.Parent = glass.part
		beacons[i] = { glass = glass, light = l }
	end
	for _, name in { "siren", "drip" } do
		local p = R.wall("Voice", v(0.1, 0.1, 0.1), R.folder)
		p.CanCollide = false
		p.CFrame = F * CFrame.new(JD.Beacons[1])
		voice[name] = p
	end
	prompt("Lid", "Lift", G.At + v(0, 1.2, 0), G.Reach - 2, function()
		hands("lid", G.At + v(-0.6, 0.5, 0), v(-1, 0, -0.35).Unit)
	end)
	prompt("Fuse", "Pull the fuses", U.At + U.Face * 0.6, U.Reach - 2, function()
		hands("fuse", U.At + U.Face * 0.5, U.Face)
	end)
	prompt("Cable", "Grab the cable", C.Stand + v(0, 4.5, 0), C.Reach - 2, function()
		prompts.Cable.Enabled = false
		ask("cable")
	end)
end

function PrisonBits.drop()
	PrisonBits.stop()
	lightsOut(false)
	redRoom(false)
	keep("PrisonSiren", false, 0)
	beds(nil, nil)
	for p in riders do
		riders[p] = nil
	end
	if posing then
		posing:Disconnect()
		posing = nil
	end
	table.clear(beacons)
	table.clear(prompts)
	table.clear(stream)
	R = nil
end

-- out, or back to the cell: his hands are empty
function PrisonBits.stop()
	pulled, knocked = 0, 0
	local g = HandGames.open()
	if g and (g.game == K.games.lid or g.game == K.games.fuse) then
		HandGames.stop(false)
	end
	letGo()
end

-- p, zone = where you are (station's frame); locked = you are a prisoner, on your feet in here
local slowAt = 0
function PrisonBits.frame(t: number, dt: number, near: boolean, p: Vector3?, zone: string, locked: boolean)
	if not R then
		return
	end
	local was = lidWall.CanCollide
	moveLid(t, dt)
	if lidWall.CanCollide ~= was and near then
		Audio.play("GrateOpen", 1, if was then 1 else 0.9, lidWall)
	end
	moveFuses(t, dt)
	blackout(t, near)
	if next(riders) then
		moveRiders(t)
	end
	if mine then
		ride(t)
	end
	if near and zone == "tunnel" then
		stream[1].OffsetStudsU, stream[2].OffsetStudsU = -t * 1.5 % 13, -t * 0.9 % 8.5
		stream[2].OffsetStudsV = t * 0.35 % 8.5
	end
	if os.clock() < slowAt then
		return
	end
	slowAt = os.clock() + 0.2
	whoRides(t)
	idle.part.Transparency = if next(riders) then 1 else 0
	keep("PrisonSiren", dark and near, 1, voice.siren)
	beds(if near and p then zone else nil, p)
	local free = locked and mine == nil
	local g = prompts
	g.Lid.Enabled = free and zone == "laundry" and JD.lidOpen(t) < 0.05
	g.Fuse.Enabled = free and zone == "power" and JD.fuseLeft(t) <= 0
	g.Cable.Enabled = free and zone == "roof"
end

return PrisonBits
