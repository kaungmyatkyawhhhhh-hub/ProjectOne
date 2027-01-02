--[[
	Render37 (client, 2 Jan 2027): the parts of the "AAA rendering" round that Roblox does not do by itself. Numbers: shared/Render37Data.
	  skies   the day and evening picture from real HDR skies (once their ids are in Render37Data.Skies)
	  feet    a soft dark patch where poles, street trees and things with the tag "Patch37" stand on the ground (cars, people: they have theirs)
	  wires   thin wires never under one pixel wide: no crawling dots
	  wet     tail and head lamps of traffic drawn out on a WET road at night
	  speed   at speed, faint streaks that stand still in the world beside the road, in place of the flat lines on the screen
	No light, no full-screen effect, no part: only flat Beams, two triangles each. Low: nothing runs.
	Off: Config.Render37.On = false. In Studio, in a Play: workspace:SetAttribute("Render37Off", true) / nil.

	Render37.skies()   before DayCycle starts     Render37.start()   after YangonStreetLife
	Render37.speed(root, velocity, wind)  every frame from Driving/Render; true = it draws the speed, the flat lines stay off
]]
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local D = require(Shared:WaitForChild("Render37Data")) :: any
local LowEnd = require(script.Parent:WaitForChild("LowEnd")) :: any

local R = {}

