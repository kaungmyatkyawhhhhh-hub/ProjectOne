--[[
	PrisonBits (27 Dec 2026): what you do and what happens in the big prison, beside its doors, gates and lamps
	(client/JailClient, which builds the rig and calls this every frame). Numbers and clocks: shared/PrisonData.lua; the judge:
	server/Jail.lua (Jail.call).
	(1 Jan 2027, owner: "the jail escape is nothing like jailbreak") no hand games with their own camera and no waiting for a green
	lamp in here any more: you stay on your feet, in the world.
	  * the drain's lid: four quick heaves, it comes up a bit with each
	  * under a water gate everybody goes down on hands and knees by himself and crawls (no button)
	  * the power box takes your fists (client/Punch, server/Jail): sparks, and its handles fall one after the other
	  * right behind a police player's back: his key card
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
local Ask = require(script.Parent:WaitForChild("Ask"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay"))

local PrisonBits = {}

local player = Players.LocalPlayer
local v, rgb = Vector3.new, Color3.fromRGB
local F: CFrame = JD.Frame
local G, U, C = JD.Grate, JD.Fuse, JD.Cable

-- the rig's own tools, from JailClient: { folder, bit, put, wall, call }
local R: any = nil
local lid: any, lidWall: any, handles: { any }, idle: any = nil, nil, {}, nil
local beacons: { any } = {}
local prompts: { [string]: ProximityPrompt } = {}
local voice: any = {} -- (small unseen parts that sounds come from)

local function now(): number
	return workspace:GetServerTimeNow()
end
local function ask(what: string): any
	return Ask.table(R.call, what)
end

---------------------------------------------------------------------
-- The drain's lid: it hangs on its far edge, the near one comes up
---------------------------------------------------------------------
local pulled, jerk, pulledAt = 0, 0, 0 -- your own heaves so far, how hard it shakes (1 .. 0), the last one
local lidShown = -1

-- (the piece: the middle of its hinge at 0, it lies toward its own -Z)
local HINGE = CFrame.new(G.At + v(G.Size / 2, 0, 0)) * CFrame.Angles(0, math.rad(90), 0)
local function lidAt(open: number): CFrame
	return HINGE * CFrame.Angles(math.rad(104 * open + (7 * pulled + 9 * jerk * jerk) * (1 - open)), 0, 0)
end
local function moveLid(t: number, dt: number)
	local open = JD.lidOpen(t)
	jerk = math.max(0, jerk - dt * 3.4)
	if pulled > 0 and (open > 0.5 or t - pulledAt > G.Rest) then -- (he left it, or it is open)
		pulled = 0
	end
	local shown = open + pulled * 10 + jerk * 100
	if shown ~= lidShown then
		lidShown = shown
		R.put(lid, lidAt(open))
		lidWall.CanCollide = open < 0.5
	end
end

local function puff(at: Vector3, color: Color3, n: number, bright: boolean)
	local e = Instance.new("ParticleEmitter")
	e.Texture = if bright then "rbxasset://textures/particles/sparkles_main.dds" else "rbxasset://textures/particles/smoke_main.dds"
	e.Color, e.LightEmission = ColorSequence.new(color), if bright then 1 else 0
	e.Transparency = NumberSequence.new(0.3, 1)
	e.Size = if bright then NumberSequence.new(0.5, 0.1) else NumberSequence.new(0.5, 1.8)
	e.Lifetime = NumberRange.new(0.25, 0.55)
	e.Speed = NumberRange.new(5, if bright then 15 else 8)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Acceleration = v(0, if bright then -40 else 0, 0)
	e.Drag, e.Rate = 3, 0
	local a = Instance.new("Attachment")
	e.Parent = a
	a.Parent = workspace.Terrain
	a.WorldPosition = at
	e:Emit(n)
	task.delay(0.8, a.Destroy, a)
end

-- one heave: it counts on your screen at once, the server says how many it has
local asking = false
local function heave()
	local t = now()
	if asking or t - pulledAt < G.Quickest or JD.lidOpen(t) > 0.5 then
		return
	end
	asking, pulledAt, jerk = true, t, 1
	pulled = math.min(pulled + 1, G.Pulls)
	Audio.play("GratePull", 1, 0.9 + 0.05 * pulled)
	puff(F:PointToWorldSpace(G.At + v(-G.Size / 2, 0.3, 0)), rgb(150, 138, 120), 8, false)
	local said = ask("pull")
	asking = false
	if not said or not said.ok then
		pulled = if said and said.n then said.n else math.max(0, pulled - 1)
	elseif not said.open then
		pulled = said.n
	end
end

---------------------------------------------------------------------
-- The power box: three handles, up = the power is on. Fists break it; how often it was hit = attribute Hits of its solid box
---------------------------------------------------------------------
local knocked, hits, fallen, drawn = 0, 0, { 0, 0, 0 }, { -1, -1, -1 } -- how many are down, how often it was hit; how far each is down, as drawn

local BOX = CFrame.lookAt(U.At, U.At + U.Face)
local function handleAt(i: number, down: number): CFrame
	return BOX * CFrame.new(-(i - (U.Handles + 1) / 2) * U.Apart, 0, 0) * CFrame.Angles(-math.rad(150 * down), 0, 0)
end
local function moveFuses(t: number, dt: number)
	local out = JD.fuseLeft(t) > 0
	for i = 1, U.Handles do
		local to = if out or i <= knocked then 1 else 0
		fallen[i] += math.clamp(to - fallen[i], -dt * 2.5, dt * 11)
		if fallen[i] ~= drawn[i] then
			drawn[i] = fallen[i]
			R.put(handles[i], handleAt(i, fallen[i]))
		end
	end
end

local boxPart: BasePart? = nil
local function boxHits(near: boolean)
	local b = boxPart
	if not b or not b.Parent then
		local map = Config.mapRoot()
		local home = map and map:FindFirstChild(JD.Model)
		local solid = home and home:FindFirstChild("Solid")
		boxPart = solid and solid:FindFirstChild(U.Box) :: BasePart?
		return
	end
	local n = (b:GetAttribute("Hits") :: number?) or 0
	if n == hits then
		return
	end
	local more = n > hits
	hits = n
	local down = math.min(U.Handles, n * U.Handles // U.Need)
	if more and near then
		puff(F:PointToWorldSpace(U.At + U.Face * 1.4), rgb(255, 214, 120), 10 + 3 * n, true)
		if down > knocked then
			Audio.play("FusePull", 1, 0.94 + 0.05 * down, b)
		end
	end
	knocked = down
end

---------------------------------------------------------------------
-- Hands and knees under a water gate, and both hands on the lid: drawn over whatever the walk does, from where he is (nothing goes
-- over the network)
---------------------------------------------------------------------
type Crawler = { k: number, joints: { { j: any, turn: CFrame } } }
local crawlers: { [Player]: Crawler } = {}
local crawling: RBXScriptConnection? = nil
local LIMB = {
	Root = "root", RootJoint = "root6", Neck = "neck", LeftShoulder = "armL", RightShoulder = "armR", ["Left Shoulder"] = "armL", ["Right Shoulder"] = "armR",
	LeftHip = "legL", RightHip = "legR", ["Left Hip"] = "legL", ["Right Hip"] = "legR", LeftKnee = "knee", RightKnee = "knee",
}
local function limbs(character: Model): { { j: any, turn: CFrame } }
	local list = {}
	for _, d in character:GetDescendants() do
		if LIMB[d.Name] and d:IsA("Motor6D") then
			table.insert(list, { j = d, turn = d.C0.Rotation })
		elseif LIMB[d.Name] and d:IsA("AnimationConstraint") and d.Attachment0 then
			table.insert(list, { j = d, turn = d.Attachment0.CFrame.Rotation })
		end
	end
	return list
end
local function crawlPose()
	local step = math.sin(now() * 13) * 28
	for _, c in crawlers do
		for _, q in c.joints do
			local what = LIMB[q.j.Name]
			local to = if what == "root" then CFrame.new(0, -0.95, 0) * CFrame.Angles(math.rad(-78), 0, 0)
				elseif what == "root6" then CFrame.new(0, -1.85, 0) * CFrame.Angles(math.rad(-78), 0, 0)
				elseif what == "neck" then CFrame.Angles(math.rad(48), 0, 0)
				elseif what == "knee" then CFrame.Angles(math.rad(-40), 0, 0)
				else CFrame.Angles(math.rad(if what == "armL" then 140 + step elseif what == "armR" then 140 - step elseif what == "legL" then 22 - step else 22 + step), 0, 0)
			q.j.Transform = q.j.Transform:Lerp(q.turn:Inverse() * to * q.turn, c.k)
		end
	end
	local character = player.Character
	if jerk > 0.05 and character and not crawlers[player] then
		for _, q in limbs(character) do
			local what = LIMB[q.j.Name]
			local a = if what == "root" or what == "root6" then -38 elseif what == "armL" or what == "armR" then 62 elseif what == "neck" then 20 else 0
			q.j.Transform = q.j.Transform:Lerp(q.turn:Inverse() * CFrame.Angles(math.rad(a), 0, 0) * q.turn, JD.ease(jerk))
		end
	end
end
local function moveCrawlers(dt: number, near: boolean)
	if near then
		for _, p in Players:GetPlayers() do
			local character = p.Character
			local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if character and root and JD.crawls(F:PointToObjectSpace(root.Position)) and not crawlers[p] then
				crawlers[p] = { k = 0, joints = limbs(character) }
				if p == player then
					Audio.play("CableLand", 0.35, 1.1) -- (down on his knees)
				end
			end
		end
	end
	for p, c in crawlers do
		local character = p.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local down = near and root ~= nil and JD.crawls(F:PointToObjectSpace(root.Position))
		c.k = math.clamp(c.k + (if down then dt else -dt) * 7, 0, 1)
		if c.k <= 0 or not root then
			crawlers[p] = nil
		end
	end
	local want = next(crawlers) ~= nil or jerk > 0.05
	if want and not crawling then
		crawling = RunService.PreSimulation:Connect(crawlPose)
	elseif not want and crawling then
		crawling:Disconnect()
		crawling = nil
	end
end

---------------------------------------------------------------------
-- The cable: whoever rides hangs from his handle, both arms up
---------------------------------------------------------------------
type Rider = { at: number, handle: any, joints: { [any]: CFrame }?, body: { BasePart }?, was: { boolean }?, zip: boolean }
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
	local was = {}
	for i, b in body do
		was[i] = b.CanCollide
	end
	r.was = was
end
-- (1 Jan: he keeps this body outside: it can bump into things again)
local function whole(r: Rider)
	if r.body and r.was then
		for i, b in r.body do
			b.CanCollide = r.was[i]
		end
	end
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
			if p == player then
				whole(r)
			end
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
		if R then
			whoRides(now())
		end
	end
end)

function PrisonBits.riding(): boolean
	return mine ~= nil
end

---------------------------------------------------------------------
-- The blackout
---------------------------------------------------------------------
local dark, wailing = false, false -- (wailing: your own alarm)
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
end
-- the red lamps: in the dark for everybody, in an alarm for the one who set it off
local red = false
local function redLamps(on: boolean)
	if on == red then
		return
	end
	red = on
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
	redLamps(on or wailing)
	if red then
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
	red = false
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
		l.Color, l.Range, l.Brightness, l.Shadows, l.Enabled = rgb(255, 50, 36), 34, 4, false, false
		l.Parent = glass.part
		beacons[i] = { glass = glass, light = l }
	end
	for _, name in { "siren", "drip" } do
		local p = R.wall("Voice", v(0.1, 0.1, 0.1), R.folder)
		p.CanCollide = false
		p.CFrame = F * CFrame.new(JD.Beacons[1])
		voice[name] = p
	end
	prompt("Lid", "Lift", G.At + v(0, 1.2, 0), G.Reach - 2, heave)
	prompt("Card", "Take the key card", G.At, JD.Card.Reach, function()
		if ask("card").ok then
			prompts.Card.Enabled = false
			Audio.play("Keys", 1)
			PrisonBits.gotCard()
		end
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
	table.clear(crawlers)
	if crawling then
		crawling:Disconnect()
		crawling = nil
	end
	table.clear(beacons)
	table.clear(prompts)
	table.clear(stream)
	R = nil
end

-- out, or back to the cell: his hands are empty
function PrisonBits.stop()
	pulled, wailing = 0, false
	letGo()
end

-- (client/JailClient: the words)
PrisonBits.gotCard = function() end

-- everybody with a key card opens the gate he stands at (the server looks for itself: PrisonData.cardAt)
local function cards(t: number)
	local cars = workspace:FindFirstChild("PlayerCars")
	for _, p in Players:GetPlayers() do
		if p:GetAttribute("Officer") or p:GetAttribute("PrisonCard") then
			local home: Instance? = p.Character or (cars and cars:FindFirstChild(p.Name))
			if home and home:IsA("Model") then
				JD.cardAt(F:PointToObjectSpace(home:GetPivot().Position), t)
			end
		end
	end
end
-- the back of a police player on foot right in front of you (the server's rule: Jail, hand.card)
local function backOf(p: Vector3): Vector3?
	for _, o in Players:GetPlayers() do
		local root = if o:GetAttribute("Officer") and o.Character then o.Character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
		if root then
			local d = p - F:PointToObjectSpace(root.Position)
			local look = F:VectorToObjectSpace(root.CFrame.LookVector)
			if d.Magnitude < JD.Card.Reach and d.X * look.X + d.Z * look.Z < -JD.Card.Behind * d.Magnitude then
				return root.Position
			end
		end
	end
	return nil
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
	moveCrawlers(dt, near and zone == "tunnel")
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
	boxHits(near)
	wailing = locked and ((player:GetAttribute("PrisonAlarm") :: number?) or 0) > t
	cards(t)
	idle.part.Transparency = if next(riders) then 1 else 0
	keep("PrisonSiren", (dark or wailing) and near, 1, voice.siren)
	beds(if near and p then zone else nil, p)
	local free = locked and mine == nil and not wailing
	local g = prompts
	g.Lid.Enabled = free and zone == "laundry" and JD.lidOpen(t) < 0.05
	g.Cable.Enabled = free and zone == "roof"
	local back = if free and p and not player:GetAttribute("PrisonCard") then backOf(p) else nil
	g.Card.Enabled = back ~= nil
	if back then
		local part = g.Card.Parent :: BasePart
		part.Position = back
	end
end

return PrisonBits
