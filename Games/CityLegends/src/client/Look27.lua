--[[
	Look27 (client, 2026-12-26)
	The rendering round (vault `City Legends/2026-12-26 Rendering - what Roblox can do and what we do.md`): four small
	things, all off again with Look27.undo().
	  1. Atmosphere.StartDistance: the air between you and the next streets is clear, the far city still fades
	  2. BloomEffect.Size: a tight glow round a lamp instead of a ball
	  3. Lighting.ColorShift_Bottom: a little light thrown back by the ground (it was night blue all day)
	  4. a soft dark patch under people and players on foot (cars have theirs: CarFinish, TrafficBodies). Phones draw no
	     shadows, so people looked as if they floated

	Only values that nobody else writes after the start (CityBuilder.setupLighting sets 2 and 3 once, on the server).
	Never write these here, somebody sets them again and again:
	  DayCycle (4 times a second): ClockTime, Brightness, Ambient, EnvironmentDiffuseScale, ShadowSoftness, ColorShift_Top,
	    bloom Intensity / Threshold, sun rays, its colour grade, Atmosphere Glare / Offset, the Sky
	  Weather: Atmosphere Density / Haze / Color / Decay, OutdoorAmbient, ExposureCompensation, EnvironmentSpecularScale
	  LookFx, LowEnd: GlobalShadows and which effects are on.  Driving: blur.  CarStudio, CrateOpening, Workshop: their rooms
	And never put a ColorCorrectionEffect in Lighting: DayCycle can take it for its own.

	API: Look27.apply(kind?)  kind = "Day" | "Night" | "Rain" | "Inside", nothing = by the clock and the weather
	     Look27.undo()        everything as it was
	     Look27.On = false    the same, for good
	In Studio, in a Play: workspace:SetAttribute("Look27Off", true) / nil shows without / with, in the same spot.
]]

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local DayCycle = require(script.Parent:WaitForChild("DayCycle")) :: any
local Driving = require(script.Parent:WaitForChild("Driving")) :: any
local LowEnd = require(script.Parent:WaitForChild("LowEnd")) :: any
local YangonStreetLife = require(script.Parent:WaitForChild("YangonStreetLife")) :: any

local Look27 = {}
Look27.On = true

type Air = { from: number, glow: number, ground: Color3, patch: number }
-- from = studs of clear air, glow = bloom size, ground = light from below, patch = how dark a person's patch is (0..1)
local KINDS: { [string]: Air } = {
	Day = { from = 180, glow = 24, ground = Color3.fromRGB(36, 31, 24), patch = 0.7 },
	Night = { from = 120, glow = 20, ground = Color3.fromRGB(16, 15, 16), patch = 0.55 },
	Rain = { from = 50, glow = 22, ground = Color3.fromRGB(16, 16, 18), patch = 0.4 },
	Inside = { from = 0, glow = 20, ground = Color3.fromRGB(8, 8, 18), patch = 0.55 },
}
local LOW_AIR = 0.6 -- low-end mode draws less far: the haze has to begin sooner
local REAL_SHADOW = 0.5 -- where real shadows are drawn the patch is only this much of itself

