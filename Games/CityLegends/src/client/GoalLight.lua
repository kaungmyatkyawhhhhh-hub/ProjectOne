--[[
	GoalLight (client, 26 Dec 2026): the one green light that says "here": a delivery's drop, the next race gate, a waypoint, the
	robbers' drop-off. It was five colours. Study: vault "City Legends/2026-12-26 Colour that guides the eye - Pixar study.md".
	Owner before: "the delivery job beam are annoying, make it show for only that specific job", and the columns were too wide.
	  * never more than one: the goal with the highest RANK. No goal, nothing there
	  * a narrow column turned to the camera, WIDE x its distance wide (the same on the screen from anywhere), solid at the
	    foot, gone at the top. Near the car it fades out and only the light on the ground stays
	  * half as strong beside a pagoda
	  * cost: 2 Beams while a goal is on, looked at 5 times a second; all of it is destroyed when the goal ends

	GoalLight.set("run", pos), GoalLight.clear("run"): the keys are in RANK. The same call again does nothing, so it may stand
	in a loop. A job without a light of its own (car jobs, the robbers' "next one") never calls it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local HolyPlaces = require(Shared:WaitForChild("HolyPlaces"))

local GoalLight = {}
GoalLight.On = true -- false = the old columns again (Activities, and Minimap and Bank where they ask for it)
GoalLight.COLOR = Color3.fromRGB(61, 255, 143) -- "here", nothing else in the world wears it (the way arrow does)

local RANK = { waypoint = 1, run = 2, dropoff = 3 } -- run = a delivery, a race or a duel
local EVERY = 0.2 -- s
local HEIGHT = 160
local WIDE, WIDE_MIN, WIDE_MAX = 0.04, 6, 60 -- studs of width for each stud of distance
local TOP = 0.6 -- the width at the top, of the one at the foot
local GONE, FULL = 30, 60 -- studs from the camera: no column up to GONE, all of it from FULL on
local COLUMN = { { 0, 0.1 }, { 0.35, 0.3 }, { 1, 1 } } -- how see-through, foot to top
local GROUND, GROUND_CLEAR = 48, 0.25 -- the light on the ground: studs across, how see-through
local LIFT = 0.7 -- over the ground: a kerb is 0.6
local HOLY = 0.5 -- of the strength, inside HolyPlaces

local goals: { [string]: Vector3 } = {}
local running = false
local lit: any = nil -- the Beams, while there is a goal

local function best(): Vector3?
	local pos, rank = nil, 0
	for key, p in goals do
		if RANK[key] > rank then
			pos, rank = p, RANK[key]
		end
	end
	return pos
end

local function beam(a0: any, a1: any): any
	local b = Instance.new("Beam")
	b.Name = "GoalLight"
	b.Color = ColorSequence.new(GoalLight.COLOR)
	b.LightEmission = 0.35
	b.LightInfluence = 0
	b.Attachment0, b.Attachment1 = a0, a1
	b.Parent = a0
	return b
end

local function build()
	local at = {}
	for i = 1, 4 do
		at[i] = Instance.new("Attachment")
		at[i].Name = "GoalLight"
		at[i].Parent = workspace.Terrain
	end
	local column, spot = beam(at[1], at[2]), beam(at[3], at[4])
	column.FaceCamera = true
	column.Segments = 3 -- (one piece has no place for the middle step of COLUMN)
	spot.FaceCamera = false
	spot.Segments = 1
	spot.Texture = Config.NightLamps.Glow
	spot.TextureMode = Enum.TextureMode.Stretch
	spot.TextureLength, spot.TextureSpeed = 1, 0
	spot.Width0, spot.Width1 = GROUND, GROUND
	lit = { at = at, column = column, spot = spot, pos = nil, shown = -1, strength = 1, grounded = false, nextRay = 0 }
end

local function drop()
	if lit then
		for _, a in lit.at do
			a:Destroy() -- (its Beam goes with it)
		end
		lit = nil
	end
end

-- stand it on `foot`, the ground light flat on ground that slopes like `up`
local function stand(foot: Vector3, up: Vector3)
	local at = lit.at
	at[1].CFrame = CFrame.new(foot)
	at[2].CFrame = CFrame.new(foot + Vector3.new(0, HEIGHT, 0))
	-- (as in LampPools: a Beam runs along its attachments' X and is as wide as their Y; both flat = it lies down)
	local x = (Vector3.xAxis - up * up.X).Unit
	local n = x:Cross(up)
	local mid = foot + up * LIFT
	at[3].CFrame = CFrame.fromMatrix(mid - x * (GROUND / 2), x, n, x:Cross(n))
	at[4].CFrame = CFrame.fromMatrix(mid + x * (GROUND / 2), x, n, x:Cross(n))
end

-- the road under the goal, once it has streamed in
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
local function findGround(pos: Vector3)
	local root = Config.mapRoot()
	local roads = root and root:FindFirstChild("Roads")
	local collide = roads and roads:FindFirstChild("Collide")
	if not collide then
		return
	end
	rayParams.FilterDescendantsInstances = { collide, workspace.Terrain }
	local hit = workspace:Raycast(pos + Vector3.new(0, 6, 0), Vector3.new(0, -30, 0), rayParams)
	if hit then
		lit.grounded = true
		stand(hit.Position, if hit.Normal.Y > 0.8 then hit.Normal else Vector3.yAxis)
	end
end

local function update()
	local pos, cam = best(), workspace.CurrentCamera
	if not pos or not cam then
		return
	end
	if not lit then
		build()
	end
	if lit.pos ~= pos then
		lit.pos, lit.grounded, lit.nextRay = pos, false, 0
		lit.strength = if HolyPlaces.at(pos) then HOLY else 1
		lit.shown = -1
		stand(pos, Vector3.yAxis)
		lit.spot.Transparency = NumberSequence.new(1 - (1 - GROUND_CLEAR) * lit.strength)
	end
	local at = cam.CFrame.Position
	local far = Vector3.new(pos.X - at.X, 0, pos.Z - at.Z).Magnitude
	local now = os.clock()
	if not lit.grounded and far < 1000 and now >= lit.nextRay then
		lit.nextRay = now + 1
		findGround(pos)
	end
	local column = lit.column
	local wide = math.clamp(WIDE * far, WIDE_MIN, WIDE_MAX)
	column.Width0, column.Width1 = wide, wide * TOP
	local shown = math.round(math.clamp((far - GONE) / (FULL - GONE), 0, 1) * 20) / 20 * lit.strength
	if shown ~= lit.shown then
		lit.shown = shown
		column.Enabled = shown > 0
		local keys = {}
		for i, k in COLUMN do
			keys[i] = NumberSequenceKeypoint.new(k[1], 1 - (1 - k[2]) * shown)
		end
		column.Transparency = NumberSequence.new(keys)
	end
end

function GoalLight.set(key: string, pos: Vector3)
	assert(RANK[key], "GoalLight: no such goal")
	if not GoalLight.On or goals[key] == pos then
		return
	end
	goals[key] = pos
	update()
	if running then
		return
	end
	running = true
	task.spawn(function()
		while next(goals) do
			task.wait(EVERY)
			update()
		end
		running = false
	end)
end

function GoalLight.clear(key: string)
	if goals[key] == nil then
		return
	end
	goals[key] = nil
	if next(goals) then
		update()
	else
		drop()
	end
end

return GoalLight