local STREAK = "rbxassetid://137272848426104" -- LampPools' soft streak: no new picture in memory
local WHITE, RED, BRAKE = ColorSequence.new(Color3.fromRGB(255, 244, 226)), ColorSequence.new(Color3.fromRGB(214, 30, 22)), ColorSequence.new(Color3.fromRGB(255, 52, 38))
local SPECK = ColorSequence.new(Color3.fromRGB(206, 207, 204))
local REACH = 120 -- studs: patches
local LIFT = 0.13 -- over the ground (the road's paint is at 0.08, LampPools from 0.16)

local S: any = Config.Render37 or { On = false }
local tier = D.tier("Low")
local folder: Folder? = nil
local conns: { RBXScriptConnection } = {}
local running = false

local function allowed(): boolean
	return S.On == true and not (RunService:IsStudio() and workspace:GetAttribute("Render37Off") == true)
end

local function newBeam(name: string, image: string): any
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Name, a1.Name = name .. "0", name .. "1"
	a0.Parent, a1.Parent = workspace.Terrain, workspace.Terrain
	local b = Instance.new("Beam")
	b.Name = name
	b.Texture = image
	b.TextureMode = Enum.TextureMode.Stretch
	b.TextureLength = 1
	b.TextureSpeed = 0
	b.FaceCamera = false
	b.Segments = 1
	b.LightEmission = 0
	b.LightInfluence = 0
	b.Enabled = false
	b.Attachment0, b.Attachment1 = a0, a1
	b.Parent = folder
	return { beam = b, a0 = a0, a1 = a1, shown = 0 }
end
local function drop(slots: { any })
	for _, s in slots do
		s.beam:Destroy()
		s.a0:Destroy()
		s.a1:Destroy()
	end
	table.clear(slots)
end
local function show(s: any, strength: number)
	if math.abs(strength - s.shown) > 0.02 or (strength == 0 and s.shown > 0) then
		s.shown = strength
		s.beam.Enabled = strength > 0
		s.beam.Transparency = NumberSequence.new(1 - strength)
	end
end

---------------------------------------------------------------------
-- the skies
---------------------------------------------------------------------
function R.skies()
	local all = ReplicatedStorage:FindFirstChild("RivieraSkies")
	if not (S.On and S.Sky and all) then
		return
	end
	for name, faces in D.Skies do
		local sky: any = all:FindFirstChild(name)
		local whole = sky ~= nil
		for _, id in faces do
			whole = whole and id ~= ""
		end
		if whole then -- (all six or none: one old side would be a seam)
			for face, id in faces do
				sky["Skybox" .. face] = id
			end
		end
	end
end

---------------------------------------------------------------------
-- patches under poles, trees and tagged props: they stand still, so a patch is laid once
---------------------------------------------------------------------
local feet: { any } = {}
local down = RaycastParams.new()
down.FilterType = Enum.RaycastFilterType.Exclude

local function lay(slot: any, p: BasePart)
	slot.who = p
	slot.at = p.Position
	local foot = p:GetAttribute("Foot")
	local wide = 2.6
	local at = if typeof(foot) == "Vector3" then foot else p.Position - Vector3.new(0, p.Size.Y / 2, 0)
	if p:HasTag("Patch37") then
		wide = math.clamp(math.max(p.Size.X, p.Size.Z) * 1.2, 1.5, 14)
	elseif p:HasTag("StreetTree31") then
		wide = 4.5
	end
	down.FilterDescendantsInstances = { p }
	local hit = workspace:Raycast(at + Vector3.new(0, 2, 0), Vector3.new(0, -5, 0), down)
	slot.ok = hit ~= nil and hit.Normal.Y > 0.8
	if slot.ok then
		local n = hit.Normal
		local x = Vector3.zAxis:Cross(n).Unit
		local y = n:Cross(x)
		local mid = hit.Position + n * LIFT
		slot.a0.CFrame = CFrame.fromMatrix(mid - x * (wide / 2), x, y)
		slot.a1.CFrame = CFrame.fromMatrix(mid + x * (wide / 2), x, y)
		slot.beam.Width0, slot.beam.Width1 = wide, wide
	end
end

local shafts: { [BasePart]: boolean } = {} -- poles (YangonRoadside gives them the attribute Foot)
local thin: { any } = {} -- thin wires
local function share(cam: Camera)
	local eye, look = cam.CFrame.Position, cam.CFrame.LookVector
	local near: { any } = {}
	local function try(p: any)
		if p.Parent and p:IsA("BasePart") then
			local v = p.Position - eye
			v = Vector3.new(v.X, 0, v.Z) -- (a pole's middle is high up)
			if v.Magnitude < REACH and v:Dot(look) > -6 then
				table.insert(near, { p = p, d = v.Magnitude })
			end
		end
	end
	for p in shafts do
		try(p)
	end
	for _, tag in { "StreetTree31", "Patch37" } do
		for _, p: any in CollectionService:GetTagged(tag) do
			if tag == "Patch37" or p.Size.X < 5 then -- (a tree's trunk, not its crown)
				try(p)
			end
		end
	end
	table.sort(near, function(a, b)
		return a.d < b.d
	end)
	local keep, free = {}, {}
	for i = 1, math.min(#near, tier.feet) do
		keep[near[i].p] = near[i].d
	end
	for _, s in feet do
		local d = s.who and keep[s.who]
		if d and s.who.Position == s.at then
			s.d = d
			keep[s.who] = nil
		else
			s.who = nil
			table.insert(free, s)
		end
	end
	for p, d in keep do
		local s = table.remove(free)
		if not s then
			s = newBeam("PropPatch", Config.Look.ShadowImage)
			s.beam.Color = ColorSequence.new(Color3.new(0, 0, 0))
			table.insert(feet, s)
		end
		lay(s, p)
		s.d = d
	end
	local dark = if workspace:GetAttribute("Patch37Dark") then workspace:GetAttribute("Patch37Dark") else 0.5 -- (an attribute, to try another strength in a Play)
	for _, s in feet do
		show(s, if s.who and s.ok then dark * math.clamp((REACH - s.d) / 40, 0, 1) else 0)
	end
end

---------------------------------------------------------------------
-- wires
---------------------------------------------------------------------
local nextWire = 0
local function wires(cam: Camera)
	local eye, high, fov = cam.CFrame.Position, cam.ViewportSize.Y, cam.FieldOfView
	for _ = 1, math.min(tier.wires, #thin) do
		nextWire = nextWire % #thin + 1
		local w = thin[nextWire]
		local b = w.beam
		local a0, a1 = b.Attachment0, b.Attachment1
		if not b.Parent or not a0 or not a1 then
			thin[nextWire] = thin[#thin]
			thin[#thin] = nil
			if #thin == 0 then
				return
			end
		else
			local w0, k0 = D.wire(w.width, (a0.WorldPosition - eye).Magnitude, high, fov)
			local w1, k1 = D.wire(w.width, (a1.WorldPosition - eye).Magnitude, high, fov)
			if math.abs(w0 / w.w0 - 1) > 0.08 or math.abs(w1 / w.w1 - 1) > 0.08 then
				w.w0, w.w1 = w0, w1
				b.Width0, b.Width1 = w0, w1
				b.Transparency = NumberSequence.new(1 - k0, 1 - k1)
			end
		end
	end
end
local function wiresBack()
	for _, w in thin do
		if w.beam.Parent then
			w.beam.Width0, w.beam.Width1 = w.width, w.width
			w.beam.Transparency = NumberSequence.new(0)
		end
		w.w0, w.w1 = w.width, w.width
	end
end

---------------------------------------------------------------------
-- lamps of traffic on a wet road
---------------------------------------------------------------------
local wet: { any } = {}
local Traffic: any, Driving: any, DayCycle: any
local function lamps(cam: Camera)
	local amount = math.clamp(Driving.wet or 0, 0, 1)
	local night = if amount > D.WET_FROM then DayCycle.night() else 0
	local used = 0
	if night > 0 and not DayCycle.inside then
		local eye, look = cam.CFrame.Position, cam.CFrame.LookVector
		for _, npc in Traffic.cars do
			local root = npc.model and npc.model.PrimaryPart
			if used >= tier.wet then
				break
			elseif not root or (npc.camDist or 1e9) > D.FAR then
				continue
			end
			local cf = root.CFrame
			local head = cf.LookVector:Dot(eye - cf.Position) > 0
			local long = npc.model:GetAttribute("Length") or root.Size.Z
			local tall = npc.model:GetAttribute("Height") or root.Size.Y
			local from = cf * Vector3.new(0, -tall / 2 + 0.2, if head then -long / 2 else long / 2)
			local v = Vector3.new(eye.X - from.X, 0, eye.Z - from.Z)
			local d = v.Magnitude
			-- (not from the side: both lamps are seen on end there; not behind you; not from far above)
			if d < 1 or look:Dot(-v) < d * 0.35 or math.abs(cf.LookVector:Dot(v)) < d * 0.5 or math.abs(eye.Y - from.Y) > 40 then
				continue
			end
			local length, wide, strength = D.carStreak(d, amount, night, head, npc.braking == true)
			if strength > 0.02 then
				used += 1
				local s = wet[used]
				if not s then
					s = newBeam("WetLamp", STREAK)
					s.beam.LightEmission = 1
					wet[used] = s
				end
				local dir = v / d
				local side = dir:Cross(Vector3.yAxis)
				s.a0.CFrame = CFrame.fromMatrix(from, dir, side)
				s.a1.CFrame = CFrame.fromMatrix(from + dir * length, dir, side)
				s.beam.Width0, s.beam.Width1 = wide * 1.6, wide * 0.7
				local colour = if head then WHITE elseif npc.braking then BRAKE else RED
				if s.beam.Color ~= colour then
					s.beam.Color = colour
				end
				show(s, strength)
			end
		end
	end
	for i = used + 1, #wet do
		show(wet[i], 0)
	end
end

---------------------------------------------------------------------
-- speed: specks that stand still in the world, as long as an open shutter draws them
---------------------------------------------------------------------
local specks: { any } = {}
local rng = Random.new(37)
local specksOn, askedAt = false, 0
local function noSpecks()
	specksOn = false
	for _, s in specks do
		show(s, 0)
		s.at = nil
	end
end
function R.speed(root: BasePart, velocity: Vector3, wind: number): boolean
	if not running or tier.speed == 0 or not S.Speed then
		return false
	end
	local v = Vector3.new(velocity.X, 0, velocity.Z)
	if wind < 0.03 or v.Magnitude < 40 then
		if specksOn then
			noSpecks()
		end
		return true
	end
	specksOn, askedAt = true, os.clock()
	local dir, speed = v.Unit, v.Magnitude
	local side = dir:Cross(Vector3.yAxis)
	local eye = (workspace.CurrentCamera :: Camera).CFrame.Position
	for i = 1, tier.speed do
		local s = specks[i]
		if not s then
			s = newBeam("SpeedSpeck", "")
			s.beam.FaceCamera = true
			s.beam.LightInfluence = 1 -- (lit by the scene: it never glows)
			s.beam.Color = SPECK
			specks[i] = s
		end
		if not s.at or (s.at - eye):Dot(dir) < -4 or (s.at - eye).Magnitude > 260 then
			local first = s.at == nil
			-- (15 studs and more to the side: never over the lane you look down)
			local out = rng:NextNumber(15, 34) * (if i % 2 == 0 then 1 else -1)
			local at = Vector3.new(eye.X, root.Position.Y, eye.Z) + dir * rng:NextNumber(if first then 20 else 110, 190) + side * out + Vector3.new(0, rng:NextNumber(0.4, 8), 0)
			local half = dir * (D.streak(speed) / 2)
			s.at = at
			s.a0.Position, s.a1.Position = at - half, at + half
			local w = rng:NextNumber(0.05, 0.11)
			s.beam.Width0, s.beam.Width1 = w, w
			s.beam.Enabled = true
		end
		local k = math.floor(wind * 10 + 0.5) / 10 * 0.26
		if s.shown ~= k then
			s.shown = k
			s.beam.Enabled = k > 0
			s.beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 1 - k), NumberSequenceKeypoint.new(1, 1) })
		end
	end
	return true
end

---------------------------------------------------------------------
-- on and off
---------------------------------------------------------------------
local function stop()
	running = false
	wiresBack()
	drop(feet)
	drop(wet)
	drop(specks)
	specksOn = false
	if folder then
		folder:Destroy()
		folder = nil
	end
end
local function level()
	tier = D.tier(LowEnd.level())
	if running then
		stop() -- (the next frame builds what the new level has)
	end
end

local function know(d: Instance)
	if d:IsA("Beam") then
		local w = (d :: any).Width0
		if w > 0 and w < 0.2 and d.Name == "Beam" then
			table.insert(thin, { beam = d, width = w, w0 = w, w1 = w })
		end
	elseif d:IsA("BasePart") and d:GetAttribute("Foot") then
		shafts[d] = true
	end
end

-- the three modules come from Main: this one is required by Driving itself, a require here would be a circle
function R.start(traffic: any, driving: any, dayCycle: any)
	if not S.On or #conns > 0 then
		return
	end
	Traffic, Driving, DayCycle = traffic, driving, dayCycle
	task.spawn(function()
		local side = workspace:WaitForChild("YangonRoadside", 120)
		if side then
			table.insert(conns, side.DescendantAdded:Connect(function(d)
				if d:IsA("Beam") or d:IsA("BasePart") then
					task.defer(know, d) -- (its name and attributes come a moment later)
				end
			end))
			table.insert(conns, side.DescendantRemoving:Connect(function(d)
				shafts[d :: any] = nil
			end))
			for _, d in side:GetDescendants() do
				know(d)
			end
		end
	end)
	level()
	LowEnd.levelChanged(level)
	local shareIn = 0
	table.insert(conns, RunService.RenderStepped:Connect(function(dt: number)
		local cam = workspace.CurrentCamera
		if not allowed() or tier.feet == 0 or not cam then
			if running then
				stop()
			end
			return
		end
		if not running then
			running = true
			shareIn = 0
			local f = Instance.new("Folder")
			f.Name = "Render37"
			f.Parent = workspace
			folder = f
		end
		if specksOn and os.clock() - askedAt > 0.2 then
			noSpecks() -- (out of the car, or the film camera: nobody asks any more)
		end
		shareIn -= dt
		if shareIn <= 0 then
			shareIn = 0.5
			if S.Feet then
				share(cam)
			end
		end
		if S.Wires then
			wires(cam)
		end
		if S.Wet then
			lamps(cam)
		end
	end))
end

return R