local MOST, MOST_LOW = 16, 10 -- patches at once
local REACH, REACH_LOW = 90, 60 -- studs from the camera
local WIDE = 3.2 -- studs across, for a person of the normal size
local LIFT = 0.14 -- over the ground (the road's paint is at 0.08)
local JUMP = 12 -- studs a second up or down: in the air

local kindNow: string? = nil
local running = false
local loop: RBXScriptConnection? = nil
local was: { [string]: any } = {}

---------------------------------------------------------------------
-- 1 to 3: the air, the glow, the ground's light
---------------------------------------------------------------------
-- set one value; the first time, note what was there. A property this Roblox doesn't have is left alone
local function put(name: string, thing: any, key: string, value: any)
	if not thing then
		return
	end
	pcall(function()
		local kept = was[name]
		if not kept or kept.thing ~= thing then
			was[name] = { thing = thing, key = key, value = thing[key] }
		end
		if thing[key] ~= value then
			thing[key] = value
		end
	end)
end

local function mix(a: Air, b: Air, t: number): Air
	return {
		from = a.from + (b.from - a.from) * t,
		glow = a.glow + (b.glow - a.glow) * t,
		ground = a.ground:Lerp(b.ground, t),
		patch = a.patch + (b.patch - a.patch) * t,
	}
end

local function wanted(): Air
	if kindNow then
		return KINDS[kindNow]
	elseif DayCycle.inside then
		return KINDS.Inside
	end
	return mix(mix(KINDS.Day, KINDS.Night, DayCycle.night()), KINDS.Rain, math.clamp(Driving.wet, 0, 1))
end

local patch = 0 -- how dark the patches are now
local function air()
	local a = wanted()
	-- (whole steps: the clock moves all the time, the values need not)
	put("air", Lighting:FindFirstChildOfClass("Atmosphere"), "StartDistance", math.round(a.from * (if LowEnd.on then LOW_AIR else 1) / 5) * 5)
	put("glow", Lighting:FindFirstChildOfClass("BloomEffect"), "Size", math.round(a.glow))
	put("ground", Lighting, "ColorShift_Bottom", a.ground)
	patch = a.patch * (if Lighting.GlobalShadows and not LowEnd.on then REAL_SHADOW else 1)
end

---------------------------------------------------------------------
-- 4: the patches (flat Beams, as LampPools: one picture, two triangles each)
---------------------------------------------------------------------
type Slot = { beam: Beam, a0: Attachment, a1: Attachment, who: any, wide: number, shown: number }
local slots: { Slot } = {}
local folder: Folder? = nil
local airUntil: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any
-- a Beam runs along its attachments' X and is as wide as their Y: both flat = it lies on the ground
local FLAT = CFrame.fromMatrix(Vector3.zero, Vector3.xAxis, Vector3.zAxis, -Vector3.yAxis)

local function newSlot(): Slot
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Name, a1.Name = "FootPatch0", "FootPatch1"
	a0.CFrame, a1.CFrame = FLAT, FLAT
	a0.Parent, a1.Parent = workspace.Terrain, workspace.Terrain
	local b = Instance.new("Beam")
	b.Name = "FootPatch"
	b.Texture = Config.Look.ShadowImage
	b.TextureMode = Enum.TextureMode.Stretch
	b.TextureLength = 1
	b.TextureSpeed = 0
	b.FaceCamera = false
	b.Segments = 1
	b.Color = ColorSequence.new(Color3.new(0, 0, 0))
	b.LightEmission = 0
	b.LightInfluence = 0
	b.Enabled = false
	b.Attachment0, b.Attachment1 = a0, a1
	b.Parent = folder
	return { beam = b, a0 = a0, a1 = a1, who = nil, wide = WIDE, shown = 0 }
end

-- where somebody's feet are, and their size; nothing = no patch (in a car, in the air, knocked over, gone)
local function feet(who: any): (Vector3?, number)
	if typeof(who) ~= "Instance" then
		if who.held or who.gone then
			return nil, 1
		end
		return who.pos, who.fig.scale or 1
	end
	local character = who.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not hum or not root or hum.Sit or hum.SeatPart or hum.Health <= 0 then
		return nil, 1
	end
	if math.abs(root.AssemblyLinearVelocity.Y) > JUMP then
		airUntil[who] = os.clock() + 0.3 -- (at the top of a jump the speed is 0 for a moment)
	end
	if os.clock() < (airUntil[who] or 0) then
		return nil, 1
	end
	-- (R6: the hip height is 0 and the legs are 2 studs)
	local legs = if hum.RigType == Enum.HumanoidRigType.R6 then 2 + hum.HipHeight else hum.HipHeight
	return root.Position - Vector3.new(0, legs + root.Size.Y / 2, 0), root.Size.X / 2
end

local function show(slot: Slot, strength: number)
	if math.abs(strength - slot.shown) > 0.03 or (strength == 0 and slot.shown > 0) then
		slot.shown = strength
		slot.beam.Enabled = strength > 0
		slot.beam.Transparency = NumberSequence.new(1 - strength)
	end
end

-- the nearest people in front of the camera get the patches, fading out with the distance
local function share()
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local at, look = cam.CFrame.Position, cam.CFrame.LookVector
	local reach = if LowEnd.on then REACH_LOW else REACH
	local near: { { who: any, d: number, size: number } } = {}
	local function try(who: any)
		local p, size = feet(who)
		if p then
			local v = p - at
			local d = v.Magnitude
			if d < reach and v:Dot(look) > -4 then
				table.insert(near, { who = who, d = d, size = size })
			end
		end
	end
	if patch > 0 and not DayCycle.inside then
		for _, w in YangonStreetLife.walkers() do
			try(w)
		end
		for _, p in Players:GetPlayers() do
			try(p)
		end
	end
	table.sort(near, function(a, b)
		return a.d < b.d
	end)
	for i = 1, math.min(#near, if LowEnd.on then MOST_LOW else MOST) do
		local n = near[i]
		local slot = slots[i] or newSlot()
		slots[i] = slot
		slot.who = n.who
		slot.wide = WIDE * n.size
		slot.beam.Width0, slot.beam.Width1 = slot.wide, slot.wide
		show(slot, patch * math.clamp((reach - n.d) / (reach * 0.4), 0, 1))
	end
	for i = math.min(#near, if LowEnd.on then MOST_LOW else MOST) + 1, #slots do
		slots[i].who = nil
		show(slots[i], 0)
	end
end

local function follow()
	for _, slot in slots do
		if slot.who then
			local p = feet(slot.who)
			if p then
				local half = Vector3.new(slot.wide / 2, 0, 0)
				p += Vector3.new(0, LIFT, 0)
				slot.a0.Position, slot.a1.Position = p - half, p + half
			else
				slot.who = nil
				show(slot, 0)
			end
		end
	end
end

---------------------------------------------------------------------
-- on and off
---------------------------------------------------------------------
local function allowed(): boolean
	return Look27.On and not (RunService:IsStudio() and workspace:GetAttribute("Look27Off") == true)
end

local function clear()
	for _, kept in was do
		pcall(function()
			kept.thing[kept.key] = kept.value
		end)
	end
	table.clear(was)
	for _, slot in slots do
		slot.beam:Destroy()
		slot.a0:Destroy()
		slot.a1:Destroy()
	end
	table.clear(slots)
	if folder then
		folder:Destroy()
		folder = nil
	end
	running = false
end

function Look27.apply(kind: string?)
	kindNow = if kind and KINDS[kind] then kind else nil
	if loop or not Look27.On then
		return
	end
	local shareIn, airIn = 0, 0
	loop = RunService.RenderStepped:Connect(function(dt: number)
		if not allowed() then
			if running then
				clear()
			end
			return
		end
		if not running then
			running = true
			shareIn, airIn = 0, 0
			local f = Instance.new("Folder")
			f.Name = "Look27"
			f.Parent = workspace
			folder = f
		end
		airIn -= dt
		if airIn <= 0 then
			airIn = 0.5
			air()
		end
		shareIn -= dt
		if shareIn <= 0 then
			shareIn = 0.25
			share()
		end
		follow()
	end)
end

function Look27.undo()
	if loop then
		loop:Disconnect()
		loop = nil
	end
	clear()
end

return Look27
